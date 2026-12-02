-- WoWFA Forever - the game's own options window (Esc > Options) in Persian. The owner (2 Dec):
-- "take out every text of the game settings so that the settings page is fully Persian, and flawless".
-- The texts are the ones /wowfa dump ui wrote down on his client (Locale_Options.lua, Locale_Options2.lua).
--
-- The same taint-safe way as the other windows (Modules/GameUI.lua): nothing of the game is written or
-- replaced, no GlobalStrings variable is assigned, no Blizzard function or mixin method is hooked here.
--   * the options window's OnShow / OnHide are post-hooked (HookScript). While it is shown, a frame of
--     ours reads its text regions a few times a second; a region whose text has a row goes through
--     F.GameUI.Try, so it gets the shaped Persian, our font, the SetText post-hook and the "wait for the end
--     of the fight" rule of every other window. A text with no row is remembered and not looked up again;
--   * the rows are found through F.GameUIExtra (one line in GameUI.lua asks it for the window SettingsPanel
--     only): letter case, spaces, line breaks and colour codes do not matter, a number is a value
--     ("Under 30%" is the row "Under #%");
--   * a dropdown list that is open and the tooltip of a setting are read too. Their strings are shared with
--     the rest of the game (the game reuses them for other menus and tooltips), so they are NOT hooked: the
--     Persian is written while the options window is open and the font we changed is put back after it;
--   * nothing runs in combat.
-- Switches: General > the game's windows (all windows), and /wowfa optui off | on for this window alone
-- (F.db.optUi, default on). Not a registered module: pcall everywhere.

local F = WoWFAF
local L = F.L
local T = F.T

local SCOPE = "SettingsPanel"
-- 1.2.4: a Lua function of the game (the menu manager) is called through securecallfunction, so our taint never reaches it
local scall = securecallfunction or function(fn, ...)
    return fn(...)
end
local TICK = 0.15
local MAXN = 4000
local FA = "[" .. string.char(216) .. "-" .. string.char(219) .. string.char(239) .. "]" -- Arabic script, raw or shaped

local SKIP = {
    EditBox = true, ScrollingMessageFrame = true, MessageFrame = true, SimpleHTML = true, GameTooltip = true,
    Model = true, PlayerModel = true, DressUpModel = true, CinematicModel = true, Cooldown = true,
    Minimap = true, Browser = true, ColorSelect = true,
}

local map, nrows, extras
local neg, negN = {}, 0
local ticker
local acc = 0
local menuDone = setmetatable({}, { __mode = "k" }) -- a string of a dropdown list -> { fa, font, size, flags }

local function on()
    local db = F.db
    return db and db.enabled and db.gameUi ~= false and db.optUi ~= false and true or false
end

local function combat()
    return InCombatLockdown and InCombatLockdown() and true or false
end

-- the key of a text: no colour codes, no icons, one space between words, lower case
local function norm(s)
    s = string.gsub(s, "|c%x%x%x%x%x%x%x%x", "")
    s = string.gsub(s, "|cn[%w_]+:", "")
    s = string.gsub(s, "|r", "")
    s = string.gsub(s, "|A.-|a", "")
    s = string.gsub(s, "|T.-|t", "")
    s = string.gsub(s, "%s+", " ")
    s = string.gsub(s, "^ ", "")
    s = string.gsub(s, " $", "")
    return string.lower(s)
end

local function build()
    map, nrows, extras = {}, 0, {}
    for _, e in ipairs(L.OPTUI or {}) do
        if type(e) == "table" and type(e[1]) == "string" and type(e[2]) == "string" and e[2] ~= "" then
            local k = norm(e[1])
            if k ~= "" and map[k] == nil then
                map[k] = e[2]
                nrows = nrows + 1
                if e[3] then
                    extras[k] = true -- a row that is not one of the exported texts (tests/optui_test.lua)
                end
            end
        end
    end
end

