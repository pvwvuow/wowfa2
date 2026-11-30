## task 0706-grep-mode (script)

**GREEN**


### function T.Mode

addon/WoWFA/Text.lua:21
```
    9 local F = WoWFAF
   10 local L = F.L
   11 local Shape = WoWFA_Shape
   12 local T = {}
   13 F.T = T
   14 
   15 local RLM = "\226\128\143"
   16 local LRM = "\226\128\142"
   17 local FA_DIGITS = { "\219\176", "\219\177", "\219\178", "\219\179", "\219\180", "\219\181", "\219\182", "\219\183", "\219\184", "\219\185" }
   18 
   19 T.FAMILIES = { "npc", "zn", "it", "sp", "ob", "qs", "cls", "tm", "fac" }
   20 
   21 function T.Mode()
   22     local m = F.db and F.db.mode
   23     if m == 1 or m == 2 or m == 3 then
   24         return m
   25     end
   26     return 1
   27 end
   28 
   29 function T.Size()
   30     return (F.db and F.db.fontSize) or 12
   31 end
   32 
   33 -- 1.1.0 (the owner: "pick per kind: item names with a border or not, NPC names with a border
```
- ok: function T.Mode: 1 hits

### db.mode

addon/WoWFA/Core.lua:363
```
  351     end
  352     if type(db.errors) ~= "table" or #db.errors > 30 then
  353         db.errors = {}
  354     end
  355 end
  356 
  357 local function migrate(db)
  358     -- db schema 1 = the first Forever schema (mode was user-picked 1/2/3);
  359     -- schema 2 (inbox/29 A): display mode 3 ONLY - every saved mode becomes 3
  360     -- in one silent migration. RANGES.mode stays {1,3} so the tests can pin
  361     -- 1/2 directly, but no user-facing path writes anything else any more.
  362     if (db.schema or 1) < 2 then
  363         db.mode = 3
  364     end
  365     db.schema = 2
  366 end
  367 
  368 -- ----------------------------------------------------- per-surface switches
  369 -- inbox/29 D2: which module each surface flag belongs to; a surface is live
  370 -- only if the master AND its module AND its own flag are on.
  371 local SURF_MOD = {
  372     questPane = "quests", questLog = "tracker", gossip = "tracker",
  373     trackerTitle = "tracker", trackerObj = "tracker",
  374     zoneArrival = "dungeons", zoneMinimap = "dungeons", zoneMap = "dungeons", zoneTip = "dungeons",
  375     npcTip = "npc", objTip = "npc",
```
addon/WoWFA/Text.lua:22
```
   10 local L = F.L
   11 local Shape = WoWFA_Shape
   12 local T = {}
   13 F.T = T
   14 
   15 local RLM = "\226\128\143"
   16 local LRM = "\226\128\142"
   17 local FA_DIGITS = { "\219\176", "\219\177", "\219\178", "\219\179", "\219\180", "\219\181", "\219\182", "\219\183", "\219\184", "\219\185" }
   18 
   19 T.FAMILIES = { "npc", "zn", "it", "sp", "ob", "qs", "cls", "tm", "fac" }
   20 
   21 function T.Mode()
   22     local m = F.db and F.db.mode
   23     if m == 1 or m == 2 or m == 3 then
   24         return m
   25     end
   26     return 1
   27 end
   28 
   29 function T.Size()
   30     return (F.db and F.db.fontSize) or 12
   31 end
   32 
   33 -- 1.1.0 (the owner: "pick per kind: item names with a border or not, NPC names with a border
   34 -- or not - not one switch for all"; no thick outline): a thin outline per name family,
```
tests/run.lua:386
```
  374     Click(PF.spDesc)
  375     check("v4: the description choice cycles", F.Disp("spellbook", "desc") == 3 or not F.Room.On("textDesc"))
  376     F.Room.Set("textDesc", true)
  377     F.Room.Set("namesSpell", wasSp)
  378     F.db.disp = nil
  379     PF:Hide()
  380 end)
  381 check("rc8 tests ran", okRc8, errRc8)
  382 -- ------------------------------------------------------------------ rc9: colours + no duplicate tooltip lines
  383 local okRc9, errRc9 = pcall(function()
  384     local T = F.T
  385     local m = "x {{zn:Elwynn|ZZ}} y {{cls:Rogue|RR}} z {{sp:Frostbolt|SS}}"
  386     local oldMode, oldCol = F.db.mode, F.db.col
  387     local savedCode = F.Room.Encode()
  388     F.Room.Apply("fa")
  389     F.db.mode = 1
  390     F.db.col = nil
  391     check("colours are off until switched on", T.Markers(m) == "x ZZ y RR z SS", T.Markers(m))
  392     F.db.col = { on = true }
  393     local out = T.Markers(m)
  394     check("zone gets the default green", out:find("|cff4cd964ZZ|r", 1, true) ~= nil, out)
  395     check("a class gets its official colour", out:find("|cfffff569RR|r", 1, true) ~= nil, out)
  396     check("a spell gets the default blue", out:find("|cff5ac8faSS|r", 1, true) ~= nil, out)
  397     F.db.col = { on = true, zn = "off", sp = "red" }
  398     out = T.Markers(m)
```
tests/run.lua:389
```
  377     F.Room.Set("namesSpell", wasSp)
  378     F.db.disp = nil
  379     PF:Hide()
  380 end)
  381 check("rc8 tests ran", okRc8, errRc8)
  382 -- ------------------------------------------------------------------ rc9: colours + no duplicate tooltip lines
  383 local okRc9, errRc9 = pcall(function()
  384     local T = F.T
  385     local m = "x {{zn:Elwynn|ZZ}} y {{cls:Rogue|RR}} z {{sp:Frostbolt|SS}}"
  386     local oldMode, oldCol = F.db.mode, F.db.col
  387     local savedCode = F.Room.Encode()
  388     F.Room.Apply("fa")
  389     F.db.mode = 1
  390     F.db.col = nil
  391     check("colours are off until switched on", T.Markers(m) == "x ZZ y RR z SS", T.Markers(m))
  392     F.db.col = { on = true }
  393     local out = T.Markers(m)
  394     check("zone gets the default green", out:find("|cff4cd964ZZ|r", 1, true) ~= nil, out)
  395     check("a class gets its official colour", out:find("|cfffff569RR|r", 1, true) ~= nil, out)
  396     check("a spell gets the default blue", out:find("|cff5ac8faSS|r", 1, true) ~= nil, out)
  397     F.db.col = { on = true, zn = "off", sp = "red" }
  398     out = T.Markers(m)
  399     check("a family set to off stays plain, another takes its own colour",
  400         out:find("x ZZ y", 1, true) ~= nil and out:find("|cffff6b6bSS|r", 1, true) ~= nil, out)
  401     F.db.mode = 3
```
tests/run.lua:401
```
  389     F.db.mode = 1
  390     F.db.col = nil
  391     check("colours are off until switched on", T.Markers(m) == "x ZZ y RR z SS", T.Markers(m))
  392     F.db.col = { on = true }
  393     local out = T.Markers(m)
  394     check("zone gets the default green", out:find("|cff4cd964ZZ|r", 1, true) ~= nil, out)
  395     check("a class gets its official colour", out:find("|cfffff569RR|r", 1, true) ~= nil, out)
  396     check("a spell gets the default blue", out:find("|cff5ac8faSS|r", 1, true) ~= nil, out)
  397     F.db.col = { on = true, zn = "off", sp = "red" }
  398     out = T.Markers(m)
  399     check("a family set to off stays plain, another takes its own colour",
  400         out:find("x ZZ y", 1, true) ~= nil and out:find("|cffff6b6bSS|r", 1, true) ~= nil, out)
  401     F.db.mode = 3
  402     local l3 = T.Lines("x |cff4cd964ZZ|r y", 400, 12, 3)
  403     check("display mode 3 keeps a colour through its own reordering",
  404         #l3 == 1 and l3[1]:find("|cff4cd964", 1, true) ~= nil and l3[1]:find("|r", 1, true) ~= nil, l3[1])
  405     local lf = T.Lines("|cff4cd964\216\167\216\168|r y", 400, 12, 3)
  406     check("a coloured Persian word stays one coloured block in mode 3",
  407         lf[1]:find("|cff4cd964[^|]+|r") ~= nil and lf[1]:sub(1, 1) == "y", lf[1])
  408     local lw = T.Lines("|cff4cd964aa bb|r cc", 400, 12, 3)
  409     check("a colour span over two words ends before the plain word", lw[1]:find("|cff4cd964aa bb|r cc", 1, true) ~= nil, lw[1])
  410     F.db.mode = 1
  411     F.Room.Set("namesZone", false)
  412     F.db.col = { on = true }
  413     -- rc18 (the owner): a family switched to English keeps the colour he picked
```
tests/run.lua:410
```
  398     out = T.Markers(m)
  399     check("a family set to off stays plain, another takes its own colour",
  400         out:find("x ZZ y", 1, true) ~= nil and out:find("|cffff6b6bSS|r", 1, true) ~= nil, out)
  401     F.db.mode = 3
  402     local l3 = T.Lines("x |cff4cd964ZZ|r y", 400, 12, 3)
  403     check("display mode 3 keeps a colour through its own reordering",
  404         #l3 == 1 and l3[1]:find("|cff4cd964", 1, true) ~= nil and l3[1]:find("|r", 1, true) ~= nil, l3[1])
  405     local lf = T.Lines("|cff4cd964\216\167\216\168|r y", 400, 12, 3)
  406     check("a coloured Persian word stays one coloured block in mode 3",
  407         lf[1]:find("|cff4cd964[^|]+|r") ~= nil and lf[1]:sub(1, 1) == "y", lf[1])
  408     local lw = T.Lines("|cff4cd964aa bb|r cc", 400, 12, 3)
  409     check("a colour span over two words ends before the plain word", lw[1]:find("|cff4cd964aa bb|r cc", 1, true) ~= nil, lw[1])
  410     F.db.mode = 1
  411     F.Room.Set("namesZone", false)
  412     F.db.col = { on = true }
  413     -- rc18 (the owner): a family switched to English keeps the colour he picked
  414     check("a family that is off shows English in its colour", T.Markers(m):find("x |cff4cd964Elwynn|r y", 1, true) ~= nil, T.Markers(m))
  415     F.db.col = { on = true, zn = "off" }
  416     check("a family that is off and has no colour stays plain English", T.Markers(m):find("x Elwynn y", 1, true) ~= nil, T.Markers(m))
  417     F.db.col = nil
  418     check("colours off: the English stays plain", T.Markers(m):find("x Elwynn y", 1, true) ~= nil, T.Markers(m))
  419     F.Room.Set("namesZone", true)
  420 
  421     F.OpenPanel("colors")
  422     local PF = F.PanelFrame()
```
tests/run.lua:429
```
  417     F.db.col = nil
  418     check("colours off: the English stays plain", T.Markers(m):find("x Elwynn y", 1, true) ~= nil, T.Markers(m))
  419     F.Room.Set("namesZone", true)
  420 
  421     F.OpenPanel("colors")
  422     local PF = F.PanelFrame()
  423     check("colours page opens", F.PanelPage() == "colors", F.PanelPage())
  424     F.db.col = nil
  425     Click(PF.col.zn)
  426     check("a colour choice cycles and is saved", F.db.col and F.db.col.zn == "blue", F.db.col and F.db.col.zn)
  427     Click(PF.colOn)
  428     check("the colour switch turns on", F.db.col.on == true)
  429     F.db.col, F.db.mode = oldCol, oldMode
  430     F.Room.Decode(savedCode)
  431     PF:Hide()
  432 
  433     GameTooltip:Hide()
  434     GameTooltip:ClearLines()
  435     T.TipLine(GameTooltip, "A fairly long description line for the tooltip", F.C.text)
  436     local n1 = GameTooltip:NumLines()
  437     T.TipLine(GameTooltip, "A fairly long description line for the tooltip", F.C.text)
  438     check("the same long line is not added twice", GameTooltip:NumLines() == n1, n1 .. " vs " .. GameTooltip:NumLines())
  439     GameTooltip:Hide()
  440 end)
  441 check("rc9 tests ran", okRc9, errRc9)
```
tests/run.lua:1156
```
 1144     F.T.TipPair(zt, "Zz a", "Zz b")
 1145     check("taint: a pair line goes there too", _G["ZzTaintTipTextRight2"] == nil and zt.wfaX.n >= 2)
 1146     zt:ClearLines()
 1147     check("taint: the box empties with the tooltip", zt.wfaX.n == 0 and not zt.wfaX:IsShown())
 1148     local n0 = GameTooltip:NumLines()
 1149     GameTooltip:ClearLines()
 1150     F.T.TipLine(GameTooltip, "Zz an existing line string is still used", F.C.text)
 1151     check("taint: existing game tooltip strings are still used", GameTooltip:NumLines() >= 1, n0)
 1152     GameTooltip:ClearLines()
 1153 end)
 1154 check("taint tests ran", okTx, errTx)
 1155 local okCw, errCw = pcall(function()
 1156     local was = F.db.mode
 1157     F.db.mode = 3
 1158     local long = string.rep("از آن سوی شهر برایت خبر آورده‌ام ", 6)
 1159     local out = F.T.ChatText(long, nil, 20)
 1160     F.db.mode = was
 1161     check("chat: a long Persian line is wrapped by us, not by the chat window", type(out) == "string" and out:find("\n") ~= nil,
 1162         type(out) == "string" and #out or tostring(out))
 1163     local short = F.T.ChatText("سلام", nil, 10)
 1164     check("chat: a short line stays one line", type(short) == "string" and short:find("\n") == nil, short)
 1165     local PF = F.PanelFrame and F.PanelFrame()
 1166     local icons, eyes = 0, 0
 1167     for _, r in ipairs((PF and PF.allRows) or {}) do
 1168         if r.wfaEye then
```
tests/run.lua:1157
```
 1145     check("taint: a pair line goes there too", _G["ZzTaintTipTextRight2"] == nil and zt.wfaX.n >= 2)
 1146     zt:ClearLines()
 1147     check("taint: the box empties with the tooltip", zt.wfaX.n == 0 and not zt.wfaX:IsShown())
 1148     local n0 = GameTooltip:NumLines()
 1149     GameTooltip:ClearLines()
 1150     F.T.TipLine(GameTooltip, "Zz an existing line string is still used", F.C.text)
 1151     check("taint: existing game tooltip strings are still used", GameTooltip:NumLines() >= 1, n0)
 1152     GameTooltip:ClearLines()
 1153 end)
 1154 check("taint tests ran", okTx, errTx)
 1155 local okCw, errCw = pcall(function()
 1156     local was = F.db.mode
 1157     F.db.mode = 3
 1158     local long = string.rep("از آن سوی شهر برایت خبر آورده‌ام ", 6)
 1159     local out = F.T.ChatText(long, nil, 20)
 1160     F.db.mode = was
 1161     check("chat: a long Persian line is wrapped by us, not by the chat window", type(out) == "string" and out:find("\n") ~= nil,
 1162         type(out) == "string" and #out or tostring(out))
 1163     local short = F.T.ChatText("سلام", nil, 10)
 1164     check("chat: a short line stays one line", type(short) == "string" and short:find("\n") == nil, short)
 1165     local PF = F.PanelFrame and F.PanelFrame()
 1166     local icons, eyes = 0, 0
 1167     for _, r in ipairs((PF and PF.allRows) or {}) do
 1168         if r.wfaEye then
 1169             eyes = eyes + 1
```
tests/run.lua:1160
```
 1148     local n0 = GameTooltip:NumLines()
 1149     GameTooltip:ClearLines()
 1150     F.T.TipLine(GameTooltip, "Zz an existing line string is still used", F.C.text)
 1151     check("taint: existing game tooltip strings are still used", GameTooltip:NumLines() >= 1, n0)
 1152     GameTooltip:ClearLines()
 1153 end)
 1154 check("taint tests ran", okTx, errTx)
 1155 local okCw, errCw = pcall(function()
 1156     local was = F.db.mode
 1157     F.db.mode = 3
 1158     local long = string.rep("از آن سوی شهر برایت خبر آورده‌ام ", 6)
 1159     local out = F.T.ChatText(long, nil, 20)
 1160     F.db.mode = was
 1161     check("chat: a long Persian line is wrapped by us, not by the chat window", type(out) == "string" and out:find("\n") ~= nil,
 1162         type(out) == "string" and #out or tostring(out))
 1163     local short = F.T.ChatText("سلام", nil, 10)
 1164     check("chat: a short line stays one line", type(short) == "string" and short:find("\n") == nil, short)
 1165     local PF = F.PanelFrame and F.PanelFrame()
 1166     local icons, eyes = 0, 0
 1167     for _, r in ipairs((PF and PF.allRows) or {}) do
 1168         if r.wfaEye then
 1169             eyes = eyes + 1
 1170             if r.wfaIcon then
 1171                 icons = icons + 1
 1172             end
```
- ok: db.mode: 10 hits

