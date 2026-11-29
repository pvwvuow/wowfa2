## task 0624-users-29nov (script)

**GREEN**


### step 1: add_names


### Names

- ok: npc: iron kingsguard -> نگهبان سلطنتی آهنین

### Templates

- ok: 1 entries added
- ok: ledger: {'npc': 1, 'spell': 4, 'buff': 8, 'sys': 16, 'dlg': 18}

### step 2: add_translations


### Input

- ok: 4 names and 31 descriptions given, 35 entries ready, 0 problems

### Result

- ok: added: {'tree': 0, 'spell': 4, 'tpl': 30}; already identical: {'tree': 0, 'spell': 0, 'tpl': 0}
- ok: conflict: 0
- ok: gate_reject: 0
- ok: pair_reject: 0
- ok: number mismatch: 1
  - Your damaging abilities have their Mana cost reduced by 10% and deal 10% more da

### step 3: patch_src


### ops

- ok: #1 addon/WoWFA/Modules/Harvest.lua: 1 replaced
- ok: #2 addon/WoWFA/Diag.lua: 1 replaced
- ok: #3 addon/WoWFA/Locale_Opt.lua: 1 replaced
- ok: #4 addon/WoWFA/Locale_Sys2.lua: 1 replaced
- ok: 4 files written: addon/WoWFA/Diag.lua, addon/WoWFA/Locale_Opt.lua, addon/WoWFA/Locale_Sys2.lua, addon/WoWFA/Modules/Harvest.lua

### step 4: lua_check


### luac -p

- ok: addon/WoWFA/Modules/Harvest.lua: syntax ok
- ok: addon/WoWFA/Diag.lua: syntax ok
- ok: addon/WoWFA/Locale_Opt.lua: syntax ok
- ok: addon/WoWFA/Locale_Sys2.lua: syntax ok
