## task 0711-grep-tipwidth (script)

**GREEN**


### function T.TipSet

addon/WoWFA/Text.lua:1141
```
 1111     local w, size = 420, 14
 1112     if frame then
 1113         local okw, fw = pcall(frame.GetWidth, frame)
 1114         if okw and F.Usable(fw) and type(fw) == "number" and fw > 60 then
 1115             w = fw
 1116         end
 1117         local okf, _, fsz = pcall(frame.GetFont, frame)
 1118         if okf and F.Usable(fsz) and type(fsz) == "number" and fsz > 4 then
 1119             size = fsz
 1120         end
 1121     end
 1122     local avail = (w - 12) * 0.94
 1123     local pre = (tonumber(prefixLen) or 0) * size * 0.5
 1124     local one = T.Lines(text, math.max(80, avail - pre), size, mode)
 1125     if type(one) ~= "table" or #one <= 1 then
 1126         return (type(one) == "table" and one[1]) or T.ShapeLine(text, mode)
 1127     end
 1128     local lines = T.Lines(text, avail, size, mode)
 1129     return (pre > 0 and "\n" or "") .. table.concat(lines, "\n")
 1130 end
 1131 
 1132 -- inbox/27 (0.6.0): IN-PLACE tooltip replacement - rewrite an EXISTING tooltip
 1133 -- font string with Persian text instead of adding lines under it. The touched
 1134 -- font string keeps its live colour (never re-coloured) and its original
 1135 -- text / font object / font file+size+flags / justify are recorded ONCE and
 1136 -- restored by the shared OnTooltipCleared/OnHide restore above. Font-string
 1137 -- text only - no frame creation (the restore list is plain tables).
 1138 --   width = the wrap width for T.Lines (mode 3 pre-wraps, modes 1/2 shape per
 1139 --   paragraph); side "Left" strings justify RIGHT (Persian reads right-to-left,
 1140 --   same rule as the additive lines in style()).
 1141 function T.TipSet(tt, fs, text, width, side, fam)
 1142     hook_tooltip(tt)
 1143     tt.wfaFonts = tt.wfaFonts or {}
 1144     local seen = tt.wfaSeen
 1145     if not seen then
 1146         seen = {}
 1147         tt.wfaSeen = seen
 1148     end
 1149     if not seen[fs] then
 1150         seen[fs] = true
 1151         local font, size, flags = F.GameFontTriple(fs)
 1152         table.insert(tt.wfaFonts, {
 1153             fs = fs,
 1154             text = fs:GetText(),
 1155             font = font,
 1156             size = size,
 1157             flags = flags,
 1158             fobj = (fs.GetFontObject and fs:GetFontObject()) or nil,
 1159             justify = fs:GetJustifyH(),
 1160             spacing = fs.GetSpacing and fs:GetSpacing() or nil,
 1161         })
 1162     end
 1163     local size = T.Size()
 1164     fs:SetFont(F.FONT, size, F.Flags(fam))
 1165     -- inbox/29 C: the same line gap on the multi-line in-place strings
 1166     fs:SetSpacing(T.Spacing(size))
 1167     fs:SetWordWrap(true)
 1168     fs:SetNonSpaceWrap(false)
 1169     local wrap = (width or (size * 22)) * 0.94
 1170     if T.Mode() == 3 then
 1171         wrap = T.WrapMemoGet(text, wrap) -- Brain 63: start from the wrap that fitted last time
```
- ok: function T.TipSet: 1 hits

### function T.TipLine

