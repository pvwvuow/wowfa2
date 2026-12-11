## task 0918-tr-names-tpl (script)

**GREEN**


### Names

- ok: npc: blackthorne adept -> ماهر بلکثورن
- ok: npc: blackthorne cultist -> فرقه‌گرای بلکثورن
- ok: npc: blackthorne courier -> پیک بلکثورن
- ok: npc: lasher sproutling -> نهال شلاقزن
- ok: npc: blooming lasher -> شلاقزن شکوفا
- ok: npc: nightsaber guardian -> نگهبان شبدندان
- ok: npc: ghansurok -> گانسوروک
- ok: spell: cerulean prideclaw -> ناخنِ غرورِ آبیِ آسمانی
- CONFLICT spell: dire wolf has گرگ مهیب (given گرگ دهشتناک), not changed
- ok: spell: rallying cry of the dragonslayer -> فریاد گردهمایی اژدهاکُش
- ok: spell: aviana's blessing of the feather -> برکت پر آویانا
- spell: astral recall already there
- spell: mark of the wild already there
- spell: starfire already there
- spell: moonfire already there
- CONFLICT spell: feral charge has یورش وحشیانه (given یورش وحشی), not changed
- CONFLICT spell: cultivation has کشت (given پرورش), not changed
- spell: find herbs already there
- spell: wisp spirit already there
- ok: spell: tanning -> دباغی
- CONFLICT spell: leatherworking has چرم‌دوزی (given چرمکاری), not changed
- ok: zone: salty sailor tavern -> میکدهٔ ملوان نمکی

### Templates

- ok: tpl: increases critical chance of all spells and attacks by #%, increases attack power by #, and increases spell damage and healing by up to # -> شانس ضربهٔ بحرانی همهٔ اسپل‌ها و حمله‌ها را {0}٪ افزایش می‌دهد، قدرت حمله را {1} واحد افزایش می‌دهد و آسیب و شفای اسپل را تا {2} واحد افزایش می‌دهد.
- ok: tpl: combat will remove the blessing -> نبرد برکت را از بین می‌برد.
- ok: tpl: falling speed will be slowed temporarily -> سرعت سقوط به‌طور موقت کند می‌شود.
- ok: tpl: #% discount from: cenarion circle (neutral) -> {0}٪ تخفیف از: حلقهٔ سناریون (بیطرف)
- ok: tpl: #% discount from: gnomeregan exiles (friendly) -> {0}٪ تخفیف از: تبعیدیان گنومرگان (دوستانه)
- ok: tpl: #% discount from: high order (friendly) -> {0}٪ تخفیف از: نظم والا (دوستانه)
- ok: tpl: #% discount from: ironforge (friendly) -> {0}٪ تخفیف از: ایرونفورج (دوستانه)
- ok: tpl: #% discount from: kirin tor (friendly) -> {0}٪ تخفیف از: کرین تور (دوستانه)
- ok: tpl: #% discount from: darnassus (friendly) -> {0}٪ تخفیف از: دارناسوس (دوستانه)
- ok: tpl: #% discount from: stormwind (honored) -> {0}٪ تخفیف از: استورمویند (محترم)
- ok: tpl: increases the friendly target's armor by # for # hrs -> زره هدف همپیمان را {0} واحد به مدت {1} ساعت افزایش می‌دهد.
- ok: tpl: #% discount from: stormwind (friendly) -> {0}٪ تخفیف از: استورمویند (دوستانه)
- ok: tpl: costs: # -> هزینه: {0}
- ok: tpl: summons and dismisses a rideable prideclaw -> یک غرورچنگال سواری را احضار و مرخص می‌کند.
- ok: tpl: #% discount from: darnassus (honored) -> {0}٪ تخفیف از: دارناسوس (محترم)
- ok: tpl: yanks the caster through the twisting nether back to revantusk village. speak to an innkeeper in a different place to change your home location -> جادوگر را از میان ندر پیچ‌درپیچ به دهکدهٔ ریوانتسک برمی‌گرداند. برای عوض کردن محل خانه‌ات، در جای دیگری با یک مسافرخانه‌دار صحبت کن.
- ok: tpl: requires journeyman riding skill -> به مهارت سوارکاری شاگردِکاردان نیاز دارد.
- ok: tpl: yanks the caster through the twisting nether back to gadgetzan. speak to an innkeeper in a different place to change your home location -> جادوگر را از میان ندر پیچ‌درپیچ به گجتزان برمی‌گرداند. برای عوض کردن محل خانه‌ات، در جای دیگری با یک مسافرخانه‌دار صحبت کن.
- ok: tpl: increases the friendly target's armor by # for # hour -> زره هدف همپیمان را {0} واحد به مدت {1} ساعت افزایش می‌دهد.
- ok: tpl: yanks the caster through the twisting nether back to booty bay. speak to an innkeeper in a different place to change your home location -> جادوگر را از میان ندر پیچ‌درپیچ به خلیج غنیمت برمی‌گرداند. برای عوض کردن محل خانه‌ات، در جای دیگری با یک مسافرخانه‌دار صحبت کن.
- CONFLICT tpl requires bear form, dire bear form has نیازمند {{sp:Bear Form|شکل خرس}} یا {{sp:Dire Bear Form|شکل خرس هولناک}} (given به شکل خرس و شکل خرس دهشتناک نیاز دارد.), not changed
- CONFLICT tpl charge an enemy, immobilizing them and interrupting any spell they are casting for # sec has به دشمن با {{sp:charge}} {{sp:Charge|یورش}} می‌برد، او را بی‌حرکت می‌کند و اجرای هر {{tm:spell|اسپل}} را به مدت {0} ثانیه {{tm:interrupt|قطع}} می‌کند. (given به دشمن یورش می‌برد، او را به مدت {0} ثانیه بی‌حرکت می‌کند و هر اسپل در حال اجرا را قطع می‌کند.), not changed
- ok: tpl: summons and dismisses a rideable dire wolf -> یک گرگ دهشتناک سواری را احضار و مرخص می‌کند.
- ok: tpl: yanks the caster through the twisting nether back to the crossroads. speak to an innkeeper in a different place to change your home location -> جادوگر را از میان ندر پیچ‌درپیچ به چهارراه برمی‌گرداند. برای عوض کردن محل خانه‌ات، در جای دیگری با یک مسافرخانه‌دار صحبت کن.
- ok: tpl: exclusive with: mark of the wild -> انحصاری با: نشان وحش
- ok: tpl: allows a leatherworker to make high quality leather armors, up to a maximum potential skill of # -> به چرمکار اجازه می‌دهد زره‌های چرمی باکیفیت بالا بسازد، تا حداکثر مهارت بالقوهٔ {0}.
- ok: tpl: allows the skinner to add features to a wilderness camp -> به پوست‌کن اجازه می‌دهد امکاناتی به کمپ صحرایی اضافه کند.
- ok: 37 entries added
