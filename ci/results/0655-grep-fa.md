## task 0655-grep-fa (script)

**GREEN**


### local function fa

addon/WoWFA/Locale_Aura.lua:5
```
    1 -- WoWFA Forever 1.2.1 - texts of the buffs and debuffs part (Modules/Auras.lua)
    2 -- natural Persian: the dispel types are the words players say, the time left reads like a sentence
    3 
    4 local L = WoWFAF_L
    5 local function fa(s)
    6     return (string.gsub(s, "~", "\226\128\140"))
    7 end
    8 
    9 L.en = L.en or {}
   10 L.en.m_auras = "Buffs and debuffs"
   11 L.m_auras = fa("باف~ها و دیباف~ها")
```
addon/WoWFA/Locale_Beacon.lua:6
```
    1 -- WoWFA Forever 1.2.2 - texts of the floating report icon (Modules/Beacon.lua) and of its switch
    2 -- on the status page. Short, friendly, no pressure: the icon is a choice and says how to turn it off.
    3 -- ~ is a half-space (ZWNJ).
    4 
    5 local L = WoWFAF_L
    6 local function fa(s)
    7     return (string.gsub(s, "~", "\226\128\140"))
    8 end
    9 
   10 L.BC = {
   11     tip_title = fa("گزارش ترجمه"),
   12     tip_count = fa("%d متن بدون ترجمه ثبت شده"),
```
addon/WoWFA/Locale_Opt.lua:9
```
    3 -- named by their English text (the client has no global name we know for them;
    4 -- a row whose first field holds a space is the English text itself).
    5 -- ~ is a half-space (ZWNJ).
    6 
    7 local L = WoWFAF_L
    8 
    9 local function fa(s)
   10     return (string.gsub(s, "~", "\226\128\140"))
   11 end
   12 
   13 L.ls_size = fa("اندازهٔ فونت لیست مأموریت~ها و ردیاب (درصد)")
   14 L.al_size = fa("اندازهٔ هشدارهای میان صفحه (درصد)")
   15 L.fa_size = fa("اندازه فونت متن~های بازی (درصد)")
```
addon/WoWFA/Locale_Panel.lua:8
```
    2 -- explanations, simple, exact and complete; many buttons are useless, many texts point at
    3 -- nothing the player can tell"). One control per real thing, a short label that says WHERE it
    4 -- shows, a one-line note only when the label can not say it. Loaded after the other Locale
    5 -- files, so the values set here win. In the Persian text ~ is a half-space (ZWNJ).
    6 
    7 local L = WoWFAF_L
    8 local function fa(s)
    9     return (string.gsub(s, "~", "\226\128\140"))
   10 end
   11 
   12 -- the side menu
   13 L.sec_general = fa("عمومی")
   14 L.sec_quests = fa("کوئست~ها")
```
addon/WoWFA/Locale_Sys.lua:12
```
    6 -- In the Persian text ~ is a half-space (ZWNJ). The alerts use %s / %d like
    7 -- Locale_Alerts.lua; the system lines use {1} {2} {3} for the values the
    8 -- English line holds, in the order they stand in the English.
    9 
   10 local L = WoWFAF_L
   11 
   12 local function fa(s)
   13     return (string.gsub(s, "~", "\226\128\140"))
   14 end
   15 
   16 L.sy_on = fa("پیام~های سیستم به فارسی")
   17 L.sy_on_d = fa("غنیمت، تجربه، سطح، اعتبار، مهارت و پیام~های گروه در چت فارسی نوشته می~شوند (چت فارسی هم باید روشن باشد)")
   18 
```
addon/WoWFA/Locale_Sys2.lua:8
```
    2 -- appearance collection" and "Thunder seems to be sobering up" stayed English). Same format as
    3 -- Locale_Sys.lua: { GlobalStrings name, Persian with {1} {2} for the values in the order of the English }.
    4 -- The English is read from the game's own global at run time. Written as Persian people say it.
    5 
    6 local L = WoWFAF_L
    7 
    8 local function fa(s)
    9     return (string.gsub(s, "~", "\226\128\140"))
   10 end
   11 
   12 local ROWS = {
   13     -- collections
   14     { "ERR_LEARN_TRANSMOG_S", "{1} به مجموعهٔ ظاهرهای شما اضافه شد." },
```
- ok: local function fa: 14 hits