addon/WoWFA/Text.lua:1057
```
 1027 T.TipExtraLayout = extra_layout
 1028 
 1029 local function extra_add(tt, text, color, size)
 1030     local x = tt.wfaX
 1031     if not x then
 1032         x = CreateFrame("Frame", nil, UIParent)
 1033         x:SetFrameStrata("TOOLTIP")
 1034         local bg = x:CreateTexture(nil, "BACKGROUND")
 1035         bg:SetAllPoints()
 1036         bg:SetColorTexture(0.02, 0.02, 0.04, 0.92)
 1037         x.lines = {}
 1038         x.n = 0
 1039         x:Hide()
 1040         tt.wfaX = x
 1041     end
 1042     x.n = x.n + 1
 1043     local fs = x.lines[x.n]
 1044     if not fs then
 1045         fs = x:CreateFontString(nil, "OVERLAY")
 1046         x.lines[x.n] = fs
 1047     end
 1048     fs:SetFont(F.FONT, size, F.Flags())
 1049     fs:SetSpacing(T.Spacing(size))
 1050     fs:SetJustifyH("RIGHT")
 1051     fs:SetTextColor(color[1], color[2], color[3])
 1052     fs:SetText(text)
 1053     fs:Show()
 1054     extra_layout(tt)
 1055 end
 1056 
 1057 function T.TipLine(tt, text, color, wrapWidth)
 1058     color = color or F.C.text
 1059     hook_tooltip(tt)
 1060     local mode = T.Mode()
 1061     local size = T.Size()
 1062     -- lane-b12: tooltips keep size*22 as the width, but with the same 94%
 1063     -- safety margin so the shaped lines never come out wider than the line
 1064     local wrap = (wrapWidth or (size * 22)) * 0.94
 1065     -- rc9: the same long line is never added twice to one tooltip content (the
 1066     -- owner saw talent descriptions twice in Persian); reset when the tooltip clears
 1067     local seen = tt.wfaAdded
 1068     if not seen then
 1069         seen = {}
 1070         tt.wfaAdded = seen
 1071     end
 1072     if #text >= 14 then
 1073         if seen[text] then
 1074             return
 1075         end
 1076         seen[text] = true
 1077     end
 1078     for _, ln in ipairs(T.Lines(text, wrap, size, mode)) do
 1079         if can_add(tt) then
 1080             tt:AddLine(ln, color[1], color[2], color[3], mode ~= 3)
 1081             style(tt, "Left")
 1082         else
 1083             extra_add(tt, ln, color, size)
 1084         end
 1085     end
 1086 end
 1087 
```
- ok: function T.TipLine: 1 hits

### SetMinimumWidth

- ok: SetMinimumWidth: 0 hits

### wfaX = 

addon/WoWFA/Text.lua:1040
```
 1010         fs:ClearAllPoints()
 1011         fs:SetWidth(w - 20)
 1012         fs:SetPoint("TOPLEFT", x, "TOPLEFT", 10, y)
 1013         y = y - ((tonumber(fs:GetStringHeight()) or 14) + 2)
 1014     end
 1015     local h = -y + 4
 1016     x:SetSize(w, h)
 1017     x:ClearAllPoints()
 1018     local bottom = tonumber(tt.GetBottom and tt:GetBottom())
 1019     if bottom and bottom < h + 4 then
 1020         x:SetPoint("BOTTOMLEFT", tt, "TOPLEFT", 0, -1) -- no room under it: above
 1021     else
 1022         x:SetPoint("TOPLEFT", tt, "BOTTOMLEFT", 0, 1)
 1023     end
 1024     pcall(x.SetScale, x, tonumber(tt.GetScale and tt:GetScale()) or 1)
 1025     x:Show()
 1026 end
 1027 T.TipExtraLayout = extra_layout
 1028 
 1029 local function extra_add(tt, text, color, size)
 1030     local x = tt.wfaX
 1031     if not x then
 1032         x = CreateFrame("Frame", nil, UIParent)
 1033         x:SetFrameStrata("TOOLTIP")
 1034         local bg = x:CreateTexture(nil, "BACKGROUND")
 1035         bg:SetAllPoints()
 1036         bg:SetColorTexture(0.02, 0.02, 0.04, 0.92)
 1037         x.lines = {}
 1038         x.n = 0
 1039         x:Hide()
 1040         tt.wfaX = x
 1041     end
 1042     x.n = x.n + 1
 1043     local fs = x.lines[x.n]
 1044     if not fs then
 1045         fs = x:CreateFontString(nil, "OVERLAY")
 1046         x.lines[x.n] = fs
 1047     end
 1048     fs:SetFont(F.FONT, size, F.Flags())
 1049     fs:SetSpacing(T.Spacing(size))
 1050     fs:SetJustifyH("RIGHT")
 1051     fs:SetTextColor(color[1], color[2], color[3])
 1052     fs:SetText(text)
 1053     fs:Show()
 1054     extra_layout(tt)
 1055 end
 1056 
 1057 function T.TipLine(tt, text, color, wrapWidth)
 1058     color = color or F.C.text
 1059     hook_tooltip(tt)
 1060     local mode = T.Mode()
 1061     local size = T.Size()
 1062     -- lane-b12: tooltips keep size*22 as the width, but with the same 94%
 1063     -- safety margin so the shaped lines never come out wider than the line
 1064     local wrap = (wrapWidth or (size * 22)) * 0.94
 1065     -- rc9: the same long line is never added twice to one tooltip content (the
 1066     -- owner saw talent descriptions twice in Persian); reset when the tooltip clears
 1067     local seen = tt.wfaAdded
 1068     if not seen then
 1069         seen = {}
 1070         tt.wfaAdded = seen
```
- ok: wfaX = : 1 hits
