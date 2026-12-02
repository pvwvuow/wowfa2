-- WoWFA Forever - /wowfa dump ui: write down EVERY English text the game's own windows show,
-- the options window first. The owner (2 Dec): "take out all the texts of the game settings,
-- so that the settings page is fully Persian, and flawless".
--
-- Read only: nothing of the game is written, replaced or hooked, so nothing can taint.
--   * every 0.4 s, out of combat and only while the options window (or the game menu) is open,
--     the text regions of that window are read; so are the other windows that are on screen at
--     that moment (the dropdown menus and popups of the options), and a tooltip that is shown;
--   * the settings list itself (names, tooltips, the choices of every dropdown) is read from the
--     game's own settings data when it can be, so not every page has to be opened;
--   * a Persian text (ours) is never written down, and neither are texts longer than 700 letters.
-- English game text only: no character, realm or account data is stored. Saved in its own
-- variable WoWFA_DumpUI (not WoWFA_Dump, so /wowfa dump for spells cannot delete it).
--
--   /wowfa dump ui          start: open Esc > Options, click every category and every tab, open
--                           every dropdown, point at every setting
--   /wowfa dump ui stop     stop; then /reload and send WTF/Account/<account>/SavedVariables/WoWFA.lua
--   /wowfa dump ui status   how many texts so far
--   /wowfa dump ui clear    delete the export

local F = WoWFAF

local U = {}
F.UIDump = U

local TICK = 0.4
local PERSIAN = "[" .. string.char(216) .. "-" .. string.char(219) .. string.char(239) .. "]" -- the first byte of Arabic-script letters
local CAP_TEXTS = 8000  -- distinct texts kept
local CAP_NODES = 3500  -- frames + regions read in one tick (CPU cap)

local SKIP = {
    EditBox = true, ScrollingMessageFrame = true, MessageFrame = true, SimpleHTML = true,
    Model = true, PlayerModel = true, DressUpModel = true, CinematicModel = true, Cooldown = true,
    Minimap = true, Browser = true, ColorSelect = true, GameTooltip = true,
}

local frame
local running = false
local settingsDone = false
local acc = 0

local function say(msg)
    if F.Chat then
        F.Chat("WoWFA dump ui: " .. msg)
    elseif print then
        print("WoWFA dump ui: " .. msg)
    end
end

local function usable(x)
    if type(F.Usable) == "function" then
        return F.Usable(x) and true or false
    end
    return true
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
    return ok and usable(v) and v and true or false
end

local function store()
    if type(WoWFA_DumpUI) ~= "table" or type(WoWFA_DumpUI.s) ~= "table" then
        WoWFA_DumpUI = {
            v = F.VERSION,
            b = F.clientBuildText,
            cv = F.clientVersion,
            t = time and time() or 0,
            n = 0,
            s = {},
        }
    end
    return WoWFA_DumpUI
end

-- one text: count it, and remember (at most a few) which window showed it
local function note(u, text, root, kind)
    if type(text) ~= "string" or not usable(text) then
        return
    end
    if #text < 2 or #text > 700 or not string.find(text, "%a") then
        return
    end
    if string.find(text, PERSIAN) then
        return -- Persian already (ours)
    end
    local e = u.s[text]
    if e then
        e.c = e.c + 1
        if root and root ~= "" and #e.r < 140 and not string.find(e.r, root, 1, true) then
            e.r = e.r .. "," .. root
        end
    elseif u.n < CAP_TEXTS then
        u.n = u.n + 1
        -- h = 1: the options window already has a Persian row for this text (Modules/Options.lua)
        local known = F.OptUI and F.OptUI.Known and F.OptUI.Known(text)
        u.s[text] = { c = 1, r = root or "", k = kind or "ui", h = known and 1 or nil }
    end
end

