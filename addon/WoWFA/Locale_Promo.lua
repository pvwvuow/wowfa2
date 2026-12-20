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
        intro = fa("سه تا اد~آنِ رایگانِ دیگر که خودمان ساخته~ایم. فقط برای آشنایی گذاشتیمشان اینجا؛ هر کدام جدا نصب می~شود."),
        items = {
            {
                name = "Polestar Farsi — پولستار فارسی",
                text = fa("اد~آنِ تازهٔ ما و رفیقِ WoWFA! راهنمایی~های لولینگِ Polestar را فارسی می~کند: مسیرها و قدم~به~قدمِ راهنمایی، پنجره و فلشِ راهنما، حرفه~ها، دانجن~ها و تنظیمات، همه فارسی و راست~به~چپ و تمیز. اسمِ NPC، منطقه، کوئست و اسپل دقیقاً از تنظیماتِ WoWFA پیروی می~کند؛ هر چه اینجا انتخاب کرده~ای، آنجا هم همان است و برعکس. چی هست و چی نیست: خودش راهنمایی نیست و جای Polestar را نمی~گیرد، فارسی~اش می~کند؛ پس خودِ Polestar پیش~نیازش است و بدون آن اصلاً لود نمی~شود. WoWFA اجباری نیست، ولی کنارش بهترین تجربه را داری. اسمِ آیتم~ها عمداً انگلیسی می~ماند تا توی بازی راحت پیدایشان کنی. دانلودش از CurseForge است؛ اگر از اپِ CurseForge بگیری، خودِ Polestar را هم خودکار نصب می~کند:"),
                url = "https://www.curseforge.com/wow/addons/polestar-farsi",
                imgs = {},
            },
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
