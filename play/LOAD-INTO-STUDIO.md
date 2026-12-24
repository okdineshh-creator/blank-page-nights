# Load the newest version into Studio

The newest file is `BlankPageNights-v4.rbxl`, in this folder. It is a complete place, so there is nothing to copy or paste. It does not touch the older game.

## Open and play
1. Save `BlankPageNights-v4.rbxl` on your computer (Mac or Windows).
2. In Roblox Studio choose **File > Open from File...** and pick it. It opens as its own place.
3. Open **View > Output**, so messages can be read.
4. Press **Play** (F5).
5. Pick a book, pick a clan, then break the barrier in front of you.

Controls: click or **F** casts the first spell, **Q** and **E** the second and third, **R** the beast's special, **G** the ultimate, **Space** or **Shift** dodges. **WASD** walks.

## What Output should say
About 3 seconds after Play there is a line `[Blank Page Nights] version 0.1.0`, then one line per part:
- `OK` means the part works.
- `LOOK World 1 of 6 areas built` is expected for now: Chimewick is finished, the other five still have a plain floor.
- Any other `LOOK` line, and any red text, is a real problem. Copy it into the fight and progression thread.

## Test shortcuts (Studio only, they do not exist in the live game)
While playing, paste a line into the command bar at the bottom (**View > Command Bar**), with the view set to Client:

```
require(game.Players.LocalPlayer.PlayerScripts.Client.Controllers.Actions).cheat("level", "30")
```

Swap the two words for any of these: `"ink","50000"`, `"torn","50"`, `"beast","puddle"`, `"book","tideAtlas"`, `"area","saltstair"`, `"win",""` (wins the round), `"rebirths","2"`.

## Test saving
Saving needs a published place.
1. **File > Publish to Roblox As...**, make a new experience and leave it **private**.
2. **File > Experience Settings > Security**, switch on **Enable Studio Access to API Services**, press **Save**.
3. Play, earn something, stop, press Play again. Level, ink and book should still be there.

Never switch that setting on for the live game. Use a private copy for tests.

## What is in version 4
- The real night city hub and Chimewick, with a barrier that cracks and colour that comes back as you win.
- The finished screens: start, health and power, spells, boss bar at the top, round cards, menu, book, altar, library, rebirth, boards.
- The Endless Library show when a vessel opens. Tap to fill the vessel, or press Skip.
- New fighting: spells in combos of three with a heavy third, enemies thrown into the air, bosses that chain attacks and can be staggered, and a short damage boost for a dodge at the last moment.
- The finished models: your book, Puddle and Amberhorn beside you, the Chimewick knights and bosses. A knight, boss or beast whose own design is not finished yet has a simple body in its magic's colours.
- Every spell, beast attack and boss attack has its real effect, with red warnings on the floor before an enemy hits, damage numbers, screen shake and colour splits.
- `LOOK Shop 0 of 12 items` is expected: the shop needs numbers from Creator Hub. In Studio every item can be tried for free.
- Still missing: sound, the camera scene of the ultimates, and the scenery of areas 2 to 6 (plain floor). They come in by themselves as they are finished.
- **None of this has been run in real Studio by us.** It passed on our test machine only. Movement feel, camera, phone layout, speed on a phone, and real saving are untested.
