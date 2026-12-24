## task 1158-fix-drift (fix)

**GREEN**


### Ops

- ok: #1 set tpl['increases critical chance of all spells and attacks by #%, increases attack power by #, and increases spell damage and healing by up to #']: 'شانس ضربهٔ بحرانی همهٔ اسپل\u200cها و حمله\u200cها را {0}% افزایش می\u200cدهد، قدرت حمله را {1} واحد افزایش می\u200cدهد و آسیب و شفای اسپل را تا {2} واحد افزایش می\u200cدهد.' -> 'شانس ضربهٔ بحرانی همهٔ اسپل\u200cها و حمله\u200cها را {0}% افزایش می\u200cدهد، قدرت حمله را {1} واحد و آسیب اسپل و شفا را تا {2} واحد افزایش می\u200cدهد.'
- ok: #2 set tpl['increases critical chance of all spells and attacks by #%, increases attack power by #, and increases spell damage and healing by up to #. no effect while in a raid instance']: 'شانس بحرانی همه اسپل\u200cها و حمله\u200cها را {0}٪، قدرت حمله را {1} و آسیب و درمان اسپل را تا {2} افزایش می\u200cدهد. در اینستنس رید اثری ندارد.' -> 'شانس ضربهٔ بحرانی همهٔ اسپل\u200cها و حمله\u200cها را {0}% افزایش می\u200cدهد، قدرت حمله را {1} واحد و آسیب اسپل و شفا را تا {2} واحد افزایش می\u200cدهد. در اینستنس رید اثری ندارد.'
- ok: #3 set tpl['increases chance for a melee, ranged, or spell critical by #% and all attributes by #']: 'شانس ضربهٔ بحرانی نزدیک، دوربرد و جادو را {0}% و همهٔ ویژگی\u200cها را {1} واحد افزایش می\u200cدهد.' -> 'شانس ضربهٔ بحرانی حمله\u200cهای نزدیک، دوربرد و اسپل را {0}% و همهٔ ویژگی\u200cها را {1} واحد افزایش می\u200cدهد.'
- ok: #4 set tpl['increases chance for a melee, ranged, or spell critical by #% and all attributes by #. no effect while in a raid instance']: 'شانس بحرانی حمله نزدیک، دوربرد یا اسپل را {0}٪ و همه ویژگی\u200cها را {1} افزایش می\u200cدهد. در اینستنس رید اثری ندارد.' -> 'شانس ضربهٔ بحرانی حمله\u200cهای نزدیک، دوربرد یا اسپل را {0}% و همهٔ ویژگی\u200cها را {1} واحد افزایش می\u200cدهد. در اینستنس رید اثری ندارد.'
- ok: #5 set tpl['camp chair: critical strike chance with all spells and attacks increased by #%']: 'صندلی اردوگاه: شانس ضربهٔ بحرانیِ همهٔ طلسم\u200cها و حمله\u200cها {0}% بیشتر می\u200cشود.' -> 'صندلی اردوگاه: شانس ضربهٔ بحرانی همهٔ اسپل\u200cها و حمله\u200cها {0}% بیشتر می\u200cشود.'
- ok: #6 set tpl['requires one-handed axes, one-handed maces, one-handed swords']: 'نیازمند {{sp:One-handed Axes|تبر یک\u200cدستی}}، گرز یک\u200cدستی یا شمشیر یک\u200cدستی.' -> 'نیازمند {{it:One-handed Axes|تبر یک\u200cدستی}}، {{it:One-handed Maces|گرز یک\u200cدستی}} یا {{it:One-handed Swords|شمشیر یک\u200cدستی}}.'

### Counts

| table | rows |
|---|---|
| names.boss | 31 |
| names.class | 19 |
| names.it | 20562 |
| names.itn | 2573 |
| names.npc | 10896 |
| names.obj | 141 |
| names.set | 67 |
| names.spell | 1504 |
| names.tree | 30 |
| names.zone | 1615 |
| quests | 5604 |
| quests_with_title | 5604 |
| tpl | 3789 |
| ui | 25 |

### Gates

- ok: 0 errors

### Ratchet (known debt, may only shrink)

