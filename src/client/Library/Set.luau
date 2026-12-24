--!strict
-- The props of the Endless Library: shelf rings, reading desk, ink vessel, open book and the two wings.
-- Every function returns a finished Kit sheet. Colours are names, so a wing can repaint a whole piece (Set.Paints).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ranks = require(script.Parent.Ranks)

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
		case = "33264D", back1 = "0F0B18", back2 = "0F0B18", back3 = "120D1E", back4 = "0B0812", board = "46345F", trim = "9A7434", lamp = "*C98A3C", band = "B08A44",
		b1 = "4A3778", b2 = "6E3560", b3 = "2C5375", b4 = "7C5637", b5 = "34604F", b6 = "8E3648", b7 = "A08B64",
	}),
	bright = paints({
		case = "FFF4E0", back1 = "DDAA58", back2 = "E6B866", back3 = "F2CD84", back4 = "D29C4C", board = "FFFAF0", trim = "F0AE34", lamp = "*FFE9A8", band = "DDA035",
		b1 = "FFFFFF", b2 = "F8E6C2", b3 = "CFE2F6", b4 = "F0C468", b5 = "F4F1EA", b6 = "FADCD0", b7 = "EFE0C0",
	}),
	burning = paints({
		case = "170C12", back1 = "*7E1A06", back2 = "*C93A0A", back3 = "*FF7A1C", back4 = "1C0A0C", board = "2A1216", trim = "7A2B14", lamp = "*FF8A2B", band = "FF6A1E",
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
	case = "0D0914", back1 = "050308", back2 = "050308", back3 = "060409", back4 = "040206", board = "130E1C", trim = "1A1322", lamp = "1A0F18", band = "171020",
	b1 = "110C1B", b2 = "150C16", b3 = "0B1018", b4 = "160F12", b5 = "0C1214", b6 = "170B11", b7 = "171420",
})

local function start(id: string, paint: Paint?): Builder
	local s = Kit.Sheet.new(id)
	for name, p in (paint or {}) :: Paint do
		s.colors[name] = p.color
	end
	return s
end

