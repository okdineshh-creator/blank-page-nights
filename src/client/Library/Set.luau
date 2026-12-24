--!strict
-- The props of the Endless Library: shelf rings, reading desk, ink vessel, open book and the two wings.
-- Every function returns a finished Kit sheet. Colours are names, so a wing can repaint a whole piece (Set.Paints).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ranks = require(script.Parent.Ranks)
local Stones = require(script.Parent.Stones)

type Builder = Kit.Builder
type Sheet = Kit.Sheet
export type Paint = { [string]: { color: Color3, neon: boolean? } }

local Set = {}

Set.Bays = 14 -- bookcases in one ring
Set.Radius = 72 -- from the vessel to the front of the shelves
Set.Tall = 18 -- one ring

local rand = Kit.Ease.rand

-- ───────────────────────── colours ─────────────────────────
local function paints(list: { [string]: string }): Paint
	local out: Paint = {}
	for name, code in list do
		local neon = string.sub(code, 1, 1) == "*" -- a star means it glows
		out[name] = { color = Color3.fromHex(if neon then string.sub(code, 2) else code), neon = neon }
	end
	return out
end

-- night: before anything happens. bright: the wing above. burning: the archive below.
Set.Paints = {
	night = paints({
		stone = "6A665F", stoneB = "55524E", trimStone = "857F74", glass = "*D9822F", iron = "1C1D22",
		case = "33261F", back1 = "120D0B", back2 = "120D0B", back3 = "17110E", back4 = "0C0908", board = "46352A", trim = "8C6C38", lamp = "*D9923F", band = "9A7A40",
		b1 = "4A2226", b2 = "25344C", b3 = "2C4136", b4 = "574130", b5 = "3D3548", b6 = "6E5838", b7 = "857A62",
	}),
	bright = paints({
		stone = "DDD5C6", stoneB = "C6BCA9", trimStone = "F2EBDD", glass = "*F4DDA6", iron = "A87C2C",
		case = "E6DCC8", back1 = "7E5A30", back2 = "8E6636", back3 = "A0753E", back4 = "6C4C28", board = "F0E8D8", trim = "DDA63A", lamp = "*FFE3A0", band = "D09A2E",
		b1 = "9A5040", b2 = "C8A468", b3 = "557590", b4 = "AE7C40", b5 = "74855E", b6 = "8A4C52", b7 = "DCCBA4",
	}),
	burning = paints({
		stone = "2A2024", stoneB = "1F171B", trimStone = "3C2A2A", glass = "*FF6A1E", iron = "120A0C",
		case = "170C12", back1 = "*7E1A06", back2 = "*C93A0A", back3 = "*FF7A1C", back4 = "1C0A0C", board = "2A1216", trim = "7A2B14", lamp = "*FF8A2B", band = "C2481A",
		b1 = "120A10", b2 = "2B0F14", b3 = "1B1016", b4 = "3A1412", b5 = "0E090D", b6 = "4A1610", b7 = "24141A",
	}),
} :: { [string]: Paint }

local function coat(color: Color3, neon: boolean?): { color: Color3, neon: boolean? }
	return { color = color, neon = neon }
end

-- the same shelves once something rare has lit them up: every glow and every bit of gold takes the find's own colour
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local function light(wing: string, c: Color3): Paint
	local paint: Paint = table.clone(Set.Paints[wing])
	paint.lamp = coat(c:Lerp(WHITE, 0.45), true)
	paint.glass = coat(c:Lerp(if wing == "burning" then BLACK else WHITE, 0.2), true)
	paint.trim = coat(c:Lerp(WHITE, 0.15))
	paint.band = coat(c)
	if wing == "burning" then
		paint.back1 = coat(c:Lerp(BLACK, 0.62), true)
		paint.back2 = coat(c:Lerp(BLACK, 0.3), true)
		paint.back3 = coat(c:Lerp(WHITE, 0.15), true)
		paint.trim = coat(c:Lerp(BLACK, 0.5))
	end
	return paint
end
for _, steps in { Ranks.rarity, Ranks.beast } do
	for _, step in steps do
		if step.order >= 4 then
			for _, wing in { "night", "bright", "burning" } do
				Set.Paints[wing .. step.id] = light(wing, step.color)
			end
		end
	end
end
Set.Paints.devil = light("burning", Ranks.devil.color)
-- every light is out
Set.Paints.void = paints({
	stone = "15111C", stoneB = "100D16", trimStone = "1B1624", glass = "0A0710", iron = "08060C",
	case = "0D0914", back1 = "050308", back2 = "050308", back3 = "060409", back4 = "040206", board = "130E1C", trim = "1A1322", lamp = "1A0F18", band = "171020",
	b1 = "110C1B", b2 = "150C16", b3 = "0B1018", b4 = "160F12", b5 = "0C1214", b6 = "170B11", b7 = "171420",
})

-- What the big scenery is made of, by the name of its colour, so that it looks like the world outside. The Kit itself
-- knows only a few materials and gets those; Canvas knows them all.
local REAL = {
	stone = "limestone", stoneB = "slate", trimStone = "limestone", base = "cobble", slab = "granite", iron = "metal", gold = "metal", goldBright = "metal",
	case = "wood", board = "wood", timber = "wood", cloth = "cloth", clothB = "cloth", clothTrim = "cloth", crust = "basalt", rock = "basalt", lava = "lava",
	leather = "leather", leatherDark = "leather", cover = "leather", wine = "leather", teal = "leather", plum = "leather", moss = "leather",
} :: { [string]: string }
local POLISHED = { stone = "marble", stoneB = "marble", trimStone = "smooth", base = "marble" } :: { [string]: string } -- the bright wing
local function finish(s: Builder, polished: boolean?): Sheet
	for _, shape in s.shapes do
		if shape.mat ~= "neon" then
			shape.mat = (if polished then POLISHED[shape.color] else nil) or REAL[shape.color] or shape.mat
		end
	end
	return s:finish()
end

local function start(id: string, paint: Paint?): Builder
	local s = Kit.Sheet.new(id)
	for name, p in (paint or {}) :: Paint do
		s.colors[name] = p.color
	end
	return s
end

-- ───────────────────────── shelves ─────────────────────────
-- One ring of the tower: stone piers, dark wood between them and here and there a tall window with the evening behind it.
-- far = the cheap version for rings that are never seen up close.
function Set.isWindow(seed: number, bay: number): boolean
	return (bay + seed * 3) % 7 == 0
