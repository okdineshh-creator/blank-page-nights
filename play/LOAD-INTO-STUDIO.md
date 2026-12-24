# Load the newest version into Studio

The newest file is `BlankPageNights-v5.rbxl`, in this folder. It is a complete place, so there is nothing to copy or paste. It does not touch the older game.

## Open and play
1. Save `BlankPageNights-v5.rbxl` on your computer (Mac or Windows).
2. In Roblox Studio choose **File > Open from File...** and pick it. It opens as its own place.
3. Open **View > Output**, so messages can be read.
4. Press **Play** (F5).
5. Pick a book, pick a clan, then break the barrier in front of you.

Controls: click or **F** casts the first spell, **Q** and **E** the second and third, **R** the beast's special, **G** the ultimate, **Space** or **Shift** dodges. **WASD** walks.

## What Output should say
About 3 seconds after Play there is a line `[Blank Page Nights] version 0.1.0`, then one line per part:
- `OK` means the part works.
- `LOOK World 3 of 6 areas built` is expected for now: Chimewick, Paperwood and Kiln Deep are finished, the other three still have a plain floor.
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

## What is new in version 5
- Your book is half as big. It floats in front of your left shoulder with its pages facing you, and whips round when you use a skill.
- Beasts are knee to waist high and stay behind you to one side.
- Enemies walk around, look about, and jump with a gold mark over their head when they notice you. They no longer stand in a row.
- A gold line runs along the ground from your feet to your next goal. Settings can turn it off.
- A one-minute tutorial for new players: follow the line, break the barrier, clear the wave, dodge, big spell, open your book. It has a Skip button. To see it again on a used save, start with a fresh test player.
- New fight screen and moments, three finished areas, four beasts, fourteen books, six bosses, and scenery that moves.
- The camera scene of the ultimates.
- A longer climb after the first hours: new rebirth gifts up to rebirth 30 and ranks up to rebirth 80.

## Known gaps
- No sound yet. The six sound files have to be uploaded from your account first, see the sound thread.
- `LOOK Shop 0 of 12 items` is expected: the shop needs numbers from Creator Hub. In Studio every item can be tried for free.
- Areas 4 to 6 have a plain floor, and some knights and bosses there have a simple body until their design is finished.
- **We cannot run Studio ourselves.** Everything passed on our test machine only. Movement feel, phone layout, speed on a phone, and real saving still need a look in Studio.
