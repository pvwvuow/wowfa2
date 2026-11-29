## task 0633-voice-test (script)

**GREEN**


### step 1: patch_src


### ops

- ok: #1 tools/dub-addon/test_voice_en.lua: 1 replaced
- ok: 1 files written: tools/dub-addon/test_voice_en.lua

### step 2: lua_run


### lua5.1 tools/dub-addon/test_voice_en.lua

- ok: ok: login mutes the dub line and the line without a dub
- ok: ok: nothing else is muted
- ok: ok: a dubbed line plays the Persian file: D\1.ogg
- ok: ok: a line without a dub plays the game's own sound: 2
- ok: ok: that sound was unmuted first
- ok: ok: and muted again after a while
- ok: ok: unknown model, guessed group: the game's own sound plays: 1
- ok: ok: unknown model, one group: Persian plays: D\1.ogg
- ok: ok: unknown creature, no model: nothing played
- ok: ok: without UnmuteSoundFile only the dubbed original is muted
- ok: ok: without UnmuteSoundFile only a dub is picked: D\1.ogg
- ALL OK
