--!strict
-- Paperwood: the oldest forest of the kingdom. The warden of paper wrote every beast that ever lived into one book, and in the
-- war it opened by itself. It took eight nails as big as towers to shut it. Something inside still knocks.
local Kit = require(script.Parent.Kit)
local Land = require(script.Parent.Land)
local Plot = require(script.Parent.Lands.paperwood)
local Realm = require(script.Parent.Realm)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
local Wild = require(script.Parent.Wild)
type W = Kit.Kit

local sin, cos, rad, abs, min = math.sin, math.cos, math.rad, math.abs, math.min

local function under(x: number, z: number): number
	return (Plot.at(x, z))
end

-- ───────────── small things ─────────────
-- a stack of stone books, n of them
local function tomes(w: W, n: number, wide: number)
	local y = -0.4
	for k = 1, n do
		local s, high = wide * w:rand(0.84, 1.06), w:rand(1.7, 2.5)
		w:put(0, y, 0, w:rand(-16, 16), function()
			w:on(s, high, s * 1.24, 0, 0, 0, if k % 2 == 0 then "stoneB" else "coverStone")
			w:on(s * 0.92, high * 0.62, s * 1.27, s * 0.06, high * 0.19, 0, "pages", { tint = -0.14 })
			w:fine(function()
				w:on(s * 0.1, high * 1.04, s * 1.26, -s * 0.47, -high * 0.02, 0, "bronzeB")
			end)
		end)
		y += high
	end
	return y
end

-- candles that somebody still lights. dim = they give no light of their own
local function candles(w: W, r: number, n: number, dim: boolean?)
	for k = 1, n do
		local a, far = rad(k * 137), r * math.sqrt((k - 0.6) / n)
		local x, z, h = sin(a) * far, cos(a) * far, w:rand(0.7, 2)
		w:post(0.62, h, x, -0.2, z, "wax", { shade = false })
		w:put(x, h - 0.1, z, 0, function()
			w:moving("sway", 9, 0.9, function()
				w:box(0.3, 0.7, 0.3, 0, 0.34, 0, "fireCore", { r = { 0, 45, 0 }, shade = false })
			end)
		end)
	end
	if not dim then
		w:light(0, 2.6, 0, "fire", 18, 0.6)
	end
end

-- a book that was locked up, in a cage on a chain. It beats its covers when somebody comes near
local function cage(w: W, drop: number, s: number)
	w:moving("sway", 5, 4.6, function()
		w:bar(0, 0, 0, 0, -drop, 0, 0.36, "iron", { shade = false })
		w:put(0, -drop, 0, 0, function()
			w:spire(s, s * 0.42, s, 0, -s * 0.42, 0, "iron")
			w:on(s * 0.94, s * 0.08, s * 0.94, 0, -s * 1.52, 0, "iron")
			w:on(s * 0.98, s * 0.05, s * 0.98, 0, -s * 0.94, 0, "iron", { shade = false })
			for k = 0, 7 do
				local a = rad(k * 45 + 22.5)
				w:bar(sin(a) * s * 0.5, -s * 0.42, cos(a) * s * 0.5, sin(a) * s * 0.5, -s * 1.5, cos(a) * s * 0.5, s * 0.05, "iron", { shade = false })
			end
		end)
	end)
	w:put(0, -drop - s * 1.04, 0, 0, function()
		w:moving("hop", 0.7, 0.8, function()
			w:box(s * 0.44, s * 0.6, s * 0.2, 0, 0, 0, "cover")
			w:box(s * 0.4, s * 0.56, s * 0.22, s * 0.04, 0, 0, "pages")
			w:box(s * 0.1, s * 0.1, s * 0.24, 0, 0, 0, "sealLight", { r = { 0, 0, 45 }, shade = false })
		end, 24)
	end)
end

-- a root that comes out of the ground, arches over and goes back in
local function rootArch(w: W, span: number, high: number, thick: number)
	local lx, ly = -span / 2, -2
	for k = 1, 9 do
		local a = math.pi * k / 9
		local x, y = -cos(a) * span / 2, sin(a) * high - (if k == 9 then 2 else 0)
		w:bar(lx, ly, sin(k * 1.7) * 0.8, x, y, sin((k + 1) * 1.7) * 0.8, thick * (1.1 - 0.05 * k), if k % 2 == 0 then "bark" else "barkOld")
		lx, ly = x, y
	end
	for k = 0, 5 do
		local a = math.pi * (0.2 + k * 0.12)
		w:on(thick * 1.3, 0.5, thick * 1.4, -cos(a) * span / 2, sin(a) * high + thick * 0.4, 0, "moss", { r = { 0, w:rand(360), 0 }, shade = false })
		w:fine(function()
			w:bar(-cos(a) * span / 2, sin(a) * high, 0, -cos(a) * span / 2 + w:rand(-1, 1), sin(a) * high - w:rand(3, 7), 0, 0.3, "ivy", { shade = false })
		end)
	end
