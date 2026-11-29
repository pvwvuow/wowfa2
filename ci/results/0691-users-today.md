## task 0691-users-today (script)

**GREEN**


### step 1: add_names


### Names

- ok: spell: frigid power -> قدرت یخ‌بندان
- ok: spell: quick and the dead -> زنده‌ها و مرده‌ها
- ok: spell: black skeletal horse -> اسب اسکلتی سیاه
- ok: spell: cultivation -> کشت
- ok: spell: find herbs -> یافتن گیاهان
- ok: spell: will to survive -> اراده برای بقا
- ok: spell: perception -> ادراک
- spell: underwater breathing already there
- ok: npc: executor asharell -> مجری آشارل
- ok: npc: enraged apparition -> شبح خشمگین
- ok: npc: tormented soul -> روح شکنجه‌دیده

### Templates

- ok: tpl: inflicting # nature damage to nearby allies every # sec -> هر {1} ثانیه به متحدان نزدیک {0} {{tm:Nature damage|آسیب طبیعت}} وارد می‌کند.
- ok: tpl: your helpful spells have no mana cost. cancelled by entering combat -> {{tm:spells|اسپل‌های}} کمکی تو هزینهٔ {{tm:mana|مانا}} ندارند. با ورود به نبرد لغو می‌شود.
- ok: tpl: absorbs # damage and increases frost damage dealt by #% -> {0} {{tm:damage|آسیب}} را جذب می‌کند و {{tm:Frost damage|آسیب یخ}} وارد‌شده را {1}٪ افزایش می‌دهد.
- ok: tpl: main hand attacks have a #% chance to grant # extra attack with # increased attack power -> حمله‌های دست اصلی {0}٪ شانس دارند {1} حملهٔ اضافی با {2} واحد {{tm:Attack Power|قدرت حمله}} بیشتر بدهند.
- ok: tpl: resistance to all magic schools increased by # and allows #% of your mana regeneration to continue while casting -> مقاومت در برابر همهٔ مکتب‌های جادویی {0} واحد افزایش می‌یابد و اجازه می‌دهد {1}٪ از {{tm:Mana Regeneration|بازیابی مانا}} هنگام اجرای اسپل ادامه پیدا کند.
- ok: tpl: causes # nature damage to attackers -> به مهاجمان {0} {{tm:Nature damage|آسیب طبیعت}} وارد می‌کند.
- ok: tpl: increases armor by # and all attributes by # -> {{tm:Armor|زره}} را {0} و همهٔ ویژگی‌ها را {1} افزایش می‌دهد.
- ok: tpl: increases the friendly target's armor by # and all attributes by # for # hrs -> {{tm:Armor|زره}} هدف دوست را {0} و همهٔ ویژگی‌ها را {1} به مدت {2} ساعت افزایش می‌دهد.
- ok: tpl: increases the friendly target's armor by # and all attributes by # for # hour -> {{tm:Armor|زره}} هدف دوست را {0} و همهٔ ویژگی‌ها را {1} به مدت {2} ساعت افزایش می‌دهد.
- ok: tpl: cultivate a nearby herb, growing a duplicate you can harvest without requiring herbalism skill. each herb may only be cultivated once -> یک گیاه نزدیک را پرورش می‌دهد و یک نسخهٔ تکراری از آن رشد می‌کند که بدون نیاز به مهارت گیاه‌شناسی می‌توانی برداشتش کنی. هر گیاه فقط یک بار قابل پرورش است.
- ok: tpl: nearby herb bushes appear on the minimap. only one type of thing can be tracked at a time -> بوته‌های گیاهی نزدیک روی مینی‌مپ نشان داده می‌شوند. در هر زمان فقط یک نوع چیز را می‌شود ردیابی کرد.
- ok: tpl: instantly removes all stun effects -> فوراً همهٔ افکت‌های {{tm:stun|فلج}} را از بین می‌برد.
- ok: tpl: places a blessing on the friendly target, increasing total stats by #% for # hour. players may only have one blessing on them per paladin at any one time -> برکتی روی هدف دوست قرار می‌دهد و مجموع ویژگی‌ها را {0}٪ به مدت {1} ساعت افزایش می‌دهد. بازیکنان در هر زمان فقط یک برکت از هر پالادین می‌توانند داشته باشند.
- ok: tpl: places a blessing on the friendly target, increasing total stats by #% for # hrs. players may only have one blessing on them per paladin at any one time -> برکتی روی هدف دوست قرار می‌دهد و مجموع ویژگی‌ها را {0}٪ به مدت {1} ساعت افزایش می‌دهد. بازیکنان در هر زمان فقط یک برکت از هر پالادین می‌توانند داشته باشند.
- ok: tpl: dramatically increases stealth detection for # sec -> تشخیص استتار را به مدت {0} ثانیه به‌شدت افزایش می‌دهد.
- ok: tpl: when activated, this ability grants you an absorb shield equal to #% of your maximum health for # sec. applies forbearance for # sec. cannot be cast while forbearance is active -> با فعال‌شدن، یک سپر جذب معادل {0}٪ حداکثر {{tm:health|سلامتی}} به مدت {1} ثانیه به تو می‌دهد. به مدت {2} ثانیه {{sp:Forbearance|خویشتن‌داری}} اعمال می‌کند. تا وقتی {{sp:Forbearance|خویشتن‌داری}} فعال است قابل اجرا نیست.
- ok: tpl: underwater breath lasts #% longer than normal -> تنفس زیر آب {0}٪ بیشتر از حالت عادی دوام می‌آورد.
- ok: tpl: %s begins to regain its strength! -> %s شروع به بازیابی قدرتش می‌کند!
- ok: tpl: %s begins to summon in a blackhand dreadweaver! -> %s در حال احضار یک {{npc:Blackhand Dreadweaver}} است!
- ok: tpl: %s begins to summon in a blackhand veteran! -> %s در حال احضار یک {{npc:Blackhand Veteran}} است!
- ok: tpl: %s is nearly at full strength! -> %s تقریباً به قدرت کامل رسیده است!
- ok: tpl: %s regains its power and breaks free of its bonds! -> %s قدرتش را دوباره به دست می‌آورد و از بند‌هایش آزاد می‌شود!
- ok: tpl: all of nature's might is at my disposal, puny mortals. let us see which of my many forms it will be that ends your suffering! -> تمام قدرت طبیعت در اختیار من است، ای فانی‌های ناچیز. ببینیم کدام یک از شکل‌های بی‌شمار من است که به رنج شما پایان می‌دهد!
- ok: tpl: excellent... it would appear as if the meddlesome insects have arrived just in time to feed my legion. welcome, mortals! -> عالی... انگار حشره‌های فضول درست به موقع رسیده‌اند تا لشکر مرا سیر کنند. خوش آمدید، ای فانی‌ها!
- ok: tpl: flee while you still have a chance, mortals. you will pray for a swift death should i enter the arena -> تا فرصت دارید فرار کنید، ای فانی‌ها. اگر وارد میدان شوم، آرزوی یک مرگ سریع خواهید کرد.
- ok: tpl: foolsss... kill the one in the dress! -> احمق‌ها... آن که لباس پوشیده را بکشید!
- ok: tpl: ha! ha! ha! thank you for freeing me, fools. now let me repay you by charring the flesh from your bones -> ها! ها! ها! ممنون که آزادم کردید، ای احمق‌ها. حالا بگذارید جبران کنم و گوشت را از استخوان‌هایتان بسوزانم.
- ok: tpl: i'll crush you! -> خردت می‌کنم!
- ok: tpl: let not even a drop of their blood remain upon the arena floor, my children. feast on their souls! -> نگذارید حتی یک قطره از خونشان روی کف میدان بماند، فرزندانم. از روحشان ضیافت کنید!
- ok: tpl: me smash! you die! -> من می‌کوبم! تو می‌میری!
- ok: tpl: this cannot be!!! rend, deal with these insects -> نه، ممکن نیست!!! رند، کار این حشره‌ها را تمام کن.
- ok: tpl: the warchief shall make quick work of you, mortals. prepare yourselves! -> سردار جنگ سریع کارتان را می‌سازد، ای فانی‌ها. آماده شوید!
- ok: tpl: the legion of blackrock comes, dwarflings! we shall scorch the earth and set fire to the heavens. none shall survive.. -> لشکر بلک‌راک می‌آید، ای کوتوله‌ها! زمین را می‌سوزانیم و آسمان‌ها را آتش می‌زنیم. هیچ کس زنده نمی‌ماند...
- ok: tpl: though i move on in peace, you all have my undying gratitude. thank you for freeing me from the curse of my folly and greed -> هرچند در آرامش می‌گذرم، همهٔ شما قدردانی جاودانهٔ مرا دارید. ممنون که مرا از نفرین حماقت و طمع‌م رها کردید.
- ok: tpl: we're doomed! -> ما نابود شدیم!
- ok: tpl: with pleasure.. -> با کمال میل...
- ok: tpl: you will learn of the sanctuary only death can offer.. -> پناهگاهی را خواهید شناخت که فقط مرگ می‌تواند ببخشد...
- ok: tpl: you will make a fitting sacrifice! -> قربانی شایسته‌ای خواهید بود!
- ok: tpl: your efforts will prove fruitless. none shall stand in our way! -> تلاش‌تان بی‌نتیجه خواهد بود. هیچ کس جلوی ما نمی‌ایستد!
- ok: tpl: your victory shall be short lived. the days of both the alliance and horde are coming to an end! the next time we meet shall be the last -> پیروزی‌تان کوتاه خواهد بود. روزگار هم اتحاد و هم هورد رو به پایان است! دفعهٔ بعد که همدیگر را ببینیم آخرین بار خواهد بود.
- ok: tpl: %s lets loose a guttural growl as her body collapses. a horrifying howl can be heard echoing throughthe halls of blackrock spire. something is very, very angry -> %s همین که بدنش فرو می‌ریزد، غرشی گلویی از خود درمی‌آورد. زوزه‌ای وحشتناک در تالار‌های برج بلک‌راک می‌پیچد. چیزی بسیار، بسیار خشمگین است.
- ok: tpl: you've convinced me of your intentions, $n, and you have my thanks for being willing to help out the members of my former mercenary company, the veiled blade. now let's see, what's next on our list of things to do? -> تو مرا از نیت‌ات مطمئن کردی، $n، و از اینکه حاضری به اعضای گروه مزدور سابق من، «تیغ پوشیده» کمک کنی ممنونم. خب ببینیم، قدم بعدی در فهرست کارهایمان چیست؟
- ok: tpl: through knowledge, may we find salvation -> به یاری دانش، رستگاری را بیابیم.
- ok: tpl: when mounted on the back of a wind rider, one sees that its reputation for strength and speed is well earned -> وقتی سوار پشت یک بادسوار می‌شوی، می‌بینی که شهرتش در قدرت و سرعت بی‌دلیل نیست.
- ok: tpl: welcome back, $n. have i mentioned how good it is to have someone to talk to? alright then, let's get down to business. what's next that we have to do? -> خوش برگشتی، $n. گفته بودم چقدر خوب است کسی را دارم که باهاش حرف بزنم؟ خب، برویم سر کار. بعدش چه کار‌هایی داریم؟
- ok: 55 entries added
- ok: ledger: {'npc': 3, 'spell': 8, 'buff': 16, 'dlg': 31}

### step 2: patch_src


### ops

- ok: #1 addon/WoWFA/Modules/Spells.lua: 1 replaced
- ok: #2 addon/WoWFA/Modules/Spells.lua: 1 replaced
- ok: #3 addon/WoWFA/Modules/Spells.lua: 1 replaced
- ok: 1 files written: addon/WoWFA/Modules/Spells.lua

### step 3: lua_check


### luac -p

- ok: addon/WoWFA/Modules/Spells.lua: syntax ok
