## task 0712-grep-tipset (script)

**GREEN**


### Brain 63: start from the wrap

addon/WoWFA/Text.lua:1171
```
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
 1172     end
 1173     local lines = T.Lines(text, wrap, size)
 1174     fs:SetText(table.concat(lines, "\n"))
 1175     -- lane-b16 two-signal guard (same loop as T.Set): the client must never
 1176     -- re-wrap our pre-wrapped lines (that scrambles the manual RTL order)
 1177     -- nor truncate them - re-wrap at -6% steps, max 4 tries.
 1178     -- Brain 59: secret-safe (the owner's Text.lua:495 taint error)
 1179     if T.Mode() == 3 then
 1180         local tries = 0
 1181         while tries < 4 and rewrapped(fs, #lines) do
 1182             wrap = wrap * 0.94
 1183             tries = tries + 1
 1184             lines = T.Lines(text, wrap, size)
 1185             fs:SetText(table.concat(lines, "\n"))
 1186         end
 1187         if tries > 0 then
 1188             T.WrapMemoPut(text, wrap)
 1189         end
 1190     end
 1191     if side == "Left" then
 1192         fs:SetJustifyH("RIGHT")
 1193     end
 1194     -- Brain 59: what we set, for the post-layout re-check (the tooltip sizes
 1195     -- itself AFTER our rewrite: a narrower tooltip re-wraps a Persian line and
 1196     -- the wrapped tail - the logical START of an RTL line - lands on a line of
 1197     -- its own; the owner's r7 room preview showed "(4)" alone under its text)
 1198     local ours = tt.wfaOurs
 1199     if not ours then
 1200         ours = setmetatable({}, { __mode = "k" })
 1201         tt.wfaOurs = ours
 1202     end
 1203     ours[fs] = { text = text, wrap = wrap, n = #lines, set = table.concat(lines, "\n") }
 1204 end
 1205 
 1206 -- Brain 59: one frame after the tooltip laid itself out, every string we
 1207 -- rewrote that the client re-wrapped after all is wrapped again, narrower.
 1208 -- Returns true when something changed (the caller re-checks once more).
 1209 function T.TipRecheck(tt)
 1210     local ours = tt and tt.wfaOurs
 1211     if not ours or T.Mode() ~= 3 then
 1212         return false
 1213     end
 1214     local fixed = false
 1215     for fs, o in pairs(ours) do
 1216         local okt, cur = pcall(fs.GetText, fs)
 1217         if okt and F.Usable(cur) and cur == o.set and rewrapped(fs, o.n) then
 1218             local size = T.Size()
 1219             local tries = 0
```
- ok: Brain 63: start from the wrap: 1 hits

### GetStringWidth

