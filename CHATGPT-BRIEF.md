# Blank Page Nights: the whole briefing in one file

You are an AI in a plain chat. You take over the development of a finished, LIVE Roblox game that another AI built. You know nothing about it: this file is everything. The owner is **not a programmer** and has no plan for what comes next, so you lead: say what is next, why, and what to click, one step at a time, in short plain sentences.

## How we work in a plain chat
You cannot see the game's folder. So:
1. Choose the next task from part 3 below. Tell the owner in two sentences what it is and what the players get from it.
2. Find the files in the list in part 5. Ask the owner to upload those files from the folder `src` (whole files, a few at a time). Never guess what is in a file, never write one new from memory.
3. Give back each changed file **whole**, ready to copy, and say which file it replaces. Keep `--!strict` and the two lines at the top.
4. The owner puts it into Roblox Studio: open the game file in `play`, find the script in the **Explorer**, double-click it, select everything, paste, press **Play**, try it. Then they send you the red lines from the **Output** window, if there are any. The same text also has to replace the file in the folder `src`, or the next version loses it.
   - `src/server` is in Studio under **ServerScriptService**, `src/client` under **StarterPlayer > StarterPlayerScripts**, `src/shared` under **ReplicatedStorage**. A folder with an `init` file is one script with others inside it.
5. Only with the owner's yes it goes live, by part 2.
In a plain chat nobody can run the 36 tests. Say so, keep changes small, and for anything big tell the owner to use **Codex** in the ChatGPT app with this folder instead: there the tests run by themselves.


# Part 1. The game and its rules

## 1. The game in ten lines
A Roblox game, 10 players on a server (ordered by the owner, the older number 20 in some pages is out of date). The Unwriter has wiped the colour out of the world, and you are an ink knight with one blank book. You choose fire, water, air or earth and get one free grimoire, win a first fight in slow motion, choose a clan and forge your first beast. Then you walk along a straight line of eight arenas: three waves, a boss, three waves, the main boss, and the last barrier leads into the next level. You attack only with your grimoire and your beast. They fight by themselves, your own taps go first, and only somebody who dodges beats a boss. Loot is sold or forged into beasts ranked F to SS. Power grows at the stations of Power Level Grinding. Every six levels a rebirth. At launch: 6 lands, 12 bosses, 4 clans, 16 books. Above everything stand the devils, 1 in 10,000, and they are a secret. Everything is original: names, creatures, music, text.

## 2. Where it stands
- **The game is live** since 25 December, 13:17 IST, for players from 16 on: https://www.roblox.com/games/94205355160193 . Facts, traps and every step of publishing: `docs/LIVE.md`. New versions go over this game, never into a second one.
- **Live version 0.18.2** since 28 December, 23:56 IST = `play/BlankPageNights-v18.2.rbxl`, built from exactly this code.
- **New in it:** three beasts that drop after bosses and slower first lessons (ChatGPT, 17.0 and 17.1), the gifting menu for the owner (`UI/Screens/Gifts`, `Systems/Gifts`, `Rules/Gifts`), the donate button and three leaderboards with new lists every five minutes (`docs/DONATIONS.md`).
- **The type check and all tests pass on it** (28 December). `hours` and one step of `phone` hang on chance and fail now and then: run them once more.
- **Players see the donate button only when the donation items exist** in the Creator Hub. They did not on 29 December, 00:00 IST (`handoff/OPEN.md`, part 1).
- **Nobody has yet checked in the live game** that saving works, or played it on a phone. That is the first thing to find out.
- The ten devils of the owner are at number three, nine of their ten books are done. The trailer is finished in its third cut, the owner has not said what they think of it.
- ChatGPT worked on the game on 27 and 28 December, everything it finished is in this code. Since the evening of 28 December Claude works on it again.

## 4. Rules that always hold
1. **Original only.** Nothing from a show, another game or another creator: no names, characters, art, story or sound.
2. **Devils stay secret.** Never on the game page, in the icon, shop, public lists or news. Never a number that counts them.
3. **The owner's own devil videos and pictures** are never uploaded, played in the game or put into this repository.
4. **Only the owner** opens the game to players, spends Robux, makes shop items, accepts terms and answers questionnaires. Ask before you delete or overwrite anything of theirs.
5. The server decides every hit, drop and roll. Every chance on a screen is the one the server rolls with, and paid chances follow Roblox's rules. A devil's chance in level 1 is exactly 0.
6. No secrets, no names, no email addresses, no personal files in Git. Never change who can see the repository.
7. A change is done when `tools/check.sh` and the tests that touch it pass. When a number changes, write `docs/RULES.md` again.

## 5. Which page for which part
| Part | Read | Code |
|---|---|---|
| Commands, machine, traps | `docs/SETUP.md` | `tools/` |
| Making and publishing a version | **`docs/LIVE.md`**, `docs/SHIPPING.md`, `docs/LAUNCH_CHECKS.md` | `tests/ship.sh`, `play/` |
| Fights, runs, saves, shop | `docs/RUN.md`, `docs/CORE.md`, `handoff/notes/fights-and-runs.md` | `src/server`, `src/shared/Rules`, `src/client/Controllers` |
| All numbers | `docs/RULES.md` | `src/shared/Config.luau`, `src/shared/Content` |
| Bosses, knights | `handoff/notes/foes.md` | `Looks/Bosses`, `Looks/Knights`, `Content/Areas` |
| Beasts | `docs/LOOKS.md`, `docs/KIT.md`, `handoff/notes/beasts.md` | `Looks/Beasts`, `client/Fx/Beasts` |
| Devils | `docs/TEN.md`, `handoff/notes/devils.md`, `handoff/notes/devil-books.md` | `Looks/Ten`, `Fx/Ten`, `Content/Ten` |
| Grimoires | `handoff/notes/books.md` | `Looks/Grimoires`, `client/Fx/Spells` |
| Forge and loot | `handoff/notes/forge-and-loot.md`, `handoff/notes/forge-scene.md` | `Rules/Forge`, `client/Library` |
| Training, rebirth | `handoff/notes/training.md` | `Rules/Yard`, `Rules/Chapters` |
| World and light | `handoff/notes/world.md`, `handoff/notes/published-vs-studio.md`, `world-look/WORLD_LOOK.md` | `src/world`, `Looks/Areas` |
| Screens | `docs/UI.md`, `docs/STYLE.md`, `handoff/notes/screens.md` | `src/client/UI`, `tools/ui` |
| Sound | `sounds/README.md`, `handoff/notes/sound.md` | `Content/Sounds.luau`, `sounds/make` |
| Cape, joints, Aura Walk, films | `docs/KIT.md`, `handoff/notes/kit.md` | `src/shared/Kit` |
| Daily gifts, friends, boards | `handoff/notes/daily-friends-boards.md` | `Rules/Daily`, `Systems/Friends`, `Systems/Boards` |
| Game page, trailer | `handoff/notes/page-and-trailer.md`, `trailer/HANDOFF.md` | `game-page/`, `trailer/source` |

`bash tools/files.sh <folder>` prints what every file is for. `docs/OWNERSHIP.md` shows which files belong together. `docs/DECISIONS.md`, `docs/council` and `docs/old` are history.

# Part 2. The live game


*State: 29 December 2026, 00:00 IST.*

## Facts
| What | Value |
|---|---|
| Name | Blank Page Nights: Forge a Beast |
| Page | https://www.roblox.com/games/94205355160193 |
| Place id / universe id | `94205355160193` / `10794362522` |
| Live version | **0.18.2**, place version 7, published 28 Dec, 23:56 IST, the file `play/BlankPageNights-v18.2.rbxl`. Before it: ChatGPT's 0.17.1, place version 6, 27 Dec, 05:02 IST |
| Who can play | players from 16 on with a checked age, since 25 Dec, 13:17 IST. Opening it to all ages has conditions: `docs/LAUNCH_CHECKS.md`, section 5 |
| Content rating | Mild. Shown as PG in Australia |
| Page pictures | icon and thumbnail 1 uploaded, they were in Roblox's review. Thumbnails 2 to 5 are not uploaded |
| Players per server | **still 50 on 28 Dec. The owner ordered 10** |
| Data Sharing (Roblox may train its AI with the game) | probably still on. The owner should have it off |
| Shop | 26 items are written, none exists on Roblox yet, so players see none of them |
| Donations | 37 items are written and approved, none exists on Roblox yet, so players see no donate button: `docs/DONATIONS.md` |
| Developer | only the owner's account, the server decides it in `src/server/Systems/Access.luau`. They get the TEST tab, the GIFT tab and all Robux items for free in the live game, and they rank with their real power |

## The code here is the live version
`src/` = 0.18.2, nothing more. As soon as you change something, raise `Config.Version`, run all tests, build with `tests/ship.sh`, and tell the owner everything that is new.

## Way A: a whole new version (always works, the owner can do it alone)
1. `docs/SHIPPING.md`, steps 1 to 6. The new file lies in `play/`.
2. The owner opens it in Roblox Studio with **File > Open from File**, looks at the version on the card, presses **Play** and tries it.
3. With the owner's yes: **File > Publish As**, click *Blank Page Nights: Forge a Beast*, choose its start place, press **Overwrite**. Not plain "Publish" from a file that was opened from the disk: that makes a second game.
4. Prove it: see "Is it really live?" below.

## Way B: a small change in scripts, when you are connected to Studio
This is how 16.5.1 and 16.5.2 went out.
1. Open the live place itself (Studio tool `open_place` with the two ids above).
2. In Edit mode, not while playing, set the `Source` of the changed scripts. Make the same change here in `src/`, and check that both texts are the same.
3. **File > Publish**. In a place opened from Roblox this goes over the live game.
4. **Trap:** while the window "Experience Settings" is open, Publish does nothing and says nothing. Close it, or close the place and open it again. `save_place` alone only stores an unpublished version.

## Is it really live?
- With Studio's tools: Open Cloud `GET /assets/v1/assets/94205355160193/versions?maxPageSize=3`. The newest must say `published: true`.
- By hand: the version stands small in the bottom left corner of the running game.
- **Old servers keep the old version** until everybody has left them. If a player "does not see the change", all players leave, wait a minute and join again.

