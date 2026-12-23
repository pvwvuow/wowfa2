## task 1138-grep-sysmsg (script)

**GREEN**


### category

addon/WoWFA/Modules/Preview.lua:577
```
  574 }
  575 
  576 -- 1.2.4 (the owner 2 Dec): the options window (Settings) is a group of the game's windows with a
  577 -- sample of its own: a category title, two check boxes, a drop-down, a key binding and the tooltip
  578 -- of a setting. Every text goes through the same rows the real options window uses
  579 -- (Modules/Options.lua), so what this column shows is what the game will show.
  580 local function opt_fa(en)
```
addon/WoWFA/Modules/Sysmsg.lua:31
```
   28 end
   29 
   30 -- which switch of General a row belongs to
   31 local function category(name)
   32     if string.find(name, '^LOOT_') or string.find(name, '^YOU_LOOT') or name == 'ERR_QUEST_REWARD_MONEY_S'
   33         or name == 'ERR_QUEST_REWARD_ITEM_S' then
   34         return 'sysLoot'
```
addon/WoWFA/Modules/Sysmsg.lua:89
```
   86                 return '\1'
   87             end)
   88             if n == 0 then
   89                 exact[en] = { e[2], category(e[1]) }
   90             else
   91                 p = string.gsub(p, '([%^%$%(%)%%%.%[%]%*%+%-%?])', '%%%1')
   92                 p = string.gsub(p, '\1', '(.-)')
```
addon/WoWFA/Modules/Sysmsg.lua:94
```
   91                 p = string.gsub(p, '([%^%$%(%)%%%.%[%]%*%+%-%?])', '%%%1')
   92                 p = string.gsub(p, '\1', '(.-)')
   93                 p = string.gsub(p, '\2', '(%%d+)')
   94                 rules[#rules + 1] = { '^' .. p .. '$', e[2], category(e[1]), (string.match(en, '^([^%%]*)')) or '' }
   95             end
   96         end
   97     end
```
addon/WoWFA/Room.lua:19
```
   16 --     names must be separate"); it follows namesItem once at the upgrade and
   17 --     on every preset, after that it is the user's;
   18 --   * textSet   = the set bonus lines "(2) Set: ..." - an extra gate on top
   19 --     of their text category (on by default: nothing changes until the user
   20 --     turns it off);
   21 --   * profiles  = named snapshots of the room + the modules + the display
   22 --     settings in WoWFA_FDB.profiles (account-wide), save / load / delete.
```
addon/WoWFA/Room.lua:154
```
  151     return db().d.faPlace or 1 -- 1 = in place, 2 = below
  152 end
  153 
  154 function Room.ItemLinesOn() -- any text category on -> the tooltip body translates
  155     for _, k in ipairs({ "textDesc", "textStats", "textReq", "textBind", "textDetail", "textFlavor" }) do
  156         if Room.On(k) then
  157             return true
```
addon/WoWFA/Room.lua:160
```
  157             return true
  158         end
  159     end
  160     -- Brain 59: every text category off = the body stays exactly the game's
  161     -- (the set names alone never open it: the old detail-1 promise "the name
  162     -- only" stays true)
  163     return false
```
addon/WoWFA/Room.lua:409
```
  406     end
  407 end
  408 
  409 -- detail -> the text category bits (the OLD e/f split: e = spell/setb/flavor/
  410 -- open/misc/classes, f = stats/slot/bind/req; detail 3 showed everything)
  411 function Room.ItemLinesFrom(detail, lines_on)
  412     local d = { textDesc = false, textStats = false, textReq = false, textBind = false,
```
addon/WoWFA/UIDump.lua:15
```
   12 -- English game text only: no character, realm or account data is stored. Saved in its own
   13 -- variable WoWFA_DumpUI (not WoWFA_Dump, so /wowfa dump for spells cannot delete it).
   14 --
   15 --   /wowfa dump ui          start: open Esc > Options, click every category and every tab, open
   16 --                           every dropdown, point at every setting
   17 --   /wowfa dump ui stop     stop; then /reload and send WTF/Account/<account>/SavedVariables/WoWFA.lua
   18 --   /wowfa dump ui status   how many texts so far
```
addon/WoWFA/UIDump.lua:213
```
  210     end
  211 end
  212 
  213 -- the names of every key binding, of its header and of its category (plain game strings, read only)
  214 local function bindings_pass(u)
  215     if type(GetNumBindings) ~= "function" or type(GetBinding) ~= "function" then
  216         return 0
```
addon/WoWFA/UIDump.lua:279
```
  276 
  277 -- the game's own settings data: names, tooltips and the choices of every dropdown, of every
  278 -- page, without opening it. The API is Blizzard's own (Blizzard_SettingsPanel.lua):
  279 -- SettingsPanel:GetAllCategories(), category:GetSubcategories(), SettingsPanel:GetLayout(category),
  280 -- layout:GetInitializers(), and the row's data (name, tooltip, options). Every step is guarded;
  281 -- when it finds nothing the clicking above still records what is shown.
  282 local function settings_pass(u)
```
addon/WoWFA/UIDump.lua:310
```
  307             end
  308         end
  309     end
  310     -- the group headers of the category list (Gameplay, Controls, ...)
  311     if type(P.GetCategoryList) == "function" then
  312         local okc, cl = true, P.CategoryList
  313         if okc and type(cl) == "table" and type(cl.groups) == "table" then
```
addon/WoWFA/UIDump.lua:325
```
  322     for _, c in ipairs(cats) do
  323         local ok, name = true, rawget(c, "name")
  324         if ok then
  325             note(u, name, "category", "cat")
  326         end
  327         local layout
  328         if type(P.GetLayout) == "function" then
```
addon/WoWFA/UIDump.lua:329
```
  326         end
  327         local layout
  328         if type(P.GetLayout) == "function" then
  329             local okl, l = true, type(P.categoryLayouts) == "table" and P.categoryLayouts[c] or nil
  330             if okl and type(l) == "table" then
  331                 layout = l
  332             end
```
addon/WoWFA/UIDump.lua:460
```
  457             F:LogError("uidump", err)
  458         end
  459     end)
  460     say(string.format("recording (%d texts already saved). Press Esc > Options, click EVERY category and EVERY tab, scroll every page to its end (Graphics too),
  461 end
  462 
  463 local function stop()
```
- ok: category: 15 hits