-- ───────────────────────── shelves ─────────────────────────
-- One ring of bookcases facing the middle. far = the cheap version for rings that are never seen up close.
function Set.ring(seed: number, far: boolean): Sheet
	local s = start("ring", Set.Paints.night)
	local n, radius, tall = Set.Bays, Set.Radius, Set.Tall
	local wide = 2 * radius * math.tan(math.pi / n)
	for bay = 1, n do
		local a = bay / n * 360
		local r = math.rad(a)
		local b = s:bone("Bay" .. bay, "Root", { math.sin(r) * radius, 0, -math.cos(r) * radius }, { 0, -a, 0 })
		-- what shines through behind the books: hot and dark patches wander around the ring, the lower shelf is always the hotter one
		local heat = math.sin(bay * 0.9 + seed * 1.7) + 0.7 * math.sin(bay * 2.3 - seed * 0.8)
		local low = if heat > 0.75 then 3 elseif heat > -0.15 then 2 elseif heat > -1 then 1 else 4
		s:box(b, { wide + 3, tall, 1 }, { 0, tall / 2, -6.4 }, "back" .. low)
		s:box(b, { wide + 3, tall / 2, 0.6 }, { 0, tall * 0.75, -6 }, "back" .. ({ 4, 1, 2, 4 })[low], { d = 2 })
		s:box(b, { wide + 1.6, 1, 6.6 }, { 0, 0.5, -3.1 }, "board")
		s:box(b, { 2.6, tall, 7.4 }, { wide / 2, tall / 2, -2.8 }, "case")
		if far then
			for row = 0, 1 do
				local x = -wide / 2 + 1.6
				for k = 1, 3 do
					local q = seed * 7 + bay * 31 + row * 11 + k * 3.7
					local w = (wide - 3) / 3 - 0.5
					local h = 5.2 + rand(q) * 2.4
					s:box(b, { w, h, 4.4 }, { x + w / 2, 1 + row * 8.6 + h / 2, -3.6 }, "b" .. (1 + math.floor(rand(q + 0.4) * 7)))
					x += w + 0.7
				end
			end
			continue
		end
		s:box(b, { wide, 0.7, 5.8 }, { 0, 9.3, -3.1 }, "board")
		s:box(b, { wide - 2, 0.34, 0.4 }, { 0, 0.62, 0.34 }, "trim", { mat = "metal", d = 2 })
		s:box(b, { wide - 2, 0.26, 0.4 }, { 0, 9.3, -0.1 }, "trim", { mat = "metal", d = 3 })
		s:box(b, { 3.5, 1.1, 8.4 }, { wide / 2, tall - 0.55, -2.6 }, "board", { d = 2 })
		s:box(b, { 0.7, tall - 4, 0.4 }, { wide / 2, tall / 2, 1 }, "trim", { mat = "metal", d = 2 })
		s:ball(b, { 1.1, 1.7, 1.1 }, { wide / 2, tall * 0.56, 1.7 }, "lamp", { mat = "neon" })
		for row = 0, 1 do
			local x, k = -wide / 2 + 1.7, 0
			while x < wide / 2 - 2.6 do
				k += 1
				local q = seed * 13 + bay * 29 + row * 17 + k * 5.3
				local w = 1.5 + rand(q) * 3.4
				if x + w > wide / 2 - 1.5 then
					w = wide / 2 - 1.5 - x
				end
				local h = 4.8 + rand(q + 0.3) * 2.9
				local lean = if rand(q + 0.6) > 0.86 then -9 else 0
				local c = "b" .. (1 + math.floor(rand(q + 0.9) * 7))
				local y = 1 + row * 8.65 + h / 2
				local z = -2.9 - rand(q + 0.2) * 1.1
				s:box(b, { w - 0.14, h, 4.6 }, { x + w / 2, y, z }, c, { rot = { 0, 0, lean }, d = if k % 2 == 0 then 1 else 2 })
				if w > 2.2 and rand(q + 0.5) > 0.35 then
					s:box(b, { w - 0.1, 0.34, 0.2 }, { x + w / 2, y + h * 0.26, z + 2.3 }, "band", { d = 3 })
				end
				x += w + (if lean ~= 0 then 0.9 else 0)
			end
		end
	end
	return s:finish()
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
	return s:finish()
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
-- Where the candles stand: angle from the front, distance, height, thickness.
Set.Candles = {
	{ a = -47, r = 21, h = 6.5, w = 3.0 },
	{ a = 62, r = 22.5, h = 8.5, w = 3.4 },
	{ a = -82, r = 22, h = 10.5, w = 3.2 },
	{ a = 98, r = 23, h = 13, w = 3.6 },
	{ a = -118, r = 21.5, h = 15, w = 3.8 },
	{ a = 131, r = 20.5, h = 17.5, w = 3.4 },
	{ a = -152, r = 20, h = 20, w = 4.0 },
	{ a = 166, r = 21.5, h = 22.5, w = 3.8 },
}
function Set.wick(i: number): Vector3
	local c = Set.Candles[i]
	local r = math.rad(c.a)
	return Vector3.new(math.sin(r) * c.r, c.h + 1.5, -math.cos(r) * c.r)
end

