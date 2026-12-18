-- WoWFA Forever 1.2.2 - diagnostics (the owner 27 Nov: "a temporary buff comes on my head and then every buff
-- and many texts turn English", and "the addon feels heavy"). Two things, both printed in the report:
--   * a ring of the last 40 events (db.trace, kept over a /reload): a fight starts / ends, a new buff on the
--     player (its name when the game lets us read it), a change of the game's addon restrictions, a module that
--     faults or changes state, a module that comes back after a fight. Every line has the time (t=) and a "c"
--     when it happened in combat
--   * a timer per module hook and per event (F.perfW / F.perfE, filled in Core.lua), and the addon's memory
-- Nothing of the game is written. Every call is wrapped in pcall.

local F = WoWFAF

-- the game's addon restrictions that are ON right now ("Combat=2,Encounter=2"); nil when the client has none
local function restr()
    if not (C_RestrictedActions and Enum and type(Enum.AddOnRestrictionType) == "table") then
        return nil
    end
    local get = C_RestrictedActions.GetAddOnRestrictionState
    if type(get) ~= "function" then
        return nil
    end
    local parts = {}
    for name, v in pairs(Enum.AddOnRestrictionType) do
        local ok, st = pcall(get, v)
        if ok and F.Usable(st) and st ~= 0 and st ~= false then
            parts[#parts + 1] = tostring(name) .. "=" .. tostring(st)
        end
    end
    table.sort(parts)
    return table.concat(parts, ",")
end

-- the modules that are not plainly ok ("spellbook:fault,auras:update")
local function modline()
    local bad = {}
    for _, m in ipairs(F.order or {}) do
        local s = m.state
        if s ~= "ok" and s ~= "off" and s ~= "locked" then
            bad[#bad + 1] = tostring(m.id) .. ":" .. tostring(s)
        end
    end
    if #bad == 0 then
        return "all-ok"
    end
    return table.concat(bad, ",")
end

local function snapshot(tag)
    local ok, err = pcall(function()
        F.Trace(tag, "restr=" .. tostring(restr() or "-") .. " mods=" .. modline())
    end)
    if not ok then
        F:LogError("core", err)
    end
end

F:On("PLAYER_REGEN_DISABLED", nil, function()
    snapshot("fight-start")
end)
F:On("PLAYER_REGEN_ENABLED", nil, function()
    snapshot("fight-end")
end)
F:On("ADDON_RESTRICTION_STATE_CHANGED", nil, function()
    snapshot("restrict")
end)

-- a NEW buff on the player: its own frame with a unit filter (UNIT_AURA of every unit would cost)
local af = CreateFrame("Frame")
local lastAura = 0
pcall(af.RegisterUnitEvent, af, "UNIT_AURA", "player")
af:SetScript("OnEvent", function(_, _, _, info)
    local now = GetTime and GetTime() or 0
    if now - lastAura < 0.5 then
        return
    end
    local ok, err = pcall(function()
        if not F.Usable(info) or type(info) ~= "table" then
            return
        end
        local add = info.addedAuras
        -- 1.2.3 (the owner's taint.log: "get length of a secret value was blocked", Diag.lua:80): the list of a
        -- fight's auras can come as a secret table
        if type(add) ~= "table" or not F.Usable(add) or #add == 0 then
            return
        end
        lastAura = now
        local nm = add[1] and add[1].name
        F.Trace("aura+", tostring(#add) .. " " .. (F.Usable(nm) and tostring(nm) or "(secret)"))
    end)
    if not ok then
        F:LogError("core", err)
    end
end)

-- the memory of the addon in KB, looked up at most every 30 s (the call scans every addon)
local memAt, memKB = -100, nil
local function mem()
    local upd = UpdateAddOnMemoryUsage or (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage)
    local get = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
    if not (upd and get) then
        return nil
    end
    local now = GetTime and GetTime() or 0
    if now - memAt > 30 then
        memAt = now
        pcall(upd)
        local ok, kb = pcall(get, F.ADDON)
        if ok and tonumber(kb) then
            memKB = tonumber(kb)
        end
    end
    return memKB
end

local function top(tab, n)
    local arr = {}
    for k, v in pairs(tab or {}) do
        arr[#arr + 1] = { k = k, n = v.n or 0, ms = v.ms or 0 }
    end
    table.sort(arr, function(a, b)
        return a.ms > b.ms
    end)
    local out = {}
    for i = 1, math.min(n, #arr) do
        out[i] = arr[i]
    end
    return out
end

-- 1.2.4 (the owner 28 Nov: the game menu shows WoWFA at 112 MB, the biggest addon in the list): where the memory is. An estimate
-- of what each data table holds (string bytes + 24 per string + 40 per entry), and the whole Lua heap of the game
local function tab_est(t, depth)
    local n, b = 0, 0
    for k, v in pairs(t) do
        n = n + 1
        b = b + 40
        if type(k) == "string" then
            b = b + #k + 24
        end
        if type(v) == "string" then
            b = b + #v + 24
        elseif type(v) == "table" and depth < 2 then
            local n2, b2 = tab_est(v, depth + 1)
            n, b = n + n2, b + b2 + 56
        end
    end
    return n, b
end

local function data_lines(out)
    local D = F.D
    if type(D) ~= "table" then
        return
    end
    local tot = 0
    local function one(name, t)
        if type(t) == "table" then
            local n, b = tab_est(t, 0)
            tot = tot + b
            out[#out + 1] = string.format("perf :: data :: %s :: n=%d est=%d KB", name, n, math.floor(b / 1024))
        end
    end
    if type(D.names) == "table" then
        for kind, t in pairs(D.names) do
            one("names." .. tostring(kind), t)
        end
    end
    one("quests", D.quests)
    one("qobj", D.qobj)
    one("tpl", D.tpl)
    one("ui", D.ui)
    if type(WoWFA_Harvest) == "table" then
        one("saved: harvest quests", WoWFA_Harvest.q)
        one("saved: harvest npc names", WoWFA_Harvest.n)
    end
    one("saved: settings and logs", F.db)
    out[#out + 1] = string.format("perf :: data :: total est=%d KB", math.floor(tot / 1024))
    out[#out + 1] = string.format("perf :: lua heap of the whole game :: %d KB", math.floor(collectgarbage("count")))
end

-- the lines the report carries after its own (status page and the small page of the icon)
function F.DiagLines()
    local out = {}
    local db = F.db or {}
    for _, e in ipairs(type(db.trace) == "table" and db.trace or {}) do
        local v = string.gsub(tostring(e.v or ""), "|", "!")
        v = string.gsub(v, "%c+", " ")
        out[#out + 1] = string.format("trace :: t=%d%s :: %s :: %s", tonumber(e.t) or 0, e.c == 1 and "c" or "", tostring(e.k), v)
    end
    out[#out + 1] = string.format("perf :: up=%ds", GetTime and math.floor(GetTime()) or 0)
    for _, e in ipairs(top(F.perfW, 5)) do
        out[#out + 1] = string.format("perf :: wrap :: %s :: n=%d ms=%.0f", tostring(e.k), e.n, e.ms)
    end
    for _, e in ipairs(top(F.perfE, 5)) do
        out[#out + 1] = string.format("perf :: event :: %s :: n=%d ms=%.0f", tostring(e.k), e.n, e.ms)
    end
    local kb = mem()
    if kb then
        out[#out + 1] = string.format("perf :: mem :: %d KB", kb)
    end
    pcall(data_lines, out)
    return out
end

-- 1.2.3 (the owner's taint.log of 28 Nov: "Execution tainted by WoWFA while reading field action"
-- (MultiBarBottomRightButton7) and "field autoCastEnabled": a few action button fields hold a value that WoWFA
-- wrote, and a click on that button is blocked). WHO wrote it is the question, and the game's log only says
-- who READ it. So these fields are looked at after EVERY hook of every module and once a second: the first
-- time one of them is WoWFA's, the line names the module whose hook had just run. Nothing is written.
-- It stops after 4 findings.
local CANARY = {
    { "ActionButton1", "action" }, { "ActionButton7", "action" }, { "MultiBarBottomLeftButton1", "action" },
    { "MultiBarBottomRightButton7", "action" }, { "MultiBarRightButton1", "action" },
    { "MultiBarLeftButton10", "action" }, { "PetActionButton1", "action" }, { "PetActionButton1", "autoCastEnabled" },
    { "TopBarActionButton4", "feedback_action" }, { "MultiBarBottomRightButton7", "feedback_action" },
    { "MultiBarBottomLeft", "snappedToFrame" }, { "MultiBarBottomRight", "snappedToFrame" },
    { "MultiBarRightButton3", "UpdateTooltip" }, { "MultiBarRightButton4", "UpdateTooltip" },
    { "MultiBarRightButton5", "UpdateTooltip" }, { "MultiBarRightButton5", "action" },
    { "MultiBarRightButton5", "feedback_action" },
}
local canaryFound, canarySeen, canaryAt = 0, {}, 0
local function canary(tag)
    if canaryFound >= 4 or type(issecurevariable) ~= "function" then
        return
    end
    for _, c in ipairs(CANARY) do
        local id = c[1] .. "." .. c[2]
        if not canarySeen[id] then
            local t = _G[c[1]]
            if type(t) == "table" then
                local ok, sec, by = pcall(issecurevariable, t, c[2])
                if ok and sec == false and by == F.ADDON then
                    canarySeen[id] = true
                    canaryFound = canaryFound + 1
                    local line = string.format("taint-first %s is WoWFA's value, seen after: %s (last hook %s %.1fs ago)",
                        id, tostring(tag), tostring(F.lastRun), (GetTime and GetTime() or 0) - (F.lastRunT or 0))
                    pcall(F.Trace, "taint", line)
                    pcall(F.LogError, F, "blocked", line)
                    if canaryFound <= 2 and F.Chat then
                        pcall(F.Chat, "WoWFA: " .. line .. " - please send this line")
                    end
                end
            end
        end
    end
end

local origWrap = F.Wrap
if type(origWrap) == "function" then
    function F:Wrap(id, fn, ...)
        local w = origWrap(self, id, fn, ...)
        if type(w) ~= "function" then
            return w
        end
        return function(...)
            local r1, r2, r3 = w(...)
            if canaryFound < 4 then
                -- 1.2.4 (the owner 28 Nov: heavy in crowds): eight issecurevariable calls after EVERY hook were too many, twice a second is enough
                local now = GetTime and GetTime() or 0
                if now - canaryAt >= 0.5 then
                    canaryAt = now
                    canary(id)
                end
            end
            return r1, r2, r3
        end
    end
end
if C_Timer and C_Timer.NewTicker then
    pcall(C_Timer.NewTicker, 1, function()
        canary("tick")
    end)
end

-- 1.2.4: /wowfa mem = the memory of the addon now, and after the game freed all its garbage (one short stop of the game)
local function mem_cmd()
    local upd = UpdateAddOnMemoryUsage or (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage)
    local get = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
    if not (upd and get) then
        F.Chat("WoWFA mem: this client cannot tell")
        return
    end
    pcall(upd)
    local _, a = pcall(get, F.ADDON)
    collectgarbage("collect")
    pcall(upd)
    local _, b = pcall(get, F.ADDON)
    a, b = tonumber(a) or 0, tonumber(b) or 0
    F.Chat(string.format("WoWFA mem: %.1f MB now, %.1f MB after a full cleanup (the rest, %.1f MB, was garbage not freed yet)",
        a / 1024, b / 1024, (a - b) / 1024))
end

local memCmdDone = false
local function install_mem_cmd()
    local orig = SlashCmdList and SlashCmdList["WOWFAF"]
    if memCmdDone or not orig then
        return
    end
    memCmdDone = true
    SlashCmdList["WOWFAF"] = function(msg)
        if string.match(string.lower(tostring(msg or "")), "^%s*mem%s*$") then
            local ok, err = pcall(mem_cmd)
            if not ok then
                F:LogError("core", err)
            end
            return
        end
        return orig(msg)
    end
end
F:Listen("login", function()
    pcall(install_mem_cmd)
end)
