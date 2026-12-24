--!strict
-- Paper Flock: folded birds that circle an old lectern. A hit one bursts into scraps and ink, and folds itself again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local PAPER, INK, PALE = Color3.fromHex("FBF4E2"), Color3.fromHex("2B2A4A"), Color3.fromHex("BFD8FF")
local BIRDS = 7

return function(s: Kit.Builder)
	s:palette({
		stone = "6B6874", stoneTop = "8E8B97", stoneDeep = "45434E", wood = "4C352A", gold = "D2A046", cover = "2E3F6E", page = "F6EFDC", pageEdge = "D8CBA8",
		paper = "FBF4E2", fold = "D5DCEB", foldDeep = "A9B4CC", beak = "E2B04A", ink = "2B2A4A", glow = "BFD8FF",
	})
	-- the lectern
	s:cyl("Root", 4, 0.6, { 0, 0.3, 0 }, "stoneDeep", { mat = "stone" })
	s:cyl("Root", 3.1, 0.5, { 0, 0.8, 0 }, "stone", { mat = "stone" })
	s:soft("Root", { 1.2, 2.7, 1.2 }, { 0, 2.2, 0 }, "stone", 0.3, { mat = "stone" })
	s:box("Root", { 1.6, 0.35, 1.6 }, { 0, 1.4, 0 }, "gold", { mat = "metal", d = 2 })
	s:soft("Root", { 2.2, 0.5, 2 }, { 0, 3.6, 0 }, "stoneTop", 0.14, { mat = "stone" })
	s:bone("Book", "Root", { 0, 4.15, 0 }, { 16, 0, 0 })
	s:mirror(function(side)
		s:box("Book", { 1.75, 0.2, 2.3 }, { side * 0.86, -0.06, 0 }, "cover", { rot = { 0, 0, side * 9 } })
		s:box("Book", { 1.6, 0.34, 2.1 }, { side * 0.8, 0.16, 0 }, "page", { rot = { 0, 0, side * 9 } })
		for i = -1, 1 do
			s:box("Book", { 1.1, 0.04, 0.12 }, { side * 0.85, 0.36, i * 0.5 }, "ink", { rot = { 0, 0, side * 9 }, d = 3 })
		end
	end)
	s:ball("Book", { 2.2, 0.5, 1.5 }, { 0, 0.42, 0 }, "glow", { mat = "neon", a = 0.35, d = 2 })

	-- the birds hang on arms that nobody sees
	s:bone("Ring", "Root", { 0, 6.2, 0 })
	for i = 1, BIRDS do
		local a = i / BIRDS * 2 * math.pi
		local far = 2.9 + (i % 3) * 0.55
		local bird = "Bird" .. i
		s:bone(bird, "Ring", { math.sin(a) * far, ((i * 3) % 5 - 2) * 0.75, math.cos(a) * far }, { 0, math.deg(a) + 90, 12 })
		s:box(bird, { 0.4, 0.4, 1.35 }, { 0, 0.02, 0.05 }, "paper", { rot = { 0, 0, 45 } }) -- a folded body has edges
		s:tri(bird, { 0, 0.05, 0.2 }, { 0, 0.62, 1.35 }, { 0, 0, 1.0 }, 0.09, "fold") -- tail
		s:tri(bird, { 0, 0.05, -0.55 }, { 0, 0.72, -1.15 }, { 0, 0.05, -0.2 }, 0.1, "paper", { d = 2 }) -- neck
		s:box(bird, { 0.1, 0.12, 0.42 }, { 0, 0.62, -1.3 }, "beak", { rot = { -24, 0, 0 }, d = 3 })
		s:mirror(function(side, L)
			s:bone(bird .. L, bird, { side * 0.12, 0.12, 0 })
			s:tri(bird .. L, { 0, 0, -0.55 }, { side * 1.75, 0.12, 0.25 }, { 0, 0, 0.5 }, 0.08, "paper")
			s:tri(bird .. L, { side * 0.85, 0.08, -0.12 }, { side * 1.75, 0.13, 0.25 }, { side * 0.75, 0.07, 0.45 }, 0.1, "foldDeep", { d = 3 })
		end)
	end
	s:socket("Hand", "Ring")

	-- ───── animation ─────
	local flap = {}
	for i = 1, BIRDS do
		local beat = 0.5 -- a whole number of beats fits into every clip
		for _, side in { { "L", -1 }, { "R", 1 } } do
			table.insert(flap, { `Bird{i}{side[1]}`, "rz", 34 * (side[2] :: number), beat, i * 0.13 })
		end
		table.insert(flap, { `Bird{i}`, "y", 0.35, 2, i * 0.29 })
	end
	s:clip("idle", { length = 8, loop = true, keys = { Ring = { { 0, 0, 0, 0 }, { 8, 0, -360, 0, e = "lin" } } }, waves = flap })
	-- the flock jumps apart and closes again
	local apart, storm = {}, {}
	for i = 1, BIRDS do
		local out = 0.8 + (i % 3) * 0.5
		apart["Bird" .. i] = { { 0, 0, 0, 0 }, { 0.12, 0, 0, -26, x = out, y = 0.6 + (i % 2) * 0.5, e = "out" }, { 0.8, 0, 0, 0 } }
		storm["Bird" .. i] = { { 0, 0, 0, 0 }, { 0.2, 20, 60, -40, x = out * 2.1, y = 2.4 + (i % 3) * 0.9, e = "out" }, { 0.8, -20, 200, 30, x = out * 1.6, y = 3.4 }, { 1.7, 0, 360, 0 } }
	end
	storm.Book = { { 0, 0, 0, 0 }, { 0.1, -14, 0, 0, y = 0.4, e = "out" }, { 0.5, 6, 0, 0 }, { 1.7, 0, 0, 0 } }
	s:clip("hit", { length = 0.8, keys = apart })
	s:clip("big", { length = 1.7, keys = storm })
	s:clip("appear", { length = 1, keys = { Ring = { { 0, 0, 0, 0, y = -2.4 }, { 1, 0, 0, 0, e = "back" } } } })

	-- scraps, and drops of ink that fall back into the book
	local function scraps(d: any, at: Vector3, since: number, n: number, life: number, wide: number)
		for i = 1, if d.low then n // 2 else n do
			local a, up, own = Ease.rand(i * 1.7) * 6.28, Ease.rand(i * 2.9 + 4), life * (0.6 + 0.4 * Ease.rand(i * 0.77))
			local x = since / own
			if x < 1 then
				local out = wide * (0.35 + 0.65 * Ease.rand(i * 3.1)) * Ease.outCubic(x)
				local sail = math.sin(since * 5 + i * 2) * 0.6
				local spot = at + Vector3.new(math.sin(a) * out + sail, (up - 0.2) * wide * 0.7 * Ease.outCubic(x) - 3.4 * x * x, math.cos(a) * out)
				local size = 0.34 + 0.4 * up
				d:box(CFrame.new(spot) * CFrame.Angles(since * (3 + 4 * up) + i, since * 2.5, i), Vector3.new(size, 0.03, size * 1.4), PAPER, 1 - x ^ 4, "smooth")
			end
		end
	end
	s:aura(function(d, t, c)
		local ring: CFrame = c.bone("Ring")
		local book: CFrame = c.bone("Book")
		d:motes(book * CFrame.new(0, 0.4, 0), t, { n = 5, radius = 1, height = 2.4, color = PALE, size = 0.14, period = 2.2 })
		local small: number? = c.clip("hit")
		if small then
			local at = ring * CFrame.new(0, 0.3, 0)
			scraps(d, at.Position, small, 9, 0.9, 4.5)
			d:sparks(at, small, { n = 6, seed = 5, color = INK, speed = 11, gravity = 34, size = 0.26, long = 2, life = 0.7, mat = "smooth", from = 2 })
		end
		local big: number? = c.clip("big")
		if big then
			scraps(d, ring.Position, big, 24, 1.6, 9)
			d:light(ring, PALE, 22, 1.4 * (1 - Ease.at(big, 0, 0.8)))
			local x = Ease.at(big, 0, 0.7)
			if x > 0 and x < 1 then
				d:ring(ring, 3 + 5 * Ease.outCubic(x), 0.4 * (1 - x), PALE, 1 - x)
			end
		end
	end)
end
