"""The list for a sample of two whole forges: a small one of rank F, then the greatest one."""
rows = []
def add(t, name, *a): rows.append((round(t, 3), name, a))
def forge(t, rank, order, emblems, quick):
    add(t, "forge.simmer", 0.9, 1, 60); add(t, "level:forge.boil", 0.0); add(t, "forge.boil", 1, 1, 60)
    luck = 0
    for i in range(5):
        full = i < emblems
        if not full: break
        add(t + 0.5, "emblem.lift"); add(t + 0.95, "emblem.near"); add(t + 1.2, "forge.sizzle", 1, 0.92 + 0.05 * i)
        luck += (1.0 if order >= 6 else 0.35) / emblems
        for k in range(8):
            x = luck - (1 - (k + 1) / 8) * ((1.0 if order >= 6 else 0.35) / emblems)
            add(t + 1.25 + k * 0.05, "level:forge.boil", round(x, 3), round(1 + 0.12 * x, 3)); add(t + 1.25 + k * 0.05, "level:forge.simmer", round(1 - 0.6 * x, 3))
        add(t + 1.35, "dial.fly"); add(t + 1.6, "dial.up")
        t += 1.15 if not quick else 1.0
    t += 1.3
    add(t, "forge.light"); add(t, "level:forge.strain", 0.0, 0.8); add(t, "forge.strain", 1, 1, 60)
    for k in range(12): add(t + k * 0.1, "level:forge.strain", round(0.35 * k / 12, 3), round(0.8 + 0.1 * k / 12, 3))
    t += 1.2; add(t, "forge.let")
    blows = 1 if quick else 3
    for b in range(blows):
        add(t + 0.25, "forge.raise", 1, 0.94 + 0.05 * b)
        add(t + 1.05, "forge.drop"); t += 1.4
        add(t, ["forge.good", "forge.good", "forge.perfect"][b + (3 - blows)], 1, 1 + 0.05 * b); add(t, "any.boom", 0.8, 0.85 + 0.1 * b); add(t + 0.1, "forge.glow")
        t -= 0.2
    t += 0.75
    steps = order + 1
    kinds = ["forge.groan", "forge.steam", "forge.rivet"]
    for k in range(steps):
        x = (k + 1) / 8
        add(t, "level:forge.strain", round(0.35 + 0.65 * x, 3), round(0.9 + 0.4 * x, 3)); add(t, kinds[k % 3]); 
        if k >= 3: add(t + 0.2, kinds[(k + 1) % 3], 0.8)
        add(t, "dial.up", 1, 0.9 + 0.06 * k)
        t += 0.42
    if order >= 5: add(t, "forge.climb"); add(t + 0.5, "forge.steam"); add(t + 1.0, "forge.groan"); add(t + 1.3, "forge.rivet"); add(t + 1.55, "forge.rivet"); t += 2.0
    else: add(t, "forge.climbShort"); add(t + 0.5, "forge.rivet"); t += 1.0
    still = 0.6 if order >= 6 else 0.35
    add(t, "hush", still); t += still
    add(t, "burst." + rank); add(t + 0.3, "forge." + rank); add(t, "duck", 1.5)
    add(t + (0.9 if order < 5 else 2.2), "forge.cool")
    return t
add(0, "music:library", "calm")
t = forge(0.2, "F", 0, 2, True)
t = forge(t + 3.0, "SS", 7, 5, False)
add(t + 0.5, "music:libraryBright", "calm")
add(t + 6.5, "end")
open("/tmp/forge.txt", "w").write("\n".join("\t".join([str(t), name] + [str(v) for v in a]) for t, name, a in sorted(rows, key=lambda r: r[0])) + "\n")
print(len(rows), "lines,", t + 6.5, "s")