local function walk(u, f, depth, budget, root)
    if depth > 14 or budget.n > CAP_NODES or type(f) ~= "table" then
        return
    end
    budget.n = budget.n + 1
    if type(f.GetObjectType) == "function" then
        local okt, ty = pcall(f.GetObjectType, f)
        if okt and SKIP[ty] then
            return
        end
    end
    if flag(f, "IsForbidden") then
        return
    end
    if type(f.GetRegions) == "function" then
        local regs = { pcall(f.GetRegions, f) }
        if regs[1] then
            for i = 2, #regs do
                local r = regs[i]
                budget.n = budget.n + 1
                if type(r) == "table" and type(r.GetText) == "function" and type(r.GetObjectType) == "function" then
                    local okr, rt = pcall(r.GetObjectType, r)
                    if okr and rt == "FontString" then
                        local okx, t = pcall(r.GetText, r)
                        if okx then
                            note(u, t, root, "ui")
                        end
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
                    walk(u, kids[i], depth + 1, budget, root)
                end
            end
        end
    end
end

local function tooltip(u, gt, base)
    if not (gt and flag(gt, "IsShown")) then
        return
    end
    local owner
    if type(gt.GetOwner) == "function" then
        local ok, o = pcall(gt.GetOwner, gt)
        owner = ok and o or nil
    end
    if owner == nil or owner == _G.UIParent or owner == _G.WorldFrame then
        return -- a tooltip of the world, not of a window
    end
    local n = 0
    local okn, nn = pcall(gt.NumLines, gt)
    if okn and type(nn) == "number" and usable(nn) then
        n = nn
    end
    for i = 1, n do
        for _, side in ipairs({ "Left", "Right" }) do
            local fs = _G[base .. "Text" .. side .. i]
            if fs and type(fs.GetText) == "function" then
                local okx, t = pcall(fs.GetText, fs)
                if okx then
                    note(u, t, "tooltip", "tip")
                end
            end
        end
    end
end

-- a row whose data holds other settings (the graphics quality page keeps its sliders this way): every
-- setting object found a few levels down gives its name, every text field its text
local TEXT_KEYS = { name = true, tooltip = true, label = true, text = true, title = true, buttonText = true,
    warning = true, disabledTooltip = true }
local function deep(u, t, depth, budget, seen)
    if depth > 4 or budget.n > 600 or type(t) ~= "table" or seen[t] then
        return
    end
    seen[t] = true
    budget.n = budget.n + 1
    if type(t.GetVariable) == "function" then
        local ok, nm = true, rawget(t, "name")
        if ok then
            note(u, nm, "setting", "set")
        end
        return
    end
    if type(t.GetObjectType) == "function" then
        return -- a frame, not data
    end
    for k, v in pairs(t) do
        if type(v) == "string" then
            if TEXT_KEYS[k] then
                note(u, v, "setting", k == "tooltip" and "settip" or "set")
            end
        elseif type(v) == "table" then
            deep(u, v, depth + 1, budget, seen)
        end
    end
end

-- the names of every key binding, of its header and of its category (plain game strings, read only)
local function bindings_pass(u)
    if type(GetNumBindings) ~= "function" or type(GetBinding) ~= "function" then
        return 0
    end
    local okn, total = pcall(GetNumBindings)
    if not okn or type(total) ~= "number" then
        return 0
    end
    local n = 0
    for i = 1, total do
        local ok, cmd, cat = pcall(GetBinding, i)
        if ok and type(cmd) == "string" then
            local root = "bind:" .. (type(cat) == "string" and cat or "?")
            local nm = _G["BINDING_NAME_" .. cmd]
            if type(nm) == "string" then
                note(u, nm, root, "bind")
                n = n + 1
            end
            if string.sub(cmd, 1, 7) == "HEADER_" then
                note(u, _G["BINDING_" .. cmd], root, "bindh")
            end
            if type(cat) == "string" then
                local c = _G[cat]
                note(u, type(c) == "string" and c or cat, "bindcat", "bindc")
            end
        end
    end
    return n
end

-- the settings the panel knows by variable, and the tooltips of the graphics sliders (plain game strings
-- named OPTION_TOOLTIP_...; read only)
local function extra_pass(u)
    local n = 0
    local P = _G.SettingsPanel
    for _, key in ipairs({ "settings", "allSettings" }) do
        local t = type(P) == "table" and P[key] or nil
        if type(t) == "table" then
            for _, s in pairs(t) do
                if type(s) == "table" then
                    local ok, nm = true, rawget(s, "name")
                    if ok and type(nm) == "string" then
                        note(u, nm, "setting", "set")
                        n = n + 1
                    end
                end
            end
        end
    end
    local c = 0
    for k, v in pairs(_G) do
        if type(k) == "string" and type(v) == "string" and string.sub(k, 1, 15) == "OPTION_TOOLTIP_" then
            note(u, v, "global:" .. k, "gtip")
            n = n + 1
            c = c + 1
            if c > 900 then
                break
            end
        end
    end
    return n
