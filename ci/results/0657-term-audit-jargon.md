## task 0657-term-audit-jargon (script)

**GREEN**

rows scanned: 38923

### loot /\bloot/ rows=7 n:it:5,n:npc:2

  غنیمت 3/9
  e.g. loot-a-rang -> لوت‌آرنگ
  e.g. maury's loot -> غنیمت موری
  e.g. defias looter -> غارتگر دیفیاس

### lootmethod /group loot|master looter|round robin|need before greed|free for all|personal loot/ rows=0 

  

### quality /\b(uncommon|legendary|heirloom|epic)\b/ rows=16 n:it:12,n:itn:1,n:npc:1,n:zone:2

  موروثی 5/5
  e.g. epic -> حماسی
  e.g. legendary -> افسانه‌ای
  e.g. heirloom axe -> تبرِ موروثی

### roll /\b(rolls?|rolled)\b/ rows=7 n:it:3,n:npc:1,tpl:3

  
  e.g. keeper of the rolls -> پاسبان طومارها
  e.g. conjured sweet roll -> رولِ شیرینِ احضاری
  e.g. conjured cinnamon roll -> رولِ دارچینِ احضاری

### raid /\braid\b/ rows=32 n:it:1,tpl:31

  اعضای 15/49  یاردی 14/49  رید 6/7  گروهی 3/6  ساعت، 3/7  هم‌کلاس 3/3  هستند 3/7  جاری 3/4
  e.g. raid consumables -> مواد مصرفی ریید
  e.g. ranged attack power party or raid -> {{tm:Attack Power|قدرت حمله}}ٔ دوربرد برای گروه یا رید
  e.g. increases the ranged attack power of party or raid members within # yd -> {{tm:Ranged Attack Power|قدرت حملهٔ دوربرد}} {{tm:party or raid members|اعضای گروه یا رید}

### party /\bparty\b/ rows=66 n:it:1,n:npc:1,tpl:64

  اعضای 34/49  شعاع 30/70  یاردی 27/49  عضو 11/25  بازیکن 10/34  گروه 8/28  لحظه 5/20  پایان 5/11  یکی 5/18  گروهش 4/4  فاصلهٔ 4/14  نمی‌تواند 4/9
  e.g. party grenade -> نارنجک جشن
  e.g. war party kodo -> کودوی دستهٔ جنگی
  e.g. ranged attack power party or raid -> {{tm:Attack Power|قدرت حمله}}ٔ دوربرد برای گروه یا رید

### group /\bgroup\b/ rows=16 n:it:1,tpl:15

  اعضای 14/49  گروه 11/28  شوند 6/13  دروازه‌ای 6/6  می‌توانند 6/13  عبور 6/11  گروهی 4/6  ساعت، 3/7  هم‌کلاس 3/3  هستند 3/7  رید 3/7
  e.g. tablet of group astral recall -> لوح بازگشت اختری گروهی
  e.g. creates a portal, teleporting group members that use it to darnassus -> دروازه‌ای ایجاد می‌کند که اعضای گروه می‌توانند با عبور از آن به {{zn:Darnassus}} منتقل شون
  e.g. creates a portal, teleporting group members that use it to ironforge -> دروازه‌ای ایجاد می‌کند که اعضای گروه می‌توانند با عبور از آن به {{zn:Ironforge}} منتقل شون

### guild /\bguild\b/ rows=3 n:it:2,n:npc:1

  
  e.g. guild tabard -> شنل‌نشانهٔ گیلد
  e.g. guild charter -> منشور انجمن
  e.g. world guild tabbard vendor -> فروشندهٔ جهانی پیش‌بند نشان‌دار انجمن

### tank /\btank/ rows=13 n:it:2,n:npc:10,tpl:1

  تانک 10/12
  e.g. steam tank -> تانک بخار
  e.g. kobold tank -> تانک کوبولد
  e.g. qiraji tank -> تانک کیراژی

### healer /\bhealer/ rows=8 n:it:2,n:npc:6

  شفادهندهٔ 4/4
  e.g. kobold healer -> شفادهندهٔ کوبولد
  e.g. spirit healer -> شفادهندهٔ روح
  e.g. healer's staff -> عصای شفاگر

### dps /\bdps\b|damage dealer/ rows=0 

  

### aggro /\baggro|\bthreat/ rows=71 n:it:3,n:itn:1,n:npc:1,tpl:66

  ایجاد 27/55  تهدید 20/20  ایجادشده 17/17  بسیار 10/22  بالا 9/13  احتمال 7/26  نمی‌کند، 5/6  زیادی 3/6  بدون 3/10  نمی‌کند 3/10
  e.g. commander aggro'gosh -> فرمانده اگروگوش
  e.g. enchant gloves - threat -> افسونِ دستکش: تهدید
  e.g. beginnings of the undead threat -> آغاز تهدید مردگان