end
function Set.ring(seed: number, far: boolean): Sheet
	local s = start("ring", Set.Paints.night)
	local n, radius, tall = Set.Bays, Set.Radius, Set.Tall
	local wide = 2 * radius * math.tan(math.pi / n)
	for bay = 1, n do
		local a = bay / n * 360
		local r = math.rad(a)
		local b = s:bone("Bay" .. bay, "Root", { math.sin(r) * radius, 0, -math.cos(r) * radius }, { 0, -a, 0 })
		-- a ledge under every row and a pier between the cases
		s:box(b, { wide + 2.6, 1.5, 9 }, { 0, 0.45, -2.5 }, "stone")
		s:box(b, { 4.4, tall, 8.4 }, { wide / 2, tall / 2, -2.6 }, "stoneB")
		if not far then
			s:box(b, { wide + 3, 0.5, 10 }, { 0, 1.3, -2.4 }, "trimStone", { d = 2 })
			s:cyl(b, 2.7, tall, { wide / 2, tall / 2, 1.9 }, "stone")
			s:box(b, { 5.6, 1.5, 10.4 }, { wide / 2, tall - 1.1, -2.2 }, "trimStone", { d = 2 })
			s:box(b, { 5.2, 1.2, 9.8 }, { wide / 2, 2, -2.2 }, "trimStone", { d = 3 })
			-- an iron lantern on the pier
			s:ball(b, { 1, 1.5, 1 }, { wide / 2, tall * 0.52, 4.2 }, "lamp", { mat = "neon" })
			s:box(b, { 1.7, 0.3, 1.7 }, { wide / 2, tall * 0.52 + 1.1, 4.2 }, "iron", { d = 2 })
			s:box(b, { 1.5, 0.26, 1.5 }, { wide / 2, tall * 0.52 - 1, 4.2 }, "iron", { d = 2 })
			s:box(b, { 0.3, 0.3, 2.4 }, { wide / 2, tall * 0.52 + 1.4, 3.2 }, "iron", { d = 3 })
		end
		if Set.isWindow(seed, bay) then
			-- glass, its pointed top, and the wall around it
			s:box(b, { 11.4, 10, 0.6 }, { 0, 6.6, -5 }, "glass", { mat = "neon" })
			s:box(b, { 8.06, 8.06, 0.6 }, { 0, 11.4, -5 }, "glass", { mat = "neon", rot = { 0, 0, 45 } })
			for side = -1, 1, 2 do
				s:box(b, { wide / 2 - 7, tall, 5.4 }, { side * (wide / 4 + 1.4), tall / 2, -4.2 }, "stoneB")
				s:box(b, { 2, 10.4, 7 }, { side * 6.6, 6.4, -3.2 }, "trimStone")
				s:box(b, { 2, 9.4, 7 }, { side * 3.6, 14.4, -3.2 }, "trimStone", { rot = { 0, 0, side * 45 } })
				s:box(b, { 6, 5, 5.4 }, { side * 5.6, 16.6, -4.4 }, "stoneB")
			end
			if not far then
				s:box(b, { 0.5, 15.4, 0.9 }, { 0, 9, -4.7 }, "iron")
				for k = 0, 2 do
					s:box(b, { 11, 0.4, 0.9 }, { 0, 4.4 + k * 3.4, -4.7 }, "iron", { d = 2 })
				end
				for side = -1, 1, 2 do
					s:box(b, { 0.3, 12, 0.8 }, { side * 2.9, 7.4, -4.7 }, "iron", { d = 3 })
				end
			end
			continue
		end
		-- what shines through behind the books: hot and dark patches wander around the ring, the lower shelf is always the hotter one
		local heat = math.sin(bay * 0.9 + seed * 1.7) + 0.7 * math.sin(bay * 2.3 - seed * 0.8)
		local low = if heat > 0.75 then 3 elseif heat > -0.15 then 2 elseif heat > -1 then 1 else 4
		s:box(b, { wide + 3, tall, 1 }, { 0, tall / 2, -6.4 }, "back" .. low)
		s:box(b, { wide + 3, tall / 2, 0.6 }, { 0, tall * 0.75, -6 }, "back" .. ({ 4, 1, 2, 4 })[low], { d = 2 })
		s:box(b, { wide - 3, 0.7, 5.4 }, { 0, 9.55, -3.3 }, "board")
		if far then
			for row = 0, 1 do
				local x = -wide / 2 + 2.6
				for k = 1, 3 do
					local q = seed * 7 + bay * 31 + row * 11 + k * 3.7
					local w = (wide - 5.6) / 3
					local h = 5 + rand(q) * 2.2
					s:box(b, { w - 0.5, h, 4 }, { x + w / 2, 1.5 + row * 8.4 + h / 2, -3.6 }, "b" .. (1 + math.floor(rand(q + 0.4) * 7)), { mat = "wood" })
					x += w
				end
			end
			continue
		end
		for _, x in { -wide / 2 + 2.7, 0, wide / 2 - 2.7 } do
			s:box(b, { 0.9, tall - 2, 5.8 }, { x, tall / 2 + 0.4, -3.2 }, "case")
		end
		s:box(b, { wide - 4, 1.1, 6 }, { 0, tall - 0.9, -3.2 }, "case")
		s:box(b, { wide - 5, 0.3, 0.4 }, { 0, 9.55, -0.5 }, "trim", { mat = "metal", d = 2 })
		-- whole sets of thin volumes, single thick ones between them, some fallen over, some lying down
		for half = 0, 1 do
			for row = 0, 1 do
				local from = -wide / 2 + 3.4 + half * (wide / 2 - 2.9)
				local x, last, k = from, from + wide / 2 - 4, 0
				local floor = if row == 0 then 1.55 else 9.9
				while last - x > 1.1 do
					k += 1
					local q = seed * 13 + bay * 29 + row * 17 + half * 41 + k * 5.3
					local kind = rand(q + 0.7)
					local c = "b" .. (1 + math.floor(rand(q + 0.9) * 7))
					local w = if kind < 0.55 then 3.6 + rand(q) * 3.4 else 1.2 + rand(q) * 1.3
					if last - x - w < 1.3 then
						w = last - x
					end
					local h = 4.6 + rand(q + 0.3) * 2
					local z = -3 - rand(q + 0.2) * 0.9
					if kind < 0.55 then
						s:box(b, { w - 0.16, h, 4.2 }, { x + w / 2, floor + h / 2, z }, c, { mat = "wood" }) -- planks look just like a row of spines
					elseif kind > 0.9 and w > 1.6 then
						for j = 0, 2 do
							s:box(b, { w - 0.2 - j * 0.24, 1.1, 4.4 }, { x + w / 2, floor + 0.55 + j * 1.12, z }, "b" .. (1 + math.floor(rand(q + j) * 7)), { rot = { 0, j * 5 - 4, 0 }, d = if j == 0 then 1 else 2 })
						end
					else
						s:box(b, { w - 0.14, h + 0.6, 4.6 }, { x + w / 2, floor + h / 2 + 0.3, z }, c, { mat = "cloth", rot = { 0, 0, if kind > 0.84 then -8 else 0 } })
						s:box(b, { w - 0.08, 0.36, 0.2 }, { x + w / 2, floor + h * 0.78, z + 2.3 }, "band", { d = 3 })
						s:box(b, { w - 0.08, 0.36, 0.2 }, { x + w / 2, floor + h * 0.26, z + 2.3 }, "band", { d = 3 })
					end
					x += w + (if kind > 0.84 and kind <= 0.9 then 0.8 else 0)
				end
			end
		end
	end
	local sheet = finish(s)
	for _, shape in sheet.shapes do
		-- the Kit has no planks and no leather; "wood" and "cloth" on a book mean those
		if string.match(shape.color, "^b%d$") then
			shape.mat = if shape.mat == "wood" then "planks" elseif shape.mat == "cloth" then "leather" else shape.mat
		end
	end
	return sheet
end

-- The edge where the library tears like a page: white paper hanging from the upper half, burnt paper standing on the lower one.
function Set.tear(up: boolean): Sheet
	local s = start("tear")
	s:palette({ paper = "FFF9EC", under = "E9CF9C", char = "140A10", ember = "FF6A1E" })
	local n, radius = 52, Set.Radius + 0.6
	local side = if up then -1 else 1
	for i = 1, n do
		local a = i / n * 360 + rand(i * 1.7) * 4
		local r = math.rad(a)
		local size = 5.4 + rand(i * 3.3) * 6.5
		local x, z = math.sin(r), -math.cos(r)
		local tilt = 45 + (rand(i * 4.1) - 0.5) * 34
		s:box("Root", { size, size, 0.5 }, { x * radius, 0, z * radius }, if up then "paper" else "char", { rot = { 0, -a, tilt } })
		s:box("Root", { size + 1.3, size + 1.3, 0.4 }, { x * (radius + 0.7), side * 0.9, z * (radius + 0.7) }, if up then "under" else "ember", { rot = { 0, -a, tilt + 9 }, mat = if up then "smooth" else "neon", d = 2 })
	end
	return finish(s)
