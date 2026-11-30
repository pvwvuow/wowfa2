-- WoWFA Forever - rc30 texts: the switches and sliders of the new things
-- (system lines per group, alert size, quest list size) and two more alerts
-- named by their English text (the client has no global name we know for them;
-- a row whose first field holds a space is the English text itself).
-- ~ is a half-space (ZWNJ).

local L = WoWFAF_L

local function fa(s)
    return (string.gsub(s, "~", "\226\128\140"))
end

L.ls_size = fa("اندازهٔ فونت لیست مأموریت~ها و ردیاب (درصد)")
L.al_size = fa("اندازهٔ هشدارهای میان صفحه (درصد)")
L.fa_size = fa("اندازه فونت متن~های بازی (درصد)")
L.sec_sizes = fa("اندازه فونت~ها")
L.sz_intro = fa("همه اسلایدرهای اندازه اینجا هستند. هر اسلایدر فقط یک گروه از متن~ها را عوض می~کند و با اسلایدر دیگر قاطی نمی~شود.")
L.sz_own_h = fa("متن~های فارسی خود ادآن")
L.sz_own_d = fa("تولتیپ~ها، توضیح اسپل~ها و تلنت~ها، پنجره مأموریت و اسم اسپل~ها در کتاب اسپل. لیست مأموریت و متن~های بازی را عوض نمی~کند.")
L.sz_list_h = fa("لیست مأموریت~ها و ردیاب")
L.sz_list_d = fa("فقط خط~های فارسی لیست مأموریت کنار نقشه (کلید M) و ردیاب. در ۱۰۰ درصد عنوان ۱۳ و هدف ۱۲ است. خطی که از ردیف بلندتر شود خودش کوچک می~شود تا توی هم نرود.")
L.sz_all_h = fa("متن~های خود بازی (انگلیسی هم)")
L.sz_all_d = fa("اندازه متن~های خود بازی، انگلیسی هم. ۱۰۰ درصد = اندازه خود بازی. با کلید بالا خاموش یا روشن کار می~کند. چت و هشدارها اسلایدر جدا دارند.")
L.sz_other_h = fa("چت، هشدارها و پنجره تنظیمات")
L.sz_chat_d = fa("فقط پنجره~های چت و کادر نوشتن.")
L.sz_alert_d = fa("فقط پیام~های قرمز وسط صفحه.")
L.sz_win_d = fa("فقط خود پنجره تنظیمات.")
L.sy_sysLoot = fa("پیام~های Loot و پول")
L.sy_sysXp = fa("پیام~های تجربه، سطح و مأموریت~ها")
L.sy_sysRep = fa("پیام~های اعتبار، مهارت و جادوی تازه")
L.sy_sysGroup = fa("پیام~های گروه و AFK")

L.pf_hdr = fa("پروفایل~های من")
L.pf_d = fa("تنظیمات فعلی (بخش~ها، نمایش، رنگ~ها، اندازه~ها و هشدارها) را با یک اسم ذخیره کن و بعداً با یک کلیک «اعمال» برگردان. اسم را در کادر زیر بنویس. پروفایل~ها برای همهٔ کاراکترهای این اکانت مشترک~اند (حداکثر ۱۰).")
L.pf_save = fa("ذخیرهٔ پروفایل")
L.pf_load = fa("اعمال")
L.pf_del = fa("حذف")
L.pf_del_sure = fa("مطمئنی؟")
L.pf_saved = fa("پروفایل «%s» ذخیره شد.")
L.pf_updated = fa("پروفایل «%s» به~روز شد.")
L.pf_loaded = fa("پروفایل «%s» اعمال شد.")
L.pf_deleted = fa("پروفایل «%s» حذف شد.")
L.pf_none = fa("هنوز پروفایلی نساخته~ای. یک اسم بنویس و «ذخیرهٔ پروفایل» را بزن.")

L.rp_hdr = fa("گزارش برای ما: چیزهایی که هنوز فارسی نیستند")
L.rp_d = fa("خط پایین هر چیزی است که افزونه در بازی دید و فارسی~اش را نداشت (هشدار، اسم NPC، منطقه و...). «انتخاب برای کپی» را بزن، بعد Ctrl+C، و متن را در سایت wowfarsi.ir/report یا در سرور دیسکورد wowfarsi برای ما بفرست تا در نسخهٔ بعد فارسی شود. کوئست~ها و NPC~های تازه هم خودکار جمع می~شوند (/wowfa harvest). اسم بازیکن~ها و حیوان خانگی~ها هیچ~وقت ترجمه نمی~شود.")
L.btn_miss_copy = fa("انتخاب برای کپی")