### buff /\bdebuff|\bbuff/ rows=6 n:npc:4,n:spell:1,tpl:1

  
  e.g. flame buffet -> سیلی شعله
  e.g. flame buffet totem -> توتم رگبار شعله
  e.g. horde tower buffer -> تقویت‌کنندهٔ برج هورد

### mob /\bmobs?\b/ rows=2 n:npc:2

  
  e.g. pirate treasure trigger mob -> موجود محرک گنجینهٔ دزد دریایی
  e.g. warlock mount ritual mob type 3, infernal (dnd) -> آیین احضار مرکب جادوگر اهریمنی نوع ۳، دوزخی (دی‌ان‌دی)

### cooldown /\bcooldown/ rows=142 tpl:142

  توانایی 24/73  کول‌داون 5/5  برطرف 4/15  مشترک 4/5  دایرهٔ 4/7  کوتاه‌تر 3/3  ندارد 3/9  حذف 3/4
  e.g. use: eat me.(# sec cooldown) -> استفاده: مرا بخور. ({{tm:cooldown|کول‌داون}} {0} ثانیه)
  e.g. use: heals # to # hp.(# min cooldown) -> استفاده: {0} تا {1} {{tm:HP|سلامتی}} بازیابی می‌کند. ({{tm:cooldown|کول‌داون}} {2} دقیقه)
  e.g. rank #: cooldown # sec instead of # sec -> رنک {0}: {{tm:Cooldown|کول‌داون}} {1} ثانیه به‌جای {2} ثانیه

### pull /\bpulls?\b/ rows=2 tpl:2

  
  e.g. stop! you'll pull her head off! -> بس کن! سرش رو می‌کَنی!
  e.g. fill yer tankard and pull up a chair. we've stories to tell and kegs t -> جامت رو پر کن و یه صندلی بکش جلو. قصه داریم برای گفتن و بشکه برای خالی‌کردن.

### proc /\bproc\b/ rows=1 n:it:1

  
  e.g. aura proc damage sword -> شمشیرِ برخوردِ آسیبِ هاله

### crit /\bcrit/ rows=130 n:it:5,n:npc:4,n:spell:1,tpl:120

  پاداش 12/39  حمله‌هایت 6/11  بحرانی 5/5  تو، 5/6  موفق 4/6  غیردوره‌ای 4/5  بسته 4/16  می‌گیرند 4/9  نادیده 4/12  حمله‌ها 4/13  فعال‌شدن، 4/6  می‌دهند 4/6
  e.g. critical mass -> جرم بحرانی
  e.g. trick - critter -> تریک کریتتر
  e.g. trapped critter -> جانور کوچک به‌دام‌افتاده

### dungeon /\bdungeon/ rows=1 tpl:1

  
  e.g. are you interested in exploring one of these dungeons? -> دوست داری یکی از این سیاه‌چال‌ها رو کاوش کنی؟

### quest /\bquests?\b/ rows=11 n:it:3,n:npc:7,tpl:1

  تسخیر 4/4  تحویل 3/8
  e.g. chu's quest item -> آیتمِ مأموریتِ چو
  e.g. quest item placeholder -> جای‌نگهدارِ آیتم مأموریت
  e.g. quest reward placeholder -> جای‌نگهدارِ پاداش مأموریت

### coins /\b(gold|silver|copper)\b/ rows=247 n:it:211,n:itn:18,n:npc:3,n:zone:6,tpl:9

  سکهٔ 46/66  نقره‌ای 36/94  مسی 31/31  طلای 30/31  طلایی 25/67  مسِ 23/23  نقرهٔ 21/51  طلا 15/15  سخت 14/28  استرلینگ 10/10  مس 9/9  مسیِ 9/9
  e.g. "gold" -> «طلا»
  e.g. gold bar -> شمشِ طلا
  e.g. gold bar -> شمشِ طلا

### trade /\btrade\b/ rows=7 n:npc:2,n:zone:3,tpl:2

  تجاری 3/4
  e.g. trade zone -> منطقهٔ تجاری
  e.g. trade quarter -> محلهٔ بازرگانان
  e.g. trade district -> محلهٔ تجاری

### auction /\bauction/ rows=33 n:it:1,n:npc:31,n:zone:1

  حراج‌گذار 31/31
  e.g. auction house -> حراجی
  e.g. auctioneer cain -> حراج‌گذار کاین
  e.g. auctioneer grum -> حراج‌گذار گروم

### mount /\bmount\b/ rows=21 n:it:5,n:npc:7,n:zone:3,tpl:6

  مرکب 10/19
  e.g. kodo mount -> مَرکب کودو
  e.g. mount hyjal -> کوه هایجال
  e.g. argent mount -> مرکب نقره‌ای

### reputation /\breputation/ rows=0 

  

### afk /\bafk\b|away from keyboard/ rows=0 

  
