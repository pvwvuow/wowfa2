## task 0631-voice-english (script)

**RED**


### step 1: patch_src


### ops

- ok: #1 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #2 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #3 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #4 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #5 tools/dub-addon/WoWFA_VoiceTest/WoWFA_VoiceTest.toc: 1 replaced
- ok: 2 files written: tools/dub-addon/WoWFA_VoiceTest/Voice.lua, tools/dub-addon/WoWFA_VoiceTest/WoWFA_VoiceTest.toc

### step 2: lua_run


### lua5.1 tools/dub-addon/test_voice_en.lua

- ok: ok: login mutes the dub line and the line without a dub
- ok: ok: nothing else is muted
- ok: ok: a dubbed line plays the Persian file: D\1.ogg
- FAIL: FAIL: a line without a dub plays the game's own sound: nil
- FAIL: FAIL: that sound was unmuted first
- FAIL: FAIL: and muted again after a while
- ok: ok: unknown model, guessed group: the game's own sound plays: 1
- ok: ok: unknown model, one group: Persian plays: D\1.ogg
- ok: ok: unknown creature, no model: nothing played
- ok: ok: without UnmuteSoundFile only the dubbed original is muted
- ok: ok: without UnmuteSoundFile only a dub is picked: D\1.ogg
- FAIL: FAILED 3
- FAIL: exit code 1

### step 3: lua_run


### lua5.1 tools/dub-addon/test_voice.lua

- ok: ok: 13 dubbed groups (13)
- ok: ok: creatures mapped: 1322
- ok: ok: error voice data present
- login: |cfff0c75eWoWFA voice|r v0.5.0 loaded: 0 named NPC, 13 voice groups, 1322 creatures, 438 original sounds muted, model check on (/wfv) | |cfff0c75eWoWFA voice|r own voice (troll m): ON for this character, 24 error kinds
- ok: ok: UI_ERROR_MESSAGE registered
- ok: ok: own voice on for a male troll
- ok: ok: originals muted: 438
- ok: ok: Not enough mana. -> nomana Interface\AddOns\WoWFA_VoiceTest\voice\543208.ogg
- ok: ok: Not enough rage. -> norage Interface\AddOns\WoWFA_VoiceTest\voice\543195.ogg
- ok: ok: Out of range. -> outofrange Interface\AddOns\WoWFA_VoiceTest\voice\543222.ogg
- ok: ok: You are too far away to loot that corpse. -> loottoofar Interface\AddOns\WoWFA_VoiceTest\voice\543193.ogg
- ok: ok: Inventory is full. -> inventoryfull Interface\AddOns\WoWFA_VoiceTest\voice\543215.ogg
- ok: ok: Spell is not ready yet. -> spellcooldown Interface\AddOns\WoWFA_VoiceTest\voice\543166.ogg
- ok: ok: You have no target. -> genericnotarget Interface\AddOns\WoWFA_VoiceTest\voice\543190.ogg
- ok: ok: Not enough money. -> notenoughmoney Interface\AddOns\WoWFA_VoiceTest\voice\543212.ogg
- ok: ok: unrelated error plays nothing
- ok: ok: same error twice in a second plays once
- ok: ok: text as the only argument
- ok: ok: greeting plays for a dwarf NPC: Interface\AddOns\WoWFA_VoiceTest\voice\547870.ogg
- ok: ok: own voice off for a human
- ok: ok: no error voice for a human
- ALL OK