end

-- ───────────── the clearing ─────────────
-- the hollow stump where the last keeper of the forest lives with his books
local function hollow(w: W)
	w:around(9, 9.5, function(k)
		if k ~= 1 then
			w:on(6.9, 21 + (k * 7) % 5, 5, 0, -1, 0, if k % 2 == 0 then "bark" else "barkOld", { r = { -5, 0, 0 }, solid = true })
			w:bar(0, 5, -2, 0, -1.4, -8, 2.6, "barkOld", nil, false, 4)
		end
	end)
	-- the doorway, a pointed gap in the bark
	for side = -1, 1, 2 do
		w:bar(side * 5, -1, -9.6, side * 4.2, 9, -9.2, 1.8, "bark", nil, false, 4)
		w:bar(side * 4.4, 8, -9.4, 0, 14.6, -9, 2, "barkOld", nil, false, 4)
	end
	w:on(9, 7, 4, 0, 14.4, -9, "bark", { r = { -5, 0, 0 } })
	w:on(16, 0.8, 16, 0, -0.3, 0, "plank")
	w:box(13, 16, 0.6, 0, 8, 7.6, "hearth", { shade = false })
	-- shelves all the way up
	for y = 0, 3 do
		w:on(13, 0.4, 2.4, 0, 2.6 + y * 3.4, 6.2, "plank")
		for k = 0, 7 do
			w:on(w:rand(0.8, 1.5), w:rand(1.8, 2.8), 1.7, -5.6 + k * 1.6, 3 + y * 3.4, 6, ({ "cover", "clothB", "coverB", "pages" })[(k * 3 + y) % 4 + 1], { r = { 0, 0, w:rand(-5, 5) }, shade = false })
		end
	end
	w:on(6, 0.5, 3, 0, 2.6, 0.4, "plank")
	w:on(1, 2.6, 2, -2.2, 0, 0.4, "timber")
	w:on(1, 2.6, 2, 2.2, 0, 0.4, "timber")
	w:box(2.6, 0.2, 1.9, 0, 3.3, 0.4, "pages", { r = { -12, 0, 0 }, shade = false })
	w:light(0, 7, -1, "fire", 24, 0.9)
	-- moss for a roof, and a small tree that grew out of the old one
	w:cyl(19, 1.4, 0, 21, 1, "moss")
	w:put(3, 20, 2, 0, function()
		Wild.oak(w, 24, 2)
	end)
	w:put(-7.5, 0, -11, 0, function()
		candles(w, 2, 5)
	end)
	w:put(7.6, 0, -11, 24, function()
		tomes(w, 3, 3)
	end)
end

local function clearing(w: W)
	w:object(0, 0, 60, 0, function()
		w:colourFirst()
		for k = 0, 12 do
			w:box(w:rand(7, 11), 0.7, w:rand(4, 6), w:rand(-2.4, 2.4), -0.3, 38 - k * 6.2, if k % 3 == 0 then "pavingB" else "paving", { r = { 0, w:rand(-14, 14), 0 }, tint = w:rand(-0.1, 0.04), shade = false })
		end
		w:cyl(21, 0.7, 0, -0.32, 4, "ringDark", { shade = false })
		w:cyl(18.6, 0.7, 0, -0.27, 4, "ringStone", { shade = false })
		w:put(0, 0.12, 4, 0, function()
			Stone.emblem(w, 15, "inlay")
		end, -90)
	end)
	w:object(41, 0, 80, Kit.facing(41, 80, 0, 62), function()
		hollow(w)
	end)
	Realm.home(w, -35, 82)
	-- root arches with the cages that nobody dares to open
	for i, a in { { -39, 46, 62, 24, 17 }, { 40, 44, -58, 22, 16 }, { 2, 105, 178, 34, 19 } } do
		w:object(a[1], 0, a[2], a[3], function()
			rootArch(w, a[4], a[5], 3.4)
			for k = -1, 1, 2 do
				w:put(k * a[4] * 0.17, a[5] * 0.93, 0, 0, function()
					cage(w, 3.4 + (k + i) % 3, 3.4)
				end)
			end
			w:put(a[4] * 0.42, 0, -3, 0, function()
				candles(w, 2.4, 6)
			end)
		end)
	end
	-- trees like towers around it, and sunlight between them
	for i, t in { { -76, 60, 150 }, { 80, 52, 164 }, { -62, 112, 138 }, { 66, 118, 150 }, { -92, 30, 170 }, { 96, 28, 158 } } do
		w:object(t[1], under(t[1], t[2]) - 2, t[2], 0, function()
			Wild.titan(w, t[3], i)
		end)
	end
	w:object(0, 0, 60, 0, function()
		for _, s in { { -14, 6, 4 }, { -7, 9, 2.4 }, { 12, -8, 6 }, { 24, 18, 3 }, { 29, 13, 5 }, { -28, -14, 4 }, { 3, 26, 3 } } do
			w:put(s[1], -2, s[2], 0, function()
				Realm.shaft(w, s[3], 120)
			end, -24, 30)
		end
		for side = -1, 1, 2 do
			w:put(side * 25, -0.06, side * 9, side * 50, function()
				Stone.dapples(w, 46)
			end)
		end
		w:motes(70, 14, 70, 0, 9, 0, 7)
	end)
