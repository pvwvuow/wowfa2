## task 0900-grep-sys2 (script)

**GREEN**


### Sys2

- ok: Sys2: 0 hits

### %%d

addon/WoWFA/Modules/Alerts.lua:30
```
   27         if type(en) == "string" and en ~= "" then
   28             -- 1.2.5: a positional token (%1$s, %2$d) is the same value as a plain one
   29         if type(en) == "string" then
   30             en = (string.gsub(en, "%%%d+%$([sd])", "%%%1"))
   31         end
   32         if string.find(en, "%%[sd]") then
   33                 local p = string.gsub(en, "%%[s]", "\1")
```
addon/WoWFA/Modules/Alerts.lua:34
```
   31         end
   32         if string.find(en, "%%[sd]") then
   33                 local p = string.gsub(en, "%%[s]", "\1")
   34                 p = string.gsub(p, "%%d", "\2")
   35                 p = string.gsub(p, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
   36                 p = string.gsub(p, "\1", "(.+)")
   37                 p = string.gsub(p, "\2", "(%%d+)")
```
addon/WoWFA/Modules/Alerts.lua:37
```
   34                 p = string.gsub(p, "%%d", "\2")
   35                 p = string.gsub(p, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
   36                 p = string.gsub(p, "\1", "(.+)")
   37                 p = string.gsub(p, "\2", "(%%d+)")
   38                 pats[#pats + 1] = { "^" .. p .. "$", e[2] }
   39             else
   40                 map[en] = e[2]
```
addon/WoWFA/Modules/GameUI.lua:123
```
  120 end
  121 
  122 local function letters(s)
  123     local lit = string.gsub(s, "%%%d?%$?[sd]", "")
  124     lit = string.gsub(lit, "[%s%p%d]", "")
  125     return #lit
  126 end
```
addon/WoWFA/Modules/GameUI.lua:155
```
  152             and not string.find(en, "|", 1, true) then
  153             if string.find(en, "%", 1, true) then
  154                 local n = 0
  155                 local p = string.gsub(en, "%%%d?%$?([sd])", function(k)
  156                     n = n + 1
  157                     return k == "d" and "\2" or "\1"
  158                 end)
```
addon/WoWFA/Modules/GameUI.lua:163
```
  160                 if n > 0 and not string.find(p, "%", 1, true) and letters(en) >= 3 then
  161                     p = string.gsub(p, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
  162                     p = string.gsub(p, "\1", "(.-)")
  163                     p = string.gsub(p, "\2", "(%%d+)")
  164                     pats[#pats + 1] = { "^" .. p .. "$", fa }
  165                 end
  166             elseif type(scope) == "string" then
```
addon/WoWFA/Modules/Sysmsg.lua:76
```
   73             else
   74                 p = string.gsub(p, '([%^%$%(%)%%%.%[%]%*%+%-%?])', '%%%1')
   75                 p = string.gsub(p, '\1', '(.-)')
   76                 p = string.gsub(p, '\2', '(%%d+)')
   77                 rules[#rules + 1] = { '^' .. p .. '$', e[2], category(e[1]), (string.match(en, '^([^%%]*)')) or '' }
   78             end
   79         end
```
addon/WoWFA/Modules/Tracker.lua:89
```
   86 local MAGIC = "()%.[]%+-*?^$"
   87 local function pattern_of(fmt)
   88     -- walk the GlobalString format: %s -> (.-), %d -> (%d+), every other
   89     -- literal character escaped (escaping FIRST would break the %%s/%%d
   90     -- placeholders themselves)
   91     local out, i = {}, 1
   92     while i <= #fmt do
```
- ok: %%d: 8 hits

### %%s

addon/WoWFA/Modules/Dialog.lua:330
```
  327     if fa then
  328         if string.find(msg, "%s", 1, true) then
  329             -- 1.2.4: "%s" is the NPC name the game puts in; the data keeps it as $N (a Latin %s would fail the lint)
  330             fa = string.gsub(fa, "%$[Nn]", "%%s")
  331         end
  332         local shaped = line_fa(fa, cf, sender)
  333         if shaped then
```
addon/WoWFA/Modules/Sysmsg.lua:182
```
  179     local k = msg
  180     k = string.gsub(k, '|c%x%x%x%x%x%x%x%x', '')
  181     k = string.gsub(k, '|r', '')
  182     k = string.gsub(k, '|H.-|h%b[]|h', '%%s')
  183     k = string.gsub(k, '|T.-|t', '')
  184     k = string.gsub(k, '^%s+', '')
  185     k = string.gsub(k, '%s+$', '')
```
addon/WoWFA/Modules/Tracker.lua:89
```
   86 local MAGIC = "()%.[]%+-*?^$"
   87 local function pattern_of(fmt)
   88     -- walk the GlobalString format: %s -> (.-), %d -> (%d+), every other
   89     -- literal character escaped (escaping FIRST would break the %%s/%%d
   90     -- placeholders themselves)
   91     local out, i = {}, 1
   92     while i <= #fmt do
```
- ok: %%s: 3 hits