### mode = 1

tests/run.lua:389
```
  377     F.Room.Set("namesSpell", wasSp)
  378     F.db.disp = nil
  379     PF:Hide()
  380 end)
  381 check("rc8 tests ran", okRc8, errRc8)
  382 -- ------------------------------------------------------------------ rc9: colours + no duplicate tooltip lines
  383 local okRc9, errRc9 = pcall(function()
  384     local T = F.T
  385     local m = "x {{zn:Elwynn|ZZ}} y {{cls:Rogue|RR}} z {{sp:Frostbolt|SS}}"
  386     local oldMode, oldCol = F.db.mode, F.db.col
  387     local savedCode = F.Room.Encode()
  388     F.Room.Apply("fa")
  389     F.db.mode = 1
  390     F.db.col = nil
  391     check("colours are off until switched on", T.Markers(m) == "x ZZ y RR z SS", T.Markers(m))
  392     F.db.col = { on = true }
  393     local out = T.Markers(m)
  394     check("zone gets the default green", out:find("|cff4cd964ZZ|r", 1, true) ~= nil, out)
  395     check("a class gets its official colour", out:find("|cfffff569RR|r", 1, true) ~= nil, out)
  396     check("a spell gets the default blue", out:find("|cff5ac8faSS|r", 1, true) ~= nil, out)
  397     F.db.col = { on = true, zn = "off", sp = "red" }
  398     out = T.Markers(m)
  399     check("a family set to off stays plain, another takes its own colour",
  400         out:find("x ZZ y", 1, true) ~= nil and out:find("|cffff6b6bSS|r", 1, true) ~= nil, out)
  401     F.db.mode = 3
```
tests/run.lua:410
```
  398     out = T.Markers(m)
  399     check("a family set to off stays plain, another takes its own colour",
  400         out:find("x ZZ y", 1, true) ~= nil and out:find("|cffff6b6bSS|r", 1, true) ~= nil, out)
  401     F.db.mode = 3
  402     local l3 = T.Lines("x |cff4cd964ZZ|r y", 400, 12, 3)
  403     check("display mode 3 keeps a colour through its own reordering",
  404         #l3 == 1 and l3[1]:find("|cff4cd964", 1, true) ~= nil and l3[1]:find("|r", 1, true) ~= nil, l3[1])
  405     local lf = T.Lines("|cff4cd964\216\167\216\168|r y", 400, 12, 3)
  406     check("a coloured Persian word stays one coloured block in mode 3",
  407         lf[1]:find("|cff4cd964[^|]+|r") ~= nil and lf[1]:sub(1, 1) == "y", lf[1])
  408     local lw = T.Lines("|cff4cd964aa bb|r cc", 400, 12, 3)
  409     check("a colour span over two words ends before the plain word", lw[1]:find("|cff4cd964aa bb|r cc", 1, true) ~= nil, lw[1])
  410     F.db.mode = 1
  411     F.Room.Set("namesZone", false)
  412     F.db.col = { on = true }
  413     -- rc18 (the owner): a family switched to English keeps the colour he picked
  414     check("a family that is off shows English in its colour", T.Markers(m):find("x |cff4cd964Elwynn|r y", 1, true) ~= nil, T.Markers(m))
  415     F.db.col = { on = true, zn = "off" }
  416     check("a family that is off and has no colour stays plain English", T.Markers(m):find("x Elwynn y", 1, true) ~= nil, T.Markers(m))
  417     F.db.col = nil
  418     check("colours off: the English stays plain", T.Markers(m):find("x Elwynn y", 1, true) ~= nil, T.Markers(m))
  419     F.Room.Set("namesZone", true)
  420 
  421     F.OpenPanel("colors")
  422     local PF = F.PanelFrame()
```
- ok: mode = 1: 2 hits