-- 1.0.5 (the owner: the Status page must be clear about WHAT to copy)
L.rp2_hdr = fa("گزارش برای ما")
L.rp2_steps = fa("هر چیزی که افزونه در بازی می~بیند و هنوز فارسی~اش را ندارد (مأموریت، متن و هدف مأموریت، اسم NPC، منطقه، اسپل، هشدار و...) خودکار اینجا جمع می~شود. برای فرستادن: ۱) دکمهٔ «انتخاب متن گزارش» را بزن. ۲) Ctrl+C را بزن. ۳) در سایت wowfarsi.ir/report بچسبان (Ctrl+V) و «ارسال گزارش» را بزن.")
L.rp2_count = fa("%d مورد بدون ترجمه پیدا شد:")
L.rp2_none = fa("هنوز چیز بدون ترجمه~ای پیدا نشده. بازی کن؛ هر متن انگلیسی خودکار اینجا اضافه می~شود.")
L.rp2_box = fa("متن گزارش (همین را کپی کن):")
L.rp2_btn = fa("انتخاب متن گزارش")
L.rp2_copied = fa("انتخاب شد. حالا Ctrl+C را بزن و در wowfarsi.ir/report بچسبان.")
L.rp2_sep = "، "
L.MISS_KIND = {
    quest = fa("مأموریت"),
    qtext = fa("متن مأموریت"),
    qold = fa("مأموریت تغییرکرده"),
    obj = fa("هدف مأموریت"),
    npc = fa("اسم NPC"),
    object = fa("اسم شیء"),
    spell = fa("اسم اسپل"),
    tpl = fa("توضیح اسپل"),
    tip = fa("راهنمای اسپل"),
    zone = fa("منطقه"),
    alert = fa("هشدار"),
}