function Set.desk(): Sheet
	local s = start("desk")
	s:palette({
		wood = "4B2C3C", woodPale = "6A4150", woodDark = "2E1A28", gold = "E2B04A", goldDeep = "9A6A1E", page = "F3E9D2", pageOld = "D9C7A0",
		wax = "F6E7C8", waxShade = "E3CC9E", wine = "7A2440", teal = "1F5A66", plum = "4A3778", moss = "4C6A3A", ink = "14121A", feather = "FBF8F0", featherDeep = "C9B8E8", red = "C8324B", glass = "BFE3F2",
	})
	-- top: nested discs, each a little higher, read as inlaid rings
	s:cyl("Root", 66, 1.6, { 0, -0.95, 0 }, "gold", { mat = "metal" })
	s:cyl("Root", 64.6, 1.8, { 0, -0.9, 0 }, "wood", { mat = "wood" })
	s:cyl("Root", 54, 1.84, { 0, -0.9, 0 }, "gold", { mat = "metal", d = 2 })
	s:cyl("Root", 53.2, 1.88, { 0, -0.9, 0 }, "woodPale", { mat = "wood" })
	s:cyl("Root", 34.4, 1.92, { 0, -0.9, 0 }, "gold", { mat = "metal", d = 2 })
	s:cyl("Root", 33.6, 1.96, { 0, -0.9, 0 }, "wood", { mat = "wood" })
	for i = 1, 24 do
		local a = i * 15
		local r = math.rad(a)
		s:box("Root", { 0.36, 0.1, 9 }, { math.sin(r) * 21.7, 0.08, -math.cos(r) * 21.7 }, "gold", { rot = { 0, -a, 0 }, mat = "metal", d = if i % 2 == 0 then 2 else 3 })
	end
	-- edge and the pillar it stands on
	s:cyl("Root", 62, 2, { 0, -2.6, 0 }, "woodDark", { mat = "wood" })
	s:cyl("Root", 58, 2.4, { 0, -4.6, 0 }, "wood", { mat = "wood" })
	s:cyl("Root", 59, 0.6, { 0, -5.9, 0 }, "gold", { mat = "metal" })
	s:cyl("Root", 46, 3, { 0, -7.6, 0 }, "woodDark", { mat = "wood" })
	s:cyl("Root", 30, 5, { 0, -11.4, 0 }, "wood", { mat = "wood" })
	s:cyl("Root", 32, 0.8, { 0, -14, 0 }, "gold", { mat = "metal" })
	s:cyl("Root", 20, 60, { 0, -44, 0 }, "woodDark", { mat = "wood" })
	for i = 1, 16 do
		local r = math.rad(i * 22.5)
		s:ball("Root", { 1.5, 1.5, 1.5 }, { math.sin(r) * 31.2, -2.6, -math.cos(r) * 31.2 }, "gold", { mat = "metal", d = if i % 2 == 0 then 1 else 2 })
	end

	-- candles as tall as towers
	for i, c in Set.Candles do
		local p = Set.wick(i)
		local x, z = p.X, p.Z
		s:cyl("Root", c.w * 2.3, 0.5, { x, 0.3, z }, "gold", { mat = "metal" })
		s:cyl("Root", c.w * 1.7, 0.7, { x, 0.75, z }, "goldDeep", { mat = "metal", d = 2 })
		s:cyl("Root", c.w, c.h, { x, c.h / 2 + 0.6, z }, "wax")
		s:ball("Root", { c.w * 1.1, 0.8, c.w * 1.1 }, { x, c.h + 0.5, z }, "wax")
		for k = 1, 5 do
			local q = i * 9.1 + k
			local a = rand(q) * 6.28
			local long = 1.4 + rand(q + 0.5) * c.h * 0.4
			s:ball("Root", { 0.75, long, 0.75 }, { x + math.cos(a) * c.w * 0.47, c.h + 0.5 - long * 0.42, z + math.sin(a) * c.w * 0.47 }, if k % 2 == 0 then "wax" else "waxShade", { d = if k < 3 then 1 else 2 })
		end
		s:cyl("Root", 0.24, 1, { x, c.h + 1.1, z }, "ink")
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
	s:stack("Root", { { 6, 0.6 }, { 5, 0.6 }, { 5.6, 2.4 }, { 4.2, 0.7 }, { 3, 0.8 } }, { 18.6, 0.1, -19 }, "ink")
	s:cyl("Root", 4.5, 0.36, { 18.6, 3.9, -19 }, "gold", { mat = "metal" })
	s:cyl("Root", 5.9, 0.3, { 18.6, 1.4, -19 }, "gold", { mat = "metal", d = 2 })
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
	s:cyl("Root", 6.6, 0.5, { 7, 0.6, -20.2 }, "gold", { mat = "metal" })
	s:cyl("Root", 5.8, 0.56, { 7, 0.6, -20.2 }, "glass", { mat = "glass" })
	s:cyl("Root", 2, 11, { -8.8, 1.2, -23.2 }, "page", { rot = { 90, 62, 0 } })
	s:cyl("Root", 2.2, 1, { -8.8, 1.2, -23.2 }, "red", { rot = { 90, 62, 0 }, d = 2 })
	s:box("Root", { 1.3, 1.3, 6 }, { -3.2, 0.8, -26 }, "red", { rot = { 0, 74, 0 }, d = 2 })
	for i = 1, 7 do
		local a = rand(i * 3.3) * 6.28
		local r = 13 + rand(i * 5.1) * 14
		s:box("Root", { 3.2, 0.05, 4.2 }, { math.cos(a) * r, 0.1 + i * 0.012, math.sin(a) * r }, if i % 2 == 0 then "page" else "pageOld", { rot = { 0, rand(i * 7.7) * 180, 0 }, d = 2 })
	end
	return s:finish()
