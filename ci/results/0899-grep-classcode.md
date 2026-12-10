## task 0899-grep-classcode (script)

**GREEN**


### %$C

- ok: %$C: 0 hits

### %$R

- ok: %$R: 0 hits

### UnitClass

addon/WoWFA/Modules/Preview.lua:392
```
  390     end,
  391     update = function(f)
  392         local _, cls = UnitClass("player")
  393         local id = CLASS_SPELL[cls or ""] or 133
  394         local tip = f.tip
```
addon/WoWFA/Modules/Preview.lua:724
```
  722         local zen, zm = mk("zn", "zone", { "Elwynn Forest", "Durotar", "Westfall" })
  723         local sen, sm = mk("sp", "spell", { "Fireball", "Frostbolt", "Charge", "Smite" })
  724         local cen = (UnitClass and UnitClass("player")) or "Hunter"
  725         if not F.Usable(cen) or type(cen) ~= "string" then
  726             cen = "Hunter"
```
addon/WoWFA/Modules/Spells.lua:479
```
  477         local pet = string.match(name, "^Call (%S+)$")
  478         if pet then
  479             local okc, _, cls = pcall(UnitClass, "player")
  480             if okc and cls == "HUNTER" then
  481                 faName = F.L.call_pet .. " " .. pet
```
addon/WoWFA/Text.lua:378
```
  376 
  377 local function class_fa()
  378     local _, file = UnitClass("player")
  379     if not F.Usable(file) then
  380         return nil
```
addon/WoWFA/Text.lua:382
```
  380         return nil
  381     end
  382     local loc = UnitClass("player")
  383     -- lane-b16: the cls family switch also governs the $C token - off means
  384     -- the English class name on every surface
```
addon/WoWFA/Text.lua:427
```
  425                 return ""
  426             end
  427             local loc = UnitClass("player")
  428             local hex = F.Usable(loc) and T.ColorOf("cls", loc) or nil
  429             if hex then
```
tests/lua/wow_mock.lua:310
```
  308 function UnitGUID(u) return MOCK.guids[u] end
  309 function UnitLevel(u) return MOCK.unitLevel or 30 end
  310 function UnitClassification(u) return MOCK.unitClass or "normal" end
  311 function UnitIsPlayer(u) return MOCK.playerUnit == u end
  312 function UnitPlayerControlled(u) return MOCK.controlledUnit == u end
```
tests/lua/wow_mock.lua:358
```
  356     GetPlayerMapPosition = function(m, u) return { x = MOCK.px or 0.1234, y = MOCK.py or 0.5678 } end,
  357 }
  358 function UnitClass() return "Hunter", "HUNTER" end
  359 function UnitRace() return "Orc", "Orc" end
  360 function UnitSex() return MOCK.sex or 2 end
```
tests/wotlk/smoke.lua:260
```
  258 G.UnitName = function() return "Mock" end
  259 G.UnitGUID = function() return "0x0000000000000001" end
  260 G.UnitClass = function() return "Warrior", "WARRIOR" end
  261 G.UnitRace = function() return "Human", "Human" end
  262 G.UnitLevel = function() return 10 end
```
- ok: UnitClass: 9 hits

### UnitRace

addon/WoWFA/Text.lua:399
```
  397 
  398 local function race_fa()
  399     local loc, file = UnitRace("player")
  400     if not F.Usable(file) then
  401         return nil
```
tests/lua/wow_mock.lua:359
```
  357 }
  358 function UnitClass() return "Hunter", "HUNTER" end
  359 function UnitRace() return "Orc", "Orc" end
  360 function UnitSex() return MOCK.sex or 2 end
  361 function UnitIsPlayer() return false end
```
tests/wotlk/smoke.lua:261
```
  259 G.UnitGUID = function() return "0x0000000000000001" end
  260 G.UnitClass = function() return "Warrior", "WARRIOR" end
  261 G.UnitRace = function() return "Human", "Human" end
  262 G.UnitLevel = function() return 10 end
  263 G.UnitExists = function(u) return u == "player" and 1 or nil end
```
- ok: UnitRace: 3 hits

### %$N

- ok: %$N: 0 hits
