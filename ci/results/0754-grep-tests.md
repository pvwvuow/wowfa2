## task 0754-grep-tests (script)

**GREEN**


### os.exit

tests/run.lua:27
```
   21 
   22 -- ---------------------------------------------------------------- load the TOC
   23 local toc = ROOT .. "/WoWFA_Forever.toc"
   24 local fh = io.open(toc, "r")
   25 check("toc exists", fh ~= nil, toc)
   26 if not fh then
   27     os.exit(1)
   28 end
   29 local nfiles = 0
   30 for line in fh:lines() do
   31     line = line:gsub("\r$", "")
   32     if line ~= "" and not line:find("^##") then
   33         local p = ROOT .. "/" .. line:gsub("\\", "/")
```
tests/run.lua:47
```
   41     end
   42 end
   43 fh:close()
   44 local F = WoWFAF
   45 check("addon table", type(F) == "table")
   46 if type(F) ~= "table" then
   47     os.exit(1)
   48 end
   49 
   50 FireEvent("ADDON_LOADED", "WoWFA")
   51 FireEvent("PLAYER_LOGIN")
   52 FireEvent("PLAYER_ENTERING_WORLD")
   53 RunTimers()
```
tests/run.lua:1416
```
 1410     local q1, q2 = string.find(s4, "damage", 1, true), string.find(s4, "6%", 1, true)
 1411     check("bidi: 6% damage after Persian reads 6% first", q1 and q2 and q1 < q2, s4)
 1412 end)
 1413 check("bidi tests ran", okBd, errBd)
 1414 
 1415 print(string.format("%d passed, %d failed (%d files loaded)", passes, fails, nfiles))
 1416 os.exit(fails == 0 and 0 or 1)
 1417 
```
- ok: os.exit: 3 hits

### Shape.line(

