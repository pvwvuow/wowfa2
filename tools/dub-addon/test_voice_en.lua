-- test of the English fallback of the voice test addon: synthetic data, a mock of the game API, no files of the game
local base = arg and arg[1] or "tools/dub-addon/WoWFA_VoiceTest/"
local fails = 0
local function check(c, w)
  if not c then fails = fails + 1 io.write("FAIL: " .. w .. "\n") else io.write("ok: " .. w .. "\n") end
end
local function has(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end
local function count(t, v) local n = 0 for _, x in ipairs(t) do if x == v then n = n + 1 end end return n end

local now, rnd = 100, 1
local played, muted, unmuted, timers, handlers = {}, {}, {}, {}, {}
local npcGuid, modelId = "Creature-0-0-0-0-100-0", 118355
math.random = function(n) return math.min(rnd, n) end

local function setup(withUnmute)
  played, muted, unmuted, timers, handlers = {}, {}, {}, {}, {}
  function GetTime() return now end
  function print() end
  function strsplit(sep, s)
    local out = {}
    for part in (s .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = part end
    return unpack(out)
  end
  function UnitRace() return "Troll", "troll" end
  function UnitSex() return 2 end
  function UnitName(u) if u == "npc" then return "Test NPC" end end
  function UnitGUID(u) if u == "npc" then return npcGuid end end
  function UnitExists() return false end
  function MuteSoundFile(id) muted[#muted + 1] = id end
  if withUnmute then function UnmuteSoundFile(id) unmuted[#unmuted + 1] = id end else UnmuteSoundFile = nil end
  function PlaySoundFile(path, ch) played[#played + 1] = path end
  C_Timer = { After = function(d, fn) if d >= 5 then timers[#timers + 1] = { at = now + d, fn = fn } else fn() end end }
  UIParent = {}
  SlashCmdList = {}
  function CreateFrame()
    local f = setmetatable({}, { __index = function() return function() return true end end })
    f.GetModelFileID = function() return modelId end
    f.IsShown = function() return false end
    f.RegisterEvent = function() end
    f.SetScript = function(_, what, fn) if what == "OnEvent" then handlers.onEvent = fn end end
    return f
  end
  WoWFAVoiceData = {
    dir = "D\\", count = 0, npcs = {},
    generic = { { name = "G1", race = "dwarf", sex = "m", guard = false,
      greeting = { { f = "1.ogg", id = 1 }, { id = 2 } } } },
    byEntry = { [100] = { { 118355, "G1" } }, [200] = { { 111, "G1" }, { 222, "G1" } }, [300] = { { 111, "G1" } } },
    models = {},
  }
  local fn = assert(loadfile(base .. "Voice.lua"))
  fn()
  handlers.onEvent(nil, "PLAYER_LOGIN")
end
local function talk(guid, ev)
  now = now + 30
  npcGuid = guid
  played = {}
  handlers.onEvent(nil, ev or "GOSSIP_SHOW")
end
local function runTimers()
  local due = {}
  for i = #timers, 1, -1 do if timers[i].at <= now then due[#due + 1] = table.remove(timers, i) end end
  for _, t in ipairs(due) do t.fn() end
end

-- 1) UnmuteSoundFile exists
setup(true)
check(has(muted, 1) and has(muted, 2), "login mutes the dub line and the line without a dub")
check(#muted == 2, "nothing else is muted")
rnd = 1; talk("Creature-0-0-0-0-100-0")
check(played[1] == "D\\1.ogg", "a dubbed line plays the Persian file: " .. tostring(played[1]))
rnd = 2; talk("Creature-0-0-0-0-101-0")
check(played[1] == 2, "a line without a dub plays the game's own sound: " .. tostring(played[1]))
check(has(unmuted, 2), "that sound was unmuted first")
local before = count(muted, 2)
now = now + 13; runTimers()
check(count(muted, 2) == before + 1, "and muted again after a while")
-- the model cannot be read and the creature has two possible groups: english only, never silent
rnd = 1; modelId = nil
talk("Creature-0-0-0-0-200-0")
check(type(played[1]) == "number", "unknown model, guessed group: the game's own sound plays: " .. tostring(played[1]))
-- the model cannot be read but the creature has one group: resolved, Persian
talk("Creature-0-0-0-0-300-0")
check(played[1] == "D\\1.ogg", "unknown model, one group: Persian plays: " .. tostring(played[1]))
-- a creature that is not in the data at all: nothing is played (its sounds were never muted)
talk("Creature-0-0-0-0-999-0")
check(played[1] == nil, "unknown creature, no model: nothing played")
modelId = 118355

-- 2) no UnmuteSoundFile: only dubs are muted and picked, an English line is never needed
setup(false)
check(has(muted, 1) and not has(muted, 2), "without UnmuteSoundFile only the dubbed original is muted")
rnd = 2; talk("Creature-0-0-0-0-100-0")
check(played[1] == "D\\1.ogg", "without UnmuteSoundFile only a dub is picked: " .. tostring(played[1]))

io.write(fails == 0 and "ALL OK\n" or ("FAILED " .. fails .. "\n"))
os.exit(fails == 0 and 0 or 1)
