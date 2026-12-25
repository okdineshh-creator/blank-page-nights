# Blank Page Nights: everything you need to go on

*Written on 25 December 2026 for a Claude that has this repository and nothing else. State: version 16.5. If a page here and the code disagree, the code is right.*

## 1. The game in ten lines
A Roblox game, up to 20 players on a server. The Unwriter has wiped the colour out of the world, and you are an ink knight with one blank book. You choose fire, water, air or earth and get one free grimoire, win a first fight in slow motion, choose a clan and forge your first beast. Then you walk along a straight line of eight arenas: three waves, a boss, three waves, the main boss, and the last barrier leads into the next level. You attack only with your grimoire and your beast. They fight by themselves, your own taps go first, and only somebody who dodges beats a boss. Loot is sold or forged into beasts ranked F to SS. Power grows at the stations of Power Level Grinding. Every six levels a rebirth. At launch: 6 lands, 12 bosses, 4 clans, 16 books. Above everything stand the devils, 1 in 10,000, and they are a secret. Everything is original: names, creatures, music, text.

## 2. Where it stands
- **Version 16.5** is the newest place file: `play/BlankPageNights-v16.5.rbxl`. What is new in it, and in the versions before: `play/LOAD-INTO-STUDIO.md`. All 36 tests pass. In the real Studio the version before it ran from the start to the first boss without a red or yellow line, the rest is in `handoff/OPEN.md`.
- The code here can be newer than that file. The version it will become stands in `Config.Version`.
- **On Roblox, still private,** since 25 December, 09:49 IST: https://www.roblox.com/games/94205355160193 . The owner wants it live. Publish new versions over this game, never as a second one. What is left to do: `handoff/OPEN.md`, section 1.
- The trailer is finished, 46.8 seconds with sound, and waits for the owner's opinion (`trailer/STATE.md`). The ten devils are at number three, nine of their ten books are done.

## 3. The first hour
```bash
bash tools/setup.sh                       # programs, one minute
export PATH="$PWD/tools/bin:$PATH"
bash tools/check.sh                       # has to end with "check passed"
bash tools/test.sh "first live"           # two tests; all 36 take 8 to 15 minutes
tools/look.sh knight ringer               # a first picture in out/
```
Then read, in this order: `handoff/WISHES.md` (what the owner wants, newest wins), `handoff/OPEN.md` (what to do), `docs/RUN.md` (how a run works), and the page of your part from section 5.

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
| Making and publishing a version | `docs/SHIPPING.md`, `docs/LAUNCH_CHECKS.md`, `play/PUBLISH-STEPS.md` | `tests/ship.sh`, `play/` |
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

## 6. Sharing out the work
Sixteen sessions built this side by side, each with its own files. Good parts to give to separate sessions now:
1. **Publish:** test in Studio, private publish, check the real game (`handoff/OPEN.md`, section 1).
2. **Fight code:** faults first, new versions, tests. It is the only one that raises the version number.
3. **Trailer:** what the owner wants changed, and a second film for the Roblox page.
4. **Devils:** 03 to 10, one after the other.
5. **Beasts, first update:** the 14 new ones. Not before launch.

Each session works on its own branch, in its own files, in small commits with a clear message, and brings them into the default branch when the tests pass. If the first account still works while you do, stay out of its parts: ask the owner which ones are yours. Its saver stops as soon as it sees a commit that is not its own, so nothing of yours is overwritten.

## 7. What is not in Git
| What | Where |
|---|---|
| Films (`.mp4`), finished pictures of the trailer | films in `Blank-Page-Nights-handoff.zip`, pictures in `Blank-Page-Nights-trailer-parts.zip`, which the owner adds to the project as files. Without them: `docs/SETUP.md`, chapter 5, draws them again, and `bash handoff/extra/trailer-setup.sh` prepares the trailer's tools |
| The owner's 30 devil videos | on the owner's Mac, Desktop, folder "All animations (DEVIL)" |
| The owner's two pictures "All ten kids" and "All ten adults", and the clip for the trailer teaser | with the owner. Ask for them when you build devil 03 or the teaser |
| Older place files, sounds packed as zip | not needed |

## 8. Testing on the owner's computer
Real light, speed, touch and saving can only be seen in Roblox Studio on the owner's Mac. Ask them to connect the computer, and test only when they say it is free. Say when you need the mouse, and say when you are done. In a test nothing is saved to Roblox, published or uploaded. How to do it, what to look at and what was seen so far: `handoff/notes/studio-tests.md`. If you cannot reach the computer, send the file with the steps from `play/LOAD-INTO-STUDIO.md` and ask for one screenshot of **TEST > Check the whole game**.

## 9. If you meet an old path
Some pages come from a time when all sessions shared one folder:

| There it says | It means |
|---|---|
| `/mnt/project-files/blank-page-nights/` | the top of this repository |
| `/mnt/project-files/blank-page-nights-play/` | `play/` |
| `/mnt/project-files/previews/`, `grimoires/`, `library/`, `world-pictures/`, `ui-previews/` | `pictures/`, `pictures/books/`, `pictures/library/`, `pictures/world/`, `pictures/screens/` |
| `/mnt/project-files/trailer/`, `game-page/`, `world-look/` | the folders with the same names here |
| `tools/get.sh`, `tools/put.sh`, "the master" | git: pull, commit, push |
| "the person" | the owner |