end

-- ───────────────────────── books lying about ─────────────────────────
-- A closed book on its side: cover, pages and spine. The spine faces -x.
local function closedBook(s: Builder, bone: string, w: number, h: number, l: number, at: { number }, yaw: number, cover: string)
	local r = math.rad(yaw)
	local function off(x: number, y: number, z: number): { number }
		return { at[1] + math.cos(r) * x + math.sin(r) * z, at[2] + y, at[3] - math.sin(r) * x + math.cos(r) * z }
	end
	local rot = { 0, yaw, 0 }
	s:box(bone, { w, h * 0.16, l }, off(0, h * 0.08, 0), cover, { rot = rot })
	s:box(bone, { w, h * 0.16, l }, off(0, h * 0.92, 0), cover, { rot = rot })
	s:box(bone, { w * 0.93, h * 0.7, l * 0.94 }, off(w * 0.02, h * 0.5, 0), "page", { rot = rot })
	s:cyl(bone, h, l, off(-w * 0.48, h * 0.5, 0), cover, { rot = { 90, yaw, 0 } })
	s:box(bone, { w * 0.1, h * 1.04, l * 0.1 }, off(-w * 0.44, h * 0.5, l * 0.28), "gold", { rot = rot, mat = "metal", d = 2 })
	s:box(bone, { w * 0.1, h * 1.04, l * 0.1 }, off(-w * 0.44, h * 0.5, -l * 0.28), "gold", { rot = rot, mat = "metal", d = 2 })
end

-- ───────────────────────── the reading desk ─────────────────────────
-- Where the candles stand: angle from the front, distance, height, thickness. The tall ones stand on iron.
Set.Candles = {
	{ a = -47, r = 21, h = 6.5, w = 2.2 },
	{ a = 62, r = 22.5, h = 8.5, w = 2.3 },
	{ a = -82, r = 22, h = 10.5, w = 2.1 },
	{ a = 98, r = 23, h = 13, w = 2.2 },
	{ a = -118, r = 21.5, h = 15, w = 2.3 },
	{ a = 131, r = 20.5, h = 17.5, w = 2.1 },
	{ a = -152, r = 20, h = 20, w = 2.3 },
	{ a = 166, r = 21.5, h = 22.5, w = 2.2 },
}
local function around(a: number, r: number, y: number): Vector3
	return Vector3.new(math.sin(math.rad(a)) * r, y, -math.cos(math.rad(a)) * r)
end
function Set.wick(i: number): Vector3
	local c = Set.Candles[i]
	return around(c.a, c.r, c.h + 1.5)
end
-- Little ones around them. Each is lit together with the big candle number `with`.
Set.Small = {
	{ a = -39, r = 22.4, h = 3.4, with = 1 }, { a = -52, r = 24.6, h = 2.4, with = 1 }, { a = 54, r = 25, h = 4.2, with = 2 }, { a = 71, r = 21.4, h = 2.8, with = 2 },
	{ a = -92, r = 24.6, h = 5, with = 3 }, { a = 88, r = 25.4, h = 6, with = 4 }, { a = -128, r = 24.4, h = 7.6, with = 5 }, { a = 122, r = 24.2, h = 8.6, with = 6 },
	{ a = -163, r = 23.4, h = 9.6, with = 7 }, { a = 178, r = 21, h = 6.4, with = 7 }, { a = 155, r = 23.6, h = 11, with = 8 },
}
function Set.littleWick(i: number): Vector3
	local c = Set.Small[i]
	return around(c.a, c.r, c.h + 1)
end

