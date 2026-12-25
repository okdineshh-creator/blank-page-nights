--!strict
-- What every area has in the same place: the eight duel rings of the old wardens on one straight line, the ruined gate with
-- the great seal, the seals between the rings, the way on, the way home, cliffs, forests and the far skyline.
-- Each area brings its own stone, colours, relics and light. The land itself is in src/world/Lands.
local Kit = require(script.Parent.Kit)
local Land = require(script.Parent.Land)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
local Wild = require(script.Parent.Wild)
type W = Kit.Kit

local Realm = {}

local sin, cos, rad, max, min, abs = math.sin, math.cos, math.rad, math.max, math.min, math.abs

-- the magic of each land: three colours for the glass of its seals, the lines, the palest light, and the door that leads there
local MAGIC: { [string]: { string } } = {
	chimewick = { "FFA22C", "FFBE52", "D96F1C", "F0921E", "FFBE5A", "A8691F" },
	paperwood = { "46CE86", "7EE2A8", "2A9262", "34C47A", "86E8B0", "2E8A5E" },
	kilnDeep = { "FF5220", "FF7C3C", "B83214", "F04A18", "FF9458", "A83C16" },
	saltstair = { "22BCCC", "5CD8E2", "127C96", "1CB4C6", "7CE4EE", "1C8292" },
	kiteReach = { "7C6AF6", "A092FF", "4C3CC0", "745FF4", "B4A8FF", "5444B4" },
	mirrorwinter = { "7CCAF4", "A8E0FF", "4C9ACC", "6CC6F2", "B4E6FF", "5698BC" },
	sleepingGiant = { "86A84A", "A6C46C", "56702E", "7FA440", "BAD48A", "5E7A36" },
	lastPage = { "A256F4", "C48CFF", "6628B2", "9C4CF0", "CEA2FF", "6C38A2" },
}

-- every name the pieces use. here and next are area ids: their magic colours the seals and the last gate. An area gives its
-- own values for the names it wants to change
function Realm.palette(w: W, here: string, next: string, own: { [string]: string })
	local lists: { { [string]: string } } = { Stone.palette, Wild.palette, Relic.palette, {
		ringDark = "5C5854 path slate", ringStone = "A19888 path limestone", ringStoneB = "8A8274 path slate", ringHeart = "736D64 path granite", inlay = "C4A05A trim metal",
		groove = "E09A3C trim neon",
		homeStone = "8A877F wall blocks", homeGlow = "7FB4FF light neon", homePale = "DCEBFF light neon",
		lockIron = "3A3C44 trim metal",
	} }
	for _, list in lists do
		w:palette(list)
	end
	local tones: { [string]: string } = { seal = here, next = next }
	for tone, id in tones do
		local m = MAGIC[id]
		w:palette({
			[tone .. "A"] = m[1] .. " light", [tone .. "B"] = m[2] .. " light", [tone .. "C"] = m[3] .. " light",
			[tone .. "Light"] = m[4] .. " light neon", [tone .. "Pale"] = m[5] .. " light neon", [tone .. "Door"] = m[6] .. " light neon",
		})
	end
	w:palette(own)
end

-- Everything lies on one line toward -z: eight rings, a seal in front of each, and the way on behind the last. The bosses
-- fight in ring 4 and ring 8, which are wider and round
local STEP = 115
Realm.RINGS = {} :: { { number } }
for i = 1, 8 do
	Realm.RINGS[i] = { 0, 55 - STEP * i }
end
Realm.LAST = -916 -- the seal to the next land
-- open places in the cliffs beside some rings, where the great relics lie: side, ring
Realm.NICHES = { { -1, 2 }, { 1, 3 }, { 1, 6 }, { -1, 7 } }

-- where the relic number k stands, and where people look at it from
function Realm.niche(k: number): (number, number, number, number)
	local n = Realm.NICHES[k]
	local z = Realm.RINGS[n[2]][2]
	return n[1] * 88, z - 4, n[1] * 20, z
end

-- how far a place is outside the courts. 0 and less is ground people fight on
function Realm.outside(x: number, z: number): number
	return min(
		Land.box(x, z, -58, 58, -922, 15, 6), Land.disc(x, z, 0, Realm.RINGS[4][2], 74), Land.disc(x, z, 0, Realm.RINGS[8][2], 78),
		Land.box(x, z, -26, 26, Realm.LAST - 14, -900, 6)
	)
