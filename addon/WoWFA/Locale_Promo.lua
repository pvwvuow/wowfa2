-- WoWFA Forever - 1.2.4 (the owner 3 Dec 2026): two pages of the settings panel.
--   dub  = the Persian dubbing: the poster of the site (hero of dub.html) + a big title + a few plain lines
--   more = our other add-ons: name, a relaxed description, screenshots, a box with the CurseForge link.
-- Plain information only. Blizzard's add-on policy (4: no advertising of goods or services, 5: no
-- donation requests in the game) is why: free add-ons of the same authors, shown on a page the player
-- opens by himself; no pop-up, no chat line, no icon, no words that ask for something.
-- The pictures are Media/promo/<name>.tga (jobs fetch_media / fetch_image): power-of-two textures, shown at
-- the size given here (w, h), so the real picture is not stretched.
-- In the Persian text ~ is a half-space (ZWNJ).

local L = WoWFAF_L
local ZWNJ = string.char(226, 128, 140)
local function fa(s)
    return (string.gsub(s, "~", ZWNJ))
end

L.sec_dub = fa("دوبلهٔ فارسی")
L.sec_more = fa("اد~آن~های دیگر ما")
-- the distinct button under the About button in the side menu (not inside the About page)
L.sec_polestar = fa("Polestar فارسی")

L.sec_settings = fa("تنظیمات")
L.sec_sizes = fa("فونت و اندازه~ها")
L.sec_colors = fa("رنگ و حاشیه")
L.sec_share = fa("اشتراک~گذاری")

L.PROMO = {
    dub = {
        img = "dub_poster", w = 440, h = 176,
        big = fa("دوبلهٔ فارسی وارکرفت"),
        soon = fa("به~زودی؛ اگر استقبال کنید، زودتر می~رسد"),
        lines = {
            fa("NPCها داخل خود بازی با صدای فارسی حرف می~زنند؛ هر نژاد با لحن و شخصیت خودش."),
            fa("خطی که هنوز دوبله نشده، همان صدای انگلیسی بازی را دارد؛ هیچ NPCی ساکت نمی~ماند."),
            fa("نمونهٔ صدا را همین حالا در سایت بشنو:"),
        },
        url = "https://wowfarsi.ir/dub.html",
        small = fa("افزونهٔ جداگانه است و فایل بازی را عوض نمی~کند. هر وقت خواستی خاموشش می~کنی."),
    },
    more = {
        title = fa("اد~آن~های دیگر ما"),
        intro = fa("اد~آن~های رایگانِ دیگر که خودمان ساخته~ایم. فقط برای آشنایی گذاشتیمشان اینجا."),
        items = {
            {
                name = "Aurelia: Emote Wheel",
                text = fa("یک چرخِ ایموتِ ساده و خوشگل. کلید را (پیش~فرض: Alt+G) نگه می~داری، ماوس را سمت ایموتی که می~خواهی می~بری و ول می~کنی؛ تمام! برای هر کدام از ۲۵۸ تا ایموت یک آیکن جدا دارد، پس لازم نیست اسمشان را یادت باشد. روی همهٔ نسخه~های بازی کار می~کند. تنظیماتش: /aur"),
                url = "https://www.curseforge.com/projects/1846425",
                imgs = { { "aur_wheel", 360, 240 } },
            },
            {
                name = "Bag Notebook",
                text = fa("یک دفترچه و یک لیستِ چکِ کیف. می~نویسی چه چیزهایی همیشه باید توی کیفت باشد (مثلاً Potion، تیر، غذا)؛ اگر چیزی کم باشد دکمه قرمز می~شود و قبل از اینکه لازمش شوی خبرت می~کند. یادداشت و یادآور هم دارد و می~توانی لیستت را برای هم~گروهی~هایت بفرستی. بازش کردن: /bnote"),
                url = "https://www.curseforge.com/projects/1841884",
                imgs = { { "bn_list", 210, 270 }, { "bn_hover", 358, 200 } },
            },
        },
    },
}

