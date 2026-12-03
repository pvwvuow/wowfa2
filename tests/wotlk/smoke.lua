-- tests/wotlk/smoke.lua: load the WotLK lane on a 3.3.5a-shaped mock (docs/WOTLK_PORT.md, W1).
-- usage: lua5.1 tests/wotlk/smoke.lua out/dist-wotlk/WoWFA
-- The mock has NO modern API: C_*, Enum, TooltipDataProcessor, Settings, GetQuestID ... are nil
-- and every read of them is counted. Widget methods newer than 3.3.5 (BLOCK) are nil, so an
-- unguarded call fails the way it would in game. Other unknown methods are permissive no-ops:
-- this is a worklist generator, not the game. BLOCK and MODERN are assumptions until the W0
-- probe (a real Warmane client) confirms them. Always exits 0 unless the harness itself breaks.

local dist = assert(arg and arg[1], "usage: smoke.lua <dist/WoWFA>")
local errors, touched = {}, {}
local function err(where, e)
    errors[#errors + 1] = where .. ": " .. tostring(e)
end

local MODERN = {}
for _, n in ipairs({
    "C_Timer", "C_QuestLog", "C_Spell", "C_Item", "C_Map", "C_TooltipInfo", "TooltipDataProcessor", "Enum",
    "C_AddOns", "C_NamePlate", "C_GossipInfo", "C_ChatInfo", "C_ChatBubbles", "C_Container", "C_CVar",
    "C_UnitAuras", "C_PartyInfo", "C_FriendList", "C_Texture", "C_EncodingUtil", "C_Seasons", "C_GameRules",
    "Settings", "SettingsPanel", "ChatFrameUtil", "Mixin", "CreateFromMixins", "CreateColor", "issecretvalue",
    "ObjectiveTrackerFrame", "QuestMapFrame", "PlayerSpellsFrame", "FlightMapFrame", "Menu", "AuraUtil",
    "securecallfunction", "GetQuestID", "BackdropTemplateMixin", "CompactUnitFrame_UpdateName",
    "RegisterAddonMessagePrefix", "IsInGroup", "IsInRaid", "GetNumGroupMembers", "WOW_PROJECT_ID",
    "C_Timer_After", "debugprofilestop", "GetCursorInfo_modern",
}) do
    MODERN[n] = true
end

local BLOCK = {}
for _, n in ipairs({
    "SetColorTexture", "SetShown", "SetPropagateKeyboardInput", "SetObeyStepOnDrag", "GetUnboundedStringWidth",
    "SetSpellByID", "GetPrimaryTooltipData", "GetTooltipData", "SetUnitBuffByAuraInstanceID",
    "SetUnitDebuffByAuraInstanceID", "SetUnitAuraByAuraInstanceID", "SetAtlas", "SetClipsChildren",
    "SetIgnoreParentAlpha", "SetSnapToPixelGrid", "SetTexelSnappingBias", "SetFixedFrameStrata",
    "SetFlattensRenderLayers", "SetMouseClickEnabled", "SetMouseMotionEnabled",
}) do
    BLOCK[n] = true
end

local registry, updaters = {}, {}
local NOOP = function() end
local M = {}
local WMT = {
    __index = function(_, k)
        if BLOCK[k] then
            return nil
        end
        return M[k] or NOOP
    end,
}

local function new(kind, name, parent)
    local o = setmetatable({ __kind = kind, __name = name, __parent = parent, __shown = true, __scripts = {} }, WMT)
    if type(name) == "string" then
        rawset(_G, name, o)
    end
    return o
end

function M:GetName() return self.__name end
function M:GetObjectType() return self.__kind end
function M:IsObjectType(k) return self.__kind == k end
function M:GetParent() return self.__parent end
function M:SetParent(p) self.__parent = p end
function M:Show()
    local was = self.__shown
    self.__shown = true
    local s = self.__scripts.OnShow
    if s and not was then s(self) end
end
function M:Hide()
    local was = self.__shown
    self.__shown = false
    local s = self.__scripts.OnHide
    if s and was then s(self) end
end
function M:IsShown() return self.__shown end
function M:IsVisible() return self.__shown end
function M:SetScript(k, fn)
    self.__scripts[k] = fn
    if k == "OnUpdate" then updaters[self] = fn end
end
function M:GetScript(k) return self.__scripts[k] end
function M:HookScript(k, fn)
    local old = self.__scripts[k]
    self:SetScript(k, old and function(...) old(...) fn(...) end or fn)
end
function M:RegisterEvent(e)
    self.__events = self.__events or {}
    self.__events[e] = true
    registry[self] = true
end
function M:UnregisterEvent(e) if self.__events then self.__events[e] = nil end end
function M:UnregisterAllEvents() self.__events = {} end
function M:IsEventRegistered(e) return (self.__events and self.__events[e]) and 1 or nil end
function M:CreateFontString(n) return new("FontString", n, self) end
function M:CreateTexture(n) return new("Texture", n, self) end
function M:SetText(t) self.__text = t end
function M:GetText() return self.__text end
function M:SetFormattedText(f, ...) self.__text = string.format(f, ...) end
function M:GetStringWidth() return 5 * string.len(tostring(self.__text or "")) end
function M:GetStringHeight() return 12 end
function M:SetWidth(w) self.__w = w end
function M:SetHeight(h) self.__h = h end
function M:GetWidth() return self.__w or 100 end
function M:GetHeight() return self.__h or 20 end
function M:SetSize(w, h) self.__w, self.__h = w, h end
function M:GetSize() return self.__w or 100, self.__h or 20 end
function M:GetLeft() return 0 end
function M:GetRight() return 100 end
function M:GetTop() return 100 end
function M:GetBottom() return 0 end
function M:GetCenter() return 50, 50 end
function M:SetFont(p, s, f) self.__font, self.__size, self.__flags = p, s, f return 1 end
function M:GetFont() return self.__font or "Fonts\\FRIZQT__.TTF", self.__size or 12, self.__flags or "" end
function M:SetFrameLevel(l) self.__level = l end
function M:GetFrameLevel() return self.__level or 1 end
function M:GetFrameStrata() return "MEDIUM" end
function M:GetChildren() return end
function M:GetRegions() return end
function M:GetNumPoints() return 0 end
function M:GetPoint() return nil end
function M:GetEffectiveScale() return 1 end
function M:GetScale() return 1 end
function M:NumLines() return 0 end
function M:GetAlpha() return 1 end
function M:GetTextColor() return 1, 1, 1, 1 end
function M:GetMinMaxValues() return 0, 1 end
function M:GetValue() return 0 end
function M:GetVerticalScroll() return 0 end
function M:GetVerticalScrollRange() return 0 end
function M:GetFontObject() return nil end
function M:IsMouseOver() return false end
function M:IsMouseEnabled() return false end
function M:GetID() return self.__id or 0 end
function M:SetID(i) self.__id = i end
function M:GetJustifyH() return "LEFT" end
function M:GetSpell() return nil end
function M:GetUnit() return nil end
function M:GetItem() return nil end
function M:GetOwner() return nil end

-- ------------------------------------------------------------------ globals
local G = _G
G.CreateFrame = function(kind, name, parent, template)
    if template and string.find(template, "BackdropTemplate", 1, true) then
        touched["template BackdropTemplate"] = (touched["template BackdropTemplate"] or 0) + 1
    end
    return new(kind or "Frame", name, parent)
end
G.CreateFont = function(name) return new("Font", name) end
for _, n in ipairs({
    "UIParent", "WorldFrame", "Minimap", "MinimapCluster", "MinimapBackdrop", "QuestFrame", "QuestLogFrame",
    "QuestLogDetailFrame", "WatchFrame", "WatchFrameLines", "SpellBookFrame", "ZoneTextFrame", "WorldMapFrame",
    "GossipFrame", "ItemTextFrame", "TaxiFrame", "UIErrorsFrame", "InterfaceOptionsFrame",
    "InterfaceOptionsFramePanelContainer", "TargetFrame", "PlayerFrame", "QuestFrameCloseButton",
    "QuestLogFrameCloseButton", "GameMenuFrame", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2",
    "WorldMapTooltip", "MerchantFrame", "QuestFrameDetailPanel", "QuestFrameProgressPanel",
    "QuestFrameRewardPanel", "QuestFrameGreetingPanel", "QuestLogScrollFrame", "QuestLogDetailScrollFrame",
    "QuestDetailScrollFrame", "QuestProgressScrollFrame", "QuestRewardScrollFrame", "GossipGreetingScrollFrame",
}) do
    new("Frame", n)
end
new("GameTooltip", "GameTooltip")
for _, n in ipairs({
    "ZoneTextString", "SubZoneTextString", "PVPInfoTextString", "PVPArenaTextString", "MinimapZoneText",
    "WorldMapFrameAreaLabel", "WorldMapFrameAreaDescription", "GossipGreetingText", "TargetFrameTextureFrameName",
    "QuestInfoTitleHeader", "QuestInfoDescriptionText", "QuestInfoObjectivesText", "QuestInfoRewardText",
    "QuestInfoDescriptionHeader", "QuestInfoObjectivesHeader", "QuestLogQuestTitle", "QuestLogObjectivesText",
    "QuestLogQuestDescription", "QuestProgressTitleText", "QuestProgressText", "QuestTitleText",
    "QuestDescription", "QuestObjectiveText", "QuestRewardTitleText", "QuestRewardText", "QuestFrameNpcNameText",
}) do
    new("FontString", n)
end
new("Button", "MinimapZoneTextButton")
for i = 1, 30 do
    new("FontString", "GameTooltipTextLeft" .. i)
    new("FontString", "GameTooltipTextRight" .. i)
end
for i = 1, 12 do
    new("Button", "SpellButton" .. i)
end
for i = 1, 10 do
    local cf = new("ScrollingMessageFrame", "ChatFrame" .. i)
    new("EditBox", "ChatFrame" .. i .. "EditBox")
    if i == 1 then G.DEFAULT_CHAT_FRAME = cf end
end
G.SELECTED_CHAT_FRAME = G.DEFAULT_CHAT_FRAME
for _, n in ipairs({
    "GameFontNormal", "GameFontNormalSmall", "GameFontNormalLarge", "GameFontNormalHuge", "GameFontHighlight",
    "GameFontHighlightSmall", "GameFontHighlightLarge", "GameFontDisable", "GameFontDisableSmall", "GameFontWhite",
    "GameFontGreen", "GameFontRed", "ChatFontNormal", "ChatFontSmall", "QuestFont", "QuestFontNormalSmall",
    "QuestTitleFont", "QuestFontHighlight", "QuestFont_Large", "SystemFont_Small", "SystemFont_Tiny",
    "SystemFont_Med1", "SystemFont_Med2", "SystemFont_Med3", "SystemFont_Large", "SystemFont_Huge1",
    "SystemFont_Shadow_Small", "SystemFont_Shadow_Med1", "SystemFont_Shadow_Med3", "SystemFont_Shadow_Large",
    "SystemFont_Shadow_Huge1", "SystemFont_OutlineThick_Huge2", "NumberFontNormal", "NumberFontNormalSmall",
    "GameTooltipText", "GameTooltipHeaderText", "GameTooltipTextSmall", "ZoneTextFont", "SubZoneTextFont",
    "PVPInfoTextFont", "ErrorFont", "MailTextFontNormal", "ItemTextFontNormal", "InvoiceTextFontNormal",
    "SpellFont_Small", "WorldMapTextFont", "FriendsFont_Normal", "FriendsFont_Small", "FriendsFont_Large",
    "GameFontNormalMed3", "DialogButtonNormalText", "QuestFontLeft", "QuestTitleFontBlackShadow",
}) do
    new("Font", n)
end

local function blizz(n)
    G[n] = function() end
end
for _, n in ipairs({
    "WatchFrame_Update", "QuestLog_Update", "QuestLog_SetSelection", "SelectQuestLogEntry", "QuestInfo_Display",
    "SpellButton_UpdateButton", "Minimap_Update", "QuestFrameDetailPanel_OnShow", "QuestFrameProgressPanel_OnShow",
    "QuestFrameRewardPanel_OnShow", "QuestFrameGreetingPanel_OnShow", "QuestLog_UpdateQuestDetails",
    "GossipFrameUpdate", "ChatFrame_RemoveMessageEventFilter", "GameTooltip_SetDefaultAnchor", "ToggleFrame",
    "ShowUIPanel", "HideUIPanel", "StaticPopup_Show", "StaticPopup_Hide", "InterfaceOptions_AddCategory",
    "InterfaceOptionsFrame_OpenToCategory", "PlaySound", "PlaySoundFile", "SetCVar", "SendAddonMessage",
    "SendChatMessage", "LoadAddOn", "UpdateAddOnMemoryUsage", "SetMapToCurrentZone", "seterrorhandler",
    "UIFrameFadeIn", "UIFrameFadeOut", "CloseDropDownMenus", "UIDropDownMenu_Initialize", "UIDropDownMenu_AddButton",
    "UIDropDownMenu_SetWidth", "UIDropDownMenu_SetText", "PanelTemplates_SetNumTabs", "PanelTemplates_SetTab",
    "WorldMapFrame_Update", "TaxiNodeOnButtonEnter", "ItemTextFrame_OnEvent", "UIErrorsFrame_OnEvent",
}) do
    blizz(n)
end
local filters = {}
G.ChatFrame_AddMessageEventFilter = function(ev, fn) filters[ev] = fn end
G.hooksecurefunc = function(a, b, c)
    if type(a) == "table" then
        local old = a[b]
        if type(old) ~= "function" then
            error("hooksecurefunc: " .. tostring(b) .. " is not a function", 2)
        end
        rawset(a, b, function(...) local r = { old(...) } c(...) return unpack(r) end)
    else
        local old = rawget(G, a)
        if type(old) ~= "function" then
            error("hooksecurefunc: global " .. tostring(a) .. " does not exist on 3.3.5", 2)
        end
        rawset(G, a, function(...) local r = { old(...) } b(...) return unpack(r) end)
    end
end
local clock = 1000
G.GetTime = function() return clock end
G.GetBuildInfo = function() return "3.3.5", "12340", "Jun 24 2010", 30300 end
G.GetLocale = function() return "enUS" end
G.GetCVar = function() return "0" end
G.GetCVarBool = function() return false end
G.GetScreenWidth = function() return 1920 end
G.GetScreenHeight = function() return 1080 end
G.GetCursorPosition = function() return 0, 0 end
G.GetMouseFocus = function() return nil end
G.GetFramerate = function() return 60 end
G.GetNetStats = function() return 0, 0, 50 end
G.IsShiftKeyDown = function() return nil end
G.IsControlKeyDown = function() return nil end
G.IsAltKeyDown = function() return nil end
G.InCombatLockdown = function() return nil end
G.IsInInstance = function() return nil, "none" end
G.GetNumPartyMembers = function() return 0 end
G.GetNumRaidMembers = function() return 0 end
G.UnitName = function() return "Mock" end
G.UnitGUID = function() return "0x0000000000000001" end
G.UnitClass = function() return "Warrior", "WARRIOR" end
G.UnitRace = function() return "Human", "Human" end
G.UnitLevel = function() return 10 end
G.UnitExists = function(u) return u == "player" and 1 or nil end
G.UnitIsPlayer = function(u) return u == "player" and 1 or nil end
G.UnitFactionGroup = function() return "Alliance", "Alliance" end
G.UnitSex = function() return 2 end
G.GetRealmName = function() return "MockRealm" end
G.GetAddOnMetadata = function(_, k) if k == "Version" then return "0.1.0-beta" end end
G.IsAddOnLoaded = function() return nil end
G.GetNumAddOns = function() return 1 end
G.GetAddOnInfo = function() return "WoWFA", "WoWFA", "", 1, nil, nil, nil end
G.GetAddOnMemoryUsage = function() return 1000 end
G.GetNumQuestLogEntries = function() return 0, 0 end
G.GetQuestLogTitle = function() return nil end
G.GetQuestLogSelection = function() return 0 end
G.GetQuestLink = function() return nil end
G.GetQuestLogQuestText = function() return "", "" end
G.GetNumQuestLeaderBoards = function() return 0 end
G.GetQuestLogLeaderBoard = function() return nil end
G.GetNumQuestWatches = function() return 0 end
G.GetQuestIndexForWatch = function() return nil end
G.IsQuestWatched = function() return nil end
G.GetTitleText = function() return "" end
G.GetQuestText = function() return "" end
G.GetObjectiveText = function() return "" end
G.GetProgressText = function() return "" end
G.GetRewardText = function() return "" end
G.GetGreetingText = function() return "" end
G.GetGossipText = function() return "" end
G.GetGossipOptions = function() return end
G.GetGossipAvailableQuests = function() return end
G.GetGossipActiveQuests = function() return end
G.GetSpellInfo = function() return nil end
G.GetSpellName = function() return nil end
G.GetSpellLink = function() return nil end
G.GetNumSpellTabs = function() return 0 end
G.GetSpellTabInfo = function() return nil end
G.GetNumTalentTabs = function() return 3 end
G.GetTalentTabInfo = function() return nil end
G.GetTalentInfo = function() return nil end
G.GetRealZoneText = function() return "Elwynn Forest" end
G.GetZoneText = function() return "Elwynn Forest" end
G.GetSubZoneText = function() return "" end
G.GetMinimapZoneText = function() return "Elwynn Forest" end
G.GetCurrentMapAreaID = function() return 30 end
G.GetMapInfo = function() return "Elwynn" end
G.ItemTextGetText = function() return "" end
G.geterrorhandler = function() return function(e) err("errorhandler", e) end end
G.securecall = function(fn, ...) if type(fn) == "string" then fn = G[fn] end return pcall(fn, ...) end
G.issecurevariable = function() return 1, nil end
G.debugstack = function() return "" end
G.date = os.date
G.time = os.time
G.strsplit = function(sep, s, n)
    local out, i = {}, 1
    s = tostring(s or "")
    while true do
        if n and #out == n - 1 then out[#out + 1] = string.sub(s, i) break end
        local a, b = string.find(s, sep, i, true)
        if not a then out[#out + 1] = string.sub(s, i) break end
        out[#out + 1] = string.sub(s, i, a - 1)
        i = b + 1
    end
    return unpack(out)
end
G.strjoin = function(sep, ...) return table.concat({ ... }, sep) end
G.strtrim = function(s) return (string.gsub(s or "", "^%s*(.-)%s*$", "%1")) end
G.strmatch, G.strfind, G.strsub, G.strlower, G.strupper = string.match, string.find, string.sub, string.lower, string.upper
G.strlen, G.strrep, G.strbyte, G.strchar, G.strrev = string.len, string.rep, string.byte, string.char, string.reverse
G.format, G.gsub, G.gmatch = string.format, string.gsub, string.gmatch
G.tinsert, G.tremove, G.sort = table.insert, table.remove, table.sort
G.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
G.floor, G.ceil, G.abs, G.max, G.min, G.sqrt, G.mod = math.floor, math.ceil, math.abs, math.max, math.min, math.sqrt, math.fmod
G.random = math.random
G.SlashCmdList, G.UISpecialFrames, G.StaticPopupDialogs = {}, {}, {}
G.RAID_CLASS_COLORS = { WARRIOR = { r = 0.78, g = 0.61, b = 0.43 } }
G.NORMAL_FONT_COLOR = { r = 1, g = 0.82, b = 0 }
G.HIGHLIGHT_FONT_COLOR = { r = 1, g = 1, b = 1 }
G.GRAY_FONT_COLOR = { r = 0.5, g = 0.5, b = 0.5 }
G.STANDARD_TEXT_FONT, G.UNIT_NAME_FONT, G.DAMAGE_TEXT_FONT = "Fonts\\FRIZQT__.TTF", "Fonts\\FRIZQT__.TTF", "Fonts\\FRIZQT__.TTF"
G.NUM_CHAT_WINDOWS = 10
G.MAX_QUESTLOG_QUESTS = 25
G.MAX_WATCHABLE_QUESTS = 25
G.bit = {
    band = function(a, b) local r, p = 0, 1 while a > 0 and b > 0 do if a % 2 == 1 and b % 2 == 1 then r = r + p end a, b, p = math.floor(a / 2), math.floor(b / 2), p * 2 end return r end,
    bor = function(a, b) local r, p = 0, 1 while a > 0 or b > 0 do if a % 2 == 1 or b % 2 == 1 then r = r + p end a, b, p = math.floor(a / 2), math.floor(b / 2), p * 2 end return r end,
    lshift = function(a, n) return a * 2 ^ n end,
    rshift = function(a, n) return math.floor(a / 2 ^ n) end,
}

setmetatable(G, {
    __index = function(_, k)
        if MODERN[k] then
            touched[k] = (touched[k] or 0) + 1
        end
        return nil
    end,
})

-- ------------------------------------------------------------------ load in TOC order
local fh = assert(io.open(dist .. "/WoWFA.toc", "rb"), "no WoWFA.toc in " .. dist)
local toc = fh:read("*a")
fh:close()
local ns, n, nok = {}, 0, 0
for line in string.gmatch(toc, "[^\r\n]+") do
    if not string.match(line, "^%s*#") and string.match(line, "%S") then
        local rel = string.match((string.gsub(line, "\\", "/")), "^%s*(.-)%s*$")
        n = n + 1
        local chunk, e = loadfile(dist .. "/" .. rel)
        if not chunk then
            err("load " .. rel, e)
        else
            local ok, e2 = pcall(chunk, "WoWFA", ns)
            if ok then
                nok = nok + 1
            else
                err("run " .. rel, e2)
            end
        end
    end
end

local function fire(ev, ...)
    local list = {}
    for f in pairs(registry) do
        list[#list + 1] = f
    end
    for _, f in ipairs(list) do
        if f.__events and f.__events[ev] then
            local s = f.__scripts.OnEvent
            if s then
                local ok, e = pcall(s, f, ev, ...)
                if not ok then
                    err("event " .. ev, e)
                end
            end
        end
    end
end

local function tick(times)
    for _ = 1, times do
        clock = clock + 0.1
        local list = {}
        for f, fn in pairs(updaters) do
            list[#list + 1] = { f, fn }
        end
        for _, p in ipairs(list) do
            if p[1].__shown then
                local ok, e = pcall(p[2], p[1], 0.1)
                if not ok then
                    err("OnUpdate", e)
                end
            end
        end
    end
end

fire("ADDON_LOADED", "WoWFA")
fire("VARIABLES_LOADED")
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
tick(30)
for _, ev in ipairs({ "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "QUEST_LOG_UPDATE", "SPELLS_CHANGED",
    "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED", "GOSSIP_SHOW" }) do
    fire(ev)
    tick(5)
end
if type(G.WoWFA_Compat) ~= "table" or type(G.WoWFA_Compat.QLogTitle) ~= "function" then
    err("compat", "WoWFA_Compat.QLogTitle missing")
end

-- ------------------------------------------------------------------ report
print(string.format("SMOKE files %d/%d ran", nok, n))
table.sort(errors)
local seen = {}
local shown = 0
for _, e in ipairs(errors) do
    if not seen[e] and shown < 60 then
        seen[e] = true
        shown = shown + 1
        print("SMOKE ERR " .. e)
    end
end
local names = {}
for k in pairs(touched) do
    names[#names + 1] = k
end
table.sort(names)
for _, k in ipairs(names) do
    print(string.format("SMOKE MODERN %s x%d", k, touched[k]))
end
print(string.format("SMOKE done: %d errors, %d modern names read", #errors, #names))
os.exit(0)
