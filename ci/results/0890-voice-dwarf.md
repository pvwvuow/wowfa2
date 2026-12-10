## task 0890-voice-dwarf (script)

**GREEN**


### step 1: patch_src


### ops

- ok: #1 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #2 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #3 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #4 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #5 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #6 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #7 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #8 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #9 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #10 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #11 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #12 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #13 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #14 tools/dub-addon/WoWFA_VoiceTest/Voice.lua: 1 replaced
- ok: #15 tools/dub-addon/WoWFA_VoiceTest/WoWFA_VoiceTest.toc: 1 replaced
- ok: #16 tools/dub-addon/WoWFA_VoiceTest/WoWFA_VoiceTest.toc: 1 replaced
- ok: #17 tools/dub-addon/WoWFA_VoiceTest/WoWFA_VoiceTest.toc: 1 replaced
- ok: 2 files written: tools/dub-addon/WoWFA_VoiceTest/Voice.lua, tools/dub-addon/WoWFA_VoiceTest/WoWFA_VoiceTest.toc

### step 2: lua_run


### lua5.1 tools/dub-addon/test_voice.lua

- ok: ok: 13 dubbed groups (13)
- ok: ok: creatures mapped: 1322
- ok: ok: error voice data present
- login: |cfff0c75eWoWFA voice|r v0.6.0 loaded: 0 named NPC, 13 voice groups, 1322 creatures, 438 original sounds muted, model check on (/wfv) | |cfff0c75eWoWFA voice|r own voice (troll m): ON for this character, 24 error kinds, 0 emote kinds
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

### step 3: lua_run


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

### step 4: lua_run


### lua5.1 tools/dub-addon/test_voice_dwarf.lua

