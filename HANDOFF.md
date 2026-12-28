# Blank Page Nights: everything you need to go on

*Brought up to date on 29 December 2026 for an AI that has this folder and nothing else. Live version: 0.18.2. If a page here and the code disagree, the code is right.*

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

## 3. The first hour
```bash
bash tools/setup.sh                       # programs, one minute
export PATH="$PWD/tools/bin:$PATH"
bash tools/check.sh                       # has to end with "check passed"
bash tools/test.sh "first live"           # two tests; all 36 take 8 to 15 minutes
tools/look.sh knight ringer               # a first picture in out/ (needs node and Playwright)
```
On a Mac first `brew install bash coreutils ffmpeg node`. The setup was tried on Linux, **not yet on a Mac**: if a script stumbles there, repair the script. If you work in a cloud container on Linux it runs as it is. `pictures/` shows how everything looks.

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

## 6. One at a time
Only one AI changes the game at a time. Two that work on copies overwrite each other, and the live game has only one place. If the owner goes back to the first AI, give it your folder first. In the owner's private GitHub repository `blank-page-nights` (branch `claude/project-thread-kddkcj`) lies an **older** state, from before 16.5.1. This folder is the newest. If you save there, put this folder's state on a new branch first and compare, never the other way round.

## 7. What is not in this folder
| What | Where |
|---|---|
| Films (`.mp4`), finished pictures of the trailer | the owner has them: the films in `Blank-Page-Nights-handoff.zip`, the pictures in `Blank-Page-Nights-trailer-parts.zip`, the newest film as `blank-page-nights-trailer-v3.mp4`. You need them only for work on the trailer. Without them: `docs/SETUP.md`, chapter 5, draws them again, and `bash handoff/extra/trailer-setup.sh` prepares the trailer's tools |
| The owner's 30 devil videos | on the owner's Mac, Desktop, folder "All animations (DEVIL)" |
| The owner's two pictures "All ten kids" and "All ten adults", and the clip for the trailer teaser | with the owner. Ask for them when you build devil 03 or the teaser |
| Older place files, sounds packed as zip | not needed |

## 8. Testing on the owner's computer
Real light, speed, touch and saving can only be seen in Roblox Studio on the owner's Mac. How you connect to it: `docs/LIVE.md`, last section. Test only when they say it is free. Say when you need the mouse, and say when you are done. In a test nothing is published or uploaded. How to do it, what to look at and what was seen so far: `handoff/notes/studio-tests.md`. If you cannot reach the computer, send the file with the steps from `play/LOAD-INTO-STUDIO.md` and ask for one screenshot of **TEST > Check the whole game**.

## 9. If you meet an old path
Some pages come from a time when all sessions shared one folder:

| There it says | It means |
|---|---|
| `/mnt/project-files/blank-page-nights/` | the top of this repository |
| `/mnt/project-files/blank-page-nights-play/` | `play/` |
| `/mnt/project-files/previews/`, `grimoires/`, `library/`, `world-pictures/`, `ui-previews/` | older pictures, only the best 14 are here, in `pictures/` |
| `/mnt/project-files/trailer/`, `game-page/`, `world-look/` | the folders with the same names here, without their big files |
| `tools/get.sh`, `tools/put.sh`, "the master" | git: pull, commit, push |
| "the person" | the owner |
| "a Claude", "the first account", "thread" | the AI sessions that built this before you |
| `CLAUDE.md` | `AGENTS.md` |
| "up to 20 players" | 10, since 25 December |
