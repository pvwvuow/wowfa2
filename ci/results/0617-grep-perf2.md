## task 0617-grep-perf2 (script)

**GREEN**


### wrapmemo = 

- ok: wrapmemo = : 0 hits

### wcache = 

addon/WoWFA/Text.lua:550
```
  536 end
  537 
  538 -- --------------------------------------------------------------- wrapping
  539 local measure
  540 -- lane-b12: when the caller gives us the real target font string, measure on
  541 -- IT (GetUnboundedStringWidth on the shaped candidate) - the separate hidden
  542 -- measurer has different metrics and the real string then truncates lines
  543 -- that "fitted" (the quest-pane "..."). Fall back to the hidden measurer.
  544 -- lane-b13: measuring is expensive (SetText per candidate on the target) and
  545 -- T.Set re-wraps up to 5 times, so widths are cached per measurer+size and
  546 -- shared across passes and tooltips (capped; wiped when full).
  547 local wcache, wcache_n = {}, 0
  548 local function cache_width(key, size, shaped, w)
  549     if wcache_n >= 4000 then
  550         wcache = {}
  551         wcache_n = 0
  552     end
  553     local b = wcache[key]
  554     if not b or b.size ~= size then
  555         b = { size = size, m = {} }
  556         wcache[key] = b
  557     end
  558     b.m[shaped] = w
  559     wcache_n = wcache_n + 1
  560 end
  561 local measure
  562 -- inbox/27: the measurer is created at LOAD (never in combat) so that the
  563 -- in-place path, which can run while the player is in combat, only ever
  564 -- touches font-string text.
```
- ok: wcache = : 1 hits

### perfW

addon/WoWFA/Core.lua:107
```
   93     local db = F.db
   94     if not db then
   95         return
   96     end
   97     if type(db.trace) ~= "table" then
   98         db.trace = {}
   99     end
  100     local t = db.trace
  101     t[#t + 1] = { t = GetTime and math.floor(GetTime()) or 0, k = tostring(tag), v = string.sub(tostring(text or ""), 1, 140),
  102         c = (InCombatLockdown and InCombatLockdown()) and 1 or 0 }
  103     while #t > TRACE_CAP do
  104         table.remove(t, 1)
  105     end
  106 end
  107 F.perfW, F.perfE = {}, {}
  108 local prof = debugprofilestop
  109 
  110 function F.Split(s, sep)
  111     local out, pos = {}, 1
  112     while true do
  113         local a = string.find(s, sep, pos, true)
  114         if not a then
  115             out[#out + 1] = string.sub(s, pos)
  116             return out
  117         end
  118         out[#out + 1] = string.sub(s, pos, a - 1)
  119         pos = a + #sep
  120     end
  121 end
```
addon/WoWFA/Core.lua:620
```
  606     end)
  607 end
  608 
  609 function F:Wrap(modId, fn)
  610     return function(...)
  611         local m = F.mods[modId]
  612         if m and not m.active then
  613             return
  614         end
  615         -- 1.1.8: the last WoWFA hook that ran, so a blocked action can name it (Modules/Blocked.lua)
  616         F.lastRun, F.lastRunT = modId, GetTime and GetTime() or 0
  617         local t0 = prof and prof() or 0
  618         local ok, err = pcall(fn, ...)
  619         if prof then
  620             local p = F.perfW[modId]
  621             if not p then
  622                 p = { n = 0, ms = 0 }
  623                 F.perfW[modId] = p
  624             end
  625             p.n = p.n + 1
  626             p.ms = p.ms + (prof() - t0)
  627         end
  628         if not ok then
  629             F:Fault(modId, err)
  630         end
  631     end
  632 end
  633 
  634 function F:Fault(modId, err)
```
addon/WoWFA/Core.lua:623
```
  609 function F:Wrap(modId, fn)
  610     return function(...)
  611         local m = F.mods[modId]
  612         if m and not m.active then
  613             return
  614         end
  615         -- 1.1.8: the last WoWFA hook that ran, so a blocked action can name it (Modules/Blocked.lua)
  616         F.lastRun, F.lastRunT = modId, GetTime and GetTime() or 0
  617         local t0 = prof and prof() or 0
  618         local ok, err = pcall(fn, ...)
  619         if prof then
  620             local p = F.perfW[modId]
  621             if not p then
  622                 p = { n = 0, ms = 0 }
  623                 F.perfW[modId] = p
  624             end
  625             p.n = p.n + 1
  626             p.ms = p.ms + (prof() - t0)
  627         end
  628         if not ok then
  629             F:Fault(modId, err)
  630         end
  631     end
  632 end
  633 
  634 function F:Fault(modId, err)
  635     F:LogError(modId, err)
  636     F.Trace("fault", tostring(modId) .. " " .. tostring(err))
  637     local m = F.mods[modId]
```
- ok: perfW: 5 hits

