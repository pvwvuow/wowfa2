## task 0940-grep-alerts (script)

**GREEN**


### Can't attack while frozen

- ok: Can't attack while frozen: 0 hits

### joined the queue

addon/WoWFA/Locale_Alerts.lua:151
```
  149     { "You cannot do that while in a party or raid group.", "وقتی در پارتی یا گروه رید هستی نمی‌توانی این کار را بکنی." },
  150     -- 1.2.2 (report 884, 10 Dec)
  151     { "You have joined the queue for Arathi Basin.", "وارد صف حوضهٔ آراتی شدی." },
  152     -- 1.2.2 (round 2, site reports 9-11 Dec: escort alerts)
  153     { "Escort Lynessa Duskblossom out of Ban'ethil (Complete)", "نگهبان لینسا شکوفه‌شفق را از بان‌اتیل بیرون ببر (انجام شد)" },
```
addon/WoWFA/Locale_Alerts.lua:187
```
  185     { "You don't own that item.", "این آیتم مال تو نیست." },
  186     -- 1.2.2 (the owner's report 8 Dec, build 859)
  187     { "Your group has joined the queue for Alterac Valley.", "گروهت وارد صف درهٔ آلتراک شد." },
  188     { "Your group has joined the queue for Arathi Basin.", "گروهت وارد صف حوضهٔ آراتی شد." },
  189     { "Can't do that while frozen", "وقتی یخ زده‌ای نمی‌توانی این کار را بکنی" },
```
addon/WoWFA/Locale_Alerts.lua:188
```
  186     -- 1.2.2 (the owner's report 8 Dec, build 859)
  187     { "Your group has joined the queue for Alterac Valley.", "گروهت وارد صف درهٔ آلتراک شد." },
  188     { "Your group has joined the queue for Arathi Basin.", "گروهت وارد صف حوضهٔ آراتی شد." },
  189     { "Can't do that while frozen", "وقتی یخ زده‌ای نمی‌توانی این کار را بکنی" },
  190     -- 1.2.2 (the owner's report 7 Dec, build 841)
```
addon/WoWFA/Locale_Sys2.lua:147
```
  145     { "You have been inactive for some time and will be logged out of the game. If you wish to remain logged in, hit the cancel button.", "مدتی است غیرفعال بوده
  146     -- 1.2.2 (report 884, 10 Dec)
  147     { "You have joined the queue for Arathi Basin.", "وارد صف حوضهٔ آراتی شدی." },
  148     { "You have joined the queue for %s.", "وارد صف {1} شدی." },
  149     -- 1.2.2 (round 2 sys, 11 Dec)
```
addon/WoWFA/Locale_Sys2.lua:148
```
  146     -- 1.2.2 (report 884, 10 Dec)
  147     { "You have joined the queue for Arathi Basin.", "وارد صف حوضهٔ آراتی شدی." },
  148     { "You have joined the queue for %s.", "وارد صف {1} شدی." },
  149     -- 1.2.2 (round 2 sys, 11 Dec)
  150     { "%s has completed that quest.", "{1} آن مأموریت را تکمیل کرد." },
```
addon/WoWFA/Locale_Sys2.lua:171
```
  169     { "You have suggested that %s join your group.", "پیشنهاد دادی که {1} به گروهت بپیوندد." },
  170     -- 1.2.2 (owner's report of 8 Dec, build 859)
  171     { "Your group has joined the queue for Alterac Valley.", "گروهت وارد صف درهٔ آلتراک شد." },
  172     { "Your group has joined the queue for Arathi Basin.", "گروهت وارد صف حوضهٔ آراتی شد." },
  173     { "Your group has joined the queue for %s.", "گروهت وارد صف {1} شد." },
```
addon/WoWFA/Locale_Sys2.lua:172
```
  170     -- 1.2.2 (owner's report of 8 Dec, build 859)
  171     { "Your group has joined the queue for Alterac Valley.", "گروهت وارد صف درهٔ آلتراک شد." },
  172     { "Your group has joined the queue for Arathi Basin.", "گروهت وارد صف حوضهٔ آراتی شد." },
  173     { "Your group has joined the queue for %s.", "گروهت وارد صف {1} شد." },
  174     { "%s has left the instance group.", "{1} از گروه اینستنس بیرون رفت." },
```
addon/WoWFA/Locale_Sys2.lua:173
```
  171     { "Your group has joined the queue for Alterac Valley.", "گروهت وارد صف درهٔ آلتراک شد." },
  172     { "Your group has joined the queue for Arathi Basin.", "گروهت وارد صف حوضهٔ آراتی شد." },
  173     { "Your group has joined the queue for %s.", "گروهت وارد صف {1} شد." },
  174     { "%s has left the instance group.", "{1} از گروه اینستنس بیرون رفت." },
  175     -- 1.2.2 (owner's report of 7 Dec, build 841)
```
- ok: joined the queue: 8 hits