end

-- the game's own settings data: names, tooltips and the choices of every dropdown, of every
-- page, without opening it. The API is Blizzard's own (Blizzard_SettingsPanel.lua):
-- SettingsPanel:GetAllCategories(), category:GetSubcategories(), SettingsPanel:GetLayout(category),
-- layout:GetInitializers(), and the row's data (name, tooltip, options). Every step is guarded;
-- when it finds nothing the clicking above still records what is shown.
local function settings_pass(u)
    local P = _G.SettingsPanel
    if type(P) ~= "table" then
        return 0, 0
    end
    local cats, seen = {}, {}
    local function add(c)
        if type(c) == "table" and not seen[c] and type(c.GetName) == "function" then
            seen[c] = true
            cats[#cats + 1] = c
            if type(c.GetSubcategories) == "function" then
                local ok, subs = true, rawget(c, "subcategories")
                if ok and type(subs) == "table" then
                    for _, s in pairs(subs) do
                        add(s)
                    end
                end
            end
        end
    end
    if type(P.GetAllCategories) == "function" then
        local ok, r = true, type(P.CategoryList) == "table" and rawget(P.CategoryList, "allCategories") or nil
        if ok and type(r) == "table" then
            for _, c in ipairs(r) do
                add(c)
            end
        end
    end
    -- the group headers of the category list (Gameplay, Controls, ...)
    if type(P.GetCategoryList) == "function" then
        local okc, cl = true, P.CategoryList
        if okc and type(cl) == "table" and type(cl.groups) == "table" then
            for _, g in ipairs(cl.groups) do
                if type(g) == "table" then
                    note(u, g.groupText, "group", "cat")
                end
            end
        end
    end
    local found = 0
    for _, c in ipairs(cats) do
        local ok, name = true, rawget(c, "name")
        if ok then
            note(u, name, "category", "cat")
        end
        local layout
        if type(P.GetLayout) == "function" then
            local okl, l = true, type(P.categoryLayouts) == "table" and P.categoryLayouts[c] or nil
            if okl and type(l) == "table" then
                layout = l
            end
        end
        if layout and type(layout.GetInitializers) == "function" then
            local oki, inits = true, rawget(layout, "initializers")
            if oki and type(inits) == "table" then
                for _, init in ipairs(inits) do
                    local data
                    if type(init) == "table" then
                        if type(init.GetData) == "function" then
                            local okd, d = false, nil
                            data = okd and d or nil
                        end
                        data = data or init.data
                    end
                    if type(data) == "table" then
                        found = found + 1
                        note(u, data.name, "setting", "set")
                        note(u, data.tooltip, "setting", "settip")
                        note(u, data.label, "setting", "set")
                        pcall(deep, u, data, 0, { n = 0 }, {})
                        if type(data.options) == "function" then
                            local oko, opts = false, nil -- 1.2.4: no call into the game's settings code (taint); the dropdowns are read when opened
                            if oko and type(opts) == "table" then
                                for _, o in pairs(opts) do
                                    if type(o) == "table" then
                                        note(u, o.label, "option", "opt")
                                        note(u, o.text, "option", "opt")
                                        note(u, o.tooltip, "option", "opttip")
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return #cats, found
end

-- of the other windows only the ones drawn above the options (dropdown lists, popups): the chat and buff
-- frames of the first export were noise
local HIGH = { DIALOG = true, FULLSCREEN = true, FULLSCREEN_DIALOG = true, TOOLTIP = true }
local function high(f)
    if type(f.GetFrameStrata) ~= "function" then
        return false
    end
    local ok, s = pcall(f.GetFrameStrata, f)
    return ok and HIGH[s] and true or false
end

local function tick()
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    local P, G = _G.SettingsPanel, _G.GameMenuFrame
    local pShown, gShown = flag(P, "IsShown"), flag(G, "IsShown")
    if not (pShown or gShown) then
        settingsDone = false
        return
    end
    local u = store()
    local budget = { n = 0 }
    if pShown then
        if not settingsDone then
            settingsDone = true
            local ok, ncat, nset = pcall(settings_pass, u)
            local okb, nb = pcall(bindings_pass, u)
            local oke, ne = pcall(extra_pass, u)
            if ok then
                say(string.format("the settings data: %d pages, %d settings, %d key bindings, %d more names read. %d texts so far.", ncat or 0, nset or 0, okb and nb or 0, oke and ne or 0, u.n))
            else
                F:LogError("uidump", ncat)
            end
        end
        walk(u, P, 0, budget, "SettingsPanel")
    end
    if gShown then
        walk(u, G, 0, budget, "GameMenuFrame")
    end
    -- the other windows on screen now: the dropdown menus and popups of the options
    local UI = _G.UIParent
    if UI and type(UI.GetChildren) == "function" then
        local kids = { pcall(UI.GetChildren, UI) }
        if kids[1] then
            for i = 2, #kids do
                local f = kids[i]
                if type(f) == "table" and f ~= P and f ~= G and budget.n < CAP_NODES
                    and flag(f, "IsShown") and not flag(f, "IsProtected") and high(f) then
                    local okn, nm = pcall(f.GetName, f)
                    local root = okn and type(nm) == "string" and nm ~= "" and nm or nil
                    if not root then
                        local oky, ty = pcall(f.GetObjectType, f)
                        root = "child:" .. (oky and type(ty) == "string" and ty or "?")
                    end
                    walk(u, f, 0, budget, root)
                end
            end
        end
    end
    tooltip(u, _G.GameTooltip, "GameTooltip")
    tooltip(u, _G.SettingsTooltip, "SettingsTooltip")
end

local function start()
    if running then
        say("already running (/wowfa dump ui status)")
        return
    end
    local u = store()
    u.v, u.b = F.VERSION, F.clientBuildText
    running = true
    settingsDone = false
    acc = 0
    if not frame then
        frame = CreateFrame("Frame")
    end
    frame:SetScript("OnUpdate", function(_, elapsed)
        acc = acc + (elapsed or 0)
        if acc < TICK then
            return
        end
        acc = 0
        local ok, err = pcall(tick)
        if not ok then
            F:LogError("uidump", err)
        end
    end)
    say(string.format("recording (%d texts already saved). Press Esc > Options, click EVERY category and EVERY tab, scroll every page to its end (Graphics too), open EVERY dropdown, point at the settings. Then type /wowfa dump ui stop, /reload, and send the file WTF/Account/<account>/SavedVariables/WoWFA.lua", u.n))
end

local function stop()
    if not running then
        say("not running")
        return
    end
    running = false
    if frame then
        frame:SetScript("OnUpdate", nil)
    end
    local u = store()
    say(string.format("stopped: %d texts. Type /reload, then send WTF/Account/<account>/SavedVariables/WoWFA.lua", u.n))
end

function U.Command(arg)
    arg = arg or ""
    if arg == "stop" then
        stop()
    elseif arg == "status" then
        local u = type(WoWFA_DumpUI) == "table" and WoWFA_DumpUI or nil
        say(string.format("%s, %d texts saved", running and "recording" or "not recording", u and u.n or 0))
    elseif arg == "clear" then
        if running then
            stop()
        end
        WoWFA_DumpUI = nil
        say("deleted (gone from the file after /reload)")
    else
        start()
    end
end

-- /wowfa dump ui ...: wrap the slash handler (Dump.lua, loaded before this file, wrapped it first)
local orig = SlashCmdList and SlashCmdList["WOWFAF"]
if orig then
    SlashCmdList["WOWFAF"] = function(msg)
        local m = string.lower(tostring(msg or ""))
        local cmd, rest = string.match(m, "^%s*(%S*)%s*(.-)%s*$")
        if cmd == "dump" then
            local sub, arg = string.match(rest or "", "^(%S*)%s*(.-)$")
            if sub == "ui" then
                local ok, err = pcall(U.Command, arg)
                if not ok then
                    F:LogError("uidump", err)
                end
                return
            end
        end
        return orig(msg)
    end
end
