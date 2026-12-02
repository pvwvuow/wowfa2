-- WoWFA Forever - 1.2.4: the options window, second pass (the owner 2 Dec: "a few things are still
-- English"). The texts of his settings dump that had no row: key binding names of the game itself.
-- Left English on purpose: other addons' pages (Auctionator, Questie, Zygor, Details!), device names,
-- key names (F12, Spacebar), the spoken sample phrases, gamepad legends, graphics technique names.
-- In the Persian text ~ is a half-space (ZWNJ).

local L = WoWFAF_L
local ZWNJ = string.char(226, 128, 140)
local function fa(s)
    return (string.gsub(s, "~", ZWNJ))
end

L.OPTUI = L.OPTUI or {}

local ROWS = {
    { "Auto Attack/Auto Shot", "حملهٔ خودکار / شلیک خودکار" },
    { "Ranged Attack", "حمله از راه دور" },
    { "Auto-Run", "دویدن خودکار" },
    { "Camera Zoom In", "نزدیک کردن دوربین" },
    { "Camera Zoom Out", "دور کردن دوربین" },
    { "Center Camera", "وسط~چین کردن دوربین" },
    { "Next Action Page", "صفحهٔ بعدی Action Bar" },
    { "Previous Action Page", "صفحهٔ قبلی Action Bar" },
    { "Assist Target", "کمک به هدف" },
    { "Target Self", "انتخاب خودم به~عنوان هدف" },
    { "Target Pet", "انتخاب پت به~عنوان هدف" },
    { "Target Focus", "انتخاب Focus به~عنوان هدف" },
    { "Target Last Hostile", "هدف قبلیِ دشمن" },
    { "Target Left Group Member", "انتخاب هم~گروهیِ سمت چپ" },
    { "Target Right Group Member", "انتخاب هم~گروهیِ سمت راست" },
    { "Target Above Group Member", "انتخاب هم~گروهیِ بالایی" },
    { "Target Below Group Member", "انتخاب هم~گروهیِ پایینی" },
    { "Mark Target", "علامت~گذاری هدف" },
    { "Open Bags", "باز کردن کیف~ها" },
    { "Developer Settings", "تنظیمات توسعه~دهنده" },
}

for _, r in ipairs(ROWS) do
    L.OPTUI[#L.OPTUI + 1] = { r[1], fa(r[2]) }
end