### Locale_Sys2

addon/WoWFA/Modules/Sysmsg.lua:51
```
   48             return 'sysGroup'
   49         end
   50     end
   51     -- 1.2.2 (21 Dec reports): rows named by their English text (Locale_Sys2) carry no
   52     -- constant name, so classify them by their words or every party, raid and guild
   53     -- line falls into sysXp and stays English for anyone with that switch off
   54     local low = string.lower(name)
```
- ok: Locale_Sys2: 1 hits

### SYS2

- ok: SYS2: 0 hits

### party

addon/WoWFA/Locale_Alerts.lua:149
```
  146     { "Mail sent.", "نامه فرستاده شد." },
  147     { "You do not have the required proficiency for that item.", "مهارت لازم برای این آیتم را نداری." },
  148     -- 1.2.2 (build 71346, new GlobalString)
  149     { "You cannot do that while in a party or raid group.", "وقتی در پارتی یا گروه رید هستی نمی‌توانی این کار را بکنی." },
  150     -- 1.2.2 (report 884, 10 Dec)
  151     { "You have joined the queue for Arathi Basin.", "وارد صف حوضهٔ آراتی شدی." },
  152     -- 1.2.2 (13 Dec reports and owner log: alerts)
```
addon/WoWFA/Locale_Options2.lua:23
```
   20 r([[Adjust the maximum distance the camera will follow behind you.]], [[بیشترین فاصله~ای را که دوربین پشت سرت می~گیرد تنظیم می~کند.]])
   21 r([[Adjust the rate of speech for combat audio alerts]], [[سرعت گفتار هشدارهای صوتی نبرد را تنظیم می~کند.]])
   22 r([[Adjust the rate of speech for the screen narrator]], [[سرعت گفتار صفحه~خوان را تنظیم می~کند.]])
   23 r([[Adjust the relative frequency of party health callouts]], [[تعیین می~کند سلامتی اعضای Party هر چند وقت یک~بار اعلام شود.]])
   24 r([[Adjust the resolution of the game]], [[وضوح تصویر بازی را تنظیم می~کند.]])
   25 r([[Adjust the speed at which the mouse cursor moves.]], [[سرعت حرکت نشانگر ماوس را تنظیم می~کند.]])
   26 r([[Adjust the speed at which you turn the camera horizontally with the analog stick.]], [[سرعت چرخش افقی دوربین با استیک را تنظیم می~کند.]])
```
addon/WoWFA/Locale_Options2.lua:43
```
   40 r([[Adjusts the strength of the selected colorblind filter.]], [[شدت فیلتر کوررنگیِ انتخاب~شده را تنظیم می~کند.]])
   41 r([[Adjusts the volume for health callouts]], [[بلندی صدای اعلام سلامتی را تنظیم می~کند.]])
   42 r([[Adjusts the volume for Mana callouts. This setting is saved per talent specialization.]], [[بلندی صدای اعلام مانا را تنظیم می~کند. این تنظیم برای هر Special
   43 r([[Adjusts the volume for party health callouts]], [[بلندی صدای اعلام سلامتی Party را تنظیم می~کند.]])
   44 r([[Adjusts the volume for target health callouts]], [[بلندی صدای اعلام سلامتی هدف را تنظیم می~کند.]])
   45 r([[Adjusts the volume for the health pulse]], [[بلندی صدای ضربان سلامتی را تنظیم می~کند.]])
   46 r([[Adjusts the volume for your cast callouts]], [[بلندی صدای اعلام Castهای خودت را تنظیم می~کند.]])
```
addon/WoWFA/Locale_Options2.lua:108
```
  105 r([[Choose the primary voice for combat audio alerts]], [[صدای اصلی هشدارهای صوتی نبرد را انتخاب کن.]])
  106 r([[Choose the primary volume for combat audio alerts]], [[بلندی صدای اصلی هشدارهای صوتی نبرد را انتخاب کن.]])
  107 r([[Choose the style of voice used by the screen narrator]], [[نوع صدای صفحه~خوان را انتخاب کن.]])
  108 r([[Choose the voice for party health callouts]], [[صدای اعلام سلامتی Party را انتخاب کن.]])
  109 r([[Choose the voice that says your casts]], [[صدایی را که Castهایت را اعلام می~کند انتخاب کن.]])
  110 r([[Choose the voice that says your debuffs]], [[صدایی را که Debuffهایت را اعلام می~کند انتخاب کن.]])
  111 r([[Choose the voice that says your health]], [[صدایی را که سلامتی~ات را اعلام می~کند انتخاب کن.]])
```
addon/WoWFA/Locale_Options2.lua:159
```
  156 r([[Determines which mode is used to interact with the ping system.]], [[مشخص می~کند با چه روشی از سیستم Ping استفاده کنی.]])
  157 r([[Disable self casting.]], [[Cast روی خود غیرفعال می~شود.]])
  158 r([[Display a number only when health is lost]], [[فقط وقتی سلامتی کم شده، عدد نمایش داده می~شود.]])
  159 r([[Display any debuffs on your party members]], [[همهٔ Debuffهای اعضای Party نمایش داده می~شود.]])
  160 r([[Display class specific colors. If unchecked, default role colors will be used.]], [[رنگ هر کلاس نمایش داده می~شود. اگر غیرفعال باشد، رنگ~های پیش~فرض نقش~ها 
  161 r([[Display coordinates to one decimal place.]], [[مختصات با یک رقم اعشار نمایش داده می~شود.]])
  162 r([[Display important defensive buffs as a large icon in the center of the unit frame]], [[Buffهای دفاعی مهم با آیکن بزرگ در وسط قاب نمایش داده می~شوند.]])
```
addon/WoWFA/Locale_Options2.lua:163
```
  160 r([[Display class specific colors. If unchecked, default role colors will be used.]], [[رنگ هر کلاس نمایش داده می~شود. اگر غیرفعال باشد، رنگ~های پیش~فرض نقش~ها 
  161 r([[Display coordinates to one decimal place.]], [[مختصات با یک رقم اعشار نمایش داده می~شود.]])
  162 r([[Display important defensive buffs as a large icon in the center of the unit frame]], [[Buffهای دفاعی مهم با آیکن بزرگ در وسط قاب نمایش داده می~شوند.]])
  163 r([[Display incoming heals on your party members]], [[Healهای در راهِ اعضای Party نمایش داده می~شود.]])
  164 r([[Display names for all NPCs]], [[نام همهٔ NPCها نمایش داده می~شود.]])
  165 r([[Display names for hostile NPC's and those NPCs involved with quests or being tracked.]], [[نام NPCهای دشمن و NPCهایی که به مأموریت~ها مربوط~اند یا ردیابی می
  166 r([[Display names for hostile NPC's, those NPCs involved with quests or being tracked, and NPC's you can interact with.]], [[نام NPCهای دشمن، NPCهایی که به مأمو
```
addon/WoWFA/Locale_Options2.lua:168
```
  165 r([[Display names for hostile NPC's and those NPCs involved with quests or being tracked.]], [[نام NPCهای دشمن و NPCهایی که به مأموریت~ها مربوط~اند یا ردیابی می
  166 r([[Display names for hostile NPC's, those NPCs involved with quests or being tracked, and NPC's you can interact with.]], [[نام NPCهای دشمن، NPCهایی که به مأمو
  167 r([[Display names for NPCs involved with quests, as well as tracked NPCs using the minimap tracker.]], [[نام NPCهای مربوط به مأموریت~ها و NPCهایی که با ردیاب Mi
  168 r([[Display only dispellable debuffs on your party members]], [[فقط Debuffهای قابل Dispel اعضای Party نمایش داده می~شود.]])
  169 r([[Display only healer power bars. Non-healer power bars will be hidden.]], [[فقط نوار منبع Healerها نمایش داده می~شود؛ نوار منبع بقیه پنهان می~ماند.]])
  170 r([[Display ping indicators on raid frames when a player receives a ping.]], [[وقتی روی بازیکنی Ping زده شود، نشانگرش روی قاب~های Raid نمایش داده می~شود.]])
  171 r([[Display red outline if player has aggro]], [[اگر بازیکن Aggro داشته باشد، دور قابش خط قرمز می~افتد.]])
```
addon/WoWFA/Locale_Options2.lua:176
```
  173 r([[Display remaining health as a percentage]], [[سلامتی باقی~مانده به~صورت درصد نمایش داده می~شود.]])
  174 r([[Display role-specific debuffs slightly larger than other debuffs]], [[Debuffهای مربوط به نقش تو کمی بزرگ~تر از بقیهٔ Debuffها نمایش داده می~شوند.]])
  175 r([[Display status text as numbers, percentage, or both.]], [[متن وضعیت به~صورت عدد، درصد یا هر دو نمایش داده می~شود.]])
  176 r([[Display the power bars of your party members]], [[نوار منبع اعضای Party نمایش داده می~شود.]])
  177 r([[Display the summoned pets of your raid and party members]], [[پت~های احضارشدهٔ اعضای Raid و Party نمایش داده می~شوند.]])
  178 r([[Display tutorials which help introduce you to WoW.]], [[آموزش~هایی که WoW را به تو معرفی می~کنند نمایش داده می~شوند.]])
  179 r([[Display your character's name in the game world.]], [[نام کاراکترت در دنیای بازی نمایش داده می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:177
```
  174 r([[Display role-specific debuffs slightly larger than other debuffs]], [[Debuffهای مربوط به نقش تو کمی بزرگ~تر از بقیهٔ Debuffها نمایش داده می~شوند.]])
  175 r([[Display status text as numbers, percentage, or both.]], [[متن وضعیت به~صورت عدد، درصد یا هر دو نمایش داده می~شود.]])
  176 r([[Display the power bars of your party members]], [[نوار منبع اعضای Party نمایش داده می~شود.]])
  177 r([[Display the summoned pets of your raid and party members]], [[پت~های احضارشدهٔ اعضای Raid و Party نمایش داده می~شوند.]])
  178 r([[Display tutorials which help introduce you to WoW.]], [[آموزش~هایی که WoW را به تو معرفی می~کنند نمایش داده می~شوند.]])
  179 r([[Display your character's name in the game world.]], [[نام کاراکترت در دنیای بازی نمایش داده می~شود.]])
  180 r([[Display your character's secondary name in the game world.]], [[نام دوم کاراکترت در دنیای بازی نمایش داده می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:230
```
  227 r([[Hides all the parts of friendly player nameplates except for their name.]], [[همهٔ بخش~های Nameplate بازیکنان خودی به~جز نامشان پنهان می~شود.]])
  228 r([[Higher-detail character model fidelity.]], [[مدل کاراکتر با جزئیات بیشتر.]])
  229 r([[Highlight the group frame with a colored overlay if the group member has a dispellable debuff on them.]], [[اگر یکی از اعضای گروه Debuff قابل Dispel داشته ب
  230 r([[Highlight the main tank and the secondary tank in your party]], [[Tank اصلی و Tank دوم Party برجسته می~شوند.]])
  231 r([[Highlight your character's silhouette when blocked by objects in game]], [[وقتی کاراکترت پشت اشیای بازی پنهان شود، سایه~نمایش برجسته می~شود.]])
  232 r([[Hold and release allows you to begin casting a spell by pressing and holding down your spell key and then release the spell when you release the key.]], [[د
  233 r([[Hold down the selected key to cast spells on yourself, regardless of target.]], [[با نگه~داشتن کلید انتخاب~شده، اسپل~ها بدون توجه به هدف روی خودت Cast می~شو
```
addon/WoWFA/Locale_Options2.lua:268
```
  265 r([[Pings will hit both Environmental and Units in the world.]], [[Ping هم روی محیط می~نشیند و هم روی نیروها.]])
  266 r([[Pings will only hit environmental objects or locations in the world, ignoring all units.]], [[Ping فقط روی اشیا و نقاط محیط می~نشیند و نیروها را نادیده می~گ
  267 r([[Pings will only hit units in the world, ignoring all environmental objects or locations.]], [[Ping فقط روی نیروها می~نشیند و اشیا و نقاط محیط را نادیده می~گ
  268 r([[Play an animated effect around the raid frames of party members with a dispellable debuff.]], [[دور قاب Raid اعضایی که Debuff قابل Dispel دارند افکت متحرک پ
  269 r([[Players that belong to the same faction as you.]], [[بازیکنانی که در جناح خودت هستند.]])
  270 r([[Plays a repeating sound that speeds up as your health decreases]], [[صدایی تکرارشونده پخش می~کند که هرچه سلامتی~ات کمتر شود تندتر می~شود.]])
  271 r([[Plays a sound cue when you become able or unable to interact with a target.]], [[وقتی تعامل با هدف ممکن یا ناممکن شود، یک صدا پخش می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:399
```
  396 r([[When checked your inventory will display as a single bag window]], [[اگر فعال باشد، همهٔ کیف~ها در یک پنجره نمایش داده می~شوند.]])
  397 r([[When clicking the tab of a Chat Frame, the entry box will attach to it. Each window's entry box will maintain its own saved state and history.]], [[با کلیک 
  398 r([[When held this key will allow self casting, even if an enemy is targeted.]], [[با نگه~داشتن این کلید، حتی اگر دشمنی هدف باشد اسپل روی خودت Cast می~شود.]])
  399 r([[When in a party, calls out party members that need healing by their party number. You are "1" while your party members are 2-5 based on their order. Frequen
  400 r([[When pressing the ping keybind, click to contextually ping, or click and drag to trigger the ping radial menu.]], [[وقتی کلید Ping را نگه داشته~ای، با کلیک 
  401 r([[When the possess action bar is displayed, the selected action bar will be temporarily replaced with it.]], [[وقتی Possess Bar نمایش داده شود، موقتاً جای Act
  402 r([[When the stance action bar is displayed, the selected action bar will be temporarily replaced with it.]], [[وقتی Stance Bar نمایش داده شود، موقتاً جای Actio
```
addon/WoWFA/Locale_Options2.lua:406
```
  403 r([[When this is enabled, friendly target spells that you cast while you have a non friendly target or no target will automatically be self cast.]], [[وقتی فعال
  404 r([[When this is true, the gamepad UI will be enabled]], [[وقتی فعال باشد، UI گیم~پد روشن می~شود.]])
  405 r([[When using a Render Scale that is not 100%, this adjusts the quality of the upscale/downscale. Note: Point and FidelityFX Super Resolution are only used for
  406 r([[While in a party, target specific party members with the directional pad rather than using it for directional targeting. One button becomes dedicated to par
  407 r([[While raid targeting, spells will target the indicated player without changing the player's current target.]], [[در هدف~گیری Raid، اسپل~ها روی بازیکن مشخص~ش
  408 r([[Whispers will be displayed in your regular chat tabs. They may be moved to a new window by right-clicking on the player's name in chat.]], [[Whisperها در تب
  409 r([[Window is below notch with a black bar]], [[پنجرهٔ بازی زیر بریدگی نمایشگر می~ماند و جای آن نوار سیاه می~آید.]])
```
addon/WoWFA/Locale_Sys2.lua:13
```
   10 end
   11 
   12 local ROWS = {
   13     { "%s leaves the party.", "{1} پارتی را ترک کرد." },
   14     { "You leave the group.", "گروه را ترک کردی." },
   15     { "Your group has been disbanded.", "گروهت منحل شد." },
   16     { "%s has joined the raid group.", "{1} به گروه رید پیوست." },
```
addon/WoWFA/Locale_Sys2.lua:137
```
  134     { "You are now the group leader.", "حالا رهبر گروه هستی." },
  135     { "%s has gone offline.", "{1} آفلاین شد." },
  136     { "%s has died.", "{1} مرد." },
  137     { "%s joins the party.", "{1} به پارتی پیوست." },
  138     { "You have learned a new passive effect: %s.", "اثر منفعل تازه~ای یاد گرفتی: {1}." },
  139     { "You have unlearned %s.", "{1} را فراموش کردی." },
  140     { "You are not in a raid group", "تو در یک رید نیستی." },
```
addon/WoWFA/Locale_Sys2.lua:162
```
  159     { "Turn in for \"%s\" failed. This quest's unique reward already exists in your inventory. Remove it to complete this quest.", "تحویل «{1}» ناموفق بود. پادا
  160     { "%s's attempt to share quest \"%s\" failed. You must complete all of the prerequisite quests first.", "تلاش {1} برای اشتراک مأموریت «{2}» ناموفق بود. ابتد
  161     { "%s's attempt to share quest \"%s\" failed. You are already on that quest.", "تلاش {1} برای اشتراک مأموریت «{2}» ناموفق بود. شما از قبل در این مأموریت هست
  162     { "You aren't in a party.", "شما در گروه نیستید." },
  163     { "You have invited %s to join your group.", "{1} را به گروهتان دعوت کردید." },
  164     { "You have been inactive for some time and will be logged out of the game. If you wish to remain logged in, hit the cancel button.", "مدتی است غیرفعال بوده
  165     -- 1.2.2 (report 884, 10 Dec)
```
addon/WoWFA/Locale_UI2.lua:151
```
  148     { "FRIENDS_LIST_PLAYING", "هم~چنین در حال بازی:" },
  149     { "FRIENDS_LIST_ENTER_TEXT", "به دوستانت بگو چه می~کنی" },
  150     { "INVITE_TO_CONVERSATION", "دعوت به گفتگو" }, { "INVITE_FRIEND_TO_CONVERSATION", "دعوت دوست" },
  151     -- looking for group, raid, party
  152     { "LFG_LABEL", "می~خواهم به یک گروه بپیوندم" }, { "LFG_TITLE", "جستجوی گروه" },
  153     { "LFG_BUTTON", "جستجوی گروه / جستجوی عضو" }, { "LFG_ROLES_TITLE", "می~توانم این نقش را بازی کنم:" },
  154     { "LFG_TOOLTIP_ROLES", "نقش~ها:" }, { "LFG_TYPE_QUEST", "کوئست (گروهی)" },
```
addon/WoWFA/Modules/Preview.lua:514
```
  511             gfmt("LOOT_ITEM_SELF", "You receive loot: %s.", "[Linen Cloth]"),
  512             gfmt("COMBATLOG_XPGAIN_FIRSTPERSON", "%s dies, you gain %d experience.", "Kobold Vermin", 45),
  513             gfmt("FACTION_STANDING_INCREASED", "Your %s reputation has increased by %d.", "Stormwind", 25),
  514             gfmt("ERR_JOINED_GROUP_S", "%s joins the party.", "Ali"),
  515         }
  516         for i, en in ipairs(lines) do
  517             local out = F.SysmsgPreview and F.SysmsgPreview(en) or nil
```
addon/WoWFA/Modules/Sysmsg.lua:52
```
   49         end
   50     end
   51     -- 1.2.2 (21 Dec reports): rows named by their English text (Locale_Sys2) carry no
   52     -- constant name, so classify them by their words or every party, raid and guild
   53     -- line falls into sysXp and stays English for anyone with that switch off
   54     local low = string.lower(name)
   55     for _, p in ipairs({ 'party', 'raid', 'guild', 'group', 'offline', 'ready check',
```
addon/WoWFA/Modules/Sysmsg.lua:55
```
   52     -- constant name, so classify them by their words or every party, raid and guild
   53     -- line falls into sysXp and stays English for anyone with that switch off
   54     local low = string.lower(name)
   55     for _, p in ipairs({ 'party', 'raid', 'guild', 'group', 'offline', 'ready check',
   56         'loot master', 'duel', 'trade', 'has died' }) do
   57         if string.find(low, p, 1, true) then
   58             return 'sysGroup'
```
addon/WoWFA/Modules/Zones.lua:555
```
  552     if IsInInstance then
  553         inInst, itype = IsInInstance()
  554     end
  555     local dungeon = F.Usable(inInst) and inInst and F.Usable(itype) and (itype == "party" or itype == "raid") or false
  556     local kind = dungeon and (itype == "raid" and L.zone_raid or L.zone_dungeon) or nil
  557     if zone ~= lastZone then
  558         lastZone, lastSub = zone, sub
```
- ok: party: 21 hits

### raid

addon/WoWFA/Locale.lua:369
```
  366 L.q_progress = "در جریان"
  367 L.q_complete = "پایان"
  368 L.zone_dungeon = "دانجن"
  369 L.zone_raid = "ریید"
  370 L.d_map = "اسم مناطق روی نقشهٔ بزرگ"
  371 L.opt_map = { "فقط فارسی (جای انگلیسی)", "فارسی، انگلیسی زیرش", "ترجمه نشه (انگلیسی)" }
  372 
```
addon/WoWFA/Locale_Alerts.lua:149
```
  146     { "Mail sent.", "نامه فرستاده شد." },
  147     { "You do not have the required proficiency for that item.", "مهارت لازم برای این آیتم را نداری." },
  148     -- 1.2.2 (build 71346, new GlobalString)
  149     { "You cannot do that while in a party or raid group.", "وقتی در پارتی یا گروه رید هستی نمی‌توانی این کار را بکنی." },
  150     -- 1.2.2 (report 884, 10 Dec)
  151     { "You have joined the queue for Arathi Basin.", "وارد صف حوضهٔ آراتی شدی." },
  152     -- 1.2.2 (13 Dec reports and owner log: alerts)
```
addon/WoWFA/Locale_Options.lua:268
```
  265 r([[Show Recipe Toasts]], [[نمایش Toast دستور ساخت]])
  266 r([[Show Item Toasts, Show Collection Toasts, Show Recipe Toasts]], [[نمایش Toast آیتم، کلکسیون و دستور ساخت]])
  267 
  268 -- raid frames
  269 r([[Raid Frames]], [[قاب~های Raid]])
  270 r([[Display Class Colors]], [[نمایش رنگ کلاس~ها]])
  271 r([[Display Health Text]], [[نمایش متن سلامتی]])
```
addon/WoWFA/Locale_Options2.lua:153
```
  150 r([[Controls which icons appear above NPCs and objects when the Interact Key feature is enabled]], [[مشخص می~کند وقتی کلید تعامل فعال است، چه آیکن~هایی بالای NP
  151 r([[Controls whose messages will be censored if found to be inappropriate]], [[مشخص می~کند پیام چه کسانی در صورت نامناسب~بودن سانسور شود.]])
  152 r([[Current Graphics API.]], [[API گرافیکی فعلی.]])
  153 r([[Defines the default background health bar color applied to all raid frames.]], [[رنگ پیش~فرض پس~زمینهٔ نوار سلامتی را برای همهٔ قاب~های Raid مشخص می~کند.]])
  154 r([[Determines what can be targeted by a ping.]], [[مشخص می~کند Ping روی چه چیزهایی بنشیند.]])
  155 r([[Determines what type of health text to show in raid frames.]], [[مشخص می~کند متن سلامتی در قاب~های Raid به چه شکلی نمایش داده شود.]])
  156 r([[Determines which mode is used to interact with the ping system.]], [[مشخص می~کند با چه روشی از سیستم Ping استفاده کنی.]])
```
addon/WoWFA/Locale_Options2.lua:155
```
  152 r([[Current Graphics API.]], [[API گرافیکی فعلی.]])
  153 r([[Defines the default background health bar color applied to all raid frames.]], [[رنگ پیش~فرض پس~زمینهٔ نوار سلامتی را برای همهٔ قاب~های Raid مشخص می~کند.]])
  154 r([[Determines what can be targeted by a ping.]], [[مشخص می~کند Ping روی چه چیزهایی بنشیند.]])
  155 r([[Determines what type of health text to show in raid frames.]], [[مشخص می~کند متن سلامتی در قاب~های Raid به چه شکلی نمایش داده شود.]])
  156 r([[Determines which mode is used to interact with the ping system.]], [[مشخص می~کند با چه روشی از سیستم Ping استفاده کنی.]])
  157 r([[Disable self casting.]], [[Cast روی خود غیرفعال می~شود.]])
  158 r([[Display a number only when health is lost]], [[فقط وقتی سلامتی کم شده، عدد نمایش داده می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:170
```
  167 r([[Display names for NPCs involved with quests, as well as tracked NPCs using the minimap tracker.]], [[نام NPCهای مربوط به مأموریت~ها و NPCهایی که با ردیاب Mi
  168 r([[Display only dispellable debuffs on your party members]], [[فقط Debuffهای قابل Dispel اعضای Party نمایش داده می~شود.]])
  169 r([[Display only healer power bars. Non-healer power bars will be hidden.]], [[فقط نوار منبع Healerها نمایش داده می~شود؛ نوار منبع بقیه پنهان می~ماند.]])
  170 r([[Display ping indicators on raid frames when a player receives a ping.]], [[وقتی روی بازیکنی Ping زده شود، نشانگرش روی قاب~های Raid نمایش داده می~شود.]])
  171 r([[Display red outline if player has aggro]], [[اگر بازیکن Aggro داشته باشد، دور قابش خط قرمز می~افتد.]])
  172 r([[Display remaining health as a number]], [[سلامتی باقی~مانده به~صورت عدد نمایش داده می~شود.]])
  173 r([[Display remaining health as a percentage]], [[سلامتی باقی~مانده به~صورت درصد نمایش داده می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:177
```
  174 r([[Display role-specific debuffs slightly larger than other debuffs]], [[Debuffهای مربوط به نقش تو کمی بزرگ~تر از بقیهٔ Debuffها نمایش داده می~شوند.]])
  175 r([[Display status text as numbers, percentage, or both.]], [[متن وضعیت به~صورت عدد، درصد یا هر دو نمایش داده می~شود.]])
  176 r([[Display the power bars of your party members]], [[نوار منبع اعضای Party نمایش داده می~شود.]])
  177 r([[Display the summoned pets of your raid and party members]], [[پت~های احضارشدهٔ اعضای Raid و Party نمایش داده می~شوند.]])
  178 r([[Display tutorials which help introduce you to WoW.]], [[آموزش~هایی که WoW را به تو معرفی می~کنند نمایش داده می~شوند.]])
  179 r([[Display your character's name in the game world.]], [[نام کاراکترت در دنیای بازی نمایش داده می~شود.]])
  180 r([[Display your character's secondary name in the game world.]], [[نام دوم کاراکترت در دنیای بازی نمایش داده می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:268
```
  265 r([[Pings will hit both Environmental and Units in the world.]], [[Ping هم روی محیط می~نشیند و هم روی نیروها.]])
  266 r([[Pings will only hit environmental objects or locations in the world, ignoring all units.]], [[Ping فقط روی اشیا و نقاط محیط می~نشیند و نیروها را نادیده می~گ
  267 r([[Pings will only hit units in the world, ignoring all environmental objects or locations.]], [[Ping فقط روی نیروها می~نشیند و اشیا و نقاط محیط را نادیده می~گ
  268 r([[Play an animated effect around the raid frames of party members with a dispellable debuff.]], [[دور قاب Raid اعضایی که Debuff قابل Dispel دارند افکت متحرک پ
  269 r([[Players that belong to the same faction as you.]], [[بازیکنانی که در جناح خودت هستند.]])
  270 r([[Plays a repeating sound that speeds up as your health decreases]], [[صدایی تکرارشونده پخش می~کند که هرچه سلامتی~ات کمتر شود تندتر می~شود.]])
  271 r([[Plays a sound cue when you become able or unable to interact with a target.]], [[وقتی تعامل با هدف ممکن یا ناممکن شود، یک صدا پخش می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:342
```
  339 r([[Shows an alert in the middle of the screen when you lose control of your character.]], [[وقتی کنترل کاراکترت را از دست بدهی، وسط صفحه هشدار نمایش داده می~شو
  340 r([[Shows attacks against you that dodge, parry, or miss.]], [[حمله~هایی که روی تو Dodge، Parry یا Miss می~شوند نمایش داده می~شود.]])
  341 r([[Shows bubbles of text above the head of the speaker.]], [[بالای سر کسی که حرف می~زند حباب متن نمایش داده می~شود.]])
  342 r([[Shows chat bubbles for raid chat.]], [[برای چت Raid حباب چت نمایش داده می~شود.]])
  343 r([[Shows the honor you gain from killing other players.]], [[Honorی که از کشتن بازیکنان دیگر می~گیری نمایش داده می~شود.]])
  344 r([[Shows the name of a friendly caster when they cast a heal spell on you.]], [[وقتی یک خودی روی تو Heal بزند، نامش نمایش داده می~شود.]])
  345 r([[Shows the number of combo points you have each time you acquire a new one.]], [[هر بار Combo Point تازه بگیری، تعداد Combo Pointهایت نمایش داده می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:407
```
  404 r([[When this is true, the gamepad UI will be enabled]], [[وقتی فعال باشد، UI گیم~پد روشن می~شود.]])
  405 r([[When using a Render Scale that is not 100%, this adjusts the quality of the upscale/downscale. Note: Point and FidelityFX Super Resolution are only used for
  406 r([[While in a party, target specific party members with the directional pad rather than using it for directional targeting. One button becomes dedicated to par
  407 r([[While raid targeting, spells will target the indicated player without changing the player's current target.]], [[در هدف~گیری Raid، اسپل~ها روی بازیکن مشخص~ش
  408 r([[Whispers will be displayed in your regular chat tabs. They may be moved to a new window by right-clicking on the player's name in chat.]], [[Whisperها در تب
  409 r([[Window is below notch with a black bar]], [[پنجرهٔ بازی زیر بریدگی نمایشگر می~ماند و جای آن نوار سیاه می~آید.]])
  410 
```
addon/WoWFA/Locale_Sys2.lua:16
```
   13     { "%s leaves the party.", "{1} پارتی را ترک کرد." },
   14     { "You leave the group.", "گروه را ترک کردی." },
   15     { "Your group has been disbanded.", "گروهت منحل شد." },
   16     { "%s has joined the raid group.", "{1} به گروه رید پیوست." },
   17     { "%s has left the raid group.", "{1} گروه رید را ترک کرد." },
   18     { "You have joined a raid group. (While in a raid, you cannot earn credit towards most non-raid quests.)", "به یک گروه رید پیوستی. (در رید نمی‌توانی برای بی
   19     { "Party converted to Raid", "پارتی به رید تبدیل شد" },
```
addon/WoWFA/Locale_Sys2.lua:17
```
   14     { "You leave the group.", "گروه را ترک کردی." },
   15     { "Your group has been disbanded.", "گروهت منحل شد." },
   16     { "%s has joined the raid group.", "{1} به گروه رید پیوست." },
   17     { "%s has left the raid group.", "{1} گروه رید را ترک کرد." },
   18     { "You have joined a raid group. (While in a raid, you cannot earn credit towards most non-raid quests.)", "به یک گروه رید پیوستی. (در رید نمی‌توانی برای بی
   19     { "Party converted to Raid", "پارتی به رید تبدیل شد" },
   20     { "%s has initiated a ready check.", "{1} بررسی آمادگی را شروع کرد." },
```
addon/WoWFA/Locale_Sys2.lua:18
```
   15     { "Your group has been disbanded.", "گروهت منحل شد." },
   16     { "%s has joined the raid group.", "{1} به گروه رید پیوست." },
   17     { "%s has left the raid group.", "{1} گروه رید را ترک کرد." },
   18     { "You have joined a raid group. (While in a raid, you cannot earn credit towards most non-raid quests.)", "به یک گروه رید پیوستی. (در رید نمی‌توانی برای بی
   19     { "Party converted to Raid", "پارتی به رید تبدیل شد" },
   20     { "%s has initiated a ready check.", "{1} بررسی آمادگی را شروع کرد." },
   21     { "%s has joined the guild.", "{1} به گیلد پیوست." },
```
addon/WoWFA/Locale_Sys2.lua:140
```
  137     { "%s joins the party.", "{1} به پارتی پیوست." },
  138     { "You have learned a new passive effect: %s.", "اثر منفعل تازه~ای یاد گرفتی: {1}." },
  139     { "You have unlearned %s.", "{1} را فراموش کردی." },
  140     { "You are not in a raid group", "تو در یک رید نیستی." },
  141     { "%s declines your group invitation request.", "{1} درخواست دعوت تو به گروه را رد می‌کند." },
  142     { "%s seems to be sobering up.", "{1} دارد هشیار می‌شود." },
  143     { "You have requested to join %s's group.", "درخواست پیوستن به گروه {1} را دادی." },
```
addon/WoWFA/Locale_UI.lua:115
```
  112     { "Empty", "خالی" }, { "Item", "آیتم" }, { "Items", "آیتم~ها" }, { "Reagents", "معرف~ها" },
  113     { "Reagent Bank", "بانک معرف" }, { "Deposit All Reagents", "سپردن همهٔ معرف~ها" }, { "Money", "پول" },
  114     { "Gold", "طلا" }, { "Silver", "نقره" }, { "Copper", "مس" },
  115     -- friends, who, guild, raid
  116     { "Who", "بازیکنان" }, { "Ignore", "نادیده گرفتن" }, { "Ignored", "نادیده~گرفته~ها" },
  117     { "Add Friend", "افزودن دوست" }, { "Remove Friend", "حذف دوست" }, { "Send Message", "ارسال پیام" },
  118     { "Invite", "دعوت" }, { "Group Invite", "دعوت به گروه" }, { "Whisper", "نجوا" },
```
addon/WoWFA/Locale_UI2.lua:151
```
  148     { "FRIENDS_LIST_PLAYING", "هم~چنین در حال بازی:" },
  149     { "FRIENDS_LIST_ENTER_TEXT", "به دوستانت بگو چه می~کنی" },
  150     { "INVITE_TO_CONVERSATION", "دعوت به گفتگو" }, { "INVITE_FRIEND_TO_CONVERSATION", "دعوت دوست" },
  151     -- looking for group, raid, party
  152     { "LFG_LABEL", "می~خواهم به یک گروه بپیوندم" }, { "LFG_TITLE", "جستجوی گروه" },
  153     { "LFG_BUTTON", "جستجوی گروه / جستجوی عضو" }, { "LFG_ROLES_TITLE", "می~توانم این نقش را بازی کنم:" },
  154     { "LFG_TOOLTIP_ROLES", "نقش~ها:" }, { "LFG_TYPE_QUEST", "کوئست (گروهی)" },
```
addon/WoWFA/Modules/Sysmsg.lua:52
```
   49         end
   50     end
   51     -- 1.2.2 (21 Dec reports): rows named by their English text (Locale_Sys2) carry no
   52     -- constant name, so classify them by their words or every party, raid and guild
   53     -- line falls into sysXp and stays English for anyone with that switch off
   54     local low = string.lower(name)
   55     for _, p in ipairs({ 'party', 'raid', 'guild', 'group', 'offline', 'ready check',
```
addon/WoWFA/Modules/Sysmsg.lua:55
```
   52     -- constant name, so classify them by their words or every party, raid and guild
   53     -- line falls into sysXp and stays English for anyone with that switch off
   54     local low = string.lower(name)
   55     for _, p in ipairs({ 'party', 'raid', 'guild', 'group', 'offline', 'ready check',
   56         'loot master', 'duel', 'trade', 'has died' }) do
   57         if string.find(low, p, 1, true) then
   58             return 'sysGroup'
```
addon/WoWFA/Modules/Walk.lua:23
```
   20 -- 1.1.0: the outline family of a line by its role (titles = quest names, spell = spell names)
   21 local OLFAM = { title = "qs", spell = "sp" }
   22 
   23 local SUFFIX = { complete = "تکمیل‌شده", dungeon = "دانجن", raid = "رید", elite = "ایلیت",
   24     group = "گروهی", daily = "روزانه", pvp = "پی‌وی‌پی" }
   25 
   26 -- a wrapped colour code is kept: "|cffffd200[38] Title|r"
```
addon/WoWFA/Modules/Zones.lua:555
```
  552     if IsInInstance then
  553         inInst, itype = IsInInstance()
  554     end
  555     local dungeon = F.Usable(inInst) and inInst and F.Usable(itype) and (itype == "party" or itype == "raid") or false
  556     local kind = dungeon and (itype == "raid" and L.zone_raid or L.zone_dungeon) or nil
  557     if zone ~= lastZone then
  558         lastZone, lastSub = zone, sub
```
addon/WoWFA/Modules/Zones.lua:556
```
  553         inInst, itype = IsInInstance()
  554     end
  555     local dungeon = F.Usable(inInst) and inInst and F.Usable(itype) and (itype == "party" or itype == "raid") or false
  556     local kind = dungeon and (itype == "raid" and L.zone_raid or L.zone_dungeon) or nil
  557     if zone ~= lastZone then
  558         lastZone, lastSub = zone, sub
  559         local zfa = fa(zone)
```
- ok: raid: 21 hits
