## task 0808-aurelia-test2 (script)

**GREEN**


### Lua tests of pvwvuow/aurelia-emote-wheel (fix-keys-rightclick)


### sh -c sudo apt-get install -y -qq lua5.4 > /dev/null 2>&1 || true; sh ci/test.sh

- static checks ok: 258 emotes, version 1.2.3
- ok tests/t1.lua
- ok tests/t10.lua
- ok tests/t11.lua
- ok tests/t12.lua
- ok tests/t13.lua
- ok tests/t14.lua
- ok tests/t15.lua
- ok tests/t16.lua
- ok tests/t17.lua
- ok tests/t18.lua
- ok tests/t19.lua
- ok tests/t2.lua
- ok tests/t20.lua
- ok tests/t3.lua
- ok tests/t4.lua
- ok tests/t5.lua
- ok tests/t6.lua
- ok tests/t7.lua
- ok tests/t8.lua
- ok tests/t9.lua
- all tests passed

### python3 ci/release.py --dry

- version 1.2.3, project 1846425, interfaces 11509, 20506, 38002, 50504, 120105, 120107, 16001
- built dist/Aurelia-1.2.3.zip (286 files, 1479563 bytes)
- release type: release
- changelog:
- A full pass over behavior, the settings window and ease of use.
- 
- - **Custom slots and typed commands** are now sent with the game's current chat functions (the old one only exists when the game loads its deprecation fallbacks). Plain text goes straight to the chat API.
- - **Click mode:** a click anywhere on the screen uses the highlighted emote. Before, a click outside the wheel went to the game world even though an emote was highlighted. With "keep the wheel open after choosing" only clicks on the wheel count and the rest of the screen stays usable.
- - **No accidental emotes:** a wheel that opens with the cursor away from its middle (pushed in from a screen edge, or shown in the middle of the screen / at a fixed spot) waits for a small mouse movement before it highlights anything.
- - **Esc closes one thing at a time:** a menu or question first, then the wheel, then the settings window. Before, one Esc closed everything.
- - **Hold mode** also notices a released mouse button. A mouse-wheel key opens a click wheel, because it cannot be held.
- - **Wheel editor:** the text fields no longer keep the previous slot's or page's text when you click another one while typing. The command box scrolls with the cursor, the icon preview updates while you type, and the fields have the same length limits as what is saved.
- - If the game refuses an emote, you are told instead of nothing happening. Plain text of a custom slot is not sent while the game blocks add-on chat (it says so).
- - Next / previous page keys and `/aur page N` also work with a closed wheel when "Reopen on the page I used last" is off.
- - Names in non-Latin scripts show in the middle of the wheel (the fantasy font only has Latin letters) and are never cut in the middle of a letter. Characters with long names can get their own profile.
- - Long menus show small arrows when there is more to scroll.
- - Key capture ends when combat starts and no longer uses a call the game blocks in combat. Logging in during a fight: the first key is set when the fight is over.
- - `/aur wheel` and the minimap button say so when Aurelia is turned off. Damaged saved settings no longer stop the addon from loading.
- ok: ci/builds/aurelia/Aurelia-1.2.3-keys-rightclick-test.zip: 1479563 bytes
