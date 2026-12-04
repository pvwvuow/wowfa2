## task 0809-gaps-4dec (script)

**GREEN**


### step 1: have


### still missing

- spell | Curse of the Deadwood
- spell | Piercing Shot
- tpl | Next Shot ability deals 10% increased damage.
- tpl | Increases stats by 10%.
- tpl | Increases stats by 8%.
3 lines are already translated, 5 are missing

### step 2: data_peek


### Name kinds

boss, class, it, itn, npc, obj, set, spell, tree, zone

### deadwood

- names/it/d.json | deadwood boomstick | تفنگ چوب‌مرده
- names/it/d.json | deadwood headdress feather | پرِ سربندِ چوب‌مردگان
- names/it/d.json | deadwood key | کلید دارک‌وود
- names/it/d.json | deadwood ritual totem | توتم آیینیِ چوب‌مردگان
- names/it/d.json | deadwood sledge | پتک چوب‌مرده
- names/it/d.json | deadwood tribal beads | مهره‌های قبیلهٔ چوب‌مرده
- names/itn/d.json | deadwood ritual totem | توتم آیینیِ چوب‌مردگان
- names/npc/d.json | deadwood avenger | انتقام‌جوی چوب‌مرده
(16 in all)

### piercing

- names/it/p.json | piercing axe | تبر شکافنده
- names/it/p.json | piercing eye | چشم نافذ
- names/spell/p.json | piercing abilities | توانایی‌های شکافنده
- names/spell/p.json | piercing howl | زوزهٔ نافذ
- tpl/_.json | (#) set: increases damage from piercing abilities by #% | ({0}) ست: {{tm:damage|آسیب}} {{sp:piercing abilities}} {1}% افزایش می‌یابد.
- tpl/_.json | (#) set: reduces the energy cost of your piercing and lacerating spells by # | ({0}) ست: هزینهٔ {{tm:the energy|انرژی}} {{tm:spell|اسپل‌های}} سوراخ‌کردن و خراشیدن تو را {1} کاهش می‌دهد.
- tpl/u.json | use: piercing space constraints, teleports you to eternal hope in winter spring valley. al | استفاده: با عبور از محدودیت‌های فضا، شما را به {{zn:Eternal Hope in Winter Spring Valley|امید ابدی در درهٔ بها
(7 in all)

### next shot

- tpl/r.json | reduces the cooldown on your rapid fire ability by # min. in addition, when you kill a non | {{tm:cooldown|کول‌داون}} توانایی {{sp:Rapid Fire}} را {0} دقیقه کاهش می‌دهد. همچنین، وقتی دشمن شایان‌توجه را م
(1 in all)

### armor reduced by

- tpl/a.json | armor reduced by # | {{tm:Armor|زره}} {0} واحد کاهش یافته است.
- tpl/a.json | armor reduced by #. cannot use stealth or invisibility | {{tm:Armor|زره}} {0} واحد کاهش یافته است. نمی‌توان از پنهان‌کاری یا نامرئی‌شدن استفاده کرد.
(2 in all)

### increases stats by

(0 in all)

### rapid killing

- names/spell/r.json | rapid killing | کشتن سریع
- tpl/a.json | afflicting a target with serpent sting allows #% of your mana regeneration to continue whi | آلوده‌کردن هدف با {{sp:Serpent Sting}} اجازه می‌دهد {0}% از {{tm:Mana Regeneration|بازیابی مانا}} هنگام اجراکر
- tpl/r.json | reduces the cooldown on your rapid fire ability by # min. in addition, when you kill a non | {{tm:cooldown|کول‌داون}} توانایی {{sp:Rapid Fire}} را {0} دقیقه کاهش می‌دهد. همچنین، وقتی دشمن شایان‌توجه را م
(3 in all)

### step 3: src_grep


### Must have a

addon/WoWFA/Locale_Alerts.lua:144
```
  143     -- 1.2.2 (reports of 3 Dec)
  144     { "Must have a Melee Weapon equipped in the main hand", "باید یک سلاح نزدیک‌زن در دست اصلی مجهز کرده باشی." },
  145     { "No nearby herbs to cultivate.", "گیاه دارویی‌ای در این نزدیکی برای پرورش نیست." },
```
addon/WoWFA/Locale_Opt.lua:97
```
   96 L.ALERTS[#L.ALERTS + 1] = { "You are too far away.", fa("خیلی دور هستید.") }
   97 L.ALERTS[#L.ALERTS + 1] = { "Must have ammo equipped in the ammo slot.", fa("باید مهمات را در جایگاه مهمات بگذارید.") }
   98 -- 1.0.7 (user reports 25 Nov)
```
addon/WoWFA/Locale_UI3.lua:92
```
   91 L.ALERTS = L.ALERTS or {}
   92 L.ALERTS[#L.ALERTS + 1] = { "Must have a Fishing Pole equipped", fa("برای این کار باید چوب ماهیگیری در دست داشته باشید") }
   93 
```
- ok: Must have a: 3 hits

### Duel canceled

- ok: Duel canceled: 0 hits

### Duel cancelled

- ok: Duel cancelled: 0 hits

### Friend request

- ok: Friend request: 0 hits

### Out of ammo

- ok: Out of ammo: 0 hits

### use that here

- ok: use that here: 0 hits

### group leader

addon/WoWFA/Locale_Options2.lua:236
```
  235 r([[If enabled, your character will automatically switch between auto attack and auto shot.]], [[اگر فعال باشد، کاراکترت خودکار بین Auto Attack و Auto Shot جابه
  236 r([[In-Game Voice (Discord) Uses World of Warcraft's built-in voice chat powered by Discord when you are the group leader. You can link your Discord account to 
  237 r([[In-Game Voice (Legacy) Uses World of Warcraft's older voice chat service when you are the group leader. Use this option if you require Text-to-Speech or Spe
```
addon/WoWFA/Locale_Options2.lua:237
```
  236 r([[In-Game Voice (Discord) Uses World of Warcraft's built-in voice chat powered by Discord when you are the group leader. You can link your Discord account to 
  237 r([[In-Game Voice (Legacy) Uses World of Warcraft's older voice chat service when you are the group leader. Use this option if you require Text-to-Speech or Spe
  238 r([[Increases texture sharpness, particularly for textures viewed at an angle.]], [[وضوح بافت~ها را بیشتر می~کند، مخصوصاً بافت~هایی که از زاویه دیده می~شوند.]])
```
addon/WoWFA/Locale_Sys2.lua:120
```
  119     { "You have been removed from the group.", "از گروه حذف شدید." },
  120     { "You are now the group leader.", "حالا رهبر گروه هستی." },
  121     { "You are not in a raid group", "تو در یک رید نیستی." },
```
addon/WoWFA/Locale_Sys2.lua:128
```
  127     { "You have learned how to create a new item: %s.", "یاد گرفتی چطور این آیتم تازه را بسازی: {1}" },
  128     { "%s is now the group leader.", "{1} حالا رهبر گروه است." },
  129     { "%s is already in a group.", "{1} از قبل در یک گروه است." },
```
- ok: group leader: 4 hits