end
-- the same with the niches, for everything that must not stand in them
function Realm.clear(x: number, z: number): number
	local best = Realm.outside(x, z)
	for _, n in Realm.NICHES do
		best = min(best, Land.disc(x, z, n[1] * 84, Realm.RINGS[n[2]][2] - 2, 34))
	end
	return best
end

-- where the seal in front of ring i stands, i = 2 to 8
function Realm.gap(i: number): number
	return Realm.RINGS[i][2] + STEP / 2
end

-- how far a place is from the middle of the nearest duel ring
function Realm.far(x: number, z: number): number
	local i = math.clamp(math.round((55 - z) / STEP), 1, 8)
	return Land.disc(x, z, Realm.RINGS[i][1], Realm.RINGS[i][2], 0)
end

-- ───────────── what holds people up and keeps them in ─────────────
-- yard = true for the small arrival court every area but the first one has
function Realm.marks(w: W, yard: boolean)
	w:mark("floor", 0, -2, -466, { 190, 4, 970 })
	if yard then
		w:mark("floor", 0, -2, 64, { 130, 4, 100 })
		w:fence({ { 30, 15 }, { 30, 28 }, { 49, 28 }, { 54, 52 }, { 48, 84 }, { 28, 102 }, { 0, 107 }, { -28, 102 }, { -48, 84 }, { -54, 52 }, { -49, 28 }, { -30, 28 }, { -30, 15 } })
	end
	for side = -1, 1, 2 do
		-- the first corners lie behind the feet of the great gate
		w:fence({ { side * 30, 16 }, { side * 30, -7 }, { side * 57.5, -7 } })
		-- along the whole line, with a bow around the two rings of the bosses
		w:fence({
			{ side * 57.5, 2 }, { side * 57.5, -368 }, { side * 67, -386 }, { side * 69, -405 }, { side * 67, -424 }, { side * 57.5, -442 },
			{ side * 57.5, -823 }, { side * 69, -846 }, { side * 72, -865 }, { side * 69, -884 }, { side * 57.5, -905 }, { side * 42, -916 }, { side * 13, -916 },
		})
		-- and beside every seal
		for i = 2, 8 do
			w:fence({ { side * 57.5, Realm.gap(i) }, { side * 11, Realm.gap(i) } })
		end
	end
	-- a few steps behind the last seal, so nobody runs over the edge while the next level loads
	w:fence({ { -13, -916 }, { -13, -936 }, { 13, -936 }, { 13, -916 } })
end

-- ───────────── the duel rings ─────────────
-- One of the eight rings: worn stones around a sigil, with a groove of light that never went out. Flat, so nobody trips
function Realm.ring(w: W, i: number, emblem: (() -> ())?)
	local at = Realm.RINGS[i]
	w:object(at[1], 0, at[2], 0, function()
		if i == 1 then
			w:colourFirst()
		end
		w:cyl(99, 0.6, 0, -0.57, 0, "ringDark", { shade = false })
		w:around(32, 43.6, function(k)
			if w:rand() > 0.12 then
				w:box(8.3, 0.6, 7.6, 0, -0.42 + w:rand(-0.03, 0.03), 0, if k % 3 == 0 then "ringStoneB" else "ringStone", { shade = false, tint = w:rand(-0.16, 0.04), r = { 0, w:rand(-1.6, 1.6), 0 } })
			end
		end)
		-- weak phones see every third piece of the groove
		w:around(39, 38.5, function(k)
			w:fineIf(k % 3 ~= 1, function()
				w:box(6.27, 0.6, 0.5, 0, -0.4, 0, "groove", { shade = false })
			end)
		end)
		-- weak phones see one plain stone here instead of the two inner rows
		w:cyl(75, 0.6, 0, -0.5, 0, "ringStone", { shade = false, tint = -0.22 })
		w:fine(function()
			for row, r in { { 20, 34, 7.2 }, { 15, 26.4, 7 } } do
				w:around(r[1], r[2], function(k)
					if w:rand() > 0.07 then
						w:box(2 * math.pi * r[2] / r[1] - 0.3, 0.6, r[3], 0, -0.42 + w:rand(-0.03, 0.03), 0, if (k + row) % 2 == 0 then "ringStone" else "ringStoneB", { shade = false, tint = w:rand(-0.16, 0.02), r = { 0, w:rand(-1.4, 1.4), 0 } })
					end
				end, row * 7, 360 + row * 7)
			end
		end)
		w:cyl(44, 0.6, 0, -0.4, 0, "ringHeart", { shade = false })
		-- weak phones see the letters and the emblem where a level begins and where the bosses fight
		w:fineIf(i > 1 and i % 4 ~= 0, function()
			w:around(6, 18.4, function()
				w:put(0, -0.16, 0, 0, function()
					Stone.glyph(w, 0, 0, 0, 1.5, "groove")
				end, -90)
			end)
			w:put(0, -0.16, 0, 0, emblem or function()
				Stone.emblem(w, 30, "inlay")
			end, -90)
		end)
	end)