end

-- ───────────── the courts ─────────────
-- the mark of the forest: a quill crossed with a leaf
local function mark(w: W)
	for side = -1, 1, 2 do
		w:put(0, 0, 0, 0, function()
			w:box(0.7, 27, 0.14, 0, 0, 0, "inlay", { shade = false })
			for k = 0, 5 do
				for s = -1, 1, 2 do
					w:box(0.9, 5.4 - abs(k - 2) * 0.9, 0.14, s * 1.7, 1.6 + k * 2, 0, "inlay", { r = { 0, 0, -s * 48 }, shade = false })
				end
			end
		end, 0, side * 38)
	end
	w:cyl(4, 0.16, 0, 0, 0, "groove", { r = { 90, 0, 0 }, shade = false })
end

local function courts(w: W)
	for i in Realm.RINGS do
		Realm.ring(w, i, function()
			mark(w)
		end)
	end
	Realm.walls(w, 5.6)
	-- stacks of stone books hold the inner seals
	Realm.innerSeals(w, function(side)
		w:on(5.4, 1.6, 6, 0, -0.4, 0, "base")
		w:put(0, 1.2, 0, 0, function()
			local y = tomes(w, 6, 3.6)
			w:put(0, y, 0, 0, function()
				candles(w, 1, 3, true)
			end)
		end)
		for k = 0, 1 do
			Stone.glyph(w, 0, 4 + k * 4.4, -2.7, 1.3, "groove")
		end
		w:bar(side * 2.4, -1, 1.4, side * 0.6, 9, -1.6, 0.9, "barkOld")
	end)
	Realm.around(w, function(kind, i, lamp)
		if kind == 1 then
			-- no quills where they would hide the great folded bird
			local low = i == 28 or i == 30
			if i % 3 == 0 and not low then
				w:put(0, -1, 0, w:rand(-30, 30), function()
					Relic.quill(w, 34, "quillB", "quillEdge", "groove")
				end, w:rand(-12, 12), w:rand(-16, 16))
			elseif i % 3 == 1 or low then
				tomes(w, if low then 3 else 4 + i % 3, 4.6)
				w:fine(function()
					w:bar(2.6, -1, 0, -1, 7, -2.8, 0.7, "barkOld")
				end)
			else
				rootArch(w, 13, 9, 2)
			end
		elseif kind == 2 then
			w:on(4.4, 2.4, 4.4, 0, -0.6, 0, "stoneB")
			w:on(5.2, 0.8, 5.2, 0, 1.8, 0, "moss")
			w:put(0, 2.6, 0, 0, function()
				Stone.brazier(w, 5.4, not lamp)
			end)
		else
			Relic.stone(w, 15, "groove")
			w:put(4, 0, -2, 0, function()
				candles(w, 1.8, 4, true)
			end)
		end
	end)
	for _, m in { { 0, 20, 70, 20 }, { 0, -117, 90, 24 }, { 0, -347, 100, 30 }, { 0, -692, 100, 30 }, { 0, -944, 170, 40 } } do
		w:object(m[1], 0, m[2], 0, function()
			w:mist(m[3], m[4], 0, 3, 0, 0.9)
		end)
	end
	for _, s in { { -36, -30, 5 }, { -29, -36, 3 }, { 30, -70, 7 }, { -30, -168, 6 }, { 34, -282, 6 }, { -32, -398, 7 }, { 32, -512, 6 }, { -34, -640, 6 }, { 30, -742, 6 }, { -36, -856, 7 } } do
		w:object(s[1], -2, s[2], 0, function()
			Realm.shaft(w, s[3], 130)
		end, -24, 30)
	end
	for i, s in { { -24, -40 }, { 24, -78 }, { -22, -172 }, { 24, -294 }, { -24, -402 }, { 22, -520 }, { -24, -644 }, { 22, -754 }, { -24, -868 } } do
		w:object(s[1], 0.02, s[2], i * 60, function()
			Stone.dapples(w, 44)
		end)
	end
	-- the third owl fell in the war, and lies beside the third court. Its eye still turns
	local x, z, tx, tz = Realm.niche(2)
	w:object(x, 4, z, Kit.facing(x, z, tx, tz), function()
		w:put(24, 0, 0, 0, function()
			Relic.owl(w, 56, "groove")
		end, 14, 66)
		Stone.rubble(w, 22, 8, 5)
	end)
	x, z, tx, tz = Realm.niche(1)
	w:object(x, 0, z, Kit.facing(x, z, tx, tz), function()
		w:put(0, 0, 0, 0, function()
			rootArch(w, 44, 30, 6)
		end)
		for k = -1, 1 do
			w:put(k * 11, 27 - abs(k) * 5, 0, 0, function()
				cage(w, 6 + k * 2, 5.6)
			end)
		end
	end)