addon/WoWFA/Modules/Chat.lua:158
```
  110 
  111 -- ---------------------------------------------------------- the typing overlay
  112 local function has_raw_fa(s)
  113     return type(s) == "string" and string.find(s, "[\216-\219]") ~= nil
  114 end
  115 
  116 local function show_plain(eb)
  117     local ov = eb.wfaOv
  118     if ov then
  119         ov:Hide()
  120     end
  121     local c = color[eb]
  122     if c and eb.wfaHidden then
  123         eb:SetTextColor(c[1], c[2], c[3], c[4] or 1)
  124     end
  125     eb.wfaHidden = nil
  126 end
  127 
  128 local function refresh_box(eb)
  129     local ov = eb.wfaOv
  130     if not ov then
  131         return
  132     end
  133     local text = eb:GetText()
  134     if not on() or not F.Usable(text) or not has_raw_fa(text) then
  135         show_plain(eb)
  136         return
  137     end
  138     local ok, shaped = pcall(function()
  139         return T.ShapeLine(T.Clean(text), T.Mode())
  140     end)
  141     if not ok or type(shaped) ~= "string" or shaped == "" then
  142         show_plain(eb)
  143         return
  144     end
  145     if not color[eb] then
  146         local r, g, b, a = eb:GetTextColor()
  147         color[eb] = { r or 1, g or 1, b or 1, a or 1 }
  148     end
  149     local _, size = eb:GetFont()
  150     local fsz = (type(size) == "number" and size) or 14
  151     if not set_chat_font(ov, fsz, "") then
  152         ov:SetFont(F.FONT, fsz, "")
  153     end
  154     -- start after the channel word ("Say:") the edit box keeps on its left
  155     local left = 14
  156     local name = eb.GetName and eb:GetName()
  157     local header = name and _G[name .. "Header"]
  158     if header and header.GetStringWidth then
  159         local w = header:GetStringWidth()
  160         if F.Usable(w) and type(w) == "number" then
  161             left = w + 18
  162         end
  163     end
  164     ov:ClearAllPoints()
  165     ov:SetPoint("LEFT", eb, "LEFT", left, 0)
  166     ov:SetPoint("RIGHT", eb, "RIGHT", -10, 0)
  167     ov:SetJustifyH("RIGHT")
  168     ov:SetText(shaped)
  169     ov:Show()
  170     eb:SetTextColor(color[eb][1], color[eb][2], color[eb][3], 0)
  171     eb.wfaHidden = true
  172 end
  173 
  174 local function hook_box(eb)
  175     if eb.wfaOv or not eb.HookScript then
  176         return
  177     end
  178     local ov = eb:CreateFontString(nil, "OVERLAY")
  179     ov:SetFont(F.FONT, 14, "")
  180     ov:SetWordWrap(false)
  181     ov:SetTextColor(1, 1, 1, 1)
  182     ov:Hide()
  183     eb.wfaOv = ov
  184     eb:HookScript("OnTextChanged", function(self)
  185         pcall(refresh_box, self)
  186     end)
  187     eb:HookScript("OnShow", function(self)
  188         pcall(refresh_box, self)
  189     end)
  190     eb:HookScript("OnHide", function(self)
  191         pcall(show_plain, self)
  192     end)
  193 end
  194 
  195 -- 1.2.2 (the owner's 27 Nov report: the chat font of a window went back and forth between the game's and
  196 -- ours in fights): when the game puts its own font back on a window that shows Persian, ours is set again one
  197 -- frame later (and never while we set it ourselves)
  198 local reapply, guarding = nil, false
  199 local function guard_font(f)
  200     if f.wfaFontGuard or type(f.SetFont) ~= "function" then
  201         return
  202     end
  203     f.wfaFontGuard = true
  204     hooksecurefunc(f, "SetFont", function(self, font)
  205         if guarding or not need[self] or not on() or type(font) ~= "string" then
  206             return
```
addon/WoWFA/Modules/Chat.lua:159
```
  111 -- ---------------------------------------------------------- the typing overlay
  112 local function has_raw_fa(s)
  113     return type(s) == "string" and string.find(s, "[\216-\219]") ~= nil
  114 end
  115 
  116 local function show_plain(eb)
  117     local ov = eb.wfaOv
  118     if ov then
  119         ov:Hide()
  120     end
  121     local c = color[eb]
  122     if c and eb.wfaHidden then
  123         eb:SetTextColor(c[1], c[2], c[3], c[4] or 1)
  124     end
  125     eb.wfaHidden = nil
  126 end
  127 
  128 local function refresh_box(eb)
  129     local ov = eb.wfaOv
  130     if not ov then
  131         return
  132     end
  133     local text = eb:GetText()
  134     if not on() or not F.Usable(text) or not has_raw_fa(text) then
  135         show_plain(eb)
  136         return
  137     end
  138     local ok, shaped = pcall(function()
  139         return T.ShapeLine(T.Clean(text), T.Mode())
  140     end)
  141     if not ok or type(shaped) ~= "string" or shaped == "" then
  142         show_plain(eb)
  143         return
  144     end
  145     if not color[eb] then
  146         local r, g, b, a = eb:GetTextColor()
  147         color[eb] = { r or 1, g or 1, b or 1, a or 1 }
  148     end
  149     local _, size = eb:GetFont()
  150     local fsz = (type(size) == "number" and size) or 14
  151     if not set_chat_font(ov, fsz, "") then
  152         ov:SetFont(F.FONT, fsz, "")
  153     end
  154     -- start after the channel word ("Say:") the edit box keeps on its left
  155     local left = 14
  156     local name = eb.GetName and eb:GetName()
  157     local header = name and _G[name .. "Header"]
  158     if header and header.GetStringWidth then
  159         local w = header:GetStringWidth()
  160         if F.Usable(w) and type(w) == "number" then
  161             left = w + 18
  162         end
  163     end
  164     ov:ClearAllPoints()
  165     ov:SetPoint("LEFT", eb, "LEFT", left, 0)
  166     ov:SetPoint("RIGHT", eb, "RIGHT", -10, 0)
  167     ov:SetJustifyH("RIGHT")
  168     ov:SetText(shaped)
  169     ov:Show()
  170     eb:SetTextColor(color[eb][1], color[eb][2], color[eb][3], 0)
  171     eb.wfaHidden = true
  172 end
  173 
  174 local function hook_box(eb)
  175     if eb.wfaOv or not eb.HookScript then
  176         return
  177     end
  178     local ov = eb:CreateFontString(nil, "OVERLAY")
  179     ov:SetFont(F.FONT, 14, "")
  180     ov:SetWordWrap(false)
  181     ov:SetTextColor(1, 1, 1, 1)
  182     ov:Hide()
  183     eb.wfaOv = ov
  184     eb:HookScript("OnTextChanged", function(self)
  185         pcall(refresh_box, self)
  186     end)
  187     eb:HookScript("OnShow", function(self)
  188         pcall(refresh_box, self)
  189     end)
  190     eb:HookScript("OnHide", function(self)
  191         pcall(show_plain, self)
  192     end)
  193 end
  194 
  195 -- 1.2.2 (the owner's 27 Nov report: the chat font of a window went back and forth between the game's and
  196 -- ours in fights): when the game puts its own font back on a window that shows Persian, ours is set again one
  197 -- frame later (and never while we set it ourselves)
  198 local reapply, guarding = nil, false
  199 local function guard_font(f)
  200     if f.wfaFontGuard or type(f.SetFont) ~= "function" then
  201         return
  202     end
  203     f.wfaFontGuard = true
  204     hooksecurefunc(f, "SetFont", function(self, font)
  205         if guarding or not need[self] or not on() or type(font) ~= "string" then
  206             return
  207         end
```
addon/WoWFA/Text.lua:614
```
  566 -- shared across passes and tooltips (capped; wiped when full).
  567 local wcache, wcache_n = {}, 0
  568 local function cache_width(key, size, shaped, w)
  569     if wcache_n >= 4000 then
  570         wcache = {}
  571         wcache_n = 0
  572     end
  573     local b = wcache[key]
  574     if not b or b.size ~= size then
  575         b = { size = size, m = {} }
  576         wcache[key] = b
  577     end
  578     b.m[shaped] = w
  579     wcache_n = wcache_n + 1
  580 end
  581 local measure
  582 -- inbox/27: the measurer is created at LOAD (never in combat) so that the
  583 -- in-place path, which can run while the player is in combat, only ever
  584 -- touches font-string text.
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
  600     end
  601     local w
  602     if target and target.GetUnboundedStringWidth then
  603         target:SetText(shaped)
  604         w = target:GetUnboundedStringWidth()
  605         -- Brain 59: a secret width can not be compared - use the measurer
  606         if F.Usable(w) and type(w) == "number" and w > 0 then
  607             cache_width(key, size, shaped, w)
  608             return w
  609         end
  610         w = nil
  611     end
  612     measure:SetFont(F.FONT, size, "")
  613     measure:SetText(shaped)
  614     w = measure:GetStringWidth()
  615     if not F.Usable(w) or type(w) ~= "number" or w <= 0 then
  616         local _, chars = string.gsub(s, "[^\128-\191]", "")
  617         w = chars * size * 0.5
  618     end
  619     cache_width("m", size, shaped, w)
  620     return w
  621 end
  622 
  623 function T.Wrap(text, maxWidth, size, target)
  624     local lines = {}
  625     for para in string.gmatch(text .. "\n", "([^\n]*)\n") do
  626         if para == "" then
  627             lines[#lines + 1] = ""
  628         else
  629             local words = {}
  630             for w in string.gmatch(para, "%S+") do
  631                 words[#words + 1] = w
  632             end
  633             -- lane-b13: galloping probe per line (1, 2, 4, ... words, then bisect
  634             -- the last step) finds the SAME break the old one-probe-per-word
  635             -- greedy loop found, but with ~log(line) short candidates instead of
  636             -- one probe per remaining word - and every probe is cached.
  637             local i, n = 1, #words
  638             while i <= n do
  639                 if width_of(words[i], size, target) > maxWidth then
  640                     -- a single word wider than the line still gets its own line
  641                     lines[#lines + 1] = words[i]
  642                     i = i + 1
  643                 else
  644                     local good, bad, j, step = i, nil, i, 1
  645                     while j < n do
  646                         local nxt = math.min(j + step, n)
  647                         if width_of(table.concat(words, " ", i, nxt), size, target) <= maxWidth then
  648                             good, j, step = nxt, nxt, step * 2
  649                         else
  650                             bad = nxt
  651                             break
  652                         end
  653                     end
  654                     while bad and good + 1 < bad do
  655                         local mid = math.floor((good + bad) / 2)
  656                         if width_of(table.concat(words, " ", i, mid), size, target) <= maxWidth then
  657                             good = mid
  658                         else
  659                             bad = mid
  660                         end
  661                     end
  662                     lines[#lines + 1] = table.concat(words, " ", i, good)
```
addon/WoWFA/Text.lua:910
```
  862         return false
  863     end
  864     tt.wfaKey = key
  865     return true
  866 end
  867 
  868 -- 1.2.3 (the owner 28 Nov: "sometimes the text is not completely inside the window"): the game sizes a tooltip when it
  869 -- is shown, from the English it had then. Our Persian is rewritten after that and can be taller (a line more) or have
  870 -- a word wider than its box, so the last line fell out of the frame. One moment after the layout the lowest text line
  871 -- and the widest string are measured; a tooltip that is too small is made as big as its text needs. Never in a fight,
  872 -- never on a tooltip of a protected frame (action bars), nothing is written when the text already fits.
  873 local function fit_num(v)
  874     return (F.Usable(v) and type(v) == "number") and v or nil
  875 end
  876 
  877 local function fit_now(tt)
  878     tt.wfaFitPend = nil
  879     local name = tt.GetName and tt:GetName()
  880     if type(name) ~= "string" or not (tt.IsShown and tt:IsShown()) then
  881         return false
  882     end
  883     if InCombatLockdown and InCombatLockdown() then
  884         return false
  885     end
  886     local owner = tt.GetOwner and tt:GetOwner()
  887     if owner and owner.IsProtected and owner:IsProtected() then
  888         return false
  889     end
  890     local tl, tb, tw, th = fit_num(tt:GetLeft()), fit_num(tt:GetBottom()), fit_num(tt:GetWidth()), fit_num(tt:GetHeight())
  891     if not (tl and tb and tw and th) then
  892         return false
  893     end
  894     local n = fit_num(tt:NumLines()) or 0
  895     local lowest, needW = nil, 0
  896     for i = 1, n do
  897         for _, side in ipairs({ "Left", "Right" }) do
  898             local fs = _G[name .. "Text" .. side .. i]
  899             if fs and fs.IsShown and fs:IsShown() then
  900                 local txt = fs:GetText()
  901                 if F.Usable(txt) and type(txt) == "string" and txt ~= "" then
  902                     local b, sh = fit_num(fs:GetBottom()), fit_num(fs:GetStringHeight())
  903                     if b and sh then
  904                         local fh = fit_num(fs:GetHeight()) or sh
  905                         local textBottom = (sh > fh) and (b - (sh - fh)) or b
  906                         if not lowest or textBottom < lowest then
  907                             lowest = textBottom
  908                         end
  909                     end
  910                     local sw, fw = fit_num(fs:GetStringWidth()), fit_num(fs:GetWidth())
  911                     if sw and fw and sw > fw + 1 and sw - fw > needW then
  912                         needW = sw - fw
  913                     end
  914                 end
  915             end
  916         end
  917     end
  918     local changed = false
  919     if lowest and lowest < tb + 4 then
  920         tt:SetHeight(th + math.ceil(tb + 9 - lowest))
  921         changed = true
  922     end
  923     if needW > 0 then
  924         tt:SetWidth(tw + math.ceil(needW) + 2)
  925         changed = true
  926     end
  927     return changed
  928 end
  929 T.TipFit = fit_now
  930 
  931 function T.TipFitSoon(tt)
  932     if tt.wfaFitPend or not F.After then
  933         return
  934     end
  935     tt.wfaFitPend = true
  936     F.After(0.03, function()
  937         local ok = pcall(fit_now, tt)
  938         if not ok then
  939             tt.wfaFitPend = nil
  940         end
  941     end)
  942 end
  943 
  944 function T.Done(tt)
  945     tt.wfaLines = tt:NumLines()
  946     T.TipFitSoon(tt)
  947 end
  948 
  949 local function style(tt, side)
  950     hook_tooltip(tt)
  951     local name = tt:GetName()
  952     if not name then
  953         return
  954     end
  955     local fs = _G[name .. "Text" .. side .. tt:NumLines()]
  956     if not fs then
  957         return
  958     end
```
addon/WoWFA/Text.lua:1001
```
  953         return
  954     end
  955     local fs = _G[name .. "Text" .. side .. tt:NumLines()]
  956     if not fs then
  957         return
  958     end
  959     tt.wfaFonts = tt.wfaFonts or {}
  960     local font, size, flags = F.GameFontTriple(fs)
  961     table.insert(tt.wfaFonts, { fs = fs, font = font, size = size, flags = flags, justify = fs:GetJustifyH(), spacing = fs.GetSpacing and fs:GetSpacing() or nil
  962     fs:SetFont(F.FONT, T.Size(), F.Flags())
  963     -- inbox/29 C: the same line gap on the spell/talent (TipLine) strings
  964     fs:SetSpacing(T.Spacing(T.Size()))
  965     if side == "Left" then
  966         fs:SetJustifyH("RIGHT")
  967     end
  968 end
  969 
  970 -- 1.1.6 taint fix (the owner's block report: the scan named GameTooltipTextLeft7/8 and
  971 -- MultiBar6Button1.action as tainted by WoWFA). The client creates a tooltip's line strings
  972 -- on demand: AddLine past the last existing one creates NEW GLOBALS (GameTooltipTextLeftN /
  973 -- RightN). Created from our code they stay tainted for the whole session, and the action
  974 -- bars' secure tooltip code reads them in combat -> "MultiBar...:SetShown() blocked". So a
  975 -- line goes into a NAMED game tooltip only when its strings already exist; past that our
  976 -- lines go into a plain box of ours glued under the tooltip (same font), never a new global.
  977 local function can_add(tt)
  978     local name = tt.GetName and tt:GetName()
  979     if type(name) ~= "string" or string.find(name, "^WoWFA") then
  980         return true -- unnamed (no globals) or our own tooltips (preview, scan)
  981     end
  982     local n = (tt.NumLines and tt:NumLines()) or 0
  983     if type(n) ~= "number" then
  984         return false
  985     end
  986     return _G[name .. "TextLeft" .. (n + 1)] ~= nil and _G[name .. "TextRight" .. (n + 1)] ~= nil
  987 end
  988 T.TipCanAdd = can_add
  989 
  990 local function extra_layout(tt)
  991     local x = tt.wfaX
  992     if not x then
  993         return
  994     end
  995     if (x.n or 0) == 0 then
  996         x:Hide()
  997         return
  998     end
  999     local w = tonumber(tt.GetWidth and tt:GetWidth()) or 0
 1000     for i = 1, x.n do
 1001         local sw = tonumber(x.lines[i]:GetStringWidth()) or 0
 1002         if sw + 20 > w then
 1003             w = sw + 20
 1004         end
 1005     end
 1006     w = math.max(w, 120)
 1007     local y = -6
 1008     for i = 1, x.n do
 1009         local fs = x.lines[i]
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
```
- ok: GetStringWidth: 8 hits

