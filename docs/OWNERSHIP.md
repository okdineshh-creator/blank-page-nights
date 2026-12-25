# Who owns which files

*From the days when sixteen sessions built the game in one shared folder. In a copy of the repository nobody needs `get.sh` and `put.sh`: work there and save with git ([SETUP.md](SETUP.md), chapter 7). The table still shows which files belong together.*

One folder is the master copy: `/mnt/project-files/blank-page-nights/`. Work on your own disk, then copy back **only the files you own**.

```
bash /mnt/project-files/blank-page-nights/tools/get.sh ~/bpn     # first time and whenever you want the others' latest work
cd ~/bpn && ... work ...
tools/check.sh                                                   # must say "check passed"
tools/put.sh ui                                                  # copies back only the paths listed for "ui"
```

`get.sh` brings changes of both sides together and names what it could not. `put.sh` copies only what is yours, stops when somebody changed the same file after your last `get.sh`, and leaves out files that were deleted on the master. The exact list of paths is `tools/owners.txt`, it wins over the table below. Never search or edit inside `/mnt/project-files` directly.

| Thread | Name for put.sh | Owns |
|---|---|---|
| Foundation (kit and samples) | `kit` | `src/shared/Kit/**`, `src/shared/Types.luau`, `src/shared/Theme.luau`, `docs/**`, `tools/**` (not `tools/ui`, `tools/world`), `Looks/Beasts/puddle`, `client/Fx/Beasts/puddle`, `client/Fx/Spells/water`, `Looks/Robes/**`, `client/Controllers/{Rigs,Painter,Stage,Robes,Marks,Forms}`, `client/Fx/init.luau`, `tests/{forms,hostile,shutdown,marks,cloth}` |
| Core loop | `core` | `src/server/**`, `src/client/init.client.luau`, `src/client/Controllers/{State,Actions,RunView,Input,Camera,Pose}`, `src/shared/{Net,Config}.luau`, `src/shared/Rules/**`, `src/shared/Util/**`, `src/shared/Content/**` (all numbers, not `Sounds`), `tests/**` |
| UI | `ui` | `src/client/UI/**`, `tools/ui/**` |
| Bosses and enemies | `foes` | `Looks/Knights/**` (since 25 Dec with ringer), `Looks/Bosses/**`, `client/Fx/Knights/**`, `client/Fx/Bosses/**` |
| World | `world` | `src/world/**`, `Looks/Areas/**`, `client/Controllers/World.luau`, `tools/world/**` |
| Sound and effects | `fx` | `Content/Sounds.luau`, `client/Controllers/{Sound,Screen}.luau`, `client/Fx/Spells/**` (not water), `client/Fx/Common/**` |
| Beasts | `beasts` | `Looks/Beasts/**` (not puddle), `client/Fx/Beasts/**` (not puddle) |
| Grimoires | `books` | `Looks/Grimoires/**` |
| Endless Library | `library` | `src/client/Library/**`, `tools/library/**` |
| Loot, selling, forging, luck | `loot` | `Content/{Ranks,Loot,Grind,Recipes,init,Grimoires,Shop,ShopIds}`, `Rules/{Loot,Forge}`, `Requests/{Loot,Forge}`, `server/Systems/{Loot,Forge}`, `client/Controllers/Drops`, `Looks/Loot`, `tests/{loot,grind}.luau`, `tools/lune/lootrules.luau` |
| Training and rebirth unlocks | `yard` | `Rules/{Yard,Chapters}`, `Requests/{Yard,Chapters}`, `server/Systems/{Yard,Chapters}`, `client/Controllers/{Yard,Chapters,Pen}`, `Looks/Targets/**`, `client/Fx/Yard/**`, `tests/yard.luau`, `tools/yard/**` |
| Daily rewards and friends | `daily` | the paths in the line `daily` of `tools/owners.txt` |

Need a change in a file you do not own? Message that thread with the exact change. If a shared shape is wrong or missing, message Foundation.

Every file starts with `--!strict` and a two line comment that says what it is for. Plain words, short functions, no dead code.