end

-- ───────────── the shut book ─────────────
local WIDE, HIGH, THICK = 210, 280, 72
local function book(w: W)
	w:object(4, -24, -1126, 0, function()
		w:colourLast()
		w:far(function()
			w:put(0, 0, 0, 7, function()
				local front = THICK / 2
				-- the back, the spine with its ribs, and the pages
				w:box(WIDE, HIGH, 6, 0, HIGH / 2, -front, "cover")
				w:box(9, HIGH + 4, THICK + 6, -WIDE / 2, HIGH / 2, 0, "coverB")
				w:box(9, HIGH + 3, THICK * 0.66, -WIDE / 2 - 5, HIGH / 2, 0, "coverB", { tint = -0.12 })
				for k = 0, 5 do
					w:box(16, 8, THICK + 9, -WIDE / 2 - 2, 18 + k * 38, 0, "bronzeB")
				end
				w:box(WIDE - 12, HIGH - 9, THICK - 6, 2, HIGH / 2, 0, "pages")
				-- the edges of its leaves, and the light between them
				for k = 0, 9 do
					local z = (k - 4.5) * 5
					local lit = k == 3 or k == 7
					w:box(1.6, HIGH - 12, if lit then 1 else 1.5, WIDE / 2 - 4, HIGH / 2, z, if lit then "sealPale" else "leafEdge", { shade = false })
					w:box(WIDE - 14, 1.6, if lit then 1 else 1.5, 2, HIGH - 4.6, z, if lit then "sealPale" else "leafEdge", { shade = false })
				end
				-- the front cover. It moves: whatever is inside pushes against the nails
				w:put(-WIDE / 2, 0, front, 0, function()
					w:moving("swing", 0.9, 11, function()
						w:put(0, 0, 0, 0, function()
							w:put(WIDE / 2, HIGH / 2, 0, 0, function()
								w:box(WIDE + 6, HIGH + 6, 7, 0, 0, 0, "cover")
								w:box(WIDE - 10, HIGH - 10, 2, 0, 0, 3.4, "coverB")
								w:box(WIDE - 26, HIGH - 26, 2, 0, 0, 4, "cover")
								-- a frame of old gold, and iron on the corners
								for side = -1, 1, 2 do
									w:box(3, HIGH - 30, 2, side * (WIDE / 2 - 16), 0, 4.8, "goldGlow", { shade = false })
									w:box(WIDE - 32, 3, 2, 0, side * (HIGH / 2 - 16), 4.8, "goldGlow", { shade = false })
									w:box(1.2, HIGH - 44, 2, side * (WIDE / 2 - 23), 0, 4.8, "gold")
									w:box(WIDE - 46, 1.2, 2, 0, side * (HIGH / 2 - 23), 4.8, "gold")
									for v = -1, 1, 2 do
										w:put(side * (WIDE / 2 - 13), v * (HIGH / 2 - 13), 4.6, 0, function()
											w:box(36, 36, 3, 0, 0, 0, "bronze")
											w:box(26, 26, 4, 0, 0, 0, "bronzeB", { r = { 0, 0, 45 } })
											w:box(9, 9, 6, 0, 0, 0, "goldBright", { r = { 0, 0, 45 } })
										end)
									end
								end
								-- its name, in the old script
								for row = 0, 1 do
									for k = -2, 2 do
										Stone.glyph(w, (k + row * 0.5) * 25, -HIGH * (0.02 + row * 0.1), 6, 15, "goldGlow")
									end
								end
								-- the lock: an eye that does not sleep
								w:put(0, HIGH * 0.22, 6, 0, function()
									w:cyl(104, 3, 0, 0, 0, "bronzeB", { r = { 90, 0, 0 } })
									w:cyl(92, 5, 0, 0, 0, "iron", { r = { 90, 0, 0 } })
									Stone.emblem(w, 82, "goldGlow", true)
									w:cyl(46, 9, 0, 0, 0, "bronzeEdge", { r = { 90, 0, 0 } })
									w:cyl(37, 10.4, 0, 0, 0, "sealLight", { r = { 90, 0, 0 }, shade = false })
									w:cyl(27, 11.4, 0, 0, 0, "sealPale", { r = { 90, 0, 0 }, shade = false })
									w:box(7, 31, 13, 0, 0, 0, "hole", { shade = false })
									-- heavy lids
									w:box(58, 13, 13, 0, 23, 0, "bronze", { r = { 0, 0, 4 } })
									w:box(56, 9, 12, 0, -24, 0, "bronzeB", { r = { 0, 0, -3 } })
									w:light(0, 0, 24, "sealLight", 60, 3)
								end)
								-- ink that runs out of it
								for k, x in { -4, 3, 10, -13, 17 } do
									local long = HIGH * (0.6 - k * 0.07)
									w:box(4.4 - k * 0.5, long, 1, x, HIGH * 0.13 - long / 2, 6.8 + k * 0.1, "ink", { shade = false })
								end
							end)
						end, -90)
					end, 0, 0)
				end, 90)
				-- eight nails as big as towers
				for i, n in { { -84, 34 }, { 82, 30 }, { -88, 108 }, { 86, 98 }, { -86, 178 }, { 88, 170 }, { -70, 252 }, { 66, 256 } } do
					w:put(n[1], n[2], front + 1, w:rand(-16, 16), function()
						w:post(9, 34, 0, -4, 0, "rustIron")
						w:post(20, 5, 0, 30, 0, "iron")
						w:post(14, 8, 0, 24, 0, "iron")
						w:box(5, w:rand(20, 38), 1, w:rand(-3, 3), 3.4, w:rand(12, 18), "rustIron", { r = { 90, 0, 0 }, shade = false })
						if i % 3 == 0 then
							w:box(30, 3, 26, 0, 1, 0, "hole", { r = { 0, 45, 0 }, shade = false })
						end
					end, 90 + w:rand(-12, 8))
				end
				-- chains around it
				Stone.chain(w, { -WIDE / 2 - 8, 74, front + 8 }, { WIDE / 2 + 6, 236, front + 8 }, 10, 17)
				Stone.chain(w, { -WIDE / 2 - 8, 226, front + 10 }, { WIDE / 2 + 6, 58, front + 10 }, 10, 17)
				-- the spears that missed the pages
				for _, q in { { 84, 206, 38, 44, 0, 150 }, { -76, 146, -46, 50, 0, 130 }, { 60, 60, 52, 62, 0, 120 } } do
					w:put(q[1], q[2], front + 4, q[3], function()
						Relic.quill(w, q[6], "quillA", "quillEdge", "sealLight")
					end, q[4], q[5])
				end
				-- a wood grows on top of it, and roots hold its foot
				w:box(WIDE - 6, 5, THICK + 4, 0, HIGH + 3, 0, "moss")
				for k = 0, 6 do
					w:put(-86 + k * 28, HIGH + 4, w:rand(-16, 14), 0, function()
						Wild.farPine(w, w:rand(20, 38))
					end)
					w:box(w:rand(10, 20), w:rand(14, 46), 3, -88 + k * 29, HIGH + 2 - w:rand(4, 12), front + 5, "ivy", { r = { 0, 0, w:rand(-6, 6) }, shade = false })
				end
				for k = 0, 8 do
					local x = -112 + k * 28
					w:bar(x, 20 + w:rand(26), front + 4, x + w:rand(-22, 22), -6, front + w:rand(26, 54), w:rand(8, 13), if k % 2 == 0 then "bark" else "barkOld")
				end
			end, -6)
			-- leaves that got out fly round and round it
			w:put(0, 170, 0, 0, function()
				for ring = 0, 1 do
					w:moving("spin", 1, if ring == 0 then 52 else -70, function()
						for k = 1, 9 do
							local a = rad(k * 40 + ring * 20)
							local far = 150 + w:rand(-16, 22) + ring * 20
							w:put(sin(a) * far, w:rand(-70, 76), cos(a) * far, math.deg(a) + 90, function()
								w:box(w:rand(9, 15), 0.7, w:rand(13, 20), 0, 0, 0, "pages", { r = { w:rand(-40, 40), 0, w:rand(-50, 50) }, shade = false })
							end)
						end
					end)
				end
			end)
		end)
	end)
