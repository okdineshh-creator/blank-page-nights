"""Writes the numbers that Roblox gave the uploaded files into the game.

fill.py <project> "bpn-effects-1=123 bpn-effects-2=456 ..."   (the line that sounds/sound-check.txt prints)

Nothing is written unless every file of sound-check.txt has a number of its own. pack.py keeps the numbers later.
"""
import os
import re
import sys


def main(project, line):
    path = os.path.join(project, "src/shared/Content/Sounds.luau")
    check = open(os.path.join(project, "sounds/sound-check.txt")).read()
    wanted = re.findall(r'\{ "(bpn-[a-z]+(?:-\d+)?)", [\d.]+ \}', check)
    got, wrong = {}, []
    for name, number in re.findall(r"(bpn-[a-z]+(?:-\d+)?)\s*=\s*(?:rbxassetid://)?(\d+)", line):
        if name in got and got[name] != number:
            wrong.append(f"{name} has two numbers: {got[name]} and {number}")
        got[name] = number
    wrong += [f"{name} has no number" for name in wanted if name not in got]
    wrong += [f"{name} is not one of our files" for name in got if name not in wanted]
    wrong += [f"{name}: {number} is too short for an asset number" for name, number in got.items() if len(number) < 6]
    owner = {}
    for name, number in got.items():
        if number in owner:
            wrong.append(f"{name} and {owner[number]} have the same number")
        owner[number] = name
    text = open(path).read()
    for name in got:
        if text.count(f'["{name}"] = "') != 1:
            wrong.append(f"{name} has no place in Sounds.luau")
    if wrong:
        print("NOTHING WRITTEN\n  " + "\n  ".join(wrong))
        return 1
    for name, number in got.items():
        text = re.sub(rf'\["{re.escape(name)}"\] = "[^"]*"', f'["{name}"] = "rbxassetid://{number}"', text)
    open(path, "w").write(text)
    print("written:", ", ".join(f"{name} {number}" for name, number in got.items()))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2]))