-- the Persian of a text of the options window, or nil
local function find(text)
    if type(text) ~= "string" then
        return nil
    end
    if not map then
        build()
    end
    local key = norm(text)
    if key == "" then
        return nil
    end
    local fa = map[key]
    if fa then
        return fa
    end
    -- a number is a value: "Under 30%" is the row "Under #%", its Persian holds {1}
    if string.find(key, "%d") then
        local nums = {}
        local k2 = string.gsub(key, "%d+", function(d)
            nums[#nums + 1] = d
            return "#"
        end)
        fa = map[k2]
        if fa then
            return (string.gsub(fa, "{(%d)}", function(i)
                return nums[tonumber(i)] or ""
            end))
        end
    end
    return nil
end

local function persian(text)
    local fa = find(text)
    if not fa then
        return nil
    end
    -- one colour around the whole text (the grey Not Bound) stays
    local col = string.match(text, "^(|c%x%x%x%x%x%x%x%x)[^|]*|r$")
    if col then
        return col .. fa .. "|r"
    end
    return fa
end

-- Modules/GameUI.lua asks here for a text of the window SettingsPanel that its own rows do not know
function F.GameUIExtra(text, scope)
    if scope ~= SCOPE or not on() then
        return nil
    end
    return persian(text)
end

local function flag(f, method)
    if type(f) ~= "table" then
        return false
    end
    local m = f[method]
    if type(m) ~= "function" then
        return false
    end
    local ok, v = pcall(m, f)
    return ok and F.Usable(v) and v and true or false
end

local function each_string(f, depth, budget, fn)
    if depth > 14 or budget.n > MAXN or type(f) ~= "table" then
        return
    end
    budget.n = budget.n + 1
    if type(f.GetObjectType) == "function" then
        local okt, ty = pcall(f.GetObjectType, f)
        if okt and SKIP[ty] then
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
                        fn(r)
                    end
                end
            end
        end
    end
    if type(f.GetChildren) == "function" then
        local kids = { pcall(f.GetChildren, f) }
        if kids[1] then
            for i = 2, #kids do
                each_string(kids[i], depth + 1, budget, fn)
            end
        end
    end
end

local function text_of(fs)
    local ok, t = pcall(fs.GetText, fs)
    if ok and F.Usable(t) and type(t) == "string" and t ~= "" then
        return t
    end
    return nil
end

-- a string of the options window itself: hooked through GameUI when its text has a row
local function panel_string(fs)
    local t = text_of(fs)
    if not t or neg[t] or string.find(t, FA) then
        return
    end
    if not (F.GameUI and F.GameUI.Try and F.GameUI.Try(fs, SCOPE)) then
        if negN >= 3000 then
            neg, negN = {}, 0
        end
        neg[t] = true
        negN = negN + 1
    end
end

-- ------------------------------------------------------------ the open dropdown list (not hooked)
local function menu_restore()
    for fs, rec in pairs(menuDone) do
        if rec.font and rec.size then
            pcall(fs.SetFont, fs, rec.font, rec.size, rec.flags or "")
        end
        menuDone[fs] = nil
    end
end

local function menu_string(fs)
    local t = text_of(fs)
    if not t then
        return
    end
    local rec = menuDone[fs]
    if rec and rec.fa == t then
        return -- ours, still there
    end
    local fa = (not string.find(t, FA)) and persian(t) or nil
    if not fa then
        if rec then
            -- the game wrote a text with no row on a string that has our font: its own font back
            if rec.font and rec.size then
                pcall(fs.SetFont, fs, rec.font, rec.size, rec.flags or "")
            end
            menuDone[fs] = nil
        end
        return
    end
    local oks, shaped = pcall(T.ShapeLine, T.Digits(fa), T.Mode())
    if not oks or type(shaped) ~= "string" or shaped == "" then
        return
    end
    if not rec then
        rec = {}
        local okf, font, size, flags = pcall(fs.GetFont, fs)
        if okf and type(font) == "string" and type(size) == "number" then
            rec.font, rec.size, rec.flags = font, size, flags
        end
        menuDone[fs] = rec
    end
    rec.fa = shaped
    pcall(function()
        if rec.size then
            local size = rec.size
            if rec.font ~= F.FONT then
                size = math.max(8, math.floor(size * 0.92 + 0.5))
            end
            fs:SetFont(F.FONT, size, rec.flags or "")
        end
        fs:SetText(shaped)
    end)
end

local function open_menu()
    local M = _G.Menu
    if type(M) ~= "table" or type(M.GetManager) ~= "function" then
        return nil
    end
    local ok, mgr = pcall(scall, M.GetManager)
    if not ok or type(mgr) ~= "table" or type(mgr.GetOpenMenu) ~= "function" then
        return nil
    end
    local ok2, menu = pcall(scall, mgr.GetOpenMenu, mgr)
    if ok2 and type(menu) == "table" and type(menu.GetChildren) == "function" and flag(menu, "IsShown") then
        return menu
    end
    return nil
end

-- ------------------------------------------------------------------- the tooltip of a setting
local function under_panel(f)
    local P = _G.SettingsPanel
    local n = 0
    while type(f) == "table" and n < 20 do
        if f == P then
            return true
        end
        if type(f.GetParent) ~= "function" then
            return false
        end
        local ok, p = pcall(f.GetParent, f)
        f = ok and p or nil
        n = n + 1
    end
    return false
end

local function strip(s)
    s = string.gsub(s, "|c%x%x%x%x%x%x%x%x", "")
    s = string.gsub(s, "|cn[%w_]+:", "")
    return (string.gsub(s, "|r", ""))
end

-- one tooltip line: its row, or "Choice: what it does" from the rows of both parts (the white choice
-- name keeps its colour)
local function tip_fa(text)
    local fa = find(text)
    if fa then
        return fa
    end
    local plain = strip(text)
    local a, b = string.match(plain, "^([^:]+): (.+)$")
    if a and b then
        local fb = find(b)
        if fb then
            return "|cffffffff" .. (find(a) or a) .. ":|r " .. fb
        end
    end
    return nil
end

local tipBusy = false
local function tip_fix(tt)
    if tipBusy or not on() or combat() or type(tt) ~= "table" then
        return
    end
    if not flag(_G.SettingsPanel, "IsShown") then
        return
    end
    local name = tt.GetName and tt:GetName()
    if type(name) ~= "string" then
        return
    end
    if tt ~= _G.SettingsTooltip then
        local oko, owner = pcall(function()
            return tt.GetOwner and tt:GetOwner()
        end)
        if not (oko and under_panel(owner)) then
            return
        end
    end
    local okn, n = pcall(tt.NumLines, tt)
    if not okn or not F.Usable(n) or type(n) ~= "number" then
        return
    end
    local changed = false
    for i = 1, n do
        local fs = _G[name .. "TextLeft" .. i]
        local t = type(fs) == "table" and type(fs.GetText) == "function" and text_of(fs) or nil
        if t and not string.find(t, FA) then
            local fa = tip_fa(t)
            if fa and pcall(T.TipSet, tt, fs, T.Prepare(fa), nil, "Left") then
                changed = true
            end
        end
    end
    if changed then
        tipBusy = true
        pcall(function()
            T.Done(tt)
            tt:Show()
        end)
        tipBusy = false
    end
end

-- ----------------------------------------------------------------------------- the passes
local function scan()
    local P = _G.SettingsPanel
    if type(P) ~= "table" or not flag(P, "IsShown") then
        return false
    end
    if not on() or combat() then
        return true
    end
    each_string(P, 0, { n = 0 }, panel_string)
    local menu = open_menu()
    if menu then
        each_string(menu, 0, { n = 0 }, menu_string)
    elseif next(menuDone) ~= nil then
        menu_restore()
    end
    return true
end

local function tick(_, el)
    acc = acc + (el or 0)
    if acc < TICK then
        return
    end
    acc = 0
    local ok, shown = pcall(scan)
    if not ok then
        F:LogError("optui", shown)
    end
    if not ok or not shown then
        ticker:Hide() -- the window is closed: nothing runs until it is shown again
        pcall(menu_restore)
    end
end

local function start()
    if not ticker then
        ticker = CreateFrame("Frame")
        ticker:Hide()
        ticker:SetScript("OnUpdate", tick)
    end
    acc = TICK -- the first pass on the next frame
    ticker:Show()
end

local attached = false
local function attach()
    local P = _G.SettingsPanel
    if attached or type(P) ~= "table" or type(P.HookScript) ~= "function" then
        return
    end
    attached = true
    pcall(P.HookScript, P, "OnShow", function()
        if on() then
            start()
        end
    end)
    pcall(P.HookScript, P, "OnHide", function()
        pcall(menu_restore)
    end)
    for _, tt in ipairs({ _G.SettingsTooltip, _G.GameTooltip }) do
        if type(tt) == "table" and type(tt.HookScript) == "function" then
            pcall(tt.HookScript, tt, "OnShow", function(self)
                local ok, err = pcall(tip_fix, self)
                if not ok then
                    F:LogError("optui", err)
                end
            end)
        end
    end
    if on() and flag(P, "IsShown") then
        start()
    end
end

-- off: this window back to English (GameUI puts every window back, then scans the shown ones again)
local function set(v)
    if not F.db then
        return
    end
    F.db.optUi = v and true or false
    neg, negN = {}, 0
    pcall(menu_restore)
    if not v and F.GameUI and F.GameUI.Restore then
        pcall(F.GameUI.Restore)
        if type(F.Fire) == "function" then
            pcall(F.Fire, F, "options", "gameUi")
        end
    end
    if v and flag(_G.SettingsPanel, "IsShown") then
        start()
    end
end

F.OptUI = {
    Find = find, Tip = tip_fa, Set = set, Attach = attach,
    Known = function(text)
        return find(text) ~= nil
    end,
    Rows = function()
        if not map then
            build()
        end
        return nrows
    end,
    Keys = function()
        if not map then
            build()
        end
        return map, extras
    end,
}

F:On("ADDON_LOADED", nil, function()
    pcall(attach)
end)
F:Listen("login", function()
    pcall(attach)
end)
F:On("PLAYER_REGEN_ENABLED", nil, function()
    if on() and flag(_G.SettingsPanel, "IsShown") then
        pcall(start)
    end
end)
F:Listen("options", function(key)
    if key == "gameUi" then
        neg, negN = {}, 0
    end
end)

-- /wowfa optui on | off
local orig = SlashCmdList and SlashCmdList["WOWFAF"]
if orig then
    SlashCmdList["WOWFAF"] = function(msg)
        local m = string.lower(tostring(msg or ""))
        local cmd, arg = string.match(m, "^%s*(%S*)%s*(%S*)")
        if cmd == "optui" then
            local v = arg ~= "off"
            pcall(set, v)
            local say = "WoWFA: the options window in Persian is " .. (v and "ON" or "OFF (open it again to see English)")
            if F.Chat then
                F.Chat(say)
            elseif print then
                print(say)
            end
            return
        end
        return orig(msg)
    end
end