function Set.desk(): Sheet
	local s = start("desk")
	s:palette({
		stone = "6E6A64", stoneB = "524F4C", base = "45423F", trimStone = "8A8479", slab = "2E2D35", iron = "24252C", gold = "9C7A3C", goldBright = "C9A24E",
		page = "DCCDAA", pageOld = "BBA882", wax = "CDB78C", waxShade = "AE9468", wine = "54202A", teal = "24404A", plum = "38304E", moss = "3A4630", ink = "14121A", feather = "8E8B8A", featherDeep = "6A686C", red = "7E1E2C", glass = "BFE3F2",
	})
	local m = Stones.new(s)
	-- the top: a round slab of dark stone with the star of the Ink Knights in brass, as on the floor of the lobby
	s:cyl("Root", 67, 2.4, { 0, -1.3, 0 }, "trimStone")
	s:cyl("Root", 65.4, 2, { 0, -0.96, 0 }, "stoneB")
	s:cyl("Root", 54.6, 2.02, { 0, -0.96, 0 }, "gold")
	s:cyl("Root", 53.6, 2.04, { 0, -0.96, 0 }, "slab")
	s:cyl("Root", 35, 2.06, { 0, -0.96, 0 }, "gold", { d = 2 })
	s:cyl("Root", 34.2, 2.08, { 0, -0.96, 0 }, "slab")
	for k = 0, 7 do
		-- a ray is folded in the middle: one half catches the light, the other does not
		local long = if k % 2 == 0 then 26 else 20.6
		local r = math.rad(k * 45)
		local tip, foot = { math.sin(r) * long, 0.12, math.cos(r) * long }, { math.sin(r) * 9, 0.12, math.cos(r) * 9 }
		for side = -1, 1, 2 do
			local q = r + side * 0.27
			s:tri("Root", tip, foot, { math.sin(q) * 11.4, 0.12, math.cos(q) * 11.4 }, 0.1, if side < 0 then "goldBright" else "gold", { d = if k % 2 == 0 then 1 else 2 })
		end
	end
	m:fine(2, function()
		for k = 1, 20 do
			m:put(math.sin(math.rad(k * 18)) * 30, 0.06, -math.cos(math.rad(k * 18)) * 30, { 0, -k * 18, 0 }, function()
				m:put(0, 0, 0, { 90, 0, 0 }, function()
					m:letter(k * 3, 0, 0, 0, 2, "goldBright")
				end)
			end)
		end
	end)
	-- the edge and the pillar it stands on
	s:cyl("Root", 62, 2.4, { 0, -3.4, 0 }, "stoneB")
	s:cyl("Root", 63, 0.7, { 0, -4.8, 0 }, "iron")
	s:cyl("Root", 57, 3, { 0, -6.6, 0 }, "base")
	s:cyl("Root", 44, 4, { 0, -10, 0 }, "stone")
	s:cyl("Root", 46, 1, { 0, -12.4, 0 }, "trimStone")
	s:cyl("Root", 25, 60, { 0, -42, 0 }, "stoneB")
	for i = 1, 16 do
		local a = i * 22.5
		m:put(math.sin(math.rad(a)) * 31.4, 0, -math.cos(math.rad(a)) * 31.4, { 0, -a, 0 }, function()
			m:on(3.4, 3.4, 3, 0, -5.4, 0, "stone")
			m:fine(3, function()
				m:box(1.4, 1.4, 0.6, 0, -3.6, -1.5, "gold", { 0, 0, 45 })
			end)
		end)
	end
	for i = 1, 8 do
		local a = i * 45
		m:put(math.sin(math.rad(a)) * 13.4, 0, -math.cos(math.rad(a)) * 13.4, { 0, -a, 0 }, function()
			m:on(4, 52, 5, 0, -66, 0, "stone")
		end)
	end

	for i, c in Set.Candles do
		local p = Set.wick(i)
		local x, z = p.X, p.Z
		local up = if c.h > 9 then c.h * 0.52 else 0.2
		if c.h > 9 then
			-- a stand of black iron
			s:cyl("Root", c.w * 1.9, 0.5, { x, 0.3, z }, "iron")
			s:cyl("Root", c.w * 1.3, 0.5, { x, 0.7, z }, "gold", { d = 2 })
			s:cyl("Root", 0.8, up, { x, up / 2 + 0.2, z }, "iron")
			s:ball("Root", { 1.6, 1.1, 1.6 }, { x, up * 0.5, z }, "gold", { d = 2 })
			s:ball("Root", { 1.4, 1.6, 1.4 }, { x, up - 0.5, z }, "iron", { d = 2 })
		end
		s:cyl("Root", c.w * 1.9, 0.4, { x, up + 0.3, z }, "iron")
		s:cyl("Root", c.w * 1.5, 0.5, { x, up + 0.5, z }, "gold", { d = 2 })
		for k = 1, 6 do
			local q = math.rad(k * 60 + i * 20)
			s:box("Root", { 0.3, 1.1, 0.3 }, { x + math.sin(q) * c.w * 0.86, up + 0.9, z + math.cos(q) * c.w * 0.86 }, "iron", { rot = { 0, k * 60 + i * 20, 0 }, d = 3 })
		end
		local long = c.h + 0.6 - up
		s:cyl("Root", c.w, long, { x, up + long / 2, z }, "wax")
		s:ball("Root", { c.w * 1.1, 0.8, c.w * 1.1 }, { x, c.h + 0.5, z }, "wax")
		for k = 1, 5 do
			local q = i * 9.1 + k
			local a = rand(q) * 6.28
			local run = math.min(1.4 + rand(q + 0.5) * long * 0.6, long * 0.9)
			s:ball("Root", { 0.66, run, 0.66 }, { x + math.cos(a) * c.w * 0.47, c.h + 0.5 - run * 0.42, z + math.sin(a) * c.w * 0.47 }, if k % 2 == 0 then "wax" else "waxShade", { d = if k < 3 then 1 else 2 })
		end
		s:cyl("Root", 0.24, 1, { x, c.h + 1.1, z }, "ink")
	end
	for i, c in Set.Small do
		local p = Set.littleWick(i)
		s:cyl("Root", 2.4, 0.3, { p.X, 0.2, p.Z }, "iron", { d = 2 })
		s:cyl("Root", 1.5, c.h, { p.X, c.h / 2 + 0.2, p.Z }, if i % 2 == 0 then "wax" else "waxShade")
		s:ball("Root", { 1.7, 0.5, 1.7 }, { p.X, c.h + 0.2, p.Z }, "wax", { d = 2 })
	end

	-- piles of books
	closedBook(s, "Root", 11, 2.6, 14, { -23.5, 0.1, 9 }, 24, "plum")
	closedBook(s, "Root", 10, 2.2, 12.6, { -23, 2.7, 9.4 }, 8, "wine")
	closedBook(s, "Root", 8.6, 2.4, 11.6, { -23.6, 4.9, 8.6 }, 36, "teal")
	closedBook(s, "Root", 7.6, 1.7, 10, { -23, 7.3, 9 }, 14, "moss")
	closedBook(s, "Root", 10, 2.4, 13, { 24.5, 0.1, 2.5 }, -20, "teal")
	closedBook(s, "Root", 9, 2.1, 11.6, { 24.6, 2.5, 2.2 }, -38, "wine")
	closedBook(s, "Root", 8, 2.0, 10.6, { -18.5, 0.1, -20.5 }, 52, "wine")

	-- a quill as tall as a mast, standing in its own pot
	s:stack("Root", { { 6, 0.6 }, { 5, 0.6 }, { 5.6, 2.4 }, { 4.2, 0.7 }, { 3, 0.8 } }, { 18.6, 0.1, -19 }, "iron")
	s:cyl("Root", 4.5, 0.36, { 18.6, 3.9, -19 }, "gold")
	s:cyl("Root", 5.9, 0.3, { 18.6, 1.4, -19 }, "gold", { d = 2 })
	s:bone("Quill", "Root", { 18.6, 4.6, -19 }, { 8, 0, -17 })
	s:tube("Quill", { { 0, -1, 0 }, { 0, 7, 0 }, { 0.3, 14, 0 }, { 1.1, 21, 0 } }, 0.42, 0.2, "pageOld")
	for i = 1, 9 do
		local y = 6.6 + i * 1.5
		local w = 2.5 * math.sin((i + 1.4) / 11.5 * math.pi) + 0.7
		s:ball("Quill", { w, 3.6, 0.28 }, { -w * 0.42 + i * 0.09, y, 0 }, if i % 3 == 0 then "featherDeep" else "feather", { rot = { 0, 0, 34 } })
		s:ball("Quill", { w * 1.15, 3.8, 0.28 }, { w * 0.5 + i * 0.09, y - 0.3, 0 }, if i % 3 == 1 then "featherDeep" else "feather", { rot = { 0, 0, -34 } })
	end

	-- reading glass, scroll and a stick of sealing wax
	s:tube("Root", { { 9.5, 0.7, -22.5 }, { 14.6, 0.7, -27 } }, 1, 0.8, "wine")
	s:cyl("Root", 6.6, 0.5, { 7, 0.6, -20.2 }, "gold")
	s:cyl("Root", 5.8, 0.56, { 7, 0.6, -20.2 }, "glass", { mat = "glass" })
	s:cyl("Root", 2, 11, { -8.8, 1.2, -23.2 }, "page", { rot = { 90, 62, 0 } })
	s:cyl("Root", 2.2, 1, { -8.8, 1.2, -23.2 }, "red", { rot = { 90, 62, 0 }, d = 2 })
	s:box("Root", { 1.3, 1.3, 6 }, { -3.2, 0.8, -26 }, "red", { rot = { 0, 74, 0 }, d = 2 })
	for i = 1, 7 do
		local a = rand(i * 3.3) * 6.28
		local r = 13 + rand(i * 5.1) * 14
		s:box("Root", { 3.2, 0.05, 4.2 }, { math.cos(a) * r, 0.2 + i * 0.012, math.sin(a) * r }, if i % 2 == 0 then "page" else "pageOld", { rot = { 0, rand(i * 7.7) * 180, 0 }, d = 2 })
	end
	return finish(s)
end

-- ───────────────────────── the hall ─────────────────────────
-- Four Wardens read around the desk. Behind it the great seal of the library hangs in a broken arch; Show lights it.
Set.Wardens = { { a = 37, r = 58 }, { a = -37, r = 58 }, { a = 99, r = 58 }, { a = -99, r = 58 } } -- angle from the back, distance
Set.WardenTall = 56
Set.Seal = { y = 23, z = 47, r = 11.5 }
function Set.warden(i: number): CFrame
	local w = Set.Wardens[i]
	local r = math.rad(w.a)
	return CFrame.new(math.sin(r) * w.r, -21, math.cos(r) * w.r) * CFrame.Angles(0, r, 0)
