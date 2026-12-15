-- WoWFA Forever - texts of the game alerts (the red messages in the middle of
-- the screen: "Out of range.", "Invalid target", ...). Each row is
-- { GlobalStrings name, Persian }: the English text is read from the game's own
-- global (so it is always the exact text this client shows) and the Persian is
-- drawn instead. %s / %d in the English become %s / %d in the Persian.
-- Lua 5.1 has no \u escape: the half-space (ZWNJ) is written as Z.

local L = WoWFAF_L
local Z = "\226\128\140"

L.al_hdr = "هشدارهای بازی"
L.al_on = "هشدارهای میان صفحه به فارسی"
L.al_on_d = "پیام" .. Z .. "هایی مثل «خارج از برد» و «هدف نامعتبر» که وسط صفحه ظاهر می" .. Z .. "شوند"

L.ch_on = "چت فارسی"
L.ch_on_d = "فونت چت فارسی می" .. Z .. "شود و پیام" .. Z .. "های فارسی درست دیده می" .. Z .. "شوند (مخاطب هم باید ادان داشته باشد)"

L.ch_size = "اندازه فونت چت (درصد)"

L.sh_newer = "این کد را کسی با نسخهٔ جدیدتر اددان ساخته؛ هر چه این نسخه می" .. Z .. "شناسد اعمال شد. برای بقیه" .. Z .. "اش اددان را آپدیت کن."
L.sh_upd = "این کد از نسخهٔ جدیدتر اددان است و این نسخه نمی" .. Z .. "تواند بخواندش. اددان را از wowfarsi.ir آپدیت کن."

L.fa_on = "فونت فارسی در کل بازی"
L.fa_on_d = "فونت همهٔ نوشته" .. Z .. "های بازی عوض می" .. Z .. "شود تا فارسی هیچ" .. Z .. "جا مربع نشود (چت، نام" .. Z .. "ها، نامه، دوستان). ظاهر نوشته" .. Z .. "های انگلیسی هم کمی فرق می" .. Z .. "کند."