addon/WoWFA/Text.lua:498
```
  492 
  493 function T.ShapeLine(s, mode)
  494     mode = mode or T.Mode()
  495     if mode == 2 then
  496         return s
  497     elseif mode == 3 then
  498         return Shape.line(s)
  499     end
  500     return Shape.shape_only(s)
  501 end
  502 
  503 -- Brain 59 (the owner's r7 debug report: "Text.lua:495: attempt to perform
  504 -- boolean test on a secret boolean value (execution tainted by 'WoWFA')"):
```
addon/WoWFA/Text.lua:713
```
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
  717             out[#out + 1] = T.ShapeLine(para, mode)
  718         end
  719     end
```
- ok: Shape.line(: 2 hits

### camp benefits

addon/WoWFA/Modules/Spells.lua:353
```
  347             if not fa and not lst then
  348                 local alts = gender_alts(key)
  349                 if alts then
  350                     fa = tpl[alts[1]] or tpl[alts[2]]
  351                 end
  352             end
  353             -- 1.2.4 (the owner 29 Nov: the camp benefits buff lists one line per camp item, so every
  354             -- combination of items was a new miss): a text of several lines that has no row as a whole is
  355             -- looked up line by line, and shown only when EVERY line has a row
  356             local pre = nil
  357             if not fa and not lst and string.find(text, "[\r\n]") then
  358                 local outp, allok = {}, true
  359                 for ln in string.gmatch(text, "[^\r\n]+") do
```
- ok: camp benefits: 1 hits

### RunTip(

tests/lua/wow_mock.lua:295
```
  289     local orig = tbl[name]
  290     tbl[name] = function(...) local r = { orig(...) }; fn(...); return (unpack or table.unpack)(r) end
  291 end
  292 TooltipDataProcessor = { cbs = {} }
  293 function TooltipDataProcessor.AddTooltipPostCall(t, fn) TooltipDataProcessor.cbs[t] = TooltipDataProcessor.cbs[t] or {}; table.insert(TooltipDataProcessor.cbs[t
  294 Enum = { TooltipDataType = { Item = 0, Spell = 1, Unit = 2, Object = 33 } }
  295 function RunTip(kind, tt, data) for _, fn in ipairs(TooltipDataProcessor.cbs[Enum.TooltipDataType[kind]] or {}) do fn(tt, data) end; if WoWFAF and WoWFAF.TipPos
  296 C_Timer = { After = function(s, fn) table.insert(timers, fn) end }
  297 function RunTimers() local n = 0; while #timers > 0 and n < 200 do local fn = table.remove(timers, 1); fn(); n = n + 1 end end
  298 C_ChatInfo = { RegisterAddonMessagePrefix = function() return true end, SendAddonMessage = function(p, m, c) print("SEND", p, m, c) end }
  299 MOCK = { build = "70800", questID = 0, title = "", zone = "Ashenvale", sub = "Splintertree Post", inInst = false, itype = "none", unitName = nil, guids = {}, me
  300 MOCK.itemNames = {} -- id -> client-side name; the client item lookups resolve only these (lane-a11 C)
  301 function GetItemInfo(id) return MOCK.itemNames[id] end
```
tests/run.lua:155
```
  149 end
  150 check("templates + spell names shipped", tkey ~= nil and skey ~= nil)
  151 local live = tkey:gsub("#", "7")
  152 GameTooltip:ClearLines()
  153 GameTooltip:AddLine(skey)
  154 GameTooltip:AddLine(live)
  155 RunTip("Spell", GameTooltip, nil)
  156 local lines = GameTooltip:TipLines()
  157 local anyFa = false
  158 for _, l in ipairs(lines) do
  159     if non_ascii(l) then
  160         anyFa = true
  161     end
```
tests/run.lua:169
```
  163 check("spell tooltip gets Persian (" .. tkey:sub(1, 40) .. ")", anyFa, table.concat(lines, " / "))
  164 -- rc4: the client writes "she" for a female character; the data is keyed "he"
  165 D.tpl["zz test he will be dazed for # sec"] = "{0} ثانیه گیج"
  166 GameTooltip:ClearLines()
  167 GameTooltip:AddLine(skey)
  168 GameTooltip:AddLine("Zz test she will be dizzy for 4 sec.")
  169 RunTip("Spell", GameTooltip, nil)
  170 local nCtl = #GameTooltip:TipLines() -- control: no template for this line
  171 GameTooltip:ClearLines()
  172 GameTooltip:AddLine(skey)
  173 GameTooltip:AddLine("Zz test she will be dazed for 4 sec.")
  174 RunTip("Spell", GameTooltip, nil)
  175 local nG = #GameTooltip:TipLines()
```
tests/run.lua:174
```
  168 GameTooltip:AddLine("Zz test she will be dizzy for 4 sec.")
  169 RunTip("Spell", GameTooltip, nil)
  170 local nCtl = #GameTooltip:TipLines() -- control: no template for this line
  171 GameTooltip:ClearLines()
  172 GameTooltip:AddLine(skey)
  173 GameTooltip:AddLine("Zz test she will be dazed for 4 sec.")
  174 RunTip("Spell", GameTooltip, nil)
  175 local nG = #GameTooltip:TipLines()
  176 check("female-text tooltip matches the male-keyed template", nG == nCtl + 1, nG .. " vs control " .. nCtl)
  177 D.tpl["zz test he will be dazed for # sec"] = nil
  178 -- rc4: a plain GameTooltip (no Spell data: the Forever talent frame) translates too
  179 GameTooltip:Hide()
  180 GameTooltip:ClearLines()
```
tests/run.lua:193
```
  187     if non_ascii(l) then
  188         plFa = true
  189     end
  190 end
  191 check("plain talent-style tooltip gets Persian (OnShow fallback)", plFa, table.concat(pl, " / "))
  192 local nP = #pl
  193 RunTip("Spell", GameTooltip, nil)
  194 check("the post-call after the fallback adds nothing twice", #GameTooltip:TipLines() == nP,
  195     #GameTooltip:TipLines() .. " vs " .. nP)
  196 
  197 -- ------------------------------------------------------------------ rc6: own Persian + spec tooltips
  198 local okRc6, errRc6 = pcall(function()
  199     F:ClearMiss()
```
tests/run.lua:204
```
  198 local okRc6, errRc6 = pcall(function()
  199     F:ClearMiss()
  200     GameTooltip:Hide()
  201     GameTooltip:ClearLines()
  202     GameTooltip:AddLine("Zz Not A Known Spell")
  203     GameTooltip:AddLine("این یک خط فارسی کاملاً بلند است که خودِ افزونه نوشته است")
  204     RunTip("Spell", GameTooltip, nil)
  205     local n = 0
  206     for _, e in pairs(F.db.miss or {}) do
  207         if e.k == "tpl" then
  208             n = n + 1
  209         end
  210     end
```
tests/run.lua:215
```
  209         end
  210     end
  211     check("own Persian line is never logged as a miss", n == 0, n)
  212     GameTooltip:ClearLines()
  213     GameTooltip:AddLine("Zz Not A Known Spell Two")
  214     GameTooltip:AddLine("This is a long English description line that has no translation yet.")
  215     RunTip("Spell", GameTooltip, nil)
  216     n = 0
  217     for _, e in pairs(F.db.miss or {}) do
  218         if e.k == "tpl" then
  219             n = n + 1
  220         end
  221     end
```
tests/run.lua:272
```
  266     end
  267     F:ClearMiss()
  268     GameTooltip:Hide()
  269     GameTooltip:ClearLines()
  270     GameTooltip:AddLine(skey)
  271     GameTooltip:AddLine("Zz test header:\r\nZzCloth\r\nZzUnknownWord")
  272     RunTip("Spell", GameTooltip, nil)
  273     local base = #GameTooltip:TipLines()
  274     check("a list with an unknown word stays English (no list lines added)", base >= 2 and base <= 3, base)
  275     GameTooltip:Hide()
  276     GameTooltip:ClearLines()
  277     GameTooltip:AddLine(skey)
  278     GameTooltip:AddLine("Zz test header:\r\nZzCloth\r\nZzLeather")
```
tests/run.lua:279
```
  273     local base = #GameTooltip:TipLines()
  274     check("a list with an unknown word stays English (no list lines added)", base >= 2 and base <= 3, base)
  275     GameTooltip:Hide()
  276     GameTooltip:ClearLines()
  277     GameTooltip:AddLine(skey)
  278     GameTooltip:AddLine("Zz test header:\r\nZzCloth\r\nZzLeather")
  279     RunTip("Spell", GameTooltip, nil)
  280     local ls = GameTooltip:TipLines()
  281     check("a known list line gets Persian header + 2 words", #ls == base + 3 and non_ascii(ls[#ls]) and non_ascii(ls[#ls - 2]),
  282         #ls .. " vs base " .. base .. " / " .. table.concat(ls, " / "))
  283     for k in pairs(rows) do
  284         ui[k] = had[k]
  285     end
```
tests/run.lua:317
```
  311 
  312     local function tip()
  313         GameTooltip:Hide()
  314         GameTooltip:ClearLines()
  315         GameTooltip:AddLine(skey)
  316         GameTooltip:AddLine(live)
  317         RunTip("Spell", GameTooltip, nil)
  318         return GameTooltip:TipLines()
  319     end
  320     F.db.disp = { title = 1, desc = 2 }
  321     local ls = tip()
  322     check("title 1: the English name is replaced in place by Persian",
  323         non_ascii(ls[1]) and not ls[1]:find(skey, 1, true) and ls[2] == live, #ls .. " / " .. table.concat(ls, " / "))
```
- ok: RunTip(: 10 hits

### local function ok(

- ok: local function ok(: 0 hits

### local function eq(

- ok: local function eq(: 0 hits

### dofile(

tests/run.lua:6
```
    1 -- WoWFA v1 runtime tests: the built addon (out/dist/WoWFA) on the WoW mock, under
    2 -- lua5.1 (WoW's Lua). Run by tools/ci.py from the repo root: lua5.1 tests/run.lua <dist>
    3 -- Every check names WHAT broke; any failure exits 1 and turns CI red.
    4 local ROOT = arg[1] or "out/dist/WoWFA"
    5 WOWFA_TEST_UNLOCK = false -- test the REAL release lock, never the mock's dev unlock
    6 dofile("tests/lua/wow_mock.lua")
    7 
    8 local passes, fails = 0, 0
    9 local function check(name, cond, detail)
   10     if cond then
   11         passes = passes + 1
   12         print("ok   " .. name)
```
- ok: dofile(: 1 hits

### L.GAMEUI

addon/WoWFA/Locale_UI.lua:172
```
  166     { "Change Name/Icon", "تغییر نام و آیکون" }, { "Macro", "ماکرو" }, { "Clock", "ساعت" },
  167     { "Stopwatch", "زمان~سنج" }, { "Alarm", "هشدار" }, { "Use Local Time", "استفاده از زمان محلی" },
  168     { "24 Hour Mode", "حالت 24 ساعته" }, { "Dressing Room", "اتاق پرو" }, { "Undress", "درآوردن لباس" },
  169     { "Inspect", "بازرسی" }, { "Stable", "اصطبل" }, { "Loyalty", "وفاداری" }, { "Diet", "رژیم غذایی" },
  170 }
  171 
  172 L.GAMEUI = {}
  173 for _, e in ipairs(ROWS) do
  174     L.GAMEUI[#L.GAMEUI + 1] = { e[1], fa(e[2]), e[3] }
  175 end
  176 
```
addon/WoWFA/Locale_UI.lua:174
```
  168     { "24 Hour Mode", "حالت 24 ساعته" }, { "Dressing Room", "اتاق پرو" }, { "Undress", "درآوردن لباس" },
  169     { "Inspect", "بازرسی" }, { "Stable", "اصطبل" }, { "Loyalty", "وفاداری" }, { "Diet", "رژیم غذایی" },
  170 }
  171 
  172 L.GAMEUI = {}
  173 for _, e in ipairs(ROWS) do
  174     L.GAMEUI[#L.GAMEUI + 1] = { e[1], fa(e[2]), e[3] }
  175 end
  176 
```
addon/WoWFA/Locale_UI2.lua:229
```
  223     { "CALENDAR_FILTER_RAID_LOCKOUTS", "قفل~های فعال ریدها" },
  224     { "CALENDAR_FILTER_RAID_RESETS", "ریست~های ریدها" },
  225     { "CALENDAR_VIEW_EVENT_SETSTATUS", "وضعیت خودت را مشخص کن:" },
  226     { "CALENDAR_DELETE_EVENT_CONFIRM", "مطمئنی می~خواهی این رویداد را حذف کنی؟" },
  227 }
  228 
  229 L.GAMEUI = L.GAMEUI or {}
  230 for _, e in ipairs(ROWS) do
  231     L.GAMEUI[#L.GAMEUI + 1] = { e[1], fa(e[2]), e[3] }
  232 end
  233 
```
addon/WoWFA/Locale_UI2.lua:231
```
  225     { "CALENDAR_VIEW_EVENT_SETSTATUS", "وضعیت خودت را مشخص کن:" },
  226     { "CALENDAR_DELETE_EVENT_CONFIRM", "مطمئنی می~خواهی این رویداد را حذف کنی؟" },
  227 }
  228 
  229 L.GAMEUI = L.GAMEUI or {}
  230 for _, e in ipairs(ROWS) do
  231     L.GAMEUI[#L.GAMEUI + 1] = { e[1], fa(e[2]), e[3] }
  232 end
  233 
```
addon/WoWFA/Locale_UI3.lua:77
```
   71     { "Create Macros", "ساخت ماکرو", "MacroFrame" },
   72     { "Currently Selected", "انتخاب فعلی", "MacroFrame" },
   73     { "Drag an icon here to use it as your display", "برای استفاده به~عنوان نمایش، یک آیکن را به اینجا بکشید", "MacroFrame" },
   74     { "Enter Macro Commands", "دستورهای ماکرو را وارد کنید", "MacroFrame" },
   75 }
   76 
   77 L.GAMEUI = L.GAMEUI or {}
   78 for _, e in ipairs(ROWS) do
   79     L.GAMEUI[#L.GAMEUI + 1] = { e[1], fa(e[2]), e[3] }
   80 end
   81 
   82 -- a system line only the server sends (no GlobalStrings name): the row is named by its English text
   83 L.SYSMSG = L.SYSMSG or {}
```
addon/WoWFA/Locale_UI3.lua:79
```
   73     { "Drag an icon here to use it as your display", "برای استفاده به~عنوان نمایش، یک آیکن را به اینجا بکشید", "MacroFrame" },
   74     { "Enter Macro Commands", "دستورهای ماکرو را وارد کنید", "MacroFrame" },
   75 }
   76 
   77 L.GAMEUI = L.GAMEUI or {}
   78 for _, e in ipairs(ROWS) do
   79     L.GAMEUI[#L.GAMEUI + 1] = { e[1], fa(e[2]), e[3] }
   80 end
   81 
   82 -- a system line only the server sends (no GlobalStrings name): the row is named by its English text
   83 L.SYSMSG = L.SYSMSG or {}
   84 L.SYSMSG[#L.SYSMSG + 1] = { "You feel rested.", fa("احساس می~کنی استراحت کرده~ای.") }
   85 L.ALERTS[#L.ALERTS + 1] = { "Only Reagents can be placed in Reagent Bags.", fa("فقط ریجنت را می~شود در کیف ریجنت گذاشت.") }
```
addon/WoWFA/Modules/GameUI.lua:6
```
    1 -- WoWFA Forever - 1.1.6: the game's own windows in Persian (the owner 26 Nov: the game menu,
    2 -- character, bags, spellbook tabs, friends and group, mail, trade, auction house, bank,
    3 -- merchant, trainer, loot, group finder ...).
    4 -- The taint-safe way. Nothing of the game is written or replaced:
    5 --   * NO GlobalStrings variable is ever assigned (secure code reads them; an addon write
    6 --     taints every secure call that reads it). L.GAMEUI (Locale_UI.lua) holds the English
    7 --     text itself, or a GlobalStrings NAME whose English is only READ at run time;
    8 --   * a listed window's OnShow is post-hooked (HookScript); one frame later its text regions
    9 --     are read, and a region whose text IS one of those English strings gets the shaped
   10 --     Persian in our font. That region's SetText / SetFormattedText are post-hooked
   11 --     (hooksecurefunc, the safe way), so the game's next write is swapped too;
   12 --   * protected frames (action buttons, secure buttons) and everything under them are never
```
addon/WoWFA/Modules/GameUI.lua:127
```
  121 end
  122 
  123 -- the English of every row: a plain text -> exact[en]; one with %s / %d -> a pattern
  124 -- (%s -> (.-), %d -> (%d+)); the Persian takes the values as {1} {2} in their English order
  125 local function build()
  126     exact, scoped, pats = {}, {}, {}
  127     for _, e in ipairs(L.GAMEUI or {}) do
  128         local en, fa, scope = e[1], e[2], e[3]
  129         if type(en) == "string" and string.find(en, "^[%u%d_]+$") then
  130             local lit = en
  131             en = _G[en] -- a GlobalStrings NAME: read only, never written
  132             -- 1.2.3 (the owner 28 Nov: "NEW" on the game menu stayed English): a row whose English is itself written
  133             -- in capitals (NEW) was read as a GlobalStrings name, and the game has a global of that name with other
```
- ok: L.GAMEUI: 8 hits