end

-- ───────────────────────── an open book ─────────────────────────
Set.BookTop = 2.05 -- how high the open pages lie above the book's own foot

-- The big open book. On the desk it carries the vessel; in the wings it lies on a pillar and somebody climbs out of it.
function Set.book(pillar: boolean): Sheet
	local s = start("book")
	s:palette({
		cover = "5A2340", gold = "E2B04A", goldDeep = "9A6A1E", page = "F7EFDB", pageShade = "E4D3AE", pageEdge = "CDB68A", ink = "3A2F46", ribbon = "C8324B",
		stone = "4B3A63", stoneDark = "2B2140", stoneTrim = "E2B04A",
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
		s:cyl("Root", 24, 1, { 0, -0.5, 0 }, "stoneTrim", { mat = "metal" })
		s:cyl("Root", 22.6, 1.6, { 0, -1.7, 0 }, "stone", { mat = "stone" })
		s:cyl("Root", 18.6, 2.2, { 0, -3.5, 0 }, "stoneDark", { mat = "stone" })
		s:cyl("Root", 19.6, 0.5, { 0, -4.8, 0 }, "stoneTrim", { mat = "metal" })
		s:cyl("Root", 15.4, 40, { 0, -25, 0 }, "stone", { mat = "stone" })
		for i = 1, 10 do
			local a = i * 36
			local r = math.rad(a)
			s:box("Root", { 1.5, 36, 1 }, { math.sin(r) * 7.7, -23.4, -math.cos(r) * 7.7 }, "stoneDark", { rot = { 0, -a, 0 }, d = 2 })
			s:ball("Root", { 1.3, 1.3, 1.3 }, { math.sin(r) * 11.4, -1.7, -math.cos(r) * 11.4 }, "stoneTrim", { mat = "metal", d = 2 })
		end
	end
	return s:finish()
end
Set.BookPaints = {
	bright = paints({ stone = "FFF4DC", stoneDark = "F0D9A4", stoneTrim = "FFC23D", cover = "F3C766", ribbon = "FF7A8E" }),
	burning = paints({ stone = "1D1017", stoneDark = "*7A1D08", stoneTrim = "8A3214", cover = "2A0F16", ribbon = "FF5A1E", page = "F0DDB8", pageShade = "C99A62", pageEdge = "8A3A1A" }),
	devil = paints({ stone = "160A12", stoneDark = "*6E0716", stoneTrim = "7A1424", cover = "1A0A12", ribbon = "FF2A44", page = "D9BFA6", pageShade = "8E5A54", pageEdge = "4A1420", gold = "8A2A30", goldDeep = "4A1018", ink = "5A0A18" }),
} :: { [string]: Paint }

-- ───────────────────────── the ink vessel ─────────────────────────
-- A glass ink bottle bound like a book: two covers hold it from the sides, a strap with a wax seal shuts it.
Set.Ink = { low = 1.55, high = 8.75, width = 5.5 } -- where ink can be inside the glass

function Set.vessel(): Sheet
	local s = start("vessel")
	s:palette({
		gold = "E9B94F", goldPale = "FFE3A0", goldDeep = "9A6A1E", leather = "5B2350", leatherDark = "381530", glass = "CFE9FF", shine = "FFFFFF",
		seal = "C8324B", sealDark = "8E1F36", strap = "2B1526", paper = "FBF3DE", cork = "3A2A4C", char = "221018", ember = "FF6A1E",
	})
	-- foot
	s:stack("Root", { { 7.6, 0.4 }, { 6.8, 0.5 }, { 6.2, 0.5 } }, { 0, 0, 0 }, "gold", { mat = "metal" })
	s:cyl("Root", 7.9, 0.16, { 0, 0.08, 0 }, "goldDeep", { mat = "metal" })
	for i = 1, 4 do
		local r = math.rad(i * 90 - 45)
		s:ball("Root", { 1.5, 1.2, 1.5 }, { math.sin(r) * 3.5, 0.5, -math.cos(r) * 3.5 }, "goldPale", { mat = "metal" })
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
	s:ball("Stopper", { 0.6, 1.1, 0.6 }, { 0, 3.3, 0 }, "goldPale", { mat = "metal" })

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
		-- outside: an open eye above a book. Inside: a sun on the left page, a flame on the right one
		s:ball(b, { 0.3, 2.4, 3.6 }, { side * 1.62, 0.4, mid + 0.4 }, "gold", { mat = "metal" })
		s:ball(b, { 0.36, 1.7, 2.6 }, { side * 1.66, 0.4, mid + 0.4 }, "leatherDark")
		s:ball(b, { 0.42, 1.1, 1.1 }, { side * 1.7, 0.4, mid + 0.4 }, "goldPale", { mat = "neon" })
		if side < 0 then
			s:cyl(b, 3.4, 0.2, { side * 0.82, 0, mid }, "gold", { mat = "metal", rot = { 0, 0, 90 } })
			for i = 1, 8 do
				local a = i * 45
				local r = math.rad(a)
				s:ball(b, { 0.2, 1.7, 0.4 }, { side * 0.8, math.cos(r) * 2.9, mid + math.sin(r) * 2.9 }, "gold", { rot = { a, 0, 0 }, d = 2 })
			end
		else
			for i, f in { { 0, 0, 5.4, 2.6 }, { -1.1, -0.8, 3.6, 1.7 }, { 1.2, -0.6, 4, 1.7 } } do
				s:ball(b, { 0.24, f[3], f[4] }, { side * 0.82, f[2], mid + f[1] }, "ember", { mat = "neon", d = if i > 1 then 2 else 1 })
			end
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
	return s:finish()
end

-- ───────────────────────── the two wings ─────────────────────────
-- Heaven of books: clouds, white pillars and arches around the open book.
function Set.bright(): Sheet
	local s = start("bright")
	s:palette({ cloud = "FFFFFF", cloudShade = "FCE9C4", pillar = "FFF7E6", gold = "FFC23D", rose = "FFDCCB" })
	for i = 1, 30 do
		local a = rand(i * 2.3) * 6.28
		local r = 17 + rand(i * 4.9) * 26
		local w = 9 + rand(i * 6.1) * 12
		local x, z = math.cos(a) * r, math.sin(a) * r
		if z < -6 and math.abs(x) < 27 then
			x += if x < 0 then -27 else 27 -- the camera flies in from the front
		end
		s:ball("Root", { w, w * 0.55, w * 0.9 }, { x, -9 - rand(i * 8.3) * 7, z }, if i % 4 == 0 then "cloudShade" elseif i % 7 == 0 then "rose" else "cloud", { d = if i % 3 == 0 then 2 else 1, shadow = false })
	end
	for i, a in { -64, -38, 38, 64, 128, -128 } do
		local r = math.rad(a)
		local back = if math.abs(a) < 90 then 1 else -1
		local x, z = math.sin(r) * 40, math.cos(r) * 40 * back
		if back == -1 then
			z = -math.abs(z)
			x *= 1.3
		end
		s:cyl("Root", 4.4, 90, { x, 10, z }, "pillar")
		s:cyl("Root", 6, 1.4, { x, 22, z }, "gold", { mat = "metal" })
		s:cyl("Root", 5.6, 1.2, { x, 24, z }, "pillar", { d = 2 })
		s:cyl("Root", 6.2, 1.6, { x, -3, z }, "gold", { mat = "metal", d = 2 })
		for k = 1, 6 do
			local q = math.rad(k * 60)
			s:cyl("Root", 0.8, 80, { x + math.cos(q) * 2.2, 10, z + math.sin(q) * 2.2 }, "cloudShade", { d = 3 })
		end
		if i == 2 then
			for k = 0, 12 do
				local q = math.rad(k * 15)
				s:box("Root", { 6.6, 2.6, 4 }, { math.cos(q) * 24.6, 25 + math.sin(q) * 15, z }, if k % 3 == 0 then "gold" else "pillar", { rot = { 0, 0, k * 15 + 90 }, mat = if k % 3 == 0 then "metal" else "smooth" })
			end
		end
	end
	return s:finish()
end

-- Hell of books: charred beams, spikes and black shelves over the fire.
function Set.burning(): Sheet
	local s = start("burning")
	s:palette({ char = "1A0D12", charPale = "3A1A1C", ember = "FF6A1E", emberDeep = "B32A08", ash = "4A3338" })
	for i = 1, 26 do
		local a = rand(i * 3.7) * 6.28
		local r = 20 + rand(i * 5.3) * 26
		local h = 14 + rand(i * 7.9) * 30
		local tilt = (rand(i * 9.1) - 0.5) * 34
		local x, z = math.cos(a) * r, math.sin(a) * r
		if z < -8 and math.abs(x) < 24 then
			x += if x < 0 then -26 else 26 -- keep the view from the front open
		end
		s:box("Root", { 2.6 + rand(i) * 2, h, 2.4 }, { x, -14 + h * 0.3, z }, if i % 3 == 0 then "charPale" else "char", { rot = { tilt * 0.6, i * 40, tilt }, d = if i % 3 == 0 then 2 else 1 })
		s:wedge("Root", { 2.6, 5, 2.4 }, { x + math.sin(math.rad(-tilt)) * h * 0.52, -14 + h * 0.82, z + math.sin(math.rad(tilt * 0.6)) * h * 0.52 }, "char", { rot = { tilt * 0.6, i * 40, tilt }, d = 2 })
		if i % 2 == 0 then
			s:box("Root", { 0.5, h * 0.5, 2.6 }, { x, -16 + h * 0.2, z }, "ember", { rot = { tilt * 0.6, i * 40, tilt }, mat = "neon", d = 2 })
		end
	end
	-- floating crust over the fire
	for i = 1, 16 do
		local a = i / 16 * 6.28 + rand(i) * 0.4
		local r = 15 + rand(i * 2.9) * 30
		s:cyl("Root", 8 + rand(i * 4.1) * 9, 1.4, { math.cos(a) * r, -17 + rand(i * 6.7) * 3, math.sin(a) * r }, if i % 2 == 0 then "char" else "charPale", { rot = { rand(i * 1.3) * 10 - 5, 0, rand(i * 1.9) * 10 - 5 }, mat = "stone" })
	end
	s:cyl("Root", 124, 1, { 0, -19, 0 }, "emberDeep", { mat = "neon" })
	return s:finish()
end

return Set
