-- WoWFA Forever - quest tracker: Persian titles and objective lines rendered
-- IN PLACE on the game's own tracker (lane-28 §C), plus the quest log list
-- titles and the gossip / quest-greeting buttons. Risk low: every UI
-- generation is guarded (a missing frame is a no-op), font strings only (plain
-- writes, safe in combat), and every original byte + font is restored when the
-- module or a family switch goes off.
--
-- Surfaces:
--   classic  QuestWatchFrame    QuestWatch_Update + QuestWatchLine%d
--   era 2    WatchFrame         WatchFrame_Update + the same line pattern
--   modern   ObjectiveTrackerFrame (quest module Update + block header/lines)
--   quest log   QuestLogFrame buttons QuestLogTitle%d (QUEST_LOG_UPDATE)
--   gossip      GossipTitleButton%d / QuestTitleButton%d (GOSSIP_SHOW,
--               QUEST_GREETING)
--
-- Objective lines are rebuilt with MARKERS and run through T.Prepare, so every
-- family switch works exactly like everywhere else:
--   monster "%s slain: %d/%d"  ->  {{npc:EN|fa}} کشته‌شده: %d/%d
--   item    "%s: %d/%d"        ->  {{it:EN|fa}}: %d/%d      (names.itn)
--   object  "%s: %d/%d"        ->  {{ob:EN|fa}}: %d/%d
--   reputation / event / log  ->  the Persian objective text from D.qobj
-- The EN side is parsed with the client's own GlobalStrings turned into
-- patterns (English constants as the fallback); C_QuestLog.GetQuestObjectives
-- is used when the client has it, GetQuestLogLeaderBoard as the fallback.

local F = WoWFAF
local L = F.L
local T = F.T
local C = F.C
local SEP = "\031"

local M = { id = "tracker", order = 7, risk = "low", nameKey = "m_tracker", descKey = "m_tracker_d" }

-- inbox/29 D2: the surface flags this module renders (the "surf" listener key)
local SURF_OWNED = { questLog = true, gossip = true, trackerTitle = true, trackerObj = true }

function M.data()
    return F.D.quests
end

function M.api()
    -- rc16 (the owner: the tracker page said "turned itself off"): the modern client has
    -- no GetQuestLogTitle (C_QuestLog.GetInfo instead) and its quest list sits under the map
    local frames = QuestWatchFrame ~= nil or WatchFrame ~= nil or ObjectiveTrackerFrame ~= nil
        or QuestLogFrame ~= nil or QuestMapFrame ~= nil or WorldMapFrame ~= nil or C_QuestLog ~= nil
    return frames and (GetQuestLogTitle ~= nil or (C_QuestLog ~= nil and C_QuestLog.GetInfo ~= nil))
end

-- ------------------------------------------------------------- data helpers
local function get_quest(id)
    local raw = id and F.D.quests[id]
    if type(raw) ~= "string" then
        return nil
    end
    local p = F.Split(raw, SEP)
    return { h = p[1] or "", t = F.QRow(p[2] or "") } -- 1.1.6: only the title unpacked
end

local function simple(s)
    return (string.gsub(string.lower(tostring(s or "")), "[^%w]", ""))
end

-- names.qs governs quest titles; an empty Persian title falls back to the
-- English one (the B4 pattern) - nil here means "leave the line alone"
local function title_fa(id)
    if not F.Room.On("namesQuest") then -- 51-B
        return nil
    end
    local q = get_quest(id)
    if not q or q.t == "" then
        return nil
    end
    return T.Prepare(q.t)
end

-- ------------------------------------------------------ objective line build
-- the client's GlobalStrings turned into Lua patterns; the plain English
-- constants are the fallback when the client does not carry them
local OBJ_PATTERNS = {
    { fam = "npc", g = "QUEST_MONSTERS_KILLED", plain = "%s slain: %d/%d", verb = true },
    { fam = "it", g = "QUEST_ITEMS_NEEDED", plain = "%s: %d/%d" },
    { fam = "ob", g = "QUEST_OBJECTS_FOUND", plain = "%s: %d/%d" },
    { fam = "rep", g = "QUEST_FACTION_NEEDED", plain = "%s: %d/%d" },
}

