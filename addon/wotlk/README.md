# addon/wotlk: the WotLK 3.3.5a lane (docs/WOTLK_PORT.md)

- `WoWFA.toc.in` is the lane's TOC. 3.3.5 reads only `<Folder>.toc`, so the build writes it as
  `WoWFA/WoWFA.toc` in `out/WoWFA-wotlk-<version>.zip`.
- Build rule (tools/wfa/build.py `build_flavour`): every file the TOC lists is taken from this
  folder when it exists here, otherwise from `addon/WoWFA/` (the shared code). `Data\*.lua` is
  generated from `data/` with the ids in `policy_wotlk.json` `exclude` removed.
- Files that only the 3.3.5 client needs live here (Compat.lua now; the rewritten Quests,
  Tracker, Zones, Spells in W3/W4 as `Modules/<Name>.lua`, same path as the shared file).
- `addon/WoWFA/` is never changed for this lane, so the Forever zip stays byte-identical.
- `tests/wotlk/smoke.lua` loads the lane on a 3.3.5-shaped mock. In W1 its findings are a
  worklist in the CI report, not a gate.
