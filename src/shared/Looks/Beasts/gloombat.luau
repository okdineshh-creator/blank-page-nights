--!strict
-- Gloom Bat, uncommon: it is cut out of the dark between two street lamps and never quite sewn together. Every time it moves too fast
-- it falls apart into scraps, and the scraps meet again somewhere else.
-- Habit: it hangs upside down from nothing, wraps itself in its wings and watches. Then it is gone, and behind you.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Spot = require(script.Parent.Shared.Spot)
local Tier = require(script.Parent.Shared.Tier)
local Ease = Kit.Ease

local hex = Color3.fromHex
local MOON, NIGHT, DUSK = hex("BFD0FF"), hex("181B22"), hex("303845")
local DRIP, DRIP_FADE = { hex("2A303B"), hex("1A1E26"), hex("12141A") }, { 0.9, 0.8, 0.45, 0 }
local GLOW: any = { mat = "neon", shadow = false, line = false }
local AWAY = -90 -- how far under the floor the body waits while only its scraps are there

-- between these seconds of a clip it is not there. The idle one counts on its loop
local L = 7.4
local GONE: { [string]: { { number } } } = {
	idle = { { 5.0, 5.42 } }, attack = { { 0.12, 0.3 }, { 0.74, 0.9 } }, special = { { 0.62, 0.72 }, { 0.86, 0.96 }, { 1.1, 1.2 }, { 1.36, 1.5 } },
	ultimate = { { 0.04, 0.2 }, { 1.3, 1.46 } }, hurt = { { 0.07, 0.3 } }, appear = { { -0.5, 0.42 } }, fall = { { 0.98, 99 } }, happy = { { 1.08, 1.3 } },
}

