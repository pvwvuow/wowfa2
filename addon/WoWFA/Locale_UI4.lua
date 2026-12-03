-- WoWFA Forever - 1.2.4: the owner's status line of 3 Dec (1.2.2.763, misses=21): the character statistics
-- rows that were still English, the faction standing line and the transfer line of the chat.
-- Same format as Locale_UI3.lua: { English, Persian, window }. ~ is a half-space.
-- The battleground names stay English inside the Persian sentence (the data has no row for them).

local L = WoWFAF_L

local function fa(s)
    return (string.gsub(s, "~", "\226\128\140"))
end

local ROWS = {
    { "Alterac Valley battles", "نبردهای Alterac Valley", "CharacterFrame" },
    { "Alterac Valley victories", "پیروزی~های Alterac Valley", "CharacterFrame" },
    { "Arathi Basin battles", "نبردهای Arathi Basin", "CharacterFrame" },
    { "Arathi Basin victories", "پیروزی~های Arathi Basin", "CharacterFrame" },
    { "Warsong Gulch battles", "نبردهای Warsong Gulch", "CharacterFrame" },
    { "Warsong Gulch victories", "پیروزی~های Warsong Gulch", "CharacterFrame" },
    { "Battlegrounds played", "Battleground~های بازی~شده", "CharacterFrame" },
    { "Battlegrounds won", "Battleground~های برده~شده", "CharacterFrame" },
    { "Epic items looted", "آیتم~های Epic که Loot شده", "CharacterFrame" },
    { "Legendary items acquired", "آیتم~های Legendary به~دست~آمده", "CharacterFrame" },
    { "Extra bank slots purchased", "خانه~های اضافهٔ بانک که خریده~ای", "CharacterFrame" },
    { "Gear", "تجهیزات", "CharacterFrame" },
    { "Gold spent on talent tree respecs", "طلای خرج~شده برای بازتخصیص استعدادها", "CharacterFrame" },
    { "Mounts owned", "مانت~های در اختیار", "CharacterFrame" },
    { "Vanity pets owned", "پت~های تزئینی در اختیار", "CharacterFrame" },
    { "Total deaths from opposite faction", "کل مرگ~ها به دست فکشن مقابل", "CharacterFrame" },
    { "Total deaths from other players", "کل مرگ~ها به دست بازیکن~های دیگر", "CharacterFrame" },
}

L.GAMEUI = L.GAMEUI or {}
for _, e in ipairs(ROWS) do
    L.GAMEUI[#L.GAMEUI + 1] = { e[1], fa(e[2]), e[3] }
end

-- lines only the server sends: the row is named by its English text, {1} {2} are the values in order
L.SYSMSG = L.SYSMSG or {}
L.SYSMSG[#L.SYSMSG + 1] = { "Transfer Aborted: instance not found", fa("انتقال لغو شد: Instance پیدا نشد.") }
L.SYSMSG[#L.SYSMSG + 1] = { "You are now %s with %s.", fa("جایگاه شما نزد {2} حالا {1} است.") }