end

-- ───────────── the forest ─────────────
local function forest(w: W)
	-- giants close to the courts, on the shelves above them
	for i, t in { { -100, -84, 160 }, { 102, -128, 172 }, { -106, -268, 176 }, { 100, -392, 168 }, { -98, -470, 180 }, { 104, -560, 170 }, { -104, -612, 172 }, { 102, -776, 176 }, { -100, -846, 166 }, { 104, -908, 176 }, { -146, -350, 176 }, { 150, -690, 170 } } do
		w:object(t[1], under(t[1], t[2]) - 2, t[2], 0, function()
			local function grow()
				Wild.titan(w, t[3], i + 6)
			end
			-- weak phones see every second one
			if i % 2 == 0 or i > 10 then
				w:fine(grow)
			else
				grow()
			end
		end)
	end
	-- the great quills, where they came down
	for i, q in { { 148, 14, 118, -14, 16, "quillA" }, { -150, 10, 132, -12, -18, "quillB" }, { 76, -936, 124, 10, -24, "quillB" }, { -78, -932, 140, 8, 22, "quillA" }, { -128, -536, 150, -10, -12, "quillA" }, { 130, -456, 160, 6, 18, "quillB" } } do
		local x, z = q[1] :: number, q[2] :: number
		w:object(x, under(x, z) - 3, z, Kit.facing(x, z, 0, z) + 180, function()
			w:fineIf(i > 4, function()
				w:put(0, 0, 0, 0, function()
					Relic.quill(w, q[3] :: number, q[6] :: string, "quillEdge", "sealLight")
				end, q[4] :: number, q[5] :: number)
			end)
			if i <= 4 then
				Wild.boulders(w, 9, 5, 6)
			end
		end)
	end
	-- ivy that hangs down the layers
	for k = 1, 520 do
		local x, z = w:rand(-125, 125), w:rand(-935, 125)
		local out = min(Realm.clear(x, z), Land.box(x, z, -50, 50, 12, 106, 22))
		local gx, gz = under(x + 4, z) - under(x - 4, z), under(x, z + 4) - under(x, z - 4)
		local slope = math.sqrt(gx * gx + gz * gz) / 8
		if out > 9 and out < 62 and slope > 1.2 then
			w:object(x, under(x, z) + 1, z, math.deg(math.atan2(gx, gz)), function()
				local function strands()
					for t = -1, 2 do
						local long = w:rand(7, 19)
						w:put(t * w:rand(1.6, 3), 4, -1.4, 0, function()
							w:box(w:rand(1.4, 3.4), long, 0.7, 0, -long / 2, 0, if (t + k) % 3 == 0 then "moss" else "ivy", { shade = false, tint = w:rand(-0.14, 0.08) })
						end, 90 - math.deg(math.atan(slope)))
					end
				end
				w:fineIf(k % 4 > 0, strands)
			end)
		end
	end
	-- smaller trees between them, and the dark forest behind
	Realm.scatter(w, Plot, { -230, 230, -1040, 230 }, 250, function(x, z, h, out, steep)
		if out < 9 or steep > 1.1 or h < -3 or (abs(x) < 56 and z > 4 and z < 112) then
			return nil
		end
		local i = math.floor(x - z)
		return function()
			if out > 110 then
				w:far(function()
					Wild.farPine(w, w:rand(30, 56))
				end)
			elseif i % 4 == 0 then
				Wild.oak(w, w:rand(26, 44), i)
			elseif i % 4 == 1 then
				Wild.boulders(w, 6, 3, 5)
			elseif i % 4 == 2 then
				Wild.pine(w, w:rand(30, 52), i)
			else
				Wild.bush(w, w:rand(4, 7))
			end
		end
	end)