### function T.Once

addon/WoWFA/Text.lua:839
```
  825     if tt.wfaHooked or not tt.HookScript then
  826         return
  827     end
  828     tt.wfaHooked = true
  829     pcall(tt.HookScript, tt, "OnTooltipCleared", restore)
  830     pcall(tt.HookScript, tt, "OnHide", restore)
  831     pcall(tt.HookScript, tt, "OnSizeChanged", function(self)
  832         if self.wfaX and (self.wfaX.n or 0) > 0 and T.TipExtraLayout then
  833             T.TipExtraLayout(self)
  834         end
  835     end)
  836 end
  837 
  838 -- true when this content was not added to this tooltip yet
  839 function T.Once(tt, key)
  840     hook_tooltip(tt)
  841     if tt.wfaKey == key and tt.wfaLines and tt:NumLines() >= tt.wfaLines then
  842         return false
  843     end
  844     tt.wfaKey = key
  845     return true
  846 end
  847 
  848 -- 1.2.3 (the owner 28 Nov: "sometimes the text is not completely inside the window"): the game sizes a tooltip when it
  849 -- is shown, from the English it had then. Our Persian is rewritten after that and can be taller (a line more) or have
  850 -- a word wider than its box, so the last line fell out of the frame. One moment after the layout the lowest text line
  851 -- and the widest string are measured; a tooltip that is too small is made as big as its text needs. Never in a fight,
  852 -- never on a tooltip of a protected frame (action bars), nothing is written when the text already fits.
  853 local function fit_num(v)
```
- ok: function T.Once: 1 hits

### function T.NameKey

addon/WoWFA/Text.lua:454
```
  440 
  441 function T.Clean(s)
  442     s = tostring(s or "")
  443     s = string.gsub(s, RLM, "")
  444     s = string.gsub(s, LRM, "")
  445     s = string.gsub(s, "\r", "")
  446     return s
  447 end
  448 
  449 -- lane-28 §A3: the shared lookup normalisation for every name table (export
  450 -- and live side, fixture-locked by tests/forever/namekey_fixture.py):
  451 -- curly quotes folded to "'", lower case, ONE leading "The " stripped, spaces
  452 -- collapsed, trimmed. The exporter keys its name tables with the Python twin
  453 -- name_key(), so "The Barrens" and "The  Barrens" resolve to the same row.
  454 function T.NameKey(s)
  455     s = tostring(s or "")
  456     s = string.gsub(s, "\226\128\152", "'") -- U+2018 left single quote
  457     s = string.gsub(s, "\226\128\153", "'") -- U+2019 right single quote
  458     s = string.gsub(s, "\226\128\156", "'") -- U+201C left double quote
  459     s = string.gsub(s, "\226\128\157", "'") -- U+201D right double quote
  460     s = string.lower(s)
  461     s = string.gsub(s, "^%s*the%s+", "")
  462     s = string.gsub(s, "%s+", " ")
  463     s = string.gsub(s, "^ ", "")
  464     s = string.gsub(s, " $", "")
  465     return s
  466 end
  467 
  468 -- full pipeline for data text (owner = the line's owning TEXT switch, 72-A)
```
- ok: function T.NameKey: 1 hits