| gate | now | allowed |
|---|---|---|
| latin_in_fa | 492 | 492 |
| marker_unresolved | 12 | not set |
| name_pairs_boss | 1 | not set |
| name_pairs_npc | 150 | not set |
| name_pairs_spell | 43 | 43 |
| name_pairs_zone | 30 | 30 |
| slot_unused | 17 | 17 |
| unit_word | 3 | 5 |
<details><summary>latin_in_fa (492)</summary>

- q:842:desc: از پاسگاه دورنگاه کارگال، جادهٔ غربی را دنبال کنید.
در سه‌راه T شکل، به چپ بپیچی
- q:1068:desc: خردکن‌های XT:۴ و XT:۹ را بکشید و سپس به سیرت استون‌بریک در مرز   و   برگردید.
- q:1658:t: نفوذ به جشن ویکرمن (PvP)
- q:2205:t: جست‌وجوی SI:۷
- q:2300:t: SI:7
- q:2381:desc: را به ورنیکس پست در رتچت برگردانید. یادتان نرود که E.C.A.C. و ابزارهای دزدی را ا
- q:2458:desc: به برج شرکت ونچر، در شمال   سفر کنید و با مأمور مخفیِ دست شکسته، سرکارگر فیزول، 
- q:2608:desc: با دستور /Lay down دراز بکشید تا   معاینه‌تان کند. اگر علت را پیدا نکند، چطور در
- q:5672:det: روز بزرگی فرا رسیده،  . به سنی رسیده‌ای که در آن <priests or priestesses> ما آمو
- q:6185:desc: را برای سرنخ‌هایی دربارهٔ «بلایت‌کالر» و مأموران گمشدهٔ SI:۷ بگرد. اگر نشان SI:۷
- q:96658:obj: با <quest ender> در <town> صحبت کن تا   را بیاموزی.
*  را از <quest ender> در <t
- q:96658:o1: با <quest ender> در <town> صحبت کن تا   را بیاموزی.
- q:96658:o2: *  را از <quest ender> در <town> بیاموز
- n:itn:combat task briefing iii: توجیه‌نامهٔ نبرد III
- n:itn:combat task briefing iv: توجیه‌نامهٔ نبرد IV
- n:itn:combat task briefing vi: توجیه‌نامهٔ نبرد VI
- n:itn:combat task briefing viii: توجیه‌نامهٔ نبرد VIII
- n:itn:combat task briefing xi: توجیه‌نامهٔ نبرد XI
- n:itn:logistics task briefing x: توجیه‌نامهٔ مأموریتِ تدارکات X
- n:itn:tactical task briefing ix: توجیه‌نامهٔ تاکتیکی IX
- n:itn:tactical task briefing v: توجیه‌نامهٔ تاکتیکی V
- n:itn:tactical task briefing vii: توجیه‌نامهٔ تاکتیکی VII
- n:it:barely legible journal entry, page i: یادداشتِ دفترچهٔ ناخوانا، برگ I
- n:it:barely legible journal entry, page ii: یادداشتِ دفترچهٔ ناخوانا، برگ II
- n:it:barely legible journal entry, page iii: یادداشتِ دفترچهٔ ناخوانا، برگ III
- n:it:barely legible journal entry, page iv: یادداشتِ دفترچهٔ ناخوانا، برگ IV
- n:it:barely legible journal entry, page ix: یادداشتِ دفترچهٔ ناخوانا، برگ IX
- n:it:barely legible journal entry, page v: یادداشتِ دفترچهٔ ناخوانا، برگ V
- n:it:barely legible journal entry, page vi: یادداشتِ دفترچهٔ ناخوانا، برگ VI
- n:it:barely legible journal entry, page vii: یادداشتِ دفترچهٔ ناخوانا، برگ VII
- n:it:barely legible journal entry, page viii: یادداشتِ دفترچهٔ ناخوانا، برگ VIII
- n:it:barely legible journal entry, page x: یادداشتِ دفترچهٔ ناخوانا، برگ X
- n:it:book of deathstones: rune of teleportation i: کتابِ سنگ‌های مرگ: رونِ تله‌پورت I
- n:it:book of deathstones: rune of teleportation ii: کتابِ سنگ‌های مرگ: رونِ تله‌پورت II
- n:it:book of entangling roots ii: کتابِ ریشه‌های گیرنده II
- n:it:book of entangling roots iii: کتابِ ریشه‌های گیرنده III
- n:it:book of entangling roots iv: کتابِ ریشه‌های گیرنده IV
- n:it:book of entangling roots v: کتابِ ریشه‌های گیرنده V
- n:it:book of entangling roots vi: کتابِ ریشه‌های گیرنده VI
- n:it:book of faerie fire ii: کتاب آتشِ پری II