### SetWidth(

addon/WoWFA/Modules/Beacon.lua:165
```
  117 
  118 -- "2 NPC names, 3 quest texts, 11 spells and buffs" (the biggest four groups)
  119 function B.Summary()
  120     local c = B.Counts()
  121     local list = {}
  122     for _, g in ipairs(ORDER) do
  123         if (c[g] or 0) > 0 then
  124             list[#list + 1] = { g, c[g] }
  125         end
  126     end
  127     if #list == 0 then
  128         return S("pop_none")
  129     end
  130     table.sort(list, function(a, b)
  131         if a[2] ~= b[2] then
  132             return a[2] > b[2]
  133         end
  134         return a[1] < b[1]
  135     end)
  136     local kinds = (L.BC and L.BC.kinds) or {}
  137     local parts = {}
  138     for i = 1, math.min(4, #list) do
  139         parts[#parts + 1] = string.format(S("pop_fmt"), list[i][2], kinds[list[i][1]] or "?")
  140     end
  141     local s = table.concat(parts, S("pop_sep"))
  142     if #list > 4 then
  143         s = s .. S("pop_sep") .. S("pop_more")
  144     end
  145     return s
  146 end
  147 
  148 -- ------------------------------------------------------------------ pieces
  149 -- a frame of four lines around its parent look; Paint(r,g,b) colours it, SetA(a) fades it
  150 local function make_edge(parent, thick)
  151     local f = CreateFrame("Frame", nil, parent)
  152     f:SetFrameLevel(parent:GetFrameLevel() + 6)
  153     local e = {}
  154     for i = 1, 4 do
  155         e[i] = f:CreateTexture(nil, "OVERLAY")
  156     end
  157     e[1]:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  158     e[1]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  159     e[1]:SetHeight(thick)
  160     e[2]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  161     e[2]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  162     e[2]:SetHeight(thick)
  163     e[3]:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  164     e[3]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  165     e[3]:SetWidth(thick)
  166     e[4]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  167     e[4]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  168     e[4]:SetWidth(thick)
  169     function f:Paint(r, g, b)
  170         for i = 1, 4 do
  171             e[i]:SetColorTexture(r, g, b, 1)
  172         end
  173     end
  174     function f:SetA(a)
  175         for i = 1, 4 do
  176             e[i]:SetAlpha(a)
  177         end
  178     end
  179     f:Paint(C.gold[1], C.gold[2], C.gold[3])
  180     f:SetA(0.45)
  181     return f
  182 end
  183 
  184 -- the blink: always (the demo in the intro) or while `flash` has time left (the real icon)
  185 local function pulse(edge, always)
  186     edge.t = 0
  187     edge.hot = false
  188     edge:SetScript("OnUpdate", function(self, el)
  189         local hot = always
  190         if not always and flash > 0 then
  191             flash = flash - el
  192             hot = true
  193         end
  194         if hot then
  195             self.t = self.t + el
  196             if not self.hot then
  197                 self.hot = true
  198                 self:Paint(0.35, 0.9, 0.4)
  199             end
  200             self:SetA(0.2 + 0.8 * math.abs(math.sin(self.t * 5)))
  201         elseif self.hot then
  202             self.hot = false
  203             self.t = 0
  204             self:Paint(C.gold[1], C.gold[2], C.gold[3])
  205             self:SetA(0.45)
  206         end
  207     end)
  208 end
  209 
  210 -- a read-only one-line box that selects its text on focus
  211 local function code_box(parent, w)
  212     UI.Glass(parent, 0.6)
  213     local eb = CreateFrame("EditBox", nil, parent)
```
addon/WoWFA/Modules/Beacon.lua:168
```
  120     local c = B.Counts()
  121     local list = {}
  122     for _, g in ipairs(ORDER) do
  123         if (c[g] or 0) > 0 then
  124             list[#list + 1] = { g, c[g] }
  125         end
  126     end
  127     if #list == 0 then
  128         return S("pop_none")
  129     end
  130     table.sort(list, function(a, b)
  131         if a[2] ~= b[2] then
  132             return a[2] > b[2]
  133         end
  134         return a[1] < b[1]
  135     end)
  136     local kinds = (L.BC and L.BC.kinds) or {}
  137     local parts = {}
  138     for i = 1, math.min(4, #list) do
  139         parts[#parts + 1] = string.format(S("pop_fmt"), list[i][2], kinds[list[i][1]] or "?")
  140     end
  141     local s = table.concat(parts, S("pop_sep"))
  142     if #list > 4 then
  143         s = s .. S("pop_sep") .. S("pop_more")
  144     end
  145     return s
  146 end
  147 
  148 -- ------------------------------------------------------------------ pieces
  149 -- a frame of four lines around its parent look; Paint(r,g,b) colours it, SetA(a) fades it
  150 local function make_edge(parent, thick)
  151     local f = CreateFrame("Frame", nil, parent)
  152     f:SetFrameLevel(parent:GetFrameLevel() + 6)
  153     local e = {}
  154     for i = 1, 4 do
  155         e[i] = f:CreateTexture(nil, "OVERLAY")
  156     end
  157     e[1]:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  158     e[1]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  159     e[1]:SetHeight(thick)
  160     e[2]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  161     e[2]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  162     e[2]:SetHeight(thick)
  163     e[3]:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  164     e[3]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  165     e[3]:SetWidth(thick)
  166     e[4]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  167     e[4]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  168     e[4]:SetWidth(thick)
  169     function f:Paint(r, g, b)
  170         for i = 1, 4 do
  171             e[i]:SetColorTexture(r, g, b, 1)
  172         end
  173     end
  174     function f:SetA(a)
  175         for i = 1, 4 do
  176             e[i]:SetAlpha(a)
  177         end
  178     end
  179     f:Paint(C.gold[1], C.gold[2], C.gold[3])
  180     f:SetA(0.45)
  181     return f
  182 end
  183 
  184 -- the blink: always (the demo in the intro) or while `flash` has time left (the real icon)
  185 local function pulse(edge, always)
  186     edge.t = 0
  187     edge.hot = false
  188     edge:SetScript("OnUpdate", function(self, el)
  189         local hot = always
  190         if not always and flash > 0 then
  191             flash = flash - el
  192             hot = true
  193         end
  194         if hot then
  195             self.t = self.t + el
  196             if not self.hot then
  197                 self.hot = true
  198                 self:Paint(0.35, 0.9, 0.4)
  199             end
  200             self:SetA(0.2 + 0.8 * math.abs(math.sin(self.t * 5)))
  201         elseif self.hot then
  202             self.hot = false
  203             self.t = 0
  204             self:Paint(C.gold[1], C.gold[2], C.gold[3])
  205             self:SetA(0.45)
  206         end
  207     end)
  208 end
  209 
  210 -- a read-only one-line box that selects its text on focus
  211 local function code_box(parent, w)
  212     UI.Glass(parent, 0.6)
  213     local eb = CreateFrame("EditBox", nil, parent)
  214     eb:SetMultiLine(false)
  215     eb:SetAutoFocus(false)
  216     eb:SetMaxLetters(0)
```
addon/WoWFA/Modules/Preview.lua:79
```
   31         zone = fa("اسم منطقه وسط صفحه وقتی واردش می~شوی، و بالای نقشهٔ کوچک"),
   32         map = fa("اسم منطقه روی نقشهٔ دنیا، وقتی ماوس را رویش می~بری"),
   33         npc = fa("تولتیپ NPC، وقتی ماوس را رویش می~بری"),
   34         quest = fa("ردیاب کوئست، و پنجرهٔ کوئست با پنل فارسی کنارش"),
   35         spell = fa("تولتیپ واقعی یک اسپل؛ دقیقاً همانی که در بازی می~بینی"),
   36         talent = fa("تولتیپ واقعی یک تلنت، با تنظیم تلنت~ها"),
   37         text = fa("یک خط از متن کوئست: اسم~ها، اصطلاح~ها، عددها و رنگ~ها"),
   38         gossip = fa("پنجرهٔ گفتگوی NPC و پنل فارسی کنارش"),
   39         say = fa("حرف NPC در چت"),
   40         chat = fa("پیام بازیکن~ها در چت"),
   41         sys = fa("پیام~های سیستم در چت: Loot، تجربه، سطح"),
   42         alert = fa("پیام قرمز وسط صفحه"),
   43         gameui = fa("تب~ها و دکمه~های پنجره~های خود بازی"),
   44         aura = fa("تولتیپ یک باف: اسم، توضیح و زمان مانده"),
   45         font = fa("متنی که خود بازی با فونت خودش می~نویسد: اسم~ها، نامه، دوستان"),
   46     },
   47     chatmsg = fa("سلام، کسی برای سیاه~چال میاد؟"),
   48     fontmsg = fa("علی: سلام دوستان"),
   49     -- the sentence of the "text" sample: {1} NPC, {2} zone, {3} spell, {4} class (Persian from the data)
   50     text = fa("{1} در {2} منتظر توست. 10 {{it:Linen Cloth|پارچهٔ کتان}} بیاور، با {3} جلوی {{fac:Defias Brotherhood|برادری دفایاس}} بایست و با {{tm:Hearthstone|
   51     texten = "%s waits in %s. Bring 10 Linen Cloth, face the Defias Brotherhood with %s and come back with your Hearthstone. A task for a %s.",
   52 }
   53 
   54 local GAMEFONT = "Fonts\\FRIZQT__.TTF"
   55 local GOLD = { 1, 0.82, 0 }
   56 local WHITE = { 1, 1, 1 }
   57 local GREY = { 0.75, 0.75, 0.75 }
   58 local BROWN = { 0.20, 0.13, 0.06 }
   59 local SW = 270 -- the sample width
   60 
   61 local pane, stage, cur, curRow
   62 local built = {}
   63 local logged = false
   64 
   65 -- ------------------------------------------------------------ widget helpers
   66 local function en_fs(parent, size, color, flags, justify)
   67     local fs = parent:CreateFontString(nil, "OVERLAY")
   68     fs:SetFont(GAMEFONT, size, flags or "")
   69     fs:SetTextColor(color[1], color[2], color[3])
   70     fs:SetJustifyH(justify or "LEFT")
   71     return fs
   72 end
   73 
   74 -- one place, two strings: the game's English (game font) or our Persian (our font)
   75 local function slot(parent, size, color, flags, justify, w)
   76     local s = { w = w or SW }
   77     s.en = en_fs(parent, size, color, flags, justify)
   78     s.fa = UI.Text(parent, size, color, justify or "RIGHT")
   79     s.en:SetWidth(s.w)
   80     s.fa:SetWidth(s.w)
   81     function s.Point(self, a, rel, b, x, y)
   82         self.en:SetPoint(a, rel, b, x, y)
   83         self.fa:SetPoint(a, rel, b, x, y)
   84     end
   85     -- isFa: Persian through the shaper; raw: an already shaped line (Walk, Sysmsg ...)
   86     function s.Set(self, text, isFa, raw)
   87         text = text or ""
   88         if isFa then
   89             self.en:Hide()
   90             self.fa:Show()
   91             if raw then
   92                 self.fa:SetText(text)
   93             else
   94                 self.fa:SetFa(text, self.w)
   95             end
   96         else
   97             self.fa:Hide()
   98             self.en:Show()
   99             self.en:SetText(text)
  100         end
  101     end
  102     function s.Hide(self)
  103         self.en:Hide()
  104         self.fa:Hide()
  105     end
  106     return s
  107 end
  108 
  109 local function solid(f, r, g, b, a)
  110     local t = f:CreateTexture(nil, "BACKGROUND")
  111     t:SetAllPoints()
  112     t:SetColorTexture(r, g, b, a or 1)
  113     return t
  114 end
  115 
  116 -- the game tooltip look: near-black glass, a thin light edge
  117 local function tipbg(f)
  118     solid(f, 0.03, 0.03, 0.06, 0.92)
  119     for _, side in ipairs({ "TOP", "BOTTOM" }) do
  120         local l = f:CreateTexture(nil, "BORDER")
  121         l:SetColorTexture(0.62, 0.62, 0.62, 0.9)
  122         l:SetHeight(1)
  123         l:SetPoint(side .. "LEFT")
  124         l:SetPoint(side .. "RIGHT")
  125     end
  126     for _, side in ipairs({ "LEFT", "RIGHT" }) do
  127         local l = f:CreateTexture(nil, "BORDER")
```
addon/WoWFA/Modules/Preview.lua:80
```
   32         map = fa("اسم منطقه روی نقشهٔ دنیا، وقتی ماوس را رویش می~بری"),
   33         npc = fa("تولتیپ NPC، وقتی ماوس را رویش می~بری"),
   34         quest = fa("ردیاب کوئست، و پنجرهٔ کوئست با پنل فارسی کنارش"),
   35         spell = fa("تولتیپ واقعی یک اسپل؛ دقیقاً همانی که در بازی می~بینی"),
   36         talent = fa("تولتیپ واقعی یک تلنت، با تنظیم تلنت~ها"),
   37         text = fa("یک خط از متن کوئست: اسم~ها، اصطلاح~ها، عددها و رنگ~ها"),
   38         gossip = fa("پنجرهٔ گفتگوی NPC و پنل فارسی کنارش"),
   39         say = fa("حرف NPC در چت"),
   40         chat = fa("پیام بازیکن~ها در چت"),
   41         sys = fa("پیام~های سیستم در چت: Loot، تجربه، سطح"),
   42         alert = fa("پیام قرمز وسط صفحه"),
   43         gameui = fa("تب~ها و دکمه~های پنجره~های خود بازی"),
   44         aura = fa("تولتیپ یک باف: اسم، توضیح و زمان مانده"),
   45         font = fa("متنی که خود بازی با فونت خودش می~نویسد: اسم~ها، نامه، دوستان"),
   46     },
   47     chatmsg = fa("سلام، کسی برای سیاه~چال میاد؟"),
   48     fontmsg = fa("علی: سلام دوستان"),
   49     -- the sentence of the "text" sample: {1} NPC, {2} zone, {3} spell, {4} class (Persian from the data)
   50     text = fa("{1} در {2} منتظر توست. 10 {{it:Linen Cloth|پارچهٔ کتان}} بیاور، با {3} جلوی {{fac:Defias Brotherhood|برادری دفایاس}} بایست و با {{tm:Hearthstone|
   51     texten = "%s waits in %s. Bring 10 Linen Cloth, face the Defias Brotherhood with %s and come back with your Hearthstone. A task for a %s.",
   52 }
   53 
   54 local GAMEFONT = "Fonts\\FRIZQT__.TTF"
   55 local GOLD = { 1, 0.82, 0 }
   56 local WHITE = { 1, 1, 1 }
   57 local GREY = { 0.75, 0.75, 0.75 }
   58 local BROWN = { 0.20, 0.13, 0.06 }
   59 local SW = 270 -- the sample width
   60 
   61 local pane, stage, cur, curRow
   62 local built = {}
   63 local logged = false
   64 
   65 -- ------------------------------------------------------------ widget helpers
   66 local function en_fs(parent, size, color, flags, justify)
   67     local fs = parent:CreateFontString(nil, "OVERLAY")
   68     fs:SetFont(GAMEFONT, size, flags or "")
   69     fs:SetTextColor(color[1], color[2], color[3])
   70     fs:SetJustifyH(justify or "LEFT")
   71     return fs
   72 end
   73 
   74 -- one place, two strings: the game's English (game font) or our Persian (our font)
   75 local function slot(parent, size, color, flags, justify, w)
   76     local s = { w = w or SW }
   77     s.en = en_fs(parent, size, color, flags, justify)
   78     s.fa = UI.Text(parent, size, color, justify or "RIGHT")
   79     s.en:SetWidth(s.w)
   80     s.fa:SetWidth(s.w)
   81     function s.Point(self, a, rel, b, x, y)
   82         self.en:SetPoint(a, rel, b, x, y)
   83         self.fa:SetPoint(a, rel, b, x, y)
   84     end
   85     -- isFa: Persian through the shaper; raw: an already shaped line (Walk, Sysmsg ...)
   86     function s.Set(self, text, isFa, raw)
   87         text = text or ""
   88         if isFa then
   89             self.en:Hide()
   90             self.fa:Show()
   91             if raw then
   92                 self.fa:SetText(text)
   93             else
   94                 self.fa:SetFa(text, self.w)
   95             end
   96         else
   97             self.fa:Hide()
   98             self.en:Show()
   99             self.en:SetText(text)
  100         end
  101     end
  102     function s.Hide(self)
  103         self.en:Hide()
  104         self.fa:Hide()
  105     end
  106     return s
  107 end
  108 
  109 local function solid(f, r, g, b, a)
  110     local t = f:CreateTexture(nil, "BACKGROUND")
  111     t:SetAllPoints()
  112     t:SetColorTexture(r, g, b, a or 1)
  113     return t
  114 end
  115 
  116 -- the game tooltip look: near-black glass, a thin light edge
  117 local function tipbg(f)
  118     solid(f, 0.03, 0.03, 0.06, 0.92)
  119     for _, side in ipairs({ "TOP", "BOTTOM" }) do
  120         local l = f:CreateTexture(nil, "BORDER")
  121         l:SetColorTexture(0.62, 0.62, 0.62, 0.9)
  122         l:SetHeight(1)
  123         l:SetPoint(side .. "LEFT")
  124         l:SetPoint(side .. "RIGHT")
  125     end
  126     for _, side in ipairs({ "LEFT", "RIGHT" }) do
  127         local l = f:CreateTexture(nil, "BORDER")
  128         l:SetColorTexture(0.62, 0.62, 0.62, 0.9)
```
addon/WoWFA/Modules/Preview.lua:129
```
   81     function s.Point(self, a, rel, b, x, y)
   82         self.en:SetPoint(a, rel, b, x, y)
   83         self.fa:SetPoint(a, rel, b, x, y)
   84     end
   85     -- isFa: Persian through the shaper; raw: an already shaped line (Walk, Sysmsg ...)
   86     function s.Set(self, text, isFa, raw)
   87         text = text or ""
   88         if isFa then
   89             self.en:Hide()
   90             self.fa:Show()
   91             if raw then
   92                 self.fa:SetText(text)
   93             else
   94                 self.fa:SetFa(text, self.w)
   95             end
   96         else
   97             self.fa:Hide()
   98             self.en:Show()
   99             self.en:SetText(text)
  100         end
  101     end
  102     function s.Hide(self)
  103         self.en:Hide()
  104         self.fa:Hide()
  105     end
  106     return s
  107 end
  108 
  109 local function solid(f, r, g, b, a)
  110     local t = f:CreateTexture(nil, "BACKGROUND")
  111     t:SetAllPoints()
  112     t:SetColorTexture(r, g, b, a or 1)
  113     return t
  114 end
  115 
  116 -- the game tooltip look: near-black glass, a thin light edge
  117 local function tipbg(f)
  118     solid(f, 0.03, 0.03, 0.06, 0.92)
  119     for _, side in ipairs({ "TOP", "BOTTOM" }) do
  120         local l = f:CreateTexture(nil, "BORDER")
  121         l:SetColorTexture(0.62, 0.62, 0.62, 0.9)
  122         l:SetHeight(1)
  123         l:SetPoint(side .. "LEFT")
  124         l:SetPoint(side .. "RIGHT")
  125     end
  126     for _, side in ipairs({ "LEFT", "RIGHT" }) do
  127         local l = f:CreateTexture(nil, "BORDER")
  128         l:SetColorTexture(0.62, 0.62, 0.62, 0.9)
  129         l:SetWidth(1)
  130         l:SetPoint("TOP" .. side)
  131         l:SetPoint("BOTTOM" .. side)
  132     end
  133 end
  134 
  135 local function box(parent, w, h, x, y)
  136     local f = CreateFrame("Frame", nil, parent)
  137     f:SetSize(w, h)
  138     f:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, y or 0)
  139     return f
  140 end
  141 
  142 local function has_fa(s)
  143     return type(s) == "string" and string.find(s, "[\216-\219\239]") ~= nil
  144 end
  145 
  146 local function key(s)
  147     local ok, k = pcall(T.NameKey, s)
  148     return ok and k or string.lower(tostring(s or ""))
  149 end
  150 
  151 local function names(kind)
  152     return (F.D and F.D.names and F.D.names[kind]) or {}
  153 end
  154 
  155 -- the first English of a list the data has Persian for (else the first name of the table)
  156 local function pick(kind, list)
  157     local tab = names(kind)
  158     for _, en in ipairs(list) do
  159         local v = tab[key(en)]
  160         if type(v) == "string" and v ~= "" then
  161             return en, v, key(en)
  162         end
  163     end
  164     local best
  165     for k in pairs(tab) do
  166         if not best or k < best then
  167             best = k
  168         end
  169     end
  170     if best then
  171         local en = string.gsub(best, "(%a)(%w*)", function(a, b) return string.upper(a) .. b end)
  172         return en, tab[best], best
  173     end
  174     return list[1], nil, key(list[1])
  175 end
  176 
  177 local function on(k)
```
- ok: SetWidth(: 40 hits