end
function Set.hall(): Sheet
	local s = start("hall")
	s:palette({
		stone = "9A958A", stoneB = "7F7A72", base = "5C5955", trimStone = "B5AD9C", hole = "0C0A0E", iron = "24252C", gold = "A98440", glow = "8A5A24", pages = "D8C8A2",
		cloth = "5A1A24", clothB = "1F2B48", clothTrim = "9C7F42",
	})
	local m = Stones.new(s)
	for i in Set.Wardens do
		m.cf = Set.warden(i)
		m:warden(Set.WardenTall, true)
		-- what they stand on grows out of the wall
		for k = 0, 3 do
			m:on(26 - k * 5, 5, 26 - k * 4, 0, -5 - k * 5, 3 + k * 2.4, if k % 2 == 0 then "stoneB" else "stone")
		end
	end
	m.cf = CFrame.new()
	local seal = Set.Seal
	m:put(0, 17, seal.z, nil, function()
		m:arch(47, 23, 5, 6, 13, "stone", function(i)
			return i == 5 or i == 10
		end)
		m:box(6, 7, 7.4, 0, 25.6, 0, "trimStone")
		-- the two stones that fell out of it never landed
		m:box(5, 6.4, 6, -11.6, 25, -2, "stone", { 12, 20, 34 })
		m:box(5, 6.4, 6, 19.4, 19.6, -3, "stoneB", { -10, 14, -52 })
	end)
	m:put(0, seal.y, seal.z, nil, function()
		for k = 1, 20 do
			local a = k * 18
			m:put(math.sin(math.rad(a)) * (seal.r + 1.1), math.cos(math.rad(a)) * (seal.r + 1.1), 0, { 0, 0, -a }, function()
				m:box(4, 2.4, if k % 2 == 0 then 3 else 2.4, 0, 0, 0, if k % 2 == 0 then "trimStone" else "stone")
			end)
		end
		-- the slab behind the light, with a star cut into it
		for k = 0, 3 do
			m:box(seal.r * 0.86, seal.r * 2, 0.8, 0, 0, 1 + k * 0.05, "hole", { 0, 0, k * 45 })
		end
		m:fine(2, function()
			for side = -1, 1, 2 do
				m:chain({ side * 7, seal.r + 1, 0 }, { side * 9, seal.r + 6, 0 }, 1.6, "iron")
			end
		end)
	end)
	-- banners between the Wardens and the seal, lanterns on long chains
	for side = -1, 1, 2 do
		m:put(side * 21, 15, seal.z - 3, nil, function()
			local cloth = if side < 0 then "cloth" else "clothB"
			m:box(8.6, 0.6, 0.6, 0, 0.3, 0, "iron")
			m:box(7.6, 24, 0.3, 0, -12, 0, cloth)
			m:ramp(0.3, 5, 3.8, -1.9, -29, 0, cloth, { 0, 90, 180 })
			m:ramp(0.3, 5, 3.8, 1.9, -29, 0, cloth, { 0, -90, 180 })
			m:fine(2, function()
				for e = -1, 1, 2 do
					m:box(0.5, 24, 0.4, e * 3.1, -12, 0, "clothTrim")
				end
				m:letter(if side < 0 then 3 else 9, 0, -9, -0.2, 3.4, "clothTrim")
			end)
		end)
	end
	for i, l in { { -27, 21, 21 }, { 30, 27, 14 }, { -15, 33, 33 }, { 17, 31, 36 } } do
		m:put(l[1], l[2], l[3], nil, function()
			m:chain({ 0, 2.6, 0 }, { 0, 34, 0 }, 3, "iron")
			m:ramp(2.6, 1.2, 2.6, 0, 1.4, 0, "iron", { 0, i * 30, 0 })
			m:box(2.6, 0.4, 2.6, 0, 1.4, 0, "iron", { 0, i * 30, 0 })
			m:box(2.2, 0.4, 2.2, 0, -1.6, 0, "iron", { 0, i * 30, 0 })
			for k = 0, 3 do
				m:put(0, 0, 0, { 0, i * 30 + k * 90, 0 }, function()
					m:box(0.24, 2.8, 0.24, 1, 0, 1, "iron")
				end)
			end
		end)
	end
	return finish(s)
end
-- the lanterns of the hall, where Show puts their light
Set.Lanterns = { Vector3.new(-27, 21, 21), Vector3.new(30, 27, 14), Vector3.new(-15, 33, 33), Vector3.new(17, 31, 36) }

-- ───────────────────────── an open book ─────────────────────────
Set.BookTop = 2.05 -- how high the open pages lie above the book's own foot

-- The big open book. On the desk it carries the vessel; in the wings it lies on a pillar and somebody climbs out of it.
function Set.book(pillar: boolean): Sheet
	local s = start("book")
	s:palette({
		cover = "3A1A22", gold = "C9A24E", goldDeep = "7E6028", page = "EBE0C6", pageShade = "D2C09A", pageEdge = "B39E70", ink = "2A2230", ribbon = "8E2230",
		stone = "8A8479", stoneDark = "5C5852", stoneTrim = "C9A24E",
	})
	s:mirror(function(side)
		s:box("Root", { 12.6, 0.5, 17.6 }, { side * 6.5, 0.3, 0 }, "cover")
		s:box("Root", { 11.6, 0.9, 16.4 }, { side * 6, 0.95, 0 }, "pageShade", { rot = { 0, 0, side * -2 } })
		s:box("Root", { 11.4, 0.5, 16.2 }, { side * 5.9, 1.62, 0 }, "page", { rot = { 0, 0, side * -3 } })
		s:ball("Root", { 6.4, 1.5, 16.1 }, { side * 2.9, 1.42, 0 }, "page")
		for k = 1, 3 do
			s:box("Root", { 11.5, 0.07, 0.12 }, { side * 6, 0.62 + k * 0.24, -8.2 }, "pageEdge", { rot = { 0, 0, side * -2 }, d = 3 })
		end
		for _, z in { -8.4, 8.4 } do
			s:box("Root", { 2.2, 0.62, 2.2 }, { side * 12, 0.32, z }, "gold", { mat = "metal", rot = { 0, 45, 0 } })
		end
		-- writing: short ink lines and one drawn circle
		for k = 1, 8 do
			local w = 6.6 + rand(k * 3.1 + side) * 2.6
			if side > 0 and k > 3 and k < 7 then
				w = 3.2
			end
			s:box("Root", { w, 0.05, 0.3 }, { side * (10.6 - w / 2), 1.93 - (10.6 - w / 2 - 6) * 0.052, -7.2 + k * 1.6 }, "ink", { rot = { 0, 0, side * -3 }, d = 2 })
		end
	end)
	s:cyl("Root", 1.4, 17.2, { 0, 0.5, 0 }, "cover", { rot = { 90, 0, 0 } })
	s:box("Root", { 0.9, 0.12, 6 }, { 1.4, 2.0, -6.4 }, "ribbon", { rot = { -3, 4, 0 } })
	s:box("Root", { 0.9, 3.4, 0.12 }, { 1.62, 0.4, -9.4 }, "ribbon", { rot = { 6, 4, 4 } })
	if pillar then
		-- a pillar of stone with a band of old letters
		s:cyl("Root", 24.4, 1, { 0, -0.5, 0 }, "stoneTrim")
		s:cyl("Root", 23, 2.4, { 0, -2.1, 0 }, "stone")
		s:cyl("Root", 24, 0.7, { 0, -3.6, 0 }, "stoneTrim")
		s:cyl("Root", 19.6, 2.6, { 0, -5.2, 0 }, "stoneDark")
		s:cyl("Root", 15.4, 50, { 0, -31, 0 }, "stone")
		local m = Stones.new(s)
		for i = 1, 12 do
			local a = i * 30
			local r = math.rad(a)
			s:box("Root", { 1.9, 44, 1.4 }, { math.sin(r) * 7.7, -28, -math.cos(r) * 7.7 }, "stoneDark", { rot = { 0, -a, 0 }, d = 2 })
			m:fine(2, function()
				m:put(math.sin(r) * 11.45, -2.1, -math.cos(r) * 11.45, { 0, -a, 0 }, function()
					m:letter(i * 3 + 1, 0, 0, 0, 1.15, "stoneTrim")
				end)
			end)
		end
	end
	return finish(s)