### local fa =

addon/WoWFA/Modules/Alerts.lua:54
```
   48     if not F.Usable(text) or type(text) ~= "string" or text == "" then
   49         return nil
   50     end
   51     if not map then
   52         build()
   53     end
   54     local fa = map[text]
   55     if fa then
   56         return fa
   57     end
   58     for i = 1, #pats do
   59         local caps = { string.match(text, pats[i][1]) }
   60         if caps[1] ~= nil then
```
addon/WoWFA/Modules/Auras.lua:59
```
   53     local changed = false
   54     for i = 2, n do
   55         local fs = _G[name .. "TextLeft" .. i]
   56         if fs and fs.GetText then
   57             local ok, text = pcall(fs.GetText, fs)
   58             if ok and F.Usable(text) and type(text) == "string" and text ~= "" and not has_fa(text) then
   59                 local fa = extra_fa(text)
   60                 if fa and pcall(T.TipSet, tt, fs, T.Prepare(fa), nil, "Left") then
   61                     changed = true
   62                 end
   63             end
   64         end
   65     end
```
addon/WoWFA/Modules/Bubbles.lua:22
```
   16     local ok, txt = pcall(fs.GetText, fs)
   17     if not ok or not F.Usable(txt) or type(txt) ~= "string" or txt == "" then
   18         return
   19     end
   20     if not string.find(txt, "[\216-\219]") then
   21         -- 1.0.7: an NPC line the data has in Persian (Modules/Dialog.lua)
   22         local fa = F.Dialog and F.Dialog.BubbleFa and F.Dialog.BubbleFa(txt)
   23         if type(fa) ~= "string" or fa == "" then
   24             return -- no raw Persian (ours is already shaped: presentation forms)
   25         end
   26         txt = fa
   27     end
   28     local okS, shaped = pcall(function()
```
addon/WoWFA/Modules/Dialog.lua:99
```
   93     end
   94     local s, key, nums = D.Norm(text)
   95     if not key then
   96         return nil
   97     end
   98     local tpl = F.D and F.D.tpl
   99     local fa = type(tpl) == "table" and tpl[key] or nil
  100     if type(fa) ~= "string" or fa == "" then
  101         return nil, key, s
  102     end
  103     local okf, filled = pcall(T.Fill, fa, nums)
  104     if okf and type(filled) == "string" and filled ~= "" then
  105         fa = filled
```
addon/WoWFA/Modules/Dialog.lua:300
```
  294 
  295 -- Bubbles.lua asks for the Persian of an English bubble (raw Persian: it shapes it itself)
  296 function D.BubbleFa(text)
  297     if not say_on() then
  298         return nil
  299     end
  300     local fa = D.Lookup(text)
  301     if not fa then
  302         return nil
  303     end
  304     local line = T.Prepare(fa)
  305     line = string.gsub(line, "|c%x%x%x%x%x%x%x%x", "")
  306     line = string.gsub(line, "|r", "")
```
addon/WoWFA/Modules/GameUI.lua:180
```
  174 end
  175 
  176 local function translate(text, scope)
  177     if not exact then
  178         build()
  179     end
  180     local fa = lookup(text, scope)
  181     if fa then
  182         return fa
  183     end
  184     -- "Strength:" / "Subject:" - the game adds the colon itself
  185     local base = string.match(text, "^(.-)%s*:$")
  186     if base and base ~= "" then
```
- ok: local fa =: 29 hits

### function F.fa

- ok: function F.fa: 0 hits

### gsub("~"

- ok: gsub("~": 0 hits
