## task 0678-grep-miss (script)

**GREEN**


### function F:Miss

addon/WoWFA/Core.lua:695
```
  665     else
  666         m.miss = m.miss + 1
  667     end
  668     if stale then
  669         m.stale = m.stale + 1
  670     end
  671     if m.health or not m.watchMiss then
  672         return
  673     end
  674     local bad = (m.miss >= 15 and m.miss > m.seen * 0.7) or (m.stale >= 20 and m.stale > m.seen * 0.3)
  675     if bad then
  676         m.health = "miss"
  677         F:Refresh()
  678         F:Notify("miss", string.format(L.t_miss, L[m.nameKey] or m.id), L.en[m.nameKey] or m.id)
  679     end
  680 end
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
  710     if (tonumber(db.missN) or 0) >= F.MISS_CAP then
  711         return
  712     end
  713     local talk = TALK[tostring(kind)]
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
```
addon/WoWFA/Core.lua:728
```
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
  710     if (tonumber(db.missN) or 0) >= F.MISS_CAP then
  711         return
  712     end
  713     local talk = TALK[tostring(kind)]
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
  743     local D = WoWFA_FData
  744     F.D = type(D) == "table" and D or {}
  745     if type(D) ~= "table" or type(D.meta) ~= "table" then
  746         F.dataState = "nodata"
  747     elseif tonumber(D.meta.schema) ~= F.SCHEMA then
  748         F.dataState = "schema"
  749     else
  750         F.dataState = "ok"
  751     end
  752     F.dataBuild = (type(D) == "table" and type(D.meta) == "table" and tonumber(D.meta.buildNum)) or 0
  753     F.dataBuildText = (type(D) == "table" and type(D.meta) == "table" and D.meta.build) or "-"
  754     F.dataVersion = string.match(tostring(F.dataBuildText), "^(%d+%.%d+%.%d+)") or ""
  755     F.buildNewer = F.dataBuild > 0 and (F.clientBuild or 0) > F.dataBuild
  756     F.patchNewer = F.dataVersion ~= "" and F.CompareVersion(F.clientVersion or "", F.dataVersion) > 0
  757 end
  758 
```
- ok: function F:Miss: 2 hits

### misses=

