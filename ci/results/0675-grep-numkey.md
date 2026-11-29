## task 0675-grep-numkey (script)

**GREEN**


### function T.NumKey

addon/WoWFA/Text.lua:1273
```
 1245         end
 1246         if #parts > 0 then
 1247             return parts
 1248         end
 1249     end
 1250     local name = tt:GetName()
 1251     if not name then
 1252         return parts
 1253     end
 1254     for i = 1, tt:NumLines() do
 1255         for _, side in ipairs({ "Left", "Right" }) do
 1256             local fs = _G[name .. "Text" .. side .. i]
 1257             local t = fs and fs:GetText()
 1258             if F.Usable(t) and t ~= "" then
 1259                 parts[#parts + 1] = t
 1260             end
 1261         end
 1262     end
 1263     return parts
 1264 end
 1265 
 1266 -- numbers in order + text with every number replaced by "#"
 1267 -- (same rule as the exporter: 12, 1.5 -> #; "5." at a sentence end keeps the dot)
 1268 -- lane-b14: live lines can carry colour escapes (|cffRRGGBB ... |r) and Unicode
 1269 -- spaces the exported EN key never has (norm_tpl strips/collapses them before
 1270 -- numbering on the Python side). Both sides must key byte-identically, so
 1271 -- NumKey normalises the same things FIRST - the |cff hex digits would else be
 1272 -- keyed as numbers. Locked by tests/forever/numkey_fixture.py (both sides in CI).
 1273 function T.NumKey(s)
 1274     s = string.gsub(s, "|c%x%x%x%x%x%x%x%x", "")   -- |cffRRGGBB / |cAARRGGBB
 1275     s = string.gsub(s, "|r", "")                   -- colour reset
 1276     s = string.gsub(s, "|T.-|t", "")               -- texture/icon escapes (icon sizes)
 1277     s = string.gsub(s, "|H.-|h", "")               -- hyperlink escapes (item ids)
 1278     s = string.gsub(s, "|h", "")                   -- hyperlink text marker
 1279     s = string.gsub(s, "\194\160", " ")            -- U+00A0 NBSP
 1280     s = string.gsub(s, "\225\154\128", " ")        -- U+1680 Ogham space mark
 1281     s = string.gsub(s, "\226\128[\128-\138]", " ") -- U+2000..U+200A en/em spaces
 1282     s = string.gsub(s, "\226\128[\168-\169]", " ") -- U+2028/2029 line/para sep
 1283     s = string.gsub(s, "\226\128\175", " ")        -- U+202F narrow NBSP
 1284     s = string.gsub(s, "\226\129\159", " ")        -- U+205F medium math space
 1285     s = string.gsub(s, "\227\128\128", " ")        -- U+3000 ideographic space
 1286     -- Brain 80 part B: thousands separators - the modern client prints
 1287     -- "1,308 Armor", the export EN keys never carry one, so the live key must
 1288     -- drop every digit-commas group first ("1,308" -> "1308", loops for
 1289     -- "1,308,000"); two-digit groups ("12,34") are left alone
 1290     while string.find(s, "%d,%d%d%d") do
 1291         s = string.gsub(s, "(%d),(%d%d%d)", "%1%2")
 1292     end
 1293     local nums, out, pos = {}, {}, 1
 1294     while true do
 1295         local a, b = string.find(s, "%d+", pos)
 1296         if not a then
 1297             out[#out + 1] = string.sub(s, pos)
 1298             break
 1299         end
 1300         if string.sub(s, b + 1, b + 1) == "." and string.find(string.sub(s, b + 2, b + 2), "%d") then
 1301             local _, b2 = string.find(s, "%d+", b + 2)
```
- ok: function T.NumKey: 1 hits

### function T.Fill

