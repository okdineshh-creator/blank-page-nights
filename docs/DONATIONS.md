# Donations and the three leaderboards

## Donations
A player gives Robux and gets nothing for it. Roblox allows that only as long as it is clear to the player, so the page says so, and there is no reward, no word like charity and no message to the whole server. Rule: https://about.roblox.com/community-standards, "tip jars".

- Where: the pink button below "Daily" in the town, the jar in front of the leaderboards, the Donators page of the leaderboards, and the chapter "More" of the book.
- Roblox only sells things at a fixed price. So every amount is a developer product of its own, named `Donation 50`, price 50. The game finds them by name every five minutes. No number stands in the code.
- 37 products (5 to 14, the tens to 90, the hundreds to 900, the thousands to 10,000) make every whole number from 5 to 10,000 possible with at most four payment windows, up to 100 with at most two. With only the seven buttons, Custom works in steps of 5 up to 270.
- A product that costs more than its name says is left alone, with a warning in the output. Managed Pricing must be off for them.
- No products, or Roblox does not answer: no button. The owner still sees it and reads why.
- Only Roblox's receipt counts, never what the phone says. A payment is kept in the save together with its receipt, so it counts once.
- Members of Roblox Plus pay up to 20 percent less and are counted in full. Whoever paid less than 80 percent is counted with what they paid.
- Switch it off in the running game: `require(game.ServerScriptService.Server.Systems.Flags).set("donate", false)`. What is paid by then still counts.

## Leaderboards
- Power, Robux donated, time played. Money for shop items does not count on the donators board.
- New lists every five minutes, on the full five minutes of Roblox's clock, so in all servers at the same moment. 25 seconds before that everybody's score is written down. A donation is on the board of its own server at once.
- A save that used the TEST tab stays off the power and the time board, unless it is the owner's. Donations always count.
- Numbers: `Config.Boards`, `Config.Donate`.

## Tests
`bash tools/test.sh "donate boards powerboard shop hostile access live"`. Pictures: `bash tools/ui/show.sh "donate donateOwn donateSeven donateOwner donateNone townDonate boardsDonated" phone small desktop`.