L.ALERTS = L.ALERTS or {}
L.ALERTS[#L.ALERTS + 1] = { "Internal mail database error.", fa("خطای داخلی پایگاه دادهٔ نامه~ها.") }
L.ALERTS[#L.ALERTS + 1] = { "Your pet already knows %s.", fa("حیوان خانگی~ات %s را از قبل بلد است.") }
L.ALERTS[#L.ALERTS + 1] = { "Your pet is not high enough level", fa("سطح حیوان خانگی~ات به اندازهٔ کافی بالا نیست") }
L.ALERTS[#L.ALERTS + 1] = { "All Nameplates Turned Off", fa("همهٔ Nameplate~ها خاموش شد") }
L.ALERTS[#L.ALERTS + 1] = { "You can't loot that item now.", fa("همین حالا نمی~توانید آن آیتم را Loot کنید.") }
L.ALERTS[#L.ALERTS + 1] = { "Your gear is at %s durability - time to repair.", fa("دوام تجهیزاتت روی %s است، وقت تعمیر!") }
L.ALERTS[#L.ALERTS + 1] = { "You do not have an active Fire Totem.", fa("توتم آتش فعالی نداری.") }
L.ALERTS[#L.ALERTS + 1] = { "Enemy Nameplates Turned Off", fa("Nameplate~های دشمنان خاموش شد") }
L.ALERTS[#L.ALERTS + 1] = { "Enemy Nameplates Turned On", fa("Nameplate~های دشمنان روشن شد") }
L.ALERTS[#L.ALERTS + 1] = { "Friendly Nameplates Turned Off", fa("Nameplate~های دوستان خاموش شد") }
L.ALERTS[#L.ALERTS + 1] = { "Friendly Nameplates Turned On", fa("Nameplate~های دوستان روشن شد") }
L.ALERTS[#L.ALERTS + 1] = { "That is already being used.", fa("این از قبل در حال استفاده است.") }
L.ALERTS[#L.ALERTS + 1] = { "You can't do that yet.", fa("هنوز نمی~توانی این کار را بکنی.") }
L.ALERTS[#L.ALERTS + 1] = { "Spell not learned", fa("اسپل یاد گرفته نشده است") }
L.ALERTS[#L.ALERTS + 1] = { "Drowning", fa("در حال غرق~شدن") }
L.ALERTS[#L.ALERTS + 1] = { "Internal auction error.", fa("خطای داخلی حراجی.") }
L.ALERTS[#L.ALERTS + 1] = { "The item was not found.", fa("آیتم پیدا نشد.") }
L.ALERTS[#L.ALERTS + 1] = { "You are mounted.", fa("شما سوار مرکب هستید.") }
L.ALERTS[#L.ALERTS + 1] = { "Your pet is dead. Use Revive Pet.", fa("حیوان خانگی شما مرده است. از Revive Pet استفاده کنید.") }
L.ALERTS[#L.ALERTS + 1] = { "You do not have a pet to summon.", fa("پتی برای احضار ندارید.") }
L.ALERTS[#L.ALERTS + 1] = { "Discovered: %s", fa("کشف شد: %s") }
L.ALERTS[#L.ALERTS + 1] = { "There is no loot.", fa("Loot وجود ندارد.") }
-- 1.0.6 (user report 25 Nov)
L.ALERTS[#L.ALERTS + 1] = { "You are too far away.", fa("خیلی دور هستید.") }
L.ALERTS[#L.ALERTS + 1] = { "Must have ammo equipped in the ammo slot.", fa("باید مهمات را در جایگاه مهمات بگذارید.") }
-- 1.0.7 (user reports 25 Nov)
L.ALERTS[#L.ALERTS + 1] = { "You need to be closer to interact with that target.", fa("برای تعامل با این هدف باید نزدیک~تر بروید.") }
L.ALERTS[#L.ALERTS + 1] = { "You don't have a pet!", fa("حیوان خانگی ندارید!") }
L.ALERTS[#L.ALERTS + 1] = { "Thank you for your report!", fa("از گزارش شما سپاسگزاریم!") }
-- 1.2.4 (report 1.2.2.601)
L.ALERTS[#L.ALERTS + 1] = { "A more powerful spell is already active", fa("یک اسپل قوی~تر از قبل فعال است") }
L.ALERTS[#L.ALERTS + 1] = { "Trade complete.", fa("معامله انجام شد.") }
L.ALERTS[#L.ALERTS + 1] = { "Trade canceled.", fa("معامله لغو شد.") }
-- 1.2.4 (user reports 28 and 29 Nov)
L.ALERTS[#L.ALERTS + 1] = { "That item is still being rolled for.", fa("هنوز برای این آیتم رول انجام می~شود.") }
L.ALERTS[#L.ALERTS + 1] = { "You don't meet the requirements to loot that item", fa("شرایط لازم برای برداشتن این آیتم را ندارید") }
L.ALERTS[#L.ALERTS + 1] = { "Item is gone", fa("آیتم دیگر وجود ندارد") }
L.ALERTS[#L.ALERTS + 1] = { "Can't cast while trading", fa("هنگام معامله نمی~توانید اسپل بزنید") }
L.ALERTS[#L.ALERTS + 1] = { "Can't do that while polymorphed", fa("تا وقتی تغییر شکل یافته~اید نمی~توانید این کار را بکنید") }
L.ALERTS[#L.ALERTS + 1] = { "Story of Thaurissan (Complete)", fa("داستان تاوریسان (کامل)") }
-- 1.2.3 (report 1.2.2.571)
L.ALERTS[#L.ALERTS + 1] = { "No room for more features at this camp.", fa("جا برای امکانات بیشتر در این اردوگاه نیست.") }
L.ALERTS[#L.ALERTS + 1] = { "Someone is already looting that corpse.", fa("شخص دیگری در حال غارت آن لاشه است.") }
L.ALERTS[#L.ALERTS + 1] = { "To use this mount in the current area you must be above water.", fa("برای استفاده از این مرکب در این منطقه باید بالای آب باشید.") }
L.ALERTS[#L.ALERTS + 1] = { "That item is not a valid target.", fa("این آیتم هدف معتبری نیست.") }

-- 1.0.6 (the owner's screenshots): fixed lines under the world map that are no zone
-- names: the map description ("Fishing: 1") and the tags of the quest list ("(Dungeon)").
-- { Lua pattern of the English line, replacement } - read by Modules/Zones.lua fa().
L.MAP_LINES = {
    { "^Fishing: (%d+)$", fa("ماهیگیری: %1") },
    { "^Quests: (%d+)/(%d+)$", fa("کوئست~ها: %1/%2") },
    { "^(%(?)Dungeon(%)?)$", "%1" .. fa("دانجن") .. "%2" },
    { "^(%(?)Raid(%)?)$", "%1" .. fa("ریید") .. "%2" },
    { "^(%(?)Elite(%)?)$", "%1" .. fa("نخبه") .. "%2" },
    { "^(%(?)Group(%)?)$", "%1" .. fa("گروهی") .. "%2" },
    { "^(%(?)Complete(%)?)$", "%1" .. fa("تکمیل~شده") .. "%2" },
    { "^(%(?)Failed(%)?)$", "%1" .. fa("ناموفق") .. "%2" },
}
