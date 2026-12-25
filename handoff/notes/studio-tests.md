# Testing in the real Roblox Studio

*State: 25 Dec 2026, 09:20 IST. Studio runs on the owner's Mac. Test there only when the owner says it is free. Nothing is saved to Roblox, published or uploaded in a test.*

## Getting there
- You need the owner's computer connected to your session, and Studio's own tools for outside programs (`open_place`, `execute_luau`, screenshots, play and stop). Without them send the owner the file and the steps in `play/LOAD-INTO-STUDIO.md`.
- Copy the newest `play/BlankPageNights-v….rbxl` to a folder of its own on the Mac and open it with `open_place`. To change versions: stop Play, `save_place` (only the local copy), `close_place`, list the Studios again (the id changes), `open_place` with the new id.
- The owner may have another game open in a second Studio window. Look at the name of the window first and never touch the other one. A second game also takes half of the frames, so frame numbers only count while it is quiet.
- Messages of the game: `game:GetService("LogService"):GetLogHistory()` on Client and Server. Good = no red and no yellow line, the right version, "Fight, Messages, World, Looks" all OK. "Saving off" and "Shop 0 of 26" are normal in Studio.

## Playing from outside
- Keys: F basic, Q or 1, E or 2, R or 3 skills, G or 4 ultimate, Space dodge, E use, M book, V Aura Walk, L light, K sample summon.
- TEST tab at the left edge (only in Studio): win this wave, power x10, next beast, next grimoire, go to a level, light A B C, **Check the whole game** (about 5 minutes, prints speed and errors of every part).
- The same from a script on the Client: `game.ReplicatedStorage.Net.Cheat:FireServer(name, value)` with `fresh`, `win`, `ready`, `race`, `loot`, `ink` n, `power` n (in the town, not in a run), `stronger` n, `visit` level, `go` n, `level` n, `rebirths` n, `book` id, `booklevel` n, `beast` id, `own` item. `Net.Travel:FireServer("grind")` goes to the training hill, `Net.SetAuto:FireServer(true)` fights by itself, `Net.SetSetting:FireServer("effects", "light")` shows the picture of a weak phone.
- Walk with `Humanoid:MoveTo` in a loop until the place is reached. Studio's own navigation tool runs out of time.
- First barrier at z 15, arenas at x 0 and z -60, -175, -290, -405 (first boss), -520, -635, -750, -865 (main boss).

## What to look at, the most important first
1. The file opens, red lines in Output before Play.
2. Play: seconds until the player can move, first picture of a new player.
3. **Check the whole game.**
4. New player: grimoire choice, the three lessons, clan, forge, birth, first barrier.
5. One boss at the recommended power: standing still loses, aimed dodging wins. Pictures a second in his last phase.
6. Training hill for 5 minutes: signs readable, numbers, ring, aura in four steps, the golden station, then the bell: rebirth scene, camera behind the player afterwards, power kept with "Keep Your Power".
7. Town: stone, haze, lamps, ground next to the paving. Cape and grimoire: standing, walking, turning.
8. Ultimates: Ember Hound, Drownlight, Duskwyrm, Infernal Overlord, Naberius, Deadweight, Halfpast at their main blow, with several enemies.
9. Aura Walk (V): hands hidden in the pockets, soles on the ground, an attack ends it at once.
10. Speed run for ten seconds: nothing left behind between two levels.
11. Leaderboards: faces, names, achievements. Phone sizes with Studio's device simulator. Sound: which sounds are missing.

**Good is:** no red line, 60 pictures a second in town and fights on the Mac, no pause over 100 ms outside loading, at most 500 draw calls and 500,000 triangles, memory under 1,200 MB.

## What was seen so far
| Version | Seen |
|---|---|
| 14.2 | start to wave 4 without a red line. Town 47 pictures a second with 549 draw calls, fights 52, 26 while a barrier broke, forge 37. The first land was too white, thick round lines had square corners. Both repaired |
| 16.1 | level 1 up to the second barrier, no red or yellow line. Lessons 16 to 31 pictures a second with another game running beside it, forge 20 to 31, birth 29 to 38, a barrier bursts without a halt (50 ms). "Go home / Too strong", the 20 second clock and waves that come back work. Town 683 draw calls |
| 16.4 | start, first fight, clan, forge, first beast, waves 1 to 3 at 44 to 60 pictures a second, no red or yellow line, barriers burst, sounds are heard. Town 43 to 54 with 850 to 1,000 draw calls. One pause of 1.2 seconds in the first fight, cause unknown. First boss at the recommended power: standing still loses, circling blindly loses (2 of 2), aimed dodging not tried yet |

Not tested yet: everything in `handoff/OPEN.md`, section 6.

## What stopped us
- A click on a web page or in the Creator Hub needs the browser extension or the owner. Publishing needs Studio's own window and somebody who looks after Roblox's questions.
- When sounds are uploaded, Roblox asks to certify that they are ours. That is a promise in the owner's name: ask first, every time.
