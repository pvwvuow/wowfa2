## task 0616-grep-perf (script)

**GREEN**


### OnUpdate

addon/WoWFA/Core.lua:81
```
   80     local t = 0
   81     f:SetScript("OnUpdate", function(self, el)
   82         t = t + el
```
addon/WoWFA/Core.lua:84
```
   83         if t >= sec then
   84             self:SetScript("OnUpdate", nil)
   85             fn()
```
addon/WoWFA/Dump.lua:154
```
  153     if frame then
  154         frame:SetScript("OnUpdate", nil)
  155     end
```
addon/WoWFA/Dump.lua:238
```
  237     end
  238     frame:SetScript("OnUpdate", function()
  239         local ok, err = pcall(D.Step)
```
addon/WoWFA/Minimap.lua:100
```
   99     btn:SetScript("OnDragStart", function(self)
  100         self:SetScript("OnUpdate", function()
  101             local mx, my = Minimap:GetCenter()
```
addon/WoWFA/Minimap.lua:113
```
  112     btn:SetScript("OnDragStop", function(self)
  113         self:SetScript("OnUpdate", nil)
  114     end)
```
addon/WoWFA/Modules/Beacon.lua:188
```
  187     edge.hot = false
  188     edge:SetScript("OnUpdate", function(self, el)
  189         local hot = always
```
addon/WoWFA/Modules/Preview.lua:674
```
  673             f.blinking = true
  674             f:SetScript("OnUpdate", function(self, el)
  675                 if not self.outs then
```
addon/WoWFA/Modules/Preview.lua:735
```
  734         local tt = 0
  735         halo:SetScript("OnUpdate", function(self, el)
  736             tt = tt + (el or 0)
```
addon/WoWFA/Modules/Walk.lua:684
```
  683     local acc = 0
  684     fixer:SetScript("OnUpdate", function(_, el)
  685         -- 1.1.5: twenty times a second, not every frame (the CPU the owner saw, 26 Nov)
```
addon/WoWFA/Modules/Zones.lua:517
```
  516     frame.sub:SetPoint("TOP", frame.main, "BOTTOM", 0, -4)
  517     frame:SetScript("OnUpdate", toast_step)
  518     frame:Hide()
```
addon/WoWFA/Modules/Zones.lua:584
```
  583     local acc = 0
  584     fixer:SetScript("OnUpdate", function(_, el)
  585         -- rc18: every frame while the map is open (the tables hold only the strings we wrote).
```
addon/WoWFA/Panel.lua:643
```
  642     hl.t = 0
  643     hl:SetScript("OnUpdate", function(self, el)
  644         self.t = self.t + el
```
addon/WoWFA/UI.lua:364
```
  363         self.drag = nil
  364         self:SetScript("OnUpdate", nil)
  365     end
```
addon/WoWFA/UI.lua:368
```
  367         self.drag = { y = cursor_y(), v = tonumber(sf:GetVerticalScroll()) or 0 }
  368         self:SetScript("OnUpdate", on_drag)
  369     end)
```
addon/WoWFA/UI.lua:485
```
  484         toast.text:SetWidth(390)
  485         toast:SetScript("OnUpdate", function(self, el)
  486             self.t = self.t + el
```
- ok: OnUpdate: 16 hits

### NewTicker

addon/WoWFA/Diag.lua:206
```
  205 end
  206 if C_Timer and C_Timer.NewTicker then
  207     pcall(C_Timer.NewTicker, 1, function()
```
addon/WoWFA/Diag.lua:207
```
  206 if C_Timer and C_Timer.NewTicker then
  207     pcall(C_Timer.NewTicker, 1, function()
  208         canary("tick")
```
addon/WoWFA/Modules/Walk.lua:639
```
  638     end
  639     if W.ticker or not (C_Timer and C_Timer.NewTicker) then
  640         return
```
addon/WoWFA/Modules/Walk.lua:642
```
  641     end
  642     W.ticker = C_Timer.NewTicker(1, function()
  643         local ok, err = pcall(W.Scan)
```
addon/WoWFA/Modules/Zones.lua:371
```
  370         end
  371         if C_Timer and C_Timer.NewTicker and not M.ticker then
  372             local n = 0
```
addon/WoWFA/Modules/Zones.lua:373
```
  372             local n = 0
  373             M.ticker = C_Timer.NewTicker(0.5, function()
  374                 if wm.IsShown and wm:IsShown() then
```
- ok: NewTicker: 6 hits

### EnumerateFrames

- ok: EnumerateFrames: 0 hits

### GetChildren

