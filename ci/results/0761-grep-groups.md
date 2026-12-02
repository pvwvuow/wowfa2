## task 0761-grep-groups (script)

**GREEN**


### lists 7 groups

tests/run.lua:900
```
  884     F.OpenPanel("game")
  885     check("new tag: opening the page hides the pill for good", pill0 ~= nil and not pill0:IsShown() and F.db.newSeen and F.db.newSeen.game == "1.2.2")
  886     local PF = F.PanelFrame()
  887     check("gameui: the switch is on the game windows page", PF and PF.gameUi ~= nil)
  888     if PF and PF.gameUi then
  889         Click(PF.gameUi)
  890         check("gameui: the switch turns it off", F.db.gameUi == false)
  891         Click(PF.gameUi)
  892         check("gameui: and on again", F.db.gameUi == true)
  893         PF:Hide()
  894     end
  895 end)
  896 check("gameui tests ran", okGu, errGu)
  897 -- ------------------------------------------------------------------ 1.2.0: window groups, combat watch
  898 local okGg, errGg = pcall(function()
  899     local G = F.GameUI
  900     check("groups: the module lists 7 groups", type(G.Groups) == "table" and #G.Groups == 7, G.Groups and #G.Groups)
  901     check("groups: the auction house is switched off for now", G.GroupOn("ah") == false)
  902     local h = CreateFrame("Frame", "ZzGroupHost", UIParent)
  903     local a = h:CreateFontString(nil, "OVERLAY")
  904     a:SetText("Reputation")
  905     check("groups: all on by default", G.GroupOn("char") == true and G.GroupOn("bags") == true)
  906     check("groups: a window of an enabled group turns Persian", G.Try(a, "CharacterFrame") == true and non_ascii(a:GetText()), a:GetText())
  907     G.SetGroup("char", false)
  908     check("groups: switching a group off puts its English back at once", a:GetText() == "Reputation" and G.GroupOn("char") == false, a:GetText())
  909     local b = h:CreateFontString(nil, "OVERLAY")
  910     b:SetText("Reputation")
  911     check("groups: an off group stays English", G.Try(b, "CharacterFrame") == false and b:GetText() == "Reputation", b:GetText())
  912     local c = h:CreateFontString(nil, "OVERLAY")
  913     c:SetText("Bank")
  914     check("groups: another group is not affected", G.Try(c, "BankFrame") == true and non_ascii(c:GetText()), c:GetText())
  915     G.SetGroup("char", true)
  916     check("groups: back on", G.GroupOn("char") == true and G.Try(b, "CharacterFrame") == true and non_ascii(b:GetText()), b:GetText())
```
- ok: lists 7 groups: 1 hits

### hides the pill for good

tests/run.lua:885
```
  869     check("gameui: the text written in combat is swapped after it", non_ascii(cb:GetText()), cb:GetText())
  870     F.db.gameUi = false
  871     F:Fire("options", "gameUi")
  872     check("gameui: off puts the English back", fs:GetText() == "Skills" and pg:GetText() == "Page 3" and col:GetText() == "Strength:",
  873         tostring(fs:GetText()) .. " / " .. tostring(pg:GetText()) .. " / " .. tostring(col:GetText()))
  874     check("gameui: off puts the game font back", (fs._font or ""):find("Vazirmatn") == nil, fs._font)
  875     fs:SetText("Reputation")
  876     check("gameui: off = the game's writes stay English", fs:GetText() == "Reputation", fs:GetText())
  877     F.db.gameUi = nil
  878     F:Fire("options", "gameUi")
  879     -- 1.2.0: the New pill of the game page shows until the page is opened once
  880     F.OpenPanel("spellbook")
  881     local pf0 = F.PanelFrame()
  882     local pill0 = pf0 and pf0.nav and pf0.nav.game and pf0.nav.game.newPill
  883     check("new tag: the game page has its pill in the side menu until it is opened", pill0 ~= nil and pill0:IsShown())
  884     F.OpenPanel("game")
  885     check("new tag: opening the page hides the pill for good", pill0 ~= nil and not pill0:IsShown() and F.db.newSeen and F.db.newSeen.game == "1.2.2")
  886     local PF = F.PanelFrame()
  887     check("gameui: the switch is on the game windows page", PF and PF.gameUi ~= nil)
  888     if PF and PF.gameUi then
  889         Click(PF.gameUi)
  890         check("gameui: the switch turns it off", F.db.gameUi == false)
  891         Click(PF.gameUi)
  892         check("gameui: and on again", F.db.gameUi == true)
  893         PF:Hide()
  894     end
  895 end)
  896 check("gameui tests ran", okGu, errGu)
  897 -- ------------------------------------------------------------------ 1.2.0: window groups, combat watch
  898 local okGg, errGg = pcall(function()
  899     local G = F.GameUI
  900     check("groups: the module lists 7 groups", type(G.Groups) == "table" and #G.Groups == 7, G.Groups and #G.Groups)
  901     check("groups: the auction house is switched off for now", G.GroupOn("ah") == false)
```
- ok: hides the pill for good: 1 hits

### module lists

tests/run.lua:900
```
  884     F.OpenPanel("game")
  885     check("new tag: opening the page hides the pill for good", pill0 ~= nil and not pill0:IsShown() and F.db.newSeen and F.db.newSeen.game == "1.2.2")
  886     local PF = F.PanelFrame()
  887     check("gameui: the switch is on the game windows page", PF and PF.gameUi ~= nil)
  888     if PF and PF.gameUi then
  889         Click(PF.gameUi)
  890         check("gameui: the switch turns it off", F.db.gameUi == false)
  891         Click(PF.gameUi)
  892         check("gameui: and on again", F.db.gameUi == true)
  893         PF:Hide()
  894     end
  895 end)
  896 check("gameui tests ran", okGu, errGu)
  897 -- ------------------------------------------------------------------ 1.2.0: window groups, combat watch
  898 local okGg, errGg = pcall(function()
  899     local G = F.GameUI
  900     check("groups: the module lists 7 groups", type(G.Groups) == "table" and #G.Groups == 7, G.Groups and #G.Groups)
  901     check("groups: the auction house is switched off for now", G.GroupOn("ah") == false)
  902     local h = CreateFrame("Frame", "ZzGroupHost", UIParent)
  903     local a = h:CreateFontString(nil, "OVERLAY")
  904     a:SetText("Reputation")
  905     check("groups: all on by default", G.GroupOn("char") == true and G.GroupOn("bags") == true)
  906     check("groups: a window of an enabled group turns Persian", G.Try(a, "CharacterFrame") == true and non_ascii(a:GetText()), a:GetText())
  907     G.SetGroup("char", false)
  908     check("groups: switching a group off puts its English back at once", a:GetText() == "Reputation" and G.GroupOn("char") == false, a:GetText())
  909     local b = h:CreateFontString(nil, "OVERLAY")
  910     b:SetText("Reputation")
  911     check("groups: an off group stays English", G.Try(b, "CharacterFrame") == false and b:GetText() == "Reputation", b:GetText())
  912     local c = h:CreateFontString(nil, "OVERLAY")
  913     c:SetText("Bank")
  914     check("groups: another group is not affected", G.Try(c, "BankFrame") == true and non_ascii(c:GetText()), c:GetText())
  915     G.SetGroup("char", true)
  916     check("groups: back on", G.GroupOn("char") == true and G.Try(b, "CharacterFrame") == true and non_ascii(b:GetText()), b:GetText())
```
- ok: module lists: 1 hits
