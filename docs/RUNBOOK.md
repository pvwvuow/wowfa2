# RUNBOOK: the report loop for any AI agent (30 Nov 2026)

Read this first. It is the one current hand-off. The older wow-ops docs (Z_BOOT, AGENT_HANDOFF,
BRAIN_HANDOFF) describe the v0 system with the Z build host and are obsolete. docs/ARCHITECTURE.md
explains why the repo looks the way it does; this file explains how to run it day to day.

**Goal of the loop:** players send reports from wowfarsi.ir/report, you find what is still English,
translate it in good Persian, ship it in a DRAFT release, and the owner tests it in game.
**You never publish a release by yourself.** Publishing needs the owner's word "release".

## 0. What you need before you start
- GitHub write access (contents + pull requests) to `pvwvuow/wowfa2`, `pvwvuow/wow` (private site
  source), `pvwvuow/wowfarsiir` (public site) and read access to `pvwvuow/wowheadFA` (report archive),
  `pvwvuow/wowfarsi-addon` (releases). The CI bot token is a repo secret (`WOWFA_BOT_TOKEN`); you
  never see it and never need it.
- You cannot push to `.github/`. Do not try. All logic lives in `tools/`.
- wowfa2 is a PUBLIC repo (the private CI quota ran out). Never write a secret, a player name, an
  account name or the owner's real name/login/chat id into it, into a report, or into a commit message.
- Talk to the owner in Persian: short, casual, no em or en dashes. End a status with the newest draft link.

## 1. The loop in one screen
1. **Intake**: read new reports (section 2).
2. **Gap check**: task `report_gaps` lists which report lines are still English on main (section 3).
3. **Translate**: task `add_names` (names, templates) or `edit` (Lua) or `fix` (data rows) (section 4).
4. **Merge** each task PR after its report and CI are green (section 5).
5. **Draft**: task `release` builds a DRAFT in `pvwvuow/wowfarsi-addon` (section 6).
6. Tell the owner what changed and give the draft link. Stop. Wait for his in-game test.
7. Only when he says "release" (or "ریلیز"): publish task (section 7).

## 2. Intake: where reports come from
- The site form sends a report as ntfy messages. Each message starts `WFR1 <id> <i>/<n>`; join the
  parts in order. The topic name is the constant `TOPIC` in `tools/wfa/credits.py`.
  Read it with the raw endpoint, which works: `https://ntfy.sh/<TOPIC>/raw?poll=1&since=12h`
  (the `/json` endpoint has returned 500). ntfy keeps only 12 hours.
- A collector copies them to the archive `pvwvuow/wowheadFA`, `data/wowfa_reports/<yyyymmdd>-web-<id>.txt`,
  roughly hourly. Anything older than 12 h is only there. Each file has an `at: <UTC>` line.
- Report body: status lines `kind :: English text :: context :: xN` joined by ` ;; ` (xN = how many
  times it was seen), a WoWFA_Harvest block with quoted texts, and sometimes an
  `**Account:** @name (ref <id>)` line. Kinds `combat, combatskip, trace, perf, mem, taint, cpu, err`
  are diagnostics, not text.
- Lines cut at about 295 characters (marked `[CUT]` by report_gaps) cannot be translated. Skip them.
- Lines with a player's name inside are never put in data. Skip them.
- Other intake: owner pastes a status line or a screenshot in chat. Treat a pasted status line as
  "what is still English?" and run `report_gaps`-like checks with `have`.

## 3. Tasks: how every job runs
A task is a JSON file `ci/tasks/<NNNN>-<name>.json` = `{"id": "<NNNN>-<name>", "kind": "...", "why": "...", "args": {...}}`.
`id` must equal the file name. NNNN = the next free number (look at `ci/tasks/`; the last one on
30 Nov was 0732). Push the file to `main` (this is the one thing that goes straight to main): the
`tasks` workflow runs it on a GitHub runner (3 to 5 minutes), pushes branch `task/<id>`, and opens a PR
whose body is the report. The report is also `ci/results/<id>.md`. Read the PR body, not just the status.
`onto: "<branch>"` runs the task on that branch instead and comments on its PR.

Kinds: `script` (runs `tools/wfa/jobs/<module>.py`, `args.args` is passed in), `fix` (data rows),
`edit` (literal file edits, Lua too), `release`, `import`, `spells`, `migrate` (done once).
Read-only jobs (module names for kind `script`; they write nothing):
- `report_gaps` args `{"ids": ["<report id>"], "max": 400}`: lines of those reports still English on main.
- `have` args `{"items": [["npc","Name"],["spell","Name"],["tpl","Line"]]}`: which lines already exist.
- `data_peek` args `{"words": ["lower case"], "limit": 8}`: rows of the name/template tables containing a word.
- `src_grep` args `{"grep": ["text"], "ctx": 2, "limit": 60}`: grep the addon Lua. Use it to find where a line lives.
- `inbox_read`, `harvest_read`, `name_dump`, `tpl_find`, `quest_peek`: see the docstring at the top of each file.
Writing jobs: `add_names` (section 4), `credits_build` (rebuilds `docs/credits.json` and appends
  to `docs/community.json`, also done by every release).