### mode == 1

addon/WoWFA/Modules/Spells.lua:417
```
  405     local tmod = F.mods and F.mods.talents -- rc36: the Talents switch also holds the fallback path
  406     if sec == "talents" and tmod and not tmod.active then
  407         return
  408     end
  409     local tmode = F.Disp and F.Disp(sec, "title") or 2
  410     local dmode = F.Disp and F.Disp(sec, "desc") or 2
  411     local showName = faName ~= nil and F.Room.On("namesSpell") and tmode ~= 3 -- 51-B
  412     -- Brain review: the descriptions are the room's «توضیحات و افکت‌ها» (they
  413     -- used to ride no switch at all, so «کاملاً انگلیسی» still showed Persian)
  414     local showDesc = #found > 0 and F.Room.On("textDesc") and dmode ~= 3
  415     if showName then
  416         local done = false
  417         if tmode == 1 or tmode == 2 then
  418             -- in place: line 1 becomes the Persian name (+ the English under it)
  419             local fs = line_fs(tt, 1, lines[1])
  420             if fs then
  421                 local shown = faName
  422                 if tmode == 2 then
  423                     shown = faName .. "\n" .. name
  424                 end
  425                 done = pcall(T.TipSet, tt, fs, shown, nil, "Left")
  426             end
  427         end
  428         if not done then
  429             T.TipLine(tt, faName, C.gold)
```
addon/WoWFA/Modules/Spells.lua:433
```
  421                 local shown = faName
  422                 if tmode == 2 then
  423                     shown = faName .. "\n" .. name
  424                 end
  425                 done = pcall(T.TipSet, tt, fs, shown, nil, "Left")
  426             end
  427         end
  428         if not done then
  429             T.TipLine(tt, faName, C.gold)
  430         end
  431     end
  432     if showDesc then
  433         if dmode == 1 then
  434             -- in place: the Persian text replaces the English line it translates
  435             local order, byLine = {}, {}
  436             for k, fa in ipairs(found) do
  437                 local i = srcOf[k] or 0
  438                 if not byLine[i] then
  439                     byLine[i] = {}
  440                     order[#order + 1] = i
  441                 end
  442                 byLine[i][#byLine[i] + 1] = T.Prepare(fa)
  443             end
  444             for _, i in ipairs(order) do
  445                 local txt = table.concat(byLine[i], "\n")
```
addon/WoWFA/Modules/Zones.lua:567
```
  555     local dungeon = F.Usable(inInst) and inInst and F.Usable(itype) and (itype == "party" or itype == "raid") or false
  556     local kind = dungeon and (itype == "raid" and L.zone_raid or L.zone_dungeon) or nil
  557     if zone ~= lastZone then
  558         lastZone, lastSub = zone, sub
  559         local zfa = fa(zone)
  560         -- lane-b16: with the zn family off the miss is the user's own switch,
  561         -- not a data gap - never feed it to the health watch. Brain review:
  562         -- 51-B had this inverted (it fed the watch ONLY while the switch was
  563         -- off, i.e. only false misses, and never a real hit)
  564         if F.Room.On("namesZone") then
  565             F:Track("dungeons", zfa ~= nil)
  566         end
  567         if F.Room.On("namesZone") and (mode == 1 or (mode == 2 and dungeon)) then
  568             toast(zfa, sub ~= "" and sub ~= zone and fa(sub) or nil, zfa and kind or nil)
  569         end
  570     elseif sub ~= lastSub then
  571         lastSub = sub
  572         if F.Room.On("namesZone") and mode == 1 and sub ~= "" then
  573             toast(fa(sub), nil, nil, true)
  574         end
  575     end
  576 end
  577 
  578 function M.install()
  579     -- rc15 (the owner: the zone headers of the quest list still showed empty boxes): the
```
addon/WoWFA/Modules/Zones.lua:572
```
  560         -- lane-b16: with the zn family off the miss is the user's own switch,
  561         -- not a data gap - never feed it to the health watch. Brain review:
  562         -- 51-B had this inverted (it fed the watch ONLY while the switch was
  563         -- off, i.e. only false misses, and never a real hit)
  564         if F.Room.On("namesZone") then
  565             F:Track("dungeons", zfa ~= nil)
  566         end
  567         if F.Room.On("namesZone") and (mode == 1 or (mode == 2 and dungeon)) then
  568             toast(zfa, sub ~= "" and sub ~= zone and fa(sub) or nil, zfa and kind or nil)
  569         end
  570     elseif sub ~= lastSub then
  571         lastSub = sub
  572         if F.Room.On("namesZone") and mode == 1 and sub ~= "" then
  573             toast(fa(sub), nil, nil, true)
  574         end
  575     end
  576 end
  577 
  578 function M.install()
  579     -- rc15 (the owner: the zone headers of the quest list still showed empty boxes): the
  580     -- game resets the font of its buttons without a Lua call we can hook, so the font is
  581     -- checked ten times a second (the table holds only the strings we wrote)
  582     local fixer = CreateFrame("Frame")
  583     local acc = 0
  584     fixer:SetScript("OnUpdate", function(_, el)
```
- ok: mode == 1: 4 hits

### function T.Lines

addon/WoWFA/Text.lua:704
```
  692                 else
  693                     p = a + 2
  694                 end
  695             else
  696                 cur = nil
  697                 p = a + 2
  698             end
  699         end
  700     end
  701 end
  702 
  703 -- display lines for a text block in the current (or a forced) mode
  704 function T.Lines(text, width, size, mode, target)
  705     mode = mode or T.Mode()
  706     size = size or T.Size()
  707     text = T.Clean(text)
  708     local out = {}
  709     if mode == 3 then
  710         local wrapped = T.Wrap(text, width or 260, size, target)
  711         carry_colors(wrapped)
  712         for _, ln in ipairs(wrapped) do
  713             out[#out + 1] = (ln == "") and " " or Shape.line(ln)
  714         end
  715     else
  716         for para in string.gmatch(text .. "\n", "([^\n]*)\n") do
```
- ok: function T.Lines: 1 hits
