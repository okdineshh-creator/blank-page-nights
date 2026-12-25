# Power Level Grinding, the pace of the climb, rebirth

*State: 25 Dec 2026, version 16.4.*

**Files:** numbers `src/shared/Rules/Yard`, server `Systems/Yard`, `Requests/Yard`, phone `Controllers/{Yard,YardMark,Stands,Casting,Gains,Auras}`, targets `Looks/Targets`, hill `src/world/Grinding`, signs and page `UI/Screens/{Places,Train}`, `UI/Parts/Posts`, rebirth powers `Rules/Chapters.luau` and `Fx/Yard/chapters.luau`.

The wishes: hard game, a newbie wins the first wave and then grinds. Few and wide stations that say what to do. Power icon and big bouncy numbers, wilder on Robux stations. An aura with ground effect and bass after 4 to 5 minutes of grinding.

## The hill
- A player sees only the rows of their own three levels (`Yard.levels = 3`, groups 1 to 3, 4 to 6 ...). Level 1: 4 free (5x beside the stairs, 10x, 15x, 20x, opened by waves) and 4 for Robux (10 = 40x, 20 = 60x, 30 = 80x, 59 = 100x), bought for **one** level and kept there forever. Pads, signs and targets are built on the phone (`Looks/Pad`, `Stands`), not in the baked map.
- Stand on the plate and the training starts by itself. The sign says multiplier and Free, price or "Win wave 2". Exact chances only on the page Train.
- One number per blow (`Controllers/Gains`), alternately left and right, small ones fly along on Robux stations, golden shards (`Fx/Yard/Shards`) jump into the player.
- Aura (`Controllers/Auras`, `Fx/Yard/Aura`): steps after 60, 120, 180 and 270 seconds without a break (`Yard.aura`), gone 6 seconds after leaving, looks only. A step begins on the beat of the bass (`Fx/Common/Bass`).

## Pace, played in the real game code (`tests/play`, `tests/weeks`)
- Good player: wave 2 after 5 minutes, wave 3 after 6, first boss 8 to 9, level 2 after 16, level 3 after 24, first rebirth 55 to 60 minutes. Beginner: 5.5, 6, 10, 21. Automatic only: 9 to 14, 10 to 17, 18 to 25, 31 to 44, rebirth 2 hours. About a sixth of the time on the hill. Nobody gets stuck: `Rules/Adapt` makes a round 5% easier per fall, down to 80%.
- Where the numbers are: `Config.Level.asks` (power of levels 2 to 8), `Config.Steps.rise`, `Config.Pay`, `Config.Adapt`, `Config.Auto.need`, `Config.Milestones`. After a change of enemies or recommended power run `tests/bosses`, `tests/play`, `tests/weeks`. CLIMB at the top of `tests/grind` takes the numbers of `tests/weeks`.
- Standing at the best free station pays 0.2 to 0.35 of a fight in power, never ink. Striking when the ring closes pays up to 3 times more. Free stations of level 4 (200x) beat a 100x bought for level 1. The owner knows that.
- After a rebirth training is as weak as the player (factor `strong` in `Rules/Yard.pay`), `Pay.back` brings the old power back faster. `Pay.last` 450 stops Keep Your Power from reaching the end of all numbers.

## Rebirth
- Every 6 levels, takes only power. A Lost Chapter every 5 rebirths (`Rules/Chapters.luau`), each multiplies all power. 35 "Full Shelf" and 40 "Stampede" are drafts for the first update.
- The rebirth is a scene at the nearest bell (`Controllers/Reborn`, `Fx/Yard/reborn` and `Tome`, words in `UI/Screens/Moment`).
- `keepPower` (59 Robux) keeps the power through rebirths. Roblox needs seconds to book a pass, so a rebirth waits meanwhile (`Shop.waiting`).

## Try it in Studio without paying
TEST tab: "Robux stations" gives all four of the newest level, "Keep Your Power", "Rebirth ready", "To the grinding".

## Learned
- `Kit.wedge` counts y from the **bottom**. Lamps cost most on weak phones, the hill has 4.
- What lies on the ground at a station must be raised by `Pad.plate.high`, or the plate hides it.
- `Shop.sale` must name every product, or a walk-up station says "Not for sale yet".
- Tests: `tests/yard` (server, payments, rebirth), `tests/yard phone` (phone, 20 players on the hill, 2 to 3 minutes), `tests/weeks`.

Untested in the real Studio: how the ring feels on a touch screen, speed with 20 real players on the hill, how the bass of the aura sounds.
**Open question to the owner:** did "4 stations in the start with robux stations" mean four in total? We built four free ones and four for Robux.