## 4. How to translate and where a line lives
First decide where the English line lives, then choose the task:
- **A name** (NPC, spell, zone, boss, tree): table `data/names/<kind>/`. Task `add_names` with
  `args.names {"npc": {"English": "Persian"}, "spell": {...}, "zone": {...}}`. Fill-only: an existing
  row with another value is reported as a CONFLICT and not changed. Fix an existing row with kind `fix`
  op `set` (with `expect_old`) or `replace`.
- **A tooltip / buff / dialogue template** (a sentence with numbers): table `data/tpl/`. Task `add_names`
  with `args.tpl {"English line with its real numbers": "Persian with {0} {1} slots"}`. Numbers become
  slots in order of appearance. Percent: `{0}٪`.
- **A quest title or text**: quest rows are keyed by quest id (`data/quests/`). Without the id, leave it and say so.
- **A system / red alert line** (Resisted, You must choose a reward., rolls, loot, quest accepted):
  lives in Lua, not data. Alerts: `addon/WoWFA/Locale_Alerts.lua` (`{ "English", "Persian" }` rows) via
  task `edit` with exact `old`/`new`/`count`. System messages: grep with `src_grep` first
  (`Locale_*.lua`, `Modules/*.lua`). A wrong `count` fails the task and nothing is written.
- **Credit for the reporter**: automatic. Every release (and `credits_build`) rebuilds
  `docs/credits.json` (leaderboard) and appends the credited fixes to `docs/community.json`
  (the site report page total and bars), categorized by data file. Never edit either by hand
  and do not pass `args.ledger` any more: a hand row would double-count.

Persian rules (the owner is strict; he reads every draft in game):
- Natural idiom, not word-for-word. Meaning first. "time is money" is "وقت طلاست", not a calque.
- Gamer jargon stays English, never literal Persian: loot, group loot, need, greed, Poor, Common,
  Uncommon, Rare, Epic, Legendary, and similar. He repeated this.
- Locked terms live in `data/terms.json` and in markers: `{{tm:EN|fa}}` (term), `{{sp:Name}}` (spell),
  `{{npc:Name}}`, `{{zn:Name}}`. Use a marker instead of retyping a locked word. Banned spelling
  «اسپیل» (use «اسپل»), no hyphen between letters (Vazirmatn has no U+2011 glyph).
- `~` in a string becomes a ZWNJ (U+200C). Write it as `~`, `add_names` converts it.
- A line break inside an English key counts as a space.
- Do NOT copy another addon's translations; other addons are only a hint for where a line lives.
- Never guess a name of a person, place or quest. If you are not sure of a Persian name, keep English and list it.
- Persian text goes into JSON as `\uXXXX` escapes (ensure_ascii). Never push raw RTL text by hand into
  data or code: the push can corrupt it. After every push look at the commit diff stats; there must be no
  U+FFFD and every file ends with exactly one newline.

## 5. Merging
- A task PR is ready when its report says nothing red AND the CI check on the PR is finished and green
  (lint gates, floors, ratchets, generated Lua loads, tests). Then squash-merge it.
- GitHub sometimes answers 502, "Merge already in progress" or "Base branch was modified". Wait a
  minute and retry. If a PR stays stuck, close it and redo the work in a fresh task (this happened with
  PR 680; the content went out in draft 732).
- Never force-push `main`. Never edit `.github/`. Never merge a PR you have not read.
- Floors only go up, ratchets only go down. A task that lowers a floor needs a reason in `why`.
- PRs 664 and 667 (tasks 0712 and 0715) are old and still open on purpose. Do not merge them; 667 would
  overwrite newer site files.

## 6. Making a draft (this is the normal end of a round)
1. Everything for the round is merged and `main` CI is green.
2. Add `ci/tasks/<NNNN>-release<tag>.json`:
   `{"id": "...", "kind": "release", "why": "...", "args": {"notes": "<release notes>"}}`.
3. The version is `1.2.2.<NNNN>-beta` (the 4th number is the task number). The tag is `forever-v1.2.2.<NNNN>-beta`.
   Do not edit `policy.json` for this.
4. The task creates a DRAFT pre-release in `pvwvuow/wowfarsi-addon`, rebuilds `docs/credits.json`, and
   opens a PR. Merge that PR after green CI.
5. Release notes are English, honest, short: "Fixed", "New", "Still English". Name only what really changed.
   Do not claim a fix you did not verify in the data. Nothing about players.