-- Polestar Farsi built into WoWFA (1.2.2.1193): its own panel page,
-- one switch, and the one-time notice. ~ is a half-space (ZWNJ).
L.polestar_on = fa("Polestar فارسی باشد")
L.polestar_on_d = fa("روشن: راهنمایی~های Polestar فارسی. خاموش: انگلیسی. همان لحظه اعمال می~شود")
L.polestar_what = fa("فارسی~ساز Polestar از این نسخه داخل خود WoWFA است و دیگر اد~آن جدا نمی~خواهد. مسیرها و قدم~به~قدم راهنمایی، پنجره و فلش راهنما، حرفه~ها و دانجن~ها فارسی می~شوند. اسم NPC، منطقه، کوئست و اسپل از تنظیمات همین WoWFA پیروی می~کند و اسم آیتم~ها همیشه انگلیسی می~ماند. دکمهٔ کوچک «فا» زیر پنجرهٔ راهنما هم سر جایش است.")
L.polestar_need = fa("خود Polestar نصب یا فعال نیست. هر وقت نصبش کردی، فارسی~اش همین~جا آماده است و لازم نیست چیزی دانلود کنی.")
L.polestar_standalone = fa("نسخهٔ جداگانۀ Polestar Farsi هم نصب و فعال است، پس همان کار می~کند و نسخۀ داخل WoWFA خاموش می~ماند تا متن دو بار شکل نگیرد. اگر نسخهٔ جدا را غیرفعال یا حذف کنی، از ورود بعدی نسخۀ داخل WoWFA خودش ادامه می~دهد و تنظیماتت هم می~ماند.")
L.polestar_no_polestar = fa("Polestar نصب یا فعال نیست، پس چیزی برای فارسی کردن نیست.")
L.polestar_standalone_note = fa("نسخهٔ جداگانۀ Polestar Farsi فعال است؛ روشن و خاموش کردنش از دکمهٔ «فا» زیر پنجرهٔ راهنماست.")
L.polestar_combat = fa("وسط نبرد نمی~شود زبان Polestar را عوض کرد؛ بعد از نبرد دوباره بزن.")
-- English chat twins for the three lines above (Persian goes to the toast)
L.en = L.en or {}
L.en.polestar_no_polestar = "WoWFA: Polestar is not installed or not enabled, so there is nothing to translate."
L.en.polestar_standalone = "WoWFA: the standalone Polestar Farsi addon is active, use its fa button under the guide window to switch language."
L.en.polestar_combat = "WoWFA: Polestar language can not change in combat, try again after the fight."
L.polestar_notice_title = fa("Polestar فارسی آمد")
L.polestar_notice = fa("از این نسخه، فارسی~ساز Polestar داخل خود WoWFA است و دیگر اد~آن جدا نمی~خواهد. روشن و خاموش کردنش از تنظیمات WoWFA، بخش «Polestar فارسی» است؛ دکمهٔ «فا» زیر پنجرهٔ راهنما هم کار می~کند.")
L.polestar_notice_nopolestar = fa("از این نسخه، فارسی~ساز Polestar داخل خود WoWFA است و دیگر اد~آن جدا نمی~خواهد. خود Polestar را که نصب کنی، فارسی~اش آماده است؛ روشن و خاموش کردنش از تنظیمات WoWFA، بخش «Polestar فارسی» است.")
L.polestar_notice_ok = fa("فهمیدم")

L.polestar_h_names = fa("اسم~ها و متن~ها در Polestar")
L.polestar_zone = fa("اسم مناطق")
L.polestar_zone_d = fa("منطقه و ناحیه و زیرناحیه و دانجن و مسیر پرواز در Polestar")
L.polestar_zonemap = fa("نقشهٔ بزرگ")
L.polestar_zonemap_d = fa("فقط برچسب نقشهٔ بزرگ WoWFA")
L.polestar_spelltitle = fa("عنوان اسپل")
L.polestar_questnames = fa("اسم کوئست~ها")
L.polestar_questtext = fa("متن و هدف کوئست~ها")
L.polestar_questtext_d = fa("خلاصهٔ هدف~ها در Polestar فارسی باشد")
L.polestar_objects = fa("اسم آبجکت~ها")
L.polestar_spells = fa("اسم اسپل~ها")
L.polestar_classes = fa("اسم کلاس~ها")
L.polestar_terms = fa("اصطلاح و مهارت")
L.polestar_terms_d = fa("اصطلاح~های بازی و اسم مهارت~ها و حرفه~ها")
L.polestar_two = { fa("فارسی"), fa("انگلیسی") }
