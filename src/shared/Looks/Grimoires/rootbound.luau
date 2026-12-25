--!strict
-- Rootbound: a flower pot that opens down the middle, with a small round tree growing out of the spine.
-- Habit: the tree bends over to read its own pages, a little to the left, a little to the right, then stands up again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Sketch = require(script.Parent.Shared.Sketch)
local Ease = Kit.Ease

local LIME, PALE, LEAF, PETAL = Color3.fromHex("B6DE4A"), Color3.fromHex("EEFFB0"), Color3.fromHex("6FA83A"), Color3.fromHex("FFD94A")
-- the crown: x, y, z and width of every ball of leaves. The last two come at level 15
local PUFFS = { { 0, 1.3, 0, 1.06 }, { -0.56, 1.02, 0.03, 0.8 }, { 0.58, 1.06, -0.02, 0.82 }, { -0.3, 1.62, 0.06, 0.74 }, { 0.36, 1.66, 0.02, 0.78 }, { -0.92, 1.36, 0.02, 0.62 }, { 0.98, 1.42, 0, 0.64 } }

local INK, BLOOM, LINE, EARTH, GLOW = Color3.fromHex("7E8A78"), Color3.fromHex("E8A03C"), Color3.fromHex("6E5A36"), Color3.fromHex("4E3A26"), Color3.fromHex("3C5A1C")