end

-- things that stand around the rings, clear of the fighting: broken pillars, braziers, standing stones. Measured from the
-- middle of the ring
local AROUND = {
	{ { -34, 66, 1 }, { 34, 66, 1 }, { -50, 46, 2 }, { 50, 46, 2 }, { -50, -46, 1 }, { 50, -46, 1 } },
	{ { -50, 45, 1 }, { 50, 45, 2 }, { -50, -45, 2 }, { 50, -45, 1 } },
	{ { -50, 45, 2 }, { 50, 45, 1 }, { -50, -45, 1 }, { 50, -45, 2 } },
	{ { -53, 41, 2 }, { 53, 41, 2 }, { -65, 14, 3 }, { 65, 14, 3 }, { -65, -14, 3 }, { 65, -14, 3 }, { -53, -41, 1 }, { 53, -41, 1 } },
}
-- draw(kind, i, lamp): 1 a pillar, 2 a fire, 3 a standing stone. Fronts face the ring they belong to. Only where lamp is
-- true a real light stands: one beside each ring, more where a level begins and where the bosses fight
function Realm.around(w: W, draw: (number, number, boolean) -> ())
	local n = 0
	for i, ring in Realm.RINGS do
		for _, a in AROUND[if i % 4 == 0 then 4 elseif i == 1 then 1 else 2 + i % 2] do
			n += 1
			local k = n
			w:object(a[1], 0, ring[2] + a[2], Kit.facing(a[1], a[2], 0, 0), function()
				draw(a[3], k, a[3] == 2 and (i == 1 or i % 4 == 0 or a[2] > 0))
			end)
		end
	end
end

-- a low broken wall from a to b, never higher than top, so the camera sees over it
function Realm.lowWall(w: W, ax: number, az: number, bx: number, bz: number, top: number)
	local long = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
	local n = max(1, math.round(long / 5.4))
	w:object((ax + bx) / 2, 0, (az + bz) / 2, math.deg(math.atan2(-(bz - az), bx - ax)), function()
		w:on(long, 1.5, 3.4, 0, -0.3, 0, "base")
		for k = 1, n do
			local x = (k - (n + 1) / 2) * long / n
			local h = top * w:rand(0.25, 1)
			w:on(long / n - 0.15, h, 2.6, x, 0.9, w:rand(-0.1, 0.1), if k % 2 == 0 then "stone" else "stoneB", { tint = w:rand(-0.08, 0.05) })
			w:fine(function()
				if h > top * 0.72 then
					w:on(long / n + 0.2, 0.7, 3.2, x, 0.9 + h, 0, "trimStone")
				end
			end)
		end
		w:put(0, 0, 0, 0, function()
			Stone.moss(w, long * 0.9, 1.7, -1.6, math.floor(long / 14))
		end)
	end)
end

-- all the walls: beside every seal, and pieces of one along the line. The rings of the bosses and the niches are open
function Realm.walls(w: W, top: number)
	for side = -1, 1, 2 do
		for _, z in { { 11, -8 }, { -8, -28 }, { -28, -52 }, { -68, -92 }, { -92, -115 } } do
			Realm.lowWall(w, side * 57.5, z[1], side * 57.5, z[2], top)
		end
		for i, ring in Realm.RINGS do
			if i > 1 then
				Realm.lowWall(w, side * 57, Realm.gap(i), side * 35, Realm.gap(i), top)
				Realm.lowWall(w, side * 35, Realm.gap(i), side * 14, Realm.gap(i), top)
			end
			if i > 1 and i % 4 ~= 0 then
				Realm.lowWall(w, side * 57.5, ring[2] + 55, side * 57.5, ring[2] + 28, top)
				Realm.lowWall(w, side * 57.5, ring[2] - 28, side * 57.5, ring[2] - 55, top)
			end
		end
	end