end

-- ───────────── what the book let out ─────────────
-- a great bird folded out of one page. It lifts its wings when somebody comes near
local function fold(w: W)
	w:post(15, 4, 0, -3.6, 0, "base")
	w:put(0, -5, 0, 0, function()
		Wild.boulders(w, 8, 5, 7)
	end)
	w:put(0, tomes(w, 5, 9.6), 0, 0, function()
		-- the body: one point up, one point down
		w:put(0, 5.4, 0, 0, function()
			w:spire(6.4, 6, 14, 0, 0, 0, "paperShade")
		end, 180)
		w:spire(6.4, 4.8, 14, 0, 5.4, 0, "paper")
		for side = -1, 1, 2 do
			-- the neck in front, the tail behind
			w:put(side * 0.5, 4.6, -4.4, -side * 9, function()
				w:wedge(1, 19, 4.8, 0, 0, 0, if side == 1 then "paper" else "paperShade", { shade = side == 1 })
			end, -27)
			w:put(side * 0.5, 4.6, 4.4, 180 + side * 9, function()
				w:wedge(1, 17, 4.4, 0, 0, 0, if side == 1 then "paperShade" else "paper", { shade = side == 1 })
			end, -36)
			w:put(side * 1.2, 6.4, 0, 0, function()
				w:moving("door", side * 40, 1, function()
					w:put(0, 0, 0, 0, function()
						-- drawn standing up, then laid out to the side
						w:put(0, 0, 0, 0, function()
							for f = 0, 1 do
								w:put(0, 0, 0, f * 180, function()
									w:wedge(0.5, 21, 6.6, 0, 0, -3.3, if f == 0 then "paper" else "paperShade", { shade = f == 0 })
								end)
							end
							w:box(0.7, 20, 0.3, 0, 10, 0, "goldGlow", { shade = false })
							for k = 0, 3 do
								w:put(side * 0.3, 3.4 + k * 3.4, 0, -side * 90, function()
									Stone.glyph(w, (k % 2 - 0.5) * 1.6, 0, 0, 1.9 - k * 0.25, "groove")
								end)
							end
						end, 0, -side * 78)
					end, -90)
				end, 52, 0)
			end, 90)
		end
		-- the head looks down at the court
		w:put(0, 20.6, -13, 0, function()
			w:wedge(1.7, 6.4, 2.6, 0, 0, 0, "paper", { shade = false })
			w:moving("wake", 0.25, 1, function()
				w:box(1.9, 0.9, 0.4, 0, 1.7, 0.5, "groove", { shade = false })
			end, 52)
		end, -122)
		-- small ones it has folded itself
		w:put(0, 27, 0, 0, function()
			for k = 1, 4 do
				w:put(0, k * 2.4, 0, k * 90, function()
					Wild.bird(w, 2.6, "paper", "paperShade", 11 + k * 2.4)
				end)
			end
		end)
	end)