### Ground mounts are not allowed

- ok: Ground mounts are not allowed: 0 hits

### Insignia Taken

- ok: Insignia Taken: 0 hits

### while sapped

- ok: while sapped: 0 hits

### no longer queued

- ok: no longer queued: 0 hits

### not in control of your actions

- ok: not in control of your actions: 0 hits

### can't chat when you're dead

- ok: can't chat when you're dead: 0 hits

### Melee Range

- ok: Melee Range: 0 hits

### mana

addon/WoWFA/Core.lua:167
```
  165 -- 1.1.6 taint, the real cause (the owner's level-2 taint.log: "Execution tainted by WoWFA while
  166 -- reading global WoWFAF_Panel - UIParentPanelManager.lua:1109"): a frame name put in
  167 -- UISpecialFrames is a global WoWFA wrote, and the game's panel manager reads every name in that
  168 -- list on Esc and when a game window opens. From there the action bar layout ran tainted
  169 -- (MultiBarBottomLeft.snappedToFrame) and the bars were blocked in combat. So NO WoWFA frame is
```
addon/WoWFA/Locale_Alerts.lua:95
```
   93     { "Your target is dead", "هدف شما مرده است" },
   94     { "Item is not ready yet.", "آیتم هنوز آماده نیست." },
   95     { "Not enough mana", "مانا کافی نیست" },
   96     { "Not enough rage", "خشم کافی نیست" },
   97     { "Not enough energy", "انرژی کافی نیست" },
```
addon/WoWFA/Locale_Options2.lua:335
```
  333 r([[Shows a message when the player gains or loses reputation with a faction.]], [[وقتی اعتبارت نزد یک جناح کم یا زیاد شود، پیام نمایش داده می~شود.]])
  334 r([[Shows a message when you enter or leave combat.]], [[وقتی وارد نبرد شوی یا از آن خارج شوی، پیام نمایش داده می~شود.]])
  335 r([[Shows a message when you fall below 20% mana or health.]], [[وقتی مانا یا سلامتی~ات زیر 20٪ برود، پیام نمایش داده می~شود.]])
  336 r([[Shows a message when you gain a shield.]], [[وقتی سپر بگیری، پیام نمایش داده می~شود.]])
  337 r([[Shows all instant gains of mana, rage, energy, and chi.]], [[همهٔ دریافت~های آنیِ مانا، Rage، Energy و Chi نمایش داده می~شود.]])
```
addon/WoWFA/Locale_Options2.lua:337
```
  335 r([[Shows a message when you fall below 20% mana or health.]], [[وقتی مانا یا سلامتی~ات زیر 20٪ برود، پیام نمایش داده می~شود.]])
  336 r([[Shows a message when you gain a shield.]], [[وقتی سپر بگیری، پیام نمایش داده می~شود.]])
  337 r([[Shows all instant gains of mana, rage, energy, and chi.]], [[همهٔ دریافت~های آنیِ مانا، Rage، Energy و Chi نمایش داده می~شود.]])
  338 r([[Shows all periodic gains of mana, rage, and energy.]], [[همهٔ دریافت~های دوره~ایِ مانا، Rage و Energy نمایش داده می~شود.]])
  339 r([[Shows an alert in the middle of the screen when you lose control of your character.]], [[وقتی کنترل کاراکترت را از دست بدهی، وسط صفحه هشدار نمایش داده می~شو
```
addon/WoWFA/Locale_Options2.lua:338
```
  336 r([[Shows a message when you gain a shield.]], [[وقتی سپر بگیری، پیام نمایش داده می~شود.]])
  337 r([[Shows all instant gains of mana, rage, energy, and chi.]], [[همهٔ دریافت~های آنیِ مانا، Rage، Energy و Chi نمایش داده می~شود.]])
  338 r([[Shows all periodic gains of mana, rage, and energy.]], [[همهٔ دریافت~های دوره~ایِ مانا، Rage و Energy نمایش داده می~شود.]])
  339 r([[Shows an alert in the middle of the screen when you lose control of your character.]], [[وقتی کنترل کاراکترت را از دست بدهی، وسط صفحه هشدار نمایش داده می~شو
  340 r([[Shows attacks against you that dodge, parry, or miss.]], [[حمله~هایی که روی تو Dodge، Parry یا Miss می~شوند نمایش داده می~شود.]])
```
addon/WoWFA/Modules/Options.lua:26
```
   24 
   25 local SCOPE = "SettingsPanel"
   26 -- 1.2.4: a Lua function of the game (the menu manager) is called through securecallfunction, so our taint never reaches it
   27 local scall = securecallfunction or function(fn, ...)
   28     return fn(...)
```
tests/run.lua:740
```
  738         end
  739     end
  740     check("no WoWFA frame name in UISpecialFrames (the panel manager reads them: taint)", not hit)
  741     local pf = F.PanelFrame()
  742     local was = pf:IsShown()
```
- ok: mana: 7 hits
