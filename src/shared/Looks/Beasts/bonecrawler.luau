--!strict
-- Bone Crawler, uncommon: it was buried under a castle wall. One night it got up, and the wall came along. Bones below, stones
-- on its back with the battlements still on them, and the last stone of the tower at the end of its tail.
-- Habit: it closes itself under its wall, waits until nothing moves, and looks out again on the left and on the right.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Stick = require(script.Parent.Shared.Stick)
local Tier = require(script.Parent.Shared.Tier)
local Ease, Legs = Kit.Ease, Kit.Legs

local hex = Color3.fromHex
local GREEN, STONE, STONE_DARK = hex("8FD97C"), hex("8A9088"), hex("5E655F")
local FLAME, FLAME_FADE = { hex("4E9A48"), hex("8FD97C"), hex("DCFFC8") }, { 1, 0.9, 0.5, 0 }
local GLOW: any = { mat = "neon", shadow = false, line = false }

return function(s: Kit.Builder)
	s:palette({ bone = "A99B80", old = "83765F", dark = "4E473C", stone = "555B60", block = "3E444A", moss = "5C6E34", glow = "7CCB69", hot = "D2F7BE", void = "14160F" })
	s:grain({ bone = "limestone", old = "limestone", dark = "basalt", stone = "granite", block = "granite" })
	s.info.side = 0.66

	s:bone("Body", "Root", { 0, 2.2, 0.1 })
	s:bone("Chest", "Body", { 0, 0.1, -1.1 })
	s:bone("Hips", "Body", { 0, 0, 1.15 })
	s:bone("Neck", "Chest", { 0, 0.2, -0.75 })
	s:bone("Head", "Neck", { 0, 0.05, -0.95 })
	s:bone("Jaw", "Head", { 0, -0.46, 0.05 })

	-- ───── ribs, and what they keep ─────
	local function rib(bone: string, side: number, z: number, wide: number, deep: number, d: number?)
		Stick(s, bone, { side * 0.1, 0.24, z }, { side * wide, 0.02, z + 0.08 }, 0.2, "bone", { d = d })
		Stick(s, bone, { side * wide, 0.06, z + 0.08 }, { side * (wide + 0.04), -deep * 0.62, z - 0.02 }, 0.19, "bone", { d = d })
		Grim.thorn(s, bone, { side * (wide + 0.03), -deep * 0.56, z - 0.02 }, { side * wide * 0.36, -deep, z - 0.24 }, 0.2, "old", { d = d })
	end
	s:mirror(function(side)
		for i = 0, 2 do
			rib("Chest", side, -0.42 + 0.42 * i, 0.92 + 0.06 * i, 1.2, if i == 1 then 2 else 1)
		end
		rib("Body", side, -0.12, 1.02, 1.12, 1)
		rib("Body", side, 0.34, 0.92, 0.98, 2)
	end)
	Stick(s, "Body", { 0, 0.2, -1.8 }, { 0, 0.2, 1.7 }, 0.34, "old")
	s:soft("Chest", { 0.6, 0.62, 0.8 }, { 0, -0.5, 0.2 }, "block", 0.16)
	s:box("Chest", { 0.64, 0.09, 0.5 }, { 0, -0.44, 0.2 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 0, 0, 24 } })
	s:box("Chest", { 0.09, 0.66, 0.4 }, { 0.06, -0.5, 0.2 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 0, 0, 12 }, d = 2 })
	s:soft("Hips", { 1.2, 0.5, 0.7 }, { 0, 0.02, 0.05 }, "old", 0.16)

	-- ───── the wall on its back: courses of stones, each course half a stone further than the last ─────
	local SECTIONS: { { any } } = { { "Chest", -0.62, 2 }, { "Body", -0.68, 2 }, { "Hips", -0.42, 2 } }
	local count = 0
	for _, part in SECTIONS do
		s:soft(part[1], { 2.1, 0.66, 1.42 }, { 0, 0.42, part[2] + 0.36 }, "dark", 0.3)
		for k = 0, part[3] - 1 do
			count += 1
			local z = part[2] + 0.72 * k
			local arc = if count % 2 == 1 then { -64, -21, 21, 64 } else { -43, 0, 43 }
			for i, a in arc do
				local r = math.rad(a)
				local tone = if (i * 3 + count * 2) % 5 < 2 then "block" else "stone"
				local small = 1 - 0.05 * ((i + count) % 3)
				s:box(part[1], { 0.94 * small, 0.5, 0.67 }, { math.sin(r) * 1.3, 0.12 + math.cos(r) * (0.86 + 0.04 * ((i * count) % 3)), z }, tone, { rot = { 2 * ((i + count) % 3 - 1), 3 * (i % 2), -a }, d = if count % 2 == 1 or i ~= 2 then 1 else 2 })
			end
			-- battlements on every second course. One has lost its head
			if count % 2 == 1 then
				local broken = count == 3
				for _, side in { -1, 1 } do
					s:box(part[1], { 0.46, if broken and side == 1 then 0.26 else 0.56, 0.5 }, { side * 0.44, if broken and side == 1 then 1.26 else 1.4, z }, "stone", { rot = { 0, 0, side * (if broken then -14 else -20) } })
				end
			else
				s:box(part[1], { 0.6, 0.1, 0.5 }, { if count == 4 then -0.3 else 0.34, 1.2, z + 0.06 }, "moss", { rot = { 0, 8, if count == 4 then 12 else -14 }, line = false, d = 2 })
			end
		end
	end

	-- ───── neck and skull: half of its weight ─────
	for i = 0, 1 do
		s:box("Neck", { 0.46, 0.42, 0.34 }, { 0, 0.05, -0.12 - 0.46 * i }, "old")
		Grim.blade(s, "Neck", { 0, 0.2, -0.1 - 0.46 * i }, { 0, 0.74, 0.12 - 0.46 * i }, 0.26, 0.12, "bone", { d = 2 }, { 1, 0, 0 })
	end
	s:soft("Head", { 1.56, 0.98, 1.24 }, { 0, 0.24, -0.16 }, "bone", 0.28)
	s:soft("Head", { 0.98, 0.62, 1.04 }, { 0, 0.02, -1.08 }, "bone", 0.18)
	s:wedge("Head", { 0.42, 0.34, 0.92 }, { 0, 0.44, -1.06 }, "old")
	s:box("Head", { 0.18, 0.34, 0.1 }, { 0.12, 0.12, -1.59 }, "void", { rot = { 0, 0, 16 } })
	s:box("Head", { 0.18, 0.34, 0.1 }, { -0.12, 0.12, -1.59 }, "void", { rot = { 0, 0, -16 } })
	s:box("Head", { 0.8, 0.26, 1.2 }, { 0, -0.36, -0.94 }, "void")
	s:box("Head", { 1.02, 0.66, 0.08 }, { 0, 0.02, -0.6 }, "dark", { d = 2 })
	s:mirror(function(side)
		s:box("Head", { 0.44, 0.46, 0.3 }, { side * 0.56, 0.22, -0.72 }, "void", { rot = { 0, side * -34, side * 10 } })
		s:box("Head", { 0.17, 0.2, 0.08 }, { side * 0.6, 0.2, -0.89 }, "hot", { mat = "neon", shadow = false, line = false, rot = { 0, side * -34, side * 24 } })
		Grim.blade(s, "Head", { side * 0.22, 0.44, -1.02 }, { side * 0.98, 0.62, -0.5 }, 0.22, 0.2, "bone", { d = 2 }, { side * 0.3, 0.6, -1 })
		Stick(s, "Head", { side * 0.46, -0.16, -1.2 }, { side * 0.84, -0.12, -0.1 }, 0.2, "old", { d = 2 })
		for i, z in { -1.5, -1.18, -0.86 } do
			Grim.thorn(s, "Head", { side * (0.24 + 0.07 * i), -0.2, z }, { side * (0.24 + 0.07 * i), -0.56 + 0.05 * i, z + 0.02 }, 0.18, "bone", { d = if i % 2 == 1 then 1 else 2 })
		end
	end)
	-- horns: far out, then up and forward
	s:mirror(function(side)
		local way = { { 0.56, 0.46, 0.06 }, { 1.2, 0.56, 0.14 }, { 1.8, 0.82, -0.04 }, { 2.14, 1.34, -0.36 }, { 2.16, 1.98, -0.78 } }
		for i = 1, 4 do
			if side == -1 or i < 3 then
				local a, b = way[i], way[i + 1]
				Stick(s, "Head", { side * a[1], a[2], a[3] }, { side * b[1], b[2], b[3] }, 0.7 - 0.13 * i, if i == 4 then "dark" elseif i % 2 == 1 then "old" else "bone")
			end
		end
		if side == 1 then -- the right one broke off long ago
			Stick(s, "Head", { 1.76, 0.8, -0.03 }, { 1.86, 0.86, -0.06 }, 0.36, "glow", GLOW)
			Grim.thorn(s, "Head", { 1.7, 0.86, 0.0 }, { 2.06, 1.16, -0.1 }, 0.24, "bone")
		end
		Stick(s, "Head", { side * 0.98, 0.52, 0.12 }, { side * 1.1, 0.54, 0.13 }, 0.66, "dark", { d = 2 })
	end)
	-- the crack: from the brow over the whole head
	for i, p in { { { 0.12, 0.62, -0.78 }, { 0.3, 0.74, -0.5 } }, { { 0.3, 0.74, -0.5 }, { 0.1, 0.76, -0.2 } }, { { 0.1, 0.76, -0.2 }, { 0.34, 0.74, 0.12 } }, { { 0.3, 0.74, -0.5 }, { 0.62, 0.6, -0.36 } } } do
		Stick(s, "Head", p[1], p[2], 0.1, "glow", { mat = "neon", shadow = false, line = false, d = if i % 2 == 0 then 2 else 1 })
	end
	s:box("Jaw", { 0.84, 0.24, 0.5 }, { 0, -0.18, -1.36 }, "bone")
	Grim.blade(s, "Jaw", { 0, -0.2, -1.4 }, { 0, -0.62, -1.6 }, 0.4, 0.2, "old", nil, { 0, 0, -1 })
	s:mirror(function(side)
		Stick(s, "Jaw", { side * 0.36, -0.18, -1.3 }, { side * 0.66, 0.02, 0 }, 0.24, "bone")
		for i, z in { -1.52, -1.2 } do
			Grim.thorn(s, "Jaw", { side * (0.22 + 0.14 * i), -0.1, z }, { side * (0.24 + 0.14 * i), 0.24, z - 0.04 }, 0.17, "bone", { d = 2 })
		end
	end)

	-- ───── legs: the knees stand higher than the back of anything it hides from ─────
	local legs: { [string]: { low: string, foot: { number } } } = {}
	local function limb(name: string, from: string, at: { number }, knee: { number }, foot: { number }, side: number)
		local low = name .. "b"
		s:bone(name, from, at)
		Stick(s, name, { 0, 0, 0 }, knee, 0.3, "bone")
		s:soft(name, { 0.5, 0.5, 0.5 }, knee, "old", 0.12)
		s:bone(low, name, knee)
		Stick(s, low, { 0, 0, 0 }, { foot[1], foot[2] + 0.3, foot[3] }, 0.26, "bone")
		s:soft(low, { 0.42, 0.34, 0.46 }, { foot[1], foot[2] + 0.24, foot[3] }, "old", 0.1, { d = 2 })
		for i = -1, 1 do
			Grim.thorn(s, low, { foot[1] + i * 0.14, foot[2] + 0.18, foot[3] - 0.14 }, { foot[1] + i * 0.3, foot[2] + 0.04, foot[3] - 0.62 }, 0.2, "bone", { d = if i == 0 then 1 else 2 })
		end
		if side ~= 0 then
			s:box(name, { 0.62, 0.42, 0.66 }, { knee[1] * 0.72, knee[2] * 0.72 + 0.3, knee[3] * 0.72 }, if side == 1 then "block" else "stone", { rot = { 6, 8 * side, -24 * side } })
		end
		legs[name] = { low = low, foot = foot }
	end
	s:mirror(function(side, L)
		limb("LegF" .. L, "Chest", { side * 0.76, -0.05, -0.2 }, { side * 1.02, 0.44, 0.1 }, { side * 0.26, -2.69, -0.34 }, side)
		limb("LegB" .. L, "Hips", { side * 0.64, -0.05, 0.15 }, { side * 0.96, 0.52, -0.1 }, { side * 0.28, -2.67, 0.36 }, 0)
	end)

	-- ───── tail: it carries the last stone of the tower ─────
	s:chain("Tail", "Hips", 6, { 0, 0.12, 0.42 }, { 0, 0, 0.46 })
	for i = 1, 6 do
		s:box(`Tail{i}`, { 0.46 - 0.04 * i, 0.4 - 0.03 * i, 0.34 }, { 0, 0, 0.22 }, if i % 2 == 0 then "old" else "bone")
		if i % 2 == 1 then
			Grim.blade(s, `Tail{i}`, { 0, 0.12, 0.14 }, { 0, 0.54 - 0.05 * i, 0.42 }, 0.24, 0.12, "bone", { d = 2 }, { 1, 0, 0 })
		end
	end
	s:box("Tail6", { 0.98, 0.82, 0.86 }, { 0, 0, 0.78 }, "stone", { rot = { 0, 0, 14 } })
	s:box("Tail6", { 0.5, 0.1, 0.5 }, { -0.1, 0.42, 0.78 }, "moss", { rot = { 0, 0, 14 }, line = false, d = 2 })
	s:mirror(function(side)
		Grim.thorn(s, "Tail6", { side * 0.4, 0.06, 0.8 }, { side * 0.98, 0.24, 0.94 }, 0.32, "bone")
	end)
	Grim.thorn(s, "Tail6", { 0, 0.02, 1.1 }, { 0, 0.02, 1.7 }, 0.32, "bone")

	s:socket("Mouth", "Head", { 0, -0.2, -1.6 })
	s:socket("ClawL", "LegFLb", { -0.26, -2.5, -0.6 })
	s:socket("ClawR", "LegFRb", { 0.26, -2.5, -0.6 })
	s:socket("Tail", "Tail6", { 0, 0, 1 })
	s:socket("Crown", "Head", { 0, 1.2, 0 })

	-- ───── animation: slow until it is not ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	-- list: { t, up, side } for every piece of the tail
	local function tail(keys: { [string]: any }, list: { any }): { [string]: any }
		for i = 1, 6 do
			local out = {}
			for _, k in list do
				table.insert(out, { k[1], -k[2] * (if i < 3 then 1.4 else 0.8), k[3] or 0, 0, e = k.e })
			end
			keys[`Tail{i}`] = out
		end
		return keys
	end
	local function drag(waves: { any }, much: number, period: number): { any }
		for i = 1, 6 do
			table.insert(waves, { `Tail{i}`, "ry", much, period, -0.09 * i })
		end
		return waves
	end
	local L = 6.4
	clip("idle", {
		length = L, loop = true,
		waves = drag({ { "Body", "y", 0.05, 1.6 }, { "Neck", "rx", 2, 1.6, 0.1 }, { "Jaw", "rx", 3, 1.6, 0.3 } }, 6, 3.2),
		keys = tail({
			Body = { { 0, 0, 0, 0 }, { 2.6, 0, 0, 0 }, { 2.78, -2, 0, 0, y = -1.42, e = "in" }, { 2.9, -2, 0, 0, y = -1.34 }, { 4.3, -2, 0, 0, y = -1.38 }, { 5.2, 0, 0, 0, y = 0.08 }, { 5.5, 0, 0, 0 }, { L, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.6, 4, 16, 0 }, { 1.4, 4, 18, 0 }, { 1.9, 4, -12, 0 }, { 2.5, 4, -12, 0 }, { 2.74, -16, 0, 0, y = -0.1, z = 0.7, e = "in" }, { 3.8, -16, 0, 0, y = -0.1, z = 0.7 }, { 4.05, -6, 0, 0, z = 0.1 }, { 4.35, -4, 26, 0, e = "out" }, { 4.65, -4, 26, 0 }, { 4.85, -4, -26, 0, e = "out" }, { 5.2, -2, -26, 0 }, { 5.6, 4, 0, 0 }, { L, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.6, 0, 6, 8 }, { 1.4, 0, 6, 8 }, { 1.9, 0, -6, -6 }, { 2.5, 0, -6, -6 }, { 2.74, 10, 0, 0 }, { 3.8, 10, 0, 0 }, { 4.35, 8, 10, 10 }, { 4.65, 8, 10, 10 }, { 4.85, 8, -10, -10 }, { 5.2, 6, -10, -10 }, { 5.6, 0, 0, 0 }, { L, 0, 0, 0 } },
		}, { { 0, -6 }, { 2.6, -6 }, { 2.78, 2, e = "in" }, { 4.4, 2 }, { 5.2, -6 }, { L, -6 } }),
		faces = { { 0, "calm" }, { 2.74, "blink" }, { 3.9, "calm" } },
	})
	-- a lizard's walk: the back swings against the legs
	local function crawl(length: number, reach: number, lift: number): any
		return {
			LegFL = Legs.pace(length, 0, reach, lift, 0.62), LegBR = Legs.pace(length, 0.06, reach, lift, 0.62),
			LegFR = Legs.pace(length, 0.5, reach, lift, 0.62), LegBL = Legs.pace(length, 0.56, reach, lift, 0.62),
		}
	end
	clip("walk", {
		length = 1.1, loop = true,
		waves = drag({ { "Body", "ry", 5, 1.1 }, { "Body", "y", 0.06, 0.55 }, { "Chest", "ry", -8, 1.1, 0.08 }, { "Hips", "ry", 9, 1.1 }, { "Neck", "ry", 7, 1.1, 0.1 }, { "Head", "rx", 4, 0.55 } }, 9, 1.1),
		keys = tail({ Neck = { { 0, 0, 0, 0 }, { 1.1, 0, 0, 0 } } }, { { 0, -5 }, { 1.1, -5 } }),
	}, crawl(1.1, 0.7, 0.5))
	clip("run", {
		length = 0.56, loop = true,
		waves = drag({ { "Body", "ry", 8, 0.56 }, { "Body", "y", 0.12, 0.28 }, { "Body", "rz", 4, 0.56 }, { "Chest", "ry", -12, 0.56, 0.08 }, { "Hips", "ry", 13, 0.56 }, { "Neck", "ry", 10, 0.56, 0.1 }, { "Jaw", "rx", 8, 0.28 } }, 13, 0.56),
		keys = tail({
			Body = { { 0, -4, 0, 0, y = -0.3 }, { 0.56, -4, 0, 0, y = -0.3 } }, Neck = { { 0, -8, 0, 0 }, { 0.56, -8, 0, 0 } }, Head = { { 0, 10, 0, 0 }, { 0.56, 10, 0, 0 } }, Jaw = { { 0, -12, 0, 0 }, { 0.56, -12, 0, 0 } },
		}, { { 0, 8 }, { 0.56, 8 } }),
		cues = { { 0.02, "step" }, { 0.3, "bones" } },
	}, crawl(0.56, 1.25, 0.7))
	-- head down, the whole weight behind it, and then both horns upward
	clip("attack", {
		length = 1.15, hit = 0.42, fade = 0.06,
		keys = tail({
			Body = { { 0, 0, 0, 0 }, { 0.28, -7, 0, 0, y = -0.5, z = 0.95, e = "out" }, { 0.42, 3, 0, 0, y = -0.3, z = -1.0, e = "snap" }, { 0.5, 3, 0, 0, y = -0.3, z = -0.9 }, { 0.62, 15, 0, 0, y = 0.4, z = -0.8, e = "snap" }, { 0.8, 11, 0, 0, y = 0.3, z = -0.7 }, { 1.15, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.28, -26, 0, 0, z = 0.4, e = "out" }, { 0.42, -14, 0, 0, z = -0.3, e = "snap" }, { 0.5, -20, 0, 0 }, { 0.62, 42, 0, 0, e = "snap" }, { 0.82, 34, 0, 0 }, { 1.15, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.28, -26, 0, 0, e = "out" }, { 0.42, -34, 0, 0, e = "snap" }, { 0.5, -34, 0, 0 }, { 0.62, 26, 0, 14, e = "snap" }, { 0.82, 20, 0, 10 }, { 1.15, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.28, -10, 0, 0 }, { 0.42, 0, 0, 0 }, { 0.62, -40, 0, 0, e = "snap" }, { 0.86, -20, 0, 0 }, { 1.15, 0, 0, 0 } },
		}, { { 0, -6 }, { 0.28, 12 }, { 0.42, -4, e = "snap" }, { 0.62, -12 }, { 0.8, -8 }, { 1.15, -6 } }),
		faces = { { 0, "strain" }, { 0.42, "attack" }, { 1.0, "calm" } }, cues = { { 0.1, "scrape" }, { 0.42, "ram" }, { 0.62, "bones" } },
	})
	-- up on its hind legs, and down with everything. The ribs that come out of the floor are not its own
	clip("special", {
		length = 1.7, hit = 0.8, fade = 0.08,
		keys = tail({
			Body = { { 0, 0, 0, 0 }, { 0.2, -4, 0, 0, y = -0.5 }, { 0.56, 44, 0, 0, y = 1.3, z = 0.9, e = "out" }, { 0.68, 46, 0, 0, y = 1.4, z = 0.9 }, { 0.8, -8, 0, 0, y = -0.6, z = -0.2, e = "in" }, { 0.96, -4, 0, 0, y = -0.4 }, { 1.3, 0, 0, 0, y = -0.2 }, { 1.7, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.56, -20, 0, 0 }, { 0.68, -10, 0, 0 }, { 0.8, -6, 0, 0, e = "in" }, { 1.0, 30, 0, 0, e = "out" }, { 1.3, 24, 0, 0 }, { 1.7, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.56, -10, 0, 0 }, { 0.8, -12, 0, 0 }, { 1.0, 16, 0, 0, e = "out" }, { 1.3, 14, 0, 0 }, { 1.7, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.56, -40, 0, 0 }, { 0.8, -4, 0, 0, e = "in" }, { 1.0, -42, 0, 0 }, { 1.3, -36, 0, 0 }, { 1.7, 0, 0, 0 } },
		}, { { 0, -6 }, { 0.56, -20 }, { 0.8, 26, e = "in" }, { 1.0, 0 }, { 1.7, -6 } }),
		faces = { { 0, "strain" }, { 0.8, "attack" }, { 1.5, "calm" } }, cues = { { 0.36, "roar" }, { 0.8, "stomp" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.22, 0, 0, 0 }, { 0.4, 0, 0.6, -0.4, free = 1 }, { 0.7, 0, 0.6, -0.6, free = 1 }, { 0.8, 0, 0, -0.3 }, { 1.4, 0, 0, -0.3 }, { 1.7, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.22, 0, 0, 0 }, { 0.4, 0, 0.6, -0.4, free = 1 }, { 0.7, 0, 0.6, -0.6, free = 1 }, { 0.8, 0, 0, -0.3 }, { 1.4, 0, 0, -0.3 }, { 1.7, 0, 0, 0 } },
	})
	-- it lets itself fall into the ground, and comes out of it below them
	local AWAY = -7
	clip("ultimate", {
		length = 1.76, hit = 0.88, fade = 0.06,
		keys = tail({
			Body = { { 0, 0, 0, 0 }, { 0.14, 10, 0, 0, y = 0.4, e = "out" }, { 0.3, -30, 0, 0, y = AWAY, e = "in" }, { 0.46, 62, 0, 0, y = AWAY, e = "hold" }, { 0.74, 54, 0, 0, y = 1.0, e = "out" }, { 0.81, 50, 0, 0, y = 1.2 }, { 0.88, -6, 0, 0, y = -0.7, e = "in" }, { 1.14, -3, 0, 0, y = -0.5 }, { 1.34, -10, 0, 0, y = AWAY, e = "in" }, { 1.41, 20, 0, 0, y = AWAY }, { 1.64, 0, 0, 0, y = 0.3, e = "out" }, { 1.76, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.14, 24, 0, 0 }, { 0.3, -30, 0, 0 }, { 0.74, 10, 0, 0 }, { 0.88, -14, 0, 0, e = "in" }, { 1, 22, 0, 0, e = "out" }, { 1.23, 14, 0, 0 }, { 1.76, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.74, 24, 0, 0 }, { 0.88, -20, 0, 0, e = "in" }, { 1, 14, 0, 0, e = "out" }, { 1.76, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.44, -30, 0, 0 }, { 0.74, -52, 0, 0 }, { 0.88, 2, 0, 0, e = "in" }, { 1, -30, 0, 0 }, { 1.76, 0, 0, 0 } },
		}, { { 0, -6 }, { 0.74, -14 }, { 0.88, 34, e = "in" }, { 1.14, 4 }, { 1.76, -6 } }),
		faces = { { 0, "strain" }, { 0.7, "attack" }, { 1.41, "calm" } }, cues = { { 0.26, "crumble" }, { 0.49, "roar" } },
	}, (function(): any
		local out = {}
		for name in legs do
			local fore = name:sub(4, 4) == "F"
			out[name] = { { 0, 0, 0, 0 }, { 0.11, 0, 0, 0 }, { 0.18, 0, 0, 0, free = 1 }, { 0.83, 0, if fore then 0.6 else 0, 0, free = 1 }, { 0.88, 0, 0, if fore then -0.3 else 0 }, { 1.14, 0, 0, if fore then -0.3 else 0 }, { 1.2, 0, 0, 0, free = 1 }, { 1.58, 0, 0, 0, free = 1 }, { 1.65, 0, 0, 0 }, { 1.76, 0, 0, 0 } }
		end
		return out
	end)())
	local function hang(from: number, to: number, long: number): any
		local out = {}
		for name in legs do
			out[name] = { { 0, 0, 0, 0, free = 1 }, { from, 0, 0, 0, free = 1 }, { to, 0, 0, 0 }, { long, 0, 0, 0 } }
		end
		return out
	end
	clip("appear", {
		length = 1.7, fade = 0,
		waves = { { "Body", "rz", 3, 0.2 }, { "Head", "rz", 6, 0.17 } },
		keys = tail({
			Body = { { 0, 34, 0, 0, y = AWAY }, { 0.3, 34, 0, 0, y = -4.4, e = "out" }, { 0.5, 30, 0, 0, y = -4.6 }, { 0.8, 40, 0, 0, y = 0.3, e = "out" }, { 0.96, 0, 0, 0, y = -0.8, e = "in" }, { 1.3, 0, 0, 0, y = 0.06 }, { 1.7, 0, 0, 0 } },
			Neck = { { 0, 20, 0, 0 }, { 0.8, -10, 0, 0 }, { 0.96, -20, 0, 0 }, { 1.2, 26, 0, 0, e = "out" }, { 1.7, 4, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.9, -8, 0, 0 }, { 1.2, -44, 0, 0, e = "out" }, { 1.5, -30, 0, 0 }, { 1.7, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.96, 20 }, { 1.2, -8 }, { 1.7, -6 } }),
		cues = { { 0.1, "wake" }, { 0.5, "crumble" }, { 0.96, "stomp" }, { 1.16, "roar" } },
	}, hang(0.88, 0.96, 1.7))
	-- a hit: it is a wall before the pain gets through
	clip("hurt", {
		length = 0.72, fade = 0.02,
		keys = tail({
			Body = { { 0, 0, 0, 0 }, { 0.07, 4, 0, 5, y = -1.44, z = 0.3, e = "out" }, { 0.16, -2, 0, -4, y = -1.38, z = 0.24 }, { 0.4, -2, 0, 0, y = -1.42, z = 0.2 }, { 0.62, 0, 0, 0, y = 0.08 }, { 0.72, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.07, -16, 0, 0, y = -0.1, z = 0.7, e = "out" }, { 0.4, -16, 0, 0, y = -0.1, z = 0.7 }, { 0.56, 14, 0, 0, z = -0.1, e = "out" }, { 0.72, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.07, 10, 0, 6 }, { 0.4, 10, 0, 0 }, { 0.72, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.56, -34, 0, 0 }, { 0.72, 0, 0, 0 } },
		}, { { 0, -6 }, { 0.07, 22, e = "out" }, { 0.4, 18 }, { 0.72, -6 } }),
		faces = { { 0, "blink" }, { 0.44, "strain" } }, cues = { { 0.03, "skull" }, { 0.5, "growl" } },
	})
	-- the legs give way one after the other, and then it is only an old wall
	clip("fall", {
		length = 1.7, hold = true, fade = 0.05,
		keys = tail({
			Body = { { 0, 0, 0, 0 }, { 0.14, 12, 0, 0, y = 0.4, z = 0.3, e = "out" }, { 0.5, -8, 0, 10, y = -0.8, z = 0.2 }, { 0.8, -4, 0, 6, y = -1.0, z = 0.2 }, { 1.05, -2, 0, -3, y = -1.66, z = 0.2, e = "in" }, { 1.14, -2, 0, -2, y = -1.56 , z = 0.2 }, { 1.24, -2, 0, -3, y = -1.68, z = 0.2 }, { 1.7, -2, 0, -3, y = -1.7, z = 0.2 } },
			Neck = { { 0, 4, 0, 0 }, { 0.14, 36, 0, 0, e = "out" }, { 0.7, 30, 14, 0 }, { 1.2, -8, 24, 0, e = "in" }, { 1.7, -8, 24, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.14, 20, 0, 0, e = "out" }, { 0.7, 10, 0, 14 }, { 1.2, 0, 20, 34, e = "in" }, { 1.28, 4, 20, 30 }, { 1.36, 0, 20, 34 }, { 1.7, 0, 20, 34 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.14, -46, 0, 0 }, { 0.8, -20, 0, 0 }, { 1.2, -34, 0, 0 }, { 1.7, -34, 0, 0 } },
		}, { { 0, -6 }, { 0.14, -16 }, { 0.8, -8 }, { 1.1, 14, e = "in" }, { 1.7, 14 } }),
		faces = { { 0, "hurt" }, { 1.1, "blink" } }, cues = { { 0.1, "cry" }, { 0.9, "bones" }, { 1.04, "crumble" } },
	}, { LegFL = { { 0, 0, 0, 0 }, { 0.5, -0.5, 0, 0.1 }, { 1.05, -0.9, 0, 0.2 }, { 1.7, -0.9, 0, 0.2 } }, LegBR = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 1.05, 0.8, 0, 0.4 }, { 1.7, 0.8, 0, 0.4 } } })
	-- it has won: three beats with the tower on its tail, one with everything it has
	clip("happy", {
		length = 2.0, loop = true,
		keys = tail({
			Body = { { 0, 0, 0, 0 }, { 0.2, -6, 0, 4, y = -0.2 }, { 0.36, 2, 0, 0, y = 0.12, e = "in" }, { 0.56, -6, 0, -4, y = -0.2 }, { 0.72, 2, 0, 0, y = 0.12, e = "in" }, { 1.16, 36, 0, 0, y = 1.0, z = 0.7, e = "out" }, { 1.3, 38, 0, 0, y = 1.1, z = 0.7 }, { 1.44, -6, 0, 0, y = -0.6, e = "in" }, { 1.7, 0, 0, 0, y = 0.05 }, { 2.0, 0, 0, 0 } },
			Neck = { { 0, 4, 0, 0 }, { 0.2, 20, 14, 0 }, { 0.36, -4, 14, 0, e = "in" }, { 0.56, 20, -14, 0 }, { 0.72, -4, -14, 0, e = "in" }, { 1.16, 14, 0, 0 }, { 1.44, -10, 0, 0, e = "in" }, { 1.62, 34, 0, 0, e = "out" }, { 1.84, 30, 0, 0 }, { 2.0, 4, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.36, 0, 0, 12 }, { 0.72, 0, 0, -12 }, { 1.44, 0, 0, 0 }, { 1.62, 16, 0, 0 }, { 2.0, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.2, -24, 0, 0 }, { 0.36, 0, 0, 0 }, { 0.56, -24, 0, 0 }, { 0.72, 0, 0, 0 }, { 1.44, -4, 0, 0 }, { 1.62, -46, 0, 0, e = "out" }, { 1.84, -40, 0, 0 }, { 2.0, 0, 0, 0 } },
		}, { { 0, -6 }, { 0.2, 34, e = "out" }, { 0.36, -9, e = "in" }, { 0.56, 34, e = "out" }, { 0.72, -9, e = "in" }, { 1.16, -16 }, { 1.44, 30, e = "in" }, { 1.7, 4 }, { 2.0, -6 } }),
		faces = { { 0, "happy" } }, cues = { { 0.36, "thud" }, { 0.72, "thud" }, { 1.44, "stomp" }, { 1.56, "roar" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 0.96, 0, 0.5, -0.4, free = 1 }, { 1.34, 0, 0.5, -0.5, free = 1 }, { 1.44, 0, 0, 0 }, { 2.0, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 0.96, 0, 0.5, -0.4, free = 1 }, { 1.34, 0, 0.5, -0.5, free = 1 }, { 1.44, 0, 0, 0 }, { 2.0, 0, 0, 0 } },
	})

	-- ───── the light in it, and what falls off the wall ─────
	local BREAK: { [string]: { number } } = { ultimate = { 0.28, 0.54, 0.88, 1.52 }, appear = { 0.16, 0.7, 0.96 }, special = { 0.8 }, happy = { 1.44 }, hurt = { 0.05 }, fall = { 1.05 } }
	s:aura(function(d, t, c)
		local fall = c.clip("fall")
		local on = c.power * (1 - (if fall then Ease.at(fall, 0.7, 1.4) else 0))
		local beat = 0.75 + 0.25 * math.sin(t * 3.4)
		local up = Vector3.new(0, 1, 0)
		-- a small cold fire in each eye, longer when it moves
		local fast = if c.clip("run") or c.clip("attack") or c.clip("ultimate") then 1 else 0
		for side = -1, 1, 2 do
			local eye: Vector3 = (c.bone("Head") * CFrame.new(side * 0.64, 0.24, -0.92)).Position
			local back = -c.root.LookVector * (0.5 + 1.4 * fast) + up * (0.75 - 0.4 * fast) + c.root.RightVector * side * 0.3
			local sway = up * math.sin(t * 5 + side) * 0.12
			d:lick(eye, eye + back * 0.35, eye + back * 0.7 + sway, eye + back * 1.2 + sway * 2, 0.26, 0.08, FLAME, FLAME_FADE, 0.95 * on, "soft")
		end
		d:light(c.bone("Chest") * CFrame.new(0, -0.5, 0.2), GREEN, 7, 1.1 * beat * on)
		-- stone breaks wherever it comes through the floor or lets itself fall
		local floor = c.root.Position
		for name, list in BREAK do
			local now = c.clip(name)
			if now then
				now = if name == "happy" then t % 2.0 else now
				for k, at in list do
					local h = now - at
					if h >= 0 and h < 0.8 then
						for i = 1, if d.low then 4 else 9 do
							local a = i * 2.4 + k
							local far = 1.6 + (3 + 2.4 * Ease.rand(i)) * h
							local high = 0.2 + (7 + 4 * Ease.rand(i * 1.7)) * h - 13 * h * h
							local size = (0.34 + 0.4 * Ease.rand(i * 2.9)) * (1 - Ease.at(h, 0.5, 0.8))
							d:box(CFrame.new(floor + Vector3.new(math.cos(a) * far, math.max(0.1, high), math.sin(a) * far)) * CFrame.Angles(i + h * 7, i * 2, h * 5), Vector3.one * size, if i % 2 == 0 then STONE else STONE_DARK, 1, "granite")
						end
						d:emit("dust", CFrame.new(floor + up * 0.4), Vector3.new(3, 0.5, 3), 0.8, 2 * (1 - h / 0.8))
					end
				end
			end
		end
		if not d.low then
			-- gravel out of the joints
			for i = 1, 2 do
				local own = t * 0.9 + i * 0.5
				local x = own % 1
				local at: Vector3 = (c.bone("Body") * CFrame.new((if i == 1 then 1.5 else -1.5), 0.2, 1.2 * math.sin(math.floor(own) * 2.3 + i))).Position
				d:box(CFrame.new(at.X, math.max(floor.Y + 0.05, at.Y - 9 * x * x), at.Z) * CFrame.Angles(own * 5, own * 3, 0), Vector3.one * 0.16 * (1 - Ease.at(x, 0.8, 1)), STONE_DARK, on, "granite")
			end
		end
	end)
	Tier(s, "uncommon", { wide = 2.7, tall = 4 })
end