end
Set.BookPaints = {
	bright = paints({ stone = "EADFC8", stoneDark = "CDBB98", stoneTrim = "D09A3A", cover = "8A6426", ribbon = "9E3A44", page = "F6EDD6" }),
	burning = paints({ stone = "2A2024", stoneDark = "*8A2406", stoneTrim = "A23A12", cover = "1E0F14", ribbon = "C23A14", page = "E2CDA4", pageShade = "B08452", pageEdge = "7A341A" }),
	devil = paints({ stone = "160A12", stoneDark = "*6E0716", stoneTrim = "7A1424", cover = "1A0A12", ribbon = "FF2A44", page = "D9BFA6", pageShade = "8E5A54", pageEdge = "4A1420", gold = "8A2A30", goldDeep = "4A1018", ink = "5A0A18" }),
} :: { [string]: Paint }

-- ───────────────────────── the ink vessel ─────────────────────────
-- A glass ink bottle bound like a book: two covers hold it from the sides, a strap with a wax seal shuts it.
Set.Ink = { low = 1.55, high = 8.75, width = 5.5 } -- where ink can be inside the glass

function Set.vessel(): Sheet
	local s = start("vessel")
	s:palette({
		gold = "C9A24E", goldPale = "E8CF8E", goldDeep = "6E5220", leather = "3E1C24", leatherDark = "1F1318", glass = "CFE3F2", shine = "FFFFFF",
		seal = "8E2230", sealDark = "5A141E", strap = "17110F", paper = "DCCDA8", cork = "2A2226", char = "17101A", ember = "FFB35A", copper = "B5501E", iron = "1E1F26",
	})
	-- foot
	s:stack("Root", { { 7.6, 0.4 }, { 6.8, 0.5 }, { 6.2, 0.5 } }, { 0, 0, 0 }, "gold", { mat = "metal" })
	s:cyl("Root", 7.9, 0.16, { 0, 0.08, 0 }, "goldDeep", { mat = "metal" })
	for i = 1, 4 do
		-- four claws hold it, and four iron bars run up the glass
		local a = i * 90 - 45
		local r = math.rad(a)
		s:box("Root", { 1.1, 2.6, 1.1 }, { math.sin(r) * 3.7, 1, -math.cos(r) * 3.7 }, "iron", { rot = { 0, -a, 0 } })
		s:box("Root", { 0.9, 0.9, 0.9 }, { math.sin(r) * 3.7, 2.4, -math.cos(r) * 3.7 }, "goldPale", { mat = "metal", rot = { 45, -a, 45 } })
		s:box("Root", { 0.34, 6.6, 0.34 }, { math.sin(r) * 3.22, 5.4, -math.cos(r) * 3.22 }, "iron", { rot = { 0, -a, 0 } })
		s:box("Root", { 0.6, 0.6, 0.6 }, { math.sin(r) * 3.26, 6.6, -math.cos(r) * 3.26 }, "gold", { mat = "metal", rot = { 45, -a, 45 }, d = 2 })
	end
	-- glass
	s:cyl("Root", 6.2, 7.7, { 0, 5.2, 0 }, "glass", { mat = "glass", a = 0.2, line = true })
	s:ball("Root", { 6.2, 3, 6.2 }, { 0, 9.05, 0 }, "glass", { mat = "glass", a = 0.2 })
	for _, h in { { -40, 6.4, 4.4, 0.3 }, { -50, 7.2, 2, 0.16 }, { 44, 6.8, 2.6, 0.16 } } do
		local r = math.rad(h[1])
		s:ball("Root", { h[4], h[3], 0.12 }, { math.sin(r) * 3.12, h[2], -math.cos(r) * 3.12 }, "shine", { a = 0.7, rot = { 0, -h[1], 0 }, line = false })
	end
	-- shoulder and neck
	s:cyl("Root", 6.5, 0.36, { 0, 8.95, 0 }, "gold", { mat = "metal" })
	for i = 1, 6 do
		local r = math.rad(i * 60)
		s:ball("Root", { 0.5, 0.5, 0.5 }, { math.sin(r) * 3.3, 8.95, -math.cos(r) * 3.3 }, "goldPale", { mat = "metal", d = 2 })
	end
	s:cyl("Root", 2.5, 1.7, { 0, 11, 0 }, "glass", { mat = "glass", a = 0.3 })
	s:cyl("Root", 3.3, 0.4, { 0, 10.3, 0 }, "gold", { mat = "metal" })
	s:cyl("Root", 3.5, 0.5, { 0, 12, 0 }, "gold", { mat = "metal" })
	s:cyl("Root", 2.3, 0.54, { 0, 12.02, 0 }, "strap")
	-- stopper: a closed eye in gold, it opens the moment the vessel answers
	s:bone("Stopper", "Root", { 0, 12.2, 0 })
	s:cyl("Stopper", 2.2, 0.9, { 0, 0.1, 0 }, "cork")
	s:stack("Stopper", { { 3, 0.4 }, { 2.4, 0.3 } }, { 0, 0.4, 0 }, "gold", { mat = "metal" })
	s:ball("Stopper", { 2.2, 2.2, 2.2 }, { 0, 1.9, 0 }, "leather")
	s:cyl("Stopper", 2.36, 0.3, { 0, 1.9, 0 }, "gold", { mat = "metal", rot = { 0, 0, 90 } })
	s:box("Stopper", { 1.5, 0.16, 0.2 }, { 0, 1.85, -1.08 }, "goldPale", { mat = "metal" })
	for i = -1, 1 do
		s:box("Stopper", { 0.13, 0.42, 0.16 }, { i * 0.5, 1.6, -1.06 }, "goldPale", { mat = "metal", rot = { 0, 0, i * 22 }, d = 2 })
	end
	-- a crown of four points and a spike
	for i = 1, 4 do
		local r = math.rad(i * 90 - 45)
		s:box("Stopper", { 0.36, 1.5, 0.36 }, { math.sin(r) * 1.24, 1.2, -math.cos(r) * 1.24 }, "gold", { mat = "metal", rot = { 0, 45 - i * 90, 0 } })
		s:box("Stopper", { 0.44, 0.44, 0.44 }, { math.sin(r) * 1.24, 2.1, -math.cos(r) * 1.24 }, "goldPale", { mat = "metal", rot = { 45, 0, 45 }, d = 2 })
	end
	s:box("Stopper", { 0.7, 0.7, 0.7 }, { 0, 3.1, 0 }, "gold", { mat = "metal", rot = { 45, 0, 45 } })
	s:tri("Stopper", { -0.32, 3.2, 0 }, { 0.32, 3.2, 0 }, { 0, 5, 0 }, 0.3, "goldPale", { mat = "metal" })

	-- spine and the two covers, hinged at the back
	s:box("Root", { 3.4, 9.6, 0.6 }, { 0, 5.4, 4.1 }, "leatherDark", { mat = "cloth" })
	for i = 1, 4 do
		s:box("Root", { 3.7, 0.4, 0.7 }, { 0, 1.2 + i * 1.75, 4.2 }, "gold", { mat = "metal", d = 2 })
	end
	for side, L in { [-1] = "L", [1] = "R" } do
		-- shut: the cover runs from the spine forward beside the glass
		local b = s:bone("Cover" .. L, "Root", { side * 1.8, 5.4, 4.1 }, { 0, side * -13, 0 })
		local mid = -3.9
		s:box(b, { 0.56, 9.8, 7.8 }, { side * 1.3, 0, mid }, "leather", { mat = "cloth" })
		s:box(b, { 0.3, 9.2, 7.2 }, { side * 0.98, 0, mid }, if side < 0 then "paper" else "char")
		s:box(b, { 1.4, 9.8, 0.56 }, { side * 0.7, 0, -0.1 }, "leatherDark", { mat = "cloth" })
		for _, y in { -4.2, 4.2 } do
			s:box(b, { 0.8, 1.9, 1.9 }, { side * 1.3, y, mid - 3.2 }, "gold", { mat = "metal" })
			s:ball(b, { 0.7, 0.8, 0.8 }, { side * 1.6, y, mid - 3.2 }, "goldPale", { mat = "metal", d = 2 })
		end
		for _, y in { -3.4, 3.4 } do
			s:box(b, { 0.2, 0.22, 5 }, { side * 1.62, y, mid + 0.4 }, "gold", { mat = "metal", d = 2 })
		end
		for _, z in { -2.4, 2.6 } do
			s:box(b, { 0.2, 6.8, 0.22 }, { side * 1.62, 0, mid + z + 0.3 }, "gold", { mat = "metal", d = 2 })
		end
		-- outside: a slit eye in old gold. Inside: a sun on the left page, a flame on the right one
		local function sign(x: number, list: { { number } }, color: string, mat: string)
			for _, t in list do
				s:tri(b, { x, t[1], mid + t[2] }, { x, t[3], mid + t[4] }, { x, t[5], mid + t[6] }, 0.14, color, { mat = mat })
			end
		end
		sign(side * 1.6, { { 0.4, -1.9, 0.4, 2.7, 1.7, 0.4 }, { 0.4, -1.9, 0.4, 2.7, -0.9, 0.4 } }, "gold", "metal")
		sign(side * 1.66, { { 0.4, -1.1, 0.4, 1.9, 1.2, 0.4 }, { 0.4, -1.1, 0.4, 1.9, -0.4, 0.4 } }, "leatherDark", "cloth")
		s:ball(b, { 0.3, 1.3, 0.4 }, { side * 1.68, 0.4, mid + 0.4 }, "ember", { mat = "neon" })
		if side < 0 then
			s:cyl(b, 3, 0.2, { side * 0.82, 0, mid }, "gold", { mat = "metal", rot = { 0, 0, 90 } })
			s:cyl(b, 2.2, 0.26, { side * 0.82, 0, mid }, "goldDeep", { mat = "metal", rot = { 0, 0, 90 }, d = 2 })
			for i = 1, 8 do
				local q = math.rad(i * 45)
				local long = if i % 2 == 0 then 3.5 else 2.7
				sign(side * 0.8, { { math.cos(q - 0.2) * 1.7, math.sin(q - 0.2) * 1.7, math.cos(q + 0.2) * 1.7, math.sin(q + 0.2) * 1.7, math.cos(q) * long, math.sin(q) * long } }, "gold", "metal")
			end
		else
			sign(side * 0.82, {
				{ -2.6, 0, 0, -1.5, 0, 1.5 }, { 0, -1.5, 0, 1.5, 4.1, 0.5 }, { -0.8, -2.3, -1, -0.4, 2.4, -2.1 }, { -0.8, 2.2, -1, 0.5, 1.7, 2.3 }, { -2.6, 0, -0.8, -2.3, -1, -0.4 }, { -2.6, 0, -0.8, 2.2, -1, 0.5 },
			}, "copper", "metal")
			sign(side * 0.76, { { -1.9, 0, -0.3, -0.8, -0.3, 0.8 }, { -0.3, -0.8, -0.3, 0.8, 2, 0.2 } }, "ember", "neon")
		end
	end

	-- strap across the front with a wax seal
	s:bone("Strap", "Root", { 0, 3.9, -4.2 })
	s:box("Strap", { 6.6, 1.05, 0.3 }, { 0, 0, 0 }, "strap", { mat = "cloth" })
	s:mirror(function(side)
		s:box("Strap", { 0.6, 1.5, 0.5 }, { side * 3, 0, 0 }, "gold", { mat = "metal" })
		s:box("Strap", { 0.34, 1.05, 2.2 }, { side * 3.4, 0, 1 }, "strap", { mat = "cloth" })
	end)
	s:cyl("Strap", 2.7, 0.44, { 0, 0, -0.3 }, "seal", { rot = { 90, 0, 0 } })
	s:cyl("Strap", 2.1, 0.52, { 0, 0, -0.32 }, "sealDark", { rot = { 90, 0, 0 } })
	s:cyl("Strap", 1.8, 0.58, { 0, 0, -0.33 }, "seal", { rot = { 90, 0, 0 } })
	for i = 1, 3 do
		s:ball("Strap", { 0.24, 1.2, 0.2 }, { (i - 2) * 0.34, 0.05, -0.64 }, "goldPale", { mat = "metal", rot = { 0, 0, (2 - i) * 24 } })
	end
	-- a paper tag on a string
	s:bone("Tag", "Root", { 1.5, 10.2, -1.6 })
	s:box("Tag", { 0.08, 1.6, 0.08 }, { 0, -0.8, 0 }, "gold", { d = 2 })
	s:box("Tag", { 1.5, 2.2, 0.1 }, { 0, -2.6, 0 }, "paper", { d = 2 })
	for i = 1, 3 do
		s:box("Tag", { 1, 0.13, 0.14 }, { 0, -2 - i * 0.42, 0 }, "strap", { d = 3 })
	end
	return finish(s)
