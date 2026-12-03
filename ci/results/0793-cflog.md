## task 0793-cflog (script)

**GREEN**


### Runs

- 47070589109 2026-12-03T08:52:57Z completed/failure release
- 46806906125 2026-12-02T04:02:02Z completed/success release
- 46573011011 2026-12-01T04:03:45Z completed/success release
- 46383471450 2026-11-30T08:38:43Z completed/success release

### What run 47070589109 printed

```
[Check settings] ^[[36;1m[ "$ok" = 1 ]^[[0m
[Check settings] shell: /usr/bin/bash -e {0}
[Check settings] env:
[Check settings]   CF_API_KEY: ***
[Check settings]   P1: 
[Check settings]   P2: 1764059
[Check settings] project id variable: <none> / old CF_PROJECT_ID: 1764059
[Download the release zip] ﻿2026-12-03T08:53:01.5694168Z ##[group]Run gh release download "$TAG" --repo "$GITHUB_REPOSITORY" --pattern 'WoWFA-*.zip' --dir .
[Download the release zip] ^[[36;1mgh release download "$TAG" --repo "$GITHUB_REPOSITORY" --pattern 'WoWFA-*.zip' --dir .^[[0m
[Download the release zip] ^[[36;1mgh release view "$TAG" --repo "$GITHUB_REPOSITORY" --json body --jq .body > notes.md^[[0m
[Download the release zip] ^[[36;1mls -l WoWFA-*.zip^[[0m
[Download the release zip] shell: /usr/bin/bash -e {0}
[Download the release zip] env:
[Download the release zip]   GH_TOKEN: ***
[Download the release zip]   TAG: forever-v1.2.2.789-beta
[Download the release zip] -rw-r--r-- 1 runner runner 4007244 Dec  3 08:53 WoWFA-1.2.2.789-beta.zip
[Upload to CurseForge] ﻿2026-12-03T08:53:02.7567447Z ##[group]Run set -uo pipefail
[Upload to CurseForge] ^[[36;1mset -uo pipefail^[[0m
[Upload to CurseForge] ^[[36;1mget() {^[[0m
[Upload to CurseForge] ^[[36;1m  code=$(curl -sS -o "$2" -w '%{http_code}' -H "X-Api-Token: $CF_API_KEY" "$1")^[[0m
[Upload to CurseForge] ^[[36;1m  echo "GET $1 -> HTTP $code"^[[0m
[Upload to CurseForge] ^[[36;1m  case "$code" in 2*) ;; *) head -c 600 "$2"; echo; echo "::error::CurseForge refused the API token (HTTP $code): make a new token at https://legacy.curseforge.com/account/api-tokens and put it in CF_API_KEY"; exit 1 ;; esac^[[0m
[Upload to CurseForge] ^[[36;1m}^[[0m
[Upload to CurseForge] ^[[36;1mget https://wow.curseforge.com/api/game/versions versions.json^[[0m
[Upload to CurseForge] ^[[36;1mget https://wow.curseforge.com/api/game/version-types types.json^[[0m
[Upload to CurseForge] ^[[36;1mGV=$(python3 - <<'PY'^[[0m
[Upload to CurseForge] ^[[36;1mimport json, os, sys^[[0m
[Upload to CurseForge] ^[[36;1mvs = json.load(open("versions.json"))^[[0m
[Upload to CurseForge] ^[[36;1mts = json.load(open("types.json"))^[[0m
[Upload to CurseForge] ^[[36;1mwant = os.environ.get("CF_GAME_VERSION", "").strip()^[[0m
[Upload to CurseForge] ^[[36;1mif want:^[[0m
[Upload to CurseForge] ^[[36;1m    ok = [v for v in vs if v.get("name") == want]^[[0m
[Upload to CurseForge] ^[[36;1m    if not ok:^[[0m
[Upload to CurseForge] ^[[36;1m        sys.stderr.write("::error::CF_GAME_VERSION %r is not a CurseForge version\n" % want)^[[0m
[Upload to CurseForge] ^[[36;1melse:^[[0m
[Upload to CurseForge] ^[[36;1m    slug = os.environ.get("CF_GAME_TYPE", "").strip() or "wow-forever"^[[0m
[Upload to CurseForge] ^[[36;1m    tids = [t["id"] for t in ts if t.get("slug") == slug]^[[0m
[Upload to CurseForge] ^[[36;1m    if not tids:^[[0m
[Upload to CurseForge] ^[[36;1m        sys.stderr.write("::error::flavour %r not found; set CF_GAME_TYPE to one of: %s\n"^[[0m
[Upload to CurseForge] ^[[36;1m                         % (slug, ", ".join(sorted(t.get("slug", "") for t in ts))))^[[0m
[Upload to CurseForge] ^[[36;1m    ok = sorted([v for v in vs if v.get("gameVersionTypeID") in tids], key=lambda v: v["id"])[-1:]^[[0m
[Upload to CurseForge] ^[[36;1mif ok:^[[0m
[Upload to CurseForge] ^[[36;1m    sys.stderr.write("game version: %s (id %s)\n" % (ok[0].get("name"), ok[0]["id"]))^[[0m
[Upload to CurseForge] ^[[36;1m    print(ok[0]["id"])^[[0m
[Upload to CurseForge] ^[[36;1mPY^[[0m
[Upload to CurseForge] ^[[36;1m)^[[0m
[Upload to CurseForge] ^[[36;1m[ -n "$GV" ] || { echo "::error::no CurseForge game version found"; exit 1; }^[[0m
[Upload to CurseForge] ^[[36;1mREL="${CF_RELEASE_TYPE:-release}"  # the owner: users must get it by default, so CurseForge type release^[[0m
[Upload to CurseForge] ^[[36;1mZIP=$(ls WoWFA-*.zip | head -n1)^[[0m
[Upload to CurseForge] ^[[36;1mNAME="wowfarsi-forever-${TAG#forever-v}.zip"^[[0m
[Upload to CurseForge] ^[[36;1mcp "$ZIP" "$NAME"^[[0m
[Upload to CurseForge] ^[[36;1mZIP="$NAME"^[[0m
[Upload to CurseForge] ^[[36;1mMETA=$(GV="$GV" REL="$REL" python3 -c 'import json,os; print(json.dumps({"changelog": open("notes.md").read(), "changelogType": "markdown", "displayName": "wowfarsi-forever-" + os.environ["TAG"].replace("forever-v", "", 1), "gameVersions": [int(os.environ["GV"])], "releaseType": os.environ["REL"]}))')^[[0m
[Upload to CurseForge] ^[[36;1mcode=$(curl -sS -o resp.json -w '%{http_code}' -X POST -H "X-Api-Token: $CF_API_KEY" \^[[0m
[Upload to CurseForge] ^[[36;1m  -F "metadata=$META" -F "file=@$ZIP" \^[[0m
[Upload to CurseForge] ^[[36;1m  "https://wow.curseforge.com/api/projects/$CF_PROJECT_ID/upload-file")^[[0m
[Upload to CurseForge] ^[[36;1mecho "upload to project $CF_PROJECT_ID -> HTTP $code"^[[0m
[Upload to CurseForge] ^[[36;1mcat resp.json; echo^[[0m
[Upload to CurseForge] ^[[36;1mcase "$code" in^[[0m
[Upload to CurseForge] ^[[36;1m  2*) echo "uploaded $ZIP as $REL" ;;^[[0m
[Upload to CurseForge] ^[[36;1m  403) echo "::error::HTTP 403: the token's account is not an author of project $CF_PROJECT_ID, or the project id is wrong"; exit 1 ;;^[[0m
[Upload to CurseForge] ^[[36;1m  404) echo "::error::HTTP 404: project $CF_PROJECT_ID not found (check CF_FOREVER_PROJECT_ID)"; exit 1 ;;^[[0m
[Upload to CurseForge] ^[[36;1m  *) echo "::error::CurseForge upload failed (HTTP $code), see the response above"; exit 1 ;;^[[0m
[Upload to CurseForge] ^[[36;1mesac^[[0m
[Upload to CurseForge] shell: /usr/bin/bash -e {0}
[Upload to CurseForge] env:
[Upload to CurseForge]   CF_API_KEY: ***
[Upload to CurseForge]   CF_PROJECT_ID: 1764059
[Upload to CurseForge]   CF_GAME_VERSION: 
[Upload to CurseForge]   CF_GAME_TYPE: wow-forever
[Upload to CurseForge]   CF_RELEASE_TYPE: 
[Upload to CurseForge]   TAG: forever-v1.2.2.789-beta
[Upload to CurseForge] GET https://wow.curseforge.com/api/game/versions -> HTTP 200
[Upload to CurseForge] GET https://wow.curseforge.com/api/game/version-types -> HTTP 200
[Upload to CurseForge] game version: 1.60.1 (id 17053)
[Upload to CurseForge] upload to project 1764059 -> HTTP 400
[Upload to CurseForge] {"errorCode":1002,"errorMessage":"Error in field 'metadata':\nInvalid JSON."}
[Upload to CurseForge] ##[error]CurseForge upload failed (HTTP 400), see the response above
[Upload to CurseForge] ##[error]Process completed with exit code 1.
[Complete job] ﻿2026-12-03T08:53:04.4430909Z Cleaning up orphan processes
```
- ok: read 4 runs