</details>
<details><summary>marker_unresolved (12)</summary>

- q:1421:desc: {{npc:Abandoned}}
- q:4985:det: {{npc:Abandoned}}
- q:7844:obj: {{npc:Plunder}}
- q:86574:obj: {{it:Stonetalon Supplies}}
- q:95189:com: {{npc:Oran}}
- q:95204:com: {{npc:Oran}}
- q:97279:obj: {{npc:Abandoned}}
- q:97279:det: {{npc:Abandoned}}
- q:98386:obj: {{it:Tarantula Egg}}
- q:98387:obj: {{it:Stolen Weapons}}
- tpl:another student. wonderful. this is why lydon belongs to the: {{npc:Lydon}}
- tpl:close, but no cigar! i'm afraid you'll have to talk to my si: {{npc:Jemma}}

</details>
<details><summary>name_pairs_boss (1)</summary>

- boss: ماروویثِ بی‌مرگ، عنصرِ نخستین <- deathless marrow with primeval elemental, deathless marrowwith primeval elemental

</details>
<details><summary>name_pairs_npc (150)</summary>

- npc: «خاله» برنیس استون‌فیلد <- "auntie" bernice stonefield, \"auntie\" bernice stonefield
- npc: «جسور» جانسون <- "plucky" johnson, \"plucky\" johnson
- npc: «پسر خوش‌تیپ» دانکن <- "pretty boy" duncan, \"pretty boy\" duncan
- npc: «گرگ دریا» مک‌کینلی <- "sea wolf" mackinley, \"sea wolf\" mackinley
- npc: «لرزان» فیلیپ <- "shaky" phillipe, \"shaky\" phillipe
- npc: «جیغ‌زن» ثورن‌منتل <- "squealer" thornmantle, \"squealer\" thornmantle
- npc: «بدبو» ایگناتز <- "stinky" ignatz, \"stinky\" ignatz
- npc: «چشم مرداب» یارل <- "swamp eye" jarl, \"swamp eye\" jarl
- npc: الینا <- alina, elynna
- npc: آنوبیسات نگهبان <- anubisath guardian, anubisath sentinel, anubisath warder
- npc: نگهبان انویل‌ریج <- anvilrage guardsman, anvilrage warden
- npc: اسب جنگی نقره‌ای <- argent charger, argent warhorse
- npc: اسب مرگ نقره‌ای <- argent deathcharger, argent deathsteed
- npc: نگهبان نقره‌ای <- argent guard, argent sentry
- npc: حفار بائل‌دون <- bael'dun digger, bael'dun excavator
- npc: سوسک <- beetle, roach
- npc: لجن سیاه <- black ooze, black slime
- npc: درخت کهن سوخته <- blackened ancient, charred ancient
- npc: باسیلیسک سوخته <- blackened basilisk, scorched basilisk
- npc: احضارگر تبر خونین <- bloodaxe evoker, bloodaxe summoner
- npc: جادوگر استخوان <- bone caster, bone mage, bone witch
- npc: استخوان‌جو <- bone chewer, gnawbone
- npc: سازهٔ استخوانی <- bone construct, bony construct
- npc: براک <- brack, brakk
- npc: احضارگر تیغهٔ سوزان <- burning blade invoker, burning blade summoner
- npc: ویرانگر سوزان <- burning destroyer, burning ravager
- npc: لاشه‌خوار <- carrion devourer, corpsefeeder
- npc: سوسک لاشه <- carrion scarab, corpse scarab
- npc: غارتگر اعماق غار <- caverndeep looter, caverndeep reaver
- npc: نگهبان قهرمان <- champion guardian, champion guardsman, champion sentinel
- npc: چاکی «ده‌انگشتی» <- chucky "ten thumbs", chucky \"ten thumbs\"
- npc: بچه‌اژدهای کبالتی <- cobalt broodling, cobalt whelp
- npc: احضارگر سرخ <- crimson conjuror, scarlet evoker, scarlet invoker
- npc: مدافع سرخ <- crimson defender, scarlet defender
- npc: نگهبان سرخ <- crimson guardsman, scarlet guardsman, scarlet sentinel, scarlet sentry, scarlet warder
- npc: نوآموز سرخ <- crimson initiate, scarlet neophyte
- npc: بازپرس سرخ <- crimson inquisitor, scarlet inquisitor
- npc: راهب سرخ <- crimson monk, scarlet friar, scarlet monk
- npc: کاهن سرخ <- crimson priest, scarlet priest
- npc: مار سرخ <- crimson snake, scarlet snake

