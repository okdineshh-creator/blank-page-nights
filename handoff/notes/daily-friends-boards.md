# Daily gifts, friends, leaderboards

*State: 25 Dec 2026.*

Why: Roblox recommends games by days played (day 1, first week, up to day 28) and by days played together with friends. Joining a friend, an invite and a private server all count (create.roblox.com/docs/discovery).

## Daily gifts
**Files:** `Content`, `Rules`, `Requests` and `Systems` each have a `Daily.luau`; `UI/Screens/Daily.luau` (night sky, seven stars a week); `Controllers/Halos.luau` (the four looks in 3D, the 8 nearest players, 3 on weak phones). Test `tests/daily`.
- 28 nights, numbers in `Content/Daily.luau`. Ink counts in won waves of the player's best level (20 waves on night 1, 250 on night 28), so it fits every level. Emblems belong to that level too.
- Nights 7, 14, 21 and 28 also give a look to wear: Drifting Pages, Ink Ribbons, Star Dust, Dawn Crown. After night 28 it starts again; a look the player already has becomes two more emblems.
- One gift a day, server time. A new day starts at 00:00 UTC. A missed day loses nothing, the count just waits. No streak on purpose, no pressure texts.
- A save may say "taken tomorrow": server clocks differ by seconds at midnight. Only a day further ahead than that is set back, else switching servers gave a second gift.
- Appears after the first won wave, the first forged beast **and** the end of the first lesson. Opens by itself once a day after 2.5 calm seconds in the lobby, never in a run, not within a minute after a fall, never over another page.
- The server marks the day as taken before it gives anything, so a broken save can never pay twice. Off switch: flag `daily`.

## Friends
**Files:** `Systems/Friends.luau`, `UI/Screens/Company.luau`.
- `Config.Friends`: 10% more ink, power and loot per friend in the same server, at most 3 friends = 30%. Never luck, never the devil chance (`tests/daily` proves it).
- Left edge: friends' faces and one empty place with a plus. It opens Roblox's own invite window. In a run it only slides in for 10 seconds after a main boss falls. It hides where Roblox does not allow invites.
- **No reward for sending invites**, only for playing together. Keep it so: Roblox's rules on invites (docs/production/promotion/invite-prompts).
- Free private servers count too. The owner has to switch them on, and only can once the game is public: Creator Hub, the game, Audience, Advanced Settings, "Allow private servers" on, "Requires Robux" off, Save Changes. **Remind them after publishing.**
- `lune run tests/daily`: 127 checks, about 70 seconds. Not tried in real Studio: the real invite window, real friend lookups, how the looks move on a walking player.
- In Studio no new day comes and nobody has friends. The TEST tab shows both: "Next daily look" and "One more friend".

## Leaderboards
The wish: big, 3 of them, "one for maximum time played, one for power level, and one for Robux spent supporting the game", and people can see each player's face, name and achievement.
**Files:** `server/Systems/Boards.luau` and `Statues.luau`, `shared/Rules/Titles.luau` (titles and achievements), `client/Controllers/Leaders.luau`, `world/Names.luau`, `UI/Screens/Boards.luau`, `tests/boards.luau`, `tests/avatar.luau`. Picture `previews/leaderboards.jpg`.
- Three boards in the Hall of Names in the lobby (left of the plaza). Each row: face (Roblox headshot), name, title, achievement. Statues of the top three of each board are their own avatars in stone. The same lists are a page in the menu.
- Robux spent counts only confirmed purchases on the server (after the receipt is stored, and passes once). Never taken from the client.
- One whole number per player and board holds score and achievement together: score * 100000 + achievement; power is stored as a logarithm. Ordered stores are called `<StoreName>_top_<kind>`. Player data: `stats.played`, `stats.spent`.
- Requests: three lists every 2 minutes per server, deeper pages every fifth time, a player's own rows at most every 3 minutes. Far below Roblox's limits with 20 players.
- Devils stay secret: a player who has one only gets "Found the last secret" as achievement.
- Untested in Studio: real headshots and avatars (needs a published place with API access switched on), and ordered stores with real players.
