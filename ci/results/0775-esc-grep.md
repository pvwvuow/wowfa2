## task 0775-esc-grep (script)

**GREEN**


### UISpecialFrames

addon/WoWFA/Core.lua:167
```
  165 -- 1.1.6 taint, the real cause (the owner's level-2 taint.log: "Execution tainted by WoWFA while
  166 -- reading global WoWFAF_Panel - UIParentPanelManager.lua:1109"): a frame name put in
  167 -- UISpecialFrames is a global WoWFA wrote, and the game's panel manager reads every name in that
  168 -- list on Esc and when a game window opens. From there the action bar layout ran tainted
  169 -- (MultiBarBottomLeft.snappedToFrame) and the bars were blocked in combat. So NO WoWFA frame is
```
addon/WoWFA/Core.lua:170
```
  168 -- list on Esc and when a game window opens. From there the action bar layout ran tainted
  169 -- (MultiBarBottomLeft.snappedToFrame) and the bars were blocked in combat. So NO WoWFA frame is
  170 -- in UISpecialFrames: the frame takes Esc itself. Out of combat it keeps the key (the game menu
  171 -- does not open too); in combat it only closes and the key goes on to the game, because
  172 -- SetPropagateKeyboardInput is protected there.
```
addon/WoWFA/Modules/Quests.lua:117
```
  115     UI.Glass(pane)
  116     -- ESC closes the pane (inbox/29 B)
  117     F.EscClose(pane) -- never UISpecialFrames (taint, see Core)
  118     pane.title = UI.Text(pane, 15, C.gold)
  119     pane.title:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -PAD, -12)
```
addon/WoWFA/Panel.lua:880
```
  878     panel:SetScale(F.db.scale or 1)
  879     UI.Glass(panel, 0.97)
  880     if UISpecialFrames then
  881         F.EscClose(panel) -- Esc closes it (never UISpecialFrames: taint, see Core)
  882     end
```
addon/WoWFA/Panel.lua:881
```
  879     UI.Glass(panel, 0.97)
  880     if UISpecialFrames then
  881         F.EscClose(panel) -- Esc closes it (never UISpecialFrames: taint, see Core)
  882     end
  883 
```
tests/lua/wow_mock.lua:262
```
  260 MinimapZoneTextButton = new("Button", "MinimapZoneTextButton")
  261 DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) print("CHAT: " .. m:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end }
  262 UISpecialFrames = {}
  263 SlashCmdList = {}
  264 function GameTooltip.SetTalent() end
```
tests/run.lua:727
```
  725     end
  726     local esc = false
  727     for _, n in ipairs(UISpecialFrames) do
  728         if n == "WoWFAF_Panel" then
  729             esc = true
```
tests/run.lua:732
```
  730         end
  731     end
  732     check("panel closes on Esc by its own key, never UISpecialFrames (taint)", (not esc) and F.PanelFrame().wfaEsc == true)
  733 do
  734     local hit = false
```
tests/run.lua:735
```
  733 do
  734     local hit = false
  735     for _, n in ipairs(UISpecialFrames) do
  736         if type(n) == "string" and string.find(n, "^WoWFA") then
  737             hit = true
```
tests/run.lua:740
```
  738         end
  739     end
  740     check("no WoWFA frame name in UISpecialFrames (the panel manager reads them: taint)", not hit)
  741     local pf = F.PanelFrame()
  742     local was = pf:IsShown()
```
- ok: UISpecialFrames: 10 hits

### EscClose

addon/WoWFA/Core.lua:173
```
  171 -- does not open too); in combat it only closes and the key goes on to the game, because
  172 -- SetPropagateKeyboardInput is protected there.
  173 function F.EscClose(f)
  174     if not f or f.wfaEsc then
  175         return
```
addon/WoWFA/Modules/Beacon.lua:457
```
  455     solid(menu)
  456     UI.Glass(menu, 0.97)
  457     F.EscClose(menu)
  458     menu:SetScript("OnHide", function()
  459         if catcher then
```
addon/WoWFA/Modules/Beacon.lua:551
```
  549     solid(f)
  550     UI.Glass(f, 0.97)
  551     F.EscClose(f)
  552     local x = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  553     x:SetSize(24, 24)
```
addon/WoWFA/Modules/Beacon.lua:658
```
  656     solid(f)
  657     UI.Glass(f, 0.97)
  658     F.EscClose(f) -- Esc = not now
  659     f.title = UI.Text(f, 16, C.gold)
  660     f.title:SetPoint("TOPRIGHT", f, "TOPRIGHT", -18, -16)
```
addon/WoWFA/Modules/Quests.lua:117
```
  115     UI.Glass(pane)
  116     -- ESC closes the pane (inbox/29 B)
  117     F.EscClose(pane) -- never UISpecialFrames (taint, see Core)
  118     pane.title = UI.Text(pane, 15, C.gold)
  119     pane.title:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -PAD, -12)
```
addon/WoWFA/Panel.lua:881
```
  879     UI.Glass(panel, 0.97)
  880     if UISpecialFrames then
  881         F.EscClose(panel) -- Esc closes it (never UISpecialFrames: taint, see Core)
  882     end
  883 
```
- ok: EscClose: 6 hits