addon/WoWFA/Text.lua:1472
```
 1444     return v / 100
 1445 end
 1446 
 1447 local function clamp_size(v)
 1448     if v < 8 then
 1449         v = 8
 1450     elseif v > 36 then
 1451         v = 36
 1452     end
 1453     return math.floor(v * 2 + 0.5) / 2
 1454 end
 1455 
 1456 function F.SizeOf(role)
 1457     if role == 'own' or role == 'spell' then
 1458         return clamp_size(T.Size())
 1459     end
 1460     return clamp_size((F.SIZE_BASE[role] or F.SIZE_BASE.title) * F.SizePct('szList', 100, 70, 200))
 1461 end
 1462 
 1463 -- older callers: a role name, or a base size scaled by the list slider only
 1464 function F.ListSize(base)
 1465     if type(base) == 'string' then
 1466         return F.SizeOf(base)
 1467     end
 1468     return clamp_size((tonumber(base) or 12) * F.SizePct('szList', 100, 70, 200))
 1469 end
 1470 
 1471 -- Persian template {0} {1} ... filled with live numbers
 1472 function T.Fill(fa, nums, force)
 1473     return (string.gsub(fa, "{(%d+)}", function(i)
 1474         local v = nums[tonumber(i) + 1]
 1475         if v then
 1476             return T.Digits(v, force)
 1477         end
 1478         return "{" .. i .. "}"
 1479     end))
 1480 end
 1481 
 1482 -- 1.1.0: the outline switch re-renders everything we wrote
 1483 F:Listen("options", function(key)
 1484     if key == "fontOutline" then
 1485         if T.RefreshAll then
 1486             T.RefreshAll()
 1487         end
 1488         F:Fire("names")
 1489         F:Fire("disp")
 1490     end
 1491 end)
 1492 
```
- ok: function T.Fill: 1 hits

### function T.NameKey

addon/WoWFA/Text.lua:471
```
  443     s = string.gsub(s, RLM, "")
  444     s = string.gsub(s, LRM, "")
  445     s = string.gsub(s, "\r", "")
  446     return s
  447 end
  448 
  449 -- lane-28 §A3: the shared lookup normalisation for every name table (export
  450 -- and live side, fixture-locked by tests/forever/namekey_fixture.py):
  451 -- curly quotes folded to "'", lower case, ONE leading "The " stripped, spaces
  452 -- collapsed, trimmed. The exporter keys its name tables with the Python twin
  453 -- name_key(), so "The Barrens" and "The  Barrens" resolve to the same row.
  454 local NK = { memo = {}, n = 0 }
  455 function NK.raw(s)
  456     s = tostring(s or "")
  457     s = string.gsub(s, "\226\128\152", "'") -- U+2018 left single quote
  458     s = string.gsub(s, "\226\128\153", "'") -- U+2019 right single quote
  459     s = string.gsub(s, "\226\128\156", "'") -- U+201C left double quote
  460     s = string.gsub(s, "\226\128\157", "'") -- U+201D right double quote
  461     s = string.lower(s)
  462     s = string.gsub(s, "^%s*the%s+", "")
  463     s = string.gsub(s, "%s+", " ")
  464     s = string.gsub(s, "^ ", "")
  465     s = string.gsub(s, " $", "")
  466     return s
  467 end
  468 
  469 -- 1.2.4 (the owner 28 Nov: heavy in crowds): the key of a name is worked out once (nine string passes), nameplates ask for it all the time
  470 local issv = issecretvalue
  471 function T.NameKey(s)
  472     if type(s) == "string" and not (issv and issv(s)) then
  473         local v = NK.memo[s]
  474         if v then
  475             return v
  476         end
  477         v = NK.raw(s)
  478         if NK.n >= 3000 then
  479             NK.memo, NK.n = {}, 0
  480         end
  481         NK.memo[s] = v
  482         NK.n = NK.n + 1
  483         return v
  484     end
  485     return NK.raw(s)
  486 end
  487 
  488 -- full pipeline for data text (owner = the line's owning TEXT switch, 72-A)
  489 function T.Prepare(s, owner)
  490     return T.Clean(T.Tokens(T.Markers(s or "", owner)))
  491 end
  492 
  493 function T.ShapeLine(s, mode)
  494     mode = mode or T.Mode()
  495     if mode == 2 then
  496         return s
  497     elseif mode == 3 then
  498         return Shape.line(s)
  499     end
```
- ok: function T.NameKey: 1 hits
