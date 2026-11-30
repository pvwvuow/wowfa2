## task 0677-grep-slash (script)

**GREEN**


###  / 

addon/WoWFA/Core.lua:90
```
   86         end
   87     end)
   88 end
   89 
   90 -- 1.2.2 diagnostics (the owner 27 Nov): the last 40 events in db.trace and a timer per hook / event
   91 local TRACE_CAP = 40
   92 function F.Trace(tag, text)
   93     local db = F.db
   94     if not db then
```
addon/WoWFA/Core.lua:237
```
  233     local out = ""
  234     for _ = 1, 8 do
  235         local d = h % 16
  236         out = string.sub(HEX, d + 1, d + 1) .. out
  237         h = (h - d) / 16
  238     end
  239     return out
  240 end
  241 
```
addon/WoWFA/Core.lua:316
```
  312     dlgGossip = true, dlgSay = true, dlgBook = true, -- 1.0.7: NPC talk + books (Modules/Dialog.lua)
  313     shiftEn = true, -- 1.0.7: hold Shift = the game's English original
  314     questie = true, -- 1.1.0: Questie's tooltips + tracker in Persian (Modules/Questie.lua)
  315     gameUi = false, -- 1.2.2 (the owner 27 Nov): the game's own windows stay English until the player turns them on
  316     combatFa = false, -- 1.2.2: write Persian into the quest list / tracker lines during a fight (off: after it)
  317     errors = {},
  318     lastBuild = 0,
  319     lastVersion = "",
  320 }
```
addon/WoWFA/Core.lua:381
```
  377 F.SURF_MOD = SURF_MOD
  378 
  379 -- 51-B: the room owns WHAT translates; Surf survives only as the module gate
  380 -- (db.mods) + the room switch the old surface name folded into. Brain review:
  381 -- the NPC / object name tooltips belong to the NAME switches (namesNpc /
  382 -- namesObj), not to the gossip switch (npcSay)
  383 local SURF_ROOM = {
  384     questPane = "questText", questLog = "questText", gossip = "npcSay",
  385     trackerTitle = "questText", trackerObj = "questText", qobj = "questText",
```
addon/WoWFA/Core.lua:393
```
  389 
  390 -- 104 STEP A (Brain/owner 19 Nov) + the 107 A scope fix: the v1.0 release
  391 -- lock. ONE table; the name kinds ride in it too. The owner added SPELLS +
  392 -- TALENTS to v1.0 (RELEASE_V1.md scope line, order 104b), so LOCKED in v1.0 =
  393 -- items / npc / dungeons and the Names kinds item/npc ONLY. SHIPPING: quests,
  394 -- tracker, zone names (namesZone), and the SPELL surfaces - the spellbook
  395 -- module (Modules/Spells.lua, id "spellbook", order 5: the spellbook + spell
  396 -- tooltips via GameTooltip.SetSpell) and the talents module (Modules/Spells.lua,
  397 -- id "talents", order 6: the talent tooltips via GameTooltip.SetTalent + the
```
addon/WoWFA/Core.lua:546
```
  542         p.ms = p.ms + (prof() - t0)
  543     end
  544 end)
  545 
  546 -- internal signals (state changes -> panel / minimap button)
  547 local signals = {}
  548 function F:Listen(name, fn)
  549     signals[name] = signals[name] or {}
  550     table.insert(signals[name], fn)
```
addon/WoWFA/Diag.lua:3
```
    1 -- WoWFA Forever 1.2.2 - diagnostics (the owner 27 Nov: "a temporary buff comes on my head and then every buff
    2 -- and many texts turn English", and "the addon feels heavy"). Two things, both printed in the report:
    3 --   * a ring of the last 40 events (db.trace, kept over a /reload): a fight starts / ends, a new buff on the
    4 --     player (its name when the game lets us read it), a change of the game's addon restrictions, a module that
    5 --     faults or changes state, a module that comes back after a fight. Every line has the time (t=) and a "c"
    6 --     when it happened in combat
    7 --   * a timer per module hook and per event (F.perfW / F.perfE, filled in Core.lua), and the addon's memory
```
addon/WoWFA/Diag.lua:7
```
    3 --   * a ring of the last 40 events (db.trace, kept over a /reload): a fight starts / ends, a new buff on the
    4 --     player (its name when the game lets us read it), a change of the game's addon restrictions, a module that
    5 --     faults or changes state, a module that comes back after a fight. Every line has the time (t=) and a "c"
    6 --     when it happened in combat
    7 --   * a timer per module hook and per event (F.perfW / F.perfE, filled in Core.lua), and the addon's memory
    8 -- Nothing of the game is written. Every call is wrapped in pcall.
    9 
   10 local F = WoWFAF
   11 
```
- ok:  / : 196 hits

### \n", " / 

- ok: \n", " / : 0 hits
