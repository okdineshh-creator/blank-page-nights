#!/bin/bash
# Writes CHATGPT-BRIEF.md: the whole handoff as one file, for a chat that cannot open this folder. Run it again after changing a page.
cd "$(dirname "$0")/.." || exit 1
{
cat <<'T'
# Blank Page Nights: the whole briefing in one file

You are an AI in a plain chat. You take over the development of a finished, LIVE Roblox game that another AI built. You know nothing about it: this file is everything. The owner is **not a programmer** and has no plan for what comes next, so you lead: say what is next, why, and what to click, one step at a time, in short plain sentences.

## How we work in a plain chat
You cannot see the game's folder. So:
1. Choose the next task from part 3 below. Tell the owner in two sentences what it is and what the players get from it.
2. Find the files in the list in part 5. Ask the owner to upload those files from the folder `src` (whole files, a few at a time). Never guess what is in a file, never write one new from memory.
3. Give back each changed file **whole**, ready to copy, and say which file it replaces. Keep `--!strict` and the two lines at the top.
4. The owner puts it into Roblox Studio: open the game file in `play`, find the script in the **Explorer**, double-click it, select everything, paste, press **Play**, try it. Then they send you the red lines from the **Output** window, if there are any. The same text also has to replace the file in the folder `src`, or the next version loses it.
   - `src/server` is in Studio under **ServerScriptService**, `src/client` under **StarterPlayer > StarterPlayerScripts**, `src/shared` under **ReplicatedStorage**. A folder with an `init` file is one script with others inside it.
5. Only with the owner's yes it goes live, by part 2.
In a plain chat nobody can run the 36 tests. Say so, keep changes small, and for anything big tell the owner to use **Codex** in the ChatGPT app with this folder instead: there the tests run by themselves.

T
echo; echo "# Part 1. The game and its rules"; echo; sed -n '/^## 1. The game/,/^## 3. The first hour/p' HANDOFF.md | sed '$d'
sed -n '/^## 4. Rules/,/^## 6. One/p' HANDOFF.md | sed '$d'
echo "# Part 2. The live game"; echo; sed 1d docs/LIVE.md
echo; echo "# Part 3. What is open"; echo; sed 1d handoff/OPEN.md
echo; echo "# Part 4. What the owner wants"; echo; sed 1d handoff/WISHES.md
echo; echo "# Part 5. Every script and what it is for"; echo
bash tools/files.sh src | sed 's/^/- /' | cut -c1-190
} | sed 's/^## /## /' > CHATGPT-BRIEF.md
wc -c CHATGPT-BRIEF.md