end

-- ───────────── seals ─────────────
-- tone = "next" paints it in the colours of the next land
export type SealLook = { cols: number, rows: number, lock: boolean?, power: number?, tone: string? }
-- A wall of light, wide and high studs, standing on the current place and facing -z. When a spell breaks it, every piece
-- flies off on its own
function Realm.seal(w: W, n: number, wide: number, high: number, o: SealLook)
	w:seal(n, function()
		local cw, ch = wide / o.cols, high / o.rows
		local tone = o.tone or "seal"
		local glass, light, pale = { tone .. "A", tone .. "B", tone .. "C" }, tone .. "Light", tone .. "Pale"
		for row = 1, o.rows do
			for col = 1, o.cols do
				local x, y = (col - (o.cols + 1) / 2) * cw, (row - 0.5) * ch
				local flip = (row + col) % 2 == 0
				for half = 0, 1 do
					w:named("Piece", function()
						w:put(x, y, w:rand(-0.2, 0.2), if flip then 180 else 0, function()
							w:wedge(0.5, ch * 0.96, cw * 0.96, 0, -ch * 0.48, 0, w:pick(glass), { r = { half * 180, 90, 0 }, a = (0.42 - 0.3 * row / o.rows) * w:rand(0.6, 1.15), shade = false })
						end, w:rand(-5, 5))
					end)
				end
			end
		end
		w:named("Glow", function()
			w:box(wide, high * 0.5, 0.2, 0, high * 0.25, 0.8, light, { a = 0.1, shade = false })
			w:box(wide, 0.4, 1, 0, 0.1, 0, pale, { shade = false })
			w:light(0, high * 0.45, 0, light, 54, (o.power or 1) * 1.3)
		end)
		w:named("Seal", function()
			w:put(0, high * 0.5, -0.9, 0, function()
				Stone.seal(w, min(wide, high) * 0.45, light, pale)
			end)
		end)
		-- cracks that spread from where the spells hit
		local lines, branches = { { 0, 0.52, 0 } }, if high > 20 then 14 else 8
		for stage = 1, 3 do
			w:named("Crack" .. stage, function()
				local grown = {}
				for i, from in lines do
					for _ = 1, if stage == 1 then 6 else 2 do
						local a = if stage == 1 then w:rand(360) else from[3] + w:rand(-55, 55)
						local long = min(wide, high) * w:rand(0.14, 0.24)
						local x, y = from[1] + sin(rad(a)) * long, from[2] * high + cos(rad(a)) * long
						if abs(x) < wide * 0.48 and y > 1 and y < high * 0.98 and i < branches then
							w:fineIf(stage > 1 and i % 2 == 0, function()
								w:bar(from[1], from[2] * high, -0.5, x, y, -0.5, 0.42 - stage * 0.06, pale, { shade = false }, false, 1.5)
							end)
							table.insert(grown, { x, y / high, a })
						end
					end
				end
				lines = grown
			end)
		end
		if o.lock then
			w:named("Lock", function()
				for side = -1, 1, 2 do
					Stone.chain(w, { -side * wide * 0.5, high * 0.94, -1.6 - side * 0.5 }, { side * wide * 0.5, high * 0.08, -1.6 - side * 0.5 }, 1.4, high * 0.11, "lockIron")
				end
				w:box(high * 0.2, high * 0.2, 1.4, 0, high * 0.44, -3, "lockIron", { r = { 0, 0, 45 } })
				w:box(high * 0.13, high * 0.13, 1.6, 0, high * 0.44, -3.1, "gold", { r = { 0, 0, 45 } })
				w:cyl(high * 0.045, 1.8, 0, high * 0.45, -3.2, "hole", { r = { 90, 0, 0 } })
			end)
		end
	end)
end