end

-- an open book that still blows out its pages
local function whirl(w: W)
	w:post(15, 1.4, 0, -0.6, 0, "base")
	w:post(12, 1.4, 0, 0.6, 0, "stoneB")
	w:on(6, 5, 4.4, 0, 1.8, 0, "stone")
	w:on(7, 0.8, 5.4, 0, 6.4, 0, "trimStone")
	w:moving("wake", 0.2, 1, function()
		for side = -1, 1, 2 do
			Stone.glyph(w, side * 1.4, 4.2, -2.3, 1.9, "groove")
		end
	end, 52)
	for side = -1, 1, 2 do
		w:put(0, 7.4, 0, 0, function()
			w:box(7.4, 0.5, 9.8, side * 3.7, 0, 0, "cover")
			w:box(6.8, 1.3, 9, side * 3.4, 0.8, 0, "pages")
			w:box(5.4, 0.2, 7.4, side * 3.5, 1.5, 0, "paper", { shade = false })
		end, 0, side * 17)
	end
	w:box(1, 0.6, 8.4, 0, 8.7, 0, "groove", { shade = false })
	w:light(0, 13, 0, "sealLight", 34, 0.9)
	for ring = 0, 6 do
		local n = 4 + ring // 2
		w:moving("spin", 1, 3.6 + ring * 1.2, function()
			for k = 1, n do
				local a, far = rad(k * 360 / n + ring * 40), 2.4 + ring * 1.5
				w:put(sin(a) * far, 11.5 + ring * 5.6 + w:rand(-2.2, 2.2), cos(a) * far, math.deg(a), function()
					w:box(2.1, 0.16, 3, 0, 0, 0, if (k + ring) % 3 == 0 then "paperShade" else "paper", { shade = false })
					if (k + ring) % 3 == 1 then
						w:box(1.2, 0.2, 0.36, 0, 0, w:rand(-0.7, 0.7), "groove", { shade = false })
					end
				end, w:rand(-55, 55), w:rand(-40, 40))
			end
		end)
	end
end

-- an owl that stares, until somebody is too close
local function owlet(w: W)
	local far, period, phase = w:rand(10, 15), w:rand(6, 8), w:rand()
	w:moving("flee", far, period, function()
		w:box(1.5, 2.1, 1.3, 0, 0.2, 0, "owlBrown", { shade = false })
		w:box(1.9, 1.3, 1.5, 0, 1.6, 0.1, "owlBrown", { shade = false })
		for side = -1, 1, 2 do
			w:cyl(0.72, 0.16, side * 0.44, 1.65, 0.86, "goldGlow", { r = { 90, 0, 0 }, shade = false })
			w:wedge(0.4, 0.8, 0.6, side * 0.7, 2.2, 0, "owlDark", { shade = false })
		end
	end, 0, phase)
	for side = 1, 2 do
		w:moving("flee", far, period, function()
			local x = if side == 1 then -1 else 1
			w:box(1.8, 0.2, 1.4, x * 1.2, 0.5, 0, "owlDark", { shade = false })
			w:box(1.9, 0.16, 1, x * 2.9, 0.5, -0.3, "owlBrown", { r = { 0, x * -18, 0 }, shade = false })
		end, side, phase)
	end
end