L.ALERTS = {
    { "SPELL_FAILED_OUT_OF_RANGE", "خارج از برد." },
    { "ERR_OUT_OF_RANGE", "خارج از برد." },
    { "SPELL_FAILED_BAD_TARGETS", "هدف نامعتبر" },
    { "SPELL_FAILED_BAD_IMPLICIT_TARGETS", "هدف نامعتبر" },
    { "ERR_ABILITY_COOLDOWN", "توانایی هنوز آماده نیست." },
    { "ERR_SPELL_COOLDOWN", "جادو هنوز آماده نیست." },
    { "ERR_ITEM_COOLDOWN", "آیتم هنوز آماده نیست." },
    { "ERR_INVALID_ATTACK_TARGET", "نمی" .. Z .. "توانید به این هدف حمله کنید." },
    { "ERR_GENERIC_NO_TARGET", "هدفی ندارید." },
    { "SPELL_FAILED_UNIT_NOT_INFRONT", "هدف باید جلوی شما باشد." },
    { "ERR_BADATTACKFACING", "رو به سمت اشتباه هستید!" },
    { "ERR_BADATTACKPOS", "خیلی دور هستید!" },
    { "SPELL_FAILED_NOT_BEHIND", "باید پشت هدف باشید." },
    { "SPELL_FAILED_LINE_OF_SIGHT", "هدف در خط دید نیست" },
    { "SPELL_FAILED_TOO_CLOSE", "هدف خیلی نزدیک است" },
    { "ERR_OUT_OF_MANA", "مانا کافی نیست" },
    { "ERR_OUT_OF_RAGE", "خشم کافی نیست" },
    { "ERR_OUT_OF_ENERGY", "انرژی کافی نیست" },
    { "ERR_OUT_OF_FOCUS", "تمرکز کافی نیست" },
    { "SPELL_FAILED_MOVING", "هنگام حرکت نمی" .. Z .. "توانید این کار را انجام دهید." },
    { "SPELL_FAILED_AFFECTING_COMBAT", "در نبرد هستید" },
    { "SPELL_FAILED_TARGETS_DEAD", "هدف شما مرده است" },
    { "SPELL_FAILED_INTERRUPTED", "قطع شد" },
    { "SPELL_FAILED_SPELL_IN_PROGRESS", "کار دیگری در حال انجام است" },
    { "SPELL_FAILED_FIZZLE", "ناکام ماند" },
    { "ERR_INV_FULL", "کیف شما پر است." },
    { "ERR_LOOT_GONE", "این آیتم دیگر در دسترس نیست." },
    { "ERR_NOT_ENOUGH_MONEY", "پول کافی ندارید." },
    -- 1.0.8 (the owner's report + a sweep of the common ones): rows named by their English text
    { "The merchant doesn't want that item.", "فروشنده این آیتم را نمی" .. Z .. "خرد." },
    { "You are too full to eat more now.", "آن" .. Z .. "قدر سیر هستید که دیگر نمی" .. Z .. "توانید چیزی بخورید." },
    { "You can't do that when you're dead.", "وقتی مرده" .. Z .. "اید نمی" .. Z .. "توانید این کار را انجام دهید." },
    { "Can't do that while stunned", "وقتی فلج شده" .. Z .. "اید نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "Can't do that while silenced", "وقتی ساکت شده" .. Z .. "اید نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "Can't do that while confused", "وقتی سردرگم هستید نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "Can't do that while fleeing", "هنگام فرار نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "Can't do that while asleep", "وقتی خواب هستید نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "Can't do that while charmed", "وقتی افسون شده" .. Z .. "اید نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "Can't do that while horrified", "وقتی وحشت" .. Z .. "زده هستید نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "You can't do that while in combat", "در نبرد نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "You can't do that yet", "هنوز نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "That bag is full.", "آن کیف پر است." },
    { "You can't carry any more of those items.", "دیگر نمی" .. Z .. "توانید از این آیتم بیشتر حمل کنید." },
    { "No path available", "راهی برای رسیدن نیست" },
    { "Target is friendly", "هدف دوست است" },
    { "Target is hostile", "هدف دشمن است" },
    { "Target is not dead", "هدف نمرده است" },
    { "Target is in combat", "هدف در نبرد است" },
    { "You must be standing to do that", "برای این کار باید ایستاده باشید" },
    { "That ability requires combo points", "این توانایی به امتیاز ترکیبی نیاز دارد" },
    { "You don't have permission to loot that corpse.", "اجازهٔ غارت این جسد را ندارید." },
    { "You are too far away to loot that corpse.", "برای غارت این جسد خیلی دور هستید." },
    { "That object is busy.", "آن شیء مشغول است." },
    { "Missing reagent: %s", "ماده" .. Z .. "ای که لازم است را ندارید: %s" },
    { "Requires %s", "نیاز به %s" },
    { "You are too far away.", "خیلی دور هستید." },
    { "You can't mount here.", "اینجا نمی" .. Z .. "توانید سوار مرکب شوید." },
    { "You are mounted.", "سوار مرکب هستید." },
    { "Can't attack while mounted.", "سوار بر مرکب نمی" .. Z .. "توانید حمله کنید." },
    { "You can't do that while mounted.", "سوار بر مرکب نمی" .. Z .. "توانید این کار را انجام دهید." },
    { "You are in shapeshift form", "در حالت تغییر شکل هستید" },
    { "Your pet is dead.", "حیوان خانگی شما مرده است." },
    { "You already have a pet.", "از قبل یک حیوان خانگی دارید." },
    { "You must have a target.", "باید هدف داشته باشید." },
    { "Target needs to be in front of you.", "هدف باید جلوی شما باشد." },
    { "You must be behind your target.", "باید پشت هدف باشید." },
    { "Your target is dead", "هدف شما مرده است" },
    { "Item is not ready yet.", "آیتم هنوز آماده نیست." },
    { "Not enough mana", "مانا کافی نیست" },
    { "Not enough rage", "خشم کافی نیست" },
    { "Not enough energy", "انرژی کافی نیست" },
    { "You have no target.", "هدفی ندارید." },
    { "Inventory is full.", "کیف شما پر است." },
    { "You don't have enough money.", "پول کافی ندارید." },
    { "You can't use that item.", "نمی" .. Z .. "توانید از این آیتم استفاده کنید." },
    { "You can't do that while swimming", "هنگام شنا نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "You can't do that while sitting", "وقتی نشسته" .. Z .. "اید نمی" .. Z .. "توانید این کار را انجام دهید" },
    { "You are unable to move", "نمی" .. Z .. "توانید حرکت کنید" },
    { "You are too far away!", "خیلی دور هستید!" },
    { "You can't loot while in combat.", "در نبرد نمی" .. Z .. "توانید غارت کنید." },
    { "You cannot do that while dead.", "وقتی مرده" .. Z .. "اید نمی" .. Z .. "توانید این کار را انجام دهید." },
    { "Your skill is not high enough.", "مهارت شما به اندازهٔ کافی بالا نیست." },
    { "You must be in a group to do that.", "برای این کار باید در گروه باشید." },
    { "That item is not ready yet.", "آن آیتم هنوز آماده نیست." },
    { "Can't do that while moving", "هنگام حرکت نمی" .. Z .. "توانید این کار را انجام دهید." },
    -- 1.0.9 (the owner's report 25 Nov)
    { "Objective Complete.", "هدف انجام شد." },
    { "Resisted", "مقاومت کرد" },
    { "%s slain: %d/%d", "%s کشته" .. Z .. "شده: %d/%d" },
    -- 1.1.0 (the owner's report 25 Nov + nearby ones)
    { "Item is locked.", "آیتم قفل است." },
    { "That item is locked.", "آن آیتم قفل است." },
    { "You can't do that right now.", "الان نمی" .. Z .. "توانید این کار را انجام دهید." },
    { "Another action is in progress", "کار دیگری در حال انجام است" },
    { "Interrupted", "قطع شد" },
    { "Invalid target", "هدف نامعتبر" },
    { "Not yet recovered", "هنوز آماده نیست" },
    { "You are facing the wrong way!", "رو به سمت اشتباه هستید!" },
    { "Target too close", "هدف خیلی نزدیک است" },
    { "Your target is out of range.", "هدف شما خارج از برد است." },
    { "Out of range.", "خارج از برد." },
    { "You don't have enough reagents", "مواد لازم را ندارید" },
    -- 1.1.3 (the owner's report 25 Nov, build 71091)
    { "New flight path discovered!", "مسیر پرواز تازه" .. Z .. "ای کشف شد!" },
    { "Your pet is not dead.", "حیوان همراه شما نمرده است." },
    -- 1.2.2 (the owner's report 2 Dec, build 732)
    { "You can't do that while moving!", "هنگام حرکت نمی‌توانی این کار را بکنی!" },
    { "Can't ping this.", "نمی‌توانی این را پینگ کنی." },
    { "You cannot sell a soulbound item.", "نمی‌توانی آیتم Soulbound را بفروشی." },
    { "You have an active summon already.", "یک احضار فعال داری." },
    -- 1.2.2 (reports of 1 Dec, builds 732 / 719 / 637)
    { "Creature not tameable.", "این موجود قابل رام‌کردن نیست." },
    { "No fish are hooked.", "هیچ ماهی‌ای به قلاب نیفتاده." },
    { "Your fish got away!", "ماهی‌ات فرار کرد!" },
    { "Can't attack while asleep.", "در خواب نمی‌توانی حمله کنی." },
    { "You cannot auction a lootable item.", "نمی‌توانی آیتمِ قابل‌Loot را حراج کنی." },
    -- 1.2.2 (reports of 3 Dec)
    { "Must have a Melee Weapon equipped in the main hand", "باید یک سلاح نزدیک‌زن در دست اصلی مجهز کرده باشی." },
    { "No nearby herbs to cultivate.", "گیاه دارویی‌ای در این نزدیکی برای پرورش نیست." },
    { "Mail sent.", "نامه فرستاده شد." },
    { "You do not have the required proficiency for that item.", "مهارت لازم برای این آیتم را نداری." },
    -- 1.2.2 (build 71346, new GlobalString)
    { "You cannot do that while in a party or raid group.", "وقتی در پارتی یا گروه رید هستی نمی‌توانی این کار را بکنی." },
    -- 1.2.2 (report 884, 10 Dec)
    { "You have joined the queue for Arathi Basin.", "وارد صف حوضهٔ آراتی شدی." },
    -- 1.2.2 (13 Dec reports and owner log: alerts)
    { "Can't attack while frozen.", "وقتی یخ زده~ای نمی~توانی حمله کنی." },
    { "You have joined the queue for Alterac Valley.", "وارد صف دره آلتراک شدی." },
    { "You have joined the queue for Warsong Gulch.", "وارد صف دره وارسونگ شدی." },
    { "Ground mounts are not allowed here", "اینجا مانت زمینی مجاز نیست" },
    { "Insignia Taken - You can only resurrect at the graveyard", "نشان گرفته شد - فقط در قبرستان می~توانی زنده شوی" },
    { "Can't do that while sapped", "وقتی سَپ شده~ای نمی~توانی این کار را بکنی" },
    { "You are no longer queued.", "دیگر در صف نیستی." },
    { "You are not in control of your actions", "کنترل کارهایت دست خودت نیست" },
    { "You can't chat when you're dead!", "وقتی مرده~ای نمی~توانی چت کنی!" },
    { "You can't do that while in the barber shop", "وقتی در آرایشگاه هستی نمی~توانی این کار را بکنی" },
    { "Get Me Out of Here! failed.", "«من را از اینجا بیرون ببر!» ناموفق بود." },
    -- 1.2.2 (14 Dec reports: alerts)
    { "The door is locked.", "در قفل است." },
    { "Copied URL to clipboard", "نشانی در حافظه کپی شد" },
    { "You are no longer Away.", "دیگر دور از کیبورد نیستی." },
    { "You are now Away: AFK", "حالا دور از کیبوردی: AFK" },
    { "Your group has been disbanded.", "گروهت منحل شد." },
    { "You don't meet the requirements for that quest.", "شرایط لازم برای آن مأموریت را نداری." },
    { "Protect Kaya failed.", "محافظت از کایا ناموفق بود." },
    { "15 Patients Saved! (Complete)", "۱۵ بیمار نجات یافتند! (کامل شد)" },
    { "Protect Belnistrasz while he performs the ritual to shut down the idol (Complete)", "هنگام اجرای آیین خاموش کردن بت از بلنیستراز محافظت کن (کامل شد)" },
    { "Wrath of the Blue Flight completed.", "«خشم پرواز آبی» کامل شد." },
    -- 1.2.2 (round 2, site reports 9-11 Dec: escort alerts)
    { "Escort Lynessa Duskblossom out of Ban'ethil (Complete)", "نگهبان لینسا شکوفه‌شفق را از بان‌اتیل بیرون ببر (انجام شد)" },
    { "Escort OOX-09/HL to the shoreline beyond Overlook Cliff (Complete)", "OOX-09/HL را تا ساحل آن‌سوی صخرهٔ اوورلوک همراهی کن (انجام شد)" },
    { "Escort OOX-17/TN to Steamwheedle Port (Complete)", "OOX-17/TN را تا بندرگاه استیم‌ویدل همراهی کن (انجام شد)" },
    { "Escort Rin'ji to safety (Complete)", "رینجی را به جای امن برسان (انجام شد)" },
    { "Escort Zimmix Sputterspark to safety (Complete)", "زیمیکس اسپاترسپارک را به جای امن برسان (انجام شد)" },
    { "Lead Mist safely to Sentinel Arynia Cloudsbreak (Complete)", "مه را سالم به نگهبان ارینیا کلاودزبریک برسان (انجام شد)" },
    { "Offer the sacrifice at the fountain (Complete)", "قربانی را در چشمه تقدیم کن (انجام شد)" },
    -- 1.2.2 (site reports 9-10 Dec)
    { "Cannot use while swimming", "هنگام شنا نمی‌توانی از این استفاده کنی" },
    { "Cannot use on the ground", "روی زمین نمی‌توانی از این استفاده کنی" },
    { "Cleanse the Thunderhorn Water Well (Complete)", "چاه آب تاندرهورن را پاک کن (انجام شد)" },
    { "Cleanse the Winterhoof Water Well (Complete)", "چاه آب وینترهوف را پاک کن (انجام شد)" },
    { "Enter the Dead Fields (Complete)", "وارد دشت‌های مرده شو (انجام شد)" },
    { "Escort Perith Stormhoof out of Palemane Rock (Complete)", "پریت استورم‌هوف را از پیل‌مین راک بیرون ببر (انجام شد)" },
    { "Gauge Neeru Fireblade's reaction to you being a member of the Burning Blade (Complete)", "واکنش نیرو فایربلید به عضویتت در تیغهٔ سوزان را بسنج (انجام شد)" },
    -- 1.2.2 (the owner's report 9 Dec, build 873)
    { "That is already being used", "این همین حالا در حال استفاده است" },
    { "Tirion's Tale (Complete)", "داستان تیریون (انجام شد)" },
    -- 1.2.2 (the site reports of 6-8 Dec)
    { "Immune", "مصون" },
    { "Can't attack while banished.", "وقتی تبعید شده‌ای نمی‌توانی حمله کنی." },
    { "There is no direct path to that destination!", "راه مستقیمی به آن مقصد نیست!" },
    { "Must be in Bear Form, Dire Bear Form", "باید در شکل خرس یا شکل خرس مهیب باشی" },
    { "You are busy looting", "مشغول لوت کردنی" },
    { "You can't loot right now.", "الان نمی‌توانی لوت کنی." },
    { "Can only use while swimming", "فقط هنگام شنا می‌شود از این استفاده کرد" },
    { "Can't do that while moving.", "در حال حرکت نمی‌توانی این کار را بکنی." },
    { "Escort Corporal Keeshan back to Redridge (Complete)", "سرجوخه کیشان را تا ردریج همراهی کن (انجام شد)" },
    { "Must be in Cat Form", "باید در شکل گربه باشی" },
    { "Only Arrows can be placed in that.", "فقط تیر را می‌شود در این گذاشت." },
    { "Tobin's spot visited (Complete)", "جای توبین را دیدی (انجام شد)" },
    { "You are already at full Health", "سلامتی‌ات همین حالا پر است" },
    { "You don't own that item.", "این آیتم مال تو نیست." },
    -- 1.2.2 (the owner's report 8 Dec, build 859)
    { "Your group has joined the queue for Alterac Valley.", "گروهت وارد صف درهٔ آلتراک شد." },
    { "Your group has joined the queue for Arathi Basin.", "گروهت وارد صف حوضهٔ آراتی شد." },
    { "Can't do that while frozen", "وقتی یخ زده‌ای نمی‌توانی این کار را بکنی" },
    -- 1.2.2 (the owner's report 7 Dec, build 841)
    { "No path available for your pet", "راهی برای رسیدن پِتت نیست" },
    { "You cannot sell items to this merchant", "نمی‌توانی به این فروشنده آیتم بفروشی" },
    { "Your pet doesn't like that food.", "پِتت این غذا را دوست ندارد." },
    { "Security Countdown Elapsed (Complete)", "شمارش معکوس امنیتی به پایان رسید (انجام شد)" },
    { "Shipment delivered to Mount Hyjal before it expires (Complete)", "محموله پیش از تمام شدن مهلت به کوه هایجال رسید (انجام شد)" },
    -- 1.2.2 (the owner's report 6 Dec, build 841, and the site reports of 4-5 Dec)
    { "No equipment slot is available for that item.", "هیچ جای خالی تجهیزات برای این آیتم نیست." },
    { "Can't do that while incapacitated", "وقتی از کار افتاده‌ای نمی‌توانی این کار را بکنی" },
    { "Can't attack while incapacitated.", "وقتی از کار افتاده‌ای نمی‌توانی حمله کنی." },
    { "Can't use while incapacitated.", "وقتی از کار افتاده‌ای نمی‌توانی از این استفاده کنی." },
    { "Can't do that while banished", "وقتی تبعید شده‌ای نمی‌توانی این کار را بکنی" },
    { "Can't attack while polymorphed.", "وقتی مسخ شده‌ای نمی‌توانی حمله کنی." },
    { "You can't do that while rooted.", "وقتی درجا میخکوب شده‌ای نمی‌توانی این کار را بکنی." },
    { "Must be in Battle Stance", "باید در حالت نبرد باشی" },
    { "Must be in Defensive Stance", "باید در حالت دفاعی باشی" },
    { "You must be in stealth mode.", "باید در حالت پنهان‌کاری باشی." },
    { "Trade target is too far away.", "طرف معامله خیلی دور است." },
    { "Your cast didn't land in fishable water", "قلابت در آبی نیفتاد که بشود در آن ماهی گرفت" },
    { "All Nameplates Turned On", "همهٔ نوارهای نام روشن شدند" },
    { "There are no nearby corpses to eat", "جسدی برای خوردن در این نزدیکی نیست" },
    { "Could not send ping: too many pings sent at once.", "پینگ فرستاده نشد: پینگ‌های هم‌زمان خیلی زیاد است." },
    { "Only Herbs can be placed in that.", "فقط گیاهان دارویی را می‌شود در این گذاشت." },
    -- 1.2.2 (the owner's report 5 Dec, build 831)
    { "You cannot place a feature that close to a creature or object.", "نمی‌توانی چنین چیزی را این‌قدر نزدیک به یک موجود یا شیء قرار بدهی." },
    -- 1.2.2 (the owner's report 4 Dec, build 789)
    { "Must have a Ranged Weapon equipped", "باید یک سلاح دوربرد مجهز کرده باشی." },
    { "Duel canceled.", "دوئل لغو شد." },
    { "Friend request has been sent", "درخواست دوستی فرستاده شد." },
    { "Out of ammo", "مهمات تمام شد." },
    { "You can't use that here.", "اینجا نمی‌توانی از این استفاده کنی." },
    -- 1.2.2 (the owner's report 30 Nov, build 714)
    { "You must choose a reward.", "باید یک پاداش انتخاب کنید." },
    -- 1.1.8 (the owner's report 27 Nov, build 71139)
    { "There is nothing to attack.", "چیزی برای حمله وجود ندارد." },
    { "Can't do that while in combat", "در نبرد نمی" .. Z .. "توانید این کار را انجام دهید" },
}