6. Give the owner the NEWEST draft link (several drafts exist: compare the ids, take the highest task number).
   Old drafts stay as they are; do not delete any without being asked.

## 7. Publishing (only on the owner's word)
Task kind `script`, module `steps`:
`{"module": "steps", "args": {"steps": [{"module": "publish_release", "args": {"tag": "forever-v1.2.2.<N>-beta"}}, {"module": "cf_log", "args": {}}]}}`
It turns the draft into a published pre-release in wowfarsi-addon; its own workflow uploads to
CurseForge (project 1764059, game flavour wow-forever). `cf_log` shows the upload result; `cf_retry`
retries a failed upload. The last published build on 30 Nov was 1.2.2.719-beta.
If the owner has not said "release", do not run this. A silent owner is a no.

## 8. The site (wowfarsi.ir)
- Source `pvwvuow/wow` (private), public copy `pvwvuow/wowfarsiir` (GitHub Pages). The publish workflow
  is dead: push every site file to BOTH repos by hand on `main`, then list the directory and compare blob
  shas of both copies.
- UI rule: no rounded boxes, no pills, no "AI look". Only the site's own sigil style: square frames
  with corner ticks, hairlines, underline inputs, `.btn`. Persian RTL, Latin digits where the page uses them.
- Accounts and the report page use Supabase (public key in the page; do not put a service key anywhere).
  Site files: `account.html`, `report.html`, `assets/css/account.css`, `assets/js/wf-account.js`,
  `leaderboard.js`, `account.js`, `nav-menu.js`. The top nav has no "translation status" and no "Midnight"
  (removed on purpose, to come back later). Do not bring them back unasked.
- Cached HTML fools you: ask the owner for Ctrl+F5 before trusting his screenshot.
- Credits are automatic. A report with an account is credited to that account when its row got fixed;
  all anonymous reports are summed as one anonymous leaderboard entry. Nothing to do by hand.

## 9. Ask the owner first, do not decide alone
- Publishing, anything on CurseForge, deleting a release, changing the version line.
- Any site redesign or a change that shows to every visitor.
- Translating names you are not sure about, or changing an existing Persian name that is locked.
- Anything that touches secrets, tokens, repo visibility, or `.github/`.
- Anything in the "known open problems" list below that needs a design decision.

## 10. Failure classes to check before you say "done"
- English left behind: re-run `report_gaps` for the same ids after the merge; the list must shrink.
- A fix landing in the wrong layer (data row vs Lua). Grep first.
- One-word row names (Resisted, Interrupted) were once dropped by `Alerts.lua`; fixed in 730. Test one-word rows.
- Rows silently lost: floors catch it. Never lower a floor to make CI pass.
- Same name spelled two ways: `name_pairs_*` ratchet. Search with `data_peek` before adding a name.
- Wrong or missing number slot in a template: `slot` / `slot_unused` gates. Check that every `{n}` appears.
- Stale branch / PR race: always read `main` fresh before pushing; push_files can fail "not a fast forward".
- A draft whose notes promise something the data does not contain. Verify every bullet.
- Credits: `docs/credits.json` should change only through a release or `credits_build`.

## 11. Known open problems (do not claim these fixed)
- **ADDON_ACTION_BLOCKED (taint):** some players' action bars get blocked in combat. Evidence (report
  qfgrhcnsz3): `taint-first ActionButton*.action is WoWFA's value, seen after: tracker`. The tracker is
  only the last hook seen; the cause is not proven. Needs a design decision with the owner. Do not
  "fix" it by guessing.
- System messages in Lua (rolls, loot master, group leader, quest accepted/completed) still English.
- Talent tooltip block "Next Rank:" and the word "Passive" still English.
- Trainer window lines still English.
- Quest titles that need quest ids (for example Crate Expectations, A Prolific Source).
- Williden Marshal's text is cut off in the report; waiting for a full report.
- Dialogues with a player's name inside are not put in data.
- A `mana 180` line on the Trueshot Aura spellbook page: need to know where the owner sees it.
- 7 NPC dub files missing (dubbing work is a separate track; see `tools/wfa/jobs/voice_*.py`).
- Remaining site pages the owner calls messy: to be redone in the same sigil style (not started).

## 12. Quick reference
| Need | Do |
|---|---|
| New report arrived | read ntfy raw or the archive file, run `report_gaps` with its id |
| Is a line already translated? | `have` (names/templates) or `data_peek` (word) |
| Where is the English line? | `src_grep` for Lua, `data_peek` for data |
| Add Persian names / templates | `add_names` |
| One-word or alert line in Lua | `edit` on `Locale_Alerts.lua` |
| Change one existing row | `fix` with `set` + `expect_old` |
| New test build | `release` task, then give the newest draft link |
| Owner says release | publish task + `cf_log` |
| Release did not reach CurseForge | `cf_retry` (see its docstring), tell the owner |
