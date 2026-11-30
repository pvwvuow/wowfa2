## task 0672-grep-cost-lines (script)

**GREEN**


### Instant

addon/WoWFA/Modules/Spells.lua:572
```
  569     return (not ok) or r
  570 end
  571 
  572 -- 1.2.3: a tooltip with no spell data whose SECOND line is a spell header ("3 sec cast", "Instant")
  573 local function spell_head(tt)
  574     local tname = tt.GetName and tt:GetName()
  575     local fs = tname and _G[tname .. "TextLeft2"]
```
tests/lua/wow_mock.lua:304
```
  301 function GetItemInfo(id) return MOCK.itemNames[id] end
  302 C_Item = C_Item or {}
  303 -- the real client answers this from its own item table (no cache); the mock knows only MOCK.itemNames
  304 function C_Item.GetItemInfoInstant(id) if MOCK.itemNames[id] then return id end end
  305 function GetBuildInfo() return MOCK.version or "1.60.1", MOCK.build, "Nov 4 2026", 16001 end
  306 function GetAddOnMetadata(_, f) if f == "Version" then return "0.5.0" end end
  307 function UnitName(u) if u == "player" then return MOCK.playerName or "Tester" end; return MOCK.unitName end
```
- ok: Instant: 2 hits

### Rank 

addon/WoWFA/Modules/Walk.lua:8
```
    5 -- use:
    6 --   quest log / tracker: "[38] Panther Mastery" -> the Persian title (the level tag stays),
    7 --                        "0/8 Skeletal Warrior slain" -> the Persian objective line
    8 --   spellbook:           the spell names, "Rank 3", the tree titles
    9 -- Text we do not know is left alone and never logged as a miss. Our own output is
   10 -- remembered, so a re-scan never reads it back as English.
   11 
```
tests/run.lua:1040
```
 1037     check("recipe: a profession recipe name", F.IsRecipeTip("Leatherworking: Embossed Leather Vest") == true)
 1038     check("recipe: first aid too", F.IsRecipeTip("First Aid: Linen Bandage") == true)
 1039     check("recipe: a plain spell is no recipe", F.IsRecipeTip("Fireball") == false and F.IsRecipeTip("Leatherworking") == false)
 1040     check("recipe: a colon spell that is no profession", F.IsRecipeTip("Aspect of the Hawk: Rank 2") == false)
 1041     check("item line: reagents", F.IsItemLine("Reagents: |nLight Leather (8), Coarse Thread (4)") == true)
 1042     check("item line: equip / use / appearance", F.IsItemLine("Equip: Improves your chance to get a critical strike by 1.0%.")
 1043         and F.IsItemLine("Use: Permanently increase the Stamina value by 2") and F.IsItemLine("You haven't collected this appearance"))
```
- ok: Rank : 2 hits

###  Mana

addon/WoWFA/Locale_UI.lua:57
```
   54     -- the character window
   55     { "Character", "کاراکتر" }, { "Character Info", "اطلاعات کاراکتر" }, { "Pet", "حیوان خانگی" }, { "Pets", "حیوان خانگی~ها" },
   56     { "Reputation", "اعتبار" }, { "Skills", "مهارت~ها" }, { "Honor", "افتخار" }, { "Currency", "ارزها" },
   57     { "Titles", "عنوان~ها" }, { "Title", "عنوان" }, { "Equipment Manager", "مدیریت تجهیزات" },
   58     { "Equipment Sets", "مجموعه~های تجهیزات" }, { "Attributes", "ویژگی~ها" }, { "Stats", "آمار" },
   59     { "Character Stats", "آمار کاراکتر" }, { "Base Stats", "آمار پایه" }, { "Melee", "نبرد نزدیک" },
   60     { "Ranged", "دوربرد" }, { "Spell", "اسپل" }, { "Spells", "اسپل~ها" }, { "Defense", "دفاع" },
```
addon/WoWFA/Modules/Spells.lua:335
```
  332             end
  333         end
  334     end
  335     -- rc4: a line 1 that starts with a digit is a cost row ("107 Mana"), never a name
  336     if faName == nil and not string.find(name, "^%d") and not has_fa(name) and not recipe(name) then
  337         F:Miss("spell", T.NameKey(name), name) -- rc3 update watch (Core F:Miss)
  338     end
```
- ok:  Mana: 2 hits

### %d Mana

- ok: %d Mana: 0 hits

### cost_fa

- ok: cost_fa: 0 hits

### L.COST

- ok: L.COST: 0 hits