local function ground(w: W)
	local function grow(i: number, fern: string)
		if i % 7 == 0 then
			-- pages that came down long ago
			for k = 1, 3 do
				w:box(2.1, 0.14, 3, sin(k * 2.1) * 2.4, 0.3 + k * 0.1, cos(k * 2.1) * 2.4, if k == 2 then "paperShade" else "paper", { r = { w:rand(-14, 14), w:rand(360), w:rand(-14, 14) }, shade = false })
			end
		elseif i % 10 == 1 then
			-- a fallen branch with shelves of pale fungus
			w:cyl(1.9, 7, 0, 0.6, 0, "barkOld", { r = { 0, 0, 86 }, shade = false })
			for k = -1, 1 do
				w:cyl(2.2 - abs(k) * 0.5, 0.34, k * 2.1, 1 + (k + 1) * 0.35, -0.8, "fungus", { tint = -k * 0.08, shade = false })
			end
		elseif i % 11 == 2 then
			w:on(3.4, 2.2, 3, 0, -0.5, 0, "stoneB", { r = { 0, i * 30, 5 }, shade = false })
			w:put(0, 2.8, 0, 0, function()
				owlet(w)
			end)
		else
			Wild.tuft(w, w:rand(2.6, 4.2), fern)
		end
	end
	Realm.meadow(w, Plot, "Grass", 92, function(i)
		grow(i, "fern")
	end)
	Realm.meadow(w, Plot, "LeafyGrass", 48, function(i)
		grow(i + 3, "fernDry")
	end)
	for _, b in { { -58, 6.9, -18 }, { 57, 6.9, -84 }, { -30, 6.6, -117 }, { 57, 6.9, -500 } } do
		-- they stare at the courts
		w:object(b[1], b[2], b[3], Kit.facing(b[1], b[3], 0, b[3] - 20) + 180, function()
			owlet(w)
		end)
	end
end

return function(w: W)
	Realm.palette(w, "paperwood", "kilnDeep", {
		stone = "8B8C78 wall blocks", stoneB = "74776A wall darkblocks", base = "56594E wall cobble", trimStone = "A5A48C wall limestone", rubble = "6D7062 rock slate",
		cragA = "8F8468 rock limestone", cragB = "766D58 rock slate", cragC = "A09474 rock limestone",
		ringDark = "474B40 path slate", ringStone = "A9A892 path limestone", ringStoneB = "8E907C path slate", ringHeart = "6E715E path granite", inlay = "C2A255 trim metal", groove = "52D88E trim neon",
		paving = "8A8974 path slate", pavingB = "747561 path slate", moss = "5A6B34 leaf grass", ivy = "44602F leaf leaf",
		bark = "3E332B wood wood", barkOld = "54473A wood wood", oakA = "3F5A35 leaf leaf", oakB = "7C6F2C leaf leaf", oakC = "8A5626 leaf leaf", leafSun = "9A8A34 leaf neon",
		pineA = "2B4534 leaf grass", pineB = "22382C leaf grass", pineC = "385239 leaf grass", farWood = "37503E sky2 grass",
		cover = "5A2019 roof leather", coverB = "2E1512 roof leather", goldGlow = "D9A640 light neon", coverStone = "867A66 wall limestone", leafEdge = "A8997A wall concrete", pages = "D3C6A4 wall concrete", wax = "D9CFB4 trim", hearth = "A85E26 light neon",
		quillA = "24303A cloth fabric", quillB = "C9C0A6 cloth fabric", quillEdge = "6E5A34 cloth fabric", clothA = "2B4A3A cloth fabric", clothB = "5A3426 cloth fabric",
		paper = "F0E7CE cloth fabric", paperShade = "B8AB8C cloth fabric", owlBrown = "5B4A3A wood fabric", owlDark = "382E26 wood fabric", fungus = "B9A582 leaf sand", fern = "3C5130 leaf grass", fernDry = "6A6236 leaf grass",
		shaft = "FFE9A8 light neon", farPlain = "4C6048 sky2 grass", farRock = "6E8478 sky2 slate", farRockB = "7F9484 sky2 slate",
	})
	Realm.marks(w, true)
	Realm.gate(w, function(_side)
		Relic.owl(w, 58, "sealLight")
	end)
	clearing(w)
	courts(w)
	Realm.wayOn(w)
	forest(w)
	book(w)
	local x, z, tx, tz = Realm.niche(3)
	w:object(x - 6, 0, z, Kit.facing(x, z, tx, tz) + 70, function()
		fold(w)
	end)
	x, z, tx, tz = Realm.niche(4)
	w:object(x + 6, 0, z, Kit.facing(x, z, tx, tz), function()
		whirl(w)
	end)
	ground(w)
	Realm.plaque(w, 55, -660, 20, -642, "The First Fold", { "A child folded it before the war.", "It lifts its wings for a guest." })
	Realm.plaque(w, -55, -775, -20, -757, "The Loose Pages", { "The beasts on them got out.", "The pages still search for them." })
	Realm.plaque(w, 17, 34, 3, 66, "The Nailed Book", { "Every beast that ever lived is inside.", "Something still knocks." })
	Realm.plaque(w, -17, 34, -3, 66, "The Three Owls", { "They guard the book. Two stand here.", "The third one fell in the war." })
	Realm.plaque(w, 55, -315, 20, -297, "The Fallen Owl", { "Its eye still turns.", "Nobody knows what it looks for." })
	Realm.plaque(w, -55, -200, -20, -182, "The Caged Books", { "The keepers could not save them all.", "These ones bite." })
	Realm.sky(w, { high = 300, snow = 1.2, plain = -40, palace = false })
end