-- the seals between the courts, each between two carved posts
function Realm.innerSeals(w: W, post: ((number) -> ())?)
	for i = 2, 8 do
		w:alwaysColour(function()
			w:object(0, 0, Realm.gap(i), 180, function()
				Realm.seal(w, i, 22, 15, { cols = 4, rows = 3, power = 0.6 })
				w:seal(i, function()
					w:mark("barrier", 0, 20, 0, { 22, 40, 2 })
				end)
			end)
		end)
		w:object(0, 0, Realm.gap(i), 180, function()
			for side = -1, 1, 2 do
				w:put(side * 12.6, 0, 0, 0, function()
					if post then
						post(side)
						return
					end
					w:on(4, 2, 4.4, 0, -0.3, 0, "base")
					w:on(2.8, 13.4, 3, 0, 1.7, 0, "stone")
					w:on(3.4, 0.8, 3.6, 0, 9.4, 0, "trimStone")
					w:on(3.6, 1, 3.8, 0, 15, 0, "trimStone")
					w:spire(3, 3.4, 3, 0, 16, 0, "stoneB")
					for k = 0, 2 do
						Stone.glyph(w, 0, 4 + k * 2.2, -1.55, 1, "groove")
					end
				end)
			end
		end)
	end
end

-- ───────────── the great gate ─────────────
-- the arch over the great gate and the jambs that carry it. Its middle broke out and floats
function Realm.arch(w: W)
	-- the arch springs from the jambs and is broken in the middle
	w:put(0, 36, 1, 0, function()
		Stone.arch(w, 66, 24, 5, 7, 17, "stone", function(i)
			return i <= 5 or i >= 14
		end)
		Stone.arch(w, 77, 30, 1.5, 8.4, 17, "trimStone", function(i)
			return i <= 5 or i >= 15
		end)
	end)
	for k = 1, 5 do
		local a = math.pi * (0.33 + k * 0.066)
		w:put(-cos(a) * 36, 36 + sin(a) * 26.4 + w:rand(-1, 2.4), 1 + w:rand(-2, 2), 0, function()
			w:moving("bob", 0.8, 5 + k * 0.6, function()
				w:box(6.6, 5.2, 7, 0, 0, 0, if k % 2 == 0 then "stone" else "stoneB", { r = { w:rand(-12, 12), w:rand(-14, 14), 90 - math.deg(a) + w:rand(-14, 14) } })
				Stone.glyph(w, 0, 0, 3.8, 1.9, "sealLight")
			end)
		end)
	end
	-- jambs, so the seal has something to hold on to
	for side = -1, 1, 2 do
		w:on(4, 37, 6, side * 32, -0.6, 0, "stone")
		w:on(5.4, 3, 7.6, side * 32, -0.6, 0, "base")
		w:on(5.4, 2.4, 7.6, side * 32, 35, 0, "trimStone")
		for k = 0, 4 do
			w:put(side * 32, 6 + k * 6.2, 0, 0, function()
				Stone.glyph(w, 0, 0, 3.1, 2, "sealLight")
				w:fine(function()
					Stone.glyph(w, 0, 0, -3.1, 2, "sealLight")
				end)
			end)
		end
	end
end

-- The great gate that carries seal 1: two colossal wardens of stone with the arch between them. post(side) draws what stands at each side instead of a warden, about 28 wide and 66 high
function Realm.gate(w: W, post: ((number) -> ())?)
	w:alwaysColour(function()
		for side = -1, 1, 2 do
			w:object(side * 47, -1, 11, 180, function()
				if post then
					post(side)
				else
					w:put(0, 0, 0, side * 9, function()
						Stone.warden(w, 68, "sealLight")
					end)
				end
			end)
		end
		w:object(0, 0, 14, 0, function()
			Realm.arch(w)
		end)
		w:object(0, 0, 15, 180, function()
			Realm.seal(w, 1, 60, 34, { cols = 8, rows = 5, lock = true })
			w:mark("barrier", 0, 17, 0, { 60, 34, 3 })
		end)
	end)
end

