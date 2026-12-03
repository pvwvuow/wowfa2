-- WoWFA Forever - 1.2.4 (the owner 3 Dec 2026): two pages of the settings panel.
--   dub  = the Persian dubbing (the poster the owner designed + one short line: soon, if people want it)
--   more = our other add-ons: name, two lines, screenshots, a box with the CurseForge link.
-- Plain information only. Blizzard's add-on policy (4: no advertising of goods or services, 5: no
-- donation requests in the game) is why: free add-ons of the same authors, shown on a page the player
-- opens by himself; no pop-up, no chat line, no icon, no words that ask for something.
-- The pictures are Media/promo/<name>.tga (job fetch_media): power-of-two textures, shown at the
-- size given here (w, h), so the real picture is not stretched.
-- In the Persian text ~ is a half-space (ZWNJ).

local L = WoWFAF_L
local ZWNJ = string.char(226, 128, 140)
local function fa(s)
    return (string.gsub(s, "~", ZWNJ))
end

L.sec_dub = fa("دوبلهٔ فارسی")
L.sec_more = fa("اد~آن~های دیگر ما")

L.PROMO = {
    dub = {
        title = fa("دوبلهٔ فارسی NPC~ها"),
        text = fa("به~زودی، در صورت استقبال شما."),
        -- img = "dub_poster", w = 300, h = 400, -- the poster, when its file is in Media/promo
    },
    more = {
        title = fa("اد~آن~های دیگر ما"),
        intro = fa("اد~آن~های رایگان دیگری که ساخته~ایم، فقط برای آشنایی. هر کدام جدا نصب می~شود و به WoWFA ربطی ندارد."),
        items = {
            {
                name = "Aurelia: Emote Wheel",
                text = fa("چرخ ایموت مینیمال با آیکن مخصوص هر کدام از ۲۵۸ ایموت. کلید را نگه دار، ماوس را به سمت ایموت ببر و رها کن. روی همهٔ نسخه~های بازی کار می~کند. دستور: /aur"),
                url = "https://www.curseforge.com/projects/1846425",
                imgs = { { "aur_wheel", 384, 216 } },
            },
            {
                name = "Bag Notebook",
                text = fa("یادداشت~ها و لیست وسایل کیف در یک پنجره. اگر چیزی از لیست کم باشد، دکمه قرمز می~شود و قبل از نیاز خبرت می~کند. یادآور برای یادداشت، چند لیست (مثل Raid و Fishing) و فرستادن لیست برای گروه. دستور: /bnote"),
                url = "https://www.curseforge.com/projects/1841884",
                imgs = { { "bn_list", 210, 270 }, { "bn_hover", 358, 200 } },
            },
        },
    },
}