- ok: ok: dwarf male voice set in the data
- ok: ok: the troll set is still there
- ok: ok: both emote functions hooked
- login: |cfff0c75eWoWFA voice|r v0.6.0 loaded: 0 named NPC, 13 voice groups, 1322 creatures, 490 original sounds muted, model check on (/wfv) | |cfff0c75eWoWFA voice|r own voice (dwarf m): ON for this character, 21 error kinds, 20 emote kinds
- ok: ok: own voice on for a male dwarf
- ok: ok: original muted: choochoo 539881
- ok: ok: original muted: yawn 539879
- ok: ok: original muted: healme 540069
- ok: ok: original muted: healme 540080
- ok: ok: original muted: healme 540089
- ok: ok: original muted: incoming 540059
- ok: ok: original muted: incoming 540061
- ok: ok: original muted: help 540035
- ok: ok: original muted: help 540041
- ok: ok: original muted: flirt 540025
- ok: ok: original muted: flirt 540029
- ok: ok: original muted: flirt 540045
- ok: ok: original muted: flirt 540051
- ok: ok: original muted: flirt 540052
- ok: ok: original muted: flirt 540086
- ok: ok: original muted: congratulations 540039
- ok: ok: original muted: congratulations 540042
- ok: ok: original muted: congratulations 540058
- ok: ok: original muted: congratulations 540063
- ok: ok: original muted: congratulations 540065
- ok: ok: original muted: followme 540043
- ok: ok: original muted: followme 540053
- ok: ok: original muted: followme 540057
- ok: ok: original muted: chicken 539884
- ok: ok: original muted: sigh 539873
- ok: ok: original muted: no 540040
- ok: ok: original muted: no 540054
- ok: ok: original muted: no 540056
- ok: ok: original muted: no 540074
- ok: ok: original muted: openfire 540048
- ok: ok: original muted: openfire 540064
- ok: ok: original muted: yourewelcome 540026
- ok: ok: original muted: yourewelcome 540038
- ok: ok: original muted: yourewelcome 540078
- ok: ok: original muted: yes 540022
- ok: ok: original muted: yes 540044
- ok: ok: original muted: yes 540047
- ok: ok: original muted: yes 540062
- ok: ok: original muted: thankyou 540028
- ok: ok: original muted: thankyou 540034
- ok: ok: original muted: thankyou 540075
- ok: ok: original muted: thankyou 540091
- ok: ok: original muted: flee 540037
- ok: ok: original muted: flee 540079
- ok: ok: original muted: flee 540081
- ok: ok: original muted: waithere 540023
- ok: ok: original muted: waithere 540031
- ok: ok: original muted: waithere 540060
- ok: ok: original muted: outofmana 540027
- ok: ok: original muted: outofmana 540066
- ok: ok: original muted: hello 540072
- ok: ok: original muted: hello 540073
- ok: ok: original muted: hello 540077
- ok: ok: original muted: hello 540082
- ok: ok: original muted: goodbye 540033
- ok: ok: original muted: goodbye 540071
- ok: ok: original muted: goodbye 540090
- ok: ok: /train plays one choochoo dub: Interface\AddOns\WoWFA_VoiceTest\voice\539881.ogg (1)
- ok: ok: /follow plays one followme dub: Interface\AddOns\WoWFA_VoiceTest\voice\540053.ogg (1)
- ok: ok: /healme plays one healme dub: Interface\AddOns\WoWFA_VoiceTest\voice\540080.ogg (1)
- ok: ok: /thank plays one thankyou dub: Interface\AddOns\WoWFA_VoiceTest\voice\540091.ogg (1)
- ok: ok: /hello plays one hello dub: Interface\AddOns\WoWFA_VoiceTest\voice\540082.ogg (1)
- ok: ok: /yes plays one yes dub: Interface\AddOns\WoWFA_VoiceTest\voice\540022.ogg (1)
- ok: ok: /flee plays one flee dub: Interface\AddOns\WoWFA_VoiceTest\voice\540037.ogg (1)
- ok: ok: /flirt plays one flirt dub: Interface\AddOns\WoWFA_VoiceTest\voice\540052.ogg (1)
- ok: ok: /chicken plays one chicken dub: Interface\AddOns\WoWFA_VoiceTest\voice\539884.ogg (1)
- ok: ok: /wait plays one waithere dub: Interface\AddOns\WoWFA_VoiceTest\voice\540031.ogg (1)
- ok: ok: /welcome plays one yourewelcome dub: Interface\AddOns\WoWFA_VoiceTest\voice\540038.ogg (1)
- ok: ok: /openfire plays one openfire dub: Interface\AddOns\WoWFA_VoiceTest\voice\540048.ogg (1)
- ok: ok: /yawn plays one yawn dub: Interface\AddOns\WoWFA_VoiceTest\voice\539879.ogg (1)
- ok: ok: /helpme plays one help dub: Interface\AddOns\WoWFA_VoiceTest\voice\540041.ogg (1)
- ok: ok: /sigh plays one sigh dub: Interface\AddOns\WoWFA_VoiceTest\voice\539873.ogg (1)
- ok: ok: /incoming plays one incoming dub: Interface\AddOns\WoWFA_VoiceTest\voice\540061.ogg (1)
- ok: ok: /no plays one no dub: Interface\AddOns\WoWFA_VoiceTest\voice\540056.ogg (1)
- ok: ok: /oom plays one outofmana dub: Interface\AddOns\WoWFA_VoiceTest\voice\540066.ogg (1)
- ok: ok: /congratulate plays one congratulations dub: Interface\AddOns\WoWFA_VoiceTest\voice\540039.ogg (1)
- ok: ok: /bye plays one goodbye dub: Interface\AddOns\WoWFA_VoiceTest\voice\540071.ogg (1)
- ok: ok: lower case token works
- ok: ok: /kiss has no dub: nothing played, game voice not muted
- ok: ok: kiss original stays unmuted
- ok: ok: Not enough mana. -> dwarf nomana Interface\AddOns\WoWFA_VoiceTest\voice\539897.ogg
- ok: ok: Not enough rage. -> dwarf norage Interface\AddOns\WoWFA_VoiceTest\voice\539889.ogg
- ok: ok: Out of range. -> dwarf outofrange Interface\AddOns\WoWFA_VoiceTest\voice\539904.ogg
- ok: ok: Inventory is full. -> dwarf inventoryfull Interface\AddOns\WoWFA_VoiceTest\voice\539925.ogg
- ok: ok: Spell is not ready yet. -> dwarf spellcooldown Interface\AddOns\WoWFA_VoiceTest\voice\539945.ogg
- ok: ok: You have no target. -> dwarf genericnotarget Interface\AddOns\WoWFA_VoiceTest\voice\539900.ogg
- ok: ok: troll: troll nomana Interface\AddOns\WoWFA_VoiceTest\voice\543217.ogg
- ok: ok: troll: no dwarf emote voice
- ok: ok: female dwarf: own voice off
- ok: ok: female dwarf: nothing plays
- ALL OK