-- the last gate at the far end: when it breaks, a door of light leads to the next land
function Realm.wayOn(w: W)
	w:alwaysColour(function()
		w:object(0, 0, Realm.LAST, 180, function()
			Realm.seal(w, 9, 26, 26, { cols = 4, rows = 4, lock = true, tone = "next" })
			w:seal(9, function()
				w:mark("barrier", 0, 20, 0, { 26, 40, 3 })
			end)
		end)
		w:object(0, 0, Realm.LAST - 1, 180, function()
			for side = -1, 1, 2 do
				w:put(side * 18, 0, 0, 0, function()
					w:on(11, 5, 12, 0, -0.5, 0, "base")
					w:on(8.6, 27, 9, 0, 4.5, 0, "stone")
					w:on(9.8, 1.6, 10.2, 0, 14, 0, "trimStone")
					w:on(10.4, 2.2, 10.8, 0, 31, 0, "trimStone")
					w:on(3, 32, 3.4, -side * 4.2, 0, -3.6, "stoneB")
					w:spire(8.4, 15, 8.4, 0, 33.2, 0, "slateRoof")
					for k = 0, 4 do
						Stone.glyph(w, 0, 7 + k * 4.4, -4.7, 2, "nextLight")
					end
				end)
			end
			w:put(0, 27, 0, 0, function()
				Stone.arch(w, 30, 14, 4.4, 8, 11, "stone")
				Stone.arch(w, 39, 18.6, 1.4, 9, 11, "trimStone")
			end)
			-- behind it: the bright page
			w:put(0, 0, 5, 0, function()
				w:box(27, 28, 0.5, 0, 14, 0, "nextDoor", { shade = false })
				w:cyl(27, 0.5, 0, 27.6, 0, "nextDoor", { r = { 90, 0, 0 }, shade = false })
				for k = 1, 3 do
					w:on(21 - k * 5, 25 + k * 2, 0.3, 0, 0, -0.3 - k * 0.2, "nextLight", { a = 0.16 + k * 0.06, shade = false })
				end
			end)
		end)
	end)
end

-- the way back to the lobby: a small arch with blue light, facing the arrival point
function Realm.home(w: W, x: number, z: number)
	w:alwaysColour(function()
		w:object(x, 0, z, Kit.facing(x, z, 0, 66), function()
			Realm.waygate(w, "Vigil Hold", "homeGlow", "homePale")
		end)
	end)
	w:put(x, 0, z, Kit.facing(x, z, 0, 66), function()
		w:mark("home", 0, 5, -5, { 11, 10, 8 })
	end)
end

-- an arch about 17 high with a sheet of light in it, and the name of the place it leads to
function Realm.waygate(w: W, name: string, glow: string, pale: string)
	w:on(17, 1, 9, 0, -0.5, 0, "base", { solid = true })
	for side = -1, 1, 2 do
		w:on(3.4, 11, 4, side * 5.6, 0, 0, "homeStone")
		w:on(4.4, 1.6, 5, side * 5.6, 0.4, 0, "base")
		w:on(4.2, 1.2, 4.8, side * 5.6, 10.4, 0, "trimStone")
		for k = 0, 1 do
			Stone.glyph(w, side * 5.6, 4 + k * 3, -2.1, 1.3, glow)
		end
	end
	w:put(0, 11, 0, 0, function()
		Stone.arch(w, 8.4, 4.6, 2.8, 3.8, 5, "homeStone")
	end)
	w:put(0, 16.6, 0, 0, function()
		w:box(2.2, 2.2, 4.4, 0, 0, 0, "trimStone", { r = { 0, 0, 45 } })
		w:box(1.2, 1.2, 4.8, 0, 0, 0, glow, { r = { 0, 0, 45 }, shade = false })
	end)
	w:on(8.2, 11.4, 0.4, 0, 0.4, 0.3, glow, { a = 0.7, shade = false })
	w:cyl(8.2, 0.4, 0, 11.4, 0.3, glow, { r = { 90, 0, 0 }, a = 0.7, shade = false })
	w:put(0, 8, 0, 0, function()
		w:moving("spin", 1, 9, function()
			w:put(0, 0, 0, 0, function()
				for k = 0, 8 do
					w:fineIf(k % 3 == 1, function()
						w:box(1.9, 0.26, 0.3, sin(rad(k * 40)) * 3, cos(rad(k * 40)) * 3, 0, pale, { r = { 0, 0, -k * 40 }, shade = false })
					end)
				end
			end, 90)
		end, 0, 0)
	end, -90)
	w:box(12, 2, 0.6, 0, 1.6, -4.6, "hole", { r = { 14, 0, 0 } })
	w:sign(11.4, 1.7, 0, 1.65, -4.95, name, "sealPale", "title", { 14, 0, 0 })
	w:light(0, 7, -4, glow, 20, 0.9)