### function F.Miss

- ok: function F.Miss: 0 hits

### function F:Miss

addon/WoWFA/Core.lua:695
```
  681 
  682 -- rc3 update watch (the owner: "the game and the data will keep updating,
  683 -- always watch for it"): every lookup that MISSES (a spell name, a tooltip
  684 -- line, a zone the data has no Persian for) is remembered once, with a hit
  685 -- counter, in the saved variables (capped). The status page shows the list in
  686 -- a copy box; the next data update translates exactly what the live game
  687 -- shows. The addon never sends it anywhere.
  688 F.MISS_CAP = 400
  689 -- 1.0.9 (the owner: "if the status list grows, does the addon get heavy?"): the list is
  690 -- capped (400 rows, 300 letters each = well under 150 KB) and a known row only counts up.
  691 -- NPC talk and books are many and long, so they get their own share (F.MISS_TALK) and never
  692 -- push the names, alerts and quests out; their full texts are in WoWFA_Harvest anyway.
  693 F.MISS_TALK = 150
  694 local TALK = { dlg = true, say = true, book = true }
  695 function F:Miss(kind, key, sample, ctx)
  696     local db = F.db
  697     if not db or type(key) ~= "string" or key == "" then
  698         return
  699     end
  700     F:MissFresh()
  701     if type(db.miss) ~= "table" then
  702         db.miss, db.missN = {}, 0
  703     end
  704     local id = tostring(kind) .. ":" .. key
  705     local e = db.miss[id]
  706     if e then
  707         e.n = (tonumber(e.n) or 1) + 1
  708         return
  709     end
```
addon/WoWFA/Core.lua:728
```
  714     if talk and (tonumber(db.missTN) or 0) >= F.MISS_TALK then
  715         return
  716     end
  717     db.miss[id] = { k = tostring(kind), t = string.sub(tostring(sample or key), 1, 300),
  718         c = ctx and string.sub(tostring(ctx), 1, 80) or nil, n = 1, b = F.clientBuild or 0 }
  719     db.missN = (tonumber(db.missN) or 0) + 1
  720     if talk then
  721         db.missTN = (tonumber(db.missTN) or 0) + 1
  722     end
  723     F:Fire("miss")
  724 end
  725 
  726 -- rc7: a miss list written by an OLDER build of the addon is stale (the rc6 list
  727 -- still held our own rc3-rc5 output): a new addon version starts a fresh list.
  728 function F:MissFresh()
  729     local db = F.db
  730     if db and db.missV ~= F.VERSION then
  731         db.miss, db.missN, db.missV, db.missTN = {}, 0, F.VERSION, 0
  732     end
  733 end
  734 
  735 function F:ClearMiss()
  736     if F.db then
  737         F.db.miss, F.db.missN, F.db.missTN = {}, 0, 0
  738         F:Fire("miss")
  739     end
  740 end
  741 
  742 local function check_data()
```
- ok: function F:Miss: 2 hits

### function F.Usable

addon/WoWFA/Core.lua:70
```
   56     red = { 1.0, 0.38, 0.33 },
   57     blue = { 0.45, 0.70, 1.0 },
   58 }
   59 
   60 -- ------------------------------------------------------------------ helpers
   61 local issecret = issecretvalue
   62 function F.Secret(v)
   63     if v == nil or issecret == nil then
   64         return false
   65     end
   66     local ok, s = pcall(issecret, v)
   67     return (not ok) or s == true
   68 end
   69 
   70 function F.Usable(v)
   71     return v ~= nil and not F.Secret(v)
   72 end
   73 
   74 function F.After(sec, fn)
   75     if C_Timer and C_Timer.After then
   76         C_Timer.After(sec, fn)
   77         return
   78     end
   79     local f = CreateFrame("Frame")
   80     local t = 0
   81     f:SetScript("OnUpdate", function(self, el)
   82         t = t + el
   83         if t >= sec then
   84             self:SetScript("OnUpdate", nil)
```
- ok: function F.Usable: 1 hits