local MAGIC = "()%.[]%+-*?^$"
local function pattern_of(fmt)
    -- walk the GlobalString format: %s -> (.-), %d -> (%d+), every other
    -- literal character escaped (escaping FIRST would break the %%s/%%d
    -- placeholders themselves)
    local out, i = {}, 1
    while i <= #fmt do
        local c = string.sub(fmt, i, i)
        if c == "%" then
            local n = string.sub(fmt, i + 1, i + 1)
            if n == "s" then
                out[#out + 1] = "(.-)"
            elseif n == "d" then
                out[#out + 1] = "(%d+)"
            else
                out[#out + 1] = "%" .. (n == "" and "" or n)
            end
            i = i + 2
        else
            if string.find(MAGIC, c, 1, true) then
                out[#out + 1] = "%" .. c
            else
                out[#out + 1] = c
            end
            i = i + 1
        end
    end
    return "^" .. table.concat(out) .. "$"
end

-- "Young Stranglethorn Tiger slain: 0/8" -> npc, "Young Stranglethorn Tiger", 0, 8
local function parse_obj_line(en)
    for _, o in ipairs(OBJ_PATTERNS) do
        local fmt = _G[o.g]
        if type(fmt) ~= "string" or fmt == "" then
            fmt = o.plain
        end
        local name, got, need = string.match(tostring(en or ""), pattern_of(fmt))
        if name and string.match(name, "^%s*(.-)%s*$") ~= "" then
            return o.fam, string.match(name, "^%s*(.-)%s*$"), tonumber(got), tonumber(need)
        end
    end
    -- 1.0.9: the count-first form of the WoW Forever tracker ("0/8 Young Tiger slain",
    -- "0/1 Fang of Bhag'thera"). Only a "slain" line is an NPC; any other count line is an
    -- item (or an object when names.obj knows it) - an item named after an NPC never
    -- becomes that NPC, and an item line is never a miss (items stay English in v1.0)
    local s = tostring(en or "")
    local g1, n1, nm = string.match(s, "^(%d+)/(%d+)%s+(.-)%s+slain$")
    if nm and nm ~= "" then
        return "npc", nm, tonumber(g1), tonumber(n1)
    end
    local knm, kg, kn2 = string.match(s, "^[Kk]ill%s+(.-)%s+(%d+)/(%d+)$")
    if knm and knm ~= "" then
        return "npc", knm, tonumber(kg), tonumber(kn2)
    end
    local inm, ig2, in2 = string.match(s, "^(.-)%s+(%d+)/(%d+)$")
    if inm and inm ~= "" and not string.find(inm, "[|{}]") and not string.match(s, "^%d") then
        local ob2 = F.D.names and F.D.names.obj
        if ob2 and ob2[T.NameKey(inm)] then
            return "ob", inm, tonumber(ig2), tonumber(in2)
        end
        return "it", inm, tonumber(ig2), tonumber(in2)
    end
    local g2, n2, it = string.match(s, "^(%d+)/(%d+)%s+(.+)$")
    if it and it ~= "" and not string.find(it, "[|{}]") then
        local ob = F.D.names and F.D.names.obj
        if ob and ob[T.NameKey(it)] then
            return "ob", it, tonumber(g2), tonumber(n2)
        end
        return "it", it, tonumber(g2), tonumber(n2)
    end
end

local function name_fa(fam, en)
    local names = F.D.names or {}
    local tbl
    if fam == "npc" then
        tbl = names.npc
    elseif fam == "it" then
        tbl = names.itn
    elseif fam == "ob" then
        tbl = names.obj
    else
        return nil
    end
    -- wowfa2: v1.0 ships no npc / item / object name tables (locked kinds), so
    -- the English name rides in the marker: the line still gets the Persian
    -- verb and the live counts, exactly what the v0 lock showed in game
    local v = tbl and tbl[T.NameKey(en)]
    if v == nil and fam == "npc" and names.boss then
        v = names.boss[T.NameKey(en)]
    end
    -- 1.0.5: an npc / object name of an objective line we have no Persian for (items are
    -- not shipped in v1.0, so they are never listed)
    if v == nil and tbl and fam ~= "it" and not string.find(en, "[\216-\219\239]") then
        F:Miss(fam == "npc" and "npc" or "object", T.NameKey(en), en, "objective")
    end
    return v or en
end

-- monster "%s slain: %d/%d" -> {{npc:EN|fa}} کشته‌شده: %d/%d   (lane-28 §C)
local function line_from_obj(fam, en, got, need)
    local fa = name_fa(fam, en)
    if not fa then
        return nil
    end
    local verb = (fam == "npc" and (" " .. L.tracker_slain) or "")
    return T.Digits(T.Prepare(string.format("{{%s:%s|%s}}%s: %d/%d", fam, en, fa, verb, got or 0, need or 0)))
end

-- reputation / event / log objectives: the Persian text we already have
local function line_from_qobj(qid, idx)
    local list = F.Room.On("questText") and F.D.qobj and F.D.qobj[qid] -- 51-B
    local fa = list and list[idx]
    if type(fa) ~= "string" or fa == "" then
        return nil
    end
    return T.Digits(T.Prepare(fa))
end

-- "(Complete)" / "Ready for turn-in" -> Persian (lane-28 §C)
local STATUS = {
    { en = "(complete)", fa = "(%s)" },
    { en = "complete", fa = "%s" },
    { en = "ready for turn-in", fa = "%s" },
}

local function status_fa(en)
    local t = string.lower(string.match(en, "^%s*(.-)%s*$") or "")
    for _, s in ipairs(STATUS) do
        if t == s.en then
            local fa = (s.en == "ready for turn-in" and L.tracker_ready) or L.tracker_complete or "تکمیل‌شده"
            return string.format(s.fa, fa)
        end
    end
    return nil
end

-- ----------------------------------------------------- in-place rendering
-- one registry for every Blizzard font string we rewrote; the original font
-- (size + flags) and the original text are kept so the restore is byte-exact.
local original = setmetatable({}, { __mode = "k" }) -- fs -> { font, size, flags, text } (rc36: weak, pooled rows are freed)

local function remember(fs)
    local o = original[fs]
    local g = F.GameFont(fs) -- rc32: never our own font read back as the original
    if not o then
        o = { font = g.font, size = g.size, flags = g.flags, fobj = g.fobj, text = fs:GetText() }
        original[fs] = o
    end
    return o
end

-- Brain review #136-6: the log/gossip surfaces are BUTTONS (no SetFont in the
-- real client) - the text lives on the button's own font string
local function fs_of(b)
    if b.GetFontString then
        local fs = b:GetFontString()
        if fs then
            return fs
        end
    end
    return b
end

local function apply(fs, fa, prefix, role)
    if not fs or not fs.SetFont or not fa or fa == "" then
        return
    end
    local o = remember(fs)
    -- Brain review #136-3: the walker reads what the client JUST re-rendered -
    -- keep the restore text fresh so a switch-off never writes stale bytes
    -- rc36: never take our own Persian back as the English to restore
    local current = fs.GetText and fs:GetText()
    if type(current) == "string" and not string.find(current, "[\216-\219\239]") then
        o.text = current
    end
    o.role = role or o.role or "title" -- rc35: the size comes from the role only
    local sz = F.SizeOf(o.role)
    fs:SetFont(F.FONT, sz, F.Flags(o.role == "title" and "qs" or nil))
    -- the player's CURRENT display mode (Brain review #136-1); colour kept -
    -- SetText never touches the vertex colour
    -- the player's CURRENT display mode (Brain review #136-1); colour kept -
    -- SetText never touches the vertex colour. The classic dash prefix
    -- (#136-8) is client chrome: prepended AFTER the shaping so a manual
    -- RTL reorder never drags it into the Persian run.
    fs:SetText((prefix or "") .. T.ShapeLine(fa, T.Mode()))
    F.FitLine(fs, sz)
end

local function unapply(fs)
    local o = original[fs]
    if not o then
        return
    end
    F.RestoreFont(fs, o)
    fs:SetText(o.text)
    original[fs] = nil
end

local function restore_all()
    for fs in pairs(original) do
        unapply(fs)
    end
    -- 1.1.6 (the owner's b71139 list: PetActionBar / MultiBar SetShown blocked in combat):
    -- never call the client's own quest updaters from addon code. Classic QuestWatch_Update
    -- runs UIParent_ManageFramePositions, so an addon call taints the bar layout and the
    -- pet / action bars are blocked in the next fight. unapply above already wrote the
    -- original English back byte-exact; the client's next own update redraws the rest.
end

local throttleT = {}
local function throttled(key)
    local now = GetTime and GetTime() or 0
    if throttleT[key] and now - throttleT[key] < 0.1 then
        return true
    end
    throttleT[key] = now
    return false
end

-- ------------------------------------------------------- quest title index
-- Brain review #136-7: titleIndex holds ONLY the quest-log entries and is
-- rebuilt on QUEST_LOG_UPDATE; the static EN-title map is built ONCE from the
-- data's EN field (first id wins) and is used only as a fallback - no
-- GetTitleForQuestID call per quest per update.
local titleIndex = {}
local staticTitle = nil

local function static_titles()
    if staticTitle then
        return staticTitle
    end
    staticTitle = {}
    for id, row in pairs(F.D.quests or {}) do
        if type(row) == "string" then
            -- wowfa2: field 1 is the title hash (F.TitleHash), not the EN title
            local p = F.Split(row, SEP)
            local k = (type(p[1]) == "string" and p[1]) or ""
            if k ~= "" and not staticTitle[k] then
                staticTitle[k] = id
            end
        end
    end
    return staticTitle
end

local function rebuild_titles()
    titleIndex = {}
    if not GetQuestLogTitle and C_QuestLog and C_QuestLog.GetInfo and C_QuestLog.GetNumQuestLogEntries then
        local okn, n = pcall(C_QuestLog.GetNumQuestLogEntries)
        if not okn or not F.Usable(n) or type(n) ~= "number" then
            n = 0
        end
        for i = 1, n do
            local ok, info = pcall(C_QuestLog.GetInfo, i)
            if ok and type(info) == "table" and not info.isHeader and F.Usable(info.questID)
                and type(info.questID) == "number" and info.questID > 0 and F.Usable(info.title)
                and type(info.title) == "string" and info.title ~= "" then
                titleIndex[simple(info.title)] = info.questID
            end
        end
        return
    end
    if GetNumQuestLogEntries and GetQuestLogTitle then
        for i = 1, GetNumQuestLogEntries() do
            local title, _, _, isHeader, _, _, _, qid = GetQuestLogTitle(i)
            if not isHeader and F.Usable(qid) and type(qid) == "number" and qid > 0
                and F.Usable(title) and type(title) == "string" and title ~= "" then
                titleIndex[simple(title)] = qid
            end
        end
    end
end

-- the quest title of one line, or nil ("Stranglethorn Tigerness (Complete)")
local function title_id_of(txt)
    local bare = string.match(txt, "^(.-)%s*%(%s*[Cc]omplete%s*%)$") or txt
    local k = simple(bare)
    if titleIndex[k] then
        return titleIndex[k], bare ~= txt
    end
    local st = static_titles()
    local hk = F.TitleHash(bare)
    if hk ~= "" and st[hk] then
        return st[hk], bare ~= txt
    end
    return nil, bare ~= txt
end

-- the modern tracker is taint-sensitive: never touch it in combat - queue and
-- apply on PLAYER_REGEN_ENABLED. The classic QuestWatch is plain: direct.
local pendingModern = false

local function in_combat_modern()
    if InCombatLockdown and InCombatLockdown() then
        if F.CombatSkip then
            F.CombatSkip("tracker-modern")
        end
        pendingModern = true
        return true
    end
    return false
end

-- ------------------------------------------------------------- the walkers
-- one objective pass over a list of { fs = fontstring, qid = questID } entries
-- (Brain review extra: e.qid only - no ambient qid global)
local function render_objectives(list)
    local oidx = 0
    for _, e in ipairs(list) do
        local txt = e.fs and e.fs.GetText and e.fs:GetText()
        if F.Usable(txt) and txt ~= "" then
            -- classic watch lines carry a dash prefix (" - obj"); keep it
            local dash, body = string.match(txt, "^(%s*%-+)%s*(.+)$")
            body = body or txt
            local prefix = dash and (dash .. " ") or "" -- keep the classic " - "
            local status = status_fa(body)
            if status then
                apply(e.fs, status, prefix, 'obj')
            else
                local fam, en, got, need = parse_obj_line(body)
                local line
                if fam then
                    oidx = oidx + 1
                    line = line_from_obj(fam, en, got, need) or line_from_qobj(e.qid, oidx)
                elseif e.qid then
                    oidx = oidx + 1
                    line = line_from_qobj(e.qid, oidx)
                end
                if line then
                    apply(e.fs, line, prefix, 'obj')
                elseif string.find(body, "%a") and not string.find(body, "[\216-\219\239]") then
                    F:Miss("obj", string.lower((string.gsub(body, "%d+", "#"))), body, e.qid and ("q" .. tostring(e.qid)) or "tracker") -- 1.0.5
                end
            end
        end
    end
end

-- classic / era-2: QuestWatchLine%d under QuestWatchFrame or WatchFrame
local function watch_frames(root)
    local out = {}
    for i = 1, 75 do
        local fs = _G["QuestWatchLine" .. i]
        if not fs then
            break
        end
        out[#out + 1] = fs
    end
    if #out == 0 and root and root.GetChildren then
        for _, child in pairs({ root:GetChildren() }) do
            if child.GetText and F.Usable(child:GetText()) then
                out[#out + 1] = child
            end
        end
    end
    return out
end

local function update_watch()
    rebuild_titles()
    local frames = watch_frames(QuestWatchFrame or WatchFrame)
    if #frames == 0 then
        return
    end
    -- titles first: the qid of each objective line is the last title above it
    local qid, oidx = nil, 0
    for i, fs in ipairs(frames) do
        local txt = fs.GetText and fs:GetText()
        if F.Usable(txt) and txt ~= "" then
            -- Brain review #136-8: classic QuestWatch prefixes objective lines
            -- with " - "; strip it for every match, put it back on the Persian
            local dash, body = string.match(txt, "^(%s*%-+)%s*(.+)$")
            body = body or txt
            local prefix = dash and (dash .. " ") or "" -- keep the classic " - "
            local id, wasComplete = title_id_of(body)
            if id then
                qid, oidx = id, 0
                -- inbox/29 D2: titles switched off - objectives still ride
                -- the same lines, so only the title render is skipped
                if F.Room.On("questText") then -- 51-B
                    local fa = title_fa(qid)
                    if wasComplete and fa then
                        fa = fa .. " (" .. (L.tracker_complete or "تکمیل‌شده") .. ")"
                    end
                    if fa then
                        apply(fs_of(fs), fa, prefix, 'title')
                    elseif F.Room.On("namesQuest") then
                        F:Miss("quest", tostring(qid), body, "tracker") -- 1.0.5
                    end
                end
            else
                local status = status_fa(body)
                if status then
                    if F.Room.On("questText") then -- 51-B -- a status line belongs to the title surface
                        apply(fs_of(fs), status, prefix, 'obj')
                    end
                else
                    local fam, en, got, need = parse_obj_line(body)
                    local line
                    if F.Room.On("questText") then -- inbox/29 D2: the objective surface
                        if fam then
                            oidx = oidx + 1
                            line = line_from_obj(fam, en, got, need) or line_from_qobj(qid, oidx)
                        elseif qid then
                            oidx = oidx + 1
                            line = line_from_qobj(qid, oidx)
                        end
                    end
                    if line then
                        apply(fs_of(fs), line, prefix, 'obj')
                    elseif F.Room.On("questText") and string.find(body, "%a") and not string.find(body, "[\216-\219\239]") then
                        F:Miss("obj", string.lower((string.gsub(body, "%d+", "#"))), body, qid and ("q" .. tostring(qid)) or "tracker") -- 1.0.5
                    end
                end
            end
        end
    end
end

-- modern: ObjectiveTrackerFrame blocks (block.id = questID, .HeaderText, .lines)
local function update_modern()
    if in_combat_modern() then
        return
    end
    if throttled("otf") then
        return
    end
    local otf = ObjectiveTrackerFrame
    if not otf or not otf.blocks then
        return
    end
    for _, block in pairs(otf.blocks) do
        if block.HeaderText then
            local id = block.id
            if not id and block.HeaderText.GetText then
                id = title_id_of(block.HeaderText:GetText())
            end
            if id and F.Room.On("questText") then -- inbox/29 D2
                local fa = title_fa(id)
                if fa then
                    apply(fs_of(block.HeaderText), fa)
                end
            end
        end
        if block.lines and F.Room.On("questText") then -- inbox/29 D2
            for _, e in pairs(block.lines) do
                render_objectives({ { fs = fs_of(e), qid = block.id } })
            end
        end
    end
end

-- quest log list titles: QuestLogTitle%d buttons on QUEST_LOG_UPDATE / show
local function update_questlog()
    if throttled("qlog") then
        return
    end
    rebuild_titles()
    for i = 1, 40 do
        local b = _G["QuestLogTitle" .. i]
        if not b then
            break
        end
        local txt = b.GetText and b:GetText()
        if F.Usable(txt) and txt ~= "" and txt ~= "..." and F.Room.On("questText") then -- inbox/29 D2
            local id = title_id_of(txt)
            if id and F.db.listTitles ~= false then -- rc36: the list title switch
                local fa = title_fa(id)
                if fa then
                    apply(fs_of(b), fa) -- the BUTTON's own font string (#136-6)
                elseif F.Room.On("namesQuest") then
                    F:Miss("quest", tostring(id), txt, "log") -- 1.0.5
                end
            else
                unapply(fs_of(b))
            end
        end
    end
end

-- gossip / quest greeting buttons: GossipTitleButton%d, QuestTitleButton%d
local function update_gossip()
    if throttled("gossip") then
        return
    end
    rebuild_titles()
    for _, prefix in ipairs({ "GossipTitleButton", "QuestTitleButton" }) do
        for i = 1, 32 do
            local b = _G[prefix .. i]
            if not b then
                break
            end
            local txt = b.GetText and b:GetText()
            if F.Usable(txt) and txt ~= "" and F.Room.On("namesQuest") then -- 1.1.6: quest titles follow «quest titles», not the NPC talk switch
                local id = title_id_of(txt)
                if id then
                    local fa = title_fa(id)
                    if fa then
                        apply(fs_of(b), fa) -- the BUTTON's own font string (#136-6)
                    elseif F.Room.On("namesQuest") then
                        F:Miss("quest", tostring(id), txt, "gossip") -- 1.0.5
                    end
                else
                    unapply(fs_of(b))
                end
            end
        end
    end
end

-- ------------------------------------------------- quest log search box
-- 1.2.2 (owner, 21 Dec): pressing M opens the map quest log and its search box.
-- Typing Persian there showed squares (the game font has no Persian glyphs)
-- and never matched, because the game only searches the English titles.
-- Fix: our font on the box, a shaped overlay for the Persian query (the same
-- typing overlay the chat uses), and after a short pause the query is matched
-- against the Persian quest titles of the log; the box then carries the
-- English title underneath so the game's own filter shows that quest, while
-- the overlay keeps showing the Persian the player typed. Typing more Persian
-- or backspacing keeps editing the Persian query, clearing the box resets it.
local searchState = {} -- editbox -> { fa, en, gen, converting, color, font }

local function has_fa_text(s)
    return type(s) == "string" and string.find(s, "[\216-\219]") ~= nil
end

local function norm_fa(s)
    s = tostring(s or "")
    s = string.gsub(s, "~", "")
    s = string.gsub(s, "\226\128\140", "") -- ZWNJ
    s = string.gsub(s, "ي", "ی")
    s = string.gsub(s, "ك", "ک")
    s = string.gsub(s, "ة", "ه")
    s = string.gsub(s, "آ", "ا")
    s = string.gsub(s, "أ", "ا")
    s = string.gsub(s, "إ", "ا")
    s = string.gsub(s, "ئ", "ی")
    s = string.gsub(s, "ؤ", "و")
    s = string.gsub(s, "ـ", "")
    s = string.gsub(s, "[%s%p]", "")
    return string.lower(s)
end

local function drop_last_char(s)
    local n = #s
    while n > 0 do
        local b = string.byte(s, n)
        n = n - 1
        if b < 128 or b >= 192 then
            break
        end
    end
    return string.sub(s, 1, n)
end

local function log_entries()
    local out = {}
    if C_QuestLog and C_QuestLog.GetInfo and C_QuestLog.GetNumQuestLogEntries then
        local okn, n = pcall(C_QuestLog.GetNumQuestLogEntries)
        if okn and type(n) == "number" then
            for i = 1, n do
                local ok, info = pcall(C_QuestLog.GetInfo, i)
                if ok and type(info) == "table" and not info.isHeader
                    and type(info.questID) == "number" and info.questID > 0
                    and type(info.title) == "string" and info.title ~= "" then
                    out[#out + 1] = { id = info.questID, title = info.title }
                end
            end
        end
    elseif GetNumQuestLogEntries and GetQuestLogTitle then
        local okn, n = pcall(GetNumQuestLogEntries)
        if okn and type(n) == "number" then
            for i = 1, n do
                local ok, title, _, _, isHeader, _, _, _, qid = pcall(GetQuestLogTitle, i)
                if ok and not isHeader and type(qid) == "number" and qid > 0
                    and type(title) == "string" and title ~= "" then
                    out[#out + 1] = { id = qid, title = title }
                end
            end
        end
    end
    return out
end

local function find_fa_matches(fa)
    local q = norm_fa(fa)
    local out = {}
    if q == "" then
        return out
    end
    for _, e in ipairs(log_entries()) do
        local quest = get_quest(e.id)
        if quest and quest.t ~= "" and string.find(norm_fa(quest.t), q, 1, true) then
            out[#out + 1] = e
        end
    end
    return out
end

-- several matches: a shared piece of their English titles keeps them all in
-- the game's filter; without one the first match is used and typing more
-- Persian narrows it down
local function common_piece(titles)
    local first = titles[1] or ""
    for len = #first, 3, -1 do
        for start = 1, #first - len + 1 do
            local piece = string.sub(first, start, start + len - 1)
            local low = string.lower(piece)
            local all = true
            for i = 2, #titles do
                if not string.find(string.lower(titles[i]), low, 1, true) then
                    all = false
                    break
                end
            end
            if all and string.find(piece, "%a") then
                return piece
            end
        end
    end
    return nil
end

local function search_show_fa(eb, fa)
    local st = searchState[eb]
    if not st or not eb.wfaSearchOv then
        return
    end
    local ok, shaped = pcall(function()
        return T.ShapeLine(T.Clean(fa), T.Mode())
    end)
    if not ok or type(shaped) ~= "string" or shaped == "" then
        return
    end
    if not st.color then
        local r, g, b, a = eb:GetTextColor()
        st.color = { r or 1, g or 1, b or 1, a or 1 }
    end
    local _, size = eb:GetFont()
    eb.wfaSearchOv:SetFont(F.FONT, (type(size) == "number" and size) or 12, "")
    eb.wfaSearchOv:SetText(shaped)
    eb.wfaSearchOv:Show()
    eb:SetTextColor(st.color[1], st.color[2], st.color[3], 0)
    st.hidden = true
end

local function search_hide_fa(eb)
    local st = searchState[eb]
    if eb.wfaSearchOv then
        eb.wfaSearchOv:Hide()
    end
    if st and st.hidden and st.color then
        eb:SetTextColor(st.color[1], st.color[2], st.color[3], st.color[4] or 1)
    end
    if st then
        st.hidden = nil
    end
end

local function search_convert(eb)
    local st = searchState[eb]
    if not st or not st.fa or st.fa == "" then
        return
    end
    local matches = find_fa_matches(st.fa)
    if #matches == 0 then
        return -- no quest with that Persian title: the box keeps the query
    end
    local titles = {}
    for _, e in ipairs(matches) do
        titles[#titles + 1] = e.title
    end
    local en = (#matches == 1 and titles[1]) or common_piece(titles) or titles[1]
    st.en = en
    st.converting = true
    eb:SetText(en)
    if eb.SetCursorPosition then
        pcall(eb.SetCursorPosition, eb, #en)
    end
    st.converting = false
    search_show_fa(eb, st.fa)
end

local function search_changed(eb)
    if not (F.db and F.db.enabled) then
        return
    end
    local st = searchState[eb]
    if not st then
        st = {}
        searchState[eb] = st
    end
    if st.converting then
        return
    end
    local text = eb:GetText() or ""
    if text == "" then
        st.fa, st.en = nil, nil
        search_hide_fa(eb)
        return
    end
    if st.en and text == st.en then
        search_show_fa(eb, st.fa or "")
        return
    end
    if st.en and string.sub(text, 1, #st.en) == st.en then
        local appended = string.sub(text, #st.en + 1)
        if not has_fa_text(appended) then
            st.fa, st.en = nil, nil
            search_hide_fa(eb)
            return
        end
        st.fa = (st.fa or "") .. appended
        st.en = nil
    elseif st.en and string.sub(st.en, 1, #text) == text then
        -- backspace into the converted text edits the Persian query
        st.fa = drop_last_char(st.fa or "")
        st.en = nil
        if st.fa == "" then
            st.converting = true
            eb:SetText("")
            st.converting = false
            search_hide_fa(eb)
            return
        end
        search_show_fa(eb, st.fa)
        search_convert(eb)
        return
    elseif has_fa_text(text) then
        st.fa = text
        st.en = nil
    else
        st.fa, st.en = nil, nil
        search_hide_fa(eb)
        return
    end
    search_show_fa(eb, st.fa)
    st.gen = (st.gen or 0) + 1
    local gen = st.gen
    F.After(0.7, function()
        if searchState[eb] == st and st.gen == gen then
            pcall(search_convert, eb)
        end
    end)
end

local function is_editbox(f)
    if type(f) ~= "table" or type(f.GetObjectType) ~= "function" then
        return false
    end
    local ok, ty = pcall(f.GetObjectType, f)
    return ok and ty == "EditBox"
end

local function hook_search_box(eb)
    if not is_editbox(eb) or eb.wfaSearchHooked or not eb.HookScript then
        return
    end
    eb.wfaSearchHooked = true
    local st = searchState[eb] or {}
    searchState[eb] = st
    -- our font on the box itself, so Persian letters are never squares,
    -- and on the grey placeholder text too
    local font, size, flags = eb:GetFont()
    if type(font) == "string" and type(size) == "number" then
        st.font = { font, size, flags }
        pcall(eb.SetFont, eb, F.FONT, size, flags or "")
    end
    local ins = eb.Instructions
    if type(ins) == "table" and ins.SetFont and ins.GetFont then
        local ifont, isize, iflags = ins:GetFont()
        if type(isize) == "number" then
            st.insFont = { ifont, isize, iflags }
            pcall(ins.SetFont, ins, F.FONT, isize, iflags or "")
        end
    end
    local ov = eb:CreateFontString(nil, "OVERLAY")
    ov:SetFont(F.FONT, (type(size) == "number" and size) or 12, "")
    ov:SetWordWrap(false)
    ov:SetJustifyH("RIGHT")
    ov:SetTextColor(1, 1, 1, 1)
    ov:ClearAllPoints()
    ov:SetPoint("LEFT", eb, "LEFT", 6, 0)
    ov:SetPoint("RIGHT", eb, "RIGHT", -6, 0)
    ov:Hide()
    eb.wfaSearchOv = ov
    eb:HookScript("OnTextChanged", function(self)
        pcall(search_changed, self)
    end)
    eb:HookScript("OnHide", function(self)
        pcall(search_hide_fa, self)
    end)
end

-- 1117: the walk below is cheap but not free (it copies the fields of every frame it visits), and it used to
-- run again on EVERY ADDON_LOADED of the session (a hundred times at login). Now: once the search box is
-- hooked it is never walked for again, a Blizzard_ addon load or the first show of the quest log map frame
-- retries, and one walk visits at most 200 frames, 5 levels deep.
local search_found = false
local search_hooked_map = false

local function hook_search()
    if search_found then
        return
    end
    local seen, budget = {}, 200
    local function consider(f)
        if is_editbox(f) and not seen[f] then
            seen[f] = true
            hook_search_box(f)
            search_found = true
        end
    end
    local function walk(f, depth)
        if type(f) ~= "table" or depth > 5 or budget <= 0 or seen[f] then
            return
        end
        seen[f] = true
        budget = budget - 1
        -- named fields first: QuestMapFrame.QuestsFrame.SearchBox and kin
        local okp, fields = pcall(function()
            local t = {}
            for k, v in pairs(f) do
                if type(k) == "string" and type(v) == "table" then
                    t[#t + 1] = { k, v }
                end
            end
            return t
        end)
        if okp and type(fields) == "table" then
            for _, kv in ipairs(fields) do
                local k, v = kv[1], kv[2]
                if string.find(string.lower(k), "search", 1, true) then
                    consider(v)
                end
                walk(v, depth + 1)
            end
        end
        if type(f.GetChildren) == "function" then
            local okc, kids = pcall(function()
                return { f:GetChildren() }
            end)
            if okc and type(kids) == "table" then
                for _, kid in ipairs(kids) do
                    if type(kid) == "table" then
                        local name = kid.GetName and kid:GetName()
                        if type(name) == "string"
                            and string.find(string.lower(name), "search", 1, true) then
                            consider(kid)
                        end
                        walk(kid, depth + 1)
                    end
                end
            end
        end
    end
    for _, root in ipairs({ QuestMapFrame, QuestLogFrame }) do
        if type(root) == "table" then
            walk(root, 0)
            if not search_hooked_map and root.HookScript then
                search_hooked_map = true
                pcall(root.HookScript, root, "OnShow", function()
                    F.After(0, hook_search)
                end)
            end
        end
    end
end

local function restore_search()
    for eb, st in pairs(searchState) do
        search_hide_fa(eb)
        if st.font then
            pcall(eb.SetFont, eb, st.font[1], st.font[2], st.font[3] or "")
        end
        local ins = eb.Instructions
        if st.insFont and type(ins) == "table" and ins.SetFont then
            pcall(ins.SetFont, ins, st.insFont[1], st.insFont[2], st.insFont[3] or "")
        end
        st.fa, st.en = nil, nil
    end
end

-- ------------------------------------------------------------------- module
local function on_log_update()
    update_questlog()
end

local function on_gossip()
    update_gossip()
end

function M.install()
    -- classic: QuestWatch_Update global; era 2: WatchFrame_Update
    for _, fn in ipairs({ "QuestWatch_Update", "WatchFrame_Update" }) do
        if type(_G[fn]) == "function" then
            hooksecurefunc(fn, F:Wrap("tracker", update_watch))
        end
    end
    -- modern: the global ObjectiveTracker_Update and the quest module Update
    if type(_G["ObjectiveTracker_Update"]) == "function" then
        hooksecurefunc("ObjectiveTracker_Update", F:Wrap("tracker", update_modern))
    end
    local otf = ObjectiveTrackerFrame
    if otf and otf.Modules then
        for _, mod in pairs(otf.Modules) do
            if mod and type(mod.Update) == "function" then
                hooksecurefunc(mod, "Update", F:Wrap("tracker", update_modern))
            end
        end
    end
    -- the size sliders: lines we already wrote take the new size right away
    F:Listen('options', function(key)
        if key == 'szList' then
            for fs, o in pairs(original) do
                local okt, txt = pcall(fs.GetText, fs)
                if okt and F.Usable(txt) and type(txt) == 'string' and string.find(txt, '[\216-\219\239]') then
                    local sz = F.SizeOf(o.role or 'title')
                    pcall(fs.SetFont, fs, F.FONT, sz, F.Flags((o.role or 'title') == 'title' and 'qs' or nil))
                    F.FitLine(fs, sz)
                else
                    F.RestoreFont(fs, o) -- rc32: English keeps the game font
                end
            end
        elseif key == 'listTitles' then
            update_questlog()
        end
    end)
    F:On("QUEST_LOG_UPDATE", "tracker", on_log_update)
    hook_search()
    F:On("ADDON_LOADED", "tracker", function(_, name)
        -- 1117: only a Blizzard_ addon can bring the quest log frame (not every addon of the session)
        if type(name) == "string" and string.find(name, "^Blizzard_") then
            hook_search()
        end
    end)
    F:On("GOSSIP_SHOW", "tracker", on_gossip)
    F:On("QUEST_GREETING", "tracker", on_gossip)
    F:On("QUEST_WATCH_UPDATE", "tracker", update_watch)
    F:On("PLAYER_REGEN_ENABLED", "tracker", function()
        if pendingModern then
            pendingModern = false
            F:Wrap("tracker", update_modern)()
        end
    end)
    F:On("PLAYER_ENTERING_WORLD", "tracker", function()
        F.After(1, F:Wrap("tracker", function()
            update_watch()
            update_questlog()
            update_modern()
        end))
    end)
    F:Listen("names", function()
        restore_all()
        F:Wrap("tracker", function()
            update_watch()
            update_questlog()
            update_modern()
        end)()
    end)
    -- inbox/29 D2: the surface switches of THIS module - off puts the English
    -- back right now, on re-renders everything still allowed
    F:Listen("surf", function(name)
        if name == nil or SURF_OWNED[name] then
            restore_all()
            F:Wrap("tracker", function()
                update_watch()
                update_questlog()
                update_modern()
            end)()
        end
    end)
end

function M.onState(_, active)
    if not active then
        restore_all()
        restore_search()
        pendingModern = false
    end
end

F:RegisterModule(M)