end

-- a slab with the story of what stands near it, at x, z and read from tx, tz. It never loses its colour, so it can also be
-- read on the white page
function Realm.plaque(w: W, x: number, z: number, tx: number, tz: number, name: string, lines: { string })
	w:alwaysColour(function()
		w:object(x, 0, z, Kit.facing(x, z, tx, tz), function()
			Stone.plaque(w, name, lines)
		end)
	end)
end

-- ───────────── on the land ─────────────
-- Puts n things on the slopes. pick(x, z, height, outside, steep) says what stands there: nil for nothing
function Realm.scatter(w: W, plot: Land.Plot, box: { number }, n: number, pick: (number, number, number, number, number) -> (() -> ())?)
	for k = 1, n do
		local x, z = w:rand(box[1], box[2]), w:rand(box[3], box[4])
		local h = plot.at(x, z)
		local steep = max(abs(plot.at(x + 6, z) - h), abs(plot.at(x - 6, z) - h), abs(plot.at(x, z + 6) - h), abs(plot.at(x, z - 6) - h)) / 6
		local draw = pick(x, z, h, Realm.clear(x, z), steep)
		if draw then
			w:object(x, h - 0.8, z, w:rand(360), function()
				w:fineIf(k % 2 == 0, draw)
			end)
		end
	end
end

-- Grass, flowers and small stones on the ground where nobody fights: the corners between the courts, behind the walls and at
-- the sides of the yard. n places where the land shows the material on. draw(i) stands on the ground there
function Realm.meadow(w: W, plot: Land.Plot, on: string, n: number, draw: (number) -> ())
	local laid = 0
	for _ = 1, n * 12 do
		local x, z = w:rand(-76, 76), w:rand(-930, 108)
		local h, top = plot.at(x, z)
		local yard = z > 14 and abs(x) > 32 and abs(x) < 54
		if laid < n and top == on and h > -2 and h < 7 and (yard or z < 10 and Realm.clear(x, z) < 5) and Realm.far(x, z) > 52 then
			laid += 1
			w:object(x, h, z, w:rand(360), function()
				draw(laid)
			end)
		end
	end
end

-- a leaning sheet of sunlight, long studs, from a hole in the leaves or walls. Points down along the current -y
function Realm.shaft(w: W, wide: number, long: number)
	w:fine(function()
		w:box(wide, long, wide * 0.4, 0, long / 2, 0, "shaft", { a = 0.022, shade = false })
		w:box(wide * 0.5, long, wide * 0.24, wide * 0.1, long / 2, 0, "shaft", { a = 0.03, shade = false })
	end)
end

-- ───────────── skyline ─────────────
-- The palace of The Last Page: slim towers on a rock in the sky, very far away
function Realm.palace(w: W, s: number)
	w:put(0, 0, 0, 0, function()
		w:spire(90 * s, 90 * s, 70 * s, 0, 0, 0, "farRock")
		w:spire(44 * s, 70 * s, 40 * s, 30 * s, 0, 0, "farRockB")
	end, 180)
	w:on(88 * s, 5 * s, 68 * s, 0, -1 * s, 0, "farRockB")
	for i, t in { { 0, 0, 14, 92 }, { -16, 6, 10, 66 }, { 17, 4, 10, 70 }, { -30, -4, 8, 44 }, { 31, -2, 8, 48 }, { -8, -12, 8, 54 }, { 9, -13, 7, 48 }, { -22, -16, 6, 34 }, { 23, -16, 6, 36 } } do
		w:on(t[3] * s, t[4] * s, t[3] * s, t[1] * s, 4 * s, t[2] * s, "farRockB", { tint = (i % 3) * 0.06 })
		w:spire(t[3] * 1.2 * s, t[4] * 0.5 * s, t[3] * 1.2 * s, t[1] * s, (4 + t[4]) * s, t[2] * s, "farRock", { tint = -0.16 })
	end
end

