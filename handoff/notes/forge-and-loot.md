# Loot, selling, forging, luck, shop

*State: 25 Dec 2026, version 16.4. Every number: `src/shared/Content/Grind.luau` and `docs/RULES.md`. The scene with fire and hammer: `forge-scene.md`.*

## The forge, as the owner wants it
"if they have the same emblem combinations ... and the same luck with no Robux, then forging will give them the same result. Only 3 forges are allowed in a row. After those 3, there's a 40-minute cooldown. They can skip it for 60 Robux (or 59) to get unlimited forges, plus 5% extra luck to get S or SS ranked beasts."

- Five sockets, any loot of one level. An emblem = 4 pieces, a captain's trophy or Devil Emblem = 1.
- **Same emblems + same luck = same beast, no roll.** Luck on the dial (own luck x how good the emblems are, x2 with Lucky Ink) decides the **rank**, `Grind.Beast.asks`: E 115%, D 170, C 220, B 400, A 600, S 2,500, SS 7,500. The elements choose the beast inside the rank: the loudest one, on a tie the sum of the emblems' ranks. So many beasts per rank work at once, and every one can be reached without Robux (`tests/loot` fails if not). Order in the ring does not matter. Ultra Luck: S for sure, SS from 1,500%.
- Forge factor (matching neighbours, heating and striking by hand) and level (+5% each) make a beast stronger, never rarer.
- Only the devil chance is still a roll.
- Three in a row, then 40 minutes (`Grind.Heat`, `Rules/Heat`). All three come back 40 minutes after the last forge, also while away. The first beast after the start does not count. Grimoires, skills and stars need no heat.
- New players rest less, chosen by the owner: 5 minutes for the first three beasts, 15 for the next three, then always 40 (`Grind.Heat.first`).
- First forge: right after grimoire, first fight and clan. 4 common emblems of one piece from the chest, 4 sockets, a sure beast of the grimoire's element, rank F.
- **Hot Forge**, product `hotForge`, 59 Robux: no rest for 24 hours (approved), a second one adds 24 more. Of 100 forges 4 come out S and 1 SS where the emblems bring less. It is a paid random item: exact chances shown, hidden where forbidden.
- Free Ultra Luck: every beast fills a bar, only 3 beasts per rest count, also with a Hot Forge, or 59 Robux would buy 8 to 15 free Ultra Lucks an hour. The first rebirth fills the whole bar, every later one 25%.
- Switches: `Grind.Forge.sure = false` brings the old rolls back. Live flag `forgeRest` off = nobody waits, and Hot Forge is not sold.

**Pace** (`tests/grind`, 40 pretend players, 30 hours): E 6 to 12 minutes, D 20 minutes, C 0.6 to 1.4 h, S 1.4 h (Ultra Luck of the first rebirth), B 2.2 h, A 2.8 h, SS 5 h. Hours 2 to 8: half A, a quarter S, 17% SS. Later two thirds S, one third SS. About 4 beasts an hour. If the climb of levels changes, put the new one into CLIMB in `tests/grind.luau` (it must equal what `tests/weeks` prints).

Low ranks can only be made while the own luck is low. That matters when there are more beasts per rank: the two extra ones per rank should come with different elements, and somebody who missed one needs a way back, for example a forge that can hold the luck down.

## Devil chances (strict, the owner's words are in `../WISHES.md`)
- 1 in 10,000 on every forge. Devil Ink (100 Robux, 10 forges) makes it 1 in 1,000. Five Devil Emblems + 2,000% luck + Devil Ink = 1 in 10, our reading of "one devil out of 10 continuous rolls", one number: `Grind.Beast.rite.chance`. Nothing free moves the odds, no pity, no guarantee. `tests/loot` proves it.
- **Locked in level 1:** emblems of level 1 = exactly 0, for everybody and with everything (`Grind.Beast.devilFrom`, `Mix.devilOpen`). No Devil Emblem from its boss (2% from level 2 on). Devil Ink is not sold before level 2 and never used up there.
- Other players only read "X forged a devil!", never which one.
- A devil brings its grimoire (`withBeast` in `Content/Grimoires.luau`). Whoever forged it before the book was open gets the book at the next join, once, with a small message (in the code since 16.5 was made; `tests/moments old` covers every devil by itself).

## Loot, selling, skills
- Emblems belong to a level: level 1 = plain id ("gem"), level 7 = "gem.7". Any emblem can be sold, beasts work everywhere.
- Skills cost ink in "waves of ink" on the best level (`Content/Recipes.luau`: waves, growth), so there is no wall and no runaway. Absolute prices broke the week test.
- Three stalls in the lobby: `src/world/Stalls.luau` (Sell, Enhance, Skills). Walk-up places must stay out of the strip before the first barrier, walking there starts a fight.
- Bag 40 places, ink buys more. Chest at home without limit. Dying burns the bag. Loot is never sold for Robux. An item that softens the loss on death: ask the owner first.
- Speed run: enemies that are no match leave less, never under 25%. Weak bosses leave no Devil Emblem, and after one the next needs an hour.

## Robux items
26, all numbers 0 in `Content/ShopIds.luau` = hidden. List, texts and pictures: `play/CREATOR-HUB-ITEMS.md` and `play/shop-pictures`. `keepPower` (pass, 59), `station10/20/30/59` (products, bought for one level, sold only on the hill), `hotForge`. Texts have at most 300 characters and take their numbers from `Content/Grind`. After a change build and run `lune run tools/lune/itemlist play/CREATOR-HUB-ITEMS.md`, it brings every row up to date.

## Where things are
What comes out `Rules/Mix.luau`, luck `Rules/Luck.luau`, drops, bag and finds `Rules/Loot.luau`, skills and books `Content/Recipes.luau`, server `Systems/Loot.luau` and `Systems/Forge.luau`, rules page `tools/lune/lootrules.luau`. Film of the whole loop with sound: `tools/loop.sh` (settings at the top of `tools/lune/loop.luau`, `play=loot, sell, home, fall`).

## Tests
Build first. Never build in a folder where a test is running.
- `tests/loot`: all rules, all 11,628 mixes of emblems. A new beast that cannot be reached fails here with a hint.
- `tests/heat`: three in a row, the rest, Hot Forge bought twice, same receipt twice, running out.
- `tests/tiers`: the beasts that follow after a boss. `tests/grind`: pace, with promises (SS after 3 to 12 hours, never more than half of the beasts). The pretend looter is `tests/looter.luau`.
- `tests/odds`: opens the real Details pages for a pretend player and compares every row with what the server rolls. Run it after every change of a chance or of a page.
- `tests/moments [busy | leave | bag | old]`: two presses at once, a receipt twice, the store down, leaving 0 to 5 seconds after a forge, server closing, full bag, eleven old saves.
- `tests/unbeatable [devil] [last level]`: beginners with nothing but an untrained devil only watch, levels 2 to 12. Nobody may fall once.
- A pretend run in a test needs `recommended` (the power of the round), else drops stop with an error.
- A beast whose id changes needs `was = { "oldId" }` in its row, else old saves lose it. A save drops every beast whose id is not in `Content.beast`, so never close or remove one after a release.
- Two saves of one player are at least a few seconds apart, tests have to wait about 12 seconds for the second.
