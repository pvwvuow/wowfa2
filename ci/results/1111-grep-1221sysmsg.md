## task 1111-grep-1221sysmsg (script)

**GREEN**


### function category

addon/WoWFA/Modules/Sysmsg.lua:31
```
   27     return db and db.enabled and db.sysmsg ~= false and db.chatFa ~= false and true or false
   28 end
   29 
   30 -- which switch of General a row belongs to
   31 local function category(name)
   32     if string.find(name, '^LOOT_') or string.find(name, '^YOU_LOOT') or name == 'ERR_QUEST_REWARD_MONEY_S'
   33         or name == 'ERR_QUEST_REWARD_ITEM_S' then
   34         return 'sysLoot'
   35     end
```
- ok: function category: 1 hits

### category(

addon/WoWFA/Modules/Sysmsg.lua:31
```
   27     return db and db.enabled and db.sysmsg ~= false and db.chatFa ~= false and true or false
   28 end
   29 
   30 -- which switch of General a row belongs to
   31 local function category(name)
   32     if string.find(name, '^LOOT_') or string.find(name, '^YOU_LOOT') or name == 'ERR_QUEST_REWARD_MONEY_S'
   33         or name == 'ERR_QUEST_REWARD_ITEM_S' then
   34         return 'sysLoot'
   35     end
```
addon/WoWFA/Modules/Sysmsg.lua:72
```
   68                 end
   69                 return '\1'
   70             end)
   71             if n == 0 then
   72                 exact[en] = { e[2], category(e[1]) }
   73             else
   74                 p = string.gsub(p, '([%^%$%(%)%%%.%[%]%*%+%-%?])', '%%%1')
   75                 p = string.gsub(p, '\1', '(.-)')
   76                 p = string.gsub(p, '\2', '(%%d+)')
```
addon/WoWFA/Modules/Sysmsg.lua:77
```
   73             else
   74                 p = string.gsub(p, '([%^%$%(%)%%%.%[%]%*%+%-%?])', '%%%1')
   75                 p = string.gsub(p, '\1', '(.-)')
   76                 p = string.gsub(p, '\2', '(%%d+)')
   77                 rules[#rules + 1] = { '^' .. p .. '$', e[2], category(e[1]), (string.match(en, '^([^%%]*)')) or '' }
   78             end
   79         end
   80     end
   81 end
```
- ok: category(: 3 hits

### sysXp

addon/WoWFA/Locale_Opt.lua:29
```
   25 L.sz_chat_d = fa("فقط پنجره~های چت و کادر نوشتن.")
   26 L.sz_alert_d = fa("فقط پیام~های قرمز وسط صفحه.")
   27 L.sz_win_d = fa("فقط خود پنجره تنظیمات.")
   28 L.sy_sysLoot = fa("پیام~های Loot و پول")
   29 L.sy_sysXp = fa("پیام~های تجربه، سطح و مأموریت~ها")
   30 L.sy_sysRep = fa("پیام~های اعتبار، مهارت و جادوی تازه")
   31 L.sy_sysGroup = fa("پیام~های گروه و AFK")
   32 
   33 L.pf_hdr = fa("پروفایل~های من")
```
addon/WoWFA/Locale_Panel.lua:91
```
   87     chatFa = fa("فارسی در چت"),
   88     chatFa_d = fa("فونت چت فارسی می~شود؛ لازم برای همهٔ پیام~های فارسی"),
   89     h_sys = fa("پیام~های سیستم در چت"),
   90     sysLoot = fa("Loot و پول"),
   91     sysXp = fa("تجربه، سطح و کوئست"),
   92     sysRep = fa("اعتبار، مهارت و اسپل تازه"),
   93     sysGroup = fa("گروه و AFK"),
   94     h_alerts = fa("هشدارها"),
   95     alerts = fa("هشدارهای قرمز وسط صفحه"),
```
addon/WoWFA/Modules/Sysmsg.lua:9
```
    5 -- matches for the Persian text, shaped with our shaper. Item links and money
    6 -- (anything with a | in it) are kept out of the shaper under a Latin
    7 -- placeholder and put back after it, so a link is never touched. A line that
    8 -- does not match stays English. Switch: General > system lines (F.db.sysmsg,
    9 -- default on) and one switch per group (F.db.sysLoot / sysXp / sysRep / sysGroup,
   10 -- default on); it needs the Persian chat switch too (the chat font).
   11 -- Not a registered module: one filter, every call wrapped in pcall.
   12 
   13 local F = WoWFAF
```
addon/WoWFA/Modules/Sysmsg.lua:51
```
   47         if string.find(name, p) then
   48             return 'sysGroup'
   49         end
   50     end
   51     return 'sysXp'
   52 end
   53 
   54 -- the English of every row becomes a Lua pattern: %s -> (.-)  %d -> (%d+)
   55 local function build()
```
addon/WoWFA/Panel.lua:553
```
  549 end
  550 
  551 -- the system-line groups: db.sysmsg is their master (same rule as the talk switches); they
  552 -- need the Persian chat font, so they are dimmed while the Persian chat switch is off
  553 local SYS = { "sysLoot", "sysXp", "sysRep", "sysGroup" }
  554 local function sys_tog(k)
  555     local t = tog(PN[k], nil,
  556         function() return F.db.sysmsg ~= false and F.db[k] ~= false end,
  557         function(v)
```
addon/WoWFA/Room.lua:433
```
  429 -- switches (never the opt-in capture helper) and the display options. The
  430 -- SavedVariables are account-wide, so every character sees the same list.
  431 local PROFILE_OPTS = { "fontSize", "scale", "questDock", "questAuto", "zoneToast", "onUpdate", "toast", "share",
  432     "szList", "szGame", "chatScale", "alertScale", "fontAll", "chatFa",
  433     "npcName", "zoneMap", "alerts", "sysmsg", "sysLoot", "sysXp", "sysRep", "sysGroup", "listTitles",
  434     "dlgGossip", "dlgSay", "dlgBook", "shiftEn" }
  435 Room.PROFILE_MAX = 10
  436 
  437 local function deep(v)
```
tests/run.lua:1117
```
 1113         and F.db.dlgGossip == false and F.db.dlgBook == false)
 1114     F.db.dlgGossip, F.db.dlgBook = true, true
 1115     F.Room.Set("npcSay", wasSay)
 1116     F.db.sysmsg = false
 1117     Click(PF.sysXp)
 1118     check("v4: one system group on while the master was off", F.db.sysmsg == true and F.db.sysXp == true
 1119         and F.db.sysLoot == false)
 1120     F.db.sysLoot, F.db.sysRep, F.db.sysGroup = true, true, true
 1121     -- the talent eye draws the talents' own display
```
tests/run.lua:1118
```
 1114     F.db.dlgGossip, F.db.dlgBook = true, true
 1115     F.Room.Set("npcSay", wasSay)
 1116     F.db.sysmsg = false
 1117     Click(PF.sysXp)
 1118     check("v4: one system group on while the master was off", F.db.sysmsg == true and F.db.sysXp == true
 1119         and F.db.sysLoot == false)
 1120     F.db.sysLoot, F.db.sysRep, F.db.sysGroup = true, true, true
 1121     -- the talent eye draws the talents' own display
 1122     F.OpenPanel("spellbook")
```
- ok: sysXp: 8 hits

### Locale_Sys2

- ok: Locale_Sys2: 0 hits

### Quest accepted

addon/WoWFA/Locale_Sys2.lua:152
```
  148     { "No player named '%s' is currently playing.", "بازیکنی به نام «{1}» در حال حاضر در بازی نیست." },
  149     { "You are not in a guild.", "شما عضو هیچ گیلدی نیستید." },
  150     { "%s is now the loot master.", "{1} حالا Master Looter است." },
  151     { "Received %s.", "{1} دریافت کردید." },
  152     { "Quest accepted: %s", "مأموریت پذیرفته شد: {1}" },
  153     { "%s completed.", "{1} تکمیل شد." },
  154     { "%s rolls %d (%d-%d)", "{1} رول کرد: {2} (از {3} تا {4})" },
  155     { "%s has requested to join your group.", "{1} درخواست پیوستن به گروه شما را داده است." },
  156     { "%s declines your group invitation.", "{1} دعوت شما به گروه را رد می‌کند." },
```
- ok: Quest accepted: 1 hits

### is already in a group

addon/WoWFA/Locale_Sys2.lua:147
```
  143     { "%s suggested that %s invite you to their group.", "{1} پیشنهاد داد که {2} تو را به گروهش دعوت کند." },
  144     { "You have requested to trade with %s.", "درخواست معامله با {1} را دادی." },
  145     { "You have learned how to create a new item: %s.", "یاد گرفتی چطور این آیتم تازه را بسازی: {1}" },
  146     { "%s is now the group leader.", "{1} حالا رهبر گروه است." },
  147     { "%s is already in a group.", "{1} از قبل در یک گروه است." },
  148     { "No player named '%s' is currently playing.", "بازیکنی به نام «{1}» در حال حاضر در بازی نیست." },
  149     { "You are not in a guild.", "شما عضو هیچ گیلدی نیستید." },
  150     { "%s is now the loot master.", "{1} حالا Master Looter است." },
  151     { "Received %s.", "{1} دریافت کردید." },
```
- ok: is already in a group: 1 hits

### has gone offline

addon/WoWFA/Locale_Sys2.lua:134
```
  130     { "%s has invited you to join a group.", "{1} شما را به گروه دعوت کرد." },
  131     { "%s invited you to a group, but you could not accept because you are already in a group.", "{1} شما را به گروه دعوت کرد، اما چون از قبل در یک گروه هستید ن
  132     { "You have been removed from the group.", "از گروه حذف شدید." },
  133     { "You are now the group leader.", "حالا رهبر گروه هستی." },
  134     { "%s has gone offline.", "{1} آفلاین شد." },
  135     { "%s has died.", "{1} مرد." },
  136     { "%s joins the party.", "{1} به پارتی پیوست." },
  137     { "You have learned a new passive effect: %s.", "اثر منفعل تازه~ای یاد گرفتی: {1}." },
  138     { "You have unlearned %s.", "{1} را فراموش کردی." },
```
- ok: has gone offline: 1 hits

### Received %s

addon/WoWFA/Locale_Sys2.lua:151
```
  147     { "%s is already in a group.", "{1} از قبل در یک گروه است." },
  148     { "No player named '%s' is currently playing.", "بازیکنی به نام «{1}» در حال حاضر در بازی نیست." },
  149     { "You are not in a guild.", "شما عضو هیچ گیلدی نیستید." },
  150     { "%s is now the loot master.", "{1} حالا Master Looter است." },
  151     { "Received %s.", "{1} دریافت کردید." },
  152     { "Quest accepted: %s", "مأموریت پذیرفته شد: {1}" },
  153     { "%s completed.", "{1} تکمیل شد." },
  154     { "%s rolls %d (%d-%d)", "{1} رول کرد: {2} (از {3} تا {4})" },
  155     { "%s has requested to join your group.", "{1} درخواست پیوستن به گروه شما را داده است." },
```
- ok: Received %s: 1 hits

### is now your home

- ok: is now your home: 0 hits

### rolls %

addon/WoWFA/Locale_Sys2.lua:154
```
  150     { "%s is now the loot master.", "{1} حالا Master Looter است." },
  151     { "Received %s.", "{1} دریافت کردید." },
  152     { "Quest accepted: %s", "مأموریت پذیرفته شد: {1}" },
  153     { "%s completed.", "{1} تکمیل شد." },
  154     { "%s rolls %d (%d-%d)", "{1} رول کرد: {2} (از {3} تا {4})" },
  155     { "%s has requested to join your group.", "{1} درخواست پیوستن به گروه شما را داده است." },
  156     { "%s declines your group invitation.", "{1} دعوت شما به گروه را رد می‌کند." },
  157     { "The quest %s has been removed from your quest log.", "مأموریت {1} از دفترچهٔ مأموریت‌ها حذف شد." },
  158     { "Turn in for \"%s\" failed. This quest's unique reward already exists in your inventory. Remove it to complete this quest.", "تحویل «{1}» ناموفق بود. پادا
```
- ok: rolls %: 1 hits
