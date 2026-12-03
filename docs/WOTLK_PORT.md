# WoWFA for WotLK 3.3.5a (Warmane): port plan (3 Dec 2026)

Status: PLAN. Nothing in this file is built yet. Read docs/RUNBOOK.md and docs/ARCHITECTURE.md first;
this file only adds the second client. The Forever lane must stay byte-identical while this is built.

## 0. Verdict
- Target: Warmane, client 3.3.5a build 12340, enUS, interface 30300, Lua 5.1, old FrameXML.
- The client never changes (Blizzard stopped at 12340), so English source is imported ONCE. The only
  moving part is Warmane's server side (quest/NPC text lives in the server DB and Warmane patches it,
  see warmane.com/changelog). That drift is caught by the normal report loop (report_gaps), not by re-imports.
- It is NOT a TOC-only port. The runtime was written for the Forever client (C_* namespaces,
  TooltipDataProcessor, Enum, ObjectiveTracker, modern map, Settings, C_NamePlate, secret values).
  3.3.5 needs its own runtime lane on top of the shared data and the shared shaper.
- data/ stays the one source of truth (rule 1). Both flavours build from it; a flavour only filters
  and adds rows, it never copies a Persian string.

## 1. What carries over as is
| Part | Why it is safe |
|---|---|
| `Shape.lua` (shaping, ZWNJ, lam-alef, bidi runs, colour escapes) | pure Lua 5.1, no utf8 lib, no goto, no `//`, no bit32. The 3.3.5 engine does no shaping and no bidi itself (LibLocaleOverride RTL source, WoWInterface t=59418), so our own shaping is required, exactly as on Forever |
| Fonts (Vazirmatn.ttf, WoWFAChat.ttf) | loaded from `Interface\\AddOns\\WoWFA\\Fonts` with SetFont; no MPQ patch. Glyph coverage of U+FB50-FEFF must be proven in game (phase 0) |
| `Locale*.lua` text tables | data only. The Options/UI tables describe Forever windows and are mostly dead weight on 3.3.5 (drop from the wotlk TOC) |
| Quest packing (`quest_record`, `quest_pack`, `\x1f` separator) | Lua 5.1 safe |
| tools/: store, lint, resolve, all gates, floors, ratchets, tasks | flavour-agnostic once policy is split (section 4) |
| Persian names (npc, zone, spell, boss, class, tree) | keyed by the normalised ENGLISH name, so every 3.3.5 name with the same English spelling hits the same row for free |

## 2. Runtime gaps (from the full file audit)
Critical, found by reading the code (not guesses):
1. `Modules/Quests.lua` `M.api()` requires `GetQuestID`. Stock 3.3.5 has no `GetQuestID`
   (documented by the 3.3.5 QuestID addon; Project Epoch backports it, Warmane is unknown). Result: the
   quest pane would stay OFF on Warmane. Fix: quest-dialog id from `D.qmap` by `F.TitleHash(GetTitleText())`,
   GetQuestID only when present.
2. `log_quest()` reads `GetQuestLogTitle` with the Classic return order
   (`title, _, _, isHeader, _, _, _, qid`). 3.3.5 returns
   `title, level, questTag, suggestedGroup, isHeader, isCollapsed, isComplete, isDaily, questID`: on 3.3.5
   the code would read suggestedGroup as isHeader and isDaily as the quest id. Silent wrong rows. Fix: a
   per-flavour accessor `F.QLogTitle(i)` returning a named table; quest id fallback = parse
   `GetQuestLink(i)` for `Hquest:(%d+)`.
3. 3.3.5 only reads `<Folder>.toc` (the `_Flavour.toc` suffix came with the Classic clients). So the
   wotlk zip ships its own `WoWFA.toc`; it can never share a zip with Forever.

