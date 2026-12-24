--!strict
-- Shardtail, rank C: it hatched behind the great window of the hall and broke it to get out. It has worn the pieces ever since.
-- Habit: it holds its sting up to the light and turns it, to see the colours move over the floor.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease, Legs = Kit.Ease, Kit.Legs

local ROSE, VIOLET, AMBER, PALE = Color3.fromHex("EE2C68"), Color3.fromHex("7746F0"), Color3.fromHex("E2902C"), Color3.fromHex("FFD3DF")

return function(s: Kit.Builder)
	s:palette({ shell = "3A3444", dark = "28232F", lead = "1D1922", rim = "5F5772", bone = "D6CBBE", old = "9A8D94", rose = "E0388A", violet = "7440E6", amber = "F09A2A", pale = "FFB8DA", hot = "FFE0F0", void = "0D0A0F" })
	s:grain({ shell = "basalt", dark = "basalt", lead = "steel", rim = "slate", bone = "limestone", old = "limestone" })
	s.info.side = 0.8
	local GLASS: any = { mat = "neon", shadow = false, line = false }
	local GLASS2: any = { mat = "neon", shadow = false, line = false, d = 2 }

	s:bone("Body", "Root", { 0, 2.1, 0.2 })
	s:bone("Chest", "Body", { 0, 0.06, -0.8 })
	s:bone("Head", "Chest", { 0, 0.0, -1.16 })
	s:bone("Hips", "Body", { 0, 0.02, 1.0 })

	-- ───── the body: black stone in lead, and the round window on its back ─────
	s:ball("Body", { 2.7, 1.15, 2.9 }, { 0, 0, 0 }, "shell")
	s:ball("Body", { 2.2, 0.8, 2.6 }, { 0, -0.34, 0.1 }, "dark")
	s:ball("Chest", { 2.3, 1.0, 1.7 }, { 0, -0.02, -0.1 }, "shell")
	local lean = CFrame.new(0, 0.62, 0.02) * CFrame.Angles(math.rad(-7), 0, 0)
	do
		local rx, ry, rz = lean:ToEulerAnglesYXZ()
		s:cyl("Body", 2.72, 0.2, { 0, 0.54, 0.03 }, "lead", { rot = { math.deg(rx), math.deg(ry), math.deg(rz) } })
		local face = lean.UpVector
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi + math.pi / 8
			local function on(r: number, up: number): { number }
				local p = lean * Vector3.new(math.sin(a) * r, up, -math.cos(a) * r)
				return { p.X, p.Y, p.Z }
			end
			Grim.blade(s, "Body", on(1.22, 0.04), on(0.3, 0.07), 0.8, 0.12, if i % 2 == 0 then "rose" else "violet", if i % 2 == 0 then GLASS else GLASS, { face.X, face.Y, face.Z })
		end
		s:cyl("Body", 0.62, 0.2, { 0, 0.72, 0 }, "lead", { rot = { -7, 0, 0 } })
		s:cyl("Body", 0.42, 0.26, { 0, 0.72, 0 }, "amber", { rot = { -7, 0, 0 }, mat = "neon", shadow = false, line = false })
	end
	s:mirror(function(side)
		-- broken plates along the flank
		Grim.blade(s, "Body", { side * 1.0, 0.36, -0.5 }, { side * 2.0, 0.02, -0.1 }, 1.0, 0.16, "rim", nil, { side * 0.4, 1, 0 })
		Grim.blade(s, "Body", { side * 1.0, 0.34, 0.5 }, { side * 1.96, 0.04, 1.1 }, 1.0, 0.16, "rim", nil, { side * 0.4, 1, 0 })
		Grim.blade(s, "Chest", { side * 0.6, 0.42, -0.1 }, { side * 1.6, 0.36, -1.0 }, 0.9, 0.16, "rim", nil, { side * 0.2, 1, 0 })
		Grim.blade(s, "Chest", { side * 0.62, 0.5, -0.24 }, { side * 1.34, 0.46, -0.86 }, 0.52, 0.16, "amber", GLASS2, { side * 0.2, 1, 0 })
	end)
	s:ball("Hips", { 1.9, 1.0, 1.7 }, { 0, 0.02, 0.1 }, "shell")
	Grim.blade(s, "Hips", { 0, 0.5, -0.4 }, { 0, 0.62, 0.9 }, 1.4, 0.16, "lead", nil, { 0, 1, 0 })
	Grim.blade(s, "Hips", { 0, 0.55, -0.34 }, { 0, 0.65, 0.66 }, 0.98, 0.16, "violet", GLASS, { 0, 1, 0 })

	-- ───── head: a bone mask, six eyes, jaws like scissors ─────
	s:ball("Head", { 1.24, 0.72, 1.0 }, { 0, 0.02, 0 }, "dark")
	s:ball("Head", { 1.16, 0.5, 0.9 }, { 0, 0.18, -0.12 }, "bone", { rot = { -16, 0, 0 } })
	Grim.blade(s, "Head", { 0, 0.34, 0.1 }, { 0, -0.12, -0.92 }, 0.62, 0.2, "bone", nil, { 0, 1, -0.4 })
	s:mirror(function(side)
		s:ball("Head", { 0.3, 0.26, 0.24 }, { side * 0.3, 0.16, -0.5 }, "void", { rot = { -10, side * -16, 0 } })
		s:ball("Head", { 0.18, 0.13, 0.14 }, { side * 0.32, 0.17, -0.6 }, "hot", GLASS)
		s:ball("Head", { 0.15, 0.13, 0.13 }, { side * 0.5, 0.26, -0.38 }, "rose", GLASS)
		s:ball("Head", { 0.12, 0.1, 0.12 }, { side * 0.58, 0.3, -0.12 }, "rose", GLASS2)
		Grim.thorn(s, "Head", { side * 0.34, 0.34, -0.1 }, { side * 0.92, 0.72, 0.5 }, 0.3, "bone", nil, 0.6)
		Grim.thorn(s, "Head", { side * 0.5, 0.2, 0.0 }, { side * 1.1, 0.3, 0.4 }, 0.24, "old", { d = 2 }, 0.6)
	end)
	s:mirror(function(side, L)
		s:bone("Jaw" .. L, "Head", { side * 0.26, -0.2, -0.42 })
		Grim.thorn(s, "Jaw" .. L, { 0, 0, 0 }, { side * 0.14, -0.3, -0.42 }, 0.24, "old")
		Grim.thorn(s, "Jaw" .. L, { side * 0.13, -0.24, -0.34 }, { side * -0.14, -0.7, -0.5 }, 0.16, "bone")
	end)

	-- ───── two claws: scythes of window glass in a lead frame ─────
	s:mirror(function(side, L)
		local arm, fore, claw, thumb = "Arm" .. L, "Fore" .. L, "Claw" .. L, "Thumb" .. L
		s:bone(arm, "Chest", { side * 0.92, 0.0, -0.62 })
		s:curve(arm, { { 0, 0, 0, 0.62 }, { side * 0.7, 0.42, -0.16, 0.56 }, { side * 1.2, 0.5, -0.5, 0.5 } }, 2, "shell", { long = 1.5 })
		s:bone(fore, arm, { side * 1.2, 0.5, -0.5 })
		s:ball(fore, { 0.6, 0.6, 0.6 }, { 0, 0, 0 }, "violet", GLASS)
		s:curve(fore, { { 0, 0, 0, 0.5 }, { side * 0.04, -0.06, -0.8, 0.66 }, { side * -0.14, -0.14, -1.5, 0.5 } }, 2, "shell", { long = 1.5 })
		Grim.thorn(s, fore, { side * 0.2, 0.1, -0.4 }, { side * 0.62, 0.62, 0.3 }, 0.22, "rim", { d = 2 }, 0.6)
		s:bone(claw, fore, { side * -0.14, -0.14, -1.5 })
		s:ball(claw, { 0.96, 0.7, 1.1 }, { 0, 0, -0.3 }, "shell")
		s:ball(claw, { 1.0, 0.16, 1.12 }, { 0, 0.02, -0.3 }, "rose", GLASS2)
		-- the long blade
		Grim.blade(s, claw, { side * 0.24, 0.08, -0.5 }, { side * -0.36, -0.1, -2.9 }, 0.92, 0.18, "lead", nil, { side * 0.3, 1, 0 })
		Grim.blade(s, claw, { side * 0.2, 0.08, -0.66 }, { side * -0.24, -0.06, -2.46 }, 0.56, 0.24, "rose", GLASS, { side * 0.3, 1, 0 })
		Grim.thorn(s, claw, { side * 0.36, 0.1, -0.9 }, { side * 0.74, 0.3, -1.7 }, 0.2, "bone", { d = 2 }, 0.6)
		s:bone(thumb, claw, { side * -0.36, 0, -0.56 })
		Grim.blade(s, thumb, { 0, 0, 0 }, { side * -0.5, -0.04, -1.7 }, 0.56, 0.18, "lead", nil, { side * 0.3, 1, 0 })
		Grim.blade(s, thumb, { side * -0.04, 0, -0.14 }, { side * -0.4, -0.02, -1.36 }, 0.3, 0.24, "amber", GLASS2, { side * 0.3, 1, 0 })
		s:socket("Claw" .. L, claw, { side * -0.3, -0.05, -2.2 })
	end)

	-- ───── the tail: seven beads of light in black rings, and the biggest splinter of all ─────
	local steps = { { 0, 0.62, 0.9 }, { 0, 1.02, 0.6 }, { 0, 1.2, 0.05 }, { 0, 1.02, -0.6 }, { 0, 0.62, -1.0 }, { 0, 0.02, -1.1 } }
	local parent, at = "Hips", { 0, 0.24, 0.8 }
	for i, step in steps do
		local name = `Tail{i}`
		s:bone(name, parent, at)
		local fat = 1.02 - 0.085 * i
		s:curve(name, { { 0, 0, 0, fat }, { 0, step[2] :: number, step[3] :: number, fat * 0.8 } }, 1, "shell", { long = 1.05 })
		s:ball(name, { fat * 0.94, fat * 0.94, fat * 0.94 }, { 0, 0, 0 }, if i % 3 == 1 then "violet" elseif i % 3 == 2 then "rose" else "amber", GLASS)
		-- a splinter on the outside of the bow
		local out = Vector3.new(0, step[3] :: number, -(step[2] :: number)).Unit * -1
		local mid = Vector3.new(0, (step[2] :: number) * 0.5, (step[3] :: number) * 0.5)
		local tip = mid + out * (0.98 - 0.05 * i) + Vector3.new(0, step[2] :: number, step[3] :: number) * 0.4
		Grim.blade(s, name, { 0, mid.Y + out.Y * 0.2, mid.Z + out.Z * 0.2 }, { 0, tip.Y, tip.Z }, 0.62, 0.15, if i % 2 == 0 then "rim" else "lead", nil, { 1, 0, 0 })
		parent, at = name, step
	end
	s:bone("Sting", parent, at)
	s:ball("Sting", { 0.86, 0.9, 1.0 }, { 0, -0.02, -0.1 }, "shell")
	s:ball("Sting", { 0.92, 0.3, 1.04 }, { 0, 0.02, -0.1 }, "rose", GLASS)
	Grim.blade(s, "Sting", { 0, 0.16, -0.3 }, { 0, -2.0, -1.9 }, 1.1, 0.2, "lead", nil, { 1, 0, 0 })
	Grim.blade(s, "Sting", { 0, 0.02, -0.42 }, { 0, -1.8, -1.72 }, 0.72, 0.28, "rose", GLASS, { 1, 0, 0 })
	Grim.blade(s, "Sting", { 0, -0.14, -0.54 }, { 0, -1.7, -1.62 }, 0.26, 0.34, "hot", GLASS, { 1, 0, 0 })
	s:mirror(function(side)
		Grim.thorn(s, "Sting", { side * 0.26, 0.0, -0.3 }, { side * 0.6, -0.72, -1.1 }, 0.26, "rim", nil, 0.5)
	end)

	-- ───── six legs like broken compasses ─────
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		for i = 1, 3 do
			local name = `Leg{L}{i}`
			local z = ({ -0.82, 0.1, 0.95 })[i]
			local reach = ({ -0.85, 0.12, 1.0 })[i]
			local long = if i == 2 then 1.5 else 1.34
			s:bone(name, "Body", { side * 0.96, -0.12, z })
			Grim.thorn(s, name, { side * long * 1.08, 1.02, reach * 0.56 }, { side * -0.1, -0.1, 0 }, 0.4, "shell")
			s:bone(name .. "b", name, { side * long, 0.96, reach * 0.52 })
			Grim.thorn(s, name .. "b", { side * -0.06, 0.2, 0 }, { side * 0.86, -2.92, reach * 0.72 }, 0.34, "dark")
			Grim.blade(s, name .. "b", { side * -0.02, 0.0, 0 }, { side * 0.5, 0.86, reach * 0.1 }, 0.4, 0.14, if i == 2 then "amber" else "rose", if i == 2 then GLASS2 else GLASS2, { 0, 0, 1 })
			Grim.thorn(s, name .. "b", { side * 0.3, -1.1, reach * 0.26 }, { side * 0.8, -0.8, reach * 0.3 }, 0.17, "rim", { d = 3 })
			legs[name] = { low = name .. "b", foot = { side * 0.86, -2.92, reach * 0.72 } }
		end
	end)

	s:socket("Mouth", "Head", { 0, -0.2, -0.8 })
	s:socket("Sting", "Sting", { 0, -1.9, -1.8 })
	s:socket("Crown", "Tail4", { 0, 1.2, 0 })
	s:trail("Sting", { 0, 0, -0.4 }, { 0, -2.0, -1.9 }, "rose")

	-- ───── how it moves ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	local function sway(waves: { any }, much: number, period: number): { any }
		for i = 1, 6 do
			table.insert(waves, { `Tail{i}`, "rz", much * (0.5 + 0.1 * i), period, -0.09 * i })
			table.insert(waves, { `Tail{i}`, "rx", much * 0.4, period * 0.5, -0.07 * i })
		end
		return waves
	end
	local function snap(waves: { any }, much: number, period: number): { any }
		table.insert(waves, { "JawL", "ry", much, period })
		table.insert(waves, { "JawR", "ry", -much, period })
		return waves
	end
	-- the whole tail bends: rx for each joint, times a share
	local function bend(list: { any }, share: { number }?): { [string]: { any } }
		local out = {}
		for i = 1, 6 do
			local k = if share then share[i] else 1
			out[`Tail{i}`] = {}
			for _, row in list do
				table.insert(out[`Tail{i}`], { row[1], (row[2] :: number) * k, (row[3] or 0) * (0.4 + 0.12 * i), (row[4] or 0) * k, e = row.e })
			end
		end
		return out
	end
	local function with(keys: { [string]: any }, more: { [string]: any }): { [string]: any }
		for name, list in more do
			keys[name] = keys[name] or list
		end
		return keys
	end
	local UPARM = -8

	local L0 = 5.8
	clip("idle", {
		length = L0, loop = true,
		waves = snap(sway({ { "Body", "y", 0.06, 2.9 }, { "Hips", "rx", 2, 2.9, 0.1 }, { "ArmL", "rx", 3, 2.9, 0.2 }, { "ArmR", "rx", 3, 2.9, 0.4 } }, 3, 5.8), 10, 0.58),
		keys = with({
			Body = { { 0, 0, 0, 0 }, { 1.6, 0, 3, 1.5, x = 0.12 }, { 2.9, 0, 0, 0 }, { 3.3, -3, -2, 0, y = -0.12 }, { 4.5, -3, -2, 0, y = -0.12 }, { L0, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.8, 0, 22, 0, e = "back" }, { 1.9, 0, 22, 0 }, { 2.2, 0, -20, 0, e = "back" }, { 3.0, 0, -18, 0 }, { 3.3, 16, 0, 0, e = "back" }, { 4.5, 14, 0, 0 }, { L0, 0, 0, 0 } },
			-- turns its sting in the light
			Sting = { { 0, 0, 0, 0 }, { 3.1, 0, 0, 0 }, { 3.5, 16, 46, 0, e = "back" }, { 4.1, 16, -40, 0, e = "smooth" }, { 4.6, 6, 0, 0, e = "back" }, { L0, 0, 0, 0 } },
			ThumbL = { { 0, 0, 14, 0 }, { 0.9, 0, 14, 0 }, { 0.98, 0, -8, 0, e = "in" }, { 1.1, 0, 14, 0 }, { 1.18, 0, -8, 0, e = "in" }, { 1.4, 0, 14, 0 }, { L0, 0, 14, 0 } },
			ThumbR = { { 0, 0, -14, 0 }, { 4.7, 0, -20, 0 }, { 4.78, 0, 8, 0, e = "in" }, { 5.0, 0, -14, 0 }, { L0, 0, -14, 0 } },
			ArmL = { { 0, UPARM, 0, 0 } }, ArmR = { { 0, UPARM, 0, 0 } },
		}, bend({ { 0, 0 }, { 3.0, 0 }, { 3.5, -6, e = "back" }, { 4.5, -5 }, { L0, 0 } })),
		faces = { { 0, "angry" } }, cues = { { 0.98, "snip" }, { 1.18, "snip" }, { 3.5, "chime" }, { 4.78, "snip" } },
	})
	local W = 0.46
	local function step(phase: number): { any }
		return Legs.pace(W, phase, 1.3, 0.6, 0.55)
	end
	clip("walk", {
		length = W, loop = true,
		waves = sway({ { "Body", "y", 0.05, W / 2 }, { "Body", "rz", 1.6, W }, { "Body", "ry", 2, W }, { "ArmL", "ry", 5, W }, { "ArmR", "ry", 5, W }, { "Head", "ry", -2, W } }, 3, W * 2),
		keys = with({ Body = { { 0, 2, 0, 0, y = -0.1 } }, ArmL = { { 0, UPARM - 8, 0, 0 } }, ArmR = { { 0, UPARM - 8, 0, 0 } } }, bend({ { 0, 5 } })),
		faces = { { 0, "angry" } }, cues = { { 0.02, "step" }, { 0.14, "step" }, { 0.26, "step" } },
	}, { LegL1 = step(0), LegR2 = step(0.08), LegL3 = step(0.02), LegR1 = step(0.5), LegL2 = step(0.58), LegR3 = step(0.52) })

	-- Glass Sting: everything pulls back under the tail, then the tail is already where you were
	clip("attack", {
		length = 1.1, hit = 0.5, fade = 0.05,
		keys = with({
			Body = { { 0, 0, 0, 0 }, { 0.3, -7, 0, 0, y = -0.35, z = 0.55, e = "out" }, { 0.4, -7, 0, 0, y = -0.38, z = 0.6 }, { 0.5, 11, 0, 0, y = 0.12, z = -0.9, e = "in" }, { 0.7, 9, 0, 0, y = 0.05, z = -0.8 }, { 1.1, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.34, 10, 0, 0 }, { 0.5, -14, 0, 0, e = "in" }, { 1.1, 0, 0, 0 } },
			Sting = { { 0, 0, 0, 0 }, { 0.34, 30, 0, 0, e = "out" }, { 0.5, -34, 0, 0, e = "in" }, { 0.72, -28, 0, 0 }, { 1.1, 0, 0, 0 } },
			ArmL = { { 0, UPARM, 0, 0 }, { 0.32, 12, 34, 0, e = "out" }, { 0.5, -18, -14, 0, e = "in" }, { 0.76, -16, -10, 0 }, { 1.1, UPARM, 0, 0 } },
			ArmR = { { 0, UPARM, 0, 0 }, { 0.32, 12, -34, 0, e = "out" }, { 0.5, -18, 14, 0, e = "in" }, { 0.76, -16, 10, 0 }, { 1.1, UPARM, 0, 0 } },
			ThumbL = { { 0, 0, 14, 0 }, { 0.36, 0, 34, 0 }, { 0.52, 0, -8, 0, e = "in" }, { 1.1, 0, 14, 0 } }, ThumbR = { { 0, 0, -14, 0 }, { 0.36, 0, -34, 0 }, { 0.52, 0, 8, 0, e = "in" }, { 1.1, 0, -14, 0 } },
		}, bend({ { 0, 0 }, { 0.32, 13, e = "out" }, { 0.41, 15 }, { 0.5, -21, e = "in" }, { 0.68, -17 }, { 0.8, -2, e = "back" }, { 1.1, 0 } }, { 1.2, 1.1, 1, 0.9, 0.7, 0.5 })),
		faces = { { 0, "angry" } }, cues = { { 0.3, "chime" }, { 0.5, "sting" } },
	})
	-- Shard Storm: three lashes, left, right, and over the top. Every splinter on it lets go
	clip("special", {
		length = 1.9, hit = 0.8, fade = 0.06,
		waves = {},
		keys = with({
			Body = {
				{ 0, 0, 0, 0 }, { 0.5, -8, 0, 0, y = -0.4, z = 0.3, e = "out" }, { 0.7, -6, -16, -5, y = -0.3 }, { 0.8, 2, 18, 6, y = 0.1, e = "in" }, { 0.96, 0, 22, 7 }, { 1.06, 2, -18, -6, y = 0.1, e = "in" },
				{ 1.2, -9, -10, -3, y = -0.35, z = 0.3 }, { 1.32, 13, 0, 0, y = 0.25, z = -0.6, e = "in" }, { 1.5, 10, 0, 0, z = -0.5 }, { 1.9, 0, 0, 0 },
			},
			Sting = { { 0, 0, 0, 0 }, { 0.6, 26, 0, 0 }, { 0.8, -20, 30, 0, e = "in" }, { 1.06, -20, -30, 0, e = "in" }, { 1.2, 34, 0, 0 }, { 1.32, -40, 0, 0, e = "in" }, { 1.9, 0, 0, 0 } },
			ArmL = { { 0, UPARM, 0, 0 }, { 0.5, 24, 22, 0, e = "out" }, { 1.2, 24, 24, 0 }, { 1.32, -20, 0, 0, e = "in" }, { 1.9, UPARM, 0, 0 } }, ArmR = { { 0, UPARM, 0, 0 }, { 0.5, 24, -22, 0, e = "out" }, { 1.2, 24, -24, 0 }, { 1.32, -20, 0, 0, e = "in" }, { 1.9, UPARM, 0, 0 } },
		}, bend({ { 0, 0 }, { 0.5, 9, 0, 0, e = "out" }, { 0.7, 9, 0, -13 }, { 0.8, -9, 0, 15, e = "in" }, { 0.96, -4, 0, 17 }, { 1.06, -9, 0, -15, e = "in" }, { 1.2, 14, 0, 0, e = "out" }, { 1.32, -20, 0, 0, e = "in" }, { 1.5, -16, 0, 0 }, { 1.66, 0, 0, 0, e = "back" }, { 1.9, 0, 0, 0 } })),
		faces = { { 0, "angry" } }, cues = { { 0.3, "chime" }, { 0.8, "shards" }, { 1.06, "shards" }, { 1.32, "shards" } },
	})
	-- The Last Window: it rears up, both claws open, and holds the light. Then one blow straight up
	clip("ultimate", {
		length = 2.8, hit = 1.6, fade = 0.05,
		waves = { { "ArmL", "rz", 1.2, 0.09 }, { "ArmR", "rz", 1.2, 0.1 } },
		keys = with({
			Body = { { 0, 0, 0, 0, y = -0.5 }, { 0.5, 24, 0, 0, y = 0.75, z = 0.5, e = "out" }, { 1.2, 27, 0, 0, y = 0.8, z = 0.55 }, { 1.42, 14, 0, 0, y = -0.1, z = 0.4, e = "smooth" }, { 1.6, 38, 0, 0, y = 1.35, z = 0.7, e = "in" }, { 1.8, 34, 0, 0, y = 1.2, z = 0.7 }, { 2.3, 10, 0, 0, y = 0.2 }, { 2.8, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.5, 20, 0, 0, e = "out" }, { 1.42, 6, 0, 0 }, { 1.6, 26, 0, 0, e = "in" }, { 2.8, 0, 0, 0 } },
			Sting = { { 0, 0, 0, 0 }, { 0.6, 40, 0, 0, e = "out" }, { 1.3, 46, 0, 0 }, { 1.44, 10, 0, 0 }, { 1.6, 46, 0, 0, e = "in" }, { 2.0, 40, 0, 0 }, { 2.8, 0, 0, 0 } },
			ArmL = { { 0, UPARM, 0, 0 }, { 0.5, 46, 30, 0, e = "back" }, { 1.3, 50, 34, 0 }, { 1.44, 26, 10, 0 }, { 1.6, 66, 40, 0, e = "in" }, { 2.1, 58, 34, 0 }, { 2.8, UPARM, 0, 0 } },
			ArmR = { { 0, UPARM, 0, 0 }, { 0.5, 46, -30, 0, e = "back" }, { 1.3, 50, -34, 0 }, { 1.44, 26, -10, 0 }, { 1.6, 66, -40, 0, e = "in" }, { 2.1, 58, -34, 0 }, { 2.8, UPARM, 0, 0 } },
			ThumbL = { { 0, 0, 14, 0 }, { 0.5, 0, 36, 0 }, { 1.6, 0, 40, 0 }, { 2.8, 0, 14, 0 } }, ThumbR = { { 0, 0, -14, 0 }, { 0.5, 0, -36, 0 }, { 1.6, 0, -40, 0 }, { 2.8, 0, -14, 0 } },
		}, bend({ { 0, -8 }, { 0.55, 4, e = "out" }, { 1.3, 6 }, { 1.44, -16, e = "smooth" }, { 1.6, 9, e = "in" }, { 1.9, 7 }, { 2.4, 0 }, { 2.8, 0 } }, { 0.6, 0.8, 1.1, 1.3, 1.3, 1.2 })),
		faces = { { 0, "angry" } }, cues = { { 0.1, "chime" }, { 1.6, "shards" } },
	}, { LegL1 = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.55, 0.5, 2.1, -0.7, free = 1, e = "out" }, { 1.9, 0.5, 2.3, -0.6, free = 1 }, { 2.2, 0, 0, 0, free = 0, e = "in" } }, LegR1 = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.58, -0.5, 1.9, -0.6, free = 1, e = "out" }, { 1.9, -0.5, 2.1, -0.5, free = 1 }, { 2.24, 0, 0, 0, free = 0, e = "in" } } })

	-- a sting comes out of the floor, looks around, and pulls the rest up after it
	do
		local tuck = { { 0, 0, 1.8, 0, free = 1 }, { 0.75, 0, 1.8, 0, free = 1 }, { 1.05, 0, 0, 0, free = 0, e = "in" } }
		clip("appear", {
			length = 1.8, fade = 0,
			keys = with({
				Body = { { 0, 0, 0, 0, y = -6.6 }, { 0.25, 0, 0, 0, y = -4.4, e = "out" }, { 0.7, 0, 0, 0, y = -4.3 }, { 1.05, 10, 0, 0, y = 0.7, e = "out" }, { 1.2, -4, 0, 0, y = -0.3, e = "in" }, { 1.8, 0, 0, 0 } },
				Sting = { { 0, 60, 0, 0 }, { 0.25, 50, 0, 0 }, { 0.4, 40, 50, 0, e = "back" }, { 0.56, 40, -50, 0, e = "back" }, { 0.75, 40, 0, 0 }, { 1.1, 0, 0, 0 }, { 1.8, 0, 0, 0 } },
				ArmL = { { 0, 30, 0, 0 }, { 0.8, 30, 0, 0 }, { 1.05, 40, 26, 0 }, { 1.3, -16, 0, 0, e = "back" }, { 1.8, UPARM, 0, 0 } }, ArmR = { { 0, 30, 0, 0 }, { 0.8, 30, 0, 0 }, { 1.05, 40, -26, 0 }, { 1.3, -16, 0, 0, e = "back" }, { 1.8, UPARM, 0, 0 } },
			}, bend({ { 0, 12 }, { 0.8, 12 }, { 1.2, -8, e = "back" }, { 1.5, 4 }, { 1.8, 0 } })),
			faces = { { 0, "angry" } }, cues = { { 0.1, "shards" }, { 0.9, "shards" }, { 1.2, "land" } },
		}, { LegL1 = tuck, LegL2 = tuck, LegL3 = tuck, LegR1 = tuck, LegR2 = tuck, LegR3 = tuck })
	end
	clip("hurt", {
		length = 0.46, fade = 0.04,
		keys = with({ Body = { { 0, 0, 0, 0 }, { 0.08, 9, 14, 7, y = -0.3, z = 0.5, e = "out" }, { 0.46, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.08, 14, 20, 0, e = "out" }, { 0.46, 0, 0, 0 } } }, bend({ { 0, 0 }, { 0.09, 12, 0, 9, e = "out" }, { 0.46, 0 } })),
		faces = { { 0, "hurt" } },
	})
	-- the legs fold in one after the other, the tail goes slack, and the sting breaks the floor in front of it
	do
		local function give(at: number, x: number): { any }
			return { { 0, 0, 0, 0 }, { at, 0, 0, 0 }, { at + 0.3, x, 1.0, 0, free = 1, e = "in" }, { 1.6, x * 1.3, 1.2, 0, free = 1 } }
		end
		clip("fall", {
			length = 1.6, hold = true, fade = 0.06,
			keys = with({
				Body = { { 0, 0, 0, 0 }, { 0.12, 8, 0, 0, y = 0.2, e = "out" }, { 0.45, -5, 0, 9, y = -0.7, e = "in" }, { 0.7, 2, 0, -5, y = -0.9 }, { 0.95, 0, 0, 7, y = -1.45, e = "in" }, { 1.6, 0, 0, 7, y = -1.5 } },
				Head = { { 0, 0, 0, 0 }, { 0.95, -16, 0, 0 }, { 1.6, -18, 10, 0 } },
				ArmL = { { 0, UPARM, 0, 0 }, { 0.3, 30, 20, 0, e = "out" }, { 1.0, -20, 24, 0, e = "in" }, { 1.6, -20, 24, 0 } }, ArmR = { { 0, UPARM, 0, 0 }, { 0.3, 30, -20, 0, e = "out" }, { 1.05, -18, -34, 0, e = "in" }, { 1.6, -18, -34, 0 } },
				Sting = { { 0, 0, 0, 0 }, { 0.4, 34, 0, 0 }, { 1.12, -14, 20, 0, e = "in" }, { 1.6, -14, 20, 0 } },
			}, bend({ { 0, 0 }, { 0.3, 13, e = "out" }, { 0.75, 8, 0, 4 }, { 1.12, -23, 0, 8, e = "in" }, { 1.2, -20, 0, 8 }, { 1.32, -22, 0, 8 }, { 1.6, -22, 0, 8 } })),
			faces = { { 0, "hurt" }, { 1.1, "blink" } }, cues = { { 0.45, "thud" }, { 1.12, "shards" } },
		}, { LegL1 = give(0.2, -0.7), LegR1 = give(0.34, 0.7), LegL2 = give(0.5, -0.8), LegR2 = give(0.42, 0.8), LegL3 = give(0.62, -0.7), LegR3 = give(0.74, 0.7) })
	end
	-- claws up, scissors open and shut: that is as close to a song as it gets
	clip("happy", {
		length = 1.8, loop = true,
		waves = snap(sway({ { "Body", "y", 0.12, 0.45 }, { "Body", "rz", 3, 0.9 } }, 6, 0.9), 14, 0.3),
		keys = with({
			Body = { { 0, 9, 0, 0, y = 0.2 } }, ArmL = { { 0, 30, 16, 0 }, { 0.45, 40, 20, 0 }, { 0.9, 30, 16, 0 }, { 1.35, 40, 20, 0 }, { 1.8, 30, 16, 0 } }, ArmR = { { 0, 40, -20, 0 }, { 0.45, 30, -16, 0 }, { 0.9, 40, -20, 0 }, { 1.35, 30, -16, 0 }, { 1.8, 40, -20, 0 } },
			ThumbL = { { 0, 0, 30, 0 }, { 0.36, 0, 30, 0 }, { 0.45, 0, -8, 0, e = "in" }, { 0.9, 0, 30, 0 }, { 1.26, 0, 30, 0 }, { 1.35, 0, -8, 0, e = "in" }, { 1.8, 0, 30, 0 } },
			ThumbR = { { 0, 0, 8, 0, e = "in" }, { 0.45, 0, -30, 0 }, { 0.81, 0, -30, 0 }, { 0.9, 0, 8, 0, e = "in" }, { 1.35, 0, -30, 0 }, { 1.71, 0, -30, 0 }, { 1.8, 0, 8, 0, e = "in" } },
		}, bend({ { 0, 4 } })),
		faces = { { 0, "angry" } }, cues = { { 0.45, "snip" }, { 0.9, "snip" }, { 1.35, "snip" }, { 1.8, "snip" } },
	})

	-- ───── aura: the light of a window that is no longer there lies on the floor and turns ─────
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local power = c.power * (1 - (if low then Ease.at(low, 0.8, 1.5) else 0))
		if power < 0.03 then
			return
		end
		local rage = math.max(Grim.when(c, "special", 0.2, 0.7, 1.3, 1.8), Grim.when(c, "ultimate", 0.1, 0.6, 2.1, 2.7), Grim.when(c, "attack", 0.1, 0.4, 0.7, 1.0))
		local floor = c.root * CFrame.new(0, 0.07, 0.2)
		local n = if d.low then 4 else 8
		for i = 1, n do
			local a = i / n * 2 * math.pi + t * 0.16
			local r = 2.7 + 0.5 * rage + 0.16 * math.sin(t * 0.9 + i)
			local color = if i % 3 == 0 then AMBER elseif i % 2 == 0 then VIOLET else ROSE
			d:box(floor * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(1.1, 0.04, 1.1), color, (0.34 + 0.12 * math.sin(t * 1.7 + i * 2) + 0.4 * rage) * power)
		end
		-- splinters that hang around the sting
		local tip = c.socket("Sting").Position
		for i = 1, if d.low then 3 else 7 do
			local a = i * 0.9 + t * (0.8 + 2.4 * rage)
			local r = 0.7 + 0.34 * math.sin(i * 2.3 + t) + 0.7 * rage
			local at = CFrame.new(tip + Vector3.new(math.cos(a) * r, 0.5 + 0.7 * math.sin(i * 1.9 + t * 0.7), math.sin(a) * r)) * CFrame.Angles(t + i, i * 2 + t * 1.3, i)
			d:box(at, Vector3.new(0.05, 0.34, 0.16), if i % 3 == 0 then AMBER elseif i % 2 == 0 then VIOLET else PALE, 0.95 * power)
		end
		d:light(tip, ROSE, 9 + 8 * rage, (0.8 + 0.2 * math.sin(t * 2.3) + 1.6 * rage) * power)
		d:light(floor.Position + Vector3.new(0, 0.8, 0), VIOLET, 9, 0.6 * power)
	end)
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now < 1.4 then
			d:emit("dust", c.root * CFrame.new(0, 0.3, 0), Vector3.new(3, 0.2, 3), 0.7, if now > 0.8 then 1.8 * (1 - Ease.at(now, 1, 1.4)) else 0.5)
		end
	end)
end
