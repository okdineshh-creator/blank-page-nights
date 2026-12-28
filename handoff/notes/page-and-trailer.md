# Game page and trailer

*State: 25 Dec 2026, 09:00 IST.*

**27 Dec:** the game is live, icon and thumbnail 1 are uploaded, thumbnails 2 to 5 and the promotional text are not. The trailer is finished in its third cut. The description says 10 players.

## Game page: approved by the owner
- Approved on 25 Dec, 06:43 IST: picture 1 "The call" as main thumbnail, all five thumbnails, the Ember Hound icon, the title **"Blank Page Nights: Forge a Beast"**.
- To upload: folder `game-page/ready-to-upload`, every file is named after Roblox's field, `0-steps.md` has the clicks. Use it at the **first private publish**, that window asks for all of it. The second File > Publish leads to the button that opens the game to players.
- Added by us, told to the owner: Promotional Text "⚔️ Monster RPG" (optional field), genre RPG / Action RPG (can only be changed once in 30 days).
- Everything else in `game-page`: originals with long names, `page-text.md` (reasons, other titles, alt texts), overview pictures, `studio/` (tools).
- The pictures were made from version 13. Tiny things changed on the beasts since. Left as approved on purpose, do not render again without a reason. After bigger model changes compare again.
- Facts in the description (926 characters): 6 lands, 12 bosses, 16 books and 10 elements without devils, 4 clans, ranks F to SS, 10 players, bond doubles strength, some beasts follow home, rebirth keeps beasts, offline pay.

**Roblox's rules** (read 25 Dec 2026)
- Icon square, at least 512 x 512. Thumbnails 16:9, 1920 x 1080, under 3 MB, up to 10; 2 to 5 active on Home are tested per player; the bottom edge is covered by the player count (create.roblox.com/docs/production/publishing/thumbnails).
- Since 19 Oct 2026 no Home recommendation without a custom thumbnail (devforum.roblox.com/t/4945086).
- Description: first 160 characters show on phones, 1,000 in all; no list of buttons, no hashtags. Name: keep it, no repeated words, one or two emojis; money words are demoted.
- Promotional Text: beta since 3 Nov 2026, shown to some new players only, meant for news such as an update (devforum.roblox.com/t/4973915).
- No threatening weapons, gore, gambling in pictures; everything must really be in the game. Videos must be real gameplay, films from our preview tools cannot be uploaded there.

**Keep out of page, icon and shop pictures:** devils in any form (Overlord, Naberius, the ten, all Kids, their books), any count that includes them, the giant horned statue in Kiln Deep, the open Blank Book. Say eclipse, never "black sun" (a real hate symbol). **No rank letters in a row** ("A" next to "SS"), no big "SS" beside the eclipse, also in shop pictures and trailers. Look at every model for shapes that read as body parts.

More pictures: `game-page/studio/README.md` (build.sh, maps.sh, pose, render, pack), `scenes.py` holds every scene. A 640 x 360 test takes 20 seconds, full size 2 to 4 minutes. One subject, one action, light from behind, monsters from the side with the mouth open; a blue monster needs a golden sky.

## Trailer: in work
**Read `trailer/STATE.md` first** (the finished film and how to change it), then `trailer/HANDOFF.md` (rules, shots, how to draw; the order of the film in it is the older first cut). Tools and plans: `trailer/source`. They expect folders of the first account: `bash handoff/extra/trailer-setup.sh` puts those in place and builds the six lands (12 seconds, tried in a fresh copy: `tools/run.sh hook`, then `tools/peek.sh hook 0,60,130` gives a sheet). The finished pictures (hundreds of megabytes) are not in the repository: they come with the download, or are drawn again from the plans.
- Wishes: slow motion hook in the first second, then "full crazy camera action and a full showcase of the whole game", "The devil heard you" as a teaser, visuals first, then sound effects all over. "Please don't force anything in the trailer. Everything should feel natural and fully complement the game's features". About `sneak-peek.mp4`: "yooo that was so good", keep that style.
- Two films: one for YouTube, TikTok and Discord with the devil teaser. The Roblox page only takes real gameplay (60 s, 1920x1080, under 100 MB, three uploads a month, rejected ones count), so that one has no devils and is recorded in the real game.
- The owner's own clip (Deadweight, kid against adult) is allowed in the teaser only. It is theirs and not in the repository: ask them for it. The other nine devils show their eyes only. Nothing is uploaded by us.
- How it is made: the real game code plays every scene on a slow motion clock (`director.luau`), our own camera and lens draw it (`cams.mjs`, `film.cjs`, 2 s a picture), `cutlib.py` gives colour, words and impacts. No Studio needed, no AI video, no stock.
- Traps: the game's two-frame colour split looks like rainbows at 30 pictures a second, `film.cjs` takes it out. The four big tier beasts never come out of the forge, only the ranked ones. The forge row F to SS and "Skip" are stripped from the picture.