Per area (A = keep, S = shim, R = rewrite for 3.3.5, X = leave out of the wotlk TOC):
| File | Plan | 3.3.5 route |
|---|---|---|
| Core.lua | S | `GetAddOnMetadata`, OnUpdate timer (fallback exists), `RegisterAddonMessagePrefix` does not exist in 3.3.5 (just `SendAddonMessage`), no compartment, no secret values, `F.TOC_INTERFACE` from policy |
| Text.lua | S | probe `GetUnboundedStringWidth`, `IsTruncated`, `GetNumLines`, `SetNonSpaceWrap`; fixed-width wrap path when missing |
| UI.lua, Panel.lua, Beacon.lua | S | local shims: `SetColorTexture` -> `SetTexture(r,g,b,a)`, `SetShown` -> Show/Hide, `SetPropagateKeyboardInput` no-op, `SetObeyStepOnDrag` no-op. Shims live in `F.Compat`, NEVER as globals (other 3.3.5 addons sniff globals like C_Timer to detect the client) |
| Quests.lua | R | gaps 1 and 2; hosts QuestFrame, QuestLogFrame (no QuestMapFrame) |
| Tracker.lua | R | WatchFrame + `WatchFrame_Update` only (3.3.5 FrameXML WatchFrame.lua); no ObjectiveTracker |
| Zones.lua | R | GetRealZoneText/GetSubZoneText, ZoneTextString, MinimapZoneText, WorldMapFrameAreaLabel; no map data providers, no NewTicker |
| Spells.lua | R | no TooltipDataProcessor/Enum/C_Spell. Hooks: `OnTooltipSetSpell`, `SetSpell`, `SetSpellBookItem` if present, `SetTalent`, `SetHyperlink`; `GameTooltip:GetSpell()` gives the id; SpellBookFrame + SpellButton_UpdateButton; PlayerTalentFrame (load-on-demand Blizzard_TalentUI) + TalentFrame_Update; talents are tab/index based |
| Auras.lua | S | `SetUnitAura/SetUnitBuff/SetUnitDebuff` only |
| Npc.lua | R | tooltip `OnTooltipSetUnit` + TargetFrame name only. 3.3.5 has no C_NamePlate: nameplates OFF in v1 |
| Dialog.lua | S | `GetGossipText`, GOSSIP_SHOW, ItemTextFrame for books |
| Sysmsg.lua, Chat.lua, Alerts.lua | S | `ChatFrame_AddMessageEventFilter` (fallback exists), UIErrorsFrame; drop BN/instance chat events; check CHAT_MSG args order |
| Taxi.lua, Font.lua, Tools.lua, Harvest.lua, CombatWatch.lua | A/S | classic paths exist |
| Bubbles.lua | X | needs C_ChatBubbles |
| Options.lua, UIDump.lua, GameUI.lua, Walk.lua, Preview.lua, Blocked.lua, Diag (secret part) | X | modern windows/settings; GameUI comes back later with a 3.3.5 window list |
| Questie.lua | later | the 3.3.5 Questie fork has other frames; audit separately |

Layout: shared files stay where they are. New files: `addon/WoWFA/Compat.lua` (F.Compat shims, loaded
first in the wotlk TOC), `addon/WoWFA/Modules/wotlk/<Name>.lua` for every R file, and
`addon/WoWFA/WoWFA_Wotlk.toc.in` (build writes it out as `WoWFA.toc`). Each module keeps
`M.api()` capability checks so a missing function turns a module off instead of erroring.

## 3. Data: what we have and what is missing
Today (policy floors): quests 5189, tpl 1732, names.npc 10251, spell 1276, zone 1178, it 20562, itn 2570,
obj 141, set 67, boss 31, tree 30, class 19.

3.3.5 English universe (sourced counts):
| Table | 3.3.5 size | Source |
|---|---|---|
| Quests | about 9.4k (one locale import touched 9,456 rows) | AzerothCore PR #1160; exact count from the import job |
| Zones (AreaTable.dbc) | 2,307 rows | AzerothCore wiki, areatable |
| Spell.dbc | 49,843 rows (most are internal effects; the player-visible part is class spells + talents + item/aura text) | WoW Toolbox 3.3.5a |
| DBC tables total | 246 | wotlkdev wiki |
| NPCs (creature_template) | no public exact count; counted by the import job | |

Important: data/quests also holds Forever-only quests (ids 99046-99196 in q0990/q0991). They must never
ship to Warmane. Quest ids below that are Blizzard ids and are the same on 3.3.5, but the TEXT of many
old quests was rewritten in 3.x, so an id match alone is not enough: the row's `h` (DJB2 of the
normalised English title) must equal the 3.3.5 English title hash, and the body texts are diffed.

Reuse estimate (to be replaced by exact numbers from job `wotlk_cov`, phase 2):
- names: high reuse. Every Classic NPC/zone/spell name spelled the same in 3.3.5 is already done.
- quests: the Classic share of the 5189 rows with an equal title hash ships as is; rows whose body text
  changed in 3.x get a wotlk overlay row. New in 3.3.5: Outland, Northrend, Death Knight, Blood Elf /
  Draenei starting zones, dailies: roughly 4,300+ quests (9.4k minus the reused classic part).
- tpl: low reuse. 3.3.5 spell tooltips are worded differently from Classic and carry WotLK ranks.
- new kinds: gossip/npc_text, broadcast_text, page_text (books), items (later, `it` is already 20k names).
Rough total: the wotlk lane needs about as much new Persian as exists today (about 2x the current data).

