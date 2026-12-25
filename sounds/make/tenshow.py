"""One listening film of the ten devils: every moment at the second it has in the person's videos.
tenshow.py makes /tmp/ten-mix.txt and the stills; scoremix.py lays the sounds under it."""
import os

from PIL import Image, ImageDraw, ImageFont

ADULTS = "/mnt/project-files/uploads/hearth/9d760dfa-163e-45ca-a554-3ee47826c369"
KIDS = "/mnt/project-files/uploads/hearth/9c008b20-5c3e-445b-8050-9924a105be95"
R = lambda *a: list(a)
# (name, element, [trick, cues], [attack, cues], [signature, cues], [ultimate, cues, length])     seconds inside each part
SHOW = [
    ("deadweight", "gravity", ("heavy pebble", [(0.1, "cry"), (1.4, "pebble")], 2.4), ("heavy claw", [(0.0, "growl"), (0.6, "claw")], 2.1),
     ("gravity crush", [(0.0, "pull"), (2.1, "crush"), (3.2, "crush")], 5.0),
     ("Dead centre", [(0.0, "orb"), (3.3, "hole"), (3.3, "tear"), (8.38, "HUSH"), (8.6, "burst"), (11.0, "laugh")], 13.4)),
    ("halfpast", "time", ("stopped fall", [(0.0, "cry"), (1.1, "stop")], 2.4), ("clock hand", [(0.1, "tick"), (0.3, "tock"), (0.5, "hand"), (1.2, "hand")], 2.1),
     ("six-arm time freeze", [(0.0, "growl"), (0.3, "tick"), (0.55, "tock"), (0.8, "tick"), (1.1, "freeze"), (2.8, "strike")], 5.0),
     ("The long minute", [(0.9, "dial"), (3.7, "strike"), *[(4.4 + 0.27 * k, "stick") for k in range(12)], (7.6, "freeze"), (8.78, "HUSH"), (9.0, "break")], 11.6)),
    ("strikethrough", "sword", ("three cuts", [(0.0, "cry"), (1.0, "cut"), (1.3, "cut"), (1.6, "cut")], 2.4), ("greatsword slash", [(0.0, "draw"), (0.5, "slash")], 2.1),
     ("strike out", [(0.1, "growl"), (1.1, "strike"), (2.3, "strike")], 4.6),
     ("Final edit", [(0.4, "draw"), (2.0, "swords"), (4.6, "cuts"), (6.9, "slash"), (7.78, "HUSH"), (8.0, "line")], 11.4)),
    ("quillflock", "ravens", ("burst of feathers", [(0.0, "cry"), (1.2, "feathers")], 2.6), ("talons and quills", [(0.0, "caw"), (0.3, "talons"), (0.6, "talons"), (1.1, "quills")], 2.2),
     ("raven swarm", [(0.0, "wings"), (0.4, "swarm"), (1.2, "caw"), (2.8, "wings"), (2.8, "talons")], 4.6),
     ("Black flock", [(0.2, "wings"), (0.4, "swarm"), (2.85, "moon"), (6.88, "HUSH"), (7.1, "burst")], 10.2)),
    ("bottomwell", "ink", ("into the puddle", [(0.0, "cry"), (1.4, "puddle")], 2.6), ("coil whip", [(0.0, "growl"), (0.5, "coil"), (0.8, "coil"), (1.3, "coil")], 2.4),
     ("abyss spikes", [(0.1, "rise"), (1.4, "spikes"), (2.4, "spikes")], 4.6),
     ("No bottom", [(0.4, "deep"), (5.05, "ring"), (6.8, "spikes"), (7.28, "HUSH"), (7.5, "burst")], 10.6)),
    ("rimejaw", "ice", ("breakfast", [(0.0, "cry"), (1.3, "crunch")], 2.6), ("hammer slam", [(0.0, "growl"), (0.6, "hammer"), (1.3, "hammer")], 2.6),
     ("black ice eruption", [(1.2, "ice"), (2.7, "ice")], 5.0),
     ("Hard winter", [(0.2, "blizzard"), (5.6, "jaws"), (6.2, "jaws"), (7.18, "HUSH"), (7.4, "shatter")], 10.6)),
    ("snuffwick", "black fire", ("the wick goes out", [(0.0, "cry"), (1.4, "out"), (2.1, "light")], 2.9), ("staff and bell", [(0.5, "staff"), (0.9, "staff"), (1.5, "bell")], 3.0),
     ("black fire vortex", [(0.0, "growl"), (0.4, "vortex"), (2.7, "bell")], 4.8),
     ("Last light", [(0.4, "dark"), *[(2.4 + 0.36 * k, "ember") for k in range(5)], (4.4, "drop"), (6.8, "crack"), (7.38, "HUSH"), (7.6, "burst")], 11.0)),
    ("blockquote", "space", ("over there", [(0.0, "cry"), (1.2, "over")], 2.5), ("flying fists", [(0.0, "growl"), (0.5, "fist"), (0.9, "fist"), (1.4, "fist")], 2.4),
     ("severance", [*[(0.3 + 0.125 * k, "cube") for k in range(8)], (1.5, "sever"), (2.7, "sever")], 4.8),
     ("Cut from the page", [(0.6, "frame"), (2.4, "tiles"), (4.92, "press"), (8.1, "cube"), (8.48, "HUSH"), (8.7, "burst")], 11.6)),
    ("proofglare", "eyes", ("caught you looking", [(0.0, "cry"), (1.5, "caught")], 2.9), ("stare", [(0.2, "blink"), (0.6, "stare"), (1.3, "stare")], 2.8),
     ("binding curse", [(0.1, "ribbon"), (0.5, "ribbon"), (0.9, "ribbon"), (1.24, "bind")], 4.4),
     ("Every eye", [(0.7, "open"), (2.4, "sky"), (4.6, "ribbon"), (5.0, "ribbon"), (6.45, "shut"), (6.78, "HUSH"), (7.0, "burst")], 10.4)),
    ("lastword", "words", ("a word gets out", [(0.0, "whisper"), (1.0, "word"), (1.2, "cry")], 2.8), ("one word", [(0.5, "word"), (0.9, "word")], 2.2),
     ("word shockwave", [(0.0, "growl"), (0.4, "whisper"), (2.3, "shock"), (2.6, "word")], 5.0),
     ("The last word", [(0.8, "rip"), (2.0, "letters"), (4.8, "scream"), (7.28, "HUSH"), (7.5, "stamp"), (9.6, "sew")], 11.6)),
]