return function(s: Kit.Builder)
	s:palette({ ink = "3E444E", dusk = "59616E", skin = "4B5464", web = "384050", pale = "C3C9D4", glow = "9FB6F5", hot = "DCE6FF", void = "101216" })
	s:grain({ ink = "hide", dusk = "leather", skin = "leather", web = "leather", pale = "limestone" })
	s.info.side = 0.62

	s:bone("Body", "Root", { 0, 4.5, 0 })
	s:bone("Hips", "Body", { 0, -0.62, 0.08 })
	s:bone("Neck", "Body", { 0, 0.86, -0.1 })
	s:bone("Head", "Neck", { 0, 0.4, -0.2 })
	s:bone("Jaw", "Head", { 0, -0.14, -0.12 })

	-- ───── body: narrow, with a mantle of shards and nothing whole below the waist ─────
	s:soft("Body", { 1.24, 1.16, 0.94 }, { 0, 0.4, 0 }, "ink", 0.2)
	s:box("Hips", { 0.82, 0.92, 0.62 }, { 0, 0.12, 0 }, "dusk", { rot = { -6, 0, 0 } })
	s:mirror(function(side)
		Grim.blade(s, "Body", { side * 0.58, 0.86, -0.46 }, { side * 0.08, 0.02, -0.5 }, 0.24, 0.1, "dusk", nil, { 0, 0, -1 })
		Grim.blade(s, "Body", { side * 0.5, 0.36, -0.46 }, { side * 0.06, -0.42, -0.42 }, 0.18, 0.08, "pale", { d = 2 }, { 0, 0, -1 })
	end)
	for i = 0, 8 do
		local a = (i / 8 - 0.5) * 4.9 + math.pi
		local x, z = -math.sin(a), -math.cos(a)
		Grim.blade(s, "Body", { x * 0.36, 0.94, z * 0.3 }, { x * 1.06, 0.98 - 0.42 * (i % 2), z * 0.96 }, 0.46, 0.1, if i % 2 == 0 then "ink" else "dusk", { d = if i % 2 == 0 then 1 else 2 }, { x * 0.4, 1, z * 0.4 })
	end
	-- the rag it trails behind
	local rag = s:chain("Rag", "Hips", 4, { 0, -0.3, 0.04 }, { 0, -0.5, 0.05 })
	for i = 1, 4 do
		local w = 0.8 - 0.17 * i
		s:box(rag[i], { w, 0.62, 0.16 }, { 0, -0.24, 0 }, if i % 2 == 0 then "ink" else "web")
		s:tri(rag[i], { (if i % 2 == 0 then 1 else -1) * w * 0.5, 0, 0 }, { (if i % 2 == 0 then 1 else -1) * w * 0.4, -0.4, 0 }, { (if i % 2 == 0 then 1 else -1) * (w * 0.5 + 0.34), -0.86, 0.1 }, 0.06, "skin", { d = if i < 3 then 1 else 2 })
	end
	s:sway(rag, { stiff = 34, damp = 3, lift = 30, wind = 9, hang = 0.6 })
	-- hooks it hangs from
	s:mirror(function(side, l)
		local foot = "Foot" .. l
		s:bone(foot, "Hips", { side * 0.3, -0.24, 0.02 })
		s:box(foot, { 0.14, 0.62, 0.14 }, { 0, -0.24, 0 }, "ink")
		for k = -1, 1, 2 do
			Grim.thorn(s, foot, { 0.06 * k, -0.5, 0 }, { 0.12 * k, -0.86, -0.22 }, 0.11, "pale", { d = if k == 1 then 1 else 2 })
		end
	end)

	-- ───── head: a mask of blocks, ears that are half horn ─────
	s:box("Neck", { 0.54, 0.52, 0.5 }, { 0, 0.14, -0.06 }, "dusk", { rot = { -18, 0, 0 } })
	s:soft("Head", { 0.96, 0.7, 0.84 }, { 0, 0.18, 0.02 }, "ink", 0.16)
	s:wedge("Head", { 0.58, 0.32, 0.56 }, { 0, 0.08, -0.6 }, "dusk")
	s:box("Head", { 0.22, 0.12, 0.1 }, { 0, 0.04, -0.88 }, "void")
	s:mirror(function(side, l)
		-- a heavy brow, and under it an eye like a slit in a shutter
		Grim.blade(s, "Head", { side * 0.05, 0.2, -0.7 }, { side * 0.64, 0.66, -0.14 }, 0.26, 0.14, "pale", nil, { side * 0.2, 0.6, -1 })
		s:box("Head", { 0.36, 0.09, 0.08 }, { side * 0.27, 0.16, -0.44 }, "hot", { mat = "neon", shadow = false, line = false, rot = { 0, side * -20, side * 24 } })
		Grim.thorn(s, "Head", { side * 0.18, -0.06, -0.74 }, { side * 0.17, -0.6, -0.72 }, 0.13, "pale")
		Grim.thorn(s, "Head", { side * 0.25, -0.06, -0.5 }, { side * 0.26, -0.32, -0.48 }, 0.1, "pale", { d = 2 })
		local ear = "Ear" .. l
		s:bone(ear, "Head", { side * 0.32, 0.46, 0.06 })
		local from = Vector3.new(0, -0.04, 0)
		for i, to in { Vector3.new(side * 0.28, 0.6, 0.02), Vector3.new(side * 0.42, 1.24, 0.14), Vector3.new(side * 0.34, 1.86, 0.36) } do
			local way = to - from
			local mid, w = from + way * 0.47, 0.3 - 0.06 * i
			s:box(ear, { w, way.Magnitude * 0.9, w }, { mid.X, mid.Y, mid.Z }, if i == 3 then "pale" else "dusk", { rot = Grim.lay(way) })
			from = to
		end
		-- the skin of the ear, torn once
		s:tri(ear, { side * 0.1, 0.1, 0.06 }, { side * 0.36, 0.84, 0.12 }, { side * 0.98, 0.52, 0.34 }, 0.06, "skin")
		s:tri(ear, { side * 0.38, 0.92, 0.14 }, { side * 0.36, 1.6, 0.3 }, { side * 0.88, 1.12, 0.38 }, 0.06, "web", { d = 2 })
	end)
	s:sway({ "EarL" }, { stiff = 150, damp = 9, lift = 10, wind = 3 })
	s:sway({ "EarR" }, { stiff = 150, damp = 9, lift = 10, wind = 3 })
	s:box("Jaw", { 0.44, 0.11, 0.62 }, { 0, -0.05, -0.36 }, "dusk")
	s:box("Jaw", { 0.32, 0.06, 0.46 }, { 0, 0.03, -0.36 }, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
	s:mirror(function(side)
		Grim.thorn(s, "Jaw", { side * 0.13, 0, -0.6 }, { side * 0.14, 0.28, -0.62 }, 0.09, "pale", { d = 2 })
	end)

	-- ───── wings: more holes than skin ─────
	local FINGERS = { { 36, 4.3 }, { 72, 5.1 }, { 108, 4.3 }, { 146, 3.1 } }
	local both = {}
	s:mirror(function(side, l)
		both[if side < 0 then 1 else 2] = Grim.wing(s, "Body", side, l, {
			root = { 0.46, 0.62, 0.16 }, sweep = 14, tilt = 5, thick = 0.27, bone = "ink", quill = "dusk", skin = "skin", web = "web", claw = "pale", scallop = 0.46,
			arm = { 60, 1.6 }, fore = { 32, 2.2 }, fingers = FINGERS, shut = { 118, 12, 190, 184, 178, 172 }, hem = { 0.3, -1.7, 0.3 },
		})
		-- strips that only hang on by one corner
		for i, f in FINGERS do
			local function dir(turn: number, far: number): { number }
				local a = math.rad(f[1] + turn)
				return { side * math.sin(a) * f[2] * far, math.cos(a) * f[2] * far, 0.08 }
			end
			s:tri(`Fin{l}{i}`, dir(0, 0.98), dir(7, 0.66), dir(17, 1.14), 0.05, if i % 2 == 0 then "skin" else "web", { d = if i % 2 == 0 then 1 else 2 })
		end
	end)

	s:socket("Mouth", "Head", { 0, -0.06, -0.94 })
	s:socket("ClawL", "ForeL", { -1.2, 1.9, -0.4 })
	s:socket("ClawR", "ForeR", { 1.2, 1.9, -0.4 })
	s:socket("Crown", "Head", { 0, 2.0, 0.2 })

	-- ───── animation ─────
	-- out: from this second on it is gone. back: the pose it has when it is there again
	local function out(t: number): any
		return { t, 0, 0, 0, y = AWAY, e = "hold" }
	end
	local function still(t: number): any
		return { t, 0, 0, 0, y = AWAY }
	end
	s:clip("idle", {
		length = L, loop = true,
		waves = Grim.flap({ { "Body", "y", 0.17, 1.2333, 0.2 }, { "Head", "rx", 2, 1.2333 }, { "Body", "rx", 2, 2.4667 } }, both, 13, 1.2333),
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.0, 0, 0, -14, y = -0.2 }, { 2.5, 0, 0, 180, y = 1.0, e = "back" }, { 2.8, 0, 0, 180, y = 0.8 }, { 4.95, 0, 0, 180, y = 0.8 }, out(5.0), still(5.4), { 5.42, 0, 0, 0, y = -0.6, z = 0.8, e = "hold" }, { 5.7, -8, 0, 0, y = 0.4, z = -0.3, e = "out" }, { 6.4, 0, 0, 0 }, { L, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.75, -4, 40, 0, e = "back" }, { 1.5, -4, 42, 0 }, { 1.8, 0, 0, 0 }, { 2.6, 22, 0, 0 }, { 3.2, 24, 0, 0 }, { 3.35, 20, 44, 0, e = "back" }, { 4.1, 20, 46, 0 }, { 4.25, 20, -34, 0, e = "back" }, { 4.9, 22, -36, 0 }, { 5.42, -10, 0, 0, e = "hold" }, { 5.7, 18, 0, 0, e = "out" }, { 6.4, 0, 0, 0 }, { L, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.75, 0, 0, 14, e = "back" }, { 1.5, 0, 0, 14 }, { 1.8, 0, 0, 0 }, { 3.35, 0, 0, 18, e = "back" }, { 4.1, 0, 0, 18 }, { 4.25, 0, 0, -18, e = "back" }, { 4.9, 0, 0, -18 }, { 5.42, 0, 0, 0, e = "hold" }, { L, 0, 0, 0 } },
			Jaw = { { 0, -4, 0, 0 }, { 5.42, -6, 0, 0, e = "hold" }, { 5.62, -52, 0, 0, e = "out" }, { 6.05, -44, 0, 0 }, { 6.25, -4, 0, 0, e = "in" }, { L, -4, 0, 0 } },
		}, both, { { 0, 0.92, 0, 8 }, { 1.8, 0.92, 0, 8 }, { 2.5, 0.02, 0, -24, e = "out" }, { 4.98, 0, 0, -28 }, { 5.42, 0.3, 30, 0, e = "hold" }, { 5.64, 1.08, 20, 6, e = "back" }, { 6.4, 0.95, 2, 8 }, { L, 0.92, 0, 8 } }),
		faces = { { 0, "angry" } }, cues = { { 2.3, "flutter" }, { 5.0, "whoosh" }, { 5.6, "screech" } },
	})
	s:clip("walk", {
		length = 0.6, loop = true,
		waves = Grim.flap({ { "Body", "y", 0.24, 0.6, 0.22 }, { "Head", "rx", 4, 0.6, 0.1 }, { "Body", "rz", 5, 1.2 } }, both, 32, 0.6),
		keys = Grim.wings({ Body = { { 0, -26, 0, 0 } }, Neck = { { 0, 16, 0, 0 } }, Head = { { 0, 8, 0, 0 } }, Jaw = { { 0, -10, 0, 0 } } }, both, { { 0, 0.96, 4, 12 } }),
		faces = { { 0, "angry" } }, cues = { { 0.1, "flap" } },
	})
	-- flat as a thrown knife, two short beats and a glide
	s:clip("run", {
		length = 0.72, loop = true, fade = 0.08,
		waves = { { "Body", "y", 0.2, 0.36, 0.1 }, { "Body", "rz", 12, 1.44 }, { "Head", "rz", -8, 1.44 } },
		keys = Grim.wings({ Body = { { 0, -72, 0, 0 } }, Neck = { { 0, 44, 0, 0 } }, Head = { { 0, 20, 0, 0 } }, Jaw = { { 0, -22, 0, 0 } }, Hips = { { 0, 12, 0, 0 } } }, both,
			{ { 0, 1, 34, 10 }, { 0.12, 0.94, -34, 24, e = "in" }, { 0.24, 0.98, 30, 10, e = "out" }, { 0.36, 0.92, -30, 24, e = "in" }, { 0.5, 1.04, 8, 14, e = "out" }, { 0.72, 1, 34, 10 } }),
		faces = { { 0, "angry" } }, cues = { { 0.1, "flap" }, { 0.34, "flap" } },
	})
	-- Wing Rake: falls apart here, comes together in front of them, both wings across, and across again
	s:clip("attack", {
		length = 1.1, hit = 0.4, fade = 0.04,
		waves = { { "Body", "y", 0.08, 0.55 } },
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.11, 14, 0, 0, y = 0.7, z = 0.4, e = "out" }, out(0.12), still(0.29), { 0.3, 20, -46, 0, y = 0.5, e = "hold" }, { 0.4, -30, 34, 0, y = -0.5, z = -0.8, e = "in" }, { 0.46, -30, 44, 0, y = -0.5, z = -0.8 }, { 0.58, -32, -40, 0, y = -0.6, z = -1.0, e = "in" }, { 0.73, -20, -46, 0, y = -0.3, z = -0.7 }, out(0.74), still(0.89), { 0.9, 10, 0, 0, y = 0.6, z = 0.3, e = "hold" }, { 1.1, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.1, 16, 0, 0 }, { 0.3, 24, 30, 0, e = "hold" }, { 0.4, 14, -20, 0, e = "in" }, { 0.58, 14, 26, 0, e = "in" }, { 0.9, 0, 0, 0 }, { 1.1, 0, 0, 0 } },
			Jaw = { { 0, -4, 0, 0 }, { 0.3, -40, 0, 0, e = "hold" }, { 0.7, -34, 0, 0 }, { 0.9, -8, 0, 0 }, { 1.1, -4, 0, 0 } },
		}, both, { { 0, 0.92, 0, 8 }, { 0.1, 1, 44, 20, e = "out" }, { 0.3, 1.06, 40, 34, e = "hold" }, { 0.41, 0.72, -26, -52, e = "in" }, { 0.47, 0.8, 20, 10 }, { 0.58, 0.7, -30, -54, e = "in" }, { 0.73, 0.6, -20, -40 }, { 0.9, 1, 20, 10, e = "hold" }, { 1.1, 0.92, 0, 8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.12, "whoosh" }, { 0.4, "swing" }, { 0.58, "swing" } },
	})
	-- Blackout: turns over, shuts its wings like shutters. After that nobody sees where it strikes from
	s:clip("special", {
		length = 1.8, hit = 0.72, fade = 0.06,
		keys = Grim.wings({
			Body = {
				{ 0, 0, 0, 0 }, { 0.24, 0, 0, 180, y = 0.9, e = "back" }, { 0.61, 0, 0, 180, y = 0.7 }, out(0.62), still(0.71),
				{ 0.72, -34, 40, 0, y = -0.4, e = "hold" }, { 0.85, -20, 10, 0, y = 0.2, e = "out" }, out(0.86), still(0.95),
				{ 0.96, -34, -44, 20, y = 0.2, e = "hold" }, { 1.09, -20, -14, 0, y = 0.5, e = "out" }, out(1.1), still(1.19),
				{ 1.2, -46, 0, 0, y = 1.0, e = "hold" }, { 1.35, -30, 0, 0, y = -0.6, e = "in" }, out(1.36), still(1.49), { 1.5, 8, 0, 0, y = 0.5, e = "hold" }, { 1.8, 0, 0, 0 },
			},
			Neck = { { 0, 0, 0, 0 }, { 0.24, 24, 0, 0 }, { 0.6, 24, 0, 0 }, { 0.72, 16, 0, 0, e = "hold" }, { 1.36, 16, 0, 0 }, { 1.5, 14, 0, 0, e = "hold" }, { 1.8, 0, 0, 0 } },
			Jaw = { { 0, -4, 0, 0 }, { 0.5, -4, 0, 0 }, { 0.72, -46, 0, 0, e = "hold" }, { 1.36, -46, 0, 0 }, { 1.6, -40, 0, 0 }, { 1.8, -4, 0, 0 } },
		}, both, { { 0, 0.92, 0, 8 }, { 0.12, 1.06, 36, 16, e = "out" }, { 0.26, 0, 0, -28, e = "in" }, { 0.61, 0, 0, -28 }, { 0.72, 1.04, 30, 24, e = "hold" }, { 0.8, 0.7, -30, -50, e = "in" }, { 0.96, 1.04, 30, 24, e = "hold" }, { 1.04, 0.7, -30, -50, e = "in" }, { 1.2, 1.06, 44, 30, e = "hold" }, { 1.29, 0.7, -34, -54, e = "in" }, { 1.5, 1.08, 20, 6, e = "hold" }, { 1.8, 0.92, 0, 8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.26, "whoosh" }, { 0.72, "swing" }, { 0.96, "swing" }, { 1.2, "swing" } },
	})
	-- Nightfall: over them, bigger and bigger, wings all the way open. Then they shut, with everybody inside
	s:clip("ultimate", {
		length = 1.6, hit = 0.8, fade = 0.03,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, out(0.04), still(0.19), { 0.2, 24, 0, 0, y = 1.2, e = "hold" }, { 0.58, 30, 0, 0, y = 1.8, e = "out" }, { 0.8, -34, 0, 0, y = -1.0, z = -0.6, e = "in" }, { 0.9, -36, 0, 0, y = -1.1, z = -0.6 }, { 1.12, 14, 0, 0, y = 0.8, e = "out" }, { 1.29, 14, 0, 0, y = 0.8 }, out(1.3), still(1.45), { 1.46, 0, 0, 0, e = "hold" }, { 1.6, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.2, -20, 0, 0, e = "hold" }, { 0.58, -26, 0, 0 }, { 0.8, 26, 0, 0, e = "in" }, { 1.1, -16, 0, 0 }, { 1.46, 0, 0, 0, e = "hold" }, { 1.6, 0, 0, 0 } },
			Jaw = { { 0, -4, 0, 0 }, { 0.2, -20, 0, 0, e = "hold" }, { 0.56, -58, 0, 0 }, { 0.8, -10, 0, 0, e = "in" }, { 1.1, -56, 0, 0, e = "out" }, { 1.46, -4, 0, 0, e = "hold" }, { 1.6, -4, 0, 0 } },
		}, both, { { 0, 0.92, 0, 8 }, { 0.2, 0.7, 30, 10, e = "hold" }, { 0.56, 1.12, 34, 26, e = "out" }, { 0.66, 1.12, 38, 30 }, { 0.8, 0.5, -10, -70, e = "in" }, { 0.92, 0.46, -10, -72 }, { 1.12, 1.12, 24, 20, e = "out" }, { 1.3, 1.1, 20, 18 }, { 1.46, 0.92, 0, 8, e = "hold" }, { 1.6, 0.92, 0, 8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.2, "flap" }, { 0.56, "screech" }, { 0.8, "slam" } },
	})
	-- the scraps meet
	s:clip("appear", {
		length = 1.5, fade = 0,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0, y = AWAY }, still(0.41), { 0.42, 0, 0, 180, y = 1.0, e = "hold" }, { 0.7, 0, 0, 180, y = 0.8 }, { 0.96, 0, 0, 0, y = 0.5, e = "back" }, { 1.5, 0, 0, 0 } },
			Neck = { { 0, 20, 0, 0 }, { 0.7, 24, 0, 0 }, { 0.98, 16, 0, 0 }, { 1.5, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.84, 0, 0, 0 }, { 0.98, -54, 0, 0, e = "out" }, { 1.28, -44, 0, 0 }, { 1.42, -4, 0, 0, e = "in" }, { 1.5, -4, 0, 0 } },
		}, both, { { 0, 0, 0, -28 }, { 0.72, 0, 0, -28 }, { 0.96, 1.1, 24, 6, e = "back" }, { 1.5, 0.92, 0, 8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.42, "whoosh" }, { 0.96, "screech" } },
	})
	-- what was hit was only cloth. It has already moved
	s:clip("hurt", {
		length = 0.5, fade = 0.02,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.06, 18, 20, 0, y = 0.2, z = 0.7, e = "out" }, out(0.07), still(0.29), { 0.3, 6, -20, -16, y = 0.4, x = 0.9, z = 0.5, e = "hold" }, { 0.5, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.06, -20, 0, 0, e = "out" }, { 0.3, 10, 30, 0, e = "hold" }, { 0.5, 0, 0, 0 } },
			Jaw = { { 0, -4, 0, 0 }, { 0.06, -40, 0, 0, e = "out" }, { 0.5, -4, 0, 0 } },
		}, both, { { 0, 0.92, 0, 8 }, { 0.06, 0.7, 40, -20, e = "out" }, { 0.3, 0.6, 20, -10, e = "hold" }, { 0.5, 0.92, 0, 8 } }),
		faces = { { 0, "hurt" } },
	})
	-- it spins down like a leaf, and what lands on the floor is a heap of rags
	s:clip("fall", {
		length = 1.6, hold = true, fade = 0.05,
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.14, 16, 0, 0, y = 0.5, e = "out" }, { 0.9, 60, 300, 20, y = -3.5, e = "in" }, { 0.97, 66, 310, 20, y = -3.7 }, out(0.98), { 1.6, 0, 0, 0, y = AWAY } },
			Neck = { { 0, 0, 0, 0 }, { 0.14, -26, 0, 0, e = "out" }, { 0.9, 30, 0, 20 }, { 1.6, 30, 0, 20 } },
			Jaw = { { 0, -4, 0, 0 }, { 0.14, -50, 0, 0, e = "out" }, { 0.9, -10, 0, 0 }, { 1.6, -10, 0, 0 } },
		}, both, { { 0, 0.92, 0, 8 }, { 0.14, 1.05, 40, 10, e = "out" }, { 0.5, 0.6, 50, 0 }, { 0.9, 0.24, 30, -10 }, { 1.6, 0.2, 30, -10 } }),
		faces = { { 0, "hurt" }, { 0.8, "blink" } }, cues = { { 0.2, "flutter" }, { 0.96, "thud" } },
	})
	-- it has won: once around its own axis, gone, and back upside down, laughing
	s:clip("happy", {
		length = 2.6, loop = true,
		waves = { { "Body", "y", 0.14, 0.65 } },
		keys = Grim.wings({
			Body = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 20, y = -0.5, e = "out" }, { 0.8, 0, 0, -360, y = 1.2, e = "smooth" }, { 1.07, 0, 0, -360, y = 0.8 }, out(1.08), still(1.29), { 1.3, 0, 0, -180, y = 0.9, e = "hold" }, { 2.1, 0, 0, -180, y = 0.8 }, { 2.4, 0, 0, 0, y = 0.4, e = "back" }, { 2.6, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 1.3, 0, 0, 0, e = "hold" }, { 1.4, 14, 0, 0 }, { 1.5, -6, 0, 0 }, { 1.6, 14, 0, 0 }, { 1.7, -6, 0, 0 }, { 1.8, 14, 0, 0 }, { 1.9, -6, 0, 0 }, { 2.1, 0, 0, 0 }, { 2.6, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 1.3, 26, 0, 0, e = "hold" }, { 2.1, 26, 0, 0 }, { 2.4, 0, 0, 0 }, { 2.6, 0, 0, 0 } },
			Jaw = { { 0, -4, 0, 0 }, { 0.6, -40, 0, 0 }, { 1.0, -10, 0, 0 }, { 1.36, -44, 0, 0 }, { 2.0, -40, 0, 0 }, { 2.2, -4, 0, 0 }, { 2.6, -4, 0, 0 } },
		}, both, { { 0, 0.92, 0, 8 }, { 0.2, 0.6, 20, 0, e = "out" }, { 0.42, 0.24, 0, -14, e = "in" }, { 0.8, 1.1, 26, 10, e = "back" }, { 1.07, 1, 10, 8 }, { 1.3, 0.03, 0, -26, e = "hold" }, { 2.1, 0.03, 0, -26 }, { 2.38, 1.05, 24, 8, e = "back" }, { 2.6, 0.92, 0, 8 } }),
		faces = { { 0, "angry" } }, cues = { { 0.3, "flutter" }, { 1.08, "whoosh" }, { 1.36, "cackle" } },
	})

	-- ───── aura: scraps that come loose, and ink that runs out of its wings ─────
	-- one scrap of wing. x: 0 it has just come off, 1 it is gone
	local function scrap(d: any, at: Vector3, turn: number, size: number, alpha: number, i: number)
		d:box(CFrame.new(at) * CFrame.Angles(turn, turn * 0.7 + i, i * 1.3), Vector3.new(size, size * (1.3 + 0.6 * Ease.rand(i)), 0.05), if i % 3 == 0 then DUSK else NIGHT, alpha, "leather")
	end
	s:aura(function(d, t, c)
		local on = c.power
		local mid: Vector3 = c.root.Position + Vector3.new(0, 4.6, 0)
		local fall = c.clip("fall")
		-- it falls apart and comes together. The scraps stay where it was, also when it is somewhere else by now
		local here = true
		local was = c.was or {}
		c.was = was
		for name, list in GONE do
			local now = c.clip(name)
			if now then
				now = if name == "idle" then t % L elseif name == "happy" then t % 2.6 else now
				for k, w in list do
					local left, back, key = now - w[1], now - w[2], name .. k
					if left >= 0 and back < 0 then
						here = false
					end
					local n = if d.low then 7 else 18
					local low = if name == "fall" then -3.6 else 0
					if left < 0 or left >= 0.7 then
						was[key] = nil
					else
						was[key] = was[key] or Spot.keep(d, mid)
						local spot = Spot.draw(d, was[key])
						local x = left / 0.7
						for i = 1, n do
							local a, up = i * 2.4, Ease.rand(i * 1.7) - 0.35
							local far = (0.6 + 3.4 * Ease.rand(i * 3.3)) * Ease.outCubic(x)
							scrap(d, spot + Vector3.new(math.cos(a) * far, low + up * 2.6 * (1 - x) - 2 * x * x, math.sin(a) * far), left * 9 + i, 0.75 * (1 - x), on, i)
						end
					end
					if back < 0 and back > -0.3 then
						local x = 1 + back / 0.3
						for i = 1, n do
							local a, up = i * 2.4 + 3 * (1 - x), Ease.rand(i * 2.9) - 0.4
							local far = (1 + 3.6 * Ease.rand(i * 4.1)) * (1 - x * x)
							scrap(d, mid + Vector3.new(math.cos(a) * far, up * 3 * (1 - x), math.sin(a) * far), back * 9 + i, 0.3 + 0.5 * x, on, i + 40)
						end
					end
				end
			end
		end
		if not here or (fall and fall > 0.9) then
			return
		end
		-- a few always hang in the air around it
		for i = 1, if d.low then 2 else 6 do
			local own = t * 0.22 + i / 6
			local x, k = own % 1, i + math.floor(own) * 7
			local a = k * 2.4
			scrap(d, mid + Vector3.new(math.cos(a) * (2 + 2.6 * Ease.rand(k)), 1.6 - 4.6 * x, math.sin(a) * (1 + 1.4 * Ease.rand(k))), t * 1.4 + k, 0.4 * math.sin(x * math.pi), 0.9 * on, k)
		end
		-- ink runs off the tips of its wings
		for k, name in { "FinL1", "FinR1", "FinL3", "FinR3" } do
			if not (d.low and k > 2) then
				local f = FINGERS[if k < 3 then 1 else 3]
				local side = if k % 2 == 1 then -1 else 1
				local a = math.rad(f[1])
				local from: Vector3 = (c.bone(name) * CFrame.new(side * math.sin(a) * f[2] * 0.9, math.cos(a) * f[2] * 0.9, 0.1)).Position
				local back: Vector3 = c.root.LookVector * -1
				local sway = Vector3.new(math.sin(t * 1.9 + k), 0, math.cos(t * 1.6 + k * 2)) * 0.4
				d:lick(from, from + Vector3.new(0, -0.7, 0) + back * 0.3, from + Vector3.new(0, -1.3, 0) + back * 0.9 + sway, from + Vector3.new(0, -2.2, 0) + back * 1.6 + sway * 2, 0.6, 0.15, DRIP, DRIP_FADE, on, "dark")
			end
		end
		d:light(mid + c.root.LookVector * 1.4, MOON, 8, 0.45 * on)
	end)
	Tier(s, "uncommon", { wide = 2.2, tall = 5.4 })
end
