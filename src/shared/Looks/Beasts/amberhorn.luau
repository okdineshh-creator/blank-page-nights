--!strict
-- Amberhorn: a heavy beetle whose shell is clear amber, with a live seed glowing inside it.
-- Habit: it scrapes the ground with one foot and waits for something to grow.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Aura, Ease, Legs = Kit.Aura, Kit.Ease, Kit.Legs

local GLOW, LEAF, MOSS, PALE = Color3.fromHex("E8FF8A"), Color3.fromHex("A9D848"), Color3.fromHex("5F9130"), Color3.fromHex("FFE09A")

-- turn that points a cone or a long oval along a direction
local function aim(x: number, y: number, z: number): { number }
	return { math.deg(math.acos(y / math.sqrt(x * x + y * y + z * z))), math.deg(math.atan2(x, z)), 0 }
end

return function(s: Kit.Builder)
	s:palette({
		amber = "F59A22", amberDeep = "A84C18", amberPale = "FFE09A", bark = "38241F", barkMid = "6B4632",
		moss = "6F9C32", leaf = "B4DE55", glow = "E8FF8A", seed = "FFFFD8", eye = "E8902A",
	})
	s.info.side = 0.5 -- at the player's side it is shown this much smaller

	s:bone("Body", "Root", { 0, 1.6, 0.6 })
	s:bone("Chest", "Body", { 0, 0.42, -1.3 })
	s:bone("Head", "Chest", { 0, -0.1, -1.0 })

	-- belly, and the seed that lives in the shell
	s:ball("Body", { 3.7, 1.5, 4.5 }, { 0, -0.08, 0.75 }, "barkMid")
	s:ball("Body", { 4.42, 0.6, 5.1 }, { 0, 0.2, 0.78 }, "amberDeep")
	s:bone("Seed", "Body", { 0, 1.32, 0.75 })
	s:ball("Seed", { 1.0, 1.45, 1.0 }, { 0, 0, 0 }, "seed", { mat = "neon", rot = { -14, 0, 0 } })
	s:ball("Seed", { 1.6, 2.0, 1.7 }, { 0, -0.08, 0 }, "glow", { mat = "neon", a = 0.45, rot = { -14, 0, 0 } })
	s:curve("Seed", { { 0, 0.5, -0.1, 0.16 }, { 0.05, 0.8, -0.22, 0.13 }, { 0.24, 0.94, -0.3, 0.1 } }, 2, "seed", { mat = "neon", d = 3 })

	-- the clear shell, split down the middle like wing cases
	local size, tilt = { 2.95, 2.8, 4.75 }, 8
	s:mirror(function(side, L)
		local at, rot = { side * 0.52, -0.72, 1.7 }, { 4, side * 4, side * -tilt }
		s:bone("Case" .. L, "Body", { side * 0.1, 1.5, -0.95 })
		s:ball("Case" .. L, size, at, "amber", { mat = "glass", a = 0.66, rot = rot })
		s:patch("Case" .. L, size, at, rot, { side * 0.5, 0.8, -0.35 }, { 0.36, 1.5 }, "amberPale", { a = 0.8, d = 2, shadow = false })
		s:patch("Case" .. L, size, at, rot, { side * 0.6, 0.55, -0.66 }, { 0.24, 0.3 }, "amberPale", { a = 0.8, d = 3, shadow = false })
		s:patch("Case" .. L, size, at, rot, { side * 0.6, 0.12, 0.8 }, { 1.2, 0.75 }, "moss", { d = 2 }, 0.05)
		s:patch("Case" .. L, size, at, rot, { side * 0.32, 0.4, 0.92 }, { 0.6, 0.44 }, "leaf", { d = 3 }, 0.07)
	end)
	s:curve("Body", { { 0, 1.7, -0.75, 0.24 }, { 0, 2.06, 0.2, 0.22 }, { 0, 2.02, 1.2, 0.2 }, { 0, 1.5, 2.35, 0.18 }, { 0, 0.6, 3.15, 0.14 } }, 7, "amberDeep", { d = 2 })

	-- a sprout has found the crack
	s:bone("Sprout", "Body", { 0, 2.0, 0.35 })
	s:bone("Sprout2", "Sprout", { 0, 0.55, 0.08 })
	s:ball("Sprout", { 0.16, 0.9, 0.16 }, { 0, 0.22, 0.03 }, "moss", { rot = { 6, 0, 0 } })
	s:mirror(function(side)
		s:ball("Sprout2", { 1.0, 0.13, 0.58 }, { side * 0.48, 0.24, 0 }, "leaf", { rot = { 0, 0, side * 28 }, d = 2 })
	end)
	s:sway({ "Sprout", "Sprout2" }, { stiff = 60, damp = 5, lift = 45, wind = 7 })

	-- collar plate and a mane of leaves
	local collar = { 3.05, 2.05, 1.95 }
	s:ball("Chest", { 3.5, 2.35, 2.2 }, { 0, 0.08, 0.1 }, "bark")
	s:ball("Chest", collar, { 0, 0.42, 0.1 }, "amberDeep")
	s:patch("Chest", collar, { 0, 0.42, 0.1 }, nil, { 0, 1, 0.25 }, { 1.7, 0.42 }, "amber", { d = 2 })
	for i, a in { 0, -42, 42, -84, 84, -122, 122, -21, 21, -63, 63, -103, 103 } do
		local r = math.rad(a)
		local x, y = math.sin(r), math.cos(r)
		local inner = i > 7
		s:ball("Chest", { 0.8, if inner then 1.25 else 1.5, 0.26 }, { x * 1.32, y * 0.98 + 0.05, if inner then -0.62 else -0.78 }, if inner then "moss" else "leaf", { rot = { 24, 0, -a }, d = if inner then 2 else 1, shadow = false })
	end

	-- head: wide, low, stubborn
	local skull = { 2.4, 1.75, 1.8 }
	s:ball("Head", skull, { 0, 0, -0.35 }, "bark")
	s:eyes("Head", { 0.76, 0.0, -1.02 }, { 0.7, 0.88 }, "eye", { turn = 30, tilt = 8 })
	s:mirror(function(side, L)
		s:ball("Head", { 0.86, 0.26, 0.36 }, { side * 0.74, 0.6, -1.0 }, "amber", { rot = { 0, side * -30, side * 18 } })
		s:ball("Head", { 0.5, 0.4, 0.5 }, { side * 0.3, -0.62, -0.98 }, "barkMid", { d = 2 })
		s:cone("Head", 0.13, 0.42, { side * 0.36, -0.7, -1.14 }, "amberPale", { rot = aim(side * -0.35, -0.6, -0.7), d = 2 })
		s:bone("Feel" .. L, "Head", { side * 0.95, 0.5, -0.75 })
		s:curve("Feel" .. L, { { 0, 0, 0, 0.13 }, { side * 0.5, 0.42, -0.35, 0.11 }, { side * 1.0, 0.5, -0.85, 0.1 } }, 3, "barkMid", { d = 2 })
		s:ball("Feel" .. L, { 0.26, 0.26, 0.26 }, { side * 1.05, 0.5, -0.92 }, "leaf", { d = 2 })
	end)

	-- the horn: one stem that opens like a lyre, with a drop of sap that never falls
	s:bone("Horn", "Head", { 0, 0.55, -0.6 })
	s:curve("Horn", { { 0, -0.2, 0.2, 1.2 }, { 0, 0.3, -0.7, 1.02 }, { 0, 1.0, -1.35, 0.8 }, { 0, 1.65, -1.6, 0.66 } }, 7, { "amberDeep", "amberDeep", "amber", "amber", "amber" }, { long = 3.8 })
	s:mirror(function(side)
		s:curve("Horn", { { side * 0.05, 1.5, -1.58, 0.6 }, { side * 0.62, 2.0, -1.72, 0.52 }, { side * 1.04, 2.65, -1.68, 0.4 }, { side * 0.98, 3.25, -1.42, 0.27 } }, 5, { "amber", "amber", "amberPale" }, { long = 2.7 })
		s:cone("Horn", 0.13, 0.62, { side * 0.98, 3.2, -1.43 }, "amberPale", { rot = aim(side * -0.25, 0.9, 0.35) })
		s:cone("Horn", 0.19, 0.55, { side * 1.02, 2.5, -1.75 }, "amberPale", { rot = aim(side, 0.35, -0.5), d = 2 })
	end)
	s:bone("Drop", "Horn", { 0, 2.7, -1.62 })
	s:ball("Drop", { 0.46, 0.6, 0.46 }, { 0, 0, 0 }, "glow", { mat = "neon" })
	s:cone("Drop", 0.18, 0.42, { 0, 0.18, 0 }, "glow", { d = 2 , mat = "neon" })

	-- six legs: the front pair are spades
	local legs = {}
	local function leg(name: string, at: { number }, knee: { number }, foot: { number }, side: number, thick: number, spade: boolean)
		local k, f = { knee[1] * side, knee[2], knee[3] }, { foot[1] * side, foot[2], foot[3] }
		local long = math.sqrt(knee[1] ^ 2 + knee[2] ^ 2 + knee[3] ^ 2)
		local down = math.sqrt(foot[1] ^ 2 + foot[2] ^ 2 + foot[3] ^ 2)
		s:bone(name, "Body", { at[1] * side, at[2], at[3] })
		s:ball(name, { thick * 1.15, long * 1.5, thick }, { k[1] * 0.5, k[2] * 0.55, k[3] * 0.5 }, "bark", { rot = aim(k[1], k[2], k[3]) })
		s:bone(name .. "b", name, k)
		legs[name] = { low = name .. "b", foot = f }
		s:ball(name .. "b", { thick * 1.05, thick * 0.95, thick * 1.05 }, { 0, 0.02, 0 }, "amber", { d = if spade then 1 else 2 })
		if spade then
			s:ball(name .. "b", { thick * 1.05, down * 1.05, thick * 0.7 }, { f[1] * 0.5, f[2] * 0.5, f[3] * 0.5 }, "barkMid", { rot = aim(f[1], f[2], f[3]) })
			for i, x in { -0.26, 0.24 } do
				s:cone(name .. "b", 0.17, 0.72, { f[1] + x * side, f[2] + 0.18, f[3] + 0.1 }, "amberPale", { rot = aim(x * side * 0.8, -0.16, -1), d = i })
			end
			s:cone(name .. "b", 0.15, 0.5, { f[1] * 0.6 + side * 0.24, f[2] * 0.55, f[3] * 0.5 }, "amberPale", { rot = aim(side, -0.2, -0.5), d = 2 })
		else
			s:cone(name .. "b", thick * 0.44, down * 1.04, { 0, 0, 0 }, "barkMid", { rot = aim(f[1], f[2], f[3]) })
			s:cone(name .. "b", 0.13, 0.42, { f[1] * 0.55 + side * 0.1, f[2] * 0.45, f[3] * 0.5 }, "amberPale", { rot = aim(side, -0.5, 0.2), d = 3 })
		end
	end
	s:mirror(function(side, L)
		leg("LegF" .. L, { 1.25, -0.2, -1.5 }, { 0.9, 0.42, -0.75 }, { 0.22, -1.62, -0.45 }, side, 0.86, true)
		leg("LegM" .. L, { 1.55, -0.25, 0.1 }, { 1.05, 0.5, 0.0 }, { 0.5, -1.78, 0.05 }, side, 0.7, false)
		leg("LegB" .. L, { 1.4, -0.25, 1.7 }, { 0.95, 0.46, 0.75 }, { 0.45, -1.76, 0.7 }, side, 0.76, false)
	end)

	s:socket("Mouth", "Drop")
	s:socket("Horn", "Horn", { 0, 3.3, -1.5 })
	s:trail("Horn", { 0, 1.5, -1.6 }, { 0, 3.7, -1.35 }, "amberPale")
	s:socket("Seed", "Seed")

	-- ───── animation ─────
	-- the body is posed by hand, the feet are planted by Legs
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end

	local function hop(side: number): { any }
		return { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.8, side * 0.1, 0.6, 0, e = "out" }, { 0.98, 0, 0, 0, e = "in" } }
	end
	clip("idle", {
		length = 5, loop = true,
		waves = {
			-- big enough to see from across the field, at half the player's height
			{ "Body", "y", 0.15, 0.8333 }, { "Body", "rz", 3.4, 1.6667 }, { "Body", "rx", 1.6, 0.8333, 0.1 }, { "Chest", "rx", 3, 0.8333, 0.2 }, { "Head", "rx", 5, 0.8333, 0.35 }, { "Head", "ry", 9, 2.5 }, { "CaseL", "rz", -5, 0.8333 }, { "CaseR", "rz", 5, 0.8333 },
			{ "Seed", "y", 0.14, 0.8333 }, { "Drop", "y", 0.2, 0.8333 }, { "FeelL", "ry", 17, 1.25 }, { "FeelR", "ry", 17, 1.6667 }, { "FeelL", "rx", 10, 1 }, { "FeelR", "rx", 10, 0.8333 },
		},
		keys = {
			-- a hop with a rattle of the wing cases. Then it scrapes twice, looks at the spot, and tosses the horn
			Head = { { 0, 0, 0, 0 }, { 0.6, -14, 0, 0 }, { 0.8, 14, 0, 0, e = "out" }, { 1.0, -10, 0, 0, e = "in" }, { 1.3, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.0, -14, -12, 0 }, { 2.8, -14, -12, 0 }, { 3.1, -26, -18, 11, e = "back" }, { 3.8, -26, -18, 11 }, { 4.05, -30, 0, 0 }, { 4.25, 24, 0, 0, e = "out" }, { 4.6, 12, 0, 0 }, { 5, 0, 0, 0 } },
			Body = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.6, -3, 0, 0, y = -0.24, e = "out" }, { 0.8, 7, 0, 0, y = 0.72, e = "out" }, { 0.98, -4, 0, 0, y = -0.05, e = "in" }, { 1.06, -3, 0, 0, y = -0.2 }, { 1.3, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 2.0, -5, 0, 5, x = -0.2 }, { 2.8, -5, 0, 5, x = -0.2 }, { 3.8, -6, 0, 1, y = -0.12 }, { 4.05, -7, 0, 0, y = -0.15 }, { 4.25, 8, 0, 0, y = 0.14, e = "out" }, { 5, 0, 0, 0 } },
			CaseL = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.72, -14, -26, -14, e = "out" }, { 0.8, -14, -14, -8 }, { 0.88, -14, -26, -14 }, { 1.04, 0, 0, 0, e = "in" } },
			CaseR = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.72, -14, 26, 14, e = "out" }, { 0.8, -14, 14, 8 }, { 0.88, -14, 26, 14 }, { 1.04, 0, 0, 0, e = "in" } },
		},
		faces = { { 3.1, "happy" }, { 4.0, "open" } },
		cues = { { 2.2, "scrape" }, { 2.66, "scrape" } },
	}, {
		LegFR = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.8, 0.1, 0.6, -0.1, e = "out" }, { 0.98, 0, 0, 0, e = "in" }, { 1.7, 0, 0, 0 }, { 1.9, 0, 1, -0.6, e = "out" }, { 2.05, 0, 0, -0.9, e = "in" }, { 2.22, 0, -0.1, 0.55 }, { 2.4, 0, 0.9, -0.5, e = "out" }, { 2.5, 0, 0, -0.9, e = "in" }, { 2.68, 0, -0.1, 0.55 }, { 2.86, 0, 0.4, 0.2 }, { 3.0, 0, 0, 0 } },
		LegFL = hop(-1), LegML = hop(-1), LegMR = hop(1), LegBL = hop(-1), LegBR = hop(1),
	})
	-- tripod walk: two groups of three legs take turns
	local function tripod(length: number, reach: number, lift: number): { [string]: { any } }
		local first, second = Legs.pace(length, 0, reach, lift), Legs.pace(length, 0.5, reach, lift)
		return { LegFL = first, LegMR = first, LegBL = first, LegFR = second, LegML = second, LegBR = second }
	end
	clip("walk", {
		length = 0.72, loop = true, keys = {},
		waves = { { "Body", "y", 0.11, 0.36, 0.1 }, { "Body", "rz", 3, 0.72 }, { "Body", "rx", 1.8, 0.36, 0.3 }, { "Head", "rx", 3, 0.36, 0.6 }, { "Chest", "ry", 2.5, 0.72, 0.25 }, { "Drop", "y", 0.12, 0.36 }, { "FeelL", "rx", 9, 0.36 }, { "FeelR", "rx", 9, 0.36, 0.3 } },
		cues = { { 0.02, "step" }, { 0.36, "step" } },
	}, tripod(0.72, 0.85, 0.75))
	-- sets its feet, levels the horn, and flicks it upward like a spoon
	clip("attack", {
		length = 1.1, hit = 0.46,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.24, -9, 0, 0, y = -0.3, z = 0.7, e = "out" }, { 0.3, -10, 0, 0, y = -0.34, z = 0.75 }, { 0.42, 14, 0, 0, y = 0.24, z = -1.2, e = "in" }, { 0.62, 9, 0, 0, y = 0.1, z = -1.1 }, { 1.1, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.24, -38, 0, 0, e = "out" }, { 0.32, -42, 0, 0 }, { 0.44, 34, 0, 0, e = "in" }, { 0.66, 26, 0, 0 }, { 1.1, 0, 0, 0 } },
			CaseL = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.44, -14, -12, -8, e = "snap" }, { 0.7, -10, -8, -5 }, { 1.0, 0, 0, 0 } }, CaseR = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.44, -14, 12, 8, e = "snap" }, { 0.7, -10, 8, 5 }, { 1.0, 0, 0, 0 } },
			Drop = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0, y = -0.35 }, { 0.44, 0, 0, 0, y = 0.6, e = "in" }, { 1.0, 0, 0, 0, e = "back" } },
		},
		faces = { { 0, "angry" }, { 0.9, "open" } },
		cues = { { 0.42, "whoosh" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.38, 0, 0.5, -0.7, e = "lin" }, { 0.46, 0, 0, -1.2, e = "in" }, { 0.8, 0, 0, -1.2 }, { 0.95, 0, 0.35, -0.5 }, { 1.08, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.32, 0, 0, 0 }, { 0.4, 0, 0.5, -0.7, e = "lin" }, { 0.48, 0, 0, -1.2, e = "in" }, { 0.7, 0, 0, -1.2 }, { 0.84, 0, 0.35, -0.5 }, { 0.98, 0, 0, 0 } },
	})
	-- digs with both spades, gets the horn under something, and heaves until its front feet leave the ground
	clip("special", {
		length = 1.9, hit = 0.95,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.2, -16, 0, 0, y = -0.4, z = 0.3, e = "out" }, { 0.35, -18, 0, 4, y = -0.42, z = 0.1 }, { 0.5, -19, 0, -4, y = -0.45 }, { 0.65, -20, 0, 3, y = -0.48, z = -0.1 }, { 0.78, -21, 0, 0, y = -0.5, z = -0.2 }, { 0.95, 30, 0, 0, y = 0.85, z = 0.5, e = "in" }, { 1.25, 34, 0, 0, y = 0.95, z = 0.6 }, { 1.5, -6, 0, 0, y = -0.3, e = "fall" }, { 1.66, 2, 0, 0, y = 0.05 }, { 1.9, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.2, -34, 0, 0, e = "out" }, { 0.78, -48, 0, 0 }, { 0.95, 40, 0, 0, e = "in" }, { 1.25, 44, 0, 0 }, { 1.55, 0, 0, 0 } },
			CaseL = { { 0, 0, 0, 0 }, { 0.8, 2, 0, 0 }, { 0.98, -26, -34, -16, e = "snap" }, { 1.3, -22, -30, -14 }, { 1.52, 0, 0, 0, e = "in" } }, CaseR = { { 0, 0, 0, 0 }, { 0.8, 2, 0, 0 }, { 0.98, -26, 34, 16, e = "snap" }, { 1.3, -22, 30, 14 }, { 1.52, 0, 0, 0, e = "in" } },
			Drop = { { 0, 0, 0, 0 }, { 0.78, 0, 0, 0, y = -0.4 }, { 1.0, 0, 0, 0, y = 1.1, e = "out" }, { 1.5, 0, 0, 0, e = "in" } },
		},
		waves = { { "Seed", "y", 0.05, 0.12 } },
		faces = { { 0, "angry" }, { 1.5, "open" } },
		cues = { { 0.3, "dig" }, { 0.5, "dig" }, { 0.7, "dig" }, { 0.95, "heave" }, { 1.5, "thud" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.2, -0.1, 1.0, -0.5, e = "out" }, { 0.3, 0, 0, -0.8, e = "in" }, { 0.38, 0, -0.1, 0.4 }, { 0.48, -0.1, 0.9, -0.5 }, { 0.56, 0, 0, -0.8, e = "in" }, { 0.64, 0, -0.1, 0.4 }, { 0.78, 0, 0, -0.5 }, { 0.95, -0.3, 0.2, -0.3, free = 1, e = "in" }, { 1.3, -0.35, 0.45, -0.4, free = 1 }, { 1.5, 0, 0, -0.2, e = "in" }, { 1.7, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, -0.2 }, { 0.34, 0.1, 1.0, -0.5, e = "out" }, { 0.43, 0, 0, -0.8, e = "in" }, { 0.51, 0, -0.1, 0.4 }, { 0.62, 0.1, 0.9, -0.5 }, { 0.7, 0, 0, -0.8, e = "in" }, { 0.78, 0, 0, -0.5 }, { 0.95, 0.3, 0.2, -0.3, free = 1, e = "in" }, { 1.3, 0.35, 0.45, -0.4, free = 1 }, { 1.5, 0, 0, -0.2, e = "in" }, { 1.7, 0, 0, 0 } },
	})
	-- lands, shows the seed, dives, and comes up through the middle of the flower
	local function under(side: number, up: number, front: number): { any }
		return {
			{ 0, side * 0.35, 0.35, front, free = 1 }, { 0.36, 0, 0, 0, e = "in" }, { 0.56, 0, 0, 0 }, { 0.72, side * up * 0.3, up, front * 0.5, free = if up > 0 then 1 else 0, e = "out" }, { 0.96, side * up * 0.3, up * 0.8, front * 0.5, free = if up > 0 then 1 else 0 },
			{ 1.12, side * 0.1, 0.4, -0.6, free = 1, e = "in" }, { 1.22, side * 0.3, 0.2, 0.7, free = 1 }, { 1.32, side * 0.1, 0.5, -0.6, free = 1 }, { 1.7, side * 0.3, 0.6, -0.4, free = 1 }, { 2.1, side * 0.4, 0.55, -0.4, free = 1, e = "back" }, { 3.2, side * 0.3, 0.35, -0.2, free = 1 },
		}
	end
	clip("ultimate", {
		length = 3.2, hit = 2, fade = 0.02,
		keys = {
			Body = {
				{ 0, 14, 0, 0, y = 0.4 }, { 0.3, 8, 0, 0, y = 0.3 }, { 0.38, -9, 0, 0, y = -0.55, e = "in" }, { 0.52, 0, 0, 0, y = 0.05, e = "out" }, { 0.72, 30, 0, 0, y = 0.8, z = 0.4, e = "out" }, { 0.95, 34, 0, 0, y = 0.9, z = 0.5 },
				{ 1.14, -58, 0, 0, y = 0.6, z = -1.4, e = "in" }, { 1.34, -78, 0, 0, y = -7.5, z = -2.2, e = "in" }, { 1.7, 62, 0, 0, y = -8, z = 0, e = "hold" }, { 1.98, 58, 0, 0, y = 0.4, e = "out" }, { 2.2, 38, 0, 0, y = 0.9 }, { 2.7, 24, 0, 0, y = 0.8 }, { 3.2, 18, 0, 0, y = 0.7 },
			},
			Head = { { 0, 20, 0, 0 }, { 0.36, -26, 0, 0, e = "in" }, { 0.52, -8, 0, 0 }, { 0.74, 34, 0, 0, e = "out" }, { 0.84, 36, -10, 6 }, { 0.94, 36, 10, -6 }, { 1.12, -40, 0, 0, e = "in" }, { 1.7, 10, 0, 0, e = "hold" }, { 2.0, 26, 0, 0, e = "out" }, { 2.35, 10, 0, 0 }, { 2.7, -14, 8, 6, e = "back" }, { 3.2, -16, 10, 7 } },
			CaseL = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.74, -40, -52, -22, e = "back" }, { 0.96, -40, -54, -22 }, { 1.1, 0, 0, 0, e = "in" }, { 1.9, 0, 0, 0 }, { 2.12, -40, -56, -24, e = "back" }, { 3.2, -32, -46, -20 } },
			CaseR = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.74, -40, 52, 22, e = "back" }, { 0.96, -40, 54, 22 }, { 1.1, 0, 0, 0, e = "in" }, { 1.9, 0, 0, 0 }, { 2.12, -40, 56, 24, e = "back" }, { 3.2, -32, 46, 20 } },
			Drop = { { 0, 0, 0, 0 }, { 0.74, 0, 0, 0, y = 0.5, e = "out" }, { 1.1, 0, 0, 0 }, { 1.9, 0, 0, 0 }, { 2.05, 0, 0, 0, y = 1.6, e = "out" }, { 3.2, 0, 0, 0, y = 0.6 } },
		},
		faces = { { 0, "angry" }, { 2.6, "happy" } },
		cues = { { 0.36, "thud" }, { 0.74, "roar" }, { 1.2, "dig" } },
	}, { LegFL = under(-1, 1.1, -0.7), LegFR = under(1, 1.1, -0.7), LegML = under(-1, 0, 0), LegMR = under(1, 0, 0), LegBL = under(-1, 0, 0.5), LegBR = under(1, 0, 0.5) })
	-- one spade out of the ground, then the other, then the rest, then it shakes off the dirt
	clip("appear", {
		length = 1.7, fade = 0,
		keys = {
			Body = { { 0, 60, 0, 0, y = -7 }, { 0.3, 52, 0, 4, y = -4, e = "out" }, { 0.45, 50, 0, -4, y = -3.8 }, { 0.8, 30, 0, 0, y = 0.8, e = "out" }, { 1.0, -6, 0, 0, y = -0.3, e = "fall" }, { 1.15, 0, 0, 7 }, { 1.23, 0, 0, -7 }, { 1.31, 0, 0, 5 }, { 1.39, 0, 0, -4 }, { 1.5, 0, 0, 0 } },
			Head = { { 0, -10, 0, 0 }, { 0.8, 30, 0, 0 }, { 1.0, -20, 0, 0, e = "in" }, { 1.15, -6, 14, 0 }, { 1.23, -6, -14, 0 }, { 1.31, -4, 10, 0 }, { 1.39, -2, -8, 0 }, { 1.55, 16, 0, 0, e = "out" }, { 1.7, 0, 0, 0 } },
			CaseL = { { 0, 0, 0, 0 }, { 1.5, 0, 0, 0 }, { 1.58, -20, -26, -12, e = "out" }, { 1.7, 0, 0, 0 } }, CaseR = { { 0, 0, 0, 0 }, { 1.5, 0, 0, 0 }, { 1.58, -20, 26, 12, e = "out" }, { 1.7, 0, 0, 0 } },
		},
		faces = { { 0, "angry" }, { 1.15, "blink" }, { 1.45, "happy" } },
		cues = { { 0.05, "dig" }, { 0.4, "dig" }, { 1.0, "thud" } },
	}, {
		LegFL = { { 0, -0.3, 0.9, -1.2, free = 1 }, { 0.16, -0.3, 1.0, -0.6 }, { 0.3, -0.3, 0, -0.6, e = "in" }, { 0.8, -0.3, 0, -0.6 }, { 1.0, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0, free = 1 }, { 0.34, 0.3, 1.1, -0.6 }, { 0.48, 0.3, 0, -0.6, e = "in" }, { 0.8, 0.3, 0, -0.6 }, { 1.0, 0, 0, 0 } },
		LegML = { { 0, 0, 0, 0, free = 1 }, { 0.6, 0, 0.2, 0, free = 1 }, { 0.98, 0, 0, 0, e = "in" } }, LegMR = { { 0, 0, 0, 0, free = 1 }, { 0.6, 0, 0.2, 0, free = 1 }, { 0.98, 0, 0, 0, e = "in" } },
		LegBL = { { 0, 0, 0, 0, free = 1 }, { 0.7, 0, 0.2, 0, free = 1 }, { 1.02, 0, 0, 0, e = "in" } }, LegBR = { { 0, 0, 0, 0, free = 1 }, { 0.7, 0, 0.2, 0, free = 1 }, { 1.02, 0, 0, 0, e = "in" } },
	})
	clip("hurt", {
		length = 0.4, fade = 0.04,
		keys = { Body = { { 0, 0, 0, 0 }, { 0.08, 10, 0, 6, y = 0.1, z = 0.5, e = "out" }, { 0.4, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.1, -26, 14, 0, e = "out" }, { 0.4, 0, 0, 0 } }, CaseL = { { 0, 0, 0, 0 }, { 0.1, -8, -10, -6, e = "out" }, { 0.4, 0, 0, 0 } }, CaseR = { { 0, 0, 0, 0 }, { 0.1, -8, 10, 6, e = "out" }, { 0.4, 0, 0, 0 } } },
		faces = { { 0, "hurt" } },
	})
	-- tips over onto its side and folds its legs, one after another
	local curl = {}
	for i, n in { "LegF", "LegM", "LegB" } do
		s:mirror(function(side, L)
			local at = 0.7 + i * 0.09 + (if side > 0 then 0.05 else 0)
			curl[n .. L] = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.4, side * 0.3, 0.1, 0, free = 1 }, { at, side * 0.4, 0.2, 0, free = 1 }, { at + 0.14, side * -0.9, 0.5, 0, free = 1, e = "back" } }
		end)
	end
	clip("fall", {
		length = 1.3, hold = true, fade = 0.05,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.2, 16, 0, -16, y = 0.5, e = "out" }, { 0.55, 0, 0, 100, y = 0.9, e = "in" }, { 0.7, 0, 0, 84, y = 0.55 }, { 0.85, 0, 0, 94, y = 0.5 }, { 1.3, 0, 0, 92, y = 0.5 } },
			Head = { { 0, 0, 0, 0 }, { 0.3, 24, 0, 0 }, { 0.6, -14, 0, 10 }, { 0.8, -4, 0, 4 }, { 1.3, -10, 0, 6 } },
		},
		faces = { { 0, "hurt" } }, cues = { { 0.6, "thud" } },
	}, curl)
	-- wags its back end so hard the shell opens
	clip("happy", {
		length = 0.9, loop = true,
		waves = { { "Body", "ry", 9, 0.45 }, { "Body", "y", 0.12, 0.225 }, { "Head", "rz", 9, 0.9 }, { "Head", "rx", 6, 0.45 }, { "CaseL", "ry", -9, 0.225 }, { "CaseR", "ry", 9, 0.225 }, { "Drop", "y", 0.2, 0.45 } },
		keys = { CaseL = { { 0, -16, -16, -10 } }, CaseR = { { 0, -16, 16, 10 } } },
		faces = { { 0, "happy" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.22, -0.1, 0.9, -0.3 }, { 0.45, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.45, 0, 0, 0 }, { 0.67, 0.1, 0.9, -0.3 }, { 0.9, 0, 0, 0 } },
	})

	-- ───── aura: things grow where it stands ─────
	-- grass keeps fixed places in the world and stands up only near the beast, so it follows every step
	s:aura(function(d, t, c)
		local here = c.root.Position
		local cell, reach = 1.1, 4.4
		local cx, cz = math.floor(here.X / cell), math.floor(here.Z / cell)
		local span = math.ceil(reach / cell)
		for ix = -span, span do
			for iz = -span, span do
				local gx, gz = cx + ix, cz + iz
				local seed = gx * 12.9 + gz * 78.2
				local pick = Ease.rand(seed)
				if pick < (if d.low then 0.2 else 0.62) then
					local x, z = (gx + Ease.rand(seed + 1)) * cell, (gz + Ease.rand(seed + 2)) * cell
					local near = 1 - math.sqrt((x - here.X) ^ 2 + (z - here.Z) ^ 2) / reach
					local grow = Ease.smooth(math.clamp(near * 2.4, 0, 1)) * c.power
					if grow > 0.05 then
						local lean = math.sin(t * 2.2 + seed) * 7
						local base = CFrame.new(x, here.Y, z) * CFrame.Angles(0, pick * 40, 0)
						local h = (0.7 + 0.8 * Ease.rand(seed + 3)) * grow
						d:ball(base * CFrame.Angles(math.rad(12 + lean), 0, 0) * CFrame.new(0, h * 0.46, 0), Vector3.new(0.22, h, 0.09), LEAF, 1, "smooth")
						if pick < 0.34 then
							d:ball(base * CFrame.Angles(math.rad(-22 + lean), 0, math.rad(18)) * CFrame.new(0, h * 0.32, 0), Vector3.new(0.2, h * 0.74, 0.09), MOSS, 1, "smooth")
						end
						if pick < 0.1 then
							-- a small flower opens last
							local top = base * CFrame.Angles(math.rad(12 + lean), 0, 0) * CFrame.new(0, h, 0)
							local open = math.clamp(grow * 2 - 1, 0, 1)
							d:ball(top, 0.2 * open, GLOW, 1)
							for i = 1, 4 do
								d:ball(top * CFrame.Angles(0, i * math.pi / 2, math.rad(24)) * CFrame.new(0.2 * open, 0, 0), Vector3.new(0.3, 0.08, 0.2) * open, PALE, 1)
							end
						end
					end
				end
			end
		end
	end)
	-- the seed beats like a heart: light, and one slow ring through the ground
	s:aura(function(d, t, c)
		local beat = Ease.pop((t * 0.8) % 1, 0.12)
		d:light(c.bone("Seed").Position, GLOW, 11, (0.9 + beat * 0.8) * c.power)
		local x = (t * 0.8) % 1
		d:ring(c.root * CFrame.new(0, 0.08, 0), 1.4 + x * 3.4, 0.16 * (1 - x), GLOW, (1 - x) * 0.7 * c.power)
	end)
	s:aura(Aura.motes({ n = 9, radius = 2.6, height = 4.4, color = GLOW, size = 0.15, period = 3.4, spin = 0.25 }))
end
