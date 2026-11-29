## task 0683-grep-marker-expand (script)

**GREEN**


### termMode

- ok: termMode: 0 hits

### M.bidi

addon/WoWFA/Shape.lua:262
```
  256     return "N"
  257 end
  258 
  259 -- cols (optional) = one colour id per codepoint. Without it the result is the
  260 -- visual string; with it the result is the list of visual characters and the
  261 -- list of their colour ids.
  262 function M.bidi(cps, cols)
  263     local runs = {}
  264     local cur, curc, kind = {}, {}, nil
  265     local function flush()
  266         if #cur > 0 then
  267             runs[#runs + 1] = { kind = kind, cps = cur, cols = curc }
  268         end
```
addon/WoWFA/Shape.lua:409
```
  403     return out, cols, hexes
  404 end
  405 
  406 -- shape + reorder one line (call after wrapping and after numbers are filled)
  407 function M.line(text)
  408     if not string.find(text, "|c%x%x%x%x%x%x%x%x") then
  409         return M.bidi((M.reshape(decode(text))))
  410     end
  411     local cps, cols, hexes = parse_colors(decode(text))
  412     local rcps, rcols = M.reshape(cps, cols)
  413     local out, outc = M.bidi(rcps, rcols)
  414     local res, cur = {}, 0
  415     for i, ch in ipairs(out) do
```
addon/WoWFA/Shape.lua:413
```
  407 function M.line(text)
  408     if not string.find(text, "|c%x%x%x%x%x%x%x%x") then
  409         return M.bidi((M.reshape(decode(text))))
  410     end
  411     local cps, cols, hexes = parse_colors(decode(text))
  412     local rcps, rcols = M.reshape(cps, cols)
  413     local out, outc = M.bidi(rcps, rcols)
  414     local res, cur = {}, 0
  415     for i, ch in ipairs(out) do
  416         local c = outc[i] or 0
  417         if c ~= cur then
  418             if cur ~= 0 then
  419                 res[#res + 1] = "|r"
```
- ok: M.bidi: 3 hits

### Shape.bidi

- ok: Shape.bidi: 0 hits

### WoWFA_Shape

addon/WoWFA/Shape.lua:434
```
  428     if cur ~= 0 then
  429         res[#res + 1] = "|r"
  430     end
  431     return table.concat(res)
  432 end
  433 
  434 WoWFA_Shape = M
  435 return M
  436 
```
addon/WoWFA/Text.lua:11
```
    5 --   1 the client runs its own bidi pass: we only reshape letters
    6 --   2 fully raw: the client shapes and orders
    7 --   3 manual: we wrap, reshape and reorder every line ourselves
    8 
    9 local F = WoWFAF
   10 local L = F.L
   11 local Shape = WoWFA_Shape
   12 local T = {}
   13 F.T = T
   14 
   15 local RLM = "\226\128\143"
   16 local LRM = "\226\128\142"
   17 local FA_DIGITS = { "\219\176", "\219\177", "\219\178", "\219\179", "\219\180", "\219\181", "\219\182", "\219\183", "\219\184", "\219\185" }
```
- ok: WoWFA_Shape: 2 hits
