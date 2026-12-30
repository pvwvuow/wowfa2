-- WoWFA Forever - Polestar Farsi, built in (1.2.2.1193, Mohammad
-- 2026-12-28: "bring Polestar Farsi into WoWFA, support it there from
-- now on"). The engine is PolestarFarsi 0.1.58 (Modules/PolestarEngine.lua
-- + deferred internal data); this file only decides whether it runs:
--   * Polestar not loaded        -> nothing runs, zero effect.
--   * standalone PolestarFarsi   -> the standalone wins, this module
--     enabled                        stays off (no double shaping).
--     Disable/remove the standalone and the built-in takes over on the
--     next login. Settings (PolestarFarsiDB) are shared either way.
--   * otherwise                  -> engine runs, fa toggle and all.
-- The one switch lives in the panel's «Polestar فارسی» page: on = Persian,
-- off = English, applied immediately (language set + reload, exactly
-- like the «فا» button). First login after this update shows a one-time
-- notice (account-wide flag in WoWFA_FDB), never again.

local F = WoWFAF
local L = F.L
local P = {}
F.Polestar = P

local function addonLoaded(name)
    local fn = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn, name)
    return ok and v and true or false
end

function P.Loaded()
    return addonLoaded("Polestar") or type(_G.Polestar) == "table"
end

-- Standalone present AND enabled (it loads after us: it depends on
-- Polestar and optionally on WoWFA, so IsAddOnLoaded is not enough yet).
function P.Standalone()
    if addonLoaded("PolestarFarsi") then return true end
    if C_AddOns and C_AddOns.GetAddOnInfo then
        local ok, name, _, _, loadable, reason = pcall(C_AddOns.GetAddOnInfo, "PolestarFarsi")
        if ok and name and reason ~= "DISABLED" and reason ~= "MISSING" then
            return true
        end
        if ok and name and loadable then return true end
    end
    return false
end

function P.IsOn()
    if PolestarLanguage ~= nil then return PolestarLanguage == "faIR" end
    if PolestarLanguageEarly ~= nil then return PolestarLanguageEarly == "faIR" end
    if type(PolestarFarsiDB) == "table" and PolestarFarsiDB.optedOut then return false end
    return P.Loaded() -- default on, like the standalone's first install
end

local engineStarted = false
function P.EngineOn()
    return engineStarted
end

-- Chat lines are English + Persian toast (F:Notify house pattern):
-- logical Persian sent to chat renders reversed whenever the chat
-- shaping patch is not running (standalone wins / engine off).
function P.SetOn(on)
    if not P.Loaded() then
        F:Notify("polestar_no_polestar", L.polestar_no_polestar)
        return
    end
    if P.Standalone() then
        F:Notify("polestar_standalone", L.polestar_standalone_note)
        return
    end
    if on == P.IsOn() and engineStarted then return end
    if InCombatLockdown and InCombatLockdown() then
        F:Notify("polestar_combat", L.polestar_combat)
        return
    end
    local ns = _G.Polestar
    if not (ns and ns.Language and ns.Language.Set) then return end
    if type(PolestarFarsiDB) ~= "table" then PolestarFarsiDB = {} end
    if on then
        PolestarFarsiDB.optedOut = nil
        if not ns.Language.Set("faIR") then return end
    else
        PolestarFarsiDB.optedOut = true
        if not ns.Language.Set("enUS") then return end
    end
    if ReloadUI then ReloadUI() end
end

-- Name/text settings, exactly the old Setup>General>فارسی controls,
-- now only in WoWFA's Polestar page. Delegates to the engine's
-- wowfaMode/setNameSetting (same WoWFA db fields, two-way as before).
function P.Mode(kind)
    local pf = _G.PolestarFarsi
    if pf and pf.wowfaMode then return pf.wowfaMode(kind) end
    return 1
end
function P.SetSetting(key, v)
    local pf = _G.PolestarFarsi
    if pf and pf.setNameSetting then pf.setNameSetting(key, v) end
end
function P.TextOn(key)
    return F.Room and F.Room.On(key) and true or false
end

-- Deferred internal data: executed once, only from the engine's repair()
-- when Polestar is present and Persian is selected.
local dataLoaded = false
function F.PolestarLoadData()
    if dataLoaded then return end
    dataLoaded = true
    for _, fn in ipairs(F.PolestarDataLoaders or {}) do
        pcall(fn)
    end
end

-- Start the engine now (Polestar already loaded: OptionalDeps order).
if P.Loaded() and not P.Standalone() and type(F.PolestarEngine) == "function" then
    local ok = pcall(F.PolestarEngine, "WoWFA")
    engineStarted = ok and true or false
end

-- One-time notice, first login after the update, once per account.
local function showNotice()
    if not F.db or F.db.polestarNoticeSeen then return end
    if InCombatLockdown and InCombatLockdown() then
        F.After(10, showNotice)
        return
    end
    F.db.polestarNoticeSeen = true
    local UI = F.UI
    if not UI then return end
    local frame = CreateFrame("Frame", "WoWFA_PolestarNotice", UIParent, "BackdropTemplate")
    frame:SetSize(420, 168)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    frame:SetFrameStrata("DIALOG")
    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 8, right = 8, top = 8, bottom = 8 },
        })
    end
    local title = UI.Text(frame, 16, F.C and F.C.goldLight)
    title:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -16)
    title:SetFa(L.polestar_notice_title, 380)
    local body = UI.Text(frame, 13)
    body:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -48)
    body:SetFa(P.Loaded() and L.polestar_notice or L.polestar_notice_nopolestar, 380)
    local btn = UI.Button(frame, L.polestar_notice_ok, 120, 28, function()
        frame:Hide()
    end)
    btn:SetPoint("BOTTOM", frame, "BOTTOM", 0, 14)
    frame:Show()
end

local ev = CreateFrame and CreateFrame("Frame")
if ev then
    ev:RegisterEvent("PLAYER_LOGIN")
    ev:SetScript("OnEvent", function()
        F.After(4, showNotice)
    end)
end