</details>
<details><summary>name_pairs_spell (43)</summary>

- spell: شلیک هدفمند <- aim shot, targeted shot
- spell: انفجار اسرار <- arcane blast, arcane explosion
- spell: درخشش اسرار <- arcane brilliance, arcane light
- spell: نفرین رنج <- bane of agony, curse of agony
- spell: نفرین نابودی <- bane of doom, curse of doom
- spell: فریاد نبرد <- battle roar, battle shout
- spell: شفای پیوندی <- binding heal, holy binding
- spell: خونریزی <- bleed, bleeding, hemorrhage
- spell: فهم اسکرول <- comprehend scroll, comprehension
- spell: بلعیدن سایه <- consume shadows, devour shadow
- spell: بی‌رحمی <- cruelty, ruthlessness
- spell: داوری صلیبی <- crusader judgement, crusader judgment
- spell: سپر الهی <- divine aegis, divine shield
- spell: انفجار آتش <- fire blast, flame blast
- spell: فوران آتش <- fire nova, pyroclasm
- spell: شوک آتش <- fire shock, flame shock
- spell: گلولهٔ آتشین <- firebolt, pyroblast
- spell: رگبار <- flurry, volley
- spell: تلهٔ انجماد <- freeze trap, freezing trap
- spell: موهبت طبیعت <- gift of nature, gift of the wild
- spell: شفای بزرگ <- greater heal, greater healing
- spell: دعای شفا <- healing prayer, prayer of healing
- spell: خواب زمستانی <- hibernate, hibernation
- spell: خاکسترکردن <- incinerate, incineration
- spell: داوری <- judgement, judgment
- spell: تازیانهٔ درد <- lash of pain, whip of pain
- spell: موج شفای کوچک <- lesser healing wave, minor healing wave
- spell: تیر آذرخش <- lightning arrow, lightning bolt
- spell: سلاح گرداب <- maelstrom weapon, vortex weapon
- spell: توتم چشمهٔ مانا <- mana fountain totem, mana spring totem
- spell: شلیک چندگانه <- multi-shot, multiple shot, multiple shots
- spell: دعای پایداری <- prayer of fortitude, prayer of tenacity
- spell: شفای سریع <- quick heal, swift heal
- spell: احیا <- resurrect, resurrection
- spell: درد سوزان <- scorching pain, searing pain
- spell: مهر صلیبی <- seal of crusaders, seal of the crusader
- spell: مهر خشم <- seal of fury, seal of wrath
- spell: تیر سایه <- shadow arrow, shadow bolt
- spell: قفل اسپل <- spell block, spell blockade, spell lock
- spell: ضربهٔ توفان <- storm strike, stormstrike

</details>
<details><summary>name_pairs_zone (30)</summary>

