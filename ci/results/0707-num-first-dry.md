## task 0707-num-first-dry (script)

**GREEN**


### number first

- ok: 14 templates would change
- (#) set: increases the cast range of your pet healing abilit
  before: ({0}) ست: برد اجرای توانایی {{tm:healing|شفا}} {{tm:pet|حیوان خانگی}} را {1}% و اثر آن را {2}% افزایش می‌دهد و هزینهٔ مانایش را {3}% کاهش می‌دهد.
  after:  ({0}) ست: برد اجرای توانایی {{tm:healing|شفا}} {{tm:pet|حیوان خانگی}} را {1}% و اثر آن را {2}% افزایش می‌دهد و {3}% هزینهٔ مانایش را کاهش می‌دهد.
- (#) set: increases your chance of hitting your target by #%
  before: ({0}) ست: شانس اصابت حمله به هدف را {1}% افزایش می‌دهد.
  after:  ({0}) ست: {1}% شانس اصابت حمله به هدف را افزایش می‌دهد.
- (#) set: increases your running speed by #%
  before: ({0}) ست: سرعت دویدن شما را {1}% افزایش می‌دهد.
  after:  ({0}) ست: {1}% سرعت دویدن شما را افزایش می‌دهد.
- creates a violent storm in the target area causing # nature 
  before: در ناحیهٔ هدف توفانی سهمگین ایجاد می‌کند که هر {1} ثانیه {0} {{tm:Nature damage|آسیب طبیعت}} به دشمنان وارد می‌کند و فاصلهٔ زمانی میان حمله‌هایشان را {2}% افزایش می‌دهد. مدت اثر: {3} ثانیه. {{sp:Druid
  after:  در ناحیهٔ هدف توفانی سهمگین ایجاد می‌کند که هر {1} ثانیه {0} {{tm:Nature damage|آسیب طبیعت}} به دشمنان وارد می‌کند و {2}% فاصلهٔ زمانی میان حمله‌هایشان را افزایش می‌دهد. مدت اثر: {3} ثانیه. {{sp:Druid
- equip: reduces your chance of being hit by silence by #%
  before: مجهز به: شانس سکوت‌شدن تو را {0}% کاهش می‌دهد.
  after:  مجهز به: {0}% شانس سکوت‌شدن تو را کاهش می‌دهد.
- increases all damage done by your imp, voidwalker, succubus,
  before: همهٔ {{tm:Damage|آسیب}} واردشده توسط ایمپ، ووید‌واکر، سوکوبوس، اینکوبوس و فل‌هانتر تو را {0}% افزایش می‌دهد.
  after:  همهٔ {{tm:Damage|آسیب}} واردشده توسط ایمپ، ووید‌واکر، سوکوبوس، {0}% اینکوبوس و فل‌هانتر تو را افزایش می‌دهد.
- increases the area of effect of your shouts by #% and reduce
  before: محدودهٔ اثر فریادهای تو را {0}% افزایش می‌دهد و هزینهٔ {{tm:the rage|خشمشان}} را {1}% کاهش می‌دهد.
  after:  {0}% محدودهٔ اثر فریادهای تو را افزایش می‌دهد و هزینهٔ {{tm:the rage|خشمشان}} را {1}% کاهش می‌دهد.
- increases the attack power reduction of your felhunter's tai
  before: کاهش {{tm:Attack Power|قدرت حمله}} از {{sp:Tainted Blood}} شکارچی پلید، شفایی که {{tm:Spell|اسپل}} {{sp:Devour Magic}} می‌دهد و سطح تشخیص پارانویای آن را {0}% افزایش می‌دهد و {{tm:cooldown|کول‌داون}} 
  after:  کاهش {{tm:Attack Power|قدرت حمله}} از {{sp:Tainted Blood}} شکارچی پلید، شفایی که {{tm:Spell|اسپل}} {{sp:Devour Magic}} می‌دهد و {0}% سطح تشخیص پارانویای آن را افزایش می‌دهد و {{tm:cooldown|کول‌داون}} 
- increases the focus regeneration of your pets by #% and allo
  before: بازسازی تمرکز حیوان‌های خانگی تو را {0}% افزایش می‌دهد و اجازه می‌دهد {1}% از {{tm:mana regeneration|بازیابی مانا}} تو هنگام {{tm:spellcasting|اجرای اسپل}} ادامه پیدا کند.
  after:  {0}% بازسازی تمرکز حیوان‌های خانگی تو را افزایش می‌دهد و اجازه می‌دهد {1}% از {{tm:mana regeneration|بازیابی مانا}} تو هنگام {{tm:spellcasting|اجرای اسپل}} ادامه پیدا کند.
- increases the maximum health and mana of your imp, voidwalke
  before: {{tm:Health|سلامتی}} و مانای حداکثر ایمپ، ووید‌واکر، سوکوبوس، اینکوبوس و فل‌هانتر تو را {0}% افزایش می‌دهد و مانای حداکثر خودت را {1}% افزایش می‌دهد.
  after:  {{tm:Health|سلامتی}} و مانای حداکثر ایمپ، ووید‌واکر، سوکوبوس، {0}% اینکوبوس و فل‌هانتر تو را افزایش می‌دهد و {1}% مانای حداکثر خودت را افزایش می‌دهد.
- increases your spirit by #%
  before: روحت را {0}% افزایش می‌دهد.
  after:  {0}% روحت را افزایش می‌دهد.
- reduces the attack speed and casting speed penalty of your s
  before: جریمهٔ {{tm:attack speed|سرعت حمله}} و {{tm:casting speed|سرعت اجرا}} {{tm:spell|اسپل}} {{sp:subjugate demon}} تو را {0}% کاهش می‌دهد و شانس مقاومت را {1}% کاهش می‌دهد.
  after:  جریمهٔ {{tm:attack speed|سرعت حمله}} و {{tm:casting speed|سرعت اجرا}} {{tm:spell|اسپل}} {{sp:subjugate demon}} تو را {0}% کاهش می‌دهد و {1}% شانس مقاومت را کاهش می‌دهد.
- turns the shaman into a ghost wolf, increasing speed by #%
  before: شمن را به یک {{sp:Ghost Wolf|گرگ روح}} تبدیل می‌کند و سرعت را {0}٪ افزایش می‌دهد.
  after:  شمن را به یک {{sp:Ghost Wolf|گرگ روح}} تبدیل می‌کند و {0}٪ سرعت را افزایش می‌دهد.
- turns the shaman into a ghost wolf, increasing speed by #%. 
  before: {{cls:Shaman}} را به {{sp:Ghost Wolf}} تبدیل می‌کند و سرعت را {0}% افزایش می‌دهد. فقط در فضای باز قابل استفاده است.
  after:  {{cls:Shaman}} را به {{sp:Ghost Wolf}} تبدیل می‌کند و {0}% سرعت را افزایش می‌دهد. فقط در فضای باز قابل استفاده است.
- ok: report only: nothing written