-- The Sleeping Giant, one of the eight wardens, lying on its side along the horizon under a coat of forest
function Realm.giant(w: W, s: number)
	local function rock(sx: number, sy: number, sz: number, x: number, y: number, r: number, c: string, t: number?)
		w:box(sx * s, sy * s, sz * s, x * s, y * s, 0, c, { r = { 0, 0, r }, tint = t })
	end
	-- the head, turned to the sky: brow, nose, lips, chin and beard
	rock(46, 40, 46, -118, 26, 8, "farRock")
	rock(16, 12, 30, -108, 48, 26, "farRockB")
	rock(12, 16, 12, -124, 52, -34, "farRockB", 0.05)
	rock(12, 8, 18, -136, 46, -10, "farRock")
	rock(16, 14, 24, -148, 36, -24, "farRockB")
	-- the shoulder, the chest, the arm over it, the hip, the knees
	rock(70, 62, 60, -60, 30, -14, "farRock", -0.06)
	rock(84, 54, 60, -4, 26, 6, "farRockB")
	rock(92, 22, 26, -10, 56, -9, "farRock")
	rock(74, 58, 60, 66, 26, 12, "farRock", -0.04)
	rock(80, 34, 44, 118, 34, 34, "farRockB")
	rock(70, 34, 44, 166, 26, -40, "farRock")
	for k = 0, 9 do
		w:put((-84 + k * 25) * s, (52 + sin(k * 1.4) * 8) * s, (k % 3 - 1) * 14 * s, 0, function()
			Wild.farPine(w, 22 * s)
		end)
	end
end

export type Sky = { high: number?, snow: number?, plain: number?, sea: boolean?, giant: boolean?, palace: boolean?, back: boolean?, extra: (() -> ())? }
-- far mountains all around, standing on a wide dark plain. sea = true leaves the plain out where the land has its own water.
-- back = false leaves out the mountain behind the arrival, where something else hides it
function Realm.sky(w: W, o: Sky)
	local high = o.high or 330
	w:far(function()
		w:object(0, (o.plain or -92) - 10, -445, 0, function()
			w:colourFirst()
			if o.sea then
				w:box(2000, 20, 600, 0, 0, -1045, "farPlain", { shade = false })
				w:box(2000, 20, 640, 0, 0, 1025, "farPlain", { shade = false })
				for side = -1, 1, 2 do
					w:box(596, 20, 1450, side * 702, 0, -20, "farPlain", { shade = false })
				end
			else
				w:box(2000, 20, 2040, 0, 0, -300, "farPlain", { shade = false })
				w:box(2000, 20, 700, 0, 0, 1060, "farPlain", { shade = false })
			end
			w:box(2000, 20, 2000, 0, 0, -2310, "farPlain", { shade = false })
			for side = -1, 1, 2 do
				w:box(2000, 20, 2040, side * 1990, 0, -300, "farPlain", { shade = false })
			end
		end)
		for i, m in { { -640, -1210, 560, 1.1 }, { -230, -1590, 720, 1.35 }, { 330, -1540, 640, 1.15 }, { 700, -1160, 580, 1.1 }, { -900, -120, 560, 0.94 }, { -780, 380, 520, 0.8 }, { 900, 40, 560, 0.9 }, { 720, 520, 520, 0.76 }, { 0, 860, 620, 0.8 }, { -960, -720, 760, 1.4 }, { 980, -640, 760, 1.34 }, { -1150, -1500, 860, 1.6 }, { 1150, -1650, 900, 1.6 } } do
			if i ~= 9 or o.back ~= false then
				w:object(m[1], o.plain or -92, m[2], Kit.facing(m[1], m[2], 0, 0), function()
					Wild.mountain(w, m[3], high * m[4], (o.snow or 0.62) + (i % 3) * 0.05)
				end)
			end
		end
		if o.palace ~= false then
			w:object(-400, 400, -1360, 20, function()
				w:colourFirst()
				w:moving("bob", 6, 16, function()
					Realm.palace(w, 2.1)
				end)
			end)
		end
		if o.giant ~= false then
			w:object(560, (o.plain or -92) + 10, -1080, Kit.facing(560, -1080, 0, -200), function()
				w:colourFirst()
				Realm.giant(w, 1.3)
			end)
		end
		if o.extra then
			o.extra()
		end
	end)
end

return Realm
