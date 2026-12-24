--!strict
-- Cairnhorn, rank D: travellers piled stones on a grave for a thousand years. One winter the grave got up. It has carried the stones ever since.
-- Habit: it stands so still that people add a stone.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease = Kit.Ease

local GLOW, PALE = Color3.fromHex("C6E85A"), Color3.fromHex("EEF7B4")

return function(s: Kit.Builder)
	s:palette({ stone = "36383E", slab = "4B4D55", light = "6B6D77", bone = "CFC6B2", old = "9A907C", horn = "5E554C", ridge = "3D3735", moss = "46552F", glow = "A9D23C", hot = "E3F29A", void = "0C0B0C" })
	s:grain({ stone = "basalt", slab = "slate", light = "slate", bone = "limestone", old = "limestone", horn = "rock", ridge = "basalt", moss = "hide" })
	s.info.side = 0.84

	s:bone("Body", "Root", { 0, 2.95, 0.3 })
	s:bone("Chest", "Body", { 0, 0.15, -1.1 })
	s:bone("Hips", "Body", { 0, -0.2, 1.15 })
	s:bone("Neck", "Chest", { 0, 0.12, -0.95 })
	s:bone("Head", "Neck", { 0, 0.02, -0.78 })
	s:bone("Jaw", "Head", { 0, -0.52, -0.5 })

	-- ───── a wall with legs ─────
	-- a standing stone: straight sides, broken top. dir is the way it leans
	local function menhir(bone: string, at: { number }, lean: { number }, wide: number, tall: number, thick: number, color: string, o: any?, mark: number?)
		local base = CFrame.new(at[1], at[2], at[3]) * CFrame.fromEulerAnglesYXZ(math.rad(lean[1]), math.rad(lean[2]), math.rad(lean[3]))
		local rx, ry, rz = base:ToEulerAnglesYXZ()
		local rot = { math.deg(rx), math.deg(ry), math.deg(rz) }
		local function put(cf: CFrame): { number }
			local p = (base * cf).Position
			return { p.X, p.Y, p.Z }
		end
		local opts = table.clone(o or {})
		opts.rot = rot
		s:box(bone, { wide, tall * 0.72, thick }, put(CFrame.new(0, tall * 0.36, 0)), color, opts)
		s:wedge(bone, { wide, tall * 0.34, thick }, put(CFrame.new(0, tall * 0.89, 0)), color, opts)
		if mark then
			Grim.letter(s, bone, base * CFrame.new(0, tall * 0.44, -thick * 0.5), mark, tall * 0.36, "hot")
			Grim.letter(s, bone, base * CFrame.new(0, tall * 0.44, thick * 0.5) * CFrame.Angles(0, math.pi, 0), mark, tall * 0.36, "hot", { mat = "neon", shadow = false, line = false, d = 2 })
		end
	end
	s:ball("Chest", { 2.2, 2.4, 2.3 }, { 0, 0, 0 }, "stone")
	s:ball("Chest", { 2.3, 0.2, 2.42 }, { 0, 0.34, 0 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 8, 0, 6 } })
	s:ball("Chest", { 2.26, 0.16, 2.36 }, { 0, -0.3, 0 }, "glow", { mat = "neon", shadow = false, line = false, rot = { -6, 0, -8 }, d = 2 })
	s:ball("Body", { 1.7, 1.75, 2.2 }, { 0, 0, 0.1 }, "stone")
	s:ball("Body", { 1.78, 1.84, 0.18 }, { 0, 0, 0.12 }, "glow", { mat = "neon", shadow = false, line = false, rot = { 0, 12, 0 }, d = 2 })
	s:ball("Hips", { 1.7, 1.75, 1.7 }, { 0, 0.05, 0.05 }, "stone")
	s:mirror(function(side)
		-- slates laid over the shoulders and the flanks like the scales of a roof
		local function slate(bone: string, from: { number }, to: { number }, wide: number, color: string, d: number?)
			Grim.blade(s, bone, { side * from[1], from[2], from[3] }, { side * to[1], to[2], to[3] }, wide, 0.2, color, { d = d or 1 }, { side * 0.8, 0.5, 0 })
		end
		slate("Chest", { 0.62, 1.0, -0.72 }, { 1.36, -0.72, -0.86 }, 1.15, "slab")
		slate("Chest", { 0.7, 0.98, 0.06 }, { 1.5, -0.56, 0.2 }, 1.2, "light")
		slate("Chest", { 0.62, 0.9, 0.8 }, { 1.3, -0.5, 1.1 }, 1.05, "slab", 2)
		slate("Body", { 0.5, 0.86, 0.56 }, { 1.06, -0.52, 0.92 }, 1.05, "light")
		slate("Hips", { 0.42, 0.86, 0.1 }, { 1.12, -0.6, 0.42 }, 1.15, "slab")
		slate("Hips", { 0.34, 0.76, 0.7 }, { 0.9, -0.5, 1.08 }, 0.9, "light", 2)
		-- moss that no one ever cut
		Grim.thorn(s, "Chest", { side * 0.7, -0.7, -0.5 }, { side * 0.78, -1.7, -0.4 }, 0.4, "moss", { d = 2 }, 0.4, { side, 0, 0 })
		Grim.thorn(s, "Body", { side * 0.6, -0.5, 0.2 }, { side * 0.66, -1.36, 0.36 }, 0.44, "moss", { d = 2 }, 0.4, { side, 0, 0 })
	end)
	-- the stones that people left
	menhir("Chest", { 0, 0.92, 0.06 }, { 20, 6, 0 }, 0.86, 2.1, 0.46, "light", nil, 1)
	menhir("Body", { 0.06, 0.66, 0.26 }, { 32, -8, 0 }, 0.8, 1.75, 0.42, "slab", nil, 5)
	menhir("Hips", { -0.04, 0.6, 0.1 }, { 46, 5, 0 }, 0.7, 1.35, 0.4, "light")
	s:mirror(function(side)
		menhir("Chest", { side * 0.66, 0.84, 0.0 }, { 14, side * -14, side * -26 }, 0.6, 1.55, 0.36, "slab")
		menhir("Body", { side * 0.56, 0.56, 0.0 }, { 28, side * -10, side * -28 }, 0.52, 1.2, 0.34, "stone")
		menhir("Hips", { side * 0.5, 0.56, -0.24 }, { 40, side * -8, side * -24 }, 0.46, 0.95, 0.3, "slab", { d = 2 })
	end)

	-- ───── neck, and a beard of roots ─────
	s:curve("Neck", { { 0, 0, 0.3, 1.7 }, { 0, 0.02, -0.3, 1.36 }, { 0, 0, -0.7, 1.1 } }, 2, "stone", { long = 1.7 })
	s:bone("Beard", "Neck", { 0, -0.6, -0.36 })
	for i, x in { 0, -0.34, 0.34, -0.17, 0.17 } do
		Grim.thorn(s, "Beard", { x, 0.1, 0.1 - math.abs(x) * 0.3 }, { x * 1.15, -1.2 + math.abs(x) * 0.9 - 0.12 * (i % 2), 0.06 }, 0.34, if i > 3 then "old" else "moss", { d = if i < 4 then 1 else 2 }, 0.45, { 0, 0, -1 })
	end
	s:sway({ "Beard" }, { stiff = 90, damp = 6, lift = 18, wind = 4 })

	-- ───── head: a ram's skull, and a brow made for walls ─────
	s:ball("Head", { 1.06, 1.0, 1.1 }, { 0, 0.04, 0.06 }, "stone")
	s:ball("Head", { 0.74, 0.72, 1.66 }, { 0, -0.24, -0.62 }, "bone", { rot = { -30, 0, 0 } })
	s:ball("Head", { 1.14, 0.62, 0.86 }, { 0, 0.34, -0.3 }, "bone", { rot = { -24, 0, 0 } })
	s:ball("Head", { 0.2, 0.3, 0.9 }, { 0, 0.0, -0.96 }, "old", { rot = { -30, 0, 0 }, d = 2 })
	s:mirror(function(side)
		s:ball("Head", { 0.26, 0.3, 0.42 }, { side * 0.42, 0.04, -0.5 }, "void", { rot = { -20, side * -18, 0 } })
		s:ball("Head", { 0.12, 0.13, 0.28 }, { side * 0.52, 0.05, -0.56 }, "hot", { mat = "neon", shadow = false, line = false, rot = { -14, side * -22, 0 } })
		Grim.thorn(s, "Head", { side * 0.2, 0.26, -0.86 }, { side * 0.66, 0.34, -0.2 }, 0.28, "bone", nil, 0.7)
		s:ball("Head", { 0.12, 0.1, 0.2 }, { side * 0.17, -0.66, -1.28 }, "void", { d = 2 })
		Grim.thorn(s, "Head", { side * 0.32, -0.34, -0.7 }, { side * 0.5, -0.2, 0.1 }, 0.26, "old", { d = 2 }, 0.7)
		-- horns: more than a full turn of old rock, ringed like a tree
		local points = {}
		local FAT = { 0.5, 0.74, 0.8, 0.78, 0.73, 0.67, 0.6, 0.52, 0.42, 0.3, 0.08 }
		for i = 0, 10 do
			local a = math.rad(2 + i * 37)
			local r = 1.22 - 0.066 * i
			points[i + 1] = { side * (0.3 + 0.075 * i + 0.0052 * i * i), 0.02 + r * math.cos(a) * 0.86, 0.36 + r * math.sin(a), FAT[i + 1] }
		end
		s:curve("Head", points, 15, { "horn", "ridge", "horn", "ridge", "horn", "ridge", "horn", "ridge", "horn", "ridge", "horn", "ridge", "old", "old", "bone" }, { long = 1.75 })
	end)
	s:ball("Jaw", { 0.46, 0.26, 0.96 }, { 0, -0.12, -0.3 }, "old", { rot = { -26, 0, 0 } })
	s:mirror(function(side)
		Grim.thorn(s, "Jaw", { side * 0.2, -0.14, -0.62 }, { side * 0.34, 0.34, -0.86 }, 0.17, "bone")
	end)

	-- ───── legs: gate posts ─────
	local legs = {} :: { [string]: any }
	local function slateLeg(b: Kit.Builder, bone: string, side: number)
		Grim.blade(b, bone, { side * 0.3, 0.3, 0 }, { side * 0.56, -1.0, 0.1 }, 0.9, 0.18, "slab", nil, { side, 0.3, 0 })
	end
	s:mirror(function(side, L)
		local f = "LegF" .. L
		s:bone(f, "Chest", { side * 0.82, -0.62, -0.1 })
		s:curve(f, { { 0, 0.3, 0, 1.0 }, { side * 0.04, -0.36, 0.1, 0.86 }, { 0, -1.0, 0.16, 0.62 } }, 2, "stone", { long = 1.6 })
		slateLeg(s, f, side)
		s:bone(f .. "b", f, { 0, -1.02, 0.16 })
		s:curve(f .. "b", { { 0, 0.08, 0, 0.66 }, { 0, -0.5, -0.1, 0.56 }, { 0, -1.0, -0.14, 0.62 } }, 2, "slab", { long = 1.5 })
		s:ball(f .. "b", { 0.64, 0.16, 0.64 }, { 0, -0.36, -0.08 }, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
		for k = -1, 1, 2 do
			s:wedge(f .. "b", { 0.4, 0.62, 0.98 }, { 0.21 * k, -1.13, -0.3 }, "ridge", { rot = { 0, -7 * k, 0 } })
		end
		legs[f] = { low = f .. "b", foot = { 0, -1.42, -0.2 } }
		local b = "LegB" .. L
		s:bone(b, "Hips", { side * 0.68, -0.3, 0.16 })
		s:ball(b, { 0.94, 1.6, 1.24 }, { side * 0.04, -0.14, 0 }, "stone", { rot = { 14, 0, 0 } })
		s:bone(b .. "b", b, { side * 0.04, -0.86, -0.26 })
		s:curve(b .. "b", { { 0, 0.1, 0, 0.62 }, { 0, -0.36, 0.34, 0.5 }, { 0, -0.86, 0.3, 0.46 }, { 0, -1.2, 0.2, 0.5 } }, 2, "slab", { long = 1.7 })
		for k = -1, 1, 2 do
			s:wedge(b .. "b", { 0.35, 0.54, 0.82 }, { 0.18 * k, -1.34, 0.06 }, "ridge", { rot = { 0, -7 * k, 0 } })
		end
		legs[b] = { low = b .. "b", foot = { 0, -1.59, 0.14 } }
	end)

	s:trail("Head", { 0, 0.4, -0.9 }, { 0, -0.7, -1.2 }, "glow")
	s:socket("Mouth", "Head", { 0, -0.6, -1.4 })
	s:socket("Brow", "Head", { 0, 0.3, -0.8 })
	s:socket("ClawL", "LegFLb", { 0, -1.4, -0.5 })
	s:socket("ClawR", "LegFRb", { 0, -1.4, -0.5 })
	s:socket("Crown", "Head", { 0, 1.5, 0.4 })

	-- ───── animation ─────
	local clip = Grim.hunt(s, legs, { big = 1.7, low = 6, tail = 0, tall = 2.9, howl = 30, stride = 1.2 })
	-- Gatebreaker: head down, three steps, and the brow does the rest
	clip("attack", {
		length = 1.3, hit = 0.62,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.3, 5, 0, 0, y = -0.25, z = 0.9, e = "out" }, { 0.42, 5, 0, 0, y = -0.3, z = 0.95 }, { 0.62, -9, 0, 0, y = -0.1, z = -1.7, e = "in" }, { 0.7, -7, 0, 0, y = 0.05, z = -1.6 }, { 1.0, 0, 0, 0, z = -0.6 }, { 1.3, 0, 0, 0 } },
			Neck = { { 0, -6, 0, 0 }, { 0.34, -40, 0, 0, e = "out" }, { 0.55, -36, 0, 0 }, { 0.62, -4, 0, 0, e = "in" }, { 0.74, 26, 0, 0, e = "out" }, { 1.0, 6, 0, 0 }, { 1.3, -6, 0, 0 } },
			Head = { { 0, 4, 0, 0 }, { 0.34, -18, 0, 0, e = "out" }, { 0.55, -22, 0, 0 }, { 0.64, 6, 0, 0, e = "in" }, { 0.8, 14, 0, 12 }, { 1.0, 6, 0, -8 }, { 1.3, 4, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.72, -26, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 0.3, "scrape" }, { 0.62, "crash" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.24, 0, 0.4, 0.4 }, { 0.34, 0, 0, 0.6, e = "in" }, { 0.44, 0, 0, 0.6 }, { 0.54, 0, 0.5, -0.8 }, { 0.62, 0, 0, -1.6, e = "in" }, { 0.96, 0, 0, -1.6 }, { 1.12, 0, 0.3, -0.7 }, { 1.26, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.44, 0, 0, 0 }, { 0.56, 0, 0.5, -1 }, { 0.66, 0, 0, -1.5, e = "in" }, { 1.02, 0, 0, -1.5 }, { 1.16, 0, 0.3, -0.6 }, { 1.28, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.44, 0, 0, 0.3 }, { 0.6, 0, 0.3, -0.5 }, { 0.72, 0, 0, -1.1, e = "in" }, { 1.06, 0, 0, -1.1 }, { 1.24, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0.2 }, { 0.66, 0, 0.3, -0.5 }, { 0.78, 0, 0, -1.0, e = "in" }, { 1.1, 0, 0, -1.0 }, { 1.28, 0, 0, 0 } },
	})
	-- Raise the Stones: rears up as tall as a tower, and comes down with both hooves
	local function rear(top: number, hit: number, off: number): { [string]: any }
		return {
			Body = { { 0, 0, 0, 0 }, { hit - 0.62, -4, 0, 0, y = -0.35, z = 0.2, e = "out" }, { hit - 0.24, 38, 0, 0, y = top, z = 0.9, e = "out" }, { hit - 0.12, 41, 0, 0, y = top + 0.05, z = 0.95 }, { hit, -11, 0, 0, y = -0.45, z = -0.35, e = "in" }, { hit + 0.1, -9, 0, 0, y = -0.5, z = -0.35 }, { hit + off, 0, 0, 0 } },
			Neck = { { 0, -6, 0, 0 }, { hit - 0.62, -20, 0, 0 }, { hit - 0.2, 10, 0, 0 }, { hit, -26, 0, 0, e = "in" }, { hit + 0.3, -16, 0, 0 }, { hit + off, -6, 0, 0 } },
			Head = { { 0, 4, 0, 0 }, { hit - 0.2, -24, 0, 0 }, { hit, 12, 0, 0, e = "in" }, { hit + off, 4, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { hit - 0.4, 0, 0, 0 }, { hit - 0.2, -30, 0, 0, e = "out" }, { hit, -6, 0, 0, e = "in" }, { hit + off, 0, 0, 0 } },
		}
	end
	local function hooves(hit: number, off: number): { [string]: { any } }
		return {
			LegFL = { { 0, 0, 0, 0 }, { hit - 0.6, 0, 0, 0 }, { hit - 0.3, 0, 0.9, -0.5, free = 1, e = "out" }, { hit - 0.12, 0, 1.1, -0.6, free = 1 }, { hit, 0, 0, -0.5, free = 0, e = "in" }, { hit + off - 0.3, 0, 0, -0.5 }, { hit + off - 0.14, 0, 0.3, -0.2 }, { hit + off, 0, 0, 0 } },
			LegFR = { { 0, 0, 0, 0 }, { hit - 0.6, 0, 0, 0 }, { hit - 0.3, 0, 0.6, -0.3, free = 1, e = "out" }, { hit - 0.12, 0, 0.8, -0.4, free = 1 }, { hit + 0.02, 0, 0, -0.5, free = 0, e = "in" }, { hit + off - 0.26, 0, 0, -0.5 }, { hit + off - 0.1, 0, 0.3, -0.2 }, { hit + off, 0, 0, 0 } },
		}
	end
	clip("special", { length = 1.9, hit = 0.9, keys = rear(1.0, 0.9, 1.0), faces = { { 0, "angry" } }, cues = { { 0.34, "scrape" }, { 0.9, "stomp" } } }, hooves(0.9, 1.0))
	-- The Old Circle: one blow with both hooves calls the ring of stones, a second one closes it
	do
		local function twice(one: { [string]: { any } }, two: { [string]: { any } }): { [string]: { any } }
			local out = {}
			for name, list in one do
				out[name] = {}
				for _, key in list do
					if key[1] < 0.96 then
						table.insert(out[name], key)
					end
				end
				for i = 2, #two[name] do
					local key = table.clone(two[name][i])
					key[1] += 0.7
					table.insert(out[name], key)
				end
			end
			return out
		end
		clip("ultimate", {
			length = 2.8, hit = 1.6, fade = 0.05, keys = twice(rear(1.3, 0.7, 0.4), rear(1.6, 0.9, 1.2)), faces = { { 0, "angry" } },
			cues = { { 0.1, "scrape" }, { 0.7, "stomp" }, { 1.6, "stomp" } },
		}, twice(hooves(0.7, 0.45), hooves(0.9, 1.2)))
	end
	-- a pile of stones. It has always been there. Then it stands up
	do
		local tuck = { { 0, 0, 1.6, 0, free = 1 }, { 0.6, 0, 1.6, 0, free = 1 }, { 1.0, 0, 0, 0, free = 0, e = "in" } }
		clip("appear", {
			length = 1.8, fade = 0,
			keys = {
				Body = { { 0, 0, 0, 0, y = -3.6 }, { 0.5, 0, 0, 0, y = -2.0, e = "out" }, { 0.62, 0, 0, 3, y = -2.05 }, { 0.72, 0, 0, -3, y = -1.95 }, { 1.0, 5, 0, 0, y = 0.2, e = "out" }, { 1.12, 0, 0, 0, y = -0.25, e = "in" }, { 1.8, 0, 0, 0 } },
				Neck = { { 0, -46, 0, 0 }, { 0.8, -46, 0, 0 }, { 1.2, 20, 0, 0, e = "back" }, { 1.5, 14, 0, 0 }, { 1.8, -6, 0, 0 } },
				Head = { { 0, -24, 0, 0 }, { 0.8, -24, 0, 0 }, { 1.2, 10, 0, 0, e = "back" }, { 1.3, 10, 0, 14 }, { 1.42, 10, 0, -14 }, { 1.56, 6, 0, 0 }, { 1.8, 4, 0, 0 } },
				Jaw = { { 0, 0, 0, 0 }, { 1.1, 0, 0, 0 }, { 1.24, -32, 0, 0, e = "out" }, { 1.5, -26, 0, 0 }, { 1.66, 0, 0, 0 } },
			},
			faces = { { 0, "blink" }, { 0.9, "angry" } }, cues = { { 0.1, "scrape" }, { 1.0, "stomp" }, { 1.24, "growl" } },
		}, { LegFL = tuck, LegFR = tuck, LegBL = tuck, LegBR = tuck })
	end

	-- ───── aura: small stones that forgot to fall, and light in every joint ─────
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local power = c.power * (1 - (if low then Ease.at(low, 0.8, 1.5) else 0))
		local rage = math.max(Grim.when(c, "special", 0.2, 0.7, 1.1, 1.8), Grim.when(c, "ultimate", 0.1, 0.6, 2.1, 2.7), Grim.when(c, "attack", 0.1, 0.4, 0.8, 1.2))
		local mid = c.bone("Body")
		local n = if d.low then 4 else 8
		for i = 1, n do
			local a = i / n * 2 * math.pi + t * (0.24 + 0.5 * rage)
			local r = 2.1 + 0.5 * math.sin(i * 2.7) + 0.5 * rage
			local y = -0.9 + 1.9 * Ease.rand(i * 3.3) + 0.24 * math.sin(t * 1.1 + i * 1.7) + 1.1 * rage
			local size = 0.2 + 0.22 * Ease.rand(i * 5.1)
			local at = CFrame.new(mid.Position + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)) * CFrame.Angles(t * 0.5 + i, i * 1.3 + t * 0.4, 0)
			if power > 0.05 then
				d:box(at, Vector3.new(size, size * 1.25, size * 0.8), Color3.fromHex("3C3D43"), 1, "slate")
				d:box(at, Vector3.new(size * 0.3, size * 1.3, size * 0.86), PALE, 0.9 * power, "neon")
			end
		end
		d:motes(c.root * CFrame.new(0, 0.2, 0), t, { n = 8, radius = 2, height = 2.8, color = GLOW, size = 0.12, period = 3, alpha = 0.9 * power })
		d:light(mid.Position + Vector3.new(0, 0.4, 0), GLOW, 10 + 6 * rage, (0.55 + 0.15 * math.sin(t * 1.9) + 1.2 * rage) * power)
	end)
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now < 1.5 then
			d:emit("dust", c.root * CFrame.new(0, 0.3, 0), Vector3.new(3, 0.2, 3), 0.8, if now > 0.98 then 2 * (1 - Ease.at(now, 1.1, 1.5)) else 0.6)
		end
	end)
end
