# Load the newest version into Studio

The newest file is `BlankPageNights-v6.rbxl`, in this folder. It is a complete place, so there is nothing to copy or paste. It does not touch the older game.

## Open and play
1. Save `BlankPageNights-v6.rbxl` on your computer (Mac or Windows).
2. In Roblox Studio choose **File > Open from File...** and pick it. It opens as its own place.
3. Open **View > Output**, so messages can be read.
4. Press **Play** (F5).
5. Pick a grimoire, pick a clan, then follow the gold line to the great gate.

Controls: your grimoire and your beast fight by themselves. Your own buttons go first: click or **F** casts the first spell, **Q** and **E** the two skills, **R** the beast's special, **G** the ultimate, **Space** or **Shift** dodges, **B** breaks the wall. **WASD** walks.

## What is new in version 6
- **Your new loop.** Break the wall, beat the wave, pick up the loot. Then break the next wall, or go home with the bag. If you fall, the bag is lost. If you wait, the same enemies come back after 25 seconds. A boss after every second wave, and a captain at the end of a level.
- **Levels.** The six areas are levels 1 to 6. At level 6 you can be reborn: only the power level starts again, and it grows back faster. Then levels 7 to 12 are the same areas, stronger, at sunset, and so on without an end.
- **Loot, bag, chest, seller and forge.** Beasts come from the forge now, ranked F to SS. The first one takes 10 pieces, about four minutes in.
- **Power grows with every fight.** There is no upper limit. Skills are bought and raised with ink.
- **Beast training** in the lobby, and a leaderboard that shows your own rank.
- **The new lobby and the first area** in the serious look. The other areas still have the older look or a plain floor.
- **Ember Hound and Infernal Overlord**, and ultimates that get longer and deeper with rarity.
- No quests any more. Calmer lamps in the summon.

## Two keys to look at the summon (Studio only)
While playing, press **K** for a sample summon, a different one every time, and **J** for the long first one. Two or three screenshots help us most: while you tap, when the library splits, and the finished card.

## What Output should say
About 3 seconds after Play there is a line `[Blank Page Nights] version 0.6.0`, then one line per part:
- `OK` means the part works.
- `LOOK World 4 of 6 areas built` and `LOOK Shop 0 of 17 items` are expected for now.
- Any other `LOOK` line, and any red text, is a real problem. Copy it into the fight and progression thread.

## Test shortcuts (Studio only, they do not exist in the live game)
While playing, paste a line into the command bar at the bottom (**View > Command Bar**), with the view set to Client:

```
require(game.Players.LocalPlayer.PlayerScripts.Client.Controllers.Actions).cheat("level", "7")
```

Swap the two words for any of these: `"power","5000"`, `"ink","50000"`, `"torn","50"`, `"skills","5"`, `"beast","overlord"`, `"beast","emberhound"`, `"book","tideAtlas"`, `"go","3"` (enters a level), `"win",""` (wins the round), `"rebirths","5"`.

## Test saving
Saving needs a published place.
1. **File > Publish to Roblox As...**, make a new experience and leave it **private**.
2. **File > Experience Settings > Security**, switch on **Enable Studio Access to API Services**, press **Save**.
3. Play, earn something, stop, press Play again. Power, ink and grimoire should still be there.

Never switch that setting on for the live game. Use a private copy for tests.

## Known gaps
- No sound yet. The sound files have to be uploaded from your account first, see the sound thread.
- Areas 2 to 6 wait for the new look. Areas 5 and 6 (Kite Reach and Mirrorwinter) have a plain floor.
- The shop needs numbers from Creator Hub. In Studio every item can be tried for free.
- **We cannot run Studio ourselves.** Everything passed on our test machine only: a whole run with every page opened, 20 pretend players at once, payments, old saves. Movement feel, phone layout, speed on a phone, and real saving still need a look in Studio.
