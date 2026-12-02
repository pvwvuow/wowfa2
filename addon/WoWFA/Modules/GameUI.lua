-- WoWFA Forever - 1.1.6: the game's own windows in Persian (the owner 26 Nov: the game menu,
-- character, bags, spellbook tabs, friends and group, mail, trade, auction house, bank,
-- merchant, trainer, loot, group finder ...).
-- The taint-safe way. Nothing of the game is written or replaced:
--   * NO GlobalStrings variable is ever assigned (secure code reads them; an addon write
--     taints every secure call that reads it). L.GAMEUI (Locale_UI.lua) holds the English
--     text itself, or a GlobalStrings NAME whose English is only READ at run time;
--   * a listed window's OnShow is post-hooked (HookScript); one frame later its text regions
--     are read, and a region whose text IS one of those English strings gets the shaped
--     Persian in our font. That region's SetText / SetFormattedText are post-hooked
--     (hooksecurefunc, the safe way), so the game's next write is swapped too;
--   * protected frames (action buttons, secure buttons) and everything under them are never
--     touched; edit boxes, chat frames, tooltips and models are skipped;
--   * nothing at all runs in combat: the swap waits for the end of the fight;
--   * the windows another module owns (quests, gossip, books, map, talents, the tracker) and
--     the popups (StaticPopup) are not on the list.
-- Only the fontstrings that matched once are hooked, and a hooked write costs one table
-- lookup (CPU). Switch: General > the game's windows (F.db.gameUi, default on); off puts
-- every English text and font back. Not a registered module: pcall everywhere.

local F = WoWFAF
local L = F.L
local T = F.T

