"""Turns the trailer's director into a listener: same scenes, same story clock, no pictures. Writes what the game itself wants to be heard.
python3 earshot.py -> /root/bpn/tools/lune/earshot.luau"""
s = open("/root/trailer/tools/director.luau").read()
def swap(a, b, n=1):
    global s
    assert s.count(a) >= 1, a
    s = s.replace(a, b, n)
swap("Screen.start()\n", """Screen.start()
local heard = {}
local now0 = -99
local Ear = sim:need(CLIENT .. "Controllers/Sound")
local function note(kind, name, o)
	o = o or {}
	table.insert(heard, { t = now0, kind = kind, name = name, volume = o.volume or 1, pitch = o.pitch or 1, seconds = o.seconds, step = o.step, heavy = o.heavy })
end
Ear.play = function(name, o)
	note("play", name, o)
	return true
end
Ear.stop = function(name)
	note("stop", name)
end
Ear.level = function(name, volume, pitch)
	note("level", name, { volume = volume, pitch = pitch })
end
Ear.hush = function(seconds)
	note("hush", "hush", { seconds = seconds })
end
Ear.breath = function(seconds)
	note("breath", "breath", { seconds = seconds })
end
Ear.freeze = function(seconds)
	note("freeze", "freeze", { seconds = seconds })
end
""")
swap("		sim:run(step, step)\n		now += step\n", "		now0 = now + step\n		sim:run(step, step)\n		now += step\n")
s = s.replace("while queue[1] and queue[1].t <= now + 1e-6 do\n			local job = table.remove(queue, 1)\n", "while queue[1] and queue[1].t <= now + 1e-6 do\n			local job = table.remove(queue, 1)\n			now0 = now\n")
swap("local f = { fx = Shots.capture() }", "local f = { fx = {} }")
swap("	if spec.screen then\n		Shots.pictureOf(f)\n	end\n", "")
i = s.index('fs.writeFile(out .. ".l"')
s = s[:i] + """fs.writeFile(out .. ".ear.json", serde.encode("json", { count = #lines, fps = fps, times = times, heard = heard, hit = nil }))
print(string.format("%s: %d pictures, %d sounds, %.1f s", out, #lines, #heard, os.clock() - clock))
for _, e in sim.errors do
	print("error:", e)
end
process.exit(0)
"""
open("/root/bpn/tools/lune/earshot.luau", "w").write(s)