end

-- ───────────────────────── the two wings ─────────────────────────
-- Heaven of books: a cathedral of pale stone above the mist. Two winged Wardens guard a great window full of sun.
function Set.bright(): Sheet
	local s = start("bright")
	s:palette({
		stone = "D6CCBA", stoneB = "B4A88F", base = "A69A80", trimStone = "F0E8D6", hole = "4A3420", iron = "A87C2C", gold = "E0A63E", glow = "FFE9A8", pages = "FFF6DC",
		feather = "FFFDF6", featherB = "F0E9DA", featherC = "FFFFFF", sun = "FFE2A0",
	})
	local plumes = { stone = "feather", stoneB = "featherB", trimStone = "featherC" }
	local m = Stones.new(s)
	m.glowing = "neon"
	for side = -1, 1, 2 do
		local r = math.rad(side * 43)
		m.cf = CFrame.new(math.sin(r) * 50, -33, math.cos(r) * 50) * CFrame.Angles(0, r, 0)
		m:warden(68, false)
		for e = -1, 1, 2 do
			m:put(e * 7, 45, 8.6, { 0, e * -16, 0 }, function()
				m.dye = plumes
				m:wing(46, e, 3)
				m.dye = nil
			end)
		end
		for k = 0, 2 do
			m:on(34 - k * 6, 12, 32 - k * 5, 0, -12 - k * 12, 0, if k % 2 == 0 then "stoneB" else "stone")
		end
	end
	-- the great window: sun behind a rose of stone
	m.cf = CFrame.new(0, 27, 62)
	local function round(r: number, w: number, deep: number, n: number, color: string)
		for k = 1, n do
			local a = k * 360 / n
			m:box(2 * (r + w / 2) * math.tan(math.pi / n) + 0.1, w, deep, math.sin(math.rad(a)) * r, math.cos(math.rad(a)) * r, 0, color, { 0, 0, -a })
		end
	end
	for k = 0, 3 do
		s:box("Root", { 13.6, 32.8, 0.6 }, { 0, 27, 63 }, "sun", { mat = "neon", rot = { 0, 0, k * 45 } })
	end
	round(18.4, 4, 6, 20, "trimStone")
	round(21, 2, 7.4, 20, "stoneB")
	round(5.4, 1.5, 3, 12, "trimStone")
	m:box(4.4, 4.4, 3.4, 0, 0, 0, "gold", { 0, 0, 45 })
	for k = 1, 12 do
		local a = math.rad(k * 30)
		m:bar(math.sin(a) * 6, math.cos(a) * 6, 0, math.sin(a) * 17, math.cos(a) * 17, 0, 1, "trimStone", 2.4)
		m:fine(2, function()
			m:box(2.4, 2.4, 2, math.sin(a + 0.262) * 13.4, math.cos(a + 0.262) * 13.4, 0, "gold", { 0, 0, 45 - k * 30 - 15 })
		end)
	end
	-- it stands on a wall with arches, two rows of them
	m.cf = CFrame.new(0, -32, 62)
	m:on(56, 4, 9, 0, 34, 0, "trimStone")
	for k = -2, 2 do
		m:put(k * 12, 0, 0, nil, function()
			m:on(3.4, 34, 6, 6, 0, 0, "stone")
			m:on(3.4, 34, 6, -6, 0, 0, "stone")
			m:put(0, 24, 0, nil, function()
				m:arch(9, 7, 2.4, 5, 7, "trimStone")
			end)
		end)
	end
	-- pillars left and right, some of them carry an arch
	for _, p in { { -78, 58 }, { 78, 58 }, { -112, 56 }, { 112, 56 }, { -146, 54 }, { 146, 54 } } do
		local r = math.rad(p[1])
		m.cf = CFrame.new(math.sin(r) * p[2], -34, math.cos(r) * p[2]) * CFrame.Angles(0, r, 0)
		m:column(7, 62, 1)
		m:put(0, 70, 0, nil, function()
			m:box(16, 3.4, 9, 0, 1, 0, "stoneB")
			m:box(18, 1.2, 11, 0, 3.2, 0, "gold")
		end)
	end
	-- a floor of light under the mist (Show draws that)
	s:cyl("Root", 138, 1, { 0, -33, 0 }, "sun", { mat = "neon" })
	return finish(s, true)
