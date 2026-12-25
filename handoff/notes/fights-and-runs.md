# Fights, runs, bosses, saves

*State: 25 Dec 2026, version 16.4. The plan of the code is `docs/CORE.md`, how a run goes `docs/RUN.md`, every number `docs/RULES.md`. This page holds what those do not say: reasons, measured results, traps.*

**Files:** `src/server`, `src/client/Controllers/{State,Actions,RunView,Input,Camera,Pose,Tempo,Gate,Guide,Tester}`, `src/shared/{Rules,Util,Config,Net}`, `tests`.

## A level
- One straight line of eight arenas, 115 studs apart: 3 waves, a boss, 3 waves, the main boss. Barriers burst with the last enemy. Only the first barrier of a run opens when the player walks up to it.
- The first waves have two strong enemies. In levels that are already beaten a wild beast takes the place of the first boss.
- 6 levels for each rebirth.
- **First fight** (`Systems/Lessons`, `Config.Opening`): attack, dodge, ultimate in slow motion, always won, 35 seconds, 50 without a single press.

## Pace, measured with pretend players on the real server code (minutes)
| | wave 2 | wave 3 | first boss | level 2 | first rebirth |
|---|---|---|---|---|---|
| Good player | 5 | 6 | 8 to 10 | 16 to 18 | 55 |
| Beginner | 5.5 | 6 | 10 | 21 | |
| Auto-farm alone | 9 | 10 | 18 | 31 | 2 hours |

The numbers behind it: `Config.Level.asks`, `Config.Steps`, `Config.Pay`, `Config.Adapt`.

## Bosses
The wish: at the recommended power you must dodge and use skills, grimoire and ultimate. Standing in one place must lose.
- `Systems/Bosses.luau`. Every boss knows rows of attacks by heart, one list for each phase, written in `src/shared/Content/Areas/<land>.luau`, for example `"bounce*3"`, `"drop toll!"`, `"sticks+rings"`. A space = one after the other. `*3` = three times, aimed anew. `+` = the next begins while marks of this one still fall. `!` = afterwards the boss is out of breath for 2.2 seconds: hits count 1.5 times, an ultimate up to 2.5 times. The first row of a phase shows what is new in it.
- Kinds of marks: marks that follow the player (`hunt`), rings with an opening that turns, a jump onto the player (`leap`), stars of lines (`star`, `waves`), sweeps, and in the last phase of the last bosses a flood of the whole arena with few safe circles.
- Aiming: every second mark (two of three from the second phase on) lies where a running player is going to be. Without that, running in circles without looking beat seven of twelve bosses.
- Fairness: no blow without a mark at least 0.75 seconds before. The same attack once more comes faster (0.72). The last phase is faster too.
- An ultimate takes at most 34 percent of a middle boss and 25 percent of a last boss at the recommended power, half of that when the boss is not out of breath. Before this rule big beasts ended a boss in 9 seconds.
- Measured: standing, clinging to the boss, circling and the automatic fight lose. Dodging wins 83 to 100 percent in 33 to 56 seconds, on a slow phone 58 to 100 percent. The automatic fight does not dodge. It wins from 2.1 times (middle) and 2.7 times (last) the recommended power (`Config.Auto.need`) and trains 90 seconds at home before.
- `lune run tests/bosses` takes 12 seconds and fails if one of these goals is missed. Run it after every change of health, damage or recommended power. `lune run tests/bosses dob 24 1` gives details of one boss: fights, power.
- Film a boss: `tools/battle.sh play=fight level=1 step=4 times=1 lead=37 seconds=5` (step 4 = middle boss, 8 = main boss). First run it with `stills=46`, it prints when which attack comes. The same settings give the same fight, but element and clan change it too, so give both.

## Speed run
The wish: a player who farmed and rebirthed a lot goes through the waves without ever waiting at a barrier.
- Begins at 4 times the power the next round asks for (`Config.Race`), about 1 second a wave when far ahead. Players switch it off in Settings.
- Enemies keep a fixed strength per level, they never grow with the player.
- A race round pays 15% power and ink. Loot, books, torn pages and the bond shrink to a quarter for bosses that are no match.
- In a fight an ultimate is a whole scene only while the enemies have more than 3 times your power in health. The ten devils always get theirs when the button is pressed.

## The devil rule
- With a devil out, every open level is fought as if the player had 4 times the power asked. That is not counted for the leaderboard. In level 1 the chance of a devil is exactly 0. Tests: `tests/devil`, `tests/unbeatable`.

## Saves and shop
- One server holds a save at a time. Studio uses its own stores. Old animals turn into the new beasts by themselves.
- 26 Robux items, texts in `Content/Shop`, their Creator Hub numbers in `Content/ShopIds`. An item with number 0 stays hidden.

## Tests
- `tools/test.sh [names]`, logs in `out/tests`. Beside the 36: `moments odds unbeatable`. The pretend Roblox loads `dist/game.rbxl`, so build before a single test.
- When numbers for power change, raise the fixed power of the pretend player in `tests/phone.luau`, `tests/crowd.luau` and `tools/world/late.luau`.
- Tests that stand between rounds need `profile.settings.race = "off"`. `Harness.onward(sim, person)` walks through the open barrier. After a rebirth or the "level" cheat wait 9 seconds.
- `tests/play` has chance in it: in about 1 of 4 runs the pretend player falls once at the first main boss and "LATE firstCaptain" fails. Run it again before looking for a cause.

## Seen in the real Studio
Version 16.1, level 1: no red or yellow line, the lessons ran at 16 to 31 pictures a second with another game open beside it, longest hitch 50 ms when a barrier bursts. **Not seen there yet:** bosses, casting arms, 5 minutes on the training hill, sound, real saving. The town has 683 drawn objects, the goal is 500.