- zone: آن‌قیراج <- ahn qiraj, ahn'qiraj
- zone: معبد آن‌قیراج <- ahn'qiraj temple, temple of ahn'qiraj
- zone: ارتفاعات آراتی <- arathi heights, arathi highlands
- zone: تالار قهرمانان <- champions' hall, hall of champions
- zone: پاسگاه صلیبیون <- crusader outpost, crusader's outpost
- zone: جزایر نیزهٔ تاریک <- dark spear islands, darkspear islands
- zone: دایر مول: شرق <- dire maul east, dire maul: east
- zone: دایر مول: شمال <- dire maul north, dire maul: north
- zone: دایر مول: غرب <- dire maul west, dire maul: west
- zone: شهر غرق‌شده <- drowned city, sunken city
- zone: طاعون‌زار شرقی <- east plaguelands, eastern plaguelands
- zone: جنگل فل‌وود <- felwood forest, forest of felwood
- zone: قلهٔ هایجال <- hyjal peak, hyjal summit
- zone: کاراژان <- karazan, karazhan
- zone: اتاق کل‌توزاد <- kel'thuzad chamber, kel'thuzad's chamber
- zone: سنگرگاه کرول‌دوک <- krol'dok stronghold, kroldok stronghold
- zone: درهٔ نورث‌شایر <- northshire valley, northshire valley - camelot
- zone: لانهٔ اونیکسیا <- onyxia s lair, onyxia's lair
- zone: مرداب ریزر <- razor marsh, razor swamp
- zone: صومعهٔ سرخ: زرادخانه <- scarlet monastery armory, scarlet monastery: armory
- zone: صومعهٔ سرخ: کلیسای جامع <- scarlet monastery cathedral, scarlet monastery: cathedral
- zone: صومعهٔ سرخ: گورستان <- scarlet monastery graveyard, scarlet monastery: graveyard
- zone: صومعهٔ سرخ: کتابخانه <- scarlet monastery library, scarlet monastery: library
- zone: جنگل سیلورپاین <- silver pine forest, silverpine forest
- zone: دیوار آسمان <- skywall, wall of the sky
- zone: قلعهٔ تیراگارد <- tiragard castle, tiragarde keep
- zone: درهٔ وارسانگ <- warsong canyon, warsong gulch
- zone: طاعون‌زار غربی <- west plaguelands, western plaguelands
- zone: زول‌فراک <- zul farrak, zul'farrak
- zone: زول‌گوروب <- zul gurub, zul'gurub

</details>
<details><summary>slot_unused (17)</summary>

- tpl:(#) set: each time you gain a discipline effect, decrease it: number #3 never shown
- tpl:(#) set: healing chain spells cast time reduced by #.# sec: number #3 never shown
- tpl:(#) set: increases your critical strike chance by #.#%: number #3 never shown
- tpl:(#) set: reduces the cast time of your flaming storm spell b: number #3 never shown
- tpl:(#) set: reduces the cast time of your healing spells by #.#: number #3 never shown
- tpl:(#) set: reduces the cast time of your holy light spell by #: number #3 never shown
- tpl:(#) set: reduces the cast time of your mind control spell by: number #3 never shown
- tpl:(#) set: reduces the cast time of your quick heal spells by : number #3 never shown
- tpl:(#) set: reduces the cooldown of storm strike by #.# sec: number #3 never shown
- tpl:(#) set: reduces the cooldown of your swift heal spells by #: number #3 never shown
- tpl:(#) set: shortens the cast time of your banish spell by #.# : number #3 never shown
- tpl:(#) set: shortens the cooldown of your berserk ability by #.: number #3 never shown
- tpl:(#) set: shortens the cooldown of your judgment spell by #.#: number #3 never shown
- tpl:(#) set: shortens the cooldown of your power of transformati: number #3 never shown
- tpl:(#) set: your hibernation spell can now be cast in cheetah f: number #4 never shown
- tpl:(#) set: your resurrect spell can now be cast in bear form a: number #3 never shown
- tpl:damage per second increased by #.#: number #2 never shown

</details>
<details><summary>unit_word (3)</summary>

- tpl:"taught you to permanently enchant a pair of gloves, giving : {0} not followed by دقیقه
- tpl:(#) set: damage spells have a chance to cause you to maintai: {2} not followed by ثانیه
- tpl:rank #: # yards instead of # yards, # instead of #, # min in: {6} not followed by دقیقه

</details>
