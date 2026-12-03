## task 0787-grep-pages (script)

**GREEN**


### colours page opens

tests/run.lua:423
```
  420 
  421     F.OpenPanel("colors")
  422     local PF = F.PanelFrame()
  423     check("colours page opens", F.PanelPage() == "colors", F.PanelPage())
  424     F.db.col = nil
  425     Click(PF.col.zn)
  426     check("a colour choice cycles and is saved", F.db.col and F.db.col.zn == "blue", F.db.col and F.db.col.zn)
```
- ok: colours page opens: 1 hits

### "colors"

addon/WoWFA/Panel.lua:28
```
   25 local pages, navbtns, active = {}, {}, nil
   26 local SHIPPED = { "quests", "tracker", "dungeons", "npc", "spellbook", "talents" }
   27 local ROOM_KEYS = { "namesZone", "namesSpell", "namesClass", "namesQuest", "terms", "questText", "npcSay", "faDigits", "namesNpc" }
   28 local SECTIONS = { "general", "quests", "map", "npc", "chat", "game", "spellbook", "sizes", "colors", "share", "dub", "more", "health", "about" }
   29 -- the ids of the older panels still work (F.OpenPanel("health"), the tests)
   30 local ALIAS = { room = "general", mods = "general", display = "general", home = "general", welcome = "general",
   31     tracker = "quests", dialog = "npc", talents = "spellbook" }
```
addon/WoWFA/Panel.lua:1264
```
 1261     end_page()
 1262 
 1263     -- ===================================================== Colours and outline
 1264     begin_page("colors")
 1265     panel.colOn = tog(PN.colOn, PN.colOn_d,
 1266         function() return F.db.col and F.db.col.on and true or false end,
 1267         function(v) F.ColSetOn(v) end, "text")
```
tests/run.lua:421
```
  418     check("colours off: the English stays plain", T.Markers(m):find("x Elwynn y", 1, true) ~= nil, T.Markers(m))
  419     F.Room.Set("namesZone", true)
  420 
  421     F.OpenPanel("colors")
  422     local PF = F.PanelFrame()
  423     check("colours page opens", F.PanelPage() == "colors", F.PanelPage())
  424     F.db.col = nil
```
tests/run.lua:423
```
  420 
  421     F.OpenPanel("colors")
  422     local PF = F.PanelFrame()
  423     check("colours page opens", F.PanelPage() == "colors", F.PanelPage())
  424     F.db.col = nil
  425     Click(PF.col.zn)
  426     check("a colour choice cycles and is saved", F.db.col and F.db.col.zn == "blue", F.db.col and F.db.col.zn)
```
- ok: "colors": 4 hits

### "sizes"

addon/WoWFA/Panel.lua:28
```
   25 local pages, navbtns, active = {}, {}, nil
   26 local SHIPPED = { "quests", "tracker", "dungeons", "npc", "spellbook", "talents" }
   27 local ROOM_KEYS = { "namesZone", "namesSpell", "namesClass", "namesQuest", "terms", "questText", "npcSay", "faDigits", "namesNpc" }
   28 local SECTIONS = { "general", "quests", "map", "npc", "chat", "game", "spellbook", "sizes", "colors", "share", "dub", "more", "health", "about" }
   29 -- the ids of the older panels still work (F.OpenPanel("health"), the tests)
   30 local ALIAS = { room = "general", mods = "general", display = "general", home = "general", welcome = "general",
   31     tracker = "quests", dialog = "npc", talents = "spellbook" }
```
addon/WoWFA/Panel.lua:1228
```
 1225     end_page()
 1226 
 1227     -- ===================================================== Font sizes
 1228     begin_page("sizes")
 1229     header(PN.h_size)
 1230     panel.fontSize = slider(PN.fontSize, 9, 20, 1,
 1231         function() return F.db.fontSize end,
```
- ok: "sizes": 2 hits

### PanelPage

addon/WoWFA/Panel.lua:1880
```
 1877     return panel
 1878 end
 1879 
 1880 function F.PanelPage()
 1881     return active
 1882 end
 1883 
```
tests/run.lua:345
```
  342     F.OpenPanel("spellbook")
  343     RunTimers()
  344     local PF = F.PanelFrame()
  345     check("panel opens on the asked section", F.PanelPage() == "spellbook", F.PanelPage())
  346     F.OpenPanel("room")
  347     check("old page ids map to General", F.PanelPage() == "general", F.PanelPage())
  348     local allNav = true
```
tests/run.lua:347
```
  344     local PF = F.PanelFrame()
  345     check("panel opens on the asked section", F.PanelPage() == "spellbook", F.PanelPage())
  346     F.OpenPanel("room")
  347     check("old page ids map to General", F.PanelPage() == "general", F.PanelPage())
  348     local allNav = true
  349     for _, id in ipairs(F.PANEL_SECTIONS) do
  350         if not (PF.nav and PF.nav[id]) then
```
tests/run.lua:356
```
  353     end
  354     check("every section has a side menu button", allNav)
  355     Click(PF.nav.map)
  356     check("the side menu switches the section", F.PanelPage() == "map", F.PanelPage())
  357     -- panel v4: one name row and one description row for the spells, the talents may differ
  358     local wasSp = F.Room.On("namesSpell")
  359     F.Room.Set("namesSpell", true)
```
tests/run.lua:423
```
  420 
  421     F.OpenPanel("colors")
  422     local PF = F.PanelFrame()
  423     check("colours page opens", F.PanelPage() == "colors", F.PanelPage())
  424     F.db.col = nil
  425     Click(PF.col.zn)
  426     check("a colour choice cycles and is saved", F.db.col and F.db.col.zn == "blue", F.db.col and F.db.col.zn)
```
tests/run.lua:490
```
  487     check("an empty code is refused", F.Room.ShareImport("  ") == nil)
  488     -- the panel: the NPC and Share sections
  489     F.OpenPanel("npc")
  490     check("the panel opens the NPC section", F.PanelPage() == "npc")
  491     local PF = F.PanelFrame()
  492     check("the NPC section has its display choice", PF.npcName ~= nil)
  493     Click(PF.npcName)
```
- ok: PanelPage: 6 hits
