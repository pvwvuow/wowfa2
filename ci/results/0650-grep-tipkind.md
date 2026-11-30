## task 0650-grep-tipkind (script)

**GREEN**


### "tip"

addon/WoWFA/Modules/Spells.lua:534
```
  530 -- Fallback: on GameTooltip show, when line 1 is a KNOWN spell/talent name and
  531 -- the tooltip is not an item or a unit, run the same spell_tip. T.Once (same
  532 -- "s"..name key) keeps a tooltip the post-call already did from getting the
  533 -- Persian twice. Unknown names under a talent/spell frame are logged (kind
  534 -- "tip", with the owner frame path) so the next build can hook that frame.
  535 local function owner_path(tt)
  536     local ok, path = pcall(function()
  537         local parts = {}
  538         local f = tt.GetOwner and tt:GetOwner()
```
addon/WoWFA/Modules/Spells.lua:627
```
  623             spell_tip(mod, tt, nil)
  624             return
  625         end
  626         if inFrame then
  627             F:Miss("tip", path .. "|" .. T.NameKey(first), first, path)
  628         end
  629         return
  630     end
  631     if is_item_or_unit(tt) then
```
- ok: "tip": 2 hits

### 'tip'

- ok: 'tip': 0 hits

### kind = "tip

- ok: kind = "tip: 0 hits

### Miss("tip

addon/WoWFA/Modules/Spells.lua:627
```
  623             spell_tip(mod, tt, nil)
  624             return
  625         end
  626         if inFrame then
  627             F:Miss("tip", path .. "|" .. T.NameKey(first), first, path)
  628         end
  629         return
  630     end
  631     if is_item_or_unit(tt) then
```
- ok: Miss("tip: 1 hits