def main():
    rows, stills, at = [(0, "gain", "1.75"), (0, "music:kilnDeep2", "fight", "0"), (0, "duck", "900", "0.42")], [], 0.3
    for who, element, trick, attack, sign, ult in SHOW:
        for part, (title, cues, long) in enumerate((trick, ("", [(0.0, "TURN"), (1.35, "roar")], 4.4), attack, sign, ult)):
            stills.append((who, element, part, at, long))
            for t, word in cues:
                name = {"TURN": "devil.turn", "HUSH": "hush"}.get(word, f"{who}.{word}")
                rows.append((round(at + t, 3), name, *(("0.22",) if word == "HUSH" else ())))
            at += long
        at += 0.5
    rows.append((round(at, 2), "end"))
    rows.sort(key=lambda r: r[0])
    open("ten-mix.txt", "w").write("\n".join("\t".join(str(v) for v in r) for r in rows) + "\n")
    os.makedirs("/tmp/tenstills", exist_ok=True)
    font = lambda size, bold=True: ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if bold else ''}.ttf", size)
    grown, small = Image.open(ADULTS).convert("RGB"), Image.open(KIDS).convert("RGB")
    out = ["ffconcat version 1.0"]
    for k, (who, element, part, t, long) in enumerate(stills):
        row = next(i for i, s in enumerate(SHOW) if s[0] == who)
        x, y = row % 5 * 640, row // 5 * 760
        face = (small if part == 0 else grown).crop((x, y, x + 640, y + 712)).resize((647, 720), Image.LANCZOS)
        page = Image.new("RGB", (1280, 720), (20, 21, 27))
        page.paste(face, (0, 0))
        d = ImageDraw.Draw(page)
        d.text((700, 92), f"{row + 1:02d}", font=font(26), fill=(120, 122, 134))
        d.text((700, 126), who.capitalize(), font=font(58), fill=(245, 245, 248))
        d.text((702, 200), element, font=font(26, False), fill=(150, 152, 164))
        lines = [("Trick", SHOW[row][2][0]), ("Grows up", "roar"), ("Attack", SHOW[row][3][0]), ("Signature", SHOW[row][4][0]), ("Ultimate", SHOW[row][5][0])]
        for i, (kind, title) in enumerate(lines):
            on = i == part
            yy = 300 + i * 68
            if on:
                d.rectangle((700, yy - 4, 706, yy + 46), fill=(226, 40, 52))
            d.text((724, yy - 4), kind, font=font(17, False), fill=(190, 190, 200) if on else (92, 94, 106))
            d.text((724, yy + 16), title, font=font(27), fill=(255, 255, 255) if on else (106, 108, 120))
        page.save(f"/tmp/tenstills/{k:03d}.jpg", quality=92)
        begin = 0 if k == 0 else t
        until = stills[k + 1][3] if k + 1 < len(stills) else at
        out += [f"file {k:03d}.jpg", f"duration {until - begin:.3f}"]
    out.append(f"file {len(stills) - 1:03d}.jpg")
    open("/tmp/tenstills/list.txt", "w").write("\n".join(out) + "\n")
    print("length", round(at, 2), len(stills), "stills")


main()