-- ───── what the pages show ─────
-- 1: roots climb the sword of somebody who never came back, and light runs up in them
local function sworn(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	l:line(-0.95 * k, -0.98, 0.95 * k, -0.98, 0.17, EARTH)
	for i = -1, 1, 2 do
		l:petal(i * 0.2, -0.94, 0.7 * k, 0.24, if i > 0 then 8 else 172, EARTH, 1, 0.004)
	end
	Sketch.sword(l, 0, 0.5, 1.46, -90, INK, LINE, PALE, k)
	for side = -1, 1, 2 do
		local points = {}
		for j = 0, 9 do
			local u = j / 9
			points[j + 1] = { side * math.cos(u * 8.4) * (0.34 - u * 0.12), -0.96 + u * 1.6 }
		end
		l:trace(points, 0.1, LEAF, k, 1, if side > 0 then 0.04 else 0.006)
		local x = (t * 0.45 + (side + 1) * 0.25) % 1
		l:part(points, x * 1.4 - 0.4, x * 1.4, 0.06, LIME, k, 0.056, "neon")
	end
	-- the helm lies on the other page. Two lights look out of it
	r:arc(0, 0.12, 0.62, 0, 180, 7, 0.17, INK, k)
	for _, side in { 1, -1 } do
		r:trace({ { side * 0.62, 0.12 }, { side * 0.6, -0.4 }, { side * 0.3, -0.78 } }, 0.17, INK, k)
		local glow = 0.7 + 0.3 * math.sin(t * 2.1)
		r:line(side * 0.12, 0.0, side * 0.42, 0.1, 0.12, LIME, k * glow, 0.03, "neon")
		r:line(side * 0.09, -0.12, side * 0.09, -0.66, 0.05, LINE, k)
		r:line(side * 0.25, -0.16, side * 0.24, -0.52, 0.05, LINE, k)
	end
	r:line(0, 0.74, 0, 0.16, 0.12, LINE, k, 0.02)
	r:petal(0.02, 0.72, 0.62 * k, 0.2, 62 + 5 * math.sin(t * 1.7), LEAF, 1, 0.01)
	r:petal(0, 0.72, 0.54 * k, 0.18, 106 + 5 * math.sin(t * 1.7 + 1), LEAF, 1, 0.012)
	r:trace({ { -0.96, -0.98 }, { -0.7, -0.62 }, { -0.74, -0.1 }, { -0.44, 0.3 }, { -0.36, 0.62 } }, 0.1, LEAF, k, 1, 0.036)
	r:trace({ { 0.96, -0.98 }, { 0.6, -0.86 }, { 0.36, -0.6 }, { 0.56, -0.24 } }, 0.09, LEAF, k, 1, 0.036)
end
-- 2: a tree of light grows branch by branch, and its heart beats on the other page
-- the boughs leave the trunk one above the other, never as a fork, so a half-drawn tree is still a tree
local LIMBS: { { number } } = {
	{ 0, -1.0, 0.04, -0.5, 0, 0.2 }, { 0.02, -0.64, -0.5, -0.28, 0.4, 0.12 }, { 0.04, -0.5, -0.06, 0.02, 0.6, 0.17 }, { 0, -0.3, 0.5, 0.06, 0.9, 0.12 },
	{ -0.06, 0.02, 0.1, 0.5, 1.2, 0.13 }, { -0.06, 0.02, -0.42, 0.34, 1.4, 0.1 }, { -0.5, -0.28, -0.88, -0.18, 2, 0.08 }, { -0.5, -0.28, -0.7, 0.14, 2, 0.08 },
	{ 0.5, 0.06, 0.88, 0.08, 2, 0.08 }, { 0.5, 0.06, 0.64, 0.5, 2, 0.08 }, { -0.42, 0.34, -0.66, 0.72, 2, 0.08 }, { -0.42, 0.34, -0.2, 0.84, 2, 0.07 },
	{ 0.1, 0.5, 0.38, 0.86, 2, 0.08 }, { 0.1, 0.5, 0.02, 1.02, 2, 0.08 },
}
local function heartwood(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local beat = math.max(0, math.sin(t * 3)) ^ 6
	for i, b in LIMBS do
		local go = math.clamp(k * 3.4 - b[5], 0, 1)
		if go > 0 then
			local sway = b[5] * 0.03 * math.sin(t * 1.4 + b[1] * 2)
			local x1, y1 = b[1] + (b[3] - b[1]) * go + sway, b[2] + (b[4] - b[2]) * go
			l:line(b[1], b[2], x1, y1, b[6], LINE)
			l:line(b[1], b[2], x1, y1, b[6] * 0.42, LIME, 0.35 + 0.65 * math.clamp(1 - math.abs((t * 0.95) % 1.05 * 3 - b[5]), 0, 1), 0.026, "neon")
			if b[5] == 2 and go > 0.9 then
				l:petal(x1, y1, 0.3, 0.17, 60 + i * 47, LEAF, 1, 0.03)
				l:petal(x1, y1, 0.26, 0.15, 150 + i * 47, LEAF, 1, 0.034)
			end
		end
	end
	for i = -1, 1 do
		l:trace({ { 0, -0.98 }, { i * 0.3 + 0.1, -1.1 }, { i * 0.74, -1.02 } }, 0.09, LINE, k)
	end
	-- the heart, held by roots
	for i = 1, 8 do
		local a = i * 45 + 10
		local c, n = Sketch.way(a)
		local c2, n2 = Sketch.way(a + 26)
		r:trace({ { c * 0.3, n * 0.3 }, { c * 0.58, n * 0.58 }, { c2 * 0.92, n2 * 0.98 } }, 0.1, LINE, k)
		local x = (t * 0.95 + 0.4) % 1.05
		r:part({ { c * 0.3, n * 0.3 }, { c * 0.58, n * 0.58 }, { c2 * 0.92, n2 * 0.98 } }, x - 0.3, x + 0.1, 0.05, LIME, k, 0.03, "neon")
	end
	r:oval(0, 0, (0.7 + 0.12 * beat) * k, (0.86 + 0.14 * beat) * k, 0, EARTH, 1, 0.03)
	r:petal(0, -0.3 * k, (0.66 + 0.1 * beat) * k, 0.4 * k, 90, LEAF, 1, 0.044)
	r:petal(0, -0.2 * k, (0.44 + 0.12 * beat) * k, 0.2 * k, 90, PALE, 1, 0.06, "neon")
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local color = if rank >= 4 then PETAL else LEAF
	p:petal(x, y, 0.64, 0.28, if out > 0 then 180 else 0, color)
	p:petal(x, y, 0.64, 0.28, -90 * up, color)
	p:oval(x - out * 0.08, y - up * 0.08, 0.24, 0.24, 0, BLOOM, 1, 0.03)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	local cf = at * CFrame.Angles(math.sin(t * 2 + i) * 0.6, 0, i + math.sin(t * 1.7 + i) * 0.9)
	d:ball(cf, Vector3.new(w * 0.5, w * 0.95, 0.06), if i % 2 == 0 then BLOOM else PETAL, a, "smooth")
	d:ball(cf * CFrame.new(0, -w * 0.36, 0.02), w * 0.2, LIME, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local fine = rank >= 4
	local puffs = if rank >= 3 then 7 else 5
	s:palette({
		clay = if fine then "5E6470" else "524A43", clayPale = if fine then "767C88" else "675D53", clayDeep = if fine then "444954" else "38322D", paint = if fine then "F0B040" else "8A7A5C", can = if fine then "3A5E8A" else "2E4A2A", canPale = "A4CC46", label = "6A5A40", gold = "D9A23C", gilt = if rank >= 3 then "FFC04A" elseif rank >= 1 then "E0A84A" else "A89A6A",
		soil = "2A1D15", soilPale = "3E2C20", bark = "46342A", barkPale = "65503C", root = "57432F", leaf = "3F6B2A", leafMid = "527F34", leafDeep = "274A1E", leafPale = if fine then "F2C85A" else "8FBF4A", petal = "F2B84A", heart = "FFE9B0", fruit = "FFB43C",
		page = "1D2516", pageEdge = "566238", pageLine = "6E8E3A", ink = "43752F",
	})
	local b = Binding.new(s, { w = 1.96, thick = 0.56, pw = 1.42, ph = 1.86, py = -0.1, lean = 18, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 5 })

	-- how far the round belly of the pot stands out at a spot
	local function skin(x: number, y: number): number
		local k = 1 - ((x - 0.84) / 0.78) ^ 2 - ((y + 0.16) / 0.9) ^ 2
		return if k > 0 then math.max(0.18, 0.1 + 0.2 * math.sqrt(k)) else 0.18
	end
	b:both(function(p, side)
		-- half a pot: straight at the spine, leaning out toward the rim
		p:plate(0.0, -1.16, 1.44, 0.84, 0.09, 0.18, "clay")
		p:corner({ 1.44, 0.84 }, { 1.92, 0.84 }, { 1.44, -1.16 }, 0.09, 0.18, "clay")
		p:oval(0.06, -0.16, 1.62, -0.16, 1.8, 0.1, 0.4, "clay")
		p:plate(-0.02, 0.8, 1.98, 1.14, 0.1, 0.34, "clayPale")
		p:rod(1.98, 0.8, 1.98, 1.14, 0.34, 0.1, "clayPale")
		p:plate(-0.02, 1.1, 2.02, 1.21, 0.1, 0.42, "clay")
		p:plate(-0.01, -1.32, 1.5, -1.12, 0.1, 0.32, "clayDeep")
		-- painted teeth on the rim
		for i = 0, 5 do
			p:corner({ 0.12 + i * 0.32, 0.84 }, { 0.38 + i * 0.32, 0.84 }, { 0.12 + i * 0.32, 1.06 }, 0.27, 0.03, "paint", { d = 2, shadow = false, line = false })
		end
		-- earth, with a few blades of grass
		for i, m in { { 0.36, 0.82 }, { 1.0, 0.78 }, { 1.58, 0.7 } } do
			p:oval(m[1] - m[2] / 2, 1.18, m[1] + m[2] / 2, 1.2, 0.3, -0.04, 0.5, if i == 2 then "soilPale" else "soil", { mat = "sand", d = if i == 2 then 2 else 1 })
		end
		p:oval(1.24, 1.2, 1.12, 1.6, 0.11, -0.02, 0.09, "leafMid", { d = 2, shadow = false })
		p:oval(1.28, 1.2, 1.44, 1.54, 0.1, 0.0, 0.09, "leaf", { d = 2, shadow = false })
		-- roots have found a way out and around
		p:vine({ { 0.02, -1.0, 0.24, 0.2 }, { 0.5, -0.94, 0.34, 0.17 }, { 1.06, -0.98, 0.32, 0.13 }, { 1.5, -0.62, 0.26, 0.08 } }, 5, "root", { mat = "wood" })
		p:vine({ { 0.04, 0.72, 0.28, 0.17 }, { 0.3, 0.4, 0.34, 0.14 }, { 0.24, -0.1, 0.36, 0.11 }, { 0.42, -0.5, 0.36, 0.06 } }, 5, "root", { mat = "wood", d = 2 })
		if side == 1 then
			-- a painted watering can
			local z = 0.3
			p:disc(1.0, -0.1, 0.98, z - 0.02, 0.07, if fine then "clayPale" else "paint")
			p:plate(0.78, -0.32, 1.1, 0.02, z + 0.02, 0.06, "can", { shadow = false })
			p:bar(1.08, -0.24, 1.32, 0.12, 0.09, z + 0.02, 0.06, "can", { shadow = false })
			p:bar(1.23, 0.16, 1.39, 0.06, 0.08, z + 0.03, 0.06, "canPale", { shadow = false, d = 2 })
			p:arc(0.77, -0.15, 0.16, 90, 270, 3, 0.06, z + 0.02, 0.06, "can", { shadow = false, d = 2 })
			for i, q in { { 1.36, -0.04 }, { 1.27, -0.14 }, { 1.37, -0.22 } } do
				p:oval(q[1], q[2], q[1] + 0.02, q[2] - 0.1, 0.05, z + 0.03, 0.04, if rank >= 2 then "petal" else "canPale", { d = if i == 1 then 2 else 3, shadow = false, line = false, mat = if rank >= 2 then "neon" else "smooth" })
			end
			-- the label says what to do and nobody does it
			p:bar(1.6, 0.98, 1.72, 1.74, 0.34, 0.31, 0.05, "label", { mat = "wood" })
			p:bar(1.57, 1.56, 1.8, 1.52, 0.045, 0.345, 0.02, "soil", { d = 2, shadow = false, line = false })
			p:bar(1.55, 1.42, 1.72, 1.39, 0.045, 0.345, 0.02, "soil", { d = 2, shadow = false, line = false })
		else
			-- the week on the back: seven days, two of them wet
			for i = 0, 6 do
				local x = 0.5 + i * 0.16
				p:disc(x, -0.1, 0.12, skin(x, -0.1) + 0.0, 0.05, if i == 1 or i == 4 then "canPale" else "paint", { d = 2, shadow = false, line = false })
			end
		end
		if rank >= 1 then
			-- broken once, mended with gold
			local points = if side == 1 then { { 1.7, 0.78 }, { 1.52, 0.5 }, { 1.64, 0.26 }, { 1.42, -0.62 }, { 1.24, -0.82 }, { 1.3, -1.14 } } else { { 1.2, 0.78 }, { 1.36, 0.42 }, { 1.12, 0.14 }, { 1.34, -0.3 }, { 1.1, -0.66 }, { 1.2, -1.14 } }
			for i = 1, #points - 1 do
				local q, r = points[i], points[i + 1]
				local x, y = (q[1] + r[1]) / 2, (q[2] + r[2]) / 2
				p:bar(q[1], q[2], r[1], r[2], 0.06, skin(x, y) + 0.01, 0.06, "gold", { mat = "metal", shadow = false, d = if i % 2 == 1 then 1 else 2 })
			end
			p:bar(1.52, 0.5, 1.26, 0.4, 0.045, skin(1.4, 0.45) + 0.01, 0.05, "gold", { mat = "metal", shadow = false, d = 2 })
			p:plate(-0.02, 1.13, 2.05, 1.18, 0.1, 0.45, "gold", { mat = "metal" })
		end
	end)

	-- spine: the trunk starts here
	s:curve("Spine", { { 0, -1.24, 0.14, 0.52 }, { 0.06, -0.4, 0.2, 0.44 }, { -0.05, 0.3, 0.2, 0.44 }, { 0, 1.06, 0.12, 0.5 } }, 5, "bark", { mat = "wood" })
	s:curve("Spine", { { -0.2, -1.1, 0.3, 0.2 }, { 0.12, -0.3, 0.42, 0.16 }, { -0.08, 0.5, 0.4, 0.12 } }, 4, "barkPale", { mat = "wood", d = 2 })
	s:box("Spine", { 0.56, 1.9, 0.1 }, { 0, -0.1, 0.0 }, "soil")
	-- tied twice, just in case
	for _, y in { 0.62, -0.68 } do
		s:cyl("Spine", 0.56, 0.1, { 0, y, 0.18 }, "label", { mat = "cloth" })
		s:cyl("Spine", 0.55, 0.09, { 0, y + 0.13, 0.18 }, "label", { mat = "cloth", rot = { 6, 0, 9 }, d = 2 })
	end
	s:ball("Spine", { 0.2, 0.17, 0.17 }, { 0.12, 0.68, 0.44 }, "label", { mat = "cloth", d = 2, shadow = false })

	-- the tree
	s:bone("Tree", "Spine", { 0, 1.06, 0.1 })
	s:curve("Tree", { { 0, -0.12, 0, 0.42 }, { 0.1, 0.28, 0, 0.3 }, { -0.06, 0.62, 0, 0.26 }, { 0.03, 1.0, 0, 0.22 } }, 4, "bark", { mat = "wood" })
	s:tube("Tree", { { 0.02, 0.44, 0 }, { 0.4, 0.86, 0 } }, 0.15, 0.15, "bark", { mat = "wood", d = 2 })
	s:tube("Tree", { { 0, 0.38, 0 }, { -0.42, 0.8, 0 } }, 0.15, 0.15, "bark", { mat = "wood", d = 2 })
	for i = 1, puffs do
		local q = PUFFS[i]
		local name, w = "Puff" .. i, q[4]
		s:bone(name, "Tree", { q[1], q[2], q[3] })
		s:ball(name, { w * 1.36, w * 0.56, w * 1.14 }, nil, if i % 2 == 1 then "leafMid" else "leaf")
		s:ball(name, { w * 1.16, w * 0.4, w * 1.0 }, { 0, -w * 0.13, 0.02 }, "leafDeep", { d = 2, shadow = false })
		s:ball(name, { w * 0.8, w * 0.2, w * 0.6 }, { -w * 0.12, w * 0.2, -w * 0.12 }, "leafPale", { d = 2, shadow = false, line = false })
		if rank >= 2 then
			-- blossoms that stay
			local a = i * 2.2
			local at = { math.cos(a) * w * 0.34, w * (0.16 + 0.1 * (i % 3)), -w * 0.42 }
			s:ball(name, { 0.27, 0.25, 0.1 }, at, "petal", { d = 2, shadow = false, rot = { 0, 0, i * 30 } })
			s:ball(name, { 0.11, 0.11, 0.1 }, { at[1], at[2], at[3] - 0.03 }, "heart", { d = 2, shadow = false, line = false, mat = "neon" })
		end
	end
	if rank >= 3 then
		-- fruit that lights the pages
		for i, q in { { -0.72, 0.72, -0.2 }, { 0.8, 0.76, -0.16 }, { 0.1, 0.84, -0.44 } } do
			local name = "Fruit" .. i
			s:bone(name, "Tree", { q[1], q[2], q[3] })
			s:cyl(name, 0.04, 0.24, { 0, -0.1, 0 }, "bark", { d = 2, shadow = false })
			s:ball(name, { 0.32, 0.34, 0.32 }, { 0, -0.34, 0 }, "fruit", { mat = "neon", shadow = false })
			s:cyl(name, 0.16, 0.06, { 0, -0.18, 0 }, "gold", { mat = "metal", d = 2 })
			s:sway({ name }, { stiff = 34, damp = 2.6, lift = 30, wind = 8 })
		end
	end

	-- roots hang out of the hole in the pot
	s:bone("Under", "Spine", { 0, -1.24, 0.1 })
	for k, r in { { 0, 5, 0 }, { -0.2, 4, -26 }, { 0.2, 4, 24 } } do
		local root = s:chain("Root" .. k .. "_", "Under", r[2], { r[1], 0, 0 }, { 0, -0.25, 0 }, { 0, 0, r[3] })
		for i, bone in root do
			local w = 0.2 - i * 0.028
			s:ball(bone, { w, 0.36, w }, { 0, -0.12, 0 }, if k == 1 then "bark" else "root", { shadow = false, d = if k == 1 then 1 else 2 })
		end
		s:sway(root, { stiff = 54, damp = 6, lift = 46, wind = 6 })
	end

	-- ───── animation ─────
	-- spark: x life (blossoms open), y ring (0 to 1), z flying earth
	-- bow: the tree bends over its pages. lean: to the side. grow: above 0 the crown swells, below 0 it goes back into the pot
	local function tree(o: any, bow: number?, lean: number?, grow: number?): any
		local g, open = grow or 0, o.open
		o.Tree = b:mid(open, { -(bow or 0), 0, lean or 0, y = math.min(g, 0) * 1.35 })
		o.Under = b:mid(open, { y = o.roots or 0 })
		for i = 1, puffs do
			local q = PUFFS[i]
			if g >= 0 then
				o["Puff" .. i] = { 0, 0, 0, x = q[1] * 0.3 * g, y = (q[2] - 1) * 0.36 * g + 0.12 * g, z = q[3] * g }
			else
				o["Puff" .. i] = { 0, 0, 0, x = q[1] * 0.75 * g, y = (q[2] - 0.7) * 0.8 * g, z = 0 }
			end
		end
		return o
	end
	local function shut(o: any, grow: number?): any
		o.open = o.open or 0
		return tree(o, 0, o.lean, grow)
	end
	local waves: { { any } } = { { "Book", "y", 0.09, 3 }, { "Book", "rz", 2, 6 }, { "CoverF", "ry", 3, 3, 0.1 }, { "CoverB", "ry", -3, 3, 0.1 }, { "Tree", "rz", 3, 3, 0.2 } }
	local still: { { any } } = { { "Book", "y", 0.07, 3 }, { "Book", "ry", 5, 6 }, { "Tree", "rz", 5, 3 } }
	for i = 1, puffs do
		for _, list in { waves, still } do
			table.insert(list, { "Puff" .. i, "y", 0.045, 1.5, i * 0.17 })
			table.insert(list, { "Puff" .. i, "x", 0.03, 3, i * 0.23 })
		end
	end
	b:film("idle", { length = 6, loop = true, cues = { { 4.1, "leaves" } }, waves = b:flutter(2.5, 2, waves) }, Ink.turning(b, 6, {
		{ 0, tree({ pitch = 10 }) }, { 0.7, tree({ pitch = 10 }) }, { 1.5, tree({ pitch = 13 }, 34, 9) }, { 2.4, tree({ pitch = 13 }, 36, 9) }, { 3.0, tree({ pitch = 13 }, 36, -11) }, { 3.9, tree({ pitch = 13 }, 34, -11) }, { 4.5, tree({ pitch = 9 }, -9, 2), e = "smooth" }, { 5.0, tree({ pitch = 10 }, 3, -1) }, { 6, tree({ pitch = 10 }) },
	}, { { 0.4, 1, 0.8 }, { 4.7, 1, 0.8 } }))
	b:film("rest", { length = 6, loop = true, waves = still }, { { 0, shut({}) }, { 2.4, shut({}) }, { 2.7, shut({ y = 0.06, lean = 9 }), e = "out" }, { 3.0, shut({ lean = -9 }), e = "smooth" }, { 3.3, shut({ lean = 5 }) }, { 3.7, shut({}) }, { 6, shut({}) } })
	-- an empty pot lands. Nothing. Then the tree remembers
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, shut({ y = 3.4, yaw = -140, roll = 30 }, -1) }, { 0.34, shut({ y = -0.5, yaw = 0, roll = 0 }, -1), e = "fall" }, { 0.44, shut({ y = -0.3, roll = -5, spark = { 0, 0, 1 } }, -1), e = "out" }, { 0.56, shut({ y = -0.4, roll = 3 }, -1), e = "in" }, { 0.66, shut({ y = -0.44, spark = { 0.4, 0, 0 } }, -1) },
		{ 0.88, shut({ y = 0.1, spark = { 1.6, 0.1, 1.4 } }, 0.5), e = "back" }, { 1.08, tree({ open = 1.14, y = 0.12, pitch = 4, spark = { 1.2, 0.6, 0.6 } }, -8, 0, 0.2), e = "back" }, { 1.35, tree({ open = 1, pitch = 10, spark = { 0, 1, 0 } }), e = "smooth" },
	})
	-- the tree throws, like an arm
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, tree({ open = 1, pitch = 10 }) }, { 0.07, tree({ open = 1.04, pitch = 18, y = 0.06 }, -28), e = "out" }, { 0.15, tree({ open = 0.92, pitch = -4, z = -0.14, spark = { 0.9, 0, 0.6 } }, 58), e = "in" }, { 0.27, tree({ open = 1.04, pitch = 12, spark = { 0.4, 0, 0 } }, -10), e = "out" }, { 0.42, tree({ open = 1, pitch = 10 }), e = "smooth" },
	})
	-- hops and drives its roots into the ground
	b:film("skill1", { length = 1.0, hit = 0.42, fade = 0.05 }, {
		{ 0, tree({ open = 1, pitch = 10 }) }, { 0.22, tree({ open = 0.9, pitch = 14, y = 0.9, roots = 0.3 }, 14, 0, -0.2), e = "out" }, { 0.28, tree({ open = 0.9, pitch = 14, y = 0.95, roots = 0.3 }, 14, 0, -0.2) }, { 0.41, tree({ open = 1.14, pitch = 0, y = -0.7, roots = -0.7, spark = { 1.7, 0, 2 } }, -12, 0, 0.3), e = "fall" }, { 0.6, tree({ open = 1.06, y = -0.55, roots = -0.6, spark = { 1.2, 0.4, 0.8 } }, 8, 0, 0.1), e = "out" }, { 1.0, tree({ open = 1, pitch = 10, spark = { 0, 1, 0 } }), e = "smooth" },
	})
	-- shakes its crown until things fall out of it
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, tree({ open = 1, pitch = 10 }) }, { 0.14, tree({ open = 1, y = 0.1, roll = 5 }, 0, 26, 0.1), e = "out" }, { 0.28, tree({ open = 1, y = 0.2, roll = -7, spark = { 0.8, 0, 0.8 } }, 0, -34, 0.2), e = "smooth" }, { 0.42, tree({ open = 1.06, y = 0.3, roll = 8, spark = { 1.6, 0, 1.6 } }, 0, 38, 0.35), e = "smooth" }, { 0.56, tree({ open = 1.06, y = 0.32, roll = -8, spark = { 1.6, 0, 1.6 } }, 0, -38, 0.35), e = "smooth" },
		{ 0.7, tree({ open = 1.06, y = 0.32, roll = 7, spark = { 1.6, 0.1, 1.6 } }, 0, 34, 0.35), e = "smooth" }, { 0.84, tree({ open = 1.04, y = 0.26, roll = -5, spark = { 1.2, 0.4, 1 } }, 0, -26, 0.25), e = "smooth" }, { 1.02, tree({ open = 1, y = 0.1, roll = 2, spark = { 0.6, 0.8, 0.2 } }, 0, 14, 0.1), e = "smooth" }, { 1.4, tree({ open = 1, pitch = 10, spark = { 0, 1, 0 } }), e = "smooth" },
	})
	-- pulls itself into the pot. The pot shakes. Then there is a great deal of tree
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.46 }, {
		{ 0, tree({ open = 1, pitch = 10 }) }, { 0.28, shut({ y = -0.3, spark = { 0.6, 0, 0.6 } }, -1), e = "in" }, { 0.5, shut({ y = -0.3, roll = 3, spark = { 0.8, 0, 0.2 } }, -1) }, { 0.62, shut({ y = -0.26, roll = -4, spark = { 1, 0, 0.6 } }, -1) }, { 0.74, shut({ y = -0.22, roll = 6, spark = { 1.2, 0, 0.6 } }, -0.95) }, { 0.86, shut({ y = -0.18, roll = -7, spark = { 1.4, 0, 1 } }, -1) }, { 0.98, shut({ y = -0.1, roll = 8, spark = { 1.6, 0, 1 } }, -0.95) },
		{ 1.2, shut({ y = -0.6, roll = 0, spark = { 2, 0, 0.4 } }, -1), e = "in" }, { 1.46, tree({ open = 1.32, y = 0.4, pitch = 4, roots = -0.5, spark = { 3.4, 0.05, 3 } }, -12, 0, 1.4), e = "back" }, { 1.74, tree({ open = 1.2, y = 0.34, pitch = -10, roots = -0.4, spark = { 3.2, 0.4, 1.6 } }, 30, 0, 1.2), e = "in" }, { 2.05, tree({ open = 1.12, y = 0.2, pitch = 4, spark = { 2, 0.9, 0.4 } }, -8, 0, 0.6) }, { 2.5, tree({ open = 1, pitch = 10, spark = { 0, 1, 0 } }), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, tree({ open = 1, pitch = 10 }) }, { 0.32, tree({ open = 0.4, y = -0.6, pitch = 12, spark = { 0.8, 0, 0.4 } }, 10, 0, -0.8), e = "in" }, { 0.78, tree({ open = 1.26, y = 0.7, pitch = 0, roots = -0.5, spark = { 2.4, 0.1, 2.4 } }, -12, 0, 1.6), e = "back" }, { 1.3, tree({ open = 1.18, y = 0.8, pitch = 4, roots = -0.5, spark = { 2.8, 0.85, 0.8 } }, 8, 6, 1.35) }, { 1.9, tree({ open = 1.22, y = 0.88, pitch = 2, roots = -0.5, spark = { 3.1, 1, 0.8 } }, 2, -6, 1.5) }, { 2.5, tree({ open = 1.2, y = 0.92, pitch = 3, roots = -0.5, spark = { 3.2, 1, 0.8 } }, 4, 2, 1.45) },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, { { 0, tree({ open = 1, pitch = 10 }) }, { 0.16, tree({ open = 1.08, y = 0.1, pitch = 12 }, 30), e = "out" }, { 0.42, shut({ y = -0.1, spark = { 0.2, 0, 0.6 } }, -0.25), e = "in" }, { 0.56, shut({ y = 0.04, lean = -6 }, 0.12), e = "back" }, { 0.7, shut({}), e = "smooth" } })

	-- ───── aura: falling leaves, blossoms that open for magic, and roots of light ─────
	s:aura(function(d, t, c)
		local life, ring, dirt = Binding.drive(c)
		Ink.show(b, d, t, c, { sworn, heartwood }, { rank = rank, corner = corner, sign = sign, hot = life, shine = GLOW, words = LINE, frame = EARTH })
		local power = c.power
		local spine, crown = c.bone("Spine"), c.bone("Puff1")
		-- a leaf lets go now and then
		for i = 1, if d.low then 2 else 4 + rank do
			local x = (t * 0.2 + i * 0.371) % 1
			local a = i * 2.4 + math.floor(t * 0.2 + i * 0.371) * 1.7
			local at = crown.Position + Vector3.new(math.cos(a) * 0.8 + math.sin(x * 11 + i) * 0.4, 0.1 - x * 3.6, math.sin(a) * 0.8)
			d:ball(CFrame.new(at) * CFrame.Angles(math.sin(x * 11 + i) * 0.8, a, math.cos(x * 11 + i) * 0.8), Vector3.new(0.26, 0.045, 0.14), if fine and i % 2 == 0 then PETAL else LEAF, math.min(1, x * 8) * math.min(1, (1 - x) * 5) * power, "smooth")
		end
		-- blossoms
		local bloom = math.clamp(life * 0.75, 0, 1.25)
		if bloom > 0.05 then
			for i = 1, if d.low then 5 else 12 do
				local k = (i - 1) % puffs + 1
				local puff = c.bone("Puff" .. k)
				local w = PUFFS[k][4]
				local a, u = i * 2.39996, math.cos(i * 1.7)
				local flat = math.sqrt(1 - u * u * 0.8)
				local dir = Vector3.new(math.cos(a) * flat, u * 0.8 + 0.1, -math.abs(math.sin(a)) * flat * 0.9 - 0.1).Unit
				local at = puff.Position + puff:VectorToWorldSpace(dir) * w * 0.53
				local size = 0.3 * bloom * (1 + 0.1 * math.sin(t * 6 + i))
				d:ball(at, size, PETAL, 0.9 * power, "smooth")
				d:ball(at + puff:VectorToWorldSpace(dir) * size * 0.3, size * 0.5, PALE, power)
			end
		end
		-- more tree than there is tree
		local more = math.clamp((life - 1.3) / 1.4, 0, 1)
		if more > 0.05 then
			for i = 1, if d.low then 4 else 8 do
				local a = i * 0.785 + 0.2
				local w = (0.8 + 0.24 * Ease.rand(i * 3.3)) * more
				d:ball(crown.Position + Vector3.new(math.cos(a) * 1.05 * more, 0.15 + math.sin(i * 2.1) * 0.3 + 0.04 * math.sin(t * 3 + i), math.sin(a) * 0.7 * more), Vector3.new(w * 1.1, w * 0.95, w), if i % 2 == 0 then LEAF else Color3.fromHex("85BE45"), power, "smooth")
			end
		end
		-- roots of light reach down and out
		local reach = math.clamp(life - 1, 0, 2)
		if reach > 0.05 then
			local foot = c.bone("Under").Position - Vector3.new(0, 0.4, 0)
			for i = 1, if d.low then 4 else 8 do
				local a = i * 0.785 + 0.3
				local points = {}
				for k = 0, 6 do
					local u = k / 6 * math.min(1, reach)
					points[k + 1] = foot + Vector3.new(math.cos(a + math.sin(u * 5 + i) * 0.25) * u * 2.6, -1.5 * Ease.outQuad(u) + math.sin(u * 9 + t * 2 + i) * 0.06, math.sin(a + math.sin(u * 5 + i) * 0.25) * u * 2.6)
				end
				d:path(points, 0.12, 0.02, if i % 2 == 0 then LIME else PALE, 0.95 * power, 0.5 * power)
			end
		end
		if dirt > 0.05 then
			d:sparks(spine * CFrame.new(0, -1.2, 0), (t * 2) % 1 * 0.6, { n = math.floor(4 + 5 * dirt), seed = math.floor(t * 2), color = Color3.fromHex("7A5238"), color2 = LEAF, speed = 3.4 + 2.4 * dirt, spread = 0.8, gravity = 20, size = 0.2, life = 0.6, mat = "smooth", kind = "ball" })
		end
		d:motes(spine * CFrame.new(0, -0.6, 0), t, { n = 5 + rank * 2, radius = 1.7, height = 3.6, color = PALE, size = 0.11, period = 3, alpha = power })
		if fine then
			-- petals ride a ring
			for i = 1, if d.low then 5 else 12 do
				local a = t * 0.7 + i * 0.5236
				local at = spine.Position + Vector3.new(math.cos(a) * 2.5, 0.2 + math.sin(t * 1.5 + i * 1.3) * 0.28, math.sin(a) * 2.5)
				d:ball(CFrame.new(at) * CFrame.Angles(t + i, -a, 0.6), Vector3.new(0.3, 0.06, 0.17), if i % 3 == 0 then PALE else PETAL, 0.95 * power)
			end
		end
		if rank >= 3 then
			d:light(c.bone("Fruit3") * CFrame.new(0, -0.3, -0.6), PETAL, 5, 0.14 * power)
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), ring, 2.8, LIME, PALE)
		Binding.seal(d, spine * CFrame.new(0, 0.3, 0.95), 2.7, t * 0.5, math.clamp((life - 1.9) / 1.1, 0, 1), LEAF, PALE, 5)
		Binding.glow(d, c, LIME, life + 0.2, power)
	end)
end
