# The live game: facts, and how a change gets there

*State: 25 December 2026, 14:09 IST. Nobody has changed the live game since.*

## Facts
| What | Value |
|---|---|
| Name | Blank Page Nights: Forge a Beast |
| Page | https://www.roblox.com/games/94205355160193 |
| Place id / universe id | `94205355160193` / `10794362522` |
| Live version | **0.16.5.2**, place version 5, the same scripts as `play/BlankPageNights-v16.5.2.rbxl`. In the edit view its card still reads 0.16.5, that is normal |
| Who can play | players from 16 on with a checked age, since 25 Dec, 13:17 IST. Opening it to all ages has conditions: `docs/LAUNCH_CHECKS.md`, section 5 |
| Content rating | Mild. Shown as PG in Australia |
| Page pictures | icon and thumbnail 1 uploaded, they were in Roblox's review. Thumbnails 2 to 5 are not uploaded |
| Players per server | **was 50 when last read. The owner ordered 10. Not set yet** |
| Data Sharing (Roblox may train its AI with the game) | probably still on. The owner should have it off |
| Shop | 26 items are written, none exists on Roblox yet, so players see none of them |
| Developers | the owner's account and one friend: `src/shared/Developer.luau`, by user id. They get the TEST tab and all Robux items for free in the live game. A save that used it is kept off the leaderboards until "Start over" |

## The code here is newer than the live game
`src/` = the live version 0.16.5.2 **plus** finished repairs that were never built into a file: readable words on the training hill, the robe collar on slim avatars, the books of Deadweight and Halfpast. Together they become **16.6**. So a file you build from here changes more than your own change: raise `Config.Version`, run all tests, build with `tests/ship.sh`, and tell the owner everything that is new (`handoff/extra/drafts/LOAD-v16.6.md`).

## Way A: a whole new version (always works, the owner can do it alone)
1. `docs/SHIPPING.md`, steps 1 to 6. The new file lies in `play/`.
2. The owner opens it in Roblox Studio with **File > Open from File**, looks at the version on the card, presses **Play** and tries it.
3. With the owner's yes: **File > Publish As**, click *Blank Page Nights: Forge a Beast*, choose its start place, press **Overwrite**. Not plain "Publish" from a file that was opened from the disk: that makes a second game.
4. Prove it: see "Is it really live?" below.

## Way B: a small change in scripts, when you are connected to Studio
This is how 16.5.1 and 16.5.2 went out.
1. Open the live place itself (Studio tool `open_place` with the two ids above).
2. In Edit mode, not while playing, set the `Source` of the changed scripts. Make the same change here in `src/`, and check that both texts are the same.
3. **File > Publish**. In a place opened from Roblox this goes over the live game.
4. **Trap:** while the window "Experience Settings" is open, Publish does nothing and says nothing. Close it, or close the place and open it again. `save_place` alone only stores an unpublished version.

## Is it really live?
- With Studio's tools: Open Cloud `GET /assets/v1/assets/94205355160193/versions?maxPageSize=3`. The newest must say `published: true`.
- By hand: the version stands small in the bottom left corner of the running game.
- **Old servers keep the old version** until everybody has left them. If a player "does not see the change", all players leave, wait a minute and join again.

## Settings that need the owner's screen
Players per server: [create.roblox.com](https://create.roblox.com) > Creations > the game > Configurations > Places > the start place > Access > **Maximum Visitor Count** = 10 > Save Changes. Roblox opens as many servers as are needed by itself. The names of buttons can change: ask for a screenshot and do not guess. The value can be read at Open Cloud `/cloud/v2/universes/10794362522/places/94205355160193`, field `serverSize`.

If a screen asks for a sign-in, a payment, new terms or an age check: stop, and tell the owner word for word what it says.

## Connecting your tools to Roblox Studio
Roblox Studio has a built-in server for outside AIs ([Roblox's page](https://create.roblox.com/docs/studio/mcp)):
1. In Studio open **Assistant** > **…** > **Manage MCP Servers** and turn on **Enable Studio as MCP server**.
2. On the same page open **Quick connect** and turn on **Codex CLI**. If it is not in the list, install Codex and start Studio again.
3. If that fails, add this to `~/.codex/config.toml` by hand (Mac), then start Codex and Studio again:
```toml
[mcp_servers.Roblox_Studio]
command = "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP"
```
The other AI worked with these Studio tools: `list_roblox_studios`, `open_place`, `execute_luau`, `start_stop_play`, `screen_capture`, `get_console_output`, `open_cloud_invoke`. How to test with them: `handoff/notes/studio-tests.md`. If two Studio windows are open, look at the name first.
