## task 0705-grep-layout (script)

**GREEN**


### Shape.line

addon/WoWFA/Text.lua:110
```
  103     return digits_outside_escapes(s)
  104 end
  105 
  106 -- rc9: colours per name family (zone / spell / NPC / class / item / term / object).
  107 -- F.db.col = { on = true, zn = "green", cls = "class", ... }; no entry = the default
  108 -- below, "off" = no colour, "class" (cls only) = the official class colour.
  109 -- Colour codes ride on every display mode: mode 3 carries them through its own
  110 -- reordering (Shape.line keeps one colour per character; T.Lines re-opens a span
  111 -- that a line break cut).
  112 T.COL_PALETTE = { "green", "blue", "gold", "orange", "red", "purple", "cyan", "pink", "white" }
  113 T.COL_HEX = { green = "4cd964", blue = "5ac8fa", gold = "ffd24a", orange = "ff9f43", red = "ff6b6b",
  114     purple = "c58cff", cyan = "3de3d0", pink = "ff8fc7", white = "ffffff" }
  115 -- rc16 (the owner: classes and terms are not coloured): every family has a default colour
  116 -- 1.1.0 (the owner 25 Nov): factions and groups (Forsaken, Scarlet Crusade, Syndicate...) are their
  117 -- own family "fac" with their own colour (they were NPC-coloured)
```
addon/WoWFA/Text.lua:498
```
  491 end
  492 
  493 function T.ShapeLine(s, mode)
  494     mode = mode or T.Mode()
  495     if mode == 2 then
  496         return s
  497     elseif mode == 3 then
  498         return Shape.line(s)
  499     end
  500     return Shape.shape_only(s)
  501 end
  502 
  503 -- Brain 59 (the owner's r7 debug report: "Text.lua:495: attempt to perform
  504 -- boolean test on a secret boolean value (execution tainted by 'WoWFA')"):
  505 -- on this client a tooltip font string can answer IsTruncated / GetNumLines
```
addon/WoWFA/Text.lua:713
```
  706     size = size or T.Size()
  707     text = T.Clean(text)
  708     local out = {}
  709     if mode == 3 then
  710         local wrapped = T.Wrap(text, width or 260, size, target)
  711         carry_colors(wrapped)
  712         for _, ln in ipairs(wrapped) do
  713             out[#out + 1] = (ln == "") and " " or Shape.line(ln)
  714         end
  715     else
  716         for para in string.gmatch(text .. "\n", "([^\n]*)\n") do
  717             out[#out + 1] = T.ShapeLine(para, mode)
  718         end
  719     end
  720     return out
```
- ok: Shape.line: 3 hits

### shape_only

addon/WoWFA/Shape.lua:5
```
    1 -- WoWFA Shape.lua - Arabic-script reshaper (+ optional manual bidi) for WoW font strings.
    2 -- WoW draws characters exactly as given, so Persian letters must be turned into
    3 -- their presentation forms (isolated / initial / medial / final) by us:
    4 --   1. map each Persian/Arabic letter to the right form according to joining
    5 --      context, with ZWNJ breaks and lam-alef ligatures  (M.shape_only),
    6 --   2. optionally reorder runs per line (M.line): RTL runs character-reversed,
    7 --      Latin/digit/number runs kept left-to-right. Only needed when the game
    8 --      client does NOT run its own bidi pass (see Core.lua modes).
    9 -- rc10: M.line also carries colour codes (|cffRRGGBB ... |r) through the
   10 -- reordering: every character keeps its colour while it is reshaped and moved,
   11 -- and the codes are written again around the final visual runs.
   12 -- Input is logical UTF-8 Persian text.
```
addon/WoWFA/Shape.lua:228
```
  221     for i = 1, #cps do
  222         out[i] = encode(cps[i])
  223     end
  224     return table.concat(out)
  225 end
  226 
  227 -- logical text -> logical text with presentation forms (no reordering)
  228 function M.shape_only(text)
  229     return to_string((M.reshape(decode(text))))
  230 end
  231 
  232 -- ------------------------------------------------------------------- bidi
  233 local MIRROR = { ["("] = ")", [")"] = "(", ["["] = "]", ["]"] = "[", ["{"] = "}", ["}"] = "{", ["<"] = ">", [">"] = "<" }
  234 
  235 local function classify(cps, idx)
```
addon/WoWFA/Text.lua:500
```
  493 function T.ShapeLine(s, mode)
  494     mode = mode or T.Mode()
  495     if mode == 2 then
  496         return s
  497     elseif mode == 3 then
  498         return Shape.line(s)
  499     end
  500     return Shape.shape_only(s)
  501 end
  502 
  503 -- Brain 59 (the owner's r7 debug report: "Text.lua:495: attempt to perform
  504 -- boolean test on a secret boolean value (execution tainted by 'WoWFA')"):
  505 -- on this client a tooltip font string can answer IsTruncated / GetNumLines
  506 -- with a SECRET value, and a boolean test or a comparison on it is an error.
  507 -- Every such read goes through here: pcall + the secret check; anything we
```
addon/WoWFA/Text.lua:592
```
  585 measure = CreateFrame("Frame", nil, UIParent)
  586 measure:SetSize(10, 10)
  587 measure:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -400, -400)
  588 measure = measure:CreateFontString(nil, "ARTWORK")
  589 measure:SetWordWrap(false)
  590 measure:SetAlpha(0)
  591 local function width_of(s, size, target)
  592     local shaped = Shape.shape_only(s)
  593     local key = target or "m"
  594     local b = wcache[key]
  595     if b and b.size == size then
  596         local hit = b.m[shaped]
  597         if hit then
  598             return hit
  599         end
```
- ok: shape_only: 4 hits

### layoutMode

- ok: layoutMode: 0 hits

### RLM

addon/WoWFA/Text.lua:15
```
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
   18 
   19 T.FAMILIES = { "npc", "zn", "it", "sp", "ob", "qs", "cls", "tm", "fac" }
   20 
   21 function T.Mode()
   22     local m = F.db and F.db.mode
```
addon/WoWFA/Text.lua:443
```
  436         return "\n"
  437     end)
  438     return s
  439 end
  440 
  441 function T.Clean(s)
  442     s = tostring(s or "")
  443     s = string.gsub(s, RLM, "")
  444     s = string.gsub(s, LRM, "")
  445     s = string.gsub(s, "\r", "")
  446     return s
  447 end
  448 
  449 -- lane-28 §A3: the shared lookup normalisation for every name table (export
  450 -- and live side, fixture-locked by tests/forever/namekey_fixture.py):
```
- ok: RLM: 2 hits

### u200F

- ok: u200F: 0 hits

### \226\128\143

addon/WoWFA/Text.lua:15
```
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
   18 
   19 T.FAMILIES = { "npc", "zn", "it", "sp", "ob", "qs", "cls", "tm", "fac" }
   20 
   21 function T.Mode()
   22     local m = F.db and F.db.mode
```
- ok: \226\128\143: 1 hits
