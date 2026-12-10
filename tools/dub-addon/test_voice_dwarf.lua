-- 0.6 (owner 10 Dec): a male dwarf character gets his own error and emote voice; a male troll keeps his.
local base = arg and arg[1] or "tools/dub-addon/WoWFA_VoiceTest/"
local played, muted, printed, handlers, hooks = {}, {}, {}, {}, {}
local now = 100
local race, sex = "Dwarf", 2
function GetTime() return now end
function print(...) local t = {} for i = 1, select("#", ...) do t[#t + 1] = tostring((select(i, ...))) end printed[#printed + 1] = table.concat(t, " ") end
function strsplit(sep, s) local out = {} for part in (s .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = part end return unpack(out) end
function UnitRace() return race, race:lower() end
function UnitSex() return sex end
function MuteSoundFile(id) muted[id] = true end
function UnmuteSoundFile(id) muted[id] = nil end
function PlaySoundFile(path) played[#played + 1] = path end
function UnitName() return nil end
function UnitGUID() return nil end
function UnitExists() return false end
function DoEmote(token) end
C_ChatInfo = { PerformEmote = function(token) end }
function hooksecurefunc(a, b, c)
  if type(a) == "string" then hooks[a] = b else hooks["C_ChatInfo." .. b] = c end
end
C_Timer = { After = function(_, fn) fn() end }
UIParent = {}
local function frame()
  local f = {}
  setmetatable(f, { __index = function() return function() return true end end })
  f.GetModelFileID = function() return 0 end
  f.IsShown = function() return false end
  f.RegisterEvent = function() return true end
  f.SetScript = function(self, what, fn) if what == "OnEvent" then handlers.onEvent = fn end end
  return f
end
function CreateFrame() return frame() end
SlashCmdList = {}
local function load(name) local fn, err = loadfile(base .. name) assert(fn, err) fn() end
load("Data.lua"); load("Data_Dwarf.lua"); load("Voice.lua")
local D = WoWFAVoiceData
local fails = 0
local function check(cond, what) if not cond then fails = fails + 1 io.write("FAIL: " .. what .. "\n") else io.write("ok: " .. what .. "\n") end end
local P
for _, x in ipairs(D.players or {}) do if x.race == "dwarf" and x.sex == "m" then P = x end end
check(P ~= nil, "dwarf male voice set in the data")
check(D.player and D.player.race == "troll", "the troll set is still there")
check(hooks.DoEmote ~= nil and hooks["C_ChatInfo.PerformEmote"] ~= nil, "both emote functions hooked")
local function ev(name, ...) handlers.onEvent(nil, name, ...) end
ev("PLAYER_LOGIN")
io.write("login: " .. table.concat(printed, " | ") .. "\n")
local on = false for _, l in ipairs(printed) do if l:find("own voice (dwarf m): ON", 1, true) then on = true end end
check(on, "own voice on for a male dwarf")
local function inset(path, list) for _, id in ipairs(list) do if path == D.dir .. id .. ".ogg" then return true end end return false end
local function emote(tok, both) played = {}; hooks.DoEmote(tok); if both then hooks["C_ChatInfo.PerformEmote"](tok) end return played end
for kind, e in pairs(P.emotes) do
  for _, id in ipairs(e.orig) do check(muted[id], "original muted: " .. kind .. " " .. id) end
end
local toks = { HELLO = "hello", BYE = "goodbye", THANK = "thankyou", WELCOME = "yourewelcome", YES = "yes", NO = "no", FLIRT = "flirt",
  CHICKEN = "chicken", TRAIN = "choochoo", CONGRATULATE = "congratulations", FLEE = "flee", FOLLOW = "followme", HEALME = "healme",
  HELPME = "help", INCOMING = "incoming", OPENFIRE = "openfire", OOM = "outofmana", SIGH = "sigh", WAIT = "waithere", YAWN = "yawn" }
for tok, kind in pairs(toks) do
  now = now + 5
  local p = emote(tok, true)
  check(#p == 1 and P.emotes[kind] and inset(p[1], P.emotes[kind].dub), "/" .. tok:lower() .. " plays one " .. kind .. " dub: " .. tostring(p[1]) .. " (" .. #p .. ")")
end
now = now + 5
check(#emote("hello") == 1, "lower case token works")
now = now + 5
check(#emote("KISS") == 0, "/kiss has no dub: nothing played, game voice not muted")
check(not muted[539886], "kiss original stays unmuted")
local function err(msg) played = {} ev("UI_ERROR_MESSAGE", 0, msg) return played[1] end
local cases = { { "Not enough mana.", "nomana" }, { "Not enough rage.", "norage" }, { "Out of range.", "outofrange" },
  { "Inventory is full.", "inventoryfull" }, { "Spell is not ready yet.", "spellcooldown" }, { "You have no target.", "genericnotarget" } }
for _, c in ipairs(cases) do
  now = now + 5
  local p = err(c[1])
  check(p and inset(p, P.errors[c[2]].dub), c[1] .. " -> dwarf " .. c[2] .. " " .. tostring(p))
end
-- the troll still gets the troll voice, never the dwarf one
race = "Troll"; printed = {}; ev("PLAYER_LOGIN")
now = now + 5
local p = err("Not enough mana.")
check(p and inset(p, D.player.errors.nomana.dub), "troll: troll nomana " .. tostring(p))
now = now + 5
check(#emote("HELLO") == 0, "troll: no dwarf emote voice")
-- a female dwarf: nothing of the male set
race, sex = "Dwarf", 3; printed = {}; ev("PLAYER_LOGIN")
local off = false for _, l in ipairs(printed) do if l:find("off (other race or sex)", 1, true) then off = true end end
check(off, "female dwarf: own voice off")
now = now + 5
check(err("Not enough mana.") == nil and #emote("HELLO") == 0, "female dwarf: nothing plays")
io.write(fails == 0 and "ALL OK\n" or ("FAILED " .. fails .. "\n"))
os.exit(fails == 0 and 0 or 1)
