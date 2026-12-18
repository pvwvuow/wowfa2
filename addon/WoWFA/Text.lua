-- WoWFA Forever - Persian text: name markers (like the site), quest tokens,
-- display modes, wrapping, and safe tooltip lines.
--
-- Display modes (same as the retail addon, picked on the welcome screen):
--   1 the client runs its own bidi pass: we only reshape letters
--   2 fully raw: the client shapes and orders
--   3 manual: we wrap, reshape and reorder every line ourselves

local F = WoWFAF
local L = F.L
local Shape = WoWFA_Shape
local T = {}
F.T = T

local RLM = "\226\128\143"
local LRM = "\226\128\142"
local FA_DIGITS = { "\219\176", "\219\177", "\219\178", "\219\179", "\219\180", "\219\181", "\219\182", "\219\183", "\219\184", "\219\185" }

T.FAMILIES = { "npc", "zn", "it", "sp", "ob", "qs", "cls", "tm", "fac" }

function T.Mode()
    local m = F.db and F.db.mode
    if m == 1 or m == 2 or m == 3 then
        return m
    end
    return 1
end

function T.Size()
    return (F.db and F.db.fontSize) or 12
end

-- 1.1.0 (the owner: "pick per kind: item names with a border or not, NPC names with a border
-- or not - not one switch for all"; no thick outline): a thin outline per name family,
-- F.db.col["ol_" .. fam] = true (Colours page). fam = "npc" / "zn" / "qs" / "sp" for a string
-- that holds ONLY that name, nil = "text" (a sentence: quest text, descriptions, objectives,
-- talk). The game draws ONE outline per font string, so a name inside a sentence follows
-- "text". Off = the look the string had before (base = the game's own flags, NPC / zone).
function F.Flags(fam, base)
    local c = F.db and F.db.col
    if type(c) == "table" and c["ol_" .. (fam or "text")] then
        return "OUTLINE"
    end
    return base or ""
end

function F.OlOn(fam)
    local c = F.db and F.db.col
    return type(c) == "table" and c["ol_" .. (fam or "text")] and true or false
end

function F.OlSet(fam, v)
    if not F.db then
        return
    end
    if type(F.db.col) ~= "table" then
        F.db.col = {}
    end
    F.db.col["ol_" .. (fam or "text")] = v and true or nil
    F:Fire("options", "fontOutline")
end

local ESC_PATTERNS = { "|c%x%x%x%x%x%x%x%x", "|H[^|]*|h", "|T[^|]*|t", "|A[^|]*|a" }

local function conv_digits(s)
    return (string.gsub(s, "%d", function(d)
        return FA_DIGITS[tonumber(d) + 1]
    end))
end

-- rc25 (the owner: raw "cff3de3d0|" pieces in the quest list): the digits of a colour code
-- (|cff3de3d0) or of a link (|Hitem:123|h) are not numbers. Only the text between the
-- escapes turns into Persian digits.
local function digits_outside_escapes(s)
    if not string.find(s, "|", 1, true) then
        return conv_digits(s)
    end
    local out, pos = {}, 1
    while true do
        local a, b
        for _, p in ipairs(ESC_PATTERNS) do
            local x, y = string.find(s, p, pos)
            if x and (not a or x < a) then
                a, b = x, y
            end
        end
        if not a then
            out[#out + 1] = conv_digits(string.sub(s, pos))
            break
        end
        out[#out + 1] = conv_digits(string.sub(s, pos, a - 1))
        out[#out + 1] = string.sub(s, a, b)
        pos = b + 1
    end
    return table.concat(out)
end

function T.Digits(s, force)
    -- 51-B: the room owns the Persian-digits switch
    if not force and not F.Room.On("faDigits") then
        return s
    end
    return digits_outside_escapes(s)
end

-- rc9: colours per name family (zone / spell / NPC / class / item / term / object).
-- F.db.col = { on = true, zn = "green", cls = "class", ... }; no entry = the default
-- below, "off" = no colour, "class" (cls only) = the official class colour.
-- Colour codes ride on every display mode: mode 3 carries them through its own
-- reordering (Shape.line keeps one colour per character; T.Lines re-opens a span
-- that a line break cut).
T.COL_PALETTE = { "green", "blue", "gold", "orange", "red", "purple", "cyan", "pink", "white" }
T.COL_HEX = { green = "4cd964", blue = "5ac8fa", gold = "ffd24a", orange = "ff9f43", red = "ff6b6b",
    purple = "c58cff", cyan = "3de3d0", pink = "ff8fc7", white = "ffffff" }
-- rc16 (the owner: classes and terms are not coloured): every family has a default colour
-- 1.1.0 (the owner 25 Nov): factions and groups (Forsaken, Scarlet Crusade, Syndicate...) are their
-- own family "fac" with their own colour (they were NPC-coloured)
T.COL_DEFAULT = { zn = "green", sp = "blue", npc = "orange", cls = "class", tm = "cyan", it = "gold", ob = "purple", fac = "red" }
T.COL_FAMS = { "zn", "sp", "npc", "fac", "cls", "it", "tm", "ob" }
local CLASS_HEX = { warrior = "c79c6e", paladin = "f58cba", hunter = "abd473", rogue = "fff569",
    priest = "ffffff", shaman = "0070de", mage = "69ccf0", warlock = "9482c9", druid = "ff7d0a",
    ["death knight"] = "c41f3b", monk = "00ff96", ["demon hunter"] = "a330c9", evoker = "33937f" }

function T.ColorOf(fam, en)
    local c = F.db and F.db.col
    if type(c) ~= "table" or not c.on then
        return nil
    end
    local id = c[fam]
    if id == nil then
        id = T.COL_DEFAULT[fam]
    end
    -- 1.1.0: a colour the player picked exactly ("c:rrggbb", the game's colour picker)
    if type(id) == "string" then
        local cx = string.match(id, "^c:(%x%x%x%x%x%x)$")
        if cx then
            return string.lower(cx)
        end
    end
    if id == "class" then
        if fam ~= "cls" then
            return nil
        end
        -- rc16: "the hunter", "Hunter's", "Hunters" find the class; a talent tree name
        -- (Beast Mastery) has no class colour and gets gold - a cls name is never uncoloured
        local l = T.NameKey(en)
        l = (string.gsub(l, "'s$", ""))
        return CLASS_HEX[l] or CLASS_HEX[(string.gsub(l, "s$", ""))] or T.COL_HEX.gold
    end
    return T.COL_HEX[id]
end

local function col_ids(fam)
    local ids = { "off" }
    for _, id in ipairs(T.COL_PALETTE) do
        ids[#ids + 1] = id
    end
    if fam == "cls" then
        ids[#ids + 1] = "class"
    end
    return ids
end

local function col_db()
    if not F.db then
        return {}
    end
    if type(F.db.col) ~= "table" then
        F.db.col = {}
    end
    return F.db.col
end

local function col_refresh()
    if T.RefreshAll then
        T.RefreshAll()
    end
    F:Fire("names")
    F:Fire("disp")
end

-- 1.1.0 (the owner: "they must pick ANY colour exactly, not only switch through a list"):
-- every family also takes an exact colour from the game's colour picker (the «رنگ دلخواه»
-- button of its row). It is stored as "c:rrggbb"; the row's list then shows «دلخواه», and
-- cycling past it goes on to «off». The last picked colour is kept (col["c_" .. fam]), so
-- cycling back to «دلخواه» brings it back.
local function custom_hex(fam)
    local id = col_db()[fam]
    return type(id) == "string" and string.match(id, "^c:(%x%x%x%x%x%x)$") or nil
end

function F.ColLabels(fam)
    local out = {}
    for i, id in ipairs(col_ids(fam)) do
        out[i] = (L.col_id and L.col_id[id]) or id
    end
    out[#out + 1] = (L.col_id and L.col_id.custom) or "custom"
    return out
end

function F.ColId(fam)
    return col_db()[fam] or T.COL_DEFAULT[fam] or "off"
end

function F.ColIndex(fam)
    if custom_hex(fam) then
        return #col_ids(fam) + 1
    end
    local id = F.ColId(fam)
    for i, x in ipairs(col_ids(fam)) do
        if x == id then
            return i
        end
    end
    return 1
end

function F.ColHex(fam) -- the colour of the choice itself (the class choice previews gold)
    local cx = custom_hex(fam)
    if cx then
        return string.lower(cx)
    end
    local id = F.ColId(fam)
    return T.COL_HEX[id] or (id == "class" and "ffd24a") or nil
end

local pickPending = false
local function refresh_soon()
    if pickPending then
        return
    end
    pickPending = true
    F.After(0.15, function()
        pickPending = false
        col_refresh()
        if F.PanelRefresh then
            pcall(F.PanelRefresh)
        end
    end)
end

-- the game's colour picker on the colour the family shows now; every move is applied live
-- (debounced), Cancel puts the old choice back
function F.ColPick(fam)
    local cpf = ColorPickerFrame
    if type(cpf) ~= "table" then
        return false
    end
    local db = col_db()
    local prev = db[fam]
    local hex = F.ColHex(fam) or "ffffff"
    local r = (tonumber(string.sub(hex, 1, 2), 16) or 255) / 255
    local g = (tonumber(string.sub(hex, 3, 4), 16) or 255) / 255
    local b = (tonumber(string.sub(hex, 5, 6), 16) or 255) / 255
    local function byte(v)
        v = math.floor((tonumber(v) or 0) * 255 + 0.5)
        if v < 0 then
            v = 0
        elseif v > 255 then
            v = 255
        end
        return v
    end
    local function take()
        local ok, nr, ng, nb = pcall(cpf.GetColorRGB, cpf)
        if not ok or type(nr) ~= "number" then
            return
        end
        local id = string.format("c:%02x%02x%02x", byte(nr), byte(ng), byte(nb))
        db[fam] = id
        db["c_" .. fam] = id
        refresh_soon()
    end
    local function cancel()
        db[fam] = prev
        refresh_soon()
    end
    pcall(cpf.SetFrameStrata, cpf, "FULLSCREEN_DIALOG")
    local ok = false
    if type(cpf.SetupColorPickerAndShow) == "function" then
        ok = pcall(cpf.SetupColorPickerAndShow, cpf, { r = r, g = g, b = b, hasOpacity = false,
            swatchFunc = take, cancelFunc = cancel })
    end
    if not ok then
        cpf.hasOpacity = false
        cpf.opacityFunc = nil
        cpf.func = take
        cpf.swatchFunc = take
        cpf.cancelFunc = cancel
        cpf.previousValues = { r = r, g = g, b = b, r, g, b }
        if cpf.SetColorRGB then
            pcall(cpf.SetColorRGB, cpf, r, g, b)
        end
        cpf:Hide()
        if ShowUIPanel then
            cpf:Show() -- 1.1.6: ShowUIPanel from addon code taints the panel layout
        else
            cpf:Show()
        end
    end
    return true
end

function F.ColSet(fam, idx)
    local ids = col_ids(fam)
    local db = col_db()
    if idx > #ids then
        -- «دلخواه» in the cycle: the last picked colour, or straight on to «off» if none yet
        local last = db["c_" .. fam]
        if type(last) == "string" and string.match(last, "^c:%x%x%x%x%x%x$") then
            db[fam] = last
        else
            db[fam] = ids[1]
        end
    else
        db[fam] = ids[idx] or "off"
    end
    col_refresh()
end

function F.ColSetOn(v)
    col_db().on = v and true or false
    col_refresh()
end

-- {{fam:English|Persian}} -> Persian, or English when that family is off
-- Brain 59: the set names have their own switch (namesSet) - the owner: "the
-- item names and the set names must be separate"
local MARKER_KEY = { it = "namesItem", sp = "namesSpell", npc = "namesNpc", zn = "namesZone", fac = "namesNpc",
    qs = "namesQuest", ob = "namesObj", cls = "namesClass", tm = "terms", set = "namesSet" }

-- 72-A: the tm markers inside a line owned by a TEXT switch (roles
-- d/s/r/b/t/f + textSet) resolve with THAT line's switch - `terms` keeps
-- owning the glossary words in quest / NPC / spell texts. Without this, a
-- set / Equip line rendered by its own switch showed its marker words in
-- English whenever `terms` was off (the owner's "half/half" set bonuses).
local TEXT_OWNER = { textDesc = true, textStats = true, textReq = true,
    textBind = true, textDetail = true, textFlavor = true, textSet = true }

function T.Markers(s, owner)
    s = string.gsub(s, "{{(%a+):([^|{}]*)|([^{}]*)}}", function(fam, en, fa)
        -- 51-B: the room owns every name family + the terms
        local key = MARKER_KEY[fam] or "terms"
        if fam == "tm" and owner and TEXT_OWNER[owner] then
            key = owner -- 72-A: the line's own text switch owns the word
        end
        if not F.Room.On(key) then
            -- rc18 (the owner: a name switched to English lost the colour he picked):
            -- the English name keeps the colour of its family
            local ehex = (en ~= "") and T.ColorOf(fam, en) or nil
            if ehex then
                return "|cff" .. ehex .. en .. "|r"
            end
            return en
        end
        if fa == "" and fam == "set" then
            local sets = F.D and F.D.names and F.D.names.set
            if sets then
                local hit = sets[T.NameKey(en)]
                if hit then
                    return hit
                end
            end
        end
        local hex = (fa ~= "") and T.ColorOf(fam, en) or nil
        if hex then
            return "|cff" .. hex .. fa .. "|r"
        end
        return fa
    end)
    -- any other marker left by older data: {{x:a|b}} -> b, {{x:a}} -> a
    s = string.gsub(s, "{{%a+:([^|{}]*)|([^{}]*)}}", "%2")
    s = string.gsub(s, "{{%a+:([^{}]*)}}", "%1")
    return s
end

local function class_fa()
    local _, file = UnitClass("player")
    if not F.Usable(file) then
        return nil
    end
    local loc = UnitClass("player")
    -- lane-b16: the cls family switch also governs the $C token - off means
    -- the English class name on every surface
    if not F.Room.On("namesClass") then -- 51-B: the room owns the cls family
        return F.Usable(loc) and loc or nil
    end
    local names = F.D and F.D.names and F.D.names.class
    if names and F.Usable(loc) then
        local fa = names[T.NameKey(loc)] -- lane-28 §A3: NameKey on both sides
        if fa then
            return fa
        end
    end
    return L.class[file]
end

local function race_fa()
    local loc, file = UnitRace("player")
    if not F.Usable(file) then
        return nil
    end
    return L.race[file] or (F.Usable(loc) and loc) or nil
end

-- quest tokens: $N name, $C class, $R race, $G male:female; , $B new line
function T.Tokens(s)
    local female = UnitSex and UnitSex("player") == 3
    s = string.gsub(s, "%$[Gg]%s*([^:;]*):([^;]*);", function(m, f)
        if female then
            return f
        end
        return m
    end)
    s = string.gsub(s, "%$([NnCcRrBb])", function(c)
        c = string.lower(c)
        if c == "n" then
            local n = UnitName("player")
            return F.Usable(n) and n or ""
        elseif c == "c" then
            -- rc19 (the owner: names in the quest text are not coloured): the player's own
            -- class word takes the class colour too
            local cf = class_fa()
            if not cf then
                return ""
            end
            local loc = UnitClass("player")
            local hex = F.Usable(loc) and T.ColorOf("cls", loc) or nil
            if hex then
                return "|cff" .. hex .. cf .. "|r"
            end
            return cf
        elseif c == "r" then
            return race_fa() or ""
        end
        return "\n"
    end)
    return s
end

function T.Clean(s)
    s = tostring(s or "")
    s = string.gsub(s, RLM, "")
    s = string.gsub(s, LRM, "")
    s = string.gsub(s, "\r", "")
    return s
end

-- lane-28 §A3: the shared lookup normalisation for every name table (export
-- and live side, fixture-locked by tests/forever/namekey_fixture.py):
-- curly quotes folded to "'", lower case, ONE leading "The " stripped, spaces
-- collapsed, trimmed. The exporter keys its name tables with the Python twin
-- name_key(), so "The Barrens" and "The  Barrens" resolve to the same row.
local NK = { memo = {}, n = 0 }
function NK.raw(s)
    s = tostring(s or "")
    s = string.gsub(s, "\226\128\152", "'") -- U+2018 left single quote
    s = string.gsub(s, "\226\128\153", "'") -- U+2019 right single quote
    s = string.gsub(s, "\226\128\156", "'") -- U+201C left double quote
    s = string.gsub(s, "\226\128\157", "'") -- U+201D right double quote
    s = string.lower(s)
    s = string.gsub(s, "^%s*the%s+", "")
    s = string.gsub(s, "%s+", " ")
    s = string.gsub(s, "^ ", "")
    s = string.gsub(s, " $", "")
    return s
end

-- 1.2.4 (the owner 28 Nov: heavy in crowds): the key of a name is worked out once (nine string passes), nameplates ask for it all the time
local issv = issecretvalue
function T.NameKey(s)
    if type(s) == "string" and not (issv and issv(s)) then
        local v = NK.memo[s]
        if v then
            return v
        end
        v = NK.raw(s)
        if NK.n >= 3000 then
            NK.memo, NK.n = {}, 0
        end
        NK.memo[s] = v
        NK.n = NK.n + 1
        return v
    end
    return NK.raw(s)
end

-- full pipeline for data text (owner = the line's owning TEXT switch, 72-A)
function T.Prepare(s, owner)
    return T.Clean(T.Tokens(T.Markers(s or "", owner)))
end

function T.ShapeLine(s, mode)
    mode = mode or T.Mode()
    if mode == 2 then
        return s
    elseif mode == 3 then
        return Shape.line(s)
    end
    return Shape.shape_only(s)
end

-- Brain 59 (the owner's r7 debug report: "Text.lua:495: attempt to perform
-- boolean test on a secret boolean value (execution tainted by 'WoWFA')"):
-- on this client a tooltip font string can answer IsTruncated / GetNumLines
-- with a SECRET value, and a boolean test or a comparison on it is an error.
-- Every such read goes through here: pcall + the secret check; anything we
-- can not read safely counts as "the client did not re-wrap".
local function rewrapped(fs, n)
    local ok, bad = pcall(function()
        local tr = fs.IsTruncated and fs:IsTruncated()
        if F.Usable(tr) and tr == true then
            return true
        end
        local nl = fs.GetNumLines and fs:GetNumLines()
        if F.Usable(nl) and type(nl) == "number" and nl > n then
            return true
        end
        return false
    end)
    return ok and bad == true
end
T.Rewrapped = rewrapped

-- Brain 63 (the owner's r9 recording: the set-bonus lines of the character
-- pane tooltip flip between two wraps every 0.2 s): the game rebuilds that
-- tooltip every 0.2 s, so every refresh wrote our first-guess wrap, the client
-- re-wrapped it, and TipRecheck corrected it a frame later - the correction
-- was visible each time. The wrap that finally fitted is remembered per text
-- (the narrowest one wins), so the NEXT refresh starts from it and the client
-- never re-wraps: only the very first render of a text can still correct once.
local wrapmemo, wrapmemo_n = {}, 0

function T.WrapMemoGet(text, wrap)
    local m = wrapmemo[text]
    if m and m < wrap then
        return m
    end
    return wrap
end

function T.WrapMemoPut(text, wrap)
    if type(text) ~= "string" or type(wrap) ~= "number" then
        return
    end
    if wrapmemo_n >= 3000 then
        wrapmemo, wrapmemo_n = {}, 0
    end
    local cur = wrapmemo[text]
    if cur == nil then
        wrapmemo_n = wrapmemo_n + 1
    end
    if cur == nil or wrap < cur then
        wrapmemo[text] = wrap
    end
end

-- --------------------------------------------------------------- wrapping
local measure
-- lane-b12: when the caller gives us the real target font string, measure on
-- IT (GetUnboundedStringWidth on the shaped candidate) - the separate hidden
-- measurer has different metrics and the real string then truncates lines
-- that "fitted" (the quest-pane "..."). Fall back to the hidden measurer.
-- lane-b13: measuring is expensive (SetText per candidate on the target) and
-- T.Set re-wraps up to 5 times, so widths are cached per measurer+size and
-- shared across passes and tooltips (capped; wiped when full).
local wcache, wcache_n = {}, 0
local function cache_width(key, size, shaped, w)
    if wcache_n >= 4000 then
        wcache = {}
        wcache_n = 0
    end
    local b = wcache[key]
    if not b or b.size ~= size then
        b = { size = size, m = {} }
        wcache[key] = b
    end
    b.m[shaped] = w
    wcache_n = wcache_n + 1
end
local measure
-- inbox/27: the measurer is created at LOAD (never in combat) so that the
-- in-place path, which can run while the player is in combat, only ever
-- touches font-string text.
measure = CreateFrame("Frame", nil, UIParent)
measure:SetSize(10, 10)
measure:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -400, -400)
measure = measure:CreateFontString(nil, "ARTWORK")
measure:SetWordWrap(false)
measure:SetAlpha(0)
local function width_of(s, size, target)
    local shaped = Shape.shape_only(s)
    local key = target or "m"
    local b = wcache[key]
    if b and b.size == size then
        local hit = b.m[shaped]
        if hit then
            return hit
        end
    end
    local w
    if target and target.GetUnboundedStringWidth then
        target:SetText(shaped)
        w = target:GetUnboundedStringWidth()
        -- Brain 59: a secret width can not be compared - use the measurer
        if F.Usable(w) and type(w) == "number" and w > 0 then
            cache_width(key, size, shaped, w)
            return w
        end
        w = nil
    end
    measure:SetFont(F.FONT, size, "")
    measure:SetText(shaped)
    w = measure:GetStringWidth()
    if not F.Usable(w) or type(w) ~= "number" or w <= 0 then
        local _, chars = string.gsub(s, "[^\128-\191]", "")
        w = chars * size * 0.5
    end
    cache_width("m", size, shaped, w)
    return w
end

function T.Wrap(text, maxWidth, size, target)
    local lines = {}
    for para in string.gmatch(text .. "\n", "([^\n]*)\n") do
        if para == "" then
            lines[#lines + 1] = ""
        else
            local words = {}
            for w in string.gmatch(para, "%S+") do
                words[#words + 1] = w
            end
            -- lane-b13: galloping probe per line (1, 2, 4, ... words, then bisect
            -- the last step) finds the SAME break the old one-probe-per-word
            -- greedy loop found, but with ~log(line) short candidates instead of
            -- one probe per remaining word - and every probe is cached.
            local i, n = 1, #words
            while i <= n do
                if width_of(words[i], size, target) > maxWidth then
                    -- a single word wider than the line still gets its own line
                    lines[#lines + 1] = words[i]
                    i = i + 1
                else
                    local good, bad, j, step = i, nil, i, 1
                    while j < n do
                        local nxt = math.min(j + step, n)
                        if width_of(table.concat(words, " ", i, nxt), size, target) <= maxWidth then
                            good, j, step = nxt, nxt, step * 2
                        else
                            bad = nxt
                            break
                        end
                    end
                    while bad and good + 1 < bad do
                        local mid = math.floor((good + bad) / 2)
                        if width_of(table.concat(words, " ", i, mid), size, target) <= maxWidth then
                            good = mid
                        else
                            bad = mid
                        end
                    end
                    lines[#lines + 1] = table.concat(words, " ", i, good)
                    i = good + 1
                end
            end
        end
    end
    return lines
end

-- rc10: a colour span cut by a line break is closed on its line and opened again
-- on the next one (every line is its own font string line, the client forgets
-- the colour at a line end)
local function carry_colors(lines)
    local cur
    for i, ln in ipairs(lines) do
        if cur and ln ~= "" then
            ln = cur .. ln
            lines[i] = ln
        end
        local p = 1
        while true do
            local a = string.find(ln, "|[cr]", p)
            if not a then
                break
            end
            if string.sub(ln, a, a + 1) == "|c" then
                local code = string.match(ln, "^|c%x%x%x%x%x%x%x%x", a)
                if code then
                    cur = code
                    p = a + 10
                else
                    p = a + 2
                end
            else
                cur = nil
                p = a + 2
            end
        end
    end
end

-- display lines for a text block in the current (or a forced) mode
function T.Lines(text, width, size, mode, target)
    mode = mode or T.Mode()
    size = size or T.Size()
    text = T.Clean(text)
    local out = {}
    if mode == 3 then
        local wrapped = T.Wrap(text, width or 260, size, target)
        carry_colors(wrapped)
        for _, ln in ipairs(wrapped) do
            out[#out + 1] = (ln == "") and " " or Shape.line(ln)
        end
    else
        for para in string.gmatch(text .. "\n", "([^\n]*)\n") do
            out[#out + 1] = T.ShapeLine(para, mode)
        end
    end
    return out
end

-- ------------------------------------------------------- UI font strings
local registry = setmetatable({}, { __mode = "k" })

-- fs.wfaSize / fs.wfaMode / fs.wfaJustify may be set by the caller
function T.Set(fs, text, width)
    fs.wfaText, fs.wfaWidth = text or "", width
    registry[fs] = true
    local size = fs.wfaSize or T.Size()
    local mode = fs.wfaMode or T.Mode()
    fs:SetFont(F.FONT, size, F.Flags())
    if width and width >= 40 then
        fs:SetWidth(width)
    end
    local w = width or fs:GetWidth()
    if not F.Usable(w) or type(w) ~= "number" or w < 40 then
        w = 260
    end
    -- lane-b16: word wrap stays ON in every mode. In mode 3 the pre-wrapped
    -- block goes into ONE font string as "\n"-joined lines - with wrap off the
    -- client draws only the first line and ellipsizes it (the quest pane "...",
    -- owner screenshot 6 Nov; the b12 width theory was wrong). Our lines are
    -- wrapped at 4px under the width (inbox/29 C: the pre-wrap must measure
    -- with the SAME size as the font string and the width = GetWidth() - 4),
    -- so the client must never re-wrap them - but it must be free to RENDER
    -- the line breaks. Non-space wrap stays off (never break inside a word).
    fs:SetWordWrap(true)
    fs:SetNonSpaceWrap(false)
    -- lane-b12/inbox-29-C: wrap 4px inside the width, measured on the target
    -- string itself; if the real string STILL misbehaves, re-wrap at -6%
    -- steps, max 4 tries (same loop as the b12 IsTruncated guard).
    local wrap = math.max(w - 4, 40)
    local lines = T.Lines(fs.wfaText, wrap, size, mode, fs)
    fs:SetText(table.concat(lines, "\n"))
    if mode == 3 then
        local tries = 0
        -- two ways the client can disagree with our pre-wrap:
        --   IsTruncated  - a line was cut (should not happen with wrap on)
        --   GetNumLines > produced - the client RE-wrapped a line that was
        --   wider than the string (that scrambles our manual RTL order)
        -- Brain 59: both read through rewrapped() (secret-safe)
        while tries < 4 and rewrapped(fs, #lines) do
            wrap = wrap * 0.94
            tries = tries + 1
            lines = T.Lines(fs.wfaText, wrap, size, mode, fs)
            fs:SetText(table.concat(lines, "\n"))
        end
    end
    fs:SetJustifyH(fs.wfaJustify or "RIGHT")
end

function T.RefreshAll()
    for fs in pairs(registry) do
        if fs.wfaText then
            T.Set(fs, fs.wfaText, fs.wfaWidth)
        end
    end
    F:Fire("text")
end

-- 51-B (Brain review): a string that ALREADY went through the shaper - the
-- room preview mirrors the engine's own tooltip output line by line. It is
-- set as is (re-shaping shaped text scrambles it) and is never re-set by
-- RefreshAll (wfaText cleared: a pooled string that once held SetFa text
-- must not snap back to that stale text on the next refresh).
function T.SetShaped(fs, text)
    fs.wfaText = nil
    fs:SetText(text)
end

-- ---------------------------------------------------------------- tooltip
-- Lines we add get our font; the line objects are reused by the next tooltip,
-- so the original font is restored when the tooltip is cleared.
-- inbox/29 C: the line spacing (line gap) of every multi-line Persian string
-- we set: floor(size * 0.45 + 0.5) (inbox/44 D, was 0.55). Recorded and restored on clear like the
-- font (restore() below), so a reused tooltip string comes out 100% vanilla.
function T.Spacing(size)
    -- inbox/44 D: 0.45 of the size (was 0.55) - the Vazirmatn small sizes
    -- read better with the tighter leading
    return math.floor((size or T.Size()) * 0.45 + 0.5)
end

local function restore(tt)
    local list = tt.wfaFonts
    if list then
        for i = #list, 1, -1 do
            local r = list[i]
            -- inbox/27 in-place records also carry the original TEXT and the
            -- original font OBJECT: a spell / unit tooltip that reuses the same
            -- font string must look 100% vanilla after the clear.
            if r.text ~= nil then
                pcall(r.fs.SetText, r.fs, r.text)
            end
            if r.font then
                pcall(r.fs.SetFont, r.fs, r.font, r.size, r.flags or "")
            end
            if r.fobj then
                pcall(r.fs.SetFontObject, r.fs, r.fobj)
            end
            if r.justify then
                pcall(r.fs.SetJustifyH, r.fs, r.justify)
            end
            if r.spacing then
                pcall(r.fs.SetSpacing, r.fs, r.spacing)
            end
            list[i] = nil
        end
    end
    local x = tt.wfaX -- the glued box of lines (T.TipLine past the tooltip's own strings)
    if x then
        for i = 1, (x.n or 0) do
            x.lines[i]:Hide()
        end
        x.n = 0
        x:Hide()
    end
    tt.wfaSeen = nil
    tt.wfaKey = nil
    tt.wfaOurs = nil -- Brain 59: the post-layout re-wrap records (T.TipRecheck)
    tt.wfaAdded = nil -- rc9: the lines TipLine added
    tt.wfaFitPend = nil
    tt.wfaFitPass = nil
    tt.wfaFitKey = nil
    tt.wfaFitting = nil
    tt.wfaFitHeightOnly = nil
end

-- 18 Dec (the owner: item tooltip Persian lines as diamonds, Goretusk Liver
-- under Vendor/Auction lines; the same on other addons' tooltip lines).
-- Lines we write get Vazirmatn in TipSet/TipLine/extra_add, but a line can
-- still end up Persian in the game font: another addon adds or rewrites it
-- after us (Questie quest lines under an item, vendor/auction addons, a
-- guide addon), or a later Show/SetFontObject resets the font object.
-- Central guard: every tooltip string that CONTAINS Persian/Arabic text and
-- is not already Vazirmatn gets Vazirmatn, whoever wrote it. Text only:
-- no Show, no resize, secret text (combat) is skipped unread.
local function fa_font_guard(tt)
    local name = tt.GetName and tt:GetName()
    local function fix(fs, side)
        if not fs or not fs.GetText then
            return
        end
        local ok, txt = pcall(fs.GetText, fs)
        if not ok or not F.Usable(txt) or type(txt) ~= "string"
            or not string.find(txt, "[\216-\219\239]") then
            return
        end
        local okf, font, size, flags = pcall(fs.GetFont, fs)
        if okf and font == F.FONT then
            return
        end
        tt.wfaFonts = tt.wfaFonts or {}
        local seen = tt.wfaSeen
        if not seen then
            seen = {}
            tt.wfaSeen = seen
        end
        if not seen[fs] then
            seen[fs] = true
            local ofont, osize, oflags = F.GameFontTriple(fs)
            table.insert(tt.wfaFonts, {
                fs = fs, font = ofont, size = osize, flags = oflags,
                fobj = (fs.GetFontObject and fs:GetFontObject()) or nil,
                justify = fs:GetJustifyH(),
                spacing = fs.GetSpacing and fs:GetSpacing() or nil,
            })
        end
        local sz = (F.Usable(size) and type(size) == "number" and size > 4) and size or T.Size()
        pcall(fs.SetFont, fs, F.FONT, sz, (type(flags) == "string" and flags) or F.Flags())
        if fs.SetSpacing then
            pcall(fs.SetSpacing, fs, T.Spacing(sz))
        end
        if side == "Left" then
            pcall(fs.SetJustifyH, fs, "RIGHT")
        end
    end
    if type(name) == "string" then
        local okn, n = pcall(tt.NumLines, tt)
        if okn and F.Usable(n) and type(n) == "number" then
            for i = 1, math.min(n, 40) do
                fix(_G[name .. "TextLeft" .. i], "Left")
                fix(_G[name .. "TextRight" .. i], "Right")
            end
        end
    end
    local x = tt.wfaX
    if x then
        for i = 1, (x.n or 0) do
            fix(x.lines[i], "Left")
        end
    end
end
T.TipFontGuard = fa_font_guard

local function hook_tooltip(tt)
    if tt.wfaHooked or not tt.HookScript then
        return
    end
    tt.wfaHooked = true
    pcall(tt.HookScript, tt, "OnTooltipCleared", restore)
    pcall(tt.HookScript, tt, "OnHide", restore)
    -- item tooltips never reach T.Done (items stay English), and other
    -- addons add their Persian lines after Show: guard now and twice more
    -- shortly after, so late lines are caught too
    -- 18 Dec sixth test (the owner, Ice Shards talent: a huge empty rectangle
    -- under the text, and not only there): tooltips that never reach T.Done
    -- (item tooltips, another addon's Persian lines) were never fitted at
    -- all, so they kept the English frame size around shorter Persian text.
    -- Any shown tooltip that contains Persian text is fitted now. A tooltip
    -- with a money frame keeps its width (the money row is laid out by the
    -- game) and only its height is tightened.
    local function maybe_fit(self)
        if not T.TipFitSoon or (InCombatLockdown and InCombatLockdown()) then
            return
        end
        local nm = self.GetName and self:GetName()
        if type(nm) ~= "string" then
            return
        end
        local mf = _G[nm .. "MoneyFrame"]
        self.wfaFitHeightOnly = (mf and mf.IsShown and mf:IsShown()) or nil
        local okn, nn = pcall(self.NumLines, self)
        if not okn or not F.Usable(nn) or type(nn) ~= "number" then
            return
        end
        for i = 1, math.min(nn, 40) do
            for _, side in ipairs({ "Left", "Right" }) do
                local fs = _G[nm .. "Text" .. side .. i]
                local txt = fs and fs.GetText and fs:GetText()
                if F.Usable(txt) and type(txt) == "string"
                    and string.find(txt, "[\216-\219\239]") then
                    T.TipFitSoon(self)
                    return
                end
            end
        end
    end
    pcall(tt.HookScript, tt, "OnShow", function(self)
        pcall(fa_font_guard, self)
        pcall(maybe_fit, self)
        if F.After then
            F.After(0.05, function()
                if self.IsShown and self:IsShown() then
                    pcall(fa_font_guard, self)
                    pcall(maybe_fit, self)
                end
            end)
            F.After(0.25, function()
                if self.IsShown and self:IsShown() then
                    pcall(fa_font_guard, self)
                    pcall(maybe_fit, self)
                end
            end)
        end
    end)
    pcall(tt.HookScript, tt, "OnSizeChanged", function(self)
        if self.wfaX and (self.wfaX.n or 0) > 0 and T.TipExtraLayout then
            T.TipExtraLayout(self)
        end
    end)
end

-- true when this content was not added to this tooltip yet
function T.Once(tt, key)
    hook_tooltip(tt)
    if tt.wfaKey == key and tt.wfaLines and tt:NumLines() >= tt.wfaLines then
        return false
    end
    tt.wfaKey = key
    return true
end

-- 1.2.3 (the owner 28 Nov: "sometimes the text is not completely inside the window"): the game sizes a tooltip when it
-- is shown, from the English it had then. Our Persian is rewritten after that and can be taller (a line more) or have
-- a word wider than its box, so the last line fell out of the frame. One moment after the layout the lowest text line
-- and the widest string are measured; a tooltip that is too small is made as big as its text needs. Never in a fight,
-- never on a tooltip of a protected frame (action bars), nothing is written when the text already fits.
local function fit_num(v)
    return (F.Usable(v) and type(v) == "number") and v or nil
end

-- 18 Dec (the owner: Persian text runs out of the tooltip frame in many places,
-- Might of Stormwind aura: lines wider than the box, the duration line below it).
-- Three holes in the old fit: it returned at once for a protected owner (buff and
-- action buttons, exactly the aura/spell tooltips), it compared GetStringWidth
-- with the font string width (the client can answer the capped box width, or a
-- secret), and it only grew the frame, never re-wrapped our lines to the frame
-- the game actually laid out. Now the widest line is measured on the measurer
-- with the string's own font, our recorded lines are re-wrapped to the real
-- interior width, and only then is the frame grown for what still does not fit
-- (a single long word, an English line) and for the extra height. Resizing only:
-- no Show, never in combat (the 1075 taint lesson).
--
-- 18 Dec, second test (the owner: it glitches when the mouse is on an action bar
-- spell, and the aura duration line still sits below the frame): the fit ran on
-- a 0.03 s timer, but the game rebuilds an action bar tooltip every 0.2 s at the
-- English size, so every rebuild drew the last Persian line below the frame for
-- two frames and then jumped when the timer grew it. And the height came only
-- from the lowest line's GetBottom, which can still be the pre-rewrap anchor
-- position on the pass that re-wraps, so an aura tooltip that never rebuilds
-- kept its duration line outside once the recheck passes ran out. Now:
--   * T.Done fits SYNCHRONOUSLY, in the same hook execution that rewrote the
--     text and before the tooltip is drawn, so a rebuild is never seen at the
--     English size. One timer verification pass remains for layout that only
--     settles a frame later, and it only ever grows.
--   * The settled size is cached per tooltip content (all line texts + font
--     size + mode) and restored synchronously on the next rebuild or hover, so
--     the size is stable and idempotent: fitting the same content again makes
--     no change. The cache only grows per content, never shrinks, which is
--     the hysteresis that stops grow/shrink oscillation.
--   * The height is the stack of every row (title, header rows, description,
--     and the aura dispel/duration rows, NPC rows, plain-tip rows and added
--     TipLine rows alike): each row's text height, the 2 px row gap and the
--     10+10 padding. That does not depend on anchor positions, so a following
--     line (the duration) is inside even before the game moves its anchor.
--     The lowest-line overflow check stays as a safety net under it.
--   * Re-wrap only on measured overflow, a re-entry guard, and the pass count
--     resets when the content changes. No Show, never in combat.
local fitCache, fitCacheN = {}, 0

local function fit_widest(fs, txt)
    local ff, fsz, fl = fs:GetFont()
    if not (F.Usable(ff) and type(ff) == "string" and F.Usable(fsz) and type(fsz) == "number") then
        ff, fsz, fl = F.FONT, T.Size(), ""
    end
    measure:SetFont(ff, fsz, (F.Usable(fl) and type(fl) == "string") and fl or "")
    local widest = 0
    for ln in string.gmatch(txt, "[^\n]+") do
        measure:SetText(ln)
        local lw = fit_num(measure:GetStringWidth())
        if lw and lw > widest then
            widest = lw
        end
    end
    return widest
end

-- the text height of one font string, measured on the measurer at the
-- interior width the frame will actually have. 18 Dec sixth test: the old
-- measure was the font string's own GetStringHeight, which answers for the
-- box the game laid out around the ENGLISH text (taller, wrapped at the
-- English width), so the stack kept the English height and the frame kept
-- a huge empty rectangle under shorter Persian text (Ice Shards talent,
-- and every tooltip kind the same way). The measurer at the final width
-- wraps English lines exactly as they will draw and counts pre-wrapped
-- Persian lines as they are. A floor from the line count keeps spacing
-- the client leaves out.
local function fit_text_h(fs, txt, interior)
    local ff, fsz, fl = fs:GetFont()
    if not (F.Usable(ff) and type(ff) == "string" and F.Usable(fsz) and type(fsz) == "number" and fsz > 0) then
        ff, fsz, fl = F.FONT, T.Size(), ""
    end
    local lines = 1
    for _ in string.gmatch(txt, "\n") do
        lines = lines + 1
    end
    local spacing = fit_num(fs.GetSpacing and fs:GetSpacing()) or 0
    local floorH = lines * fsz * 0.85 + (lines - 1) * spacing
    measure:SetFont(ff, fsz, (F.Usable(fl) and type(fl) == "string") and fl or "")
    measure:SetSpacing(spacing)
    measure:SetWidth(math.max(interior or 1000, 40))
    measure:SetWordWrap(true)
    measure:SetText(txt)
    local sh = fit_num(measure:GetStringHeight())
    measure:SetWordWrap(false)
    measure:SetWidth(0)
    measure:SetSpacing(0)
    if sh and sh > floorH then
        return sh
    end
    return floorH
end

local function fit_now(tt)
    tt.wfaFitPend = nil
    if tt.wfaFitting then
        return false -- our own resize must never re-enter the fit
    end
    local name = tt.GetName and tt:GetName()
    if type(name) ~= "string" or not (tt.IsShown and tt:IsShown()) then
        return false
    end
    if InCombatLockdown and InCombatLockdown() then
        return false
    end
    local tl, tb, tw, th = fit_num(tt:GetLeft()), fit_num(tt:GetBottom()), fit_num(tt:GetWidth()), fit_num(tt:GetHeight())
    if not (tl and tb and tw and th) or tw < 60 then
        return false
    end
    tt.wfaFitting = true
    local changed = false
    -- the content key: every line text as rewritten, so a rebuild of the same
    -- tooltip hits the same settled size and a different spell never does
    local n = fit_num(tt:NumLines()) or 0
    local parts = { tostring(T.Size()), tostring(T.Mode()) }
    for i = 1, n do
        for _, side in ipairs({ "Left", "Right" }) do
            local fs = _G[name .. "Text" .. side .. i]
            local txt = fs and fs.GetText and fs:GetText()
            parts[#parts + 1] = (F.Usable(txt) and type(txt) == "string") and txt or ""
        end
    end
    local key = table.concat(parts, "\1")
    if tt.wfaFitKey ~= key then
        tt.wfaFitKey = key
        tt.wfaFitPass = 0
    end
    -- restore the settled size for this content before anything is drawn:
    -- the game just rebuilt the tooltip at the English size
    local cached = fitCache[key]
    if cached then
        -- exact restore for stability on rebuilds. The recompute below
        -- measures the text itself and tightens the cache, so a settled
        -- size can shrink as well as grow: the old grow-only width (1085)
        -- is gone because the line boxes are resized with the frame now,
        -- which is what clipped right-justified Persian in 1083.
        if math.abs(cached.w - tw) > 1 then
            tt:SetWidth(cached.w)
            tw = cached.w
            changed = true
        end
        if math.abs(cached.h - th) > 1 then
            tt:SetHeight(cached.h)
            th = cached.h
            changed = true
        end
    end
    -- the interior the text may use: 10 px padding each side. 18 Dec third
    -- test: growing a narrow box by up to 140 px and then only ever growing
    -- left the Might of Stormwind frame stretched with huge empty space.
    -- The wrap width is now fixed (the TipSet width), independent of the
    -- frame the game gave us, and the frame is set EXACTLY to the widest
    -- measured line plus padding below, shrinking as well as growing.
    local wrapW = T.Size() * 22 * 0.94
    -- re-wrap the lines we rewrote only when a line really is wider than the
    -- interior (measured): re-wrapping on the recorded wrap width alone made
    -- every rebuild change the text again
    local ours = tt.wfaOurs
    local rewrapped = false
    if ours and T.Mode() == 3 then
        local wrap = wrapW
        for fs, o in pairs(ours) do
            local okt, cur = pcall(fs.GetText, fs)
            if okt and F.Usable(cur) and cur == o.set then
                local widest = fit_widest(fs, cur)
                if widest > wrap + 1 then
                    local lines = T.Lines(o.text, wrap, T.Size(), nil, fs)
                    o.set, o.n, o.wrap = table.concat(lines, "\n"), #lines, wrap
                    fs:SetText(o.set)
                    rewrapped = true
                    T.WrapMemoPut(o.text, wrap)
                    changed = true
                end
            end
        end
    end
    -- re-read the rect after our own resizes, then measure every row: the
    -- stack height counts the duration and every other following line even
    -- when its anchor has not moved yet
    tl = fit_num(tt:GetLeft()) or tl
    tb = fit_num(tt:GetBottom()) or tb
    tw = fit_num(tt:GetWidth()) or tw
    th = fit_num(tt:GetHeight()) or th
    local lowest, needW = nil, 0
    local rowsData, lastContent = {}, 0
    for i = 1, n do
        local row = { sides = {} }
        for _, side in ipairs({ "Left", "Right" }) do
            local fs = _G[name .. "Text" .. side .. i]
            if fs and fs.IsShown and fs:IsShown() then
                local txt = fs:GetText()
                if F.Usable(txt) and type(txt) == "string" and string.find(txt, "%S") then
                    local b, sh = fit_num(fs:GetBottom()), fit_num(fs:GetStringHeight())
                    if b and sh then
                        local fh = fit_num(fs:GetHeight()) or sh
                        local textBottom = (sh > fh) and (b - (sh - fh)) or b
                        if not lowest or textBottom < lowest then
                            lowest = textBottom
                        end
                    end
                    -- 18 Dec seventh test (Frost Nova: "25 sec cooldown"
                    -- ran out of the frame and Rank was clipped): the
                    -- measurer can under-read an English right-column line
                    -- (its font is the game font, not ours), so the width
                    -- need also takes the client's own string width.
                    local widest = fit_widest(fs, txt)
                    local cw = fit_num(fs.GetStringWidth and fs:GetStringWidth())
                    if cw and cw > widest then
                        widest = cw
                    end
                    row.sides[#row.sides + 1] = {
                        fs = fs, side = side, txt = txt,
                        widest = widest,
                    }
                end
            end
        end
        rowsData[i] = row
        if #row.sides > 0 then
            lastContent = i
        end
    end
    -- width the text needs: a line that wraps (it has spaces and is wider
    -- than the wrap width) needs the wrap width, not its unwrapped width;
    -- a row with a right side needs both sides plus the gap, always, so an
    -- English cooldown or range line and the Rank title never overflow.
    -- 18 Dec seventh test (Polymorph: the frame shrank so narrow that the
    -- Persian description fell to one word per line): a tooltip with a
    -- long Persian description keeps at least the wrap width the text was
    -- wrapped at. Shrinking below the wrap width is what made the client
    -- re-wrap shaped lines word by word. Short tooltips still shrink
    -- tight, so the empty rectangle from the sixth test stays gone.
    local hasWrapDesc = false
    for i = 1, lastContent do
        local row, rowW = rowsData[i], 0
        if #row.sides > 1 then
            for _, s in ipairs(row.sides) do
                rowW = rowW + math.min(s.widest, wrapW)
            end
            rowW = rowW + 24
        elseif #row.sides == 1 then
            local s = row.sides[1]
            rowW = s.widest
            if rowW > wrapW and string.find(s.txt, "%s") then
                rowW = wrapW
            end
            if string.find(s.txt, "[\216-\219\239]")
                and (string.find(s.txt, "\n") or #s.txt > 90 or s.widest > wrapW * 0.6) then
                hasWrapDesc = true
            end
        end
        if rowW > needW then
            needW = rowW
        end
    end
    if hasWrapDesc and needW < wrapW then
        needW = wrapW
    end
    local finalW, finalH = tw, th
    if needW > 0 and not tt.wfaFitHeightOnly then
        -- widest needed line with the 6 percent measurer safety factor
        -- plus padding, shrinking as well as growing, never clipping and
        -- never below the readable wrap width for a long description
        local minW = hasWrapDesc and math.ceil(wrapW * 1.06 + 28) or 160
        finalW = math.ceil(math.min(math.max(needW * 1.06 + 28, minW), 480))
    end
    local interiorF = math.max(finalW - 20, 60)
    local stack, rows = 0, 0
    local blankH = T.Size() * 0.85 + 2
    for i = 1, lastContent do
        local row, rowH = rowsData[i], 0
        if #row.sides == 0 then
            rowH = blankH -- a blank row between content keeps its gap
        else
            for _, s in ipairs(row.sides) do
                s.h = fit_text_h(s.fs, s.txt, interiorF)
                if s.h > rowH then
                    rowH = s.h
                end
            end
        end
        row.h = rowH
        rows = rows + 1
        stack = stack + rowH
    end
    local neededH = nil
    if rows > 0 then
        neededH = math.ceil(stack + 2 * (rows - 1) + 20)
        finalH = neededH
    end
    -- lowest-line safety net, only when the stack does not already say the
    -- frame is taller than the text (a stale anchor under a tall frame is
    -- not overflow), capped, with the old hysteresis against creep
    local overflow = (lowest and lowest < tb + 6) and (tb + 10 - lowest) or 0
    if overflow > 0 and (not neededH or neededH >= th - 2)
        and not (cached and cached.overflow and overflow <= cached.overflow + 2 and th >= cached.h - 1) then
        local overflowH = th + math.ceil(math.min(overflow, 36))
        if overflowH > finalH then
            finalH = overflowH
        end
    end
    -- resize the line boxes themselves to the measured text: following
    -- rows anchor under the box above, so a box left at the English size
    -- keeps English gaps inside the frame and pushes the last lines down
    -- (the empty rectangle). Trailing blank/reserved rows collapse.
    for i = 1, n do
        local row = rowsData[i]
        if i <= lastContent and row and #row.sides > 0 then
            for _, s in ipairs(row.sides) do
                pcall(s.fs.SetHeight, s.fs, s.h or row.h)
                if s.side == "Left" and #row.sides == 1 then
                    pcall(s.fs.SetWidth, s.fs, interiorF)
                elseif s.side == "Left" then
                    local rw = 0
                    for _, o in ipairs(row.sides) do
                        if o.side == "Right" then
                            rw = math.ceil(o.widest * 1.06 + 8)
                        end
                    end
                    pcall(s.fs.SetWidth, s.fs, math.max(interiorF - rw - 24, 40))
                elseif s.widest and s.widest > 0 then
                    pcall(s.fs.SetWidth, s.fs, math.ceil(s.widest * 1.06 + 8))
                end
            end
        elseif i <= lastContent and row then
            local fs = _G[name .. "TextLeft" .. i]
            if fs then
                pcall(fs.SetHeight, fs, blankH)
            end
        elseif i > lastContent then
            for _, side in ipairs({ "Left", "Right" }) do
                local fs = _G[name .. "Text" .. side .. i]
                if fs then
                    pcall(fs.SetHeight, fs, 1)
                end
            end
        end
    end
    if math.abs(finalW - tw) > 1 then
        tt:SetWidth(finalW)
        changed = true
    else
        finalW = tw
    end
    if math.abs(finalH - th) > 1 then
        tt:SetHeight(finalH)
        changed = true
    else
        finalH = th
    end
    -- remember the settled tight size for this content, exactly
    if cached then
        cached.w = finalW
        cached.h = finalH
        if needW > (cached.needW or 0) then
            cached.needW = needW
        end
        if overflow > (cached.overflow or 0) then
            cached.overflow = overflow
        end
    else
        if fitCacheN >= 128 then
            fitCache, fitCacheN = {}, 0
        end
        fitCache[key] = { w = finalW, h = finalH, needW = needW, overflow = overflow }
        fitCacheN = fitCacheN + 1
    end
    tt.wfaFitting = nil
    -- one verification pass after the game lays the tooltip out again (aura
    -- refresh, anchor moves): it can only grow, and what it grows is cached,
    -- so the next rebuild applies it synchronously and nothing jumps
    tt.wfaFitPass = (tt.wfaFitPass or 0) + 1
    if changed and tt.wfaFitPass < 3 then
        T.TipFitSoon(tt, true)
    end
    return changed
end
T.TipFit = fit_now

function T.TipFitSoon(tt, force)
    if (tt.wfaFitPend and not force) or not F.After then
        return
    end
    tt.wfaFitPend = true
    F.After(0.03, function()
        local ok = pcall(fit_now, tt)
        if not ok then
            tt.wfaFitPend = nil
            tt.wfaFitting = nil
        end
    end)
end

function T.Done(tt)
    pcall(fa_font_guard, tt)
    tt.wfaLines = tt:NumLines()
    -- fit now, in the hook that rewrote the text and before the tooltip is
    -- drawn: a timer fit left every 0.2 s action bar rebuild drawn at the
    -- English size for two frames, which is the glitch the owner filmed.
    -- The timer pass stays as one verification for layout that settles late
    -- (and for a tooltip that was not shown yet when Done ran).
    pcall(fit_now, tt)
    T.TipFitSoon(tt)
end
local function style(tt, side)
    hook_tooltip(tt)
    local name = tt:GetName()
    if not name then
        return
    end
    local fs = _G[name .. "Text" .. side .. tt:NumLines()]
    if not fs then
        return
    end
    tt.wfaFonts = tt.wfaFonts or {}
    local font, size, flags = F.GameFontTriple(fs)
    table.insert(tt.wfaFonts, { fs = fs, font = font, size = size, flags = flags, justify = fs:GetJustifyH(), spacing = fs.GetSpacing and fs:GetSpacing() or nil })
    fs:SetFont(F.FONT, T.Size(), F.Flags())
    -- inbox/29 C: the same line gap on the spell/talent (TipLine) strings
    fs:SetSpacing(T.Spacing(T.Size()))
    if side == "Left" then
        fs:SetJustifyH("RIGHT")
    end
end

-- 1.1.6 taint fix (the owner's block report: the scan named GameTooltipTextLeft7/8 and
-- MultiBar6Button1.action as tainted by WoWFA). The client creates a tooltip's line strings
-- on demand: AddLine past the last existing one creates NEW GLOBALS (GameTooltipTextLeftN /
-- RightN). Created from our code they stay tainted for the whole session, and the action
-- bars' secure tooltip code reads them in combat -> "MultiBar...:SetShown() blocked". So a
-- line goes into a NAMED game tooltip only when its strings already exist; past that our
-- lines go into a plain box of ours glued under the tooltip (same font), never a new global.
local function can_add(tt)
    local name = tt.GetName and tt:GetName()
    if type(name) ~= "string" or string.find(name, "^WoWFA") then
        return true -- unnamed (no globals) or our own tooltips (preview, scan)
    end
    local n = (tt.NumLines and tt:NumLines()) or 0
    if type(n) ~= "number" then
        return false
    end
    return _G[name .. "TextLeft" .. (n + 1)] ~= nil and _G[name .. "TextRight" .. (n + 1)] ~= nil
end
T.TipCanAdd = can_add

local function extra_layout(tt)
    pcall(fa_font_guard, tt)
    local x = tt.wfaX
    if not x then
        return
    end
    if (x.n or 0) == 0 then
        x:Hide()
        return
    end
    local w = tonumber(tt.GetWidth and tt:GetWidth()) or 0
    for i = 1, x.n do
        local fs = x.lines[i]
        local txt = fs:GetText()
        local sw = (F.Usable(txt) and type(txt) == "string") and fit_widest(fs, txt) or 0
        if sw + 20 > w then
            w = sw + 20
        end
    end
    w = math.max(w, 120)
    local y = -6
    for i = 1, x.n do
        local fs = x.lines[i]
        fs:ClearAllPoints()
        fs:SetWidth(w - 20)
        fs:SetPoint("TOPLEFT", x, "TOPLEFT", 10, y)
        y = y - ((tonumber(fs:GetStringHeight()) or 14) + 2)
    end
    local h = -y + 4
    x:SetSize(w, h)
    x:ClearAllPoints()
    local bottom = tonumber(tt.GetBottom and tt:GetBottom())
    if bottom and bottom < h + 4 then
        x:SetPoint("BOTTOMLEFT", tt, "TOPLEFT", 0, -1) -- no room under it: above
    else
        x:SetPoint("TOPLEFT", tt, "BOTTOMLEFT", 0, 1)
    end
    pcall(x.SetScale, x, tonumber(tt.GetScale and tt:GetScale()) or 1)
    x:Show()
end
T.TipExtraLayout = extra_layout

local function extra_add(tt, text, color, size)
    local x = tt.wfaX
    if not x then
        x = CreateFrame("Frame", nil, UIParent)
        x:SetFrameStrata("TOOLTIP")
        local bg = x:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.02, 0.02, 0.04, 0.92)
        x.lines = {}
        x.n = 0
        x:Hide()
        tt.wfaX = x
    end
    x.n = x.n + 1
    local fs = x.lines[x.n]
    if not fs then
        fs = x:CreateFontString(nil, "OVERLAY")
        x.lines[x.n] = fs
    end
    fs:SetFont(F.FONT, size, F.Flags())
    fs:SetSpacing(T.Spacing(size))
    fs:SetJustifyH("RIGHT")
    fs:SetWordWrap(true)
    fs:SetNonSpaceWrap(false)
    fs:SetTextColor(color[1], color[2], color[3])
    fs:SetText(text)
    fs:Show()
    extra_layout(tt)
end

function T.TipLine(tt, text, color, wrapWidth)
    color = color or F.C.text
    hook_tooltip(tt)
    local mode = T.Mode()
    local size = T.Size()
    -- lane-b12: tooltips keep size*22 as the width, but with the same 94%
    -- safety margin so the shaped lines never come out wider than the line
    local wrap = (wrapWidth or (size * 22)) * 0.94
    local ttw = fit_num(tt.GetWidth and tt:GetWidth())
    if tt.IsShown and tt:IsShown() and ttw and ttw >= 120 then
        wrap = math.min(wrap, ttw - 24)
    end
    -- rc9: the same long line is never added twice to one tooltip content (the
    -- owner saw talent descriptions twice in Persian); reset when the tooltip clears
    local seen = tt.wfaAdded
    if not seen then
        seen = {}
        tt.wfaAdded = seen
    end
    if #text >= 14 then
        if seen[text] then
            return
        end
        seen[text] = true
    end
    for _, ln in ipairs(T.Lines(text, wrap, size, mode)) do
        if can_add(tt) then
            tt:AddLine(ln, color[1], color[2], color[3], mode ~= 3)
            style(tt, "Left")
        else
            extra_add(tt, ln, color, size)
        end
    end
end

-- "left\tright" pairs: Persian reads right to left, so the first part goes right
function T.TipPair(tt, first, second, color)
    color = color or F.C.text
    local mode = T.Mode()
    hook_tooltip(tt)
    if not can_add(tt) then
        extra_add(tt, T.ShapeLine(T.Clean(second), mode) .. "    " .. T.ShapeLine(T.Clean(first), mode), color, T.Size())
        return
    end
    tt:AddDoubleLine(T.ShapeLine(T.Clean(second), mode), T.ShapeLine(T.Clean(first), mode), color[1], color[2], color[3], color[1], color[2], color[3])
    style(tt, "Left")
    style(tt, "Right")
end

-- 1.1.6 (the owner: an NPC yell in the chat showed "سوی شهر برایت خبر آورده ام" on the first
-- line and "از آن" under it - the start of the sentence went to the end): a chat window wraps
-- a long line by itself, left to right, and a shaped (visual order) Persian line wrapped that
-- way reads last-part-first. So a chat line is wrapped HERE, by our own measure at the
-- window's width and font size, every line shaped on its own (T.Lines, the tooltip rule). A
-- text that does not fit after the "Name says:" prefix (prefixLen letters) starts on its
-- own line. frame = the chat window (nil: a 420 px default).
function T.ChatText(text, frame, prefixLen)
    local mode = T.Mode()
    local w, size = 420, 14
    if frame then
        local okw, fw = pcall(frame.GetWidth, frame)
        if okw and F.Usable(fw) and type(fw) == "number" and fw > 60 then
            w = fw
        end
        local okf, _, fsz = pcall(frame.GetFont, frame)
        if okf and F.Usable(fsz) and type(fsz) == "number" and fsz > 4 then
            size = fsz
        end
    end
    local avail = (w - 12) * 0.94
    local pre = (tonumber(prefixLen) or 0) * size * 0.5
    local one = T.Lines(text, math.max(80, avail - pre), size, mode)
    if type(one) ~= "table" or #one <= 1 then
        return (type(one) == "table" and one[1]) or T.ShapeLine(text, mode)
    end
    local lines = T.Lines(text, avail, size, mode)
    return (pre > 0 and "\n" or "") .. table.concat(lines, "\n")
end

-- 18 Dec fifth test (the owner, Arcane Intellect in combat): out of combat
-- T.Done fits the frame to the Persian text, in combat the fit must not run
-- (taint), so the frame stays at the English size and a line wrapped for the
-- fitted frame runs past the right edge. In combat, and on the secret-text
-- replay while casting, the text is wrapped to the frame the game actually
-- laid out instead: the interior width with the same 6 percent safety
-- margin the measurer needs. Text only, no resize, no Show.
local function tip_frame_wrap(tt, size)
    local tw = fit_num(tt and tt.GetWidth and tt:GetWidth())
    if tw and tw >= 120 then
        return math.max((tw - 20) * 0.94, 60)
    end
    -- frame width unreadable (secret in combat): a conservative wrap well
    -- under the fitted width still lands inside an English-sized frame
    return (size or T.Size()) * 19 * 0.94
end

-- inbox/27 (0.6.0): IN-PLACE tooltip replacement - rewrite an EXISTING tooltip
-- font string with Persian text instead of adding lines under it. The touched
-- font string keeps its live colour (never re-coloured) and its original
-- text / font object / font file+size+flags / justify are recorded ONCE and
-- restored by the shared OnTooltipCleared/OnHide restore above. Font-string
-- text only - no frame creation (the restore list is plain tables).
--   width = the wrap width for T.Lines (mode 3 pre-wraps, modes 1/2 shape per
--   paragraph); side "Left" strings justify RIGHT (Persian reads right-to-left,
--   same rule as the additive lines in style()).
function T.TipSet(tt, fs, text, width, side, fam)
    hook_tooltip(tt)
    tt.wfaFonts = tt.wfaFonts or {}
    local seen = tt.wfaSeen
    if not seen then
        seen = {}
        tt.wfaSeen = seen
    end
    if not seen[fs] then
        seen[fs] = true
        local font, size, flags = F.GameFontTriple(fs)
        table.insert(tt.wfaFonts, {
            fs = fs,
            text = fs:GetText(),
            font = font,
            size = size,
            flags = flags,
            fobj = (fs.GetFontObject and fs:GetFontObject()) or nil,
            justify = fs:GetJustifyH(),
            spacing = fs.GetSpacing and fs:GetSpacing() or nil,
        })
    end
    local size = T.Size()
    fs:SetFont(F.FONT, size, F.Flags(fam))
    -- inbox/29 C: the same line gap on the multi-line in-place strings
    fs:SetSpacing(T.Spacing(size))
    fs:SetWordWrap(true)
    fs:SetNonSpaceWrap(false)
    local wrap = (width or (size * 22)) * 0.94
    if T.Mode() == 3 then
        wrap = T.WrapMemoGet(text, wrap) -- Brain 63: start from the wrap that fitted last time
    end
    -- in combat the frame cannot be fitted to the text (fit_now returns at
    -- once, the taint lesson), so wrap to the English-sized frame the game
    -- laid out or the Persian line runs past its right edge (18 Dec)
    local combatWrap = nil
    if InCombatLockdown and InCombatLockdown() then
        combatWrap = tip_frame_wrap(tt, size)
        if combatWrap and combatWrap < wrap then
            wrap = combatWrap
        else
            combatWrap = nil
        end
    end
    local lines = T.Lines(text, wrap, size, nil, fs)
    fs:SetText(table.concat(lines, "\n"))
    -- lane-b16 two-signal guard (same loop as T.Set): the client must never
    -- re-wrap our pre-wrapped lines (that scrambles the manual RTL order)
    -- nor truncate them - re-wrap at -6% steps, max 4 tries.
    -- Brain 59: secret-safe (the owner's Text.lua:495 taint error)
    if T.Mode() == 3 then
        local tries = 0
        while tries < 4 and rewrapped(fs, #lines) do
            wrap = wrap * 0.94
            tries = tries + 1
            lines = T.Lines(text, wrap, size, nil, fs)
            fs:SetText(table.concat(lines, "\n"))
        end
        if tries > 0 and not combatWrap then
            -- a combat-narrow wrap must not poison the memo: out of combat
            -- the frame grows to the text again and the wide wrap is right
            T.WrapMemoPut(text, wrap)
        end
    end
    if side == "Left" then
        fs:SetJustifyH("RIGHT")
    end
    -- Brain 59: what we set, for the post-layout re-check (the tooltip sizes
    -- itself AFTER our rewrite: a narrower tooltip re-wraps a Persian line and
    -- the wrapped tail - the logical START of an RTL line - lands on a line of
    -- its own; the owner's r7 room preview showed "(4)" alone under its text)
    local ours = tt.wfaOurs
    if not ours then
        ours = setmetatable({}, { __mode = "k" })
        tt.wfaOurs = ours
    end
    ours[fs] = { text = text, wrap = wrap, n = #lines, set = table.concat(lines, "\n") }
end

-- set an ALREADY shaped Persian text (the combat cache in Spells.lua):
-- records the original like TipSet so restore() puts the string back.
-- 18 Dec fifth test: replaying the shaped text verbatim kept the wrap of
-- the fitted out-of-combat frame, so in combat (English-sized frame, no
-- resize allowed) the line ran past the right edge. When the cache also
-- holds the logical text it is re-wrapped here to the current frame
-- interior and shaped again, exactly like TipSet, so no resize is needed.
-- A shaped-only line is never re-broken (that would scramble the visual
-- order): its font is scaled down just enough to fit the frame instead.
function T.TipSetShaped(tt, fs, text, side, logical)
    hook_tooltip(tt)
    tt.wfaFonts = tt.wfaFonts or {}
    local seen = tt.wfaSeen
    if not seen then
        seen = {}
        tt.wfaSeen = seen
    end
    if not seen[fs] then
        seen[fs] = true
        local font, size, flags = F.GameFontTriple(fs)
        table.insert(tt.wfaFonts, {
            fs = fs, font = font, size = size, flags = flags,
            fobj = (fs.GetFontObject and fs:GetFontObject()) or nil,
            justify = fs:GetJustifyH(),
            spacing = fs.GetSpacing and fs:GetSpacing() or nil,
        })
    end
    local size = T.Size()
    fs:SetFont(F.FONT, size, F.Flags())
    fs:SetSpacing(T.Spacing(size))
    fs:SetWordWrap(true)
    fs:SetNonSpaceWrap(false)
    if type(logical) == "string" and logical ~= "" and T.Mode() == 3 then
        local wrap = tip_frame_wrap(tt, size)
        local lines = T.Lines(logical, wrap, size, nil, fs)
        local set = table.concat(lines, "\n")
        fs:SetText(set)
        -- the same client re-wrap guard as TipSet, secret-safe; no wrap
        -- memo write, a combat-narrow wrap must not narrow later hovers
        local tries = 0
        while tries < 4 and rewrapped(fs, #lines) do
            wrap = wrap * 0.94
            tries = tries + 1
            lines = T.Lines(logical, wrap, size, nil, fs)
            set = table.concat(lines, "\n")
            fs:SetText(set)
        end
        local ours = tt.wfaOurs
        if not ours then
            ours = setmetatable({}, { __mode = "k" })
            tt.wfaOurs = ours
        end
        ours[fs] = { text = logical, wrap = wrap, n = #lines, set = set }
    else
        local wrap = tip_frame_wrap(tt, size)
        if wrap then
            local widest = fit_widest(fs, text)
            if widest > wrap + 1 then
                local ns = math.max(8, math.floor(size * wrap / widest * 2) / 2)
                if ns < size then
                    fs:SetFont(F.FONT, ns, F.Flags())
                    fs:SetSpacing(T.Spacing(ns))
                end
            end
        end
        fs:SetText(text)
    end
    if side == "Left" then
        fs:SetJustifyH("RIGHT")
    end
end

-- Brain 59: one frame after the tooltip laid itself out, every string we
-- rewrote that the client re-wrapped after all is wrapped again, narrower.
-- Returns true when something changed (the caller re-checks once more).
function T.TipRecheck(tt)
    local ours = tt and tt.wfaOurs
    if not ours or T.Mode() ~= 3 then
        return false
    end
    local fixed = false
    for fs, o in pairs(ours) do
        local okt, cur = pcall(fs.GetText, fs)
        if okt and F.Usable(cur) and cur == o.set and rewrapped(fs, o.n) then
            local size = T.Size()
            local tries = 0
            repeat
                o.wrap = o.wrap * 0.94
                tries = tries + 1
                local lines = T.Lines(o.text, o.wrap, size, nil, fs)
                o.set, o.n = table.concat(lines, "\n"), #lines
                fs:SetText(o.set)
            until tries >= 4 or not rewrapped(fs, o.n)
            T.WrapMemoPut(o.text, o.wrap) -- Brain 63: the next refresh starts here
            fixed = true
        end
    end
    if fixed then
        -- a narrower re-wrap can make the text taller: fit in the same pass
        -- (and cache the size) instead of leaving the last line below the
        -- frame until the next rebuild
        pcall(fit_now, tt)
        T.TipFitSoon(tt)
    end
    return fixed
end

-- plain text of every line (for stale checks); secret lines are skipped
function T.TipText(tt, data)
    local parts = {}
    if data and type(data.lines) == "table" then
        for _, ln in ipairs(data.lines) do
            if F.Usable(ln.leftText) then
                parts[#parts + 1] = ln.leftText
            end
            if F.Usable(ln.rightText) then
                parts[#parts + 1] = ln.rightText
            end
        end
        if #parts > 0 then
            return parts
        end
    end
    local name = tt:GetName()
    if not name then
        return parts
    end
    for i = 1, tt:NumLines() do
        for _, side in ipairs({ "Left", "Right" }) do
            local fs = _G[name .. "Text" .. side .. i]
            local t = fs and fs:GetText()
            if F.Usable(t) and t ~= "" then
                parts[#parts + 1] = t
            end
        end
    end
    return parts
end

-- numbers in order + text with every number replaced by "#"
-- (same rule as the exporter: 12, 1.5 -> #; "5." at a sentence end keeps the dot)
-- lane-b14: live lines can carry colour escapes (|cffRRGGBB ... |r) and Unicode
-- spaces the exported EN key never has (norm_tpl strips/collapses them before
-- numbering on the Python side). Both sides must key byte-identically, so
-- NumKey normalises the same things FIRST - the |cff hex digits would else be
-- keyed as numbers. Locked by tests/forever/numkey_fixture.py (both sides in CI).
function T.NumKey(s)
    s = string.gsub(s, "|c%x%x%x%x%x%x%x%x", "")   -- |cffRRGGBB / |cAARRGGBB
    s = string.gsub(s, "|r", "")                   -- colour reset
    s = string.gsub(s, "|T.-|t", "")               -- texture/icon escapes (icon sizes)
    s = string.gsub(s, "|H.-|h", "")               -- hyperlink escapes (item ids)
    s = string.gsub(s, "|h", "")                   -- hyperlink text marker
    s = string.gsub(s, "\194\160", " ")            -- U+00A0 NBSP
    s = string.gsub(s, "\225\154\128", " ")        -- U+1680 Ogham space mark
    s = string.gsub(s, "\226\128[\128-\138]", " ") -- U+2000..U+200A en/em spaces
    s = string.gsub(s, "\226\128[\168-\169]", " ") -- U+2028/2029 line/para sep
    s = string.gsub(s, "\226\128\175", " ")        -- U+202F narrow NBSP
    s = string.gsub(s, "\226\129\159", " ")        -- U+205F medium math space
    s = string.gsub(s, "\227\128\128", " ")        -- U+3000 ideographic space
    -- Brain 80 part B: thousands separators - the modern client prints
    -- "1,308 Armor", the export EN keys never carry one, so the live key must
    -- drop every digit-commas group first ("1,308" -> "1308", loops for
    -- "1,308,000"); two-digit groups ("12,34") are left alone
    while string.find(s, "%d,%d%d%d") do
        s = string.gsub(s, "(%d),(%d%d%d)", "%1%2")
    end
    local nums, out, pos = {}, {}, 1
    while true do
        local a, b = string.find(s, "%d+", pos)
        if not a then
            out[#out + 1] = string.sub(s, pos)
            break
        end
        if string.sub(s, b + 1, b + 1) == "." and string.find(string.sub(s, b + 2, b + 2), "%d") then
            local _, b2 = string.find(s, "%d+", b + 2)
            b = b2
        end
        out[#out + 1] = string.sub(s, pos, a - 1)
        out[#out + 1] = "#"
        nums[#nums + 1] = string.sub(s, a, b)
        pos = b + 1
    end
    local key = table.concat(out)
    -- inbox/47 B: the safe word-level differences never decide a match again
    key = string.lower(key)
    key = string.gsub(key, " seconds", " sec")
    key = string.gsub(key, " minutes", " min")
    key = string.gsub(key, "%s+", " ")
    key = string.gsub(key, "^ ", "")
    key = string.gsub(key, " $", "")
    key = string.gsub(key, "%.$", "")
    return key, nums
end

-- rc32 (the owner: English text became size 11 and never grew again): the ORIGINAL
-- font of a font string, one record for every module. A module used to read
-- fs:GetFont() as "the original" - when another module had already put our font on
-- that string (they share the quest list / tracker lines) the "original" was OUR font
-- at a slider size, and restoring it left English text in our font at a frozen size.
-- Rule: whenever the string shows a font that is NOT ours, that is the game's own font
-- and the record is refreshed; while it shows ours, the record stays. A string we
-- never saw with a game font falls back to its font object, then to 12.
local gameFont = setmetatable({}, { __mode = 'k' })
-- rc35 (the owner: the quest titles grew on every redraw, whatever the slider): the
-- record is taken ONCE, the first time a module touches the string (before it changes
-- anything), and never refreshed - a refresh could read our own size back and the next
-- write made it bigger again. The font OBJECT is what a restore puts back (its size is
-- the game's, scaled only by the game text slider in Font.lua); the font / size are
-- the fallback for a string without one. No size is ever computed from this record.
function F.GameFont(fs)
    local o = gameFont[fs]
    if o then
        return o
    end
    local ok, font, size, flags = pcall(fs.GetFont, fs)
    local okf, fo = pcall(function()
        return fs.GetFontObject and fs:GetFontObject()
    end)
    if not okf or type(fo) ~= 'table' or not fo.GetFont then
        fo = nil
    end
    if not (ok and type(font) == 'string' and type(size) == 'number') then
        font, size, flags = STANDARD_TEXT_FONT or 'Fonts\\FRIZQT__.TTF', 12, ''
    end
    o = { font = font, size = size, flags = flags, fobj = fo }
    gameFont[fs] = o
    return o
end

-- put a record of F.GameFont back on a string (the font object when it had one)
function F.RestoreFont(fs, o)
    if not o then
        return
    end
    if o.fobj then
        local okf = pcall(fs.SetFontObject, fs, o.fobj)
        if okf then
            return
        end
    end
    if o.font then
        pcall(fs.SetFont, fs, o.font, o.size, o.flags or '')
    end
end

function F.GameFontTriple(fs)
    local g = F.GameFont(fs)
    return g.font, g.size, g.flags
end

-- rc33 (the owner: objective lines run into each other above size 15): a line we wrote
-- must stay ONE line inside its own width. The game lays the quest list / tracker out
-- in fixed rows; a Persian line wider than its string wraps and the second line lands
-- on the next objective. Too wide: shrink in half steps (never below 8) until it fits.
-- A string with no width of its own (width = text width) is left alone.
function F.FitLine(fs, size)
    local okw, uw = pcall(function()
        return fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth() or nil
    end)
    if not okw or not F.Usable(uw) or type(uw) ~= 'number' or uw <= 0 then
        return size
    end
    local okx, w = pcall(fs.GetWidth, fs)
    if not okx or not F.Usable(w) or type(w) ~= 'number' or w < 30 then
        return size
    end
    if uw <= w - 2 or math.abs(uw - w) < 3 then
        return size
    end
    local ns = math.floor(size * (w - 2) / uw * 2) / 2
    if ns < 8 then
        ns = 8
    end
    if ns >= size then
        return size
    end
    local okf, _, _, fl = pcall(fs.GetFont, fs) -- 1.1.0: keep the outline the string has
    pcall(fs.SetFont, fs, F.FONT, ns, (okf and type(fl) == "string") and fl or "")
    return ns
end

-- after a size slider moved: the game measures its rows when it writes the text, so
-- let it write the quest list / tracker once more (our hooks run inside that write)
local relayoutPending = false
function F.RelayoutQuests()
    if relayoutPending then
        return
    end
    relayoutPending = true
    F.After(0.15, function()
        relayoutPending = false
        if InCombatLockdown and InCombatLockdown() then
            return
        end
        -- 1.1.6: no client quest updater is called from addon code any more (taint: the
        -- pet / action bars were blocked in combat); our own font strings take the new
        -- size through the 'options' listeners, the client's next update does the rest
    end)
end

-- ------------------------------------------------------------ rc35: the sizes
-- ONE place for every text size (the owner: "two sliders move one thing, one moves
-- nothing - rebuild it and wire every thing to its own slider"). A size is asked by
-- ROLE and computed from the sliders only - never from the size a string shows now.
--   own / spell  F.db.fontSize 9-20 pt   the addon's own Persian (tooltips, spell and
--                                        talent texts, quest window, spellbook names)
--   title / obj  F.db.szList 70-200 %    quest list beside the map + the tracker:
--                                        title 13 pt, objective 12 pt at 100 %
--   game         F.db.szGame 70-160 %    the game's own texts, English too (Font.lua)
--   chat, red alerts, settings window: their own sliders (chatScale, alertScale, scale)
F.SIZE_BASE = { title = 13, obj = 12 }

function F.SizePct(key, def, lo, hi)
    local v = tonumber(F.db and F.db[key]) or def
    if v < lo or v > hi then
        v = def
    end
    return v / 100
end

local function clamp_size(v)
    if v < 8 then
        v = 8
    elseif v > 36 then
        v = 36
    end
    return math.floor(v * 2 + 0.5) / 2
end

function F.SizeOf(role)
    if role == 'own' or role == 'spell' then
        return clamp_size(T.Size())
    end
    return clamp_size((F.SIZE_BASE[role] or F.SIZE_BASE.title) * F.SizePct('szList', 100, 70, 200))
end

-- older callers: a role name, or a base size scaled by the list slider only
function F.ListSize(base)
    if type(base) == 'string' then
        return F.SizeOf(base)
    end
    return clamp_size((tonumber(base) or 12) * F.SizePct('szList', 100, 70, 200))
end

-- Persian template {0} {1} ... filled with live numbers
function T.Fill(fa, nums, force)
    return (string.gsub(fa, "{(%d+)}", function(i)
        local v = nums[tonumber(i) + 1]
        if v then
            return T.Digits(v, force)
        end
        return "{" .. i .. "}"
    end))
end

-- 1.1.0: the outline switch re-renders everything we wrote
F:Listen("options", function(key)
    if key == "fontOutline" then
        if T.RefreshAll then
            T.RefreshAll()
        end
        F:Fire("names")
        F:Fire("disp")
    end
end)