addon/WoWFA/Modules/Beacon.lua:73
```
   43 
   44 function B.IsOn()
   45     local s = store()
   46     return s ~= nil and s.on == true
   47 end
   48 
   49 local function total()
   50     if not F.db then
   51         return 0
   52     end
   53     F:MissFresh()
   54     return tonumber(F.db.missN) or 0
   55 end
   56 
   57 -- the same line the status page shows (kind :: text :: context :: xCount ;; errors ;; combat)
   58 function B.ReportText()
   59     F:MissFresh()
   60     local d = F.db or {}
   61     local list = {}
   62     for _, e in pairs(type(d.miss) == "table" and d.miss or {}) do
   63         list[#list + 1] = e
   64     end
   65     table.sort(list, function(a, b)
   66         local x, y = tonumber(a.n) or 0, tonumber(b.n) or 0
   67         if x ~= y then
   68             return x > y
   69         end
   70         return tostring(a.t) < tostring(b.t)
   71     end)
   72     local errs = type(d.errors) == "table" and d.errors or {}
   73     local out = { string.format("WoWFA %s b%s misses=%d errors=%d", tostring(F.VERSION),
   74         tostring(F.clientBuildText or "?"), #list, #errs) }
   75     for i = 1, #list do
   76         local e = list[i]
   77         local t = string.gsub(tostring(e.t or ""), "|", "!")
   78         t = string.gsub(t, "%c+", " / ")
   79         out[#out + 1] = string.format("%s :: %s :: %s :: x%d", tostring(e.k), t, tostring(e.c or ""), tonumber(e.n) or 1)
   80     end
   81     for i = 1, math.min(5, #errs) do
   82         local e = errs[i]
   83         local msg = string.gsub(string.sub(tostring(e.e), 1, 160), "|", "!")
   84         msg = string.gsub(msg, "%c+", " / ")
   85         out[#out + 1] = string.format("err :: [%s] %s :: x%d", tostring(e.m), msg, tonumber(e.n) or 1)
   86     end
   87     for _, c in ipairs(type(d.combatDiff) == "table" and d.combatDiff or {}) do
   88         local cv = string.gsub(tostring(c.v), "|", "!")
   89         out[#out + 1] = string.format("combat :: %s :: %s :: x%d", tostring(c.k), cv, tonumber(c.n) or 1)
   90     end
   91     for k, n in pairs(type(d.combatSkip) == "table" and d.combatSkip or {}) do
   92         out[#out + 1] = string.format("combatskip :: %s :: x%d", tostring(k), tonumber(n) or 1)
   93     end
   94     for _, l in ipairs(F.DiagLines and F.DiagLines() or {}) do
   95         out[#out + 1] = l
   96     end
   97     return table.concat(out, " ;; ")
   98 end
   99 
  100 -- what the report is about, in the words a player knows: kind of the row -> a group
  101 local GROUP = { npc = "npc", object = "npc", quest = "quest", qtext = "quest", qold = "quest", obj = "quest",
  102     spell = "spell", tpl = "spell", tip = "spell", zone = "zone", ui = "ui", sys = "sys", alert = "sys",
  103     dlg = "talk", say = "talk", book = "talk" }
```
addon/WoWFA/Panel.lua:344
```
  314         local out = {}
  315         for i = 1, math.min(5, #errs) do
  316             local e = errs[i]
  317             local msg = (string.gsub(string.sub(tostring(e.e), 1, 160), "|", "||"))
  318             out[#out + 1] = string.format("[%s] %s (x%d) v%s b%s", tostring(e.m), msg, tonumber(e.n) or 1,
  319                 tostring(e.v or "?"), tostring(e.b or "?"))
  320         end
  321         health.errList:SetFixed(table.concat(out, "\n"))
  322     end
  323     -- ONE line holds everything a report needs: the misses (kind :: text :: context :: xCount,
  324     -- most seen first) and the last errors
  325     if health.missList then
  326         F:MissFresh()
  327         local list, kinds, order = {}, {}, {}
  328         for _, e in pairs(F.db and type(F.db.miss) == "table" and F.db.miss or {}) do
  329             list[#list + 1] = e
  330             local k = tostring(e.k or "?")
  331             if not kinds[k] then
  332                 kinds[k] = 0
  333                 order[#order + 1] = k
  334             end
  335             kinds[k] = kinds[k] + 1
  336         end
  337         table.sort(list, function(a, b)
  338             local x, y2 = tonumber(a.n) or 0, tonumber(b.n) or 0
  339             if x ~= y2 then
  340                 return x > y2
  341             end
  342             return tostring(a.t) < tostring(b.t)
  343         end)
  344         local out = { string.format("WoWFA %s b%s misses=%d errors=%d", tostring(F.VERSION), tostring(F.clientBuildText or "?"), #list, #errs) }
  345         for i = 1, #list do
  346             local e = list[i]
  347             local t = string.gsub(tostring(e.t or ""), "|", "!")
  348             t = string.gsub(t, "[\r\n]+", " / ")
  349             out[#out + 1] = string.format("%s :: %s :: %s :: x%d", tostring(e.k), t, tostring(e.c or ""), tonumber(e.n) or 1)
  350         end
  351         for i = 1, math.min(5, #errs) do
  352             local e = errs[i]
  353             local msg = string.gsub(string.sub(tostring(e.e), 1, 160), "|", "!")
  354             msg = string.gsub(msg, "[\r\n]+", " / ")
  355             out[#out + 1] = string.format("err :: [%s] %s :: x%d", tostring(e.m), msg, tonumber(e.n) or 1)
  356         end
  357         -- 1.2.0: what changed during the last fights (CombatWatch.lua)
  358         for _, c in ipairs(F.db and type(F.db.combatDiff) == "table" and F.db.combatDiff or {}) do
  359             local cv = string.gsub(tostring(c.v), "|", "!")
  360             out[#out + 1] = string.format("combat :: %s :: %s :: x%d", tostring(c.k), cv, tonumber(c.n) or 1)
  361         end
  362         -- 1.2.2: which guard held a write back during a fight (how many fights)
  363         for k, n in pairs(F.db and type(F.db.combatSkip) == "table" and F.db.combatSkip or {}) do
  364             out[#out + 1] = string.format("combatskip :: %s :: x%d", tostring(k), tonumber(n) or 1)
  365         end
  366         for _, l in ipairs(F.DiagLines and F.DiagLines() or {}) do
  367             out[#out + 1] = l
  368         end
  369         local line = table.concat(out, " ;; ")
  370         if health.missList.wfaFixed ~= line and health.copyMsg then
  371             health.copyMsg:SetFa(" ", PW - 30)
  372         end
  373         health.missList:SetFixed(line)
  374         if #list == 0 then
```
- ok: misses=: 6 hits