local FRAMES = {
    "GameMenuFrame", "CharacterFrame", "PaperDollFrame", "PetPaperDollFrame", "ReputationFrame",
    "SkillFrame", "HonorFrame", "PVPFrame", "TokenFrame", "SpellBookFrame", "FriendsFrame",
    "FriendsListFrame", "IgnoreListFrame", "WhoFrame", "GuildFrame", "RaidFrame", "MailFrame",
    "InboxFrame", "SendMailFrame", "OpenMailFrame", "TradeFrame", "MerchantFrame", "BankFrame",
    "ClassTrainerFrame", "LootFrame", "TabardFrame", "GuildRegistrarFrame",
    "PetStableFrame", "DressUpFrame", "InspectFrame", "MacroFrame", "TimeManagerFrame",
    "LFGParentFrame", "PVEFrame", "GuildBankFrame", "TradeSkillFrame", "CraftFrame",
    "BattlefieldFrame", "ArenaFrame", "WorldStateScoreFrame", "ContainerFrameCombinedBags",
}
for i = 1, 13 do
    FRAMES[#FRAMES + 1] = "ContainerFrame" .. i
end

-- 1.2.0: the windows by group, each group with its own switch (settings: the game's windows).
-- db.guiOff[group] = true turns one group off. A window that is in no group is always on.
local GROUPS = {
    menu = { "GameMenuFrame", "TimeManagerFrame", "MacroFrame" },
    -- 1.2.4 (the owner 2 Dec): the options window is a group too; its switch is the options-window switch (F.db.optUi)
    settings = { "SettingsPanel" },
    char = { "CharacterFrame", "PaperDollFrame", "PetPaperDollFrame", "ReputationFrame", "SkillFrame",
        "HonorFrame", "TokenFrame", "SpellBookFrame", "DressUpFrame", "InspectFrame",
        "PetStableFrame", "TabardFrame" },
    bags = { "ContainerFrameCombinedBags", "BankFrame", "GuildBankFrame" },
    social = { "FriendsFrame", "FriendsListFrame", "IgnoreListFrame", "WhoFrame", "GuildFrame", "RaidFrame",
        "GuildRegistrarFrame" },
    mail = { "MailFrame", "InboxFrame", "SendMailFrame", "OpenMailFrame", "TradeFrame" },
    shops = { "MerchantFrame", "ClassTrainerFrame", "TradeSkillFrame", "CraftFrame", "LootFrame" },
    -- 1.2.3 (the owner 28 Nov): the auction house windows are off for now (too many problems): not hooked, no switch
    finder = { "LFGParentFrame", "PVEFrame", "PVPFrame", "BattlefieldFrame", "ArenaFrame",
        "WorldStateScoreFrame" },
}
local GROUP_IDS = { "menu", "char", "bags", "social", "mail", "shops", "finder", "settings" }
local GROUP_OF = {}
for gid, list in pairs(GROUPS) do
    for _, n in ipairs(list) do
        GROUP_OF[n] = gid
    end
end
for i = 1, 13 do
    GROUP_OF["ContainerFrame" .. i] = "bags"
end
local dirty = false -- a group switch was used in combat: restore and scan again after it

local function group_on(scope)
    local g = scope and GROUP_OF[scope]
    local off = F.db and F.db.guiOff
    if g == "settings" then
        return not F.db or F.db.optUi ~= false
    end
    return not (g and type(off) == "table" and off[g])
end

-- 1.2.0: a window text no row knows is noted ONCE as a miss of kind ui, for the groups that are
-- mostly fixed labels (menu, character, group finder), so the status report names what is still
-- English. Letters only, 80 at most. Bags, shops, mail and friends are never noted (item and player names).
local MISS_GROUP = { menu = true, char = true, finder = true }
local missSeen, missN = {}, 0

local function log_miss(text, scope)
    local g = scope and GROUP_OF[scope]
    if not (g and MISS_GROUP[g]) or missN >= 80 or type(F.Miss) ~= "function" then
        return
    end
    if #text < 3 or #text > 48 or missSeen[text] or not string.find(text, "^%u[%a%s%-',:&]*$") then
        return
    end
    missSeen[text] = true
    missN = missN + 1
    F:Miss("ui", string.lower(text), text, scope)
end

local SKIP_TYPE = {
    EditBox = true, ScrollingMessageFrame = true, MessageFrame = true, SimpleHTML = true,
    GameTooltip = true, Model = true, PlayerModel = true, DressUpModel = true, CinematicModel = true,
    Cooldown = true, Minimap = true, Browser = true, ColorSelect = true,
}
local SCALE = 0.92 -- Vazirmatn is drawn bigger than the game font at the same size (Font.lua)
local MAXN = 3000  -- regions + frames read in one window scan (CPU cap)

local exact, scoped, pats
local done = setmetatable({}, { __mode = "k" })      -- fontstring -> { en, fa, font, size, flags }
local hooked = setmetatable({}, { __mode = "k" })    -- fontstring -> scope (window name) or true
local pendingFs = setmetatable({}, { __mode = "k" }) -- written in combat: swapped after it
local pendingAll = false
local attached, queued = {}, {}
local busy = false -- our own SetText is running (the hooks must not re-enter)

local function on()
    local db = F.db
    return db and db.enabled and db.gameUi ~= false and true or false
end

local function combat()
    return InCombatLockdown and InCombatLockdown() and true or false
end

local function letters(s)
    local lit = string.gsub(s, "%%%d?%$?[sd]", "")
    lit = string.gsub(lit, "[%s%p%d]", "")
    return #lit
end

-- the English of every row: a plain text -> exact[en]; one with %s / %d -> a pattern
-- (%s -> (.-), %d -> (%d+)); the Persian takes the values as {1} {2} in their English order
local function build()
    exact, scoped, pats = {}, {}, {}
    for _, e in ipairs(L.GAMEUI or {}) do
        local en, fa, scope = e[1], e[2], e[3]
        if type(en) == "string" and string.find(en, "^[%u%d_]+$") then
            local lit = en
            en = _G[en] -- a GlobalStrings NAME: read only, never written
            -- 1.2.3 (the owner 28 Nov: "NEW" on the game menu stayed English): a row whose English is itself written
            -- in capitals (NEW) was read as a GlobalStrings name, and the game has a global of that name with other
            -- letters. The text itself is kept as a row of its own too
            if type(en) ~= "string" or en ~= lit then
                if type(fa) == "string" and fa ~= "" then
                    if type(scope) == "string" then
                        scoped[scope] = scoped[scope] or {}
                        scoped[scope][lit] = fa
                    elseif exact[lit] == nil then
                        exact[lit] = fa
                    end
                end
            end
        end
        if type(en) == "string" and en ~= "" and type(fa) == "string" and fa ~= ""
            and not string.find(en, "|", 1, true) then
            if string.find(en, "%", 1, true) then
                local n = 0
                local p = string.gsub(en, "%%%d?%$?([sd])", function(k)
                    n = n + 1
                    return k == "d" and "\2" or "\1"
                end)
                -- %.1f, %% and friends stay out; so does a row that is (almost) only values
                if n > 0 and not string.find(p, "%", 1, true) and letters(en) >= 3 then
                    p = string.gsub(p, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
                    p = string.gsub(p, "\1", "(.-)")
                    p = string.gsub(p, "\2", "(%%d+)")
                    pats[#pats + 1] = { "^" .. p .. "$", fa }
                end
            elseif type(scope) == "string" then
                scoped[scope] = scoped[scope] or {}
                scoped[scope][en] = fa
            elseif exact[en] == nil then
                exact[en] = fa
            end
        end
    end
end

local function lookup(text, scope)
    local s = scope and scoped[scope]
    local fa = (s and s[text]) or exact[text]
    -- the options window has its own rows (Modules/Options.lua): asked only when no row here knows the text
    if fa == nil and scope and F.GameUIExtra then
        fa = F.GameUIExtra(text, scope)
    end
    return fa
end

local function translate(text, scope)
    if not exact then
        build()
    end
    local fa = lookup(text, scope)
    if fa then
        return fa
    end
    -- "Strength:" / "Subject:" - the game adds the colon itself
    local base = string.match(text, "^(.-)%s*:$")
    if base and base ~= "" then
        fa = lookup(base, scope)
        if fa then
            return fa .. ":"
        end
    end
    -- the patterns only for a text that can hold one (bag counts "5" cost nothing)
    if #text < 4 or string.find(text, "|", 1, true) or not string.find(text, "%a") then
        return nil
    end
    for i = 1, #pats do
        local caps = { string.match(text, pats[i][1]) }
        if caps[1] ~= nil then
            return (string.gsub(pats[i][2], "{(%d)}", function(d)
                return caps[tonumber(d)] or ""
            end))
        end
    end
    return nil
end

-- 1.1.6 (the owner: a long Persian text the game wraps by itself reads last-part-first): a
-- fontstring that wraps (CanWordWrap) and has a width gets its lines wrapped HERE, each one
-- shaped on its own (T.Lines); a one-line string keeps one shaped line as before
local function wrap_width(fs)
    if not fs then
        return nil
    end
    local okc, can = pcall(function()
        return fs.CanWordWrap and fs:CanWordWrap()
    end)
    if not (okc and F.Usable(can) and can == true) then
        return nil
    end
    local okw, w = pcall(fs.GetWidth, fs)
    if okw and F.Usable(w) and type(w) == "number" and w > 40 then
        return w
    end
    return nil
end

local function shape(fa, fs)
    local out = {}
    local w = wrap_width(fs)
    local size = 12
    if w then
        local okf, _, sz = pcall(fs.GetFont, fs)
        if okf and F.Usable(sz) and type(sz) == "number" and sz > 4 then
            size = sz
        end
    end
    for line in string.gmatch(fa .. "\n", "(.-)\n") do
        if w then
            local ls = T.Lines(T.Digits(line), w * 0.94, size, T.Mode())
            if type(ls) ~= "table" then
                return nil
            end
            if #ls == 0 then
                out[#out + 1] = ""
            end
            for _, s in ipairs(ls) do
                out[#out + 1] = s
            end
        else
            local s = T.ShapeLine(T.Digits(line), T.Mode())
            if type(s) ~= "string" then
                return nil
            end
            out[#out + 1] = s
        end
    end
    return table.concat(out, "\n")
end

-- the one place that writes: the shaped Persian + our font on ONE fontstring
local function swap(fs, text, scope)
    if scope and not group_on(scope) then
        return false -- its group is switched off: the window stays English
    end
    if busy or not F.Usable(text) or type(text) ~= "string" or text == "" then
        return false
    end
    if string.find(text, "[\216-\219\239]") then
        return false -- Persian already (ours, or another module's)
    end
    local okt, fa = pcall(translate, text, scope)
    local rec = done[fs]
    if okt and not fa then
        pcall(log_miss, text, scope)
    end
    if not okt or not fa then
        if rec then
            rec.en = nil -- the game wrote a text we do not know: it stays as it is
            if rec.font and rec.size then
                -- ... and in the game's own font and size again (an English text left in our
                -- font, 0.92 smaller, was the owner's "English sometimes too small")
                busy = true
                pcall(fs.SetFont, fs, rec.font, rec.size, rec.flags or "")
                busy = false
            end
        end
        return false
    end
    local oks, shaped = pcall(shape, fa, fs)
    if not oks or type(shaped) ~= "string" or shaped == "" then
        return false
    end
    if not rec then
        rec = {}
        local okf, font, size, flags = pcall(fs.GetFont, fs)
        if okf and type(font) == "string" and type(size) == "number" then
            rec.font, rec.size, rec.flags = font, size, flags
        end
        done[fs] = rec
    end
    rec.en, rec.fa = text, shaped
    busy = true
    pcall(function()
        if rec.size then
            local size = rec.size
            if rec.font ~= F.FONT then
                size = math.max(8, math.floor(size * SCALE + 0.5))
            end
            fs:SetFont(F.FONT, size, rec.flags or "")
        end
        fs:SetText(shaped)
    end)
    busy = false
    return true
end

local function on_set(self, t)
    if busy or not on() then
        return
    end
    local scope = hooked[self]
    if scope == true then
        scope = nil
    end
    if combat() then
        pendingFs[self] = scope or true
        return
    end
    swap(self, t, scope)
end

local function on_fmt(self)
    if busy or not on() then
        return
    end
    local ok, t = pcall(self.GetText, self)
    if ok then
        on_set(self, t)
    end
end

-- 1.2.2 (the owner 27 Nov, auction house: on every click the texts were English, then Persian): the
-- text of a Button is written by Button:SetText, which the engine sends to the button's own string
-- without calling the string's SetText, so the hook below never saw it and the English stood until
-- the next scan. The button's own SetText / SetFormattedText are post-hooked too: the same frame
-- puts the Persian back, no English is ever drawn.
local hookedBtn = setmetatable({}, { __mode = "k" })

local function hook(fs, scope)
    if hooked[fs] or type(hooksecurefunc) ~= "function" then
        return
    end
    hooked[fs] = scope or true
    pcall(hooksecurefunc, fs, "SetText", on_set)
    pcall(hooksecurefunc, fs, "SetFormattedText", on_fmt)
    local okp, parent = pcall(fs.GetParent, fs)
    if okp and type(parent) == "table" and type(parent.GetFontString) == "function" and not hookedBtn[parent] then
        local okf, own = pcall(parent.GetFontString, parent)
        if okf and own == fs then
            hookedBtn[parent] = true
            pcall(hooksecurefunc, parent, "SetText", function(_, t)
                on_set(fs, t)
            end)
            pcall(hooksecurefunc, parent, "SetFormattedText", function()
                on_fmt(fs)
            end)
        end
    end
end

-- one fontstring: swapped (and hooked) if its text is known. true = it is Persian now
local function try(fs, scope)
    if not on() or type(fs) ~= "table" then
        return false
    end
    if combat() then
        pendingFs[fs] = scope or true
        return false
    end
    local ok, t = pcall(fs.GetText, fs)
    if not ok then
        return false
    end
    if swap(fs, t, scope) then
        hook(fs, scope)
        return true
    end
    return false
end

local function flag(f, method)
    local m = f[method]
    if type(m) ~= "function" then
        return false
    end
    local ok, v = pcall(m, f)
    return ok and v and true or false
end

local function walk(f, depth, budget, scope)
    if depth > 12 or budget.n > MAXN then
        return
    end
    budget.n = budget.n + 1
    if type(f.GetObjectType) == "function" then
        local okt, ty = pcall(f.GetObjectType, f)
        if okt and SKIP_TYPE[ty] then
            return
        end
    end
    if flag(f, "IsForbidden") or flag(f, "IsProtected") then
        return -- a secure frame and everything under it: never touched
    end
    if type(f.GetRegions) == "function" then
        local regs = { pcall(f.GetRegions, f) }
        if regs[1] then
            for i = 2, #regs do
                local r = regs[i]
                budget.n = budget.n + 1
                if type(r) == "table" and type(r.GetObjectType) == "function" and type(r.GetText) == "function" then
                    local okr, rt = pcall(r.GetObjectType, r)
                    if okr and rt == "FontString" then
                        try(r, scope)
                    end
                end
            end
        end
    end
    if type(f.GetChildren) == "function" then
        local kids = { pcall(f.GetChildren, f) }
        if kids[1] then
            for i = 2, #kids do
                if type(kids[i]) == "table" then
                    walk(kids[i], depth + 1, budget, scope)
                end
            end
        end
    end
end

-- the window name a frame belongs to (the scope of a row such as Mail in the skills list)
local function scope_of(f)
    local ok, n = pcall(f.GetName, f)
    return ok and type(n) == "string" and n or nil
end

local function scan(f)
    if not on() or type(f) ~= "table" then
        return
    end
    if combat() then
        pendingAll = true
        return
    end
    walk(f, 0, { n = 0 }, scope_of(f))
end

local function schedule(f)
    if queued[f] then
        return
    end
    queued[f] = true
    F.After(0, function()
        queued[f] = nil
        local ok, err = pcall(scan, f)
        if not ok then
            F:LogError("gameui", err)
        end
    end)
end

local function shown(f)
    return type(f) == "table" and flag(f, "IsShown")
end

-- a window that exists now gets its OnShow post-hook once (load-on-demand windows such as
-- the auction house come later: every ADDON_LOADED tries again)
local function attach()
    for _, name in ipairs(FRAMES) do
        local f = _G[name]
        if not attached[name] and type(f) == "table" and type(f.HookScript) == "function" then
            attached[name] = true
            pcall(f.HookScript, f, "OnShow", function(self)
                if on() then
                    schedule(self)
                end
            end)
            if on() and shown(f) then
                schedule(f)
            end
        end
    end
end

local function rescan()
    for _, name in ipairs(FRAMES) do
        local f = _G[name]
        if shown(f) then
            schedule(f)
        end
    end
end

-- off: every English text and font back
local function restore()
    if combat() then
        pendingAll = true
        return
    end
    busy = true
    for fs, rec in pairs(done) do
        pcall(function()
            if rec.en and rec.fa and fs:GetText() == rec.fa then
                fs:SetText(rec.en)
            end
            if rec.font and rec.size then
                fs:SetFont(rec.font, rec.size, rec.flags or "")
            end
        end)
    end
    busy = false
    for fs in pairs(done) do
        done[fs] = nil
    end
end

local function sync()
    if on() then
        rescan()
    elseif next(done) ~= nil then
        restore()
    end
end

local function after_combat()
    if not on() then
        pendingAll = false
        for fs in pairs(pendingFs) do
            pendingFs[fs] = nil
        end
        if next(done) ~= nil then
            restore()
        end
        return
    end
    for fs, scope in pairs(pendingFs) do
        pendingFs[fs] = nil
        try(fs, scope ~= true and scope or nil)
    end
    if pendingAll then
        pendingAll = false
        if dirty then
            dirty = false
            restore()
        end
        rescan()
    end
end

-- 1.1.6: the settings preview column asks for the Persian of one window text (nil = English)
local function preview(text, scope)
    if not on() or type(text) ~= "string" then
        return nil
    end
    local ok, fa = pcall(translate, text, scope)
    if not ok or not fa then
        return nil
    end
    local oks, s = pcall(shape, fa)
    return oks and type(s) == "string" and s ~= "" and s or nil
end

local function group_set(id, v)
    local db = F.db
    if not (db and GROUPS[id]) then
        return
    end
    if id == "settings" then
        -- the options window: the same switch as /wowfa optui (Modules/Options.lua)
        if F.OptUI and F.OptUI.Set then
            F.OptUI.Set(v and true or false)
        else
            db.optUi = v and true or false
        end
        return
    end
    if type(db.guiOff) ~= "table" then
        db.guiOff = {}
    end
    db.guiOff[id] = (not v) and true or nil
    F:Fire("options", "guiGroup")
end

local function group_get(id)
    if id == "settings" then
        return not (F.db and F.db.optUi == false)
    end
    if id == "ah" then
        return false -- 1.2.3 (the owner 28 Nov): the auction house is off for now
    end
    local off = F.db and F.db.guiOff
    return not (type(off) == "table" and off[id])
end

-- a group switch: every window text back to English, then the groups that stay on are scanned again
local function resync()
    if combat() then
        dirty = true
        pendingAll = true
        return
    end
    restore()
    if on() then
        rescan()
    end
end

F.GameUI = { Try = try, Scan = scan, Attach = attach, Restore = restore, Preview = preview,
    Groups = GROUP_IDS, GroupOn = group_get, SetGroup = group_set }

F:On("ADDON_LOADED", nil, function()
    pcall(attach)
end)
F:On("PLAYER_REGEN_ENABLED", nil, function()
    local ok, err = pcall(after_combat)
    if not ok then
        F:LogError("gameui", err)
    end
end)
F:Listen("login", function()
    pcall(attach)
    pcall(rescan)
end)
F:Listen("options", function(key)
    if key == "gameUi" then
        pcall(sync)
    elseif key == "guiGroup" then
        pcall(resync)
    end
end)
F:Listen("state", function()
    pcall(sync)
end)
