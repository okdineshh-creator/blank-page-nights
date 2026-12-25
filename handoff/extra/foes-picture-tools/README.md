# Pictures and films of bosses, knights and the small tier beasts

Small tools beside the big ones. They use the game's own code and the finished lands, so a picture is close to the game. They are not part of the game. For most pictures `tools/look.sh`, `tools/ingame.sh` and `tools/battle.sh` are enough.

**Set up once, from the top folder of the repository** (after `bash tools/setup.sh`):

```bash
cp -r handoff/extra/foes-picture-tools ~/foes && chmod +x ~/foes/*.sh
ln -sfn "$PWD" ~/bpn
printf 'tools/lune/lab_*.luau\n' >> .git/info/exclude     # the tools lay copies of themselves there while they work
mkdir -p out/world /tmp/lab
for a in chimewick paperwood kilnDeep saltstair kiteReach mirrorwinter; do tools/bin/lune run tools/world/look $a out/world/$a.json 100 0 sunset 20 0.1; done
```

- `lab.sh out.jpg W H columns "id clip attack times" ...` shows a boss or knight in its own land.
  Attack `-` means only the clip: `"ringer idle - 0.6"`. Options: `close=1.05 aimy=2.6` (knight, from the front), `close=1.65 aimy=5` (boss), `near=0.4`, `side=20`, `low=1` (weak phone).
  After a change run it once with `BUILD=1` in front.
- `pet.sh out.jpg W H columns "id clip times turn" ...` shows a tier beast up close. Options: `dist=` `high=` `aim=` `low=1`.
  With `fight=1` the jobs are attacks: `"gloombat ultimate 1.0,1.6"`. Only attacks work there, not clips.
- A beast's ultimate through the game's own camera: `tools/ingame.sh stage <id>.ultimate film`.
- `stack.py out.jpg a.jpg b.jpg` puts pictures under each other.
- `ik.luau`, `up.luau`, `bake.luau`, `floor.luau`: work out bone angles, turn a pose into the resting pose, find the lowest point of the feet. Each says in its first lines how to call it.

## A film of a beast: close shots, then its ultimate in the real game
1. The fight, with the game's own sound, about 2.5 minutes a beast, two at once are fine:
   `rojo build default.project.json -o dist/game.rbxl && lune run tools/world/bake dist/game.rbxl`, then
   `KEEP=1 OUT=out/f_<id> tools/battle.sh beast=<id> play=fight follow=ashimp step=3 lead=4 ultimate=1.6 seconds=4.6`
   (`follow=` must be there for beasts that drop after a boss, whatever it names.)
2. The close shots, about 1.5 minutes a beast:
   `~/foes/pet.sh /tmp/beastfilm/p/<id>.mp4 1280 720 1 "<id> appear 0:1.4 28" "<id> happy 0:1.6 -30" dist=11 high=2.6 aim=2.6 film=1 fps=24`
   The third word is the time from:to, the fourth where the camera stands (0 = in front of it, 90 = from its side).
3. `python3 ~/foes/joinfilm.py out.mp4 "<id>|Name|Tier|0xC9CDD2|Name of the ultimate" ...` puts the names on, takes the
   voices from the beast's own animations and lays one song under all of it.

## What a new player really sees
- The film tools draw a land with 100 percent of its colour. In the game it starts at `Config.World.colour` percent (80). To film the start of a level, make the land first and keep it:
  `lune run tools/world/look chimewick out/world/chimewick.json 80 0 sunset 20 0.1`, then `KEEP=1 OUT=out/<name> tools/battle.sh level=1 ...`
- Other lands: `level=2` to `level=6`, never `area=`.
- The far mountains behind the last boss look white in films of `step=8`, because the pretend player has not won any colour yet. In the game they have their colour by then.
