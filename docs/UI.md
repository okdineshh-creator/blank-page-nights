# UI

You own `src/client/UI/**` and `tools/ui/**`. Look: `STYLE.md`. Data and actions: `INTERFACES.md`. Words: `STYLE.md` has the rules (short, plain, no jargon).

`src/client/UI/init.luau` returns the functions listed in `INTERFACES.md` plus `start()`. One file per screen in `UI/Screens`, shared pieces in `UI/Parts`.

## Screens
| Screen | Shows | Uses |
|---|---|---|
| First minute | pick magic (4 cards), then clan (4 cards) | `chooseElement`, `chooseClan`, `view.book == ""`, `view.clan == ""` |
| HUD | power (big), ink, level bar, next goal (tap to go), auto switch after the first captain | `view.*`, `Run.*` |
| Fight buttons | basic, skill1, skill2, special, ultimate, dodge. Places in `Theme.Buttons`, cooldown as a filling ring, locked ones show the level | `Run.cool`, `Actions.cast` |
| Boss bar | top centre: name, title, health with phase marks (`boss.phases`), recommended power word | `Run.boss`, `round`, `phase` |
| Small bars | above normal enemies, shown after the first hit, fade when full or far | `Run.enemies` |
| Numbers | one growing number per enemy, flies off when it falls. `big` hits are gold | `hit`, `die` |
| Round card | "Wave 4" or the boss name, recommended power, Easy / Fair / Hard | `round` |
| Map | six areas as pages of a book, sealed ones too, colour percent, recommended power | `enterArea`, `view.areas` |
| Book | the grimoire in 3D, level bar, upgrade, swap, four spells | `Rigs.show`, `upgradeBook`, `equipBook` |
| Beasts | cards, silhouettes until met, equip, stars | `equipBeast`, `view.wild` |
| Allies | three slots and the list | `equipAlly` |
| Altar | odds, pity counters, roll 1 or 10 | `rollBook`, `Odds.altar`, `view.bookPity` |
| Library button | torn pages 12/20, "A beast by vessel 7" | `openVessel`, `Odds.beastSure` |
| Rebirth | what you lose, what you keep, what doubles. Hold two seconds | `rebirth`, `view.canRebirth` |
| Welcome back | offline ink and XP | `view.offline`, `claimOffline` |
| Boards | three tabs, your own place | `Boards` event through `State.boards` |
| Collection | everything met and not met | `view.seen` |
| Settings and codes | effects, flashes, shake, music, sound, buzz, code box | `setting`, `redeem` |

## Must
- Works at 812 x 375, 667 x 375, 1024 x 768 and 1920 x 1080. Safe areas respected. Thumbs never cover the fight.
- The middle of the screen stays clear while fighting. Menus close themselves when a round starts only if the player opened nothing.
- Every tap answers within 0.1 s, every panel opens with `Theme.Tween.normal`, every number counts up.
- Odds are always one tap away from the button that uses them.
- You cannot see Roblox from here, so build `tools/ui`: run the screens in Lune (`tools/lune/sim.luau` stands in for services) with made-up data, work out the layout and draw it to a PNG with headless Chrome. Check every screen at the four sizes.