addon/WoWFA/Modules/Bubbles.lua:60
```
   59     local okc, kids = pcall(function()
   60         return { f:GetChildren() }
   61     end)
```
addon/WoWFA/Modules/GameUI.lua:429
```
  428     end
  429     if type(f.GetChildren) == "function" then
  430         local kids = { pcall(f.GetChildren, f) }
```
addon/WoWFA/Modules/GameUI.lua:430
```
  429     if type(f.GetChildren) == "function" then
  430         local kids = { pcall(f.GetChildren, f) }
  431         if kids[1] then
```
addon/WoWFA/Modules/Tracker.lua:424
```
  423     end
  424     if #out == 0 and root and root.GetChildren then
  425         for _, child in pairs({ root:GetChildren() }) do
```
addon/WoWFA/Modules/Tracker.lua:425
```
  424     if #out == 0 and root and root.GetChildren then
  425         for _, child in pairs({ root:GetChildren() }) do
  426             if child.GetText and F.Usable(child:GetText()) then
```
addon/WoWFA/Modules/Walk.lua:446
```
  445     local okc, kids = pcall(function()
  446         return { frame:GetChildren() }
  447     end)
```
addon/WoWFA/Modules/Walk.lua:466
```
  465         local f = _G[n]
  466         if type(f) == "table" and f.GetChildren and not seen[f] then
  467             seen[f] = true
```
addon/WoWFA/Modules/Walk.lua:474
```
  473             local f = _G[n]
  474             if type(f) == "table" and f.GetChildren and not seen[f] then
  475                 seen[f] = true
```
addon/WoWFA/Modules/Walk.lua:480
```
  479     end
  480     if kind == "spell" and UIParent and UIParent.GetChildren then
  481         local okc, kids = pcall(function()
```
addon/WoWFA/Modules/Walk.lua:482
```
  481         local okc, kids = pcall(function()
  482             return { UIParent:GetChildren() }
  483         end)
```
addon/WoWFA/Modules/Zones.lua:415
```
  414     local okc, kids = pcall(function()
  415         return { frame:GetChildren() }
  416     end)
```
addon/WoWFA/UI.lua:421
```
  420             end
  421             for _, k in ipairs({ f:GetChildren() }) do
  422                 if k.IsShown and k:IsShown() then
```
- ok: GetChildren: 12 hits

### memo[

addon/WoWFA/Modules/Npc.lua:52
```
   51     local key = fa .. "\1" .. tostring(T.Mode()) .. tostring(F.Room.On("faDigits"))
   52     local s = memo[key]
   53     if not s then
```
addon/WoWFA/Modules/Npc.lua:55
```
   54         s = T.ShapeLine(T.Digits(fa), T.Mode())
   55         memo[key] = s
   56     end
```
addon/WoWFA/Modules/Walk.lua:291
```
  290     local key = kind .. "\1" .. text
  291     local v = memo[key]
  292     if v == nil then
```
addon/WoWFA/Modules/Walk.lua:301
```
  300         end
  301         memo[key] = v
  302         memo_n = memo_n + 1
```
addon/WoWFA/Text.lua:515
```
  514 function T.WrapMemoGet(text, wrap)
  515     local m = wrapmemo[text]
  516     if m and m < wrap then
```
addon/WoWFA/Text.lua:529
```
  528     end
  529     local cur = wrapmemo[text]
  530     if cur == nil then
```
addon/WoWFA/Text.lua:534
```
  533     if cur == nil or wrap < cur then
  534         wrapmemo[text] = wrap
  535     end
```
- ok: memo[: 7 hits

### cache[

addon/WoWFA/Core.lua:138
```
  137     end
  138     local hit = qcache[raw]
  139     if hit then
```
addon/WoWFA/Core.lua:158
```
  157     if #qorder >= 64 then
  158         qcache[table.remove(qorder, 1)] = nil
  159     end
```
addon/WoWFA/Core.lua:161
```
  160     qorder[#qorder + 1] = raw
  161     qcache[raw] = out
  162     return out
```
addon/WoWFA/Text.lua:553
```
  552     end
  553     local b = wcache[key]
  554     if not b or b.size ~= size then
```
addon/WoWFA/Text.lua:556
```
  555         b = { size = size, m = {} }
  556         wcache[key] = b
  557     end
```
addon/WoWFA/Text.lua:574
```
  573     local key = target or "m"
  574     local b = wcache[key]
  575     if b and b.size == size then
```
- ok: cache[: 6 hits

### collectgarbage

- ok: collectgarbage: 0 hits

### GetAddOnMemoryUsage

addon/WoWFA/Diag.lua:98
```
   97     local upd = UpdateAddOnMemoryUsage or (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage)
   98     local get = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
   99     if not (upd and get) then
```
tests/lua/wow_mock.lua:384
```
  383 function UpdateAddOnMemoryUsage() end
  384 function GetAddOnMemoryUsage() return 20480 end
  385 function CreateColor(r, g, b, a) return { r, g, b, a } end
```
- ok: GetAddOnMemoryUsage: 2 hits

### UpdateAddOnMemoryUsage

addon/WoWFA/Diag.lua:97
```
   96 local function mem()
   97     local upd = UpdateAddOnMemoryUsage or (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage)
   98     local get = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
```
tests/lua/wow_mock.lua:383
```
  382 function GetTalentInfo() return "Improved Aspect of the Hawk" end
  383 function UpdateAddOnMemoryUsage() end
  384 function GetAddOnMemoryUsage() return 20480 end
```
- ok: UpdateAddOnMemoryUsage: 2 hits
