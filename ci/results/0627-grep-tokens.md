## task 0627-grep-tokens (script)

**GREEN**


### $C

addon/WoWFA/Text.lua:383
```
  381     end
  382     local loc = UnitClass("player")
  383     -- lane-b16: the cls family switch also governs the $C token - off means
  384     -- the English class name on every surface
  385     if not F.Room.On("namesClass") then -- 51-B: the room owns the cls family
```
addon/WoWFA/Text.lua:406
```
  404 end
  405 
  406 -- quest tokens: $N name, $C class, $R race, $G male:female; , $B new line
  407 function T.Tokens(s)
  408     local female = UnitSex and UnitSex("player") == 3
```
tests/run.lua:564
```
  562 end
  563 
  564 -- ------------------------------------------------------------------ rc19: $C colour
  565 do
  566     local okC, errC = pcall(function()
```
tests/run.lua:569
```
  567         local oldCol = F.db.col
  568         F.db.col = { on = true }
  569         local s = F.T.Tokens("a $C here")
  570         check("rc19: $C takes the class colour", s:find("|cffabd473", 1, true) ~= nil and s:find("|r", 1, true) ~= nil, s)
  571         F.db.col = nil
```
tests/run.lua:570
```
  568         F.db.col = { on = true }
  569         local s = F.T.Tokens("a $C here")
  570         check("rc19: $C takes the class colour", s:find("|cffabd473", 1, true) ~= nil and s:find("|r", 1, true) ~= nil, s)
  571         F.db.col = nil
  572         s = F.T.Tokens("a $C here")
```
tests/run.lua:572
```
  570         check("rc19: $C takes the class colour", s:find("|cffabd473", 1, true) ~= nil and s:find("|r", 1, true) ~= nil, s)
  571         F.db.col = nil
  572         s = F.T.Tokens("a $C here")
  573         check("rc19: $C stays plain with the colours off", s:find("|c", 1, true) == nil, s)
  574         F.db.col = oldCol
```
- ok: $C: 7 hits

### $c

- ok: $c: 0 hits

### $R

addon/WoWFA/Text.lua:406
```
  404 end
  405 
  406 -- quest tokens: $N name, $C class, $R race, $G male:female; , $B new line
  407 function T.Tokens(s)
  408     local female = UnitSex and UnitSex("player") == 3
```
- ok: $R: 1 hits