Where the English comes from (we store English keys and hashes only, never ship third-party text):
1. Quests, NPCs, gossip, books: AzerothCore 3.3.5 world SQL (public on GitHub; quest_template,
   quest_request_items, quest_offer_reward, creature_template, npc_text, broadcast_text, page_text),
   fetched by a CI job into `pvwvuow/wow-raw` under `wotlk/`. Licence: AGPL/GPL project; we use it as a
   reference for keys, never copy its rows into the release.
2. Spells, talents, zones, maps, skill lines: the client DBFilesClient (Spell.dbc, Talent.dbc, TalentTab.dbc,
   AreaTable.dbc, WorldMapArea.dbc, Map.dbc, SkillLine.dbc, SpellDescriptionVariables.dbc) read with a
   Python WDBC reader (header: magic, records, fields, record size, string block). The owner gives the
   enUS client MPQ files once (owner to-do, section 6).
3. Truth check: what the Warmane server really sends is captured in game by Harvest.lua and by player
   reports. Warmane is not guaranteed to equal AzerothCore, so the runtime matches by id first, then by
   title hash, and logs every miss.

Spell tooltip templates on 3.3.5: the client already expands `$s1 $d $o1 $t1 $a1 $m1`, so the tooltip line
we see has real numbers, the same as on Forever. Our `tpl` approach (numbers become `{0} {1}` slots) works
unchanged; Spell.dbc descriptions are used only to know WHICH lines exist and to pre-build keys.

Data layout change (no Persian copied):
- Rows gain an optional flavour scope: `data/flavour/forever.json` and `data/flavour/wotlk.json` list
  include/exclude id ranges per table (for example quests 99000-99999 forever only).
- Text that differs between clients goes to an overlay table `data/quests_wotlk/` keyed by quest id with
  its own `h`. Build rule: overlay row wins on wotlk; base row is used only if its `h` equals the
  3.3.5 title hash from the import.
- Names stay shared. A name that must differ per client is a lint error unless listed in the overlay.

## 4. Build, CI, release
- `policy.json` becomes `{"flavours": {"forever": {...today...}, "wotlk": {"interface": 30300,
  "game_build": "3.3.5.12340", "ship": {...}, "floors": {...}, "ratchet": {...}}}}`. Floors and ratchets
  per flavour. First step proves Forever output is byte-identical to the current zip.
- `tools/ci.py ci` loops over every flavour. The workflows already only call tools/ci.py, so NO change
  to .github is needed.
- Packaging: `out/WoWFA-forever-<v>.zip` and `out/WoWFA-wotlk-<v>.zip`, the wotlk zip root is
  `WoWFA/` with `WoWFA.toc` (Interface 30300, no AllowLoadGameType, no compartment keys, no IconTexture).
- Tests: a NEW negative mock `tests/lua/wow_mock_335.lua` that defines only the 3.3.5 API (from the
  3.3.5 FrameXML mirror github.com/wowgaming/3.3.5-interface-files and the 12340 API list) and makes any
  C_*, Enum, TooltipDataProcessor, Settings, ObjectiveTrackerFrame, QuestMapFrame, C_NamePlate access
  a test failure. The current mock defines both APIs and would hide every gap above.
- Hard-codes to lift into the flavour config: `forever-v` tag prefix (tasks.py, publish_release.py),
  `WoWFA Forever` release title, `--product forever` (raw_fetch_now.py), `1.60` build filter
  (forever_probe.py), ForeverDB credit line (wotlk TOC credits AzerothCore/TrinityCore schema docs only
  if we use them), `curseforge-forever.yml` (cf_log.py).
- Version/tag: `wotlk-v0.1.0.<task>-beta`, drafts in pvwvuow/wowfarsi-addon like Forever.
- RISK: the CurseForge workflow in wowfarsi-addon fires on a published release. Before the first wotlk
  publish, check its tag filter so a wotlk release can never upload to the Forever project 1764059.
- Distribution: GitHub release + wowfarsi.ir download page. CurseForge has a 3.3.5 game version tag, but
  that is a decision for the owner (section 7). Never an MPQ patch, never a modified client.