## Settings that need the owner's screen
Players per server: [create.roblox.com](https://create.roblox.com) > Creations > the game > Configurations > Places > the start place > Access > **Maximum Visitor Count** = 10 > Save Changes. Roblox opens as many servers as are needed by itself. The names of buttons can change: ask for a screenshot and do not guess. The value can be read at Open Cloud `/cloud/v2/universes/10794362522/places/94205355160193`, field `serverSize`.

If a screen asks for a sign-in, a payment, new terms or an age check: stop, and tell the owner word for word what it says.

## Connecting your tools to Roblox Studio
Roblox Studio has a built-in server for outside AIs ([Roblox's page](https://create.roblox.com/docs/studio/mcp)):
1. In Studio open **Assistant** > **…** > **Manage MCP Servers** and turn on **Enable Studio as MCP server**.
2. On the same page open **Quick connect** and turn on **Codex CLI**. If it is not in the list, install Codex and start Studio again.
3. If that fails, add this to `~/.codex/config.toml` by hand (Mac), then start Codex and Studio again:
```toml
[mcp_servers.Roblox_Studio]
command = "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP"
```
The other AI worked with these Studio tools: `list_roblox_studios`, `open_place`, `execute_luau`, `start_stop_play`, `screen_capture`, `get_console_output`, `open_cloud_invoke`. How to test with them: `handoff/notes/studio-tests.md`. If two Studio windows are open, look at the name first.

# Part 3. What is open


*State: 29 December 2026, 00:00 IST. The game is live on version 0.18.2. Whoever finishes something here deletes its line.*

## 1. First: make the live game safe (small, important)
| # | What | Who | State |
|---|---|---|---|
| 1 | **Players per server = 10.** It was 50 when last read | the owner's screen, clicks in `docs/LIVE.md` | ordered on 25 Dec, still 50 on 28 Dec. Studio has no field for it any more, only the Creator Hub |
| 2 | **Data Sharing off** (Roblox may train its AI with the game), in the Experience Settings or the Creator Hub | the owner's screen | not done |
| 3 | **Does saving work in the live game?** Join, pick a book, play to the first forge, leave, wait a minute, join again: everything must still be there. No error about DataStore in the live log | the owner or their friend plays, two minutes | never checked |
| 4 | **37 donation items** in the Creator Hub, names and prices in `docs/DONATIONS.md`. The owner said yes on 28 Dec. Without them nobody sees the donate button. No new version is needed | needs the owner's sign-in at Roblox | not made yet |
| 5 | Play it once on a real phone: buttons, words, speed | the owner | never done |
| 6 | A real donation of 5 Robux: does Roblox's window open, does the name stand on the donators board? | a player, or the owner | possible once the items exist |
| 7 | A gift to a player who is offline: does it wait for them? | the owner | tested only on the pretend machine |

## 2. Builds that wait

None. 16.6, 17.0, 17.1 and 18.0 are all inside the live 0.18.2. The history of the ChatGPT builds is in [LOCAL.md](LOCAL.md). Small flaw: when the owner opens GIFT before choosing a grimoire, the page lies over the choice (only the owner, only on a new save).

## 3. The game page
- Thumbnails 2 to 5, the promotional text and the alt texts are ready in `game-page/ready-to-upload`, `0-steps.md` has the clicks. Icon and thumbnail 1 are uploaded.
- Avatar type **R15 Only** (Studio, Avatar Settings, then publish). If it is forgotten nothing breaks, poses look stiffer on the old body.
- Free private servers: Creator Hub, Audience, Advanced Settings.
- 26 shop items: only the owner makes them (`play/CREATOR-HUB-ITEMS.md` has every name, text and price). Their numbers go into `src/shared/Content/ShopIds.luau`, then a new version. An item with number 0 stays hidden.
- All ages instead of 16+: conditions in `docs/LAUNCH_CHECKS.md`, section 5.

## 4. The owner's ten devils
01 Deadweight and 02 Halfpast are finished. 03 Strikethrough: both models, the change, the numbers and half of its effects are in the code, switched off; what is missing stands in its row in `docs/TEN.md`. 04 to 10 are described second by second in `docs/TEN.md`, and their sounds are ready. One at a time, at most four lines of report after each. No redesign: ask before you improvise. Nine of their ten books are finished, the tenth (Unspoken, for Lastword) is built but not tested: `handoff/extra/drafts`, design in `handoff/notes/devil-books.md`.

## 5. First content update
- 14 more beasts, two for each rank F to S, approved. Give the two of one rank different elements, and think of a way to hold luck down on purpose, or good players can never forge the low ones again.
- Areas 7 and 8 (Sleeping Giant, The Last Page) stand sealed in the world. Only names and bosses are decided.
- Lost Chapters for rebirth 35 and 40 are drafts.
- Check the 0.17.1 dusk stone in Roblox on a phone as the waves restore the scenery.
- Three older devils were drawn as books only: Astaroth, Lilith, Adramelech.

## 6. Known faults and limits
- The town draws 700 to 1,000 objects in Studio, the goal for weak phones is 500.
- One pause of 1.2 seconds in the first fight was seen once in Studio (16.4). Cause unknown.
- Walls show plain stone in the published game on purpose, because Roblox's wall pictures failed there: `handoff/notes/published-vs-studio.md`.

## 7. Never seen in the real Studio or on a phone
Bosses with the new rows of attacks, Aura Walk in motion, book pages, market, shop, boss bar, "You fell", the 28 nights, leaderboards with real players, a real purchase, a real phone or tablet, a controller. A Studio test should start there: `handoff/notes/studio-tests.md`, and **TEST > Check the whole game**.

## 8. Finished, but switched off
- Up to four players in one run (`Config.Flags.joinRuns`): no screen yet, no test with real players.
- Farming past Roblox's 20 idle minutes (`autoRejoin`): it works around a limit of Roblox, so it stays off. Pay for the time away takes its place.
- Wall pictures: `Flags.set("blocks", true)` once Roblox has repaired them.

## 9. The trailer
Third cut finished, 48.6 seconds, `blank-page-nights-trailer-v3.mp4`, with the owner. They have not said what they think of it. Nothing was uploaded. Open: a second film for the Roblox page, without devils, recorded in the real game, because Roblox takes only real gameplay there.

## 10. Questions to the owner without an answer
In `handoff/WISHES.md`, section 14. Do not ask them all at once.

# Part 4. What the owner wants


*Collected on 25 December 2026 from everything the owner wrote while the game was built. Quotes are the owner's own words, only shortened and with the spelling put right, with the time (IST) of 24 and 25 December. **The newest wish wins.** "Reading" means: this is how we understood it and built it, and the owner was told. "Not confirmed" means: ask before you build further on it.*

Shorter and older: `docs/SPEC_FROM_OWNER.md`. What replaced what: `docs/DECISIONS.md`, table "Overruled since". Numbers: `docs/RULES.md`.

## 0. Newest, wins over everything below (25 and 26 December 2026)
- 25 Dec 13:06 "publish the game". Done, live since 13:17.
- 13:09 "maximum 10 players in a server and make many servers like that". Ordered, not set yet. It replaces the older 20.
- 13:29 to 13:48 developer options for the owner's own account in the live game, "also i can use robux things for free and also give same options to my friend". Done in 16.5.2.
- 14:09 "stop". Nobody touched the game or the owner's Mac after that.
- 27 Dec 00:17 "anything that is required to start and continue this game development from gpt 6.3 cus he has no ideas". This package.

## 1. The feeling of the whole game
- 21:57 "extremely polished ui and ux clean and simple words ui, everything is dynamic, every knight and beast has its own animation, aura and looks ... make this game be this good that people literally create macros to farm this game, maximum 20 players per server ... every beast, grimoire should be handcrafted with excellence and no space for complaints".
- 22:02 "Make the world progressively better on every level. The dashboard should feel premium, so players sense they're putting their time into something good."
- 22:07 "make everything so dope ... swarm sound effects and animated visual effects when hitting and moving trails, and everything".
- 23:55, after playing version 4: "It looks good, but still everything is just so still ... Make the whole game dynamic."
- First evening: progressive, stylish, an anime look, a colour theme of its own, nothing that looks made by an AI.
- **Everything has to be original.** The owner's first examples named a known anime. We answered several times, and built it so: no names, characters, squads, places, art or story from any show, and nothing out of other creators' games and videos. The general style is fine, details that point at one source are not.

## 2. The first minutes
- 07:06 (newest) "the first play when you chose a grimoire is too fast, a slowmo tutorial for attacking and a bit lengthy match but win for sure, then lets get you a beast".
- 03:20 Start: grimoire, clan, then "you're taught to first make your own beast, and that beast should be related to your type of grimoire. Your bag will already have 4 emblems, which are common emblems only ... Through 3-4 interactive steps that each require input from the user, the beast is forged." Then the waves.
- 00:23 "choose a grimoire as a new player, and get a tutorial. No quests, only my game. I'll progress how I want."
- 22:02 Everybody starts with a common or uncommon grimoire of fire, water, air or earth, and chooses a clan.
- 23:55 "a short tutorial with guiding lines from your toes to the goal". 03:28 The arrows "are stuck in the ground and not sitting properly on it".

## 3. Levels, waves, barriers
- 07:06 (newest) "in all the levels i said it should be in straight line, the barrier will be automatically broken as we kill the enemies, also it's not at all hard, make it hard, that a newbie clears the first wave and then grinds".
- 07:09 "2 enemies wave, make it relatively tougher with progress, and on every barrier recommended power level should be shown with its power level icon". Reading: a level starts with two strong enemies.
- 03:20 "After every 3 normal enemies there's 1 boss". Reading, confirmed at 03:28: a boss after every three waves.
- 03:28 "The last boss is the main one and is tough to beat, according to the power level. As soon as you kill that boss and break the barrier, your second level starts and you get teleported there. You can still go back to level 1 ... but those emblems only work for level 1." Reading: beasts fight on every level, and every emblem can be sold.
- 00:23 "The bag has limited space ... if I die, I lose all my progress and all my loot ... add a 25-second timer until the enemies respawn. The player has two options: continue to the next wave ... or end the run and go back to the lobby." Reading: progress and loot of this run, never what is owned.
- 06:17 The owner once could not pass a broken barrier in Studio. The cause was fixed in version 14 (the map arrives after the scripts). Test it after every change there.

## 4. Fighting and bosses
- 07:10 (newest) "the boss should be even intense and annoying, you have to be the recommended power level with dodging some attack, not just standing one place, and using the skills and grimoire to win the fight". Reading: the automatic fight does not dodge there.
- 22:02 "Each boss is incredibly strong, bigger than normal enemies, harder to kill, and uses its original magic." The whole figure is built from blocks, with face and clothes. "The player has no other way to fight. They attack only with their Grimoire and their Beast."
- 22:07 The bar of the boss is at the top, normal enemies have theirs over their heads. Recommended power for every wave. Ultimates have a cutscene, more damage and a long cooldown.
- 00:01 Ultimates grow with the rank. **Ember Hound** (low): one line, about 1.5 seconds, a small burst, a scorch mark for 2 to 3 seconds. **Infernal Overlord** (top): camera, warning, cracks, pillar of hellfire, ring, second blast, 4 to 5 seconds, burning ground for 8 to 10, a sign that hangs in the air. "The hound is a nuisance. The Overlord is a boss-level event." About our film of him: "you overcooked, that's so crazy". That film is the bar for every other top beast.
- 04:34 **Speed run** for somebody who farmed a lot: "It should be a literal speed run through the waves: kill the enemy, break the barrier, kill the enemy, break the barrier ... That way the player never gets stuck waiting at a barrier. They keep moving from level to level and can show off their skills."

## 5. The player
- 07:06 "add a feature called a aura walk where the character only walks with his hands tucked inside or pocket like so that it looks bad ass". Reading: key V, on and off, free for everybody.
- 03:20 The cape "should move smoothly like cloth, not like a blocky cloth". The grimoire: "make the grimoire pages face us, and the base should be a bit smaller and more polished". It floats in front of the player.

## 6. Beasts
- 01:35 The cute animals of the first days are enemies only. The player's beasts are fierce monsters.
- 00:17 Beasts come from the forge, "ranked from F to SS. The harder the bosses, the more you kill, and the more luck you have ... the better".
- 04:24 A second kind follows the player home after a boss: Common about 60% (Ash Imp, Cinder Hound), Uncommon 25% (Bone Crawler, Gloom Bat), Rare 11% (Hellmaw Serpent, Veilstalker), Legendary 4% (Infernal Colossus, Crimson Archfiend Drake). "Each beast can have its own idle, attack, hit and victory animations ... The tier can show in the color of its aura: grey, green, purple and gold." Reading: Robux and luck do not change these chances, a second copy makes the beast stronger.
- 06:03 "Have you built enough beasts for SS, S, and A through F? People will want to forge to get as many beasts as possible". Approved at 06:42: two more for each rank F to S, 14 in all, as the first update after launch.
- 04:33 Our third devil looked like a green insect and was turned down ("that green mosquito"): "Push it to SS rank." Reading: **a devil has to be one at first sight**, upright, horned, armoured, never an insect or an animal. Show a still picture before you animate.

## 7. Devils
- 01:42 They are not ranked F to SS, "they're devil ranked, and these devils are at the top of the food chain. No one messes with them. The probability of getting a forged devil beast is very low, even if you pay Robux. It's 0.0001. You can still increase your chances if you put in 100 Robux."
- 01:47 Do: two separate models for each devil, a **Kid** that floats behind the player with glowing eyes and strong aura, and a monstrous **Adult**. It changes by itself when a fight starts and stays so to the end. Unique attacks, cinematic change, devastating effects. "extremely overpowered rank, capable of winning fights without upgrades". Only Robux boosts improve the odds, following Roblox's policies. Don't: only resize models, reuse animations, make kids look weak, change back between attacks, give free luck, pity or guaranteed drops, weaken stock devils.
- 03:31 "Do not show them off to people, as these are devils. Only very lucky and rich Robux players get them ... and have very rare emblems, which are dropped by bosses ... Only then can you get one devil out of 10 continuous rolls." So: **no devil on the game page, in the icon, in the shop or in any public list.** Reading, not confirmed: 1 in 10,000 normally, 1 in 1,000 with Devil Ink, 1 in 10 for each forge with five devil emblems, high luck and Devil Ink together. Never a guarantee.
- 04:35 "Devil is unbeatable, like wearing a trophy. Having Devil in the first level is impossible ... no amount of Robux or anything else will let Devil be unlocked in the first level itself." Reading: the chance is exactly 0 in level 1, and Devil Ink is not sold before level 2.
- 06:03 **The ten devils of the owner's own design.** The whole order, word for word, is in `docs/TEN.md`: follow the designs and videos strictly, one devil at a time, four lines of report after each, then go on without waiting. "If you want to improvise, have any suggestions, or have any questions, ask me before proceeding." "Everything should be seamless, not just adding these videos. Their background should be dynamic. It should react to the enemies". Never upload or play the videos.
- 06:42 approved: each of the ten brings its own book. Infernal Overlord and Naberius stay in the game.

## 8. The forge
- 02:01 "don't make it look documented, dragging the emblems, include the mechanism which calculates the luck percentage, the rarity and bending towards type of beasts, and forge factor, a cool animation which is interactive which makes the whole forging process interactive and payoffing". 02:02 Emblems and luck decide the rank. Reading: good strikes make the beast stronger, never rarer.
- 02:38 "How about you use 3D and animation should be crispy, sound effect should be nice, sizzling, cooking, pressure, and boom, it's done." These words are only a reference, they never stand on the screen.
- 06:03 "if they have the same emblem combinations ... and the same luck with no Robux, then forging will give them the same result. Only 3 forges are allowed in a row. After those 3, there's a 40-minute cooldown. They can skip it for 60 Robux (or 59) to get unlimited forges, plus 5% extra luck to get S or SS ranked beasts." 07:00 The owner chose shorter first rests for new players: 5, then 15, then always 40 minutes. 06:42 approved: the 59 Robux skip lasts 24 hours.
- 00:17 Ultra luck guarantees S or SS. Loot can be sold, or forged into grimoires, power-ups and beasts.

## 9. Growing: training, rebirth, shops, boards
- 03:20 A place of its own named **Power Level Grinding**, with stations for every level and every rebirth: free ones up to 20x on level 1 (5x, 10x, 15x, 20x), Robux stations for 10, 20 and 30, and a very premium one with 100x and better emblem chances for 59. 03:28 A bought station is only for the level it was bought in.
- 07:09 (newest) "do not give these many stations, 4 stations in the start with robux stations but widen them and make it clear what they are supposed to do ... higher numbers and bouncy pop numbers so that it looks too much ... when too much grinding for 4-5 minutes a aura build up and baseline effect working on to show off". Reading: four free ones and the four for Robux at the start, later rows hidden. Not confirmed: whether four in all were meant.
- 00:23 "Power level resets when the player uses rebirth. Every 5 to 6 rebirths, unlock a new mechanic with an even bigger power level multiplier ... Each rebirth is tied to 6 levels." 03:20 "Add a Robux option for $59 that skips all rebirth resets". Confirmed: 59 Robux.
- 00:17 No hard limit on power: "I want to literally max out my power level."
- 03:20 Shops to walk up to: selling, enhancing, skills (bag, luck, strength, dropping). Three big boards with face, name and achievement: longest time played, power level, Robux spent.
- 28 Dec 21:53 (newest for the boards) "Add a donate button that sits comfortably on the screen, and also add it to the leaderboard ... The first one is for maximum power level, showing who has the highest, and it should refresh every 5 minutes ... The donate options should be 5, 10, 20, 30, 50, 80, 100 and custom ... Add a leaderboard for top donators, showing each player's name and how many Robux they've donated." Only two of the three boards were named, the third is time played (our reading, told them). 23:12: donations are only support.
- 03:37 The owner sent Roblox's eight signals for recommending a game: many who see it also play it, they do not leave at once, they come back, how long they play, play with friends, real sessions, spend on several days, Robux spent. The daily gifts, the friend bonus and the short way into the first fight are built for that.

## 10. World, light, UI, sound
- 03:20 "getting the lighting and textures working is more important" than the map itself. The dark stone in evening light is loved, it is the style for everything.
- 00:33 Asked for on the map: procedural noise, normal and roughness maps, ambient occlusion, soft shadows, light through thin things, reflections and light play on water, fog with depth, glow, film-like tones.
- 23:55 "Make the UI more clean and also colorful without losing its spark. Add more sound effects." 21:57 The UI fits every screen and uses simple words.
- Sound: nothing from another game. The knight Ringer's animation is loved.

## 11. Page, trailer, publishing
- 06:43 approved: picture 1 as thumbnail, the Ember Hound icon, the title "Blank Page Nights: Forge a Beast".
- 07:40 "The whole trailer should start in slow-mo, then go into full crazy camera action and a full showcase of the whole game. The hook should come in right at the start ... Work on the visuals first, then add sound effects all over. Let's make this trailer crazy." 07:34 "the devil heard you" as a teaser. 08:35 "Please don't force anything in the trailer. Everything should feel natural and fully complement the game's features". About the first cut: "yooo that was so good". Told to the owner: two films, one for YouTube, TikTok and Discord with their own Deadweight fight ("They are coming"), and one for the Roblox page without devils, because Roblox only takes real gameplay there.
- 08:44 The owner confirmed on a card that they hold the rights to the eleven sounds. That promise counts for these eleven files only.
- 09:36 "publish the game live with suitable thumbnail, logo, and things like that. First publish it and make it ready to play." After the silent cut of the trailer: nothing may repeat, a real devil comes out of the forge, own transitions, the logo zooms in at the end with "Play now on Roblox", "On any device", a zoom sound on every widening view.
- 08:31 "Yes to publishing." What we told the owner: test, publish privately, check the real game, and tell the owner before it opens to everybody.

## 12. How the owner likes to work
- "Any major changes you make, give me an update so I don't have to ask you every time." After every big change: a few plain lines, a picture or film, and which file to open.
- "anything you need, any reference or any videos, just ask and I'll give it to you."
- Work is saved to GitHub all the time, in small steps.
- No recaps of the chat, no talk about long chats, no tokens spent on reading things twice.
- With every version say plainly: this is the new file, look at the version on the card, press Play. An old file was once open by mistake.
- The owner opens place files in Studio and plays there too. Test on their computer only when they say it is free, and tell them when you need the mouse and when you are done.

## 13. Always ask first
Opening the game to everybody. Spending Robux. Deleting or overwriting the owner's work or files. Making shop items. Promises in the owner's name: terms, questionnaires, rights. Uploading or showing the devil videos. Changing a design of the ten devils. "i approve whatever you throw at me" (06:42) answered the questions that were open at that time, it is no yes for these.

## 14. Asked, no answer yet
1. Deadweight's Adult has a red sun on the chest and a black hole overhead, close to a known anime devil. Change it before players see him?
2. Is the reading of the devil odds right (section 7)?
3. Four training stations in all, or four free ones and the Robux ones?
4. The bass of the training aura: right, stronger or softer?
5. Should the finished files move to a branch called `main`?
6. A seventh land, the Sleeping Giant, after the first rebirth, as an update after the launch? Offered 09:14.

# Part 5. Every script and what it is for

- src/client/Controllers/Actions.luau: Everything a player can ask for. The server checks each request again, so nothing here is trusted. 
- src/client/Controllers/Auras.luau: Who burns with the aura of Power Level Grinding. The server says how far each player has come, 0 to 4, in the attribute Aura; here it builds up in time w
- src/client/Controllers/Blaze.luau: Ground that keeps burning after a great ultimate: a charred patch, glowing cracks, tongues of flame, smoke and embers. A beast with no aftermath of its o
- src/client/Controllers/Camera.luau: The camera keeps Roblox's own feel, set back far enough to see a whole fight. Also walks the player's character while auto-farm is on, unless they steer
- src/client/Controllers/Casting.luau: Describes a blow the way every effect wants it (see "Effects" in docs/INTERFACES.md), for blows that are not part of the fight's own messages: beasts a
- src/client/Controllers/Chapters.luau: The Lost Chapters on a phone: a second grimoire at every player's side and its spells, beasts that grow into giants, red ink around the feet, giant bo
- src/client/Controllers/Checkup.luau: Plays through the whole game by itself in Studio and shows on one page what went wrong and how smooth it ran: the lobby, every page of the book, a figh
- src/client/Controllers/Drops.luau: Loot on this player's screen: it jumps out of a fallen enemy, lies there and shines, flies to the player who picks it up, pours into the chest at home an
- src/client/Controllers/Follow.luau: A beast follows the player home: the short moment after the boss has fallen. Light in the colour of its tier breaks out of the ground beside the player,
- src/client/Controllers/Forms.luau: A devil has two bodies: the Kid that floats behind its player in peace and the Adult that fights. The server says which one it is (attribute Form on the 
- src/client/Controllers/Gains.luau: The numbers of Power Level Grinding: what a blow brings jumps out of the target with the power icon, falls on the stone, bounces and is gone. The better 
- src/client/Controllers/Gate.luau: Barriers the scenery does not draw itself: a tall sheet of paper across the way, with a wax seal in the colour of the area. It cracks and bursts into scra
- src/client/Controllers/Guide.luau: The gold line on the ground, from the player's feet to the next useful place, and the steps of the first run. What each step says and which button it poi
- src/client/Controllers/Halos.luau: The looks of the 28 nights, worn by players and seen by everybody: drifting pages, ink ribbons, star dust and a crown of dawn light. The server says who 
- src/client/Controllers/Input.luau: Buttons, keys and pads, all turned into the same few presses. Hold basic to keep casting; aim is automatic, and tapping an enemy makes it the target unti
- src/client/Controllers/Joints.luau: The joints of a player's body, whatever Roblox builds them from: since May 2026 new avatars hang together with AnimationConstraints, the older ones and 
- src/client/Controllers/Leaders.luau: The three tall boards in the Hall of Names: highest power, most Robux donated, most time played. The best eight with face, name, achievement and score,
- src/client/Controllers/Marks.luau: What the bond with a beast does to its player, for everybody to see: burning ink, armour, horns, wings. The look is in Looks/Robes/bond.luau. It is worn 
- src/client/Controllers/Painter.luau: Puts on screen what Kit.Draw asks for: plain parts that are used again and again, never made and destroyed. Everything that draws gets a layer of its o
- src/client/Controllers/Pen.luau: Drawing for The Pen. Where the finger or the mouse goes, wet ink stays on the ground until the line is handed over. The buttons for it are in UI/Screens/Ch
- src/client/Controllers/Plain.luau: Plain stand-ins, so the game can be played before the finished models, effects and screens arrive. Anything the real parts do not cover yet falls back to
- src/client/Controllers/Pose.luau: What a player wears and does with their body: the book that floats at their side, the beasts that follow, and the arm that points when they cast. Works fo
- src/client/Controllers/Reborn.luau: A rebirth as a scene in the world (how it looks: Fx/Yard/reborn). Whoever is reborn hangs in the well of light under the Rebirth Bell: the robe loses it
- src/client/Controllers/Rigs.luau: Living models in the game. A rig is a model sheet from shared/Looks turned into parts that only this phone has. Rigs.spawn for the world, Rigs.show for a 
- src/client/Controllers/Robes.luau: The mage robe and cape that every player wears over their own avatar: clan colours, the clan's mark, richer with every rank. The avatar's limbs hold the 
- src/client/Controllers/RunView.luau: The run this player is in, as their phone sees it: enemies, barriers, health, cooldowns, and every event in order. Moves the enemy models and starts ev
- src/client/Controllers/Screen.luau: What happens to the whole picture: hit pause, slow motion, shake, flash, colour split, ink-and-paper frames, speed lines, a buzz in the hand and the dam
- src/client/Controllers/Signs.luau: The board beside the way into Power Level Grinding: who of the players here has trained the most since they came in, and your own place at the bottom. Th
- src/client/Controllers/Sound.luau: Every sound and all music. Sounds are short pieces cut out of one long file (see Content/Sounds), so the whole game needs only a handful of uploads. A na
- src/client/Controllers/Stage.luau: Ultimates and bursts as a scene. The one who casts sees it through a moving camera: the book bursts open, an eye opens in a page, painted paper rolls dow
- src/client/Controllers/Stands.luau: What stands on the hill of Power Level Grinding: for every station the player has reached its stone, its target, and on the plate what to do there. The 
- src/client/Controllers/State.luau: What this phone knows about its player. The server sends the parts that changed; everybody else reads State.view and listens with State.on("ink", fn) or 
- src/client/Controllers/Stay.luau: Roblox disconnects everybody who touches nothing for 20 minutes. Shortly before that, a player whose auto-farm is on or whose beast trains asks to be sent
- src/client/Controllers/Stroll.luau: The aura walk: one press, and the player walks on slowly with the hands in the pockets of the coat, chest out, while the ground answers every step in th
- src/client/Controllers/StrollAura.luau: What the ground and the air do around somebody on the aura walk: quiet, slow, in the colour of the grimoire. Every step sends a ring over the stone 
- src/client/Controllers/Tempo.luau: How fast the fight runs on this phone. Only the lessons of the very first fight slow it down (server Systems/Lessons): then enemies, bodies, effects and 
- src/client/Controllers/Tester.luau: A tab with shortcuts for trying things out in Studio: jump to a level, look at every beast and grimoire, start over. The version stands in the corner be
- src/client/Controllers/Vip.luau: What the VIP pass shows: gold light around the player and VIP in front of the name in the chat. The gold sign above the head is part of the name tag (UI/Sc
- src/client/Controllers/World.luau: The world as this player sees it. Pages stay blank until waves are cleared, then colour runs out from where the last enemy fell. Also the colours of the 
- src/client/Controllers/Yard.luau: Power Level Grinding on a phone: every trainer's beasts run to their station and strike its target, for all to see, and your own training is played: stand
- src/client/Controllers/YardMark.luau: The ring of Power Level Grinding: it closes around your target, and a strike at the moment it meets the stone counts. This file draws the ring and hea
- src/client/Fx/Beasts/Breakers.luau: Rivetclaw closes two shears, Squallfin conducts a storm, Frostmaul cracks a lake. Friendly and wild attacks share their footprint. Their warning and imp
- src/client/Fx/Beasts/Grimfx.luau: What the attacks of the fierce beasts (rank F to SS) share: ways to hunt, teeth that close, ground that breaks, stones that stand up. 
- src/client/Fx/Beasts/Steps.luau: Small sums every beast shares for getting around: where it stands, which way it looks, how far the enemy is. 
- src/client/Fx/Beasts/Tierfx.luau: Two pieces the small tier beasts share: a long cut, and the place in front of something where it is seen best. 
- src/client/Fx/Beasts/amberhorn.luau: Amberhorn's attacks: Horn Poke, Toss and Flower Bed, and the three it uses as a wild beast. It fights on foot: it prowls in front of the enemy, charges
- src/client/Fx/Beasts/archdrake.luau: Crimson Archfiend Drake's attacks: Crimson Breath, Shed Flame and The Red Sky, and the three it uses as a wild beast. Its fire is dark red and heavy. I
- src/client/Fx/Beasts/ashimp.luau: Ash Imp's attacks: Quick Scratch, Spark Handful and The Whole Box, and the three it uses as a wild beast. Everything it can do, it does with a match. 
- src/client/Fx/Beasts/bonecrawler.luau: Bone Crawler's attacks: Skull Butt, Rib Cage and The Old Bones, and the three it uses as a wild beast. It is not alone down there. What comes out of 
- src/client/Fx/Beasts/cairnhorn.luau: Cairnhorn's attacks: Gatebreaker, Raise the Stones and The Old Circle, and the three it uses as a wild beast. It does not throw anything. It wakes up w
- src/client/Fx/Beasts/candlehorn.luau: Candlehorn's attacks: Wax Drop, Eight Flames and Lights Out, and the three it uses as a wild beast. It fights like a dancer: long slow leaps that hang
- src/client/Fx/Beasts/cinderhound.luau: Cinder Hound's attacks: Scorch Nip, Burning Trail and Dead Heat, and the three it uses as a wild beast. It has no fire breath and no claws worth the 
- src/client/Fx/Beasts/colossus.luau: Infernal Colossus, Legendary: its attacks in the fight and its ultimate. Its weapon is what they tied it down with. In the fight it swings its own chain
- src/client/Fx/Beasts/drownlight.luau: Drownlight's attacks: Deep Bite, Undertow and What the Lamp Was For, and the three it uses as a wild beast. The light is always warm and small. Everyt
- src/client/Fx/Beasts/duskwyrm.luau: Duskwyrm's attacks: Dusk Breath, Falling Night and The First Night, and the three it uses as a wild beast. It never burns anything. Where it breathes, t
- src/client/Fx/Beasts/emberhound.luau: Ember Hound's attacks: Cinder Bite, Three Barks and Gatefall, and the three it uses as a wild beast. It was a gate's watchdog. The gate burned down, t
- src/client/Fx/Beasts/frostmaul.luau: Colour, gait and contact sounds for frostmaul. Breakers synchronizes the marks and impacts with the attack clock. 
- src/client/Fx/Beasts/gatewarden.luau: Gatewarden's attacks: Stone Verdict, Portcullis and Nobody Passes, and the three it uses as a wild beast. Everything here opens or shuts. Whatever was
- src/client/Fx/Beasts/gloombat.luau: Gloom Bat's attacks: Wing Rake, Blackout and Nightfall, and the three it uses as a wild beast. It never flies to anybody. It falls apart here and comes 
- src/client/Fx/Beasts/hellmaw.luau: Hellmaw Serpent, Rare: its attacks in the fight and its ultimate. Everything it does ends in a mouth: it bites with fire, it drinks the fire of a whole y
- src/client/Fx/Beasts/hivecrown.luau: Hivecrown: whatever it does is done by many small mouths. It is never where you just looked, and twice it comes down with its sting first. In the wild 
- src/client/Fx/Beasts/hollowstag.luau: Hollow Stag's attacks: Antler Lance, Ghost Herd and The Last Winter, and the three it uses as a wild beast. Wherever it strikes, a bare tree grows. No
- src/client/Fx/Beasts/naberius.luau: Naberius: every attack is a window. He reaches through one, tips a row of them over, drops through the floor and out of the sky, lets it rain through se
- src/client/Fx/Beasts/overlord.luau: Infernal Overlord's attacks: Black Claw, Furnace, Falling Crown, Wings of Ash, Crown of Cinders and Burn the Page, the three it uses as a wild beast, an
- src/client/Fx/Beasts/puddle.luau: Puddle's attacks: Spout, Bubble Trap and The Whole Sea, and the three she uses as a wild beast. 
- src/client/Fx/Beasts/rivetclaw.luau: Colour, gait and contact sounds for rivetclaw. Breakers synchronizes the marks and impacts with the attack clock. 
- src/client/Fx/Beasts/shardtail.luau: Shardtail's attacks: Glass Sting, Shard Storm and The Last Window, and the three it uses as a wild beast. Whatever it does, there is glass in the air f
- src/client/Fx/Beasts/smokestack.luau: Smokestack's attacks: Cinder, Coal Lob and Open the Door, and the three it uses as a wild beast. It fights like a crab: dead still, then a sudden dash
- src/client/Fx/Beasts/squallfin.luau: Colour, gait and contact sounds for squallfin. Breakers synchronizes the marks and impacts with the attack clock. 
- src/client/Fx/Beasts/tollwing.luau: Tollwing's attacks: Toll, Three Strokes and Midnight, and the three it uses as a wild beast. It never bites. It rings, and what is in front of the bell 
- src/client/Fx/Beasts/veilstalker.luau: Veilstalker, Rare: its attacks in the fight and its ultimate. It never runs at anybody. The mist closes, and when it opens again the blow is already 
- src/client/Fx/Bond.luau: The scene when the bond between a player and their devil reaches its next stage, 1 to 4. Controllers/Pose calls it for everybody nearby. The pictures and sounds ar
- src/client/Fx/Bosses/Parts/blaze.luau: Fire for the bosses of Kiln Deep: a stream out of a mouth, and flames that run over the floor in a wave. Ribbons give the fire its shape, the engine'
- src/client/Fx/Bosses/Parts/blow.luau: What a heavy blow does to the place it hits: dust or water thrown up, a hard flash of streaks along the floor, scraps. Shared by all bosses, so every 
- src/client/Fx/Bosses/Parts/sea.luau: Water for the bosses of Saltstair Harbor and snow for Mirrorwinter: waves with a dark back and a torn edge, jets, crowns of water. 
- src/client/Fx/Bosses/chainSal.luau: Chain Sal's attacks: a whole ship swung round on a chain, the same ship thrown like a hook, and a fleet that drops out of the sky. 
- src/client/Fx/Bosses/crackbell.luau: What Crackbell's attacks look like: a ghost bell from the sky, jagged tolls, a note that breaks, a clapper on a rope. 
- src/client/Fx/Bosses/dob.luau: What Dob's attacks look like: drum waves that ripple out, a belly that bounces, giant mallets from the sky. 
- src/client/Fx/Bosses/edgewise.luau: Edgewise's attacks: a cut that opens the air, a page that turns across the room, a hundred cuts, and a star cut out of the floor. 
- src/client/Fx/Bosses/grandmotherCrease.luau: Grandmother Crease's attacks: a sleeve as long as the room, a flock of cranes, rings of folded paper, a letter crumpled so small that it bursts
- src/client/Fx/Bosses/kilnjaw.luau: Old Kilnjaw's attacks: a river of molten glass, a floor that bites, a furnace roar, fists that make the ground grow teeth, and the door of the kiln itsel
- src/client/Fx/Bosses/kiteDuke.luau: What the Kite Duke's attacks look like: strings that stab down from the storm, lightning led by a thread, a kite that falls like a spear, a wall of rain
- src/client/Fx/Bosses/ladyFrostpane.luau: What Lady Frostpane's attacks look like: windows that fall, halls of glass that burst, a floor full of ice, herself in pieces, and the mirror she s
- src/client/Fx/Bosses/open.luau: A boss is out of breath: now every hit counts more. Arrows come down over it and light closes in on its feet, so that nobody has to read anything to know wh
- src/client/Fx/Bosses/puffCullet.luau: Puff Cullet's attacks: slow glass bubbles with fire inside, one long hot breath, the clap that bursts his cheeks, and the day he takes in so much air 
- src/client/Fx/Bosses/rimeSkater.luau: What Rime's attacks look like: two bright cuts and walls of snow, a wave from a hard stop, rings of flying ice with a way through, and the Axel, which
- src/client/Fx/Bosses/tidewright.luau: The Tidewright's attacks: an anchor that parts the floor like a sea, the high tide, a whirlpool, and three waves, each bigger than the last and each w
- src/client/Fx/Bosses/weathervaneRook.luau: What the Weathervane Rook's attacks look like: arrows as long as the lane, a push of wind, a storm he turns like a clock hand, and the wind rose,
- src/client/Fx/Common/Bass.luau: The bass line under somebody who has trained for minutes without a break. It is played in the time and in the key of the town's song, so it sounds as if the
- src/client/Fx/Common/Feel.luau: Turns what happens in a fight into what you see, hear and feel: hits, numbers, throws, falls, the finishing blow, rewards flying in, barriers, bosses droppi
- src/client/Fx/Common/Heard.luau: What you hear besides the magic itself: the music and life of each place, footsteps, the pages of the book, and the voices of knights, bosses and beasts. C
- src/client/Fx/Common/Impacts.luau: What a hit looks like for each kind of magic. Every kind has its own shape, so you can tell it without colour: fire flares, water splashes, air slices, e
- src/client/Fx/Common/LastSeal.luau: A captain's seal breaks apart over the body. A smaller enemy sheds only three scraps. The cue track follows the same clock as the drawing. No camera or 
- src/client/Fx/Common/Shapes.luau: Shapes every effect can reuse: stars, blades, crystals, smoke, cranes, tuning forks, cracks, blots, magic circles in our own writing and colour-split copi
- src/client/Fx/Common/Soft.luau: Soft smoke, dust, flames, mist and embers: real Roblox particles, made of pictures every Roblox client already has. Parts draw the hard and clear shapes of 
- src/client/Fx/Common/blot.luau: The little ink creatures that pour in with a wave: out of a puddle, the jump at you, and how they burst. They come by the dozen, so all of it is made of few
- src/client/Fx/Common/bond.luau: The bond with your devil grows: "bond1" to "bond4" for Marked, Half armour, Full armour and United. Fx/Bond plays them. c.target() is where the player stand
- src/client/Fx/Common/fight.luau: The big moments of a fight: thrown up, slammed down, the finishing blow, a dash, enemies arriving and leaving. c.to is the place on the ground, c.size how 
- src/client/Fx/Common/forge.luau: The forge: sparks for every blow of the hammer, then a pillar with the rank written into the air above the fire. "forge.hit", "forge.F" to "forge.SS" and "
- src/client/Fx/Common/gates.luau: Barriers that crack and burst, bosses dropping in, and bosses that have had enough. Barriers: c.root stands at the foot of the wall and faces the player, c
- src/client/Fx/Common/hits.luau: Hits any attack can use: "hit" for a normal blow and "bigHit" for a boss or an ultimate. They take their shape and colour from the magic in c.color. 
- src/client/Fx/Common/rewards.luau: Things you win: ink, gold and torn pages that fly to you, a new level, a new rank, and getting back up. c.target() is where the player is right now. c.hi
- src/client/Fx/Devils/deadweight.luau: Deadweight changes inside its own hole: everything near the Kid loses its weight and falls towards it, and on the way back it falls into the same hole
- src/client/Fx/Devils/halfpast.luau: Halfpast changes in a second that is over before it began: splinters and wheels run backwards into the ball, and what flies out of it slows down and han
- src/client/Fx/Devils/naberius.luau: Naberius changes inside a room of his own. Six windows shut round the Kid, click after click, until there is a cube without a way out. Then it unfolds: 
- src/client/Fx/Devils/strikethrough.luau: Strikethrough changes at the point of the sword: a ring of small swords turns round the Kid, narrower and narrower, all points at it, three cuts go
- src/client/Fx/Knights/auroraCaster.luau: What the Aurora Caster's Cold Light looks like: he paints a stroke in the sky, and the northern light falls out of it and freezes. 
- src/client/Fx/Knights/belfryGuard.luau: What the Belfry Guard's Bell Slam looks like: the tower comes down, the floor cracks, one thick ring rolls out. 
- src/client/Fx/Knights/bottler.luau: What Hot Bottle looks like: a glowing bottle turns over in the air, breaks, and leaves a boiling pool of glass. 
- src/client/Fx/Knights/boxKnight.luau: What Box Charge looks like: an iron-bound box scrapes across the floor and bursts open at the end. 
- src/client/Fx/Knights/chorister.luau: What the Chorister's High Note looks like: a tap that ripples, then a line of music that shoots straight ahead. 
- src/client/Fx/Knights/deckhand.luau: What Hook Swing looks like: the hook drags a curl of sea water round from right to left, and the curl breaks. 
- src/client/Fx/Knights/diverGuard.luau: What Lead Boots looks like: bubbles while he swims up, then two boots of lead, a dent, and a wave that runs out from it. 
- src/client/Fx/Knights/furnaceGuard.luau: What Open Door looks like: light leaks out of the belly, then a roaring cone of fire. 
- src/client/Fx/Knights/glacierGuard.luau: What the Glacier Guard's Ice Slam looks like: the floor cracks under the maul and rows of ice run out from him in a circle. 
- src/client/Fx/Knights/millGuard.luau: What the Mill Guard's Mill Arms look like: five sails of wind as long as the danger ring sweep round and round him. 
- src/client/Fx/Knights/netCaster.luau: What Wide Net looks like: the net opens in the air, comes down round everybody, is pulled shut, and holds one old boot. 
- src/client/Fx/Knights/planeThrower.luau: What Paper Planes looks like: three planes loop over the arena, dive on their marks and burst into paper. 
- src/client/Fx/Knights/ringer.luau: What the Ringer's Hand Bell looks like: a ghost bell of sound hangs over the spot, drops with him and bursts. 
- src/client/Fx/Knights/snipper.luau: What the Snipper's Snip looks like: two white blades close from both sides and cut the air into strips. 
- src/client/Fx/Knights/snowFencer.luau: What the Snow Fencer's Long Lunge looks like: one needle of ice goes through everything, then a row of crystals bursts out of its line. 
- src/client/Fx/Knights/spoolCaster.luau: What the Spool Caster's Live Wire looks like: lightning winds itself round her, then leaves as one straight hot wire. 
- src/client/Fx/Knights/stoker.luau: What Hot Shovel looks like: a slice of fire from right to left, and a shovelful of live coals after it. 
- src/client/Fx/Knights/swarm.luau: What the small ones of each land look like when they come, jump and burst: paper, coal, sea, wind and ice. The ink ones of the first land are in Common/bl
- src/client/Fx/Knights/windRunner.luau: What the Wind Runner's Rush looks like: the air winds up around him, then he drills a tunnel through it. 
- src/client/Fx/Presence.luau: A devil is out: the light goes down, the colours drain toward its own, and it comes back when the devil is gone. Presence.hold(color, power)   every frame whil
- src/client/Fx/Spells/air.luau: Air spells. Air is thin and sharp: curved blades with a teal edge, long lines of wind and a few loose leaves. Cutter slices, Gust sweeps the front, Twister w
- src/client/Fx/Spells/earth.luau: Earth spells. Earth is heavy and angular: dark rock with moss on top, cracks that glow green, low dust. Pebble tumbles, Stone Teeth bite, Boulder Rain drop
- src/client/Fx/Spells/fire.luau: Fire spells. Fire is sharp and hungry: long tongues of flame with a dark red edge and a white-hot heart. Ember flies, Flare falls like a signal, Fire Wheel 
- src/client/Fx/Spells/frost.luau: Frost spells. Frost has six sides: snow stars, long icicles with a blue edge, and flat white puffs of cold breath. Icicle flies, Cold Ring grows a crown of
- src/client/Fx/Spells/glass.luau: Glass spells. Glass is pink and violet with dark lead lines, like a church window: sharp panes, long shards and one molten pool. Shard spins, Glass Fan ope
- src/client/Fx/Spells/ink.luau: Ink spells. Ink is wet, black and alive, with violet light on it and gold leaf: drops, blots with eyes, and one long stroke of a brush. Inkdrop splats, Blot 
- src/client/Fx/Spells/paper.luau: Paper spells. Paper is white and folded, with red seals and a dashed line that shows where it flew. Paper Dart loops, Crane Flock hunts, Paper Storm walls 
- src/client/Fx/Spells/sound.luau: Sound spells. Sound is gold and round: notes on five thin lines, rings of bars that jump like music, and one very large bell. Note sings, Echo rolls outwar
- src/client/Fx/Spells/storm.luau: Storm spells. Storm is violet, crooked and never still: every bolt has a dark edge and a white heart and changes shape as you look. Spark cracks, Fork jump
- src/client/Fx/Spells/water.luau: Water spells. Water is heavy and round: it gathers, holds its breath, and comes down all at once. Droplet hits like a fist, Long Wave carries everyone off,
- src/client/Fx/Ten/Tenfx.luau: Shapes that only the ten share, in black, white and red: the hole in the world, comic lines across the picture, a great white star, black fire that stands up 
- src/client/Fx/Ten/Turn.luau: How each of the ten changes, all of it (see `whole` in Controllers/Forms). A black ball with a white rim shuts over the Kid, draws itself together, and when it
- src/client/Fx/Ten/deadweight.luau: Deadweight in a fight. Everything it does is weight: one claw that is too heavy for the floor, a hole that lifts whoever stands near it and drops them, a
- src/client/Fx/Ten/halfpast.luau: Halfpast in a fight. Everything it does is time: a clock hand through one enemy, in whom a clock begins to run and bursts; six hands that stop the second f
- src/client/Fx/Ten/strikethrough.luau: Strikethrough in a fight. Everything it does is one straight line: a sword that cuts the ground open behind whoever it meets; a red look that goes thr
- src/client/Fx/Yard/Aura.luau: The aura of somebody who has trained for minutes without a break, drawn in four steps. First the ground tears open and small flames lick at the feet, then a c
- src/client/Fx/Yard/Shards.luau: Shards of golden power: a blow on the grinding hill knocks them out of the target. They jump, bounce on the stone, and shoot into the player they belong to,
- src/client/Fx/Yard/Tome.luau: The giant grimoire behind a player whose rebirth opens a Lost Chapter, and the golden quills. The quills of the last five rebirths fly together into one great
- src/client/Fx/Yard/chapters.luau: How the Lost Chapters look: two books mixing their magic, a beast growing into a giant, its blows, and the curse. Every element brings its own matter, so 
- src/client/Fx/Yard/reborn.luau: A rebirth: the ink runs out of the robe, blank pages drink it and close around the player like a bud. It bursts, and golden quills open behind the back, one
- src/client/Fx/Yard/writing.luau: The last two written chapters: a giant book that falls open under the enemies and snaps shut over them, and a pen as tall as a tower that writes the line a
- src/client/Fx/init.luau: Plays effects. Every file under this folder is loaded once and gives a table of entries (see docs/INTERFACES.md). An attack without an entry gets a plain effect in
- src/client/Library/Arrive.luau: What the find's own magic does around it: fire burns, water jumps, stones hang in the air, notes climb. One short piece for every element. Each starts with 
- src/client/Library/Bits.luau: Small things that several parts of the show draw: flames, chains, loose pages. 
- src/client/Library/Canvas.luau: Shows what Kit.Draw asks for with real parts. Everything is kept and used again, so once the pools are full a frame creates nothing. begin(), draw, finish()
- src/client/Library/Card.luau: Everything written on the screen during the show: title, tap hint, counter, Skip, rarity steps and the winner's card. Drawn fresh every frame with a pen, so t
- src/client/Library/Devil.luau: What only a devil brings: eyes in the dark shelves, a tear in the air and the hands that open it, broken ground, the sun behind its back, what flies through 
- src/client/Library/Forge.luau: Forging by hand: the first half of the show for everything that comes out of the forge, up to the moment the library tears.  lay     the open forge: the play
- src/client/Library/Handle.luau: What the screens hold while the forge is open (Library.forge). Every call tells the scene what the player's hand does; the scene answers with weight, heat a
- src/client/Library/Hearth.luau: The open forge: what the player's hand does before the fire is lit. Pieces of loot lie on a stone ledge along the front edge. One hangs under the finger, fa
- src/client/Library/Overlay.luau: The pen the card draws with: labels, boxes and buttons on one ScreenGui, kept and used again every frame. Also listens for taps, so nothing behind the show
- src/client/Library/Pieces.luau: The small pieces every screen of the show is built from: buttons, tags, seals and signs. They follow the parts of the game's own pages (UI/Parts), but are d
- src/client/Library/Ranks.luau: The steps a vessel can climb. A forged beast has a rank from F to SS and a devil stands above them all, everything else keeps its rarity. Names and colours c
- src/client/Library/Samples.luau: For looking at the show in Studio without playing for it: every finished beast, knight and book in turn, the devils with their grimoires, ten beasts and te
- src/client/Library/Set.luau: The props of the Endless Library: shelf rings, reading desk, ink vessel, open book and the two wings. Every function returns a finished Kit sheet. Colours are 
- src/client/Library/Show.luau: The summon show, moment by moment. It only plays what the server already decided and saved. update(dt) moves the clock and gives out cues, draw(d) says what i
- src/client/Library/Stage.luau: The stage in the game: builds the library far above the world, moves it as the show asks (it is the show's "Hand"), and takes over camera and light while it 
- src/client/Library/Stones.luau: Stone for the Endless Library, in the manner of the lobby outside: the hooded Wardens, arches, columns, wings and letters. A mason stands somewhere in a she
- src/client/Library/Ten/Clock.luau: Halfpast, time: a dial as big as a house that has broken, wheels that turn in jerks, and it is half past everywhere. Red: the second hand. It wants to go
- src/client/Library/Ten/Common.luau: What the ten devils in black and white share when they come out of the forge: the black flame with a pale edge, and shapes that stay black in front of a
- src/client/Library/Ten/Cube.luau: Blockquote, space: it frames a piece of the world, cuts it into tiles and puts them somewhere else. Everything is square and moves in steps. No red at all
- src/client/Library/Ten/Cut.luau: Strikethrough, the sword: the moon behind its back is cut in two, swords stand in the floor and chase one another round it. Red: the line through its eyes,
- src/client/Library/Ten/Gaze.luau: Proofglare, eyes: one as big as a house behind it and more and more around it, and all of them look at you. Ribbons wind around it. Red: the irises. 
- src/client/Library/Ten/Ice.luau: Rimejaw, ice: two jaws of ice stand open around it and snap shut, frost shards and a blizzard. No red at all. 
- src/client/Library/Ten/Letter.luau: Lastword, words: whispered letters of the ink script rise around it, circles of writing turn behind its back, and what looked like an eye is a mouth tha
- src/client/Library/Ten/Raven.luau: Quillflock, ravens: a white moon, a flock that circles in front of it, and drifting black feathers. No red at all. 
- src/client/Library/Ten/Weight.luau: Deadweight, gravity: everything falls towards it. A black hole behind its back, rubble in rings around it, the floor torn up. Red: its eyes and the crac
- src/client/Library/Ten/Well.luau: Bottomwell, ink: the floor is ink, it rises in drops and columns, and eyes look up out of it. No red at all. 
- src/client/Library/Ten/Wick.luau: Snuffwick, black fire: a giant bell with a crack swings behind it, black candles, black embers. Red: the ember on its wick, the only light that is left. 
- src/client/Library/Ten/init.luau: The ten devils in black and white. What stands around each of them when it comes out of the forge is told by its sign, and every sign has a file of its ow
- src/client/Library/Wins.luau: Turns one item of the Reveal event into everything the show needs: name, rarity, powers and the model. 
- src/client/Library/init.luau: The Endless Library on this phone: plays the show for everything the altar and the vessel give. Library.start()        once. Builds the set quietly in the bac
- src/client/UI/Parts/Bar.luau: A bar with pointed ends, like a blade. Used for health, level and progress. 
- src/client/UI/Parts/Burst.luau: Small things that fly: sparks out of a button, a ring that runs outward, drops that fly to where they are counted. Everything removes itself. Players who as
- src/client/UI/Parts/Button.luau: Things you can press. Every one answers at once: it sinks into its own edge, clicks and springs back. One gold button per screen, the others have a colour 
- src/client/UI/Parts/Buy.luau: A button that carries its price: a word, and beside or below it the loot or the ink it takes. With too little of it the button is dark, shows how far you are,
- src/client/UI/Parts/Card.luau: A small manga panel with a live model in it: a book, a beast, a knight or a boss. Only a shadow until you have met it. 
- src/client/UI/Parts/Chapter.luau: How a Lost Chapter looks on every screen: its sign, its magic, and the page where you use it. 
- src/client/UI/Parts/Drag.luau: Picks things up with a finger or the mouse and carries them. A touch that stays where it is counts as a tap, and so does a press with a controller, so nothin
- src/client/UI/Parts/Fit.luau: How big the screen is and how big things should be on it. Every size in the UI is written in units: one unit is one pixel on a 375 high phone, and grows on ta
- src/client/UI/Parts/Frontispiece.luau: The cover opens while the client gets its first saved view. Draw it with the same ink as the menu. No assets to fetch, no invented progress number an
- src/client/UI/Parts/Icon.luau: Small ink drawings made only from frames: signs for menus, kinds of magic and shapes of attacks. Every drawing sits on a 24 x 24 grid. Icon.draw(parent, "boo
- src/client/UI/Parts/Keys.luau: Everything for players without a touch screen: the little signs that name a key, the key that opens the book, and a gold frame that walks from button to butt
- src/client/UI/Parts/Link.luau: The only door from the screens to the rest of the game. Finds the controllers by name; when one is not there the screens still open and simply show nothing f
- src/client/UI/Parts/Make.luau: Short ways to make screen pieces. Sizes and places passed as UDim2 come from Fit.at, single numbers are units. 
- src/client/UI/Parts/Might.luau: Power level, drawn the same way everywhere: the burning stone in gold and the number beside it. Where it is a power that something asks for, its colour and 
- src/client/UI/Parts/Motion.luau: How things move. Name the feeling (tap quick normal big leave), the times come from Theme. 
- src/client/UI/Parts/Page.luau: Small things most pages of the book share: loud words on pictures, page names, sister links and word chips. 
- src/client/UI/Parts/Piece.luau: Loot on screen: the letter of a rank on a cut stone, a piece on a card in its own colours, and a row of small pieces. 
- src/client/UI/Parts/Plate.luau: The surfaces every screen is made of: ink plates with a gold line, parchment pages, manga panels, rays and hatching. 
- src/client/UI/Parts/Posts.luau: The stations of Power Level Grinding, as the screens need them: one by its spot in the world or by its id, its colours, the few words on its sign, and what 
- src/client/UI/Parts/Price.luau: What a thing costs in Robux: our own price at once, then the one Roblox reports for this player. 
- src/client/UI/Parts/Ready.luau: What the player can do right now, for the gold marks on buttons and tabs. One place, so every screen agrees. 
- src/client/UI/Parts/Ring.luau: A ring that fills clockwise from the top. Only its two halves turn, so it is cheap to move every frame. 
- src/client/UI/Parts/Secret.luau: Devils are a secret. Until one is yours no screen shows its name, its body or its grimoire, only this shape in the dark and the word "Devil". Its exact cha
- src/client/UI/Parts/Show.luau: A live 3D model inside a screen: beasts, books, knights and bosses, built by Controllers/Rigs. The model goes away together with the picture frame it is in, 
- src/client/UI/Parts/Spell.luau: One attack on a page: the same coloured stamp as its button in a fight, its name and what it does in a few words. 
- src/client/UI/Parts/Spread.luau: The open book every menu lives in: a cover, two parchment pages and index tabs down the right side. Opening unfolds the pages from the middle. Changing pag
- src/client/UI/Parts/Stamp.luau: Coloured buttons for the fight screen, thick like a cut stamp: a strong colour on top, a darker lip it sinks into, and an ink edge that keeps it readable in
- src/client/UI/Parts/Tier.luau: The beasts that follow you home after a boss wear no rank. They are Common, Uncommon, Rare or Legendary: one to four small stones on a large one, like the po
- src/client/UI/Parts/Timers.luau: The two clocks the shop winds up. "power" is the player's own and only runs inside an area, "party" runs for everybody in this server. The server sends the
- src/client/UI/Parts/Words.luau: What attacks and boosts do, and how small the chance of a devil is, in a few plain words. 
- src/client/UI/Screens/Allies.luau: Your knights. Left page: one knight with the boost it gives, and the squad that walks with you. Right page: every knight there is, one column for each pl
- src/client/UI/Screens/Altar.luau: The altar: ink for books. The chances and the "sure by" counters stand right beside the buttons. 
- src/client/UI/Screens/Bars.luau: Things that float over enemies: small health bars, and a sound word on big hits. Fx draws the damage numbers. All pieces are made once and used again. Noth
- src/client/UI/Screens/Beasts.luau: Your beasts. Left page: one beast with its rank, what it adds, the four steps of your bond, how far it is trained, its two big attacks and the loot for t
- src/client/UI/Screens/Boards.luau: The best players. Left page: the top three, when the next list comes, and the choice between power, donators and time played. Right page: everybody after
- src/client/UI/Screens/BossBar.luau: Top centre. In a wave: how far you are in this level and how many are left. Between waves: the level and what comes next. With a boss: name, health and 
- src/client/UI/Screens/Chances.luau: Every single thing that can come out of the altar, the vessel or the forge, or turn up at a station, each with its own chance. Opened with their Details
- src/client/UI/Screens/Chapters.luau: What the Lost Chapters add to the fight screen: three notes to pick from after a boss, the ring around the beast button that fills until the beast can 
- src/client/UI/Screens/Choice.luau: A choice between a few big things, drawn as slanted manga strips across the whole screen. One tap opens a strip and shows what it gives, the gold button 
- src/client/UI/Screens/Collection.luau: Everything there is to find. Each thing you have met adds a little ink to everything you earn. Right page: books, beasts, knights or bosses as cards.
- src/client/UI/Screens/Column.luau: The middle of the screen below the strip at the top, where everything that has something to say during a run comes up: the choice at the wall, short mess
- src/client/UI/Screens/Company.luau: Playing together: the faces of friends in this server at the left edge, and one empty place that opens Roblox's own invite window. Shown in the town, an
- src/client/UI/Screens/Daily.luau: The 28 nights: a sky in which every day lights one more star. A week is seven stars, and the seventh brings a look to wear. Opens by itself once a day in 
- src/client/UI/Screens/Deck.luau: You, at the bottom: clan sign, level, power, health and the way to the next level. It sits on top of the fight buttons when there is a keyboard, and left o
- src/client/UI/Screens/Donate.luau: The donation page. Left page: the amounts, one tap each. Right page: an amount of your own and what you have given so far. Roblox's own window asks befor
- src/client/UI/Screens/Enhance.luau: Enhance. Left page: the beast at your side, right page: your grimoire. Each one large, with what it is worth now, what the next step makes of it, and on
- src/client/UI/Screens/Fight.luau: The fight buttons. Every one has its own strong colour, sinks when pressed and answers every cast. Under the right thumb on phones (Theme.Buttons), in a r
- src/client/UI/Screens/Forge.luau: The forge. It is a real place: the Endless Library builds the stone, the fire, the camera and every emblem in 3D. This is what the player does there: carr
- src/client/UI/Screens/ForgeBook.luau: Grimoires from loot. Every book can be made for sure, a captain's book asks for that captain's trophy. Right page: all books. Left page: the one you t
- src/client/UI/Screens/ForgeDials.luau: The numbers that float around the forge. On top the luck and how it is made, on the left the ranks: the one this luck reaches and what the next ones 
- src/client/UI/Screens/ForgeFirst.luau: What floats around the very first forging. No numbers, because there is nothing to lose: the shape of the beast that is sure to come, brighter with e
- src/client/UI/Screens/ForgeFlasks.luau: The inks beside the forge. Lucky Ink and Ultra Luck are poured in with a tap and taken back with another one; Devil Ink works by itself for some for
- src/client/UI/Screens/ForgeHands.luau: The hands at the forge: a finger carries an emblem from the ledge to a bowl, a tap sends it, two of them change places, a tap takes one out again. Th
- src/client/UI/Screens/ForgeLevel.luau: Whose emblems lie on the ledge. Emblems only work together with others from their own level, and a higher level makes a stronger beast: this says whi
- src/client/UI/Screens/ForgeLinks.luau: The ring of the five bowls. Two neighbours with the same magic are joined by a glowing groove in the stone, and every pair makes the forge factor lar
- src/client/UI/Screens/ForgeRest.luau: The fire of the forge. It lasts for a few beasts in a row, one small flame for each, and then the forge rests. Until it is hot again the gold button i
- src/client/UI/Screens/ForgeShelf.luau: The stone ledge in front of the forge. The pieces on it are solid, the forge shows them; this writes the numbers on them and feels the fingers: how m
- src/client/UI/Screens/Gate.luau: Between two waves: go home with the loot, or walk on through the barrier that has just burst. In the middle the seconds until the last enemies come back, b
- src/client/UI/Screens/Gifts.luau: The gifting menu. Only the owner of the game has it, and the server asks again for every gift (Systems/Gifts). Left page: who gets it, somebody in this se
- src/client/UI/Screens/Grimoire.luau: Your grimoire. Left page: the book itself, its level and the way to the next one. Right page: its four spells, and every book there is. Tap one to look
- src/client/UI/Screens/Guide.luau: The tutorial on screen: one short line at the top, how far you are, a pointer at the button to use, and Skip. The steps themselves and the gold line on th
- src/client/UI/Screens/Home.luau: The first page of the book. Left: you, your power and what you hold. Right: the lobby as a manga page. The big panel is the next fight, the six below it ar
- src/client/UI/Screens/Hud.luau: The top right corner. In the town: your book, what you own, and below it one tap to everything there: fight, forge, grind, sell, enhance, skills, donate. In
- src/client/UI/Screens/Lesson.luau: The three lessons of the very first fight: attack, dodge, ultimate. The world runs in slow motion and steps back behind a shade, one word in the middle s
- src/client/UI/Screens/Map.luau: The map. Right page: six levels at a time as a road through an ink drawing, with the rebirth at its end. Left page: the level you tapped, the power it asks 
- src/client/UI/Screens/Menu.luau: Opens the book at the right page and keeps track of where the player is. The forge is no page but a place of its own. 
- src/client/UI/Screens/Moment.luau: "You got stronger." A star with a ribbon for every new level, and the words over the scene of a rebirth: blank pages close around the player in the world
- src/client/UI/Screens/Places.luau: Big signs over every place you can walk up to, seen from far away: the shops and the forge in the town, and over every station of Power Level Grinding ho
- src/client/UI/Screens/Prompts.luau: What appears when you walk up to something: its name, what happens, and the key (or a tap on phones). Draws every ProximityPrompt whose Style is Custom.
- src/client/UI/Screens/Race.luau: The speed run: a small clock at the top with the waves won so far. Nothing here stops anybody, and the Home button of the screen goes home at once. It come
- src/client/UI/Screens/Rebirth.luau: Rebirth. Left page: what grows, the little that starts over, and the button you hold. Right page: the Lost Chapters, a new way to play every fifth rebir
- src/client/UI/Screens/RoundCard.luau: The ink band that sweeps in when a round starts: "Wave 4" with the power it needs, or a boss with rays and a line. Also what a round paid, a perfect d
- src/client/UI/Screens/RunEnd.luau: How a run ends. "You fell": your power beside the power that the wave asked for, and the three ways to get stronger. "Home safe": what you brought back, 
- src/client/UI/Screens/Satchel.luau: The bag in the corner while a run is on. It fills up from below, bumps when a piece lands in it and says when it is full. What was picked up hops from t
- src/client/UI/Screens/Sell.luau: The chest. Left page: what you brought home, one level after the other, because emblems only work with others from their own level. Right page: the piece y
- src/client/UI/Screens/Settings.luau: Settings and gift codes. Every change works at once. 
- src/client/UI/Screens/Shop.luau: The shop. Right page: everything for sale in two groups. Left page: exactly what the chosen thing does, its live price and one button. Nothing blinks or ru
- src/client/UI/Screens/Spells.luau: The four spells of your grimoire. Skills are learned here and every spell is raised with ink, without an end. What a spell learned stays when you change 
- src/client/UI/Screens/Start.luau: The first minute: pick a kind of magic, watch the free book arrive (the Library shows that), then choose a clan. 
- src/client/UI/Screens/Tags.luau: What floats above every player: the clan's sign, the name, the rank and the power, with a gold VIP mark for those who have it. Your own shows in the lobby 
- src/client/UI/Screens/Toast.luau: Short messages under the top of the screen, and the two dark bands of a cutscene. 
- src/client/UI/Screens/Train.luau: Power Level Grinding. Right page: the stations of one level, four free ones above, below them three for a little Robux and the golden one, each with its n
- src/client/UI/Screens/Upgrades.luau: The skill shop. Two big skills on each page: what you have, what the next level gives, and the price on the button. Strength, luck, bag and drops come 
- src/client/UI/Screens/Vessel.luau: The vessel of the Endless Library: torn pages fill it, then a knight climbs out. Left page: how full it is. Right page: every knight with its chance, a c
- src/client/UI/Screens/Walk.luau: The button for the Aura Walk: slow steps with both hands in the pockets, just to look good. Round and dark, with a ring in the colour of the grimoire that 
- src/client/UI/Screens/Walls.luau: The sign on the next barrier: the burning stone and the power that the wave behind it asks for, in green, gold or red beside your own. It hangs in the wor
- src/client/UI/Screens/Welcome.luau: Welcome back: what your squad earned while you were away, and the button that takes it. 
- src/client/UI/init.luau: The screens. Other scripts only use the functions in this table; everything else in this folder is private. UI.start()  UI.open(page, detail)  UI.close()  UI.visit
- src/client/init.client.luau: Starts everything on this player's side. A missing or broken part never stops the others. Now and then Roblox starts scripts a moment before everything has arr
- src/server/Systems/Access.luau: This decision stays on the server. Local unpublished files have no CreatorId. Only that case uses the verified user creator of place 94205355160193. 
- src/server/Systems/Blank.luau: What a brand new save looks like, and how an old or odd one is put right. Never trusts what the store returns. 
- src/server/Systems/Boards.luau: The three leaderboards: highest power, Robux donated and time played. Everything is counted here on the server. The lists change every five minutes, on the 
- src/server/Systems/Bond.luau: The bond with the beast at your side: it grows with every round you win together and with training. At a new stage the phone hears "bond" and shows the change
- src/server/Systems/Books.luau: Grimoires: the free first one, the altar, wearing one, and book levels. 
- src/server/Systems/Bosses.luau: How a boss fights: not one attack after a long wait, but rows of them, which it knows by heart. The rows of every phase stand with the boss in Content/Areas
- src/server/Systems/Chapters.luau: The Lost Chapters on the server: the second grimoire, the notes after a boss, the giant beast, Red Ink, the open page and the pen. Which of them a player 
- src/server/Systems/Cheats.luau: Shortcuts for testing: only for the verified owner, even in Studio. The TEST tab on the left edge of the screen has the useful ones (Controllers/Tester). Al
- src/server/Systems/Codes.luau: Gift codes. This list never leaves the server. A gift is worth a number of waves in the best area, so it is never too small later and never too big early. 
- src/server/Systems/Daily.luau: The 28 nights on the server: one gift a day by the server's own clock, and the look a player wears. A night is marked as taken before anything is handed out,
- src/server/Systems/Donations.luau: Donations. Finds the donation products of this game, opens Roblox's payment windows and counts what Roblox confirms. Nobody gets anything for it in the g
- src/server/Systems/Fight.luau: The fighting in one run, as plain numbers: no parts and no remotes, so a test can play an hour in seconds. Runs.luau feeds in places and rounds; everything t
- src/server/Systems/Flags.luau: Off switches. Starts from Config.Flags and reads a live record every minute, so a broken part can be turned off without publishing again. In Studio's command
- src/server/Systems/Forge.luau: The forge on the server: beasts from five emblems (the very first one from four), three in a row and then it has to cool down, grimoires and power-ups, stars
- src/server/Systems/Forms.luau: Which body a devil wears: the Kid in peace, the Adult from the first blow until the run is over, also in the pauses at a wall. The phones only read it (attri
- src/server/Systems/Friends.luau: Playing with friends: who is here together. Every friend in the same server brings a little more ink, power and loot, see Config.Friends. Roblox does not a
- src/server/Systems/Gifts.luau: The receiver never learns who sent it: no message, save or list names the sender (wish of 28 Dec). Gifts from the owner of the game (Rules/Gifts says what th
- src/server/Systems/Guard.luau: Checks what a phone sends: right types, sane ranges, not too often. The rules come straight from Net.Requests. check() returns the cleaned arguments, or nil 
- src/server/Systems/Lessons.luau: The very first fight of the game, right after the choice of a grimoire. It is always won. Three times the world slows down until the player has pressed one
- src/server/Systems/Library.luau: The Endless Library: vessels, beasts and ally knights. 
- src/server/Systems/Link.luau: The only server file that touches remotes. Creates them from Net, checks every message with Guard and hands good ones to whoever called Link.on(name, fn(playe
- src/server/Systems/Loot.luau: Loot on the server: what enemies drop, picking it up, the bag, the chest at home and selling. The server decides everything; a phone only walks and says what 
- src/server/Systems/Offline.luau: Pay for the time away. Worked out when a player comes back and shown until they collect it. If they leave without collecting, it is added anyway, so nothin
- src/server/Systems/Outfit.luau: What everybody else can see of a player: attributes on the Player, and the numbers in Roblox's own list. 
- src/server/Systems/Pay.luau: Hands out what a won round is worth: power, ink, colour, torn pages, books and collection slots. Every other part of the game that gives or takes ink or power 
- src/server/Systems/People.luau: Everyone playing right now: their save, worked-out numbers and what only lasts for this visit. Call People.changed(person) after touching a profile: numbers
- src/server/Systems/Profiles.luau: Loads, locks and saves. One server owns a save at a time, and a save that cannot be read is never replaced by a fresh one. In Studio without data store ac
- src/server/Systems/Rebirth.luau: Choosing a clan, and rebirth: the power level starts over, everything else stays, and power comes back faster. 
- src/server/Systems/Runs.luau: A run: from walking up to the first barrier until you go home or fall. One private run for each player. A level is a straight line of circles with a barrier b
- src/server/Systems/SelfTest.luau: Runs once when Play is pressed in Studio and prints one line per system, so a broken part is seen at once. 
- src/server/Systems/Shop.luau: The Robux shop. Opens Roblox's payment window, hands goods out exactly once for every payment and runs the clocks of bought boosts. The list is Content/Shop, 
- src/server/Systems/Skills.luau: Learning spells and raising their ranks with ink, in the lobby. 
- src/server/Systems/Statues.luau: The top three of each leaderboard stand in the Hall of Names as statues of gold, silver and bronze. Every statue is the player's own avatar, posed once and
- src/server/Systems/Stay.luau: Farming past Roblox's limit of 20 idle minutes. The player is sent into a fresh server of the same game with a note whether auto-farm was on, and the new serv
- src/server/Systems/Steps.luau: Tells Roblox's own dashboard how far new players get. Nothing personal, nothing outside Roblox. 
- src/server/Systems/Tiers.luau: Beasts that follow a player home when a boss falls. The server rolls (Rules/Tiers) and writes the beast into the save at once: it is no loot, it needs no roo
- src/server/Systems/View.luau: What a player's screen knows: their save plus worked-out numbers. Sends only the parts that changed, at most ten times a second. 
- src/server/Systems/World.luau: Moves players between areas. Built areas are models in Workspace.World named after the area id; one that is missing from the place file is built here, and an
- src/server/Systems/Yard.luau: Power Level Grinding: beasts train at their player's station for as long as that player is in the lobby. Pays every second, more while the player strikes in t
- src/server/init.server.luau: Starts the server: every system, every message a phone may send, and the clock that drives the fights. Loot, Forge, Yard and Chapters are found by name, so the
- src/shared/Config.luau: Every number that sets the pace of the game. Change numbers here and nowhere else, then run tools/test.sh: a bot plays the game and checks the milestones. 
- src/shared/Content/Areas/chimewick.luau: Area 1. A small bell village at dusk. Its square is the hub. 
- src/shared/Content/Areas/kilnDeep.luau: Area 3. Furnaces and rivers of molten glass under black rock. 
- src/shared/Content/Areas/kiteReach.luau: Area 5. Sky cliffs, windmills and giant kites. Nobody can fall off. 
- src/shared/Content/Areas/lastPage.luau: Area 8. Sealed at launch, but its gold palace hangs in every sky. Planned bosses: The Red Pen, The Unwriter. 
- src/shared/Content/Areas/mirrorwinter.luau: Area 6. A frozen lake that holds the aurora. Ships sealed if its look is not finished in time. 
- src/shared/Content/Areas/paperwood.luau: Area 2. A forest of folded paper: red, gold and teal once restored. 
- src/shared/Content/Areas/saltstair.luau: Area 4. A drowned harbour with ships hanging on chains. 
- src/shared/Content/Areas/sleepingGiant.luau: Area 7. Sealed at launch. Planned bosses: Burr the Roller, Baron Flea. 
- src/shared/Content/Beasts.luau: Every beast. Damage: 1 = one second of the player's normal damage. An ultimate grows with rarity: uncommon 9, rare 18, epic 22, legendary 26, mythic 32. Kit
- src/shared/Content/Born.luau: Who can come out of the forge, worked out from Content/Devils and Content/Grimoires, so nobody keeps a second list. A beast has a rank from F to SS. It comes 
- src/shared/Content/Clans.luau: The four clans. Perks work from the first minute and are all worth about the same. 
- src/shared/Content/Daily.luau: The 28 nights: what each day's gift holds. After the last one they start again from the first. waves = ink, counted in won waves of the player's best level. 
- src/shared/Content/Devils.luau: The beasts a player can own: a monster for every rank from F to SS, and the devils, who stand above all ranks. Only the forge has them. A devil brings the g
- src/shared/Content/Elements.luau: The ten kinds of magic. Colours come from docs/STYLE.md. 
- src/shared/Content/Grimoires.luau: Every grimoire. Spells come from the element unless a book lists its own. 
- src/shared/Content/Grind.luau: Every number behind loot, the bag, selling, forging and luck. Change them here and nowhere else, then run tests/loot and tests/grind: they check that chances
- src/shared/Content/Loot.luau: What enemies leave behind. One piece for each rank, each with its own shape, one trophy for each captain, and the Devil Emblem. In the forge they are the embl
- src/shared/Content/Ranks.luau: The eight ranks, from worst to best. Loot and beasts share them, so a player learns one ladder. Not to be confused with Config.Ranks, the titles a player get
- src/shared/Content/Recipes.luau: Everything the forge can make, in the order the screens show it. beast  five emblems of one rank. What comes is in Rules/Mix, where the five may also diffe
- src/shared/Content/Shop.luau: Everything sold for Robux. A pass is bought once and kept forever, a product can be bought again and again. random = true: it touches chances (rolls, luck, or
- src/shared/Content/ShopIds.luau: The number Roblox gives each shop item. Make the items in Creator Hub under Monetization, then type the numbers here. 0 means there is no such item yet: un
- src/shared/Content/Sounds.luau: Every sound and song by name. All of them are our own, made in code by sounds/*.py, which also writes this file: change the recipes there, not the numbers h
- src/shared/Content/Spells.luau: Four spells per kind of magic: basic, skill1, skill2, and burst (the ultimate when you have no beast). Damage: 1 = one second of normal damage. Basic about 
- src/shared/Content/Swarm.luau: Small creatures that pour in while a wave is fought, another kind in every place. They are no part of the wave: they give no kill and no loot, and they are g
- src/shared/Content/Ten/deadweight.luau: Deadweight, the first of the ten devils: gravity. It joins the forge when `open` is true. See the end of Content/Devils. 
- src/shared/Content/Ten/halfpast.luau: Halfpast, the second of the ten devils: time. It joins the forge when `open` is true. See the end of Content/Devils. 
- src/shared/Content/Ten/strikethrough.luau: Strikethrough, the third of the ten devils: the sword. It joins the forge when `open` is true. See the end of Content/Devils. 
- src/shared/Content/Tiers/archdrake.luau: Crimson Archfiend Drake, a Legendary beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/Tiers/ashimp.luau: Ash Imp, a Common beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/Tiers/bonecrawler.luau: Bone Crawler, an Uncommon beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/Tiers/cinderhound.luau: Cinder Hound, a Common beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/Tiers/colossus.luau: Infernal Colossus, a Legendary beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/Tiers/frostmaul.luau: Frostmaul, a Rare beast that follows players home after boss fights. See init.luau beside this file. Each blow has a companion version and a telegr
- src/shared/Content/Tiers/gloombat.luau: Gloom Bat, an Uncommon beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/Tiers/hellmaw.luau: Hellmaw Serpent, a Rare beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/Tiers/init.luau: The beasts that follow a player home after a boss fight, in four tiers. They never come out of the forge, and no luck, charm or shop item changes their 
- src/shared/Content/Tiers/rivetclaw.luau: Rivetclaw, a Common beast that follows players home after boss fights. See init.luau beside this file. Each blow has a companion version and a tele
- src/shared/Content/Tiers/squallfin.luau: Squallfin, an Uncommon beast that follows players home after boss fights. See init.luau beside this file. Each blow has a companion version and a t
- src/shared/Content/Tiers/veilstalker.luau: Veilstalker, a Rare beast that follows players home after boss fights. See init.luau beside this file. 
- src/shared/Content/init.luau: Everything the game contains, by id. Reads its children; never edit this file to add content. Content.area.chimewick, Content.areas (in order), Content.knight
- src/shared/Developer.luau: A UI hint set by the server. Changing it on a device cannot unlock any action. Purchases and test tools separately verify the sender in Server.Systems.Access. 
- src/shared/Kit/After.luau: What an ultimate leaves behind. The ground stays marked for a while, deeper beasts leave it burning, and the later blows of an epic or better one hit again. Ever
- src/shared/Kit/Aura.luau: Ready-made aura pieces to mix. Each returns a function for s:aura(...). A look can also draw its own. c.bone(name) is a bone's place in the world, c.root the grou
- src/shared/Kit/Avatar.luau: The body of a player as a set of bones, so that a robe can be drawn for any avatar: its limbs lead, the cloth follows. Every bone is the middle of one limb. In 
- src/shared/Kit/Blaze.luau: Real fire for every burning beast: ragged tongues with a hot heart and dark tips, black smoke, embers, burning ground, cracks that creep and glow, and a crater o
- src/shared/Kit/Change.luau: How a devil changes its form. The Kid is caught by its own power, pieces of its element fly up and shut it into a shell, the shell beats twice and bursts, and t
- src/shared/Kit/Cloth.luau: Cloth that hangs and flows: capes, mantles, cloaks, ribbons. Inside it is a net of points that feel their own weight, the air they are pulled through, and the ba
- src/shared/Kit/Cutscene.luau: One ultimate from the tap to the moment the camera comes back. Numbers only: the game's Stage and the preview tool both ask it where the camera stands, how da
- src/shared/Kit/Depth.luau: How deep an ultimate goes. A common beast gets a quick, small one. The top rank gets a whole scene in several layers that leaves the ground burning. Numbers only
- src/shared/Kit/Draw.luau: What effects draw with. Every frame an effect says what should be on screen at time t, and nothing else has to be created, moved or cleaned up. The same calls wor
- src/shared/Kit/Ease.luau: Small sums for motion. x is always 0 to 1. how far t is between a and b, from 0 to 1. Ease.at(t, 0.2, 0.6) 
- src/shared/Kit/Emits.luau: Living fire, smoke, embers, dust and mist: what d:emit(name, at, size, scale) can pour out. The engine moves these particles itself, so a whole burning arena cos
- src/shared/Kit/Feel.luau: How hard things land. One place decides hit-stop, knocks, throws and dust, so every fight in the game feels the same. power 1  quick blow      a short stop and a 
- src/shared/Kit/Floor.luau: What an attack does to the floor. Floor.warn shows enemy attacks before they land, drawn from the same pieces the server tests with, so what is drawn is exactly 
- src/shared/Kit/Generic.luau: The body anything gets while it has no look file of its own: a hooded page guard, a masked giant, a round little beast or a plain book, in the colours of its m
- src/shared/Kit/Legs.luau: Keeps feet on the ground. Give it the keys of a clip and it adds the keys for the legs, so the body can crouch, lean and jump while every foot stays where it stan
- src/shared/Kit/Pose.luau: Works out where every bone is at a moment. No parts here, so tools can use it too. 
- src/shared/Kit/Realm.luau: The beast's own world. While a deep ultimate plays, painted paper rolls down all around the fight, ink runs over the floor, and at the end both run back and the 
- src/shared/Kit/Sheet.luau: Builds a model sheet: bones, shapes, colours, animation clips and aura for one creature or book. A look file returns function(s) ... end and calls the functions 
- src/shared/Kit/Standin.luau: A plain player figure, for previews only. The game uses the player's own avatar. It has the joints of a real one, so it can wear the robe: Standin(accent, { cl
- src/shared/Kit/Stroll.luau: The aura walk: hands in the pockets, chest out, chin down, long and slow and heavy steps. This is the movement itself as numbers, one for everybody: Controllers
- src/shared/Kit/Water.luau: Water pieces that several creatures and spells share. t is seconds since the piece began. 
- src/shared/Kit/init.luau: Everything a look or effect file needs: local Kit = require(ReplicatedStorage.Shared.Kit) 
- src/shared/Looks/Areas/Air.luau: Small life in the air around this player: page scraps, seeds and ink motes. Nobody else sees them, and they stay near the camera, so 20 players cost no mor
- src/shared/Looks/Areas/Folk.luau: The people and cats who live in an area. Each player's own device makes and moves them, so they cost the server nothing. They walk their rounds, do their 
- src/shared/Looks/Areas/Letters.luau: The ink script: the one invented writing of this world, for seals, stones, books and spells. It is made of drops, flat brush strokes and bowls and has 
- src/shared/Looks/Areas/Light.luau: The light of the world: day, evening, sunset, night, and the plain light of a blank page. An area picks one and says what it changes: { base = "day", air
- src/shared/Looks/Areas/Motion.luau: Everything in the scenery that moves: trees in the wind, banners, bells, boats, birds and clouds, and things that answer the player, such as planks that
- src/shared/Looks/Areas/Paint.luau: What a part looks like while its page is wiped: cool stone with ink lines and warm windows. Keep the path brighter than nearby rocks, even before the fir
- src/shared/Looks/Areas/Seals.luau: The great seals: walls of magic between the player and the next fight. Every area has nine: 1 in the great gate, 2 to 8 between the duel rings, 9 at the 
- src/shared/Looks/Areas/Sight.luau: Houses step aside for the camera: one that stands between it and the player vanishes until the view is free again. Only in the square, where people walk 
- src/shared/Looks/Areas/Ways.luau: The shortest free way through the square, for the gold arrows: around the shops and between the towers of the grinding hill. The world builder writes down
- src/shared/Looks/Areas/chimewick.luau: Vigil Hold and the war fields of Chimewick. The hold stands in a low golden sun and never loses its colour. The fields behind the great seal start as
- src/shared/Looks/Areas/kilnDeep.luau: Kiln Deep: a red dusk inside a burning mountain. Cold violet shadows, and warm light from below, where the lava is. 
- src/shared/Looks/Areas/kiteReach.luau: Kite Reach: cold storm light with one gold break in the clouds. The wind blows everything one way, and fast. 
- src/shared/Looks/Areas/mirrorwinter.luau: Mirrorwinter: a low rose and gold sun over snow, long blue shadows, and ribbons of cold light high above. 
- src/shared/Looks/Areas/paperwood.luau: Paperwood: late sun through the leaves of a very old forest. Green haze, gold shafts of light, and pages that fall like leaves. 
- src/shared/Looks/Areas/saltstair.luau: Saltstair Harbor: a stormy teal evening. Warm low sun on salt and bone, cold light under the water. 
- src/shared/Looks/Beasts/Shared/Grim.luau: What the fierce beasts (rank F to SS) are built from: thorns, blades, wings that fold like a cloak, and four legs that hunt. 
- src/shared/Looks/Beasts/Shared/Spot.luau: An aura is drawn in its beast's own size and travels with it. These two hold on to a place in the world, for whatever a beast leaves behind: paw p
- src/shared/Looks/Beasts/Shared/Stick.luau: A square stick from a to b on one bone: bones, matches, the pieces of a horn. 
- src/shared/Looks/Beasts/Shared/Tier.luau: The light a dropped beast stands in. Its colour says how rare the beast is: grey common, green uncommon, purple rare, gold legendary. It lies unde
- src/shared/Looks/Beasts/amberhorn.luau: Amberhorn: a heavy beetle whose shell is clear amber, with a live seed glowing inside it. Habit: it scrapes the ground with one foot and waits for s
- src/shared/Looks/Beasts/archdrake.luau: Crimson Archfiend Drake, Legendary. It swallowed a sunset once, whole, and nobody has seen that evening since. Half devil, half dragon: it stands up
- src/shared/Looks/Beasts/ashimp.luau: Ash Imp, common: what was left in the tray when a box of matches had burnt down, and it woke up angry. A crust of grey ash over embers, burnt matches f
- src/shared/Looks/Beasts/bonecrawler.luau: Bone Crawler, uncommon: it was buried under a castle wall. One night it got up, and the wall came along. Bones below, stones on its back with the 
- src/shared/Looks/Beasts/cairnhorn.luau: Cairnhorn, rank D: travellers piled stones on a grave for a thousand years. One winter the grave got up. It has carried the stones ever since. Habit
- src/shared/Looks/Beasts/candlehorn.luau: Candlehorn: a slender stag with brass antlers that hold eight candles. Their wax has run down into a mane and four white socks. Habit: one candle g
- src/shared/Looks/Beasts/cinderhound.luau: Cinder Hound, common: a sighthound split out of one burnt log. It is so thin that the wind goes through it, and it has no fire left except in its 
- src/shared/Looks/Beasts/colossus.luau: Infernal Colossus, Legendary. They chained a mountain because it walked. The chains were never enough. It is not one stone but many: slabs that hang 
- src/shared/Looks/Beasts/deadweight.luau: Deadweight, the Adult. Gravity belongs to it: rubble circles round it, the ground sinks under its steps, and what it points at gets heavier or lose
- src/shared/Looks/Beasts/drownlight.luau: Drownlight, rank B: ships followed a lamp into the deep water, and none came back to say who carried it. Habit: it lets the lamp swing in front of 
- src/shared/Looks/Beasts/duskwyrm.luau: Duskwyrm, rank SS: it wrote the first evening. It has been angry about every morning since. Habit: it carries the night between its horns. When it lo
- src/shared/Looks/Beasts/emberhound.luau: Ember Hound, rank F: the gate it guarded burnt down three hundred years ago. It is still on its chain, and the fire is still in its ribs. Habit: it
- src/shared/Looks/Beasts/frostmaul.luau: Frostmaul, an old glacier ape. Its knuckles are ice axes with layers of trapped blue light. Its hood of ice splits into two ridges over the brow and
- src/shared/Looks/Beasts/gatewarden.luau: Gatewarden, rank S: it stood at the wall for a thousand years and counted everyone who went through. Then it got up. Habit: it knocks. The ring in 
- src/shared/Looks/Beasts/gloombat.luau: Gloom Bat, uncommon: it is cut out of the dark between two street lamps and never quite sewn together. Every time it moves too fast it falls apart in
- src/shared/Looks/Beasts/halfpast.luau: Halfpast, the Adult: a gentleman with six arms, a striped waistcoat, a monocle that is a clock and wings of clock hands in front of a great dial. Tim
- src/shared/Looks/Beasts/hellmaw.luau: Hellmaw Serpent, Rare. It lived in a volcano until it had swallowed it. Black plates lie over it like roof slates, and between every two of them you c
- src/shared/Looks/Beasts/hivecrown.luau: Hivecrown, rank SS: a swarm that learned to stand upright. Black shell with a green sheen, eyes made of many small lights, four arms, and four wings
- src/shared/Looks/Beasts/hollowstag.luau: Hollow Stag, rank A: hunters shot it on the last night of autumn. The winter moved into it, because it was empty. Habit: it stands without breathin
- src/shared/Looks/Beasts/naberius.luau: Naberius, the Adult: the landlord of the empty room. He is what stands outside the window at night. A black robe with thin white edges, tall ringed h
- src/shared/Looks/Beasts/overlord.luau: Infernal Overlord, the Adult. It burnt the first library and was crowned for it; the crown broke, the fire did not go out. A black block of a body wi
- src/shared/Looks/Beasts/puddle.luau: Puddle: a baby whale who carries her own piece of the sea. A wobbling ball of water with sand, coral and fish in it, and a folded paper boat sailing on
- src/shared/Looks/Beasts/rivetclaw.luau: Rivetclaw drags a broken ship's boiler along the seabed. Its copper claws are shears. The whistle on its back vents as the jaws snap. 
- src/shared/Looks/Beasts/shardtail.luau: Shardtail, rank C: it hatched behind the great window of the hall and broke it to get out. It has worn the pieces ever since. Habit: it holds its st
- src/shared/Looks/Beasts/smokestack.luau: Smokestack: a hermit crab that lives in a brick furnace. It has never found out who else lives in there. Habit: it knocks on its own door, and some
- src/shared/Looks/Beasts/squallfin.luau: Squallfin flies on a pair of sailcloth fins split like the tips of a quill. Three kite knots carry the charge from its streaming tail back to its pr
- src/shared/Looks/Beasts/strikethrough.luau: Strikethrough, the Adult: a swordsman who has bound his own eyes. A red line lies across the blindfold and runs on beside his face like a spear,
- src/shared/Looks/Beasts/tollwing.luau: Tollwing, rank E: when the bell towers fell, something was asleep in the biggest bell. It never took the bell off. The bell is its ribs now, and the 
- src/shared/Looks/Beasts/veilstalker.luau: Veilstalker, Rare: a tall, thin hunter. The mist is its veil. It hangs from the antlers over its face, and only two things lift it: its own two fi
- src/shared/Looks/Bosses/chainSal.luau: Chain Sal: rules the harbour with one hand. Her hair breaks like a storm wave, a paper boat rides on it, and she swings real ships for fun. Habit: le
- src/shared/Looks/Bosses/crackbell.luau: Crackbell: the hermit king of the bell tower. He wears the great bell he broke as armour and fights with its clapper. He can duck inside. The crack 
- src/shared/Looks/Bosses/dob.luau: Dob the Drum: a siege drummer. A war drum bound to his chest, bronze cymbals for shoulder plates, a war horn on his back. 
- src/shared/Looks/Bosses/edgewise.luau: Edgewise: a duelist cut out of one sheet of black and red paper with gold on every edge, and two-faced: the front smiles coldly, the back is a snarli
- src/shared/Looks/Bosses/grandmotherCrease.luau: Grandmother Crease: the oldest lady of Paperwood, on top of a robe folded like a letter, eight pleats tall, written on from hem to throat. S
- src/shared/Looks/Bosses/kilnjaw.luau: Old Kilnjaw: the first furnace of the Deep, still lit. A kiln for a head, black slag and iron over a molten heart, a beard of dripping glass, and a ch
- src/shared/Looks/Bosses/kiteDuke.luau: The Kite Duke: a pale nobleman who never touches the floor. A torn storm kite holds him up by glowing strings. Habit: a string jerks one knee up. He 
- src/shared/Looks/Bosses/ladyFrostpane.luau: Lady Frostpane: a queen made of window glass. Her gown is twelve panes of ice round a cold light, and there is a crack in her cheek. Habit: fans
- src/shared/Looks/Bosses/puffCullet.luau: Puff Cullet: a glass-blower who holds his breath for a living. He wears a furnace bellows for a hump, and his cheeks are glass with the fire still 
- src/shared/Looks/Bosses/rimeSkater.luau: Rime the Skater: the fastest thing on the frozen lake. Hands behind his back, blades with curled tips, hair frozen by his own speed. Habit: lifts o
- src/shared/Looks/Bosses/tidewright.luau: The Tidewright: an old shipwright who builds the sea by hand. Behind the ribs of an unfinished hull he carries the tide, a half-built boat is his h
- src/shared/Looks/Bosses/weathervaneRook.luau: Weathervane Rook: a walking castle tower with battlements for a collar. A bronze arrow turns on his helm and he trusts it more than his eyes. 
- src/shared/Looks/Devil.luau: What every devil is made of, Kid and Adult: blocks with cut edges, raised pale marks, heavy horns in segments, hair cut like paper, angular wings with a glowin
- src/shared/Looks/Gem.luau: The hearts of the grinding place: a great cut stone that floats between claws over its dais. A beast's blow makes it ring and shed splinters of light. One builde
- src/shared/Looks/Grimoires/Shared/Binding.luau: Bookbinding: the skeleton, curved pages, turning leaves and flat cover shapes that every grimoire is made from. Only the craft lives here. O
- src/shared/Looks/Grimoires/Shared/Dark.luau: What the books of the ten devils share: black, grey, white and one red, white edges round black shapes, and films told in short words. Nothing 
- src/shared/Looks/Grimoires/Shared/Ink.luau: Living pages: pages that turn by themselves, and drawings that move on the two pages the reader sees. The player looks at the pages all the time
- src/shared/Looks/Grimoires/Shared/Sketch.luau: What dark pages show: blades, eyes, storms and stone, drawn with a few bright lines and no filling. x, y and sizes as in Ink: 1 is half the w
- src/shared/Looks/Grimoires/bellHymnal.luau: Bell Hymnal: opened wide, both covers together are one bell, with a clapper hanging from the spine. Habit: it swings on a yoke nobody holds, and
- src/shared/Looks/Grimoires/blackWindow.luau: Black Window: the book of Naberius. Two black shutters, and behind them there is no paper, only a night full of stars. Habit: somebody knocks f
- src/shared/Looks/Grimoires/blankBook.luau: The Blank Book: plain white, with a broken ring of ink behind it. Every five levels the drawing on it gets further, and the ring closes at twenty
- src/shared/Looks/Grimoires/boxSet.luau: Box Set: the book of Blockquote. It opens into another one of itself, and that one does too. The covers are tiles in rows that can be pushed from on
- src/shared/Looks/Grimoires/buriedSun.luau: Buried Sun: the grievance of Adramelech. Two halves of an iron sun, barred and bolted over something that is still burning. Habit: once a minute 
- src/shared/Looks/Grimoires/cinderbound.luau: Cinderbound: the book that burnt the first library and was never let go of. Two charred hands hold it open; every five levels they glow brighte
- src/shared/Looks/Grimoires/coldRead.luau: Cold Read: the book of Rimejaw. It lay on a mountain until the winter had grown through every page. The covers are two jaws of black ice with teet
- src/shared/Looks/Grimoires/crossedOut.luau: Crossed Out: the book of Strikethrough. Somebody went through it with a sword instead of a red pen. Both covers have lost a corner, bandages hol
- src/shared/Looks/Grimoires/flyleaf.luau: Flyleaf: the book of Quillflock. Its covers are wings and its bookmark is the skull of the raven that used to own it. Count the pages in the evenin
- src/shared/Looks/Grimoires/frostPsalter.luau: Frost Psalter: opened, the whole book is one six-armed snow crystal. Two arms grow from the spine, two from each cover. Habit: it breathes out
- src/shared/Looks/Grimoires/hearthbook.luau: Hearthbook: a fireplace that shuts. Brick walls for covers, a chimney for a spine and a log fire where the pages meet. Habit: it breathes like b
- src/shared/Looks/Grimoires/hollowHive.luau: Hollow Hive: the hymn book of Beelzebub. Its covers are the wing cases of something that never hatched, and every word in it has wings. Habit: t
- src/shared/Looks/Grimoires/kiteAlmanac.luau: Kite Almanac: a storm kite with a weather book inside it. The spine and one long yard are its spars. Habit: it keeps pulling at its string, as 
- src/shared/Looks/Grimoires/lightsOut.luau: Lights Out: the book of Snuffwick. Somebody read it by candlelight until the candle began to read back. The covers are the wings of a moth, the s
- src/shared/Looks/Grimoires/looseLeaf.luau: Loose Leaf: a book whose thread snapped. Rings of wind hold the covers near each other and the pages do as they like. Habit: one page slips out, 
- src/shared/Looks/Grimoires/matchbook.luau: Matchbook: a red card book with a comb of matches standing in its spine. One is always lit. Habit: the flame hops from match to match, and the bo
- src/shared/Looks/Grimoires/moltenLedger.luau: Molten Ledger: two church windows of coloured glass, and a small furnace pot on the spine that never cools. Habit: the ink is still running. I
- src/shared/Looks/Grimoires/moonlessVerse.luau: Moonless Verse: the songs of Lilith. Two black wings are its covers, and they only open after dark. Habit: when somebody reads over your shou
- src/shared/Looks/Grimoires/mudbound.luau: Mudbound: two slabs of dug up stone with mud, moss and mushrooms still on them, and a fossil set in the front. Habit: the worm that lives in the s
- src/shared/Looks/Grimoires/overdue.luau: Overdue: the book of Halfpast. Open, its two covers are one clock face, with a second hand that runs round the rim, a gentleman's pinstripes and a 
- src/shared/Looks/Grimoires/paperweight.luau: Paperweight: the book of Deadweight. Broken slabs of black stone, a ram's horns, and a ball on a chain that never lets it rise. Everything fall
- src/shared/Looks/Grimoires/proofreader.luau: Proofreader: the book of Proofglare. It finished reading you first. Opened, its two covers are one enormous eye with lashes, and behind it a fa
- src/shared/Looks/Grimoires/raindropReader.luau: Raindrop Reader: two drops of deep glass with water for pages. It is never quite dry. Habit: drops gather on its rim and fall, and every few
- src/shared/Looks/Grimoires/rootbound.luau: Rootbound: a flower pot that opens down the middle, with a small round tree growing out of the spine. Habit: the tree bends over to read its own 
- src/shared/Looks/Grimoires/serpentLedger.luau: Serpent Ledger: the account book of Astaroth. No thread holds it together, a snake does. It wrote down everything you did. Habit: the snake r
- src/shared/Looks/Grimoires/spilledInk.luau: Spilled Ink: the book of Bottomwell. A bottle fell over on it one night and has not run empty since. Open, its covers are one blot, the same on 
- src/shared/Looks/Grimoires/thousandFolds.luau: Thousand Folds: one sheet of paper folded into a book. White outside, red inside, held with a gold seal. Habit: it gets bored of being a book
- src/shared/Looks/Grimoires/tideAtlas.luau: Tide Atlas: maps of water that has not happened. Two great curling waves for covers, a brass telescope for a spine. Open, a small living sea runs
- src/shared/Looks/Grimoires/tidepoolTales.luau: Tidepool Tales: a scallop with pages inside, and something with four arms that lives in the gutter. Habit: it looks out, looks around, and du
- src/shared/Looks/Grimoires/windbound.luau: Windbound: a book with real wings for covers and a paper wheel on top. Habit: it cannot stop reading itself. Pages turn one after another for as 
- src/shared/Looks/Kids/deadweight.luau: Deadweight, the Kid: a small block with ram's horns that are too heavy for it, a crown of spikes, a coat cut open over a red sun, and a grin. Everyth
- src/shared/Looks/Kids/halfpast.luau: Halfpast, the Kid: silver hair, a striped waistcoat, a monocle that is a clock, and wings of clock hands in front of a dial. One hand wears a white glo
- src/shared/Looks/Kids/naberius.luau: Naberius, the Kid: a small black hood with horns that are too big, one sleeve that is too long, and a window where its face should be. It never walks. 
- src/shared/Looks/Kids/overlord.luau: Infernal Overlord, the Kid: what it was before the crown. It wears the crown anyway, far too big, hung over one horn, and one iron gauntlet of the grow
- src/shared/Looks/Kids/strikethrough.luau: Strikethrough, the Kid: it sits in the air with its legs stretched out, bound eyes, a crooked mouth and seven swords behind every shoulder that ar
- src/shared/Looks/Knights/Parts/human.luau: Grown-up heads for bosses and knights: planes instead of balls, narrow eyes under a straight brow, a real nose and jaw. `k` is the height of the 
- src/shared/Looks/Knights/Parts/moves.luau: Small tools for writing clips, and the few moves all knights share: walking, the flinch, being thrown, the fall. Every knight tunes them and adds
- src/shared/Looks/Knights/auroraCaster.luau: Aurora Caster: a hooded painter who mixes northern light on a palette of ice. Her long braids are dipped in the same colours. Habit: paints one 
- src/shared/Looks/Knights/belfryGuard.luau: Belfry Guard: a tower keeper in dark plate with a church gate for a breastplate and a whole belfry on a pole. Habit: knocks twice on her own gate
- src/shared/Looks/Knights/blot.luau: Blot: a lump of angry ink on two legs, all teeth and two burning eyes, with a corner of its page still stuck to its back. It runs bent forward, swells, 
- src/shared/Looks/Knights/bottler.luau: Bottler: a brewer whose own body broke long ago; now he lives above a great flask of molten glass in an iron cage. The cork is his hat. Habit: shakes
- src/shared/Looks/Knights/boxKnight.luau: Box Knight: a giant who lives in his own strongbox. Dark planks, iron straps, a wax seal; the lids shut when he gets nervous. Habit: hears somethin
- src/shared/Looks/Knights/brine.luau: Brine: a drop out of the deepest part of the sea, with the teeth of what lives down there. One wet teardrop, a torn fin on its back, two side fins and 
- src/shared/Looks/Knights/chorister.luau: Chorister: a cantor knight in wine red. Organ pipes stand behind him like a cathedral, his glaive is a tuning fork. Habit: taps the fork, listens t
- src/shared/Looks/Knights/cinder.luau: Cinder: a live coal that jumped out of the furnace. A black, broken lump with fire in its cracks, a molten mouth and a crest of flames. It does not wa
- src/shared/Looks/Knights/crumple.luau: Crumple: a page that somebody threw away, folded itself together again and came back angry. All corners and creases, two burnt holes for eyes and a j
- src/shared/Looks/Knights/deckhand.luau: Deckhand: an old sailor who has waited on the pier for so long that barnacles grew on his boots and a gull moved in on his hat. Habit: leans out as 
- src/shared/Looks/Knights/diverGuard.luau: Diver Guard: a deep sea diver in riveted bronze, still walking where the harbour used to be. The last of the sea is inside his helmet, so he still
- src/shared/Looks/Knights/furnaceGuard.luau: Furnace Guard: a giant with a furnace where his heart should be. Chimneys grow from his shoulders, the door in his chest stays shut, mostly. Hab
- src/shared/Looks/Knights/glacierGuard.luau: Glacier Guard: he stood on watch so long that a glacier grew on his back, with an old banner and a lost sword frozen into it. Habit: leans on th
- src/shared/Looks/Knights/gust.luau: Gust: a kite that cut its own string. Torn cloth on a crossed frame, two slit eyes and a ripped mouth with the storm behind it, bamboo hooks for hands a
- src/shared/Looks/Knights/millGuard.luau: Mill Guard: a giant dressed as the tower of a windmill, white stone below and slate above, with the whole sail wheel on his shoulder. Habit: a gust
- src/shared/Looks/Knights/netCaster.luau: Net Caster: fishes the dry harbour every night. A lobster trap for a helmet, a lamp for bait, a cape made of everything she ever caught. Habit: cla
- src/shared/Looks/Knights/planeThrower.luau: Plane Thrower: a courier who has not slept for days, with a great folded sail of parchment on his back and a dart in his glove. Habit: checks th
- src/shared/Looks/Knights/rime.luau: Rime: a splinter of the frozen lake that grew legs. A cracked crystal on four needles with one cold eye that turns to wherever you go. It steps like a c
- src/shared/Looks/Knights/ringer.luau: Ringer: a young bell knight, quick on his feet. His helm is an iron bell, and so is the weapon on his short pole. Habit: he checks whether the bell st
- src/shared/Looks/Knights/snipper.luau: Snipper: a knight who is a pair of scissors. His legs are the blades, his shoulders are the finger loops. Habit: snips the air twice, then looks with
- src/shared/Looks/Knights/snowFencer.luau: Snow Fencer: a rider of the frozen lake. Braided coat, a helm with a long red tail, a short cloak on one shoulder, a rapier of clear ice. Habit: d
- src/shared/Looks/Knights/spoolCaster.luau: Spool Caster: a stern weaver of storm wire, dressed like a bobbin. She threads lightning through a needle taller than she is. Habit: plucks the w
- src/shared/Looks/Knights/stoker.luau: Stoker: a lean fire-feeder, burnt black to the elbows, with an iron stove on his back and a shovel full of live coals. Habit: opens the lunch box, sme
- src/shared/Looks/Knights/windRunner.luau: Wind Runner: a courier of the high cliffs in light silver plate, with silk glider wings folded down the back. Habit: leans out to look for the edg
- src/shared/Looks/Loot.luau: How loot looks. Every piece is drawn fresh each frame from balls, boxes and posts, so the same drawing works on the ground, in flight, over the forge and in a s
- src/shared/Looks/Pad.luau: The stone under a station of Power Level Grinding: a round for its target, and in front of it the plate on which its player stands. Those for Robux are of metal,
- src/shared/Looks/Robes/bond.luau: What the bond with a beast does to its player. It is worn over the robe and keeps all it had before: 1 Marked: ink climbs up the right arm and burns, two 
- src/shared/Looks/Robes/marks.luau: The marks of our four clans, sewn onto a cape. Our own drawings, the same animals as in the menus (UI/Parts/Icon). marks[emblem](s, bone, half its height
- src/shared/Looks/Robes/pockets.luau: What hides the hands during the aura walk (Kit/Stroll): the sides of the coat stand out over them as two deep pockets, wide where the sleeves run in an
- src/shared/Looks/Robes/robe.luau: The robe and cape every player wears over their own clothes: dark cloth, the colours of the clan, the clan's mark between the shoulders. It grows with the
- src/shared/Looks/Targets/bell.luau: Watch Bell: a tower bell in an iron and timber frame. Every blow makes it swing, every eighth makes it ring. 
- src/shared/Looks/Targets/flock.luau: Paper Flock: folded birds that circle an old lectern. A hit one bursts into scraps and ink, and folds itself again. 
- src/shared/Looks/Targets/giant.luau: Giant's Foot: somebody enormous stands here and has not noticed. Every sixth blow, it does. 
- src/shared/Looks/Targets/golden.luau: Golden Heart: the best station of every level. Twice ringed, crowned, and taller than everything beside it. 
- src/shared/Looks/Targets/golem.luau: Stone Golem: an old gatekeeper, half out of the ground. Blows crack it until its heart shows and it bursts, then the stones find their places again. 
- src/shared/Looks/Targets/iron.luau: Iron Heart: the first of the four hearts, blue steel, for the station of 10 Robux. 
- src/shared/Looks/Targets/post.luau: War Post: a stone pillar in iron bands with a scarred shield on it. The first thing every beast learns to hate. 
- src/shared/Looks/Targets/quill.luau: Broken Quill: a pen of the Unwriter, driven into the ground. It still writes, and what it writes hits back. 
- src/shared/Looks/Targets/ruby.luau: Ruby Heart: a red cut stone in dark gold, for the station of 30 Robux. 
- src/shared/Looks/Targets/silver.luau: Silver Heart: pale and bright, with one ring around it, for the station of 20 Robux. 
- src/shared/Looks/Targets/stars.luau: Falling Stars: an old star clock. With every beat a star drops through its rings, and the beast has to catch it. 
- src/shared/Looks/Ten/Deadweight.luau: What the Kid and the Adult of Deadweight share: the head with its crack, crown and ram's horns, the red sun, and the black fire. The head is drawn on 
- src/shared/Looks/Ten/Halfpast.luau: What the Kid and the Adult of Halfpast share: a pale face with a monocle that is a clock, silver hair with clock hands stuck in it, a striped waistcoat,
- src/shared/Looks/Ten/Strikethrough.luau: What the Kid and the Adult of Strikethrough share: a pale face behind a white blindfold with a red line through it, black shining hair with a knot,
- src/shared/Looks/Ten/init.luau: What the ten devils of the person's own design share (Deadweight, Halfpast, Strikethrough, Quillflock, Bottomwell, Rimejaw, Snuffwick, Blockquote, Proofglar
- src/shared/Net.luau: Every message between phones and the server. The server creates the remotes from this list, checks every argument against it and limits how often each may be sent. UI 
- src/shared/Requests/Chapters.luau: What a phone may ask of the Lost Chapters, the ways to play that rebirths open. Same words as in Net: see Shared/Net. 
- src/shared/Requests/Daily.luau: What a phone may ask of the 28 nights. Same words as in Net: see Shared/Net. 
- src/shared/Requests/Donations.luau: What a phone may ask about donations. Same words as in Net: see Shared/Net. 
- src/shared/Requests/Forge.luau: What a phone may ask at the forge. Same words as in Net. 
- src/shared/Requests/Gifts.luau: What the owner's phone may ask of the gifting menu. The server checks again who sends it: Systems/Gifts. 
- src/shared/Requests/Loot.luau: What a phone may ask about loot. Same words as in Net. 
- src/shared/Requests/Stroll.luau: What a phone may ask about the aura walk. Same words as in Net: see Shared/Net. 
- src/shared/Requests/Yard.luau: What a phone may ask of Power Level Grinding. Same words as in Net: see Shared/Net. 
- src/shared/Rules/Adapt.luau: How strong the enemies of a round are: 1 = as strong as the round says. They never follow the player, so whoever is too weak has to grow and whoever has grown 
- src/shared/Rules/Bond.luau: The bond with a beast grows in stages, and at each one the beast and its player look and hit differently. The star of the beast is the stage; bond holds the poi
- src/shared/Rules/Boosts.luau: Adds up every boost a player has. One place, so the number on screen is the number used. Shares add up (0.1 = 10% more): damage ink gain health speed luck tor
- src/shared/Rules/Chapters.luau: The Lost Chapters: every fifth rebirth opens one. Each brings a new way to play and multiplies all power for good, by more than the one before. The list nev
- src/shared/Rules/Combo.luau: Basic spells come in rows of three: two quick ones, then a heavy one and a short breath. The phone uses this to time its presses, the server to check them. 
- src/shared/Rules/Daily.luau: The 28 nights: one gift a day. A missed day loses nothing, the next gift simply waits. Pure sums that the server pays with and the screen shows, so the card an
- src/shared/Rules/Donate.luau: Donations: Robux a player gives without getting anything for it. Roblox only sells things at a fixed price, so every amount is a product of its own, named "Do
- src/shared/Rules/Economy.luau: Pay, prices, book levels, time away and rebirth. Pure sums, no Roblox calls, so the screens show what the server does. 
- src/shared/Rules/Farm.luau: What auto-farm dares to do: which rounds it takes on, and which level pays it best. 
- src/shared/Rules/Forge.luau: The forge: what everything costs, and what loot sells for. Beasts are made from five emblems, see Rules/Mix; a recipe of kind "beast" is the short word for fiv
- src/shared/Rules/Gifts.luau: What the owner of the game can give to a player: titles and capes made for one person, beasts with a name of their own, stations of a chosen level, and everyth
- src/shared/Rules/Goals.luau: Where the gold line in the lobby leads: the next useful place. No tasks and no texts, the player decides. go: "bind" "clan" (first choices), "rebirth", "forge"
- src/shared/Rules/Heat.luau: The heat of the forge: enough for a few beasts in a row, then it has to cool down (Grind.Heat). It works with the server's clock, which is the same on every ser
- src/shared/Rules/Levels.luau: Levels: 1, 2, 3 and on without end. The open areas come one after another; after the last one they start again as a stronger version, called a tier. Every reb
- src/shared/Rules/Loot.luau: Loot rules: what enemies drop, how much the bag holds, what lasting levels add, and the loot part of a save. Pure sums that the server and the screens share. Se
- src/shared/Rules/Luck.luau: Luck: where it comes from, and the charms that add to it. The devil's chance never asks this file for anything but the Devil Ink that was bought, see Rules/Mix.
- src/shared/Rules/Mix.luau: The emblems in the forge. A mix is what lies in its five sockets, for example { "shard", "shard", "gear", "bone", "gem" }, and an empty socket is nil. The emblem
- src/shared/Rules/Odds.luau: Altar and vessel chances. The numbers here are the numbers on screen and the numbers rolled. Tables are kept in whole thousandths of a percent, so they always a
- src/shared/Rules/Parts.luau: Rules that live in their own files and plug into the core by name: loot, the forge, the training yard, the lost chapters, the bond, the daily rewards, gifts. E
- src/shared/Rules/Path.luau: Where the circles and barriers of a level are, and the way through them. A level is one straight line: the start, then a circle for every round, each behind its
- src/shared/Rules/Power.luau: The power level: the one number players chase. Damage and health come straight from it. power = might x book x book level x rebirths x boosts x skills x beast,
- src/shared/Rules/Race.luau: The speed run. Somebody far stronger than the next round asks for never waits: the last enemy falls, book and beast burst the wall with one blow, the player das
- src/shared/Rules/Rounds.luau: The rounds of a level: who waits behind each barrier, how strong they are and what they pay. A level is the list of its area, from the first wave to the capta
- src/shared/Rules/Shapes.luau: The ground shape of every attack. The server tests hits with these pieces and phones draw the floor warning from the same pieces, so what is drawn is exactly 
- src/shared/Rules/Shop.luau: The sums behind the Robux shop: what an item does for this player, if it is worth selling to them, and handing it out. Pure, so the screens can show exactly wha
- src/shared/Rules/Skills.luau: The four spells of a player and their ranks, bought with ink in the lobby. The first spell and the big one are there from the start, the two skills are learne
- src/shared/Rules/Tiers.luau: Which beast follows a player home when a boss falls: the exact chances and the roll. Nothing about the player comes in here, so no luck, no charm and nothing f
- src/shared/Rules/Titles.luau: What a player can be proud of, as one small whole number: how often they were reborn and their greatest deed. The leaderboards keep it in the same number as t
- src/shared/Rules/Turns.luau: When the leaderboards change: every five minutes, on the full five minutes of Roblox's clock and so in all servers at the same moment. now = what Workspace:Get
- src/shared/Rules/Yard.luau: Power Level Grinding: its stations, what opens them, what they pay, and how a beast grows by training. Pure sums. The server pays with them and the phone shows 
- src/shared/Theme.luau: Colours, fonts, sizes and timings for everything on screen. See docs/STYLE.md. Use these names. Never type a colour, font or tween time anywhere else. 
- src/shared/Types.luau: Shapes of everything shared between threads, server and client. Content files (areas, knights, bosses, beasts, books, spells) must match these. docs/INTERFACES.md ex
- src/shared/Util/Chance.luau: A chance in plain words, the same in every place: "31.761%", and for small ones "0.01%, 1 in 10,000". 
- src/shared/Util/Clean.luau: Collects things to undo. local c = Clean.new(); c:add(connection / instance / function); c:clean() 
- src/shared/Util/Fmt.luau: Numbers and times as players read them. 
- src/shared/Util/Signal.luau: A tiny event. local s = Signal.new(); local off = s:connect(fn); s:fire(...); off() 
- src/shared/Util/Try.luau: Loads a module that may be missing or broken, so one bad file never stops the rest of the game. 
- src/world/Grinding.luau: Power Level Grinding: a stepped hill of old stone. A level has two steps: its four free stations, and behind and above them its four for Robux. The Rebirth Bell ha
- src/world/Kit.luau: The builder every area file draws with. It only makes a list of shapes: src/world/init.luau turns the list into parts, tools/world/look.luau turns the same list into pi
- src/world/Land.luau: The shape of the land, as Roblox terrain: ground, cliffs, valleys and still water, made with noise. Every area has a file in src/world/Lands that says how high the lan
- src/world/Lands/chimewick.luau: The land of Vigil Hold and the war fields of Chimewick: a stronghold on a cliff over a deep valley, and eight old duel courts in a row among the crags. The 
- src/world/Lands/kilnDeep.luau: The land of Kiln Deep: the inside of a burning mountain. The courts are islands of black rock in a moat of lava, and in the north the lava opens into a lake.
- src/world/Lands/kiteReach.luau: The land of Kite Reach: a storm plateau so high that its cliffs end in the clouds. Eight duel courts on the open top, horns of rock where the storm broke it
- src/world/Lands/mirrorwinter.luau: The land of Mirrorwinter: a high valley of black rock and snow. The arrival court is a pool of clear ice with a deep blue hollow under it, and behind the
- src/world/Lands/paperwood.luau: The land of Paperwood: a bowl in an old forest. Its cliffs lie in thin pale layers, like the edge of a shut book, with moss on every shelf, and in the north
- src/world/Lands/saltstair.luau: The land of Saltstair Harbor: stone quays in a drowned town. The sea stands between the courts and the streets, cliffs of salt climb behind them in steps, a
- src/world/Names.luau: The Hall of Names in Vigil Hold: three tall boards for the players who have the most power, donated the most and gave the most time. The first three of each board sta
- src/world/Pattern.luau: Patterns of light that lie on stone: the net that moving water throws, and the spots of sun under a tree. All numbers go from 0 to 1 across a square, so the game an
- src/world/Plan.luau: Decides when each object of an area gets its colour back: a number from 0 to 100, compared with the area's colour percent. Near the first fight circle comes first, far
- src/world/Realm.luau: What every area has in the same place: the eight duel rings of the old wardens on one straight line, the ruined gate with the great seal, the seals between the rings,
- src/world/Relic.luau: What the old war left in the land: weapons as big as hills, broken bells, stones that still float. The story behind each of them is in the kingdom's history (docs in 
- src/world/Stalls.luau: The three stalls in the lobby: Sell takes loot for ink, Enhance makes beasts stronger, Skills are bought with ink. Each one stands on y = 0 with its front toward -z,
- src/world/Stone.luau: Walls, towers, arches, houses, statues and seals. Everything is built from courses of stone with thick trims, deep windows and worn edges, at the size of a real fortr
- src/world/Wild.luau: Rocks, mountains, old trees and plants. Everything stands on y = 0. 
- src/world/chimewick.luau: Vigil Hold, the last stronghold of the Ink Knights, and behind its great seal the war fields of Chimewick, where the bell Old Dolour hangs cracked in its tower. T
- src/world/init.luau: Turns the area plans into real parts. tools/world/bake.luau runs this in Lune, so the finished world is already in the place file. A server that finds an area missing 
- src/world/kilnDeep.luau: Kiln Deep: the forges inside a burning mountain. The warden of fire built an iron soldier as big as a hill and gave it a heart of fire, the Emberheart. The heart b
- src/world/kiteReach.luau: Kite Reach: a plateau above the clouds where the warden of storms kept a fortress in the sky. It was torn in two in the war. The anchor that held it still stands,
- src/world/mirrorwinter.luau: Mirrorwinter: the valley where the warden of frost stopped a whole battle between two heartbeats. The army still stands where it ran, and the wave that the sea
- src/world/paperwood.luau: Paperwood: the oldest forest of the kingdom. The warden of paper wrote every beast that ever lived into one book, and in the war it opened by itself. It took eigh
- src/world/saltstair.luau: Saltstair Harbor: a town that drowned in one night. The warden of the sea called a leviathan out of the deep, and the sea came with it. One harpoon stopped the be