end

-- Hell of books: what fire left of the same hall. Two black Wardens, broken pillars, crust on a lake of lava.
function Set.burning(): Sheet
	local s = start("burning")
	s:palette({
		stone = "2C2125", stoneB = "20171B", base = "382A2C", trimStone = "46332F", hole = "FF7A1C", iron = "140C10", gold = "7A2B14", glow = "FF6A1E", pages = "4A2A20",
		crust = "2A1C1E", lava = "5A2014", fire = "D9400C", fireDeep = "9A2406",
	})
	local m = Stones.new(s)
	m.glowing, m.fire = "neon", true
	-- the left one still stands. The right one has sunk to its belt and leans
	m.cf = CFrame.new(-33, -30, 38) * CFrame.Angles(0, math.rad(-41), 0) * CFrame.Angles(0.03, 0, -0.05)
	m:warden(64, false)
	m:put(9, 40, 7, { -8, -20, 8 }, function()
		m:wing(38, 1, 2)
	end)
	m.cf = CFrame.new(37, -47, 37) * CFrame.Angles(0, math.rad(45), 0) * CFrame.Angles(-0.08, 0, 0.2)
	m:warden(70, false)
	m:put(-9, 44, 7, { -10, 24, -14 }, function()
		m:wing(34, -1, 2)
	end)
	-- what is left of the great window, hanging in the smoke
	m.cf = CFrame.new(0, 29, 63) * CFrame.Angles(0.04, 0, 0.12)
	for k = 1, 20 do
		if k ~= 3 and k ~= 4 and k ~= 5 and k ~= 9 and k ~= 14 then
			local a = k * 18
			m:box(6.4, 4.4, 6, math.sin(math.rad(a)) * 18.4, math.cos(math.rad(a)) * 18.4, 0, if k % 3 == 0 then "stoneB" else "stone", { 0, rand(k) * 8, -a })
		end
	end
	for _, k in { 2, 6, 7, 10, 11 } do
		local a = math.rad(k * 30)
		m:bar(math.sin(a) * 8, math.cos(a) * 8, 0, math.sin(a) * 17, math.cos(a) * 17, 0, 1.2, "trimStone", 2.4)
	end
	-- broken pillars
	for i, p in { { -76, 54, 0.62 }, { 80, 52, 0.38 }, { -112, 56, 0.3 }, { 118, 56, 0.7 }, { -148, 52, 0.5 }, { 150, 50, 0.24 }, { 8, 56, 0.34 } } do
		local r = math.rad(p[1])
		m.cf = CFrame.new(math.sin(r) * p[2], -32, math.cos(r) * p[2]) * CFrame.Angles(rand(i) * 0.12 - 0.06, r, rand(i * 2.1) * 0.16 - 0.08)
		m:column(8, 62, p[3])
		m:fine(2, function()
			m:on(3, 60 * p[3] * 0.5, 3, 2.6, 4, -3, "glow", { 0, 45, 0 })
		end)
	end
	-- chains out of the dark
	m.cf = CFrame.new()
	for i, c in { { -24, 26, 30 }, { 21, 34, 34 }, { -46, 20, 4 }, { 47, 28, -2 } } do
		m:chain({ c[1], c[2], c[3] }, { c[1] * 1.3, 74, c[3] * 1.2 }, 4.4, "iron")
		m:box(5, 5, 3, c[1], c[2] - 2.4, c[3], "iron", { 0, i * 40, 45 })
	end
	-- crust on the lake
	for i = 1, 20 do
		local a = i / 20 * 6.28 + rand(i) * 0.4
		local r = 17 + rand(i * 2.9) * 40
		local w = 13 + rand(i * 4.1) * 13
		s:cyl("Root", w, 2.6, { math.cos(a) * r, -23.4 + rand(i * 6.7) * 2, math.sin(a) * r }, if i % 3 == 0 then "lava" else "crust", { rot = { rand(i * 1.3) * 12 - 6, 0, rand(i * 1.9) * 12 - 6 }, d = if i % 4 == 0 then 2 else 1 })
		if i % 2 == 0 then
			local h = 9 + rand(i * 7.9) * 16
			s:box("Root", { 4.4, h, 3.6 }, { math.cos(a) * r, -24 + h * 0.4, math.sin(a) * r }, "crust", { rot = { rand(i * 9.1) * 40 - 20, i * 50, rand(i * 3.3) * 40 - 20 }, d = if i % 4 == 0 then 2 else 1 })
		end
	end
	s:cyl("Root", 138, 1, { 0, -25, 0 }, "fire", { mat = "neon" })
	return finish(s)
end

return Set