## 5. Phases (each ends with a draft the owner tests; nothing is published without his word)
| Phase | Content | Done when |
|---|---|---|
| W0 probe | tiny addon `WoWFA_Probe` (interface 30300): prints and saves GetBuildInfo, which of GetQuestID / GetQuestLogTitle 9th return / GetQuestLink / SetSpellBookItem / GetSpell / SetTalent exist, a glyph sheet of every Persian presentation form + ZWNJ + digits in Vazirmatn | owner sends the SavedVariables file and a screenshot |
| W1 build split | policy flavours, flavour scope files, Compat.lua, wotlk TOC, two zips, 3.3.5 negative mock, Forever byte-identical gate | CI green on both, Forever zip unchanged |
| W2 English import | jobs `wotlk_import` (AzerothCore SQL + DBC into wow-raw/wotlk) and `wotlk_cov` (exact reuse numbers per table) | report with exact counts replaces the estimates in section 3 |
| W3 MVP runtime | Core, Shape, Text, UI shims, Quests (gaps 1+2), Tracker (WatchFrame), Zones, Dialog; only reused data | first wotlk draft, owner tests on Warmane |
| W4 spells + talents | Spells/Auras for 3.3.5 hooks, Spell.dbc keyed tpl, all 10 classes incl. Death Knight | draft 2 |
| W5 translation waves | Outland, then Northrend, then DK start, dailies, gossip, books, system lines | drafts per wave |
| W6 site | wowfarsi.ir download for wotlk (sigil style), report form with a flavour field | owner OK |

## 6. Owner to-dos
- Run the W0 probe once on Warmane (any realm) and send `WTF/Account/<acc>/SavedVariables/WoWFA_Probe.lua`
  (remove the account folder name before sending; it never goes into the repo).
- Give the enUS DBC once: the files `Data/enUS/locale-enUS.MPQ` and `Data/enUS/patch-enUS*.MPQ`, or the
  extracted `DBFilesClient` folder. Not committed to a public repo; goes to private wow-raw.
- Say if the wotlk lane may use a 3.3.5 report flavour on the site.

## 7. Decisions for the owner (do not decide alone)
- CurseForge for 3.3.5 or GitHub + site only.
- Name: one addon "WoWFA" with two zips, or a separate title "WoWFA WotLK".
- Scope of v1: quests + tracker + zones + spells/talents (recommended), nameplates off.

## 8. Failure classes for this port (check before saying done)
- Forever regression: the Forever zip must stay byte-identical through W1 (gate).
- Forever-only rows (99xxx quests, Forever custom NPCs) leaking into the wotlk zip: flavour scope + a lint.
- Same id, different English text: `h` mismatch must route to the overlay, never ship the old Persian.
- Return order of old APIs (GetQuestLogTitle, GetSpellInfo, GetTalentInfo): named accessors only.
- A mock that knows modern APIs hiding a gap: negative 3.3.5 mock.
- Global polyfills breaking other 3.3.5 addons: shims stay inside F.Compat.
- Wrong TOC file name (`WoWFA_Wotlk.toc` is ignored by 3.3.5): packaging test opens the zip.
- Missing glyphs (boxes): W0 glyph sheet + the existing glyph gate on wotlk strings.
- RLM U+200F has no glyph in our font (seen on Forever): banned in wotlk strings too.
- Lua 5.1 limits on huge generated tables (constant table overflow): luac on every generated file of
  BOTH flavours; split Quests.lua by continent if needed.
- CurseForge workflow uploading a wotlk build to the Forever project.
- Claiming coverage numbers before `wotlk_cov` has counted them.

## Sources
- 3.3.5 FrameXML: https://github.com/wowgaming/3.3.5-interface-files (QuestFrame.lua, WatchFrame.lua,
  SpellBookFrame.lua, Blizzard_TalentUI)
- 3.3.5 API list (build 12340): https://octowow.st/git/lightblade/ClassicAPI/raw/tag/v1.16.0/docs/BlizzardScriptAPI_3.3.5.md
- Quest id on stock 3.3.5: https://gitea.com/disorganizedhivemind/QuestID
- GetQuestLogTitle: https://warcraft.wiki.gg/wiki/API:GetQuestLogTitle
- No shaping/bidi in the engine: https://github.com/Pimptasty/LibLocaleOverride/blob/master/LibLocaleOverride-RTL-1.0.lua
- AreaTable 2307 rows: https://www.azerothcore.org/wiki/areatable
- Spell.dbc 49,843 rows: https://isidorsson.github.io/wow-toolbox/
- 246 DBC tables: https://wotlkdev.github.io/wiki/theory/dbc
- Quest locale import 9,456 rows: https://github.com/azerothcore/azerothcore-wotlk/pull/1160
- Spell.dbc schema: https://trinitycore.info/files/DBC/335/spell
- Warmane client 3.3.5a enUS: https://www.warmane.com/download ; changelog: https://www.warmane.com/changelog
- TOC format: https://warcraft.wiki.gg/wiki/TOC_format
