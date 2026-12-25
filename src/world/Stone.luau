--!strict
-- Walls, towers, arches, houses, statues and seals. Everything is built from courses of stone with thick trims, deep windows
-- and worn edges, at the size of a real fortress. All of them stand on y = 0 with their front toward -z.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Letters = require(Shared.Looks.Areas.Letters)
local Kit = require(script.Parent.Kit)
type W = Kit.Kit

local Stone = {}

local sin, cos, rad = math.sin, math.cos, math.rad

-- the colours the pieces below ask for. An area overrides them to get its own stone
local palette: { [string]: string } = {
	stone = "8F897F wall blocks", stoneB = "7D786F wall darkblocks", base = "5F5C58 wall cobble", trimStone = "A8A092 wall limestone", stoneRed = "8C6F62 wall blocks",
	hole = "17141C trim", plaster = "B9AB92 wall plaster", slateRoof = "4A5262 roof shingle", slateRoofB = "565766 roof shingle", ridge = "33363F trim metal",
	timber = "3B2D25 wood wood", plank = "5A4433 wood planks", iron = "2F3038 trim metal", rustIron = "5C4438 rock rust", gold = "9C7A3C light metal", goldBright = "C9A24E light metal",
	lit = "FFB85A pane", fire = "FF7A2A light neon", fireCore = "FFD27A light neon", lamp = "FFB866 light neon",
	clothA = "6E1E28 cloth fabric", clothB = "25304F cloth fabric", clothTrim = "A88848 light fabric", clothOld = "8A7A62 cloth fabric",
	moss = "56643A leaf grass", ivy = "3F5230 leaf leaf", rune = "FFC45A light neon", runePale = "FFE7B0 light neon",
	paving = "837D73 path slate", pavingB = "716C65 path slate", rubble = "77726A rock slate", pages = "D9CDB2 wall concrete", ink = "17141C trim", parchment = "CDBB95 light",
	plaqueGold = "E8C67A keep", plaqueText = "D9D2C4 keep", shaft = "FFE2B0 light neon", ripple = "A8EEE8 light neon", dapple = "D8B45E light neon",
}
Stone.palette = palette

-- ───────────── small pieces ─────────────
-- a pointed window in a wall whose face is at z. glass = "lit" or "hole"
function Stone.window(w: W, x: number, y: number, z: number, wide: number, high: number, glass: string?, trim: string?)
	local pane, edge = glass or "lit", trim or "trimStone"
	w:box(wide, high, 0.4, x, y, z, pane, { shade = false })
	w:box(wide * 0.7, wide * 0.7, 0.4, x, y + high / 2, z, pane, { r = { 0, 0, 45 }, shade = false })
	for side = -1, 1, 2 do
		w:fineIf(wide < 2.8, function()
			w:box(wide * 0.22, high + wide * 0.2, 1.1, x + side * wide * 0.6, y - wide * 0.08, z - 0.4, edge)
		end)
		w:fine(function()
			w:box(wide * 0.22, wide * 0.98, 1.1, x + side * wide * 0.33, y + high / 2 + wide * 0.3, z - 0.4, edge, { r = { 0, 0, side * 44 } })
		end)
	end
	w:fineIf(wide < 2.8, function()
		w:box(wide * 1.7, wide * 0.2, 1.5, x, y - high / 2 - wide * 0.1, z - 0.5, edge)
	end)
	if wide < 2 then
		return
	end
	w:fine(function()
		-- two upright bars. A bar across one upright would look like a cross
		for side = -1, 1, 2 do
			w:box(wide * 0.08, high * 1.1, 0.6, x + side * wide * 0.18, y + high * 0.05, z - 0.1, "iron", { shade = false })
		end
	end)
end

-- a thin dark slit for archers
function Stone.slit(w: W, x: number, y: number, z: number, high: number)
	w:box(high * 0.42, high * 1.2, 0.5, x, y, z, "trimStone")
	w:box(high * 0.13, high, 0.62, x, y, z, "hole", { shade = false })
end

-- stones that stick out of a wall wide x high at z, so big walls do not look flat
function Stone.relief(w: W, wide: number, high: number, y: number, z: number, n: number, color: string)
	w:fine(function()
		for _ = 1, n do
			local sx = w:rand(2, 4.6)
			w:box(sx, w:rand(1.1, 2), 0.5, w:rand(-wide / 2 + sx / 2, wide / 2 - sx / 2), y + w:rand(0.04, 0.96) * high, z, color, { tint = w:rand(-0.14, 0.1), shade = false })
		end
	end)
end

-- moss that lies on an edge with thin strands of ivy hanging from it: wide along x, its top at y, down the face at z
function Stone.moss(w: W, wide: number, y: number, z: number, n: number)
	w:fine(function()
		for _ = 1, n do
			local x, long = w:rand(-wide / 2, wide / 2), w:rand(1.2, 3.8)
			w:on(w:rand(1.2, 2.6), 0.3, 1.1, x, y - 0.06, z + 0.5, "moss", { r = { 0, w:rand(-14, 14), 0 }, tint = w:rand(-0.1, 0.16), shade = false })
			w:box(w:rand(0.34, 0.7), long, 0.22, x + w:rand(-0.6, 0.6), y + 0.1 - long / 2, z - 0.05, "ivy", { r = { 0, 0, w:rand(-5, 5) }, tint = w:rand(-0.05, 0.25), shade = false })
		end
	end)
end

-- broken stones on the ground
function Stone.rubble(w: W, r: number, n: number, size: number, color: string?)
	local function lay(count: number)
		for _ = 1, count do
			local a, far, s = w:rand(360), r * math.sqrt(w:rand()), size * w:rand(0.4, 1)
			w:box(s * w:rand(0.8, 1.7), s * w:rand(0.5, 0.9), s, sin(rad(a)) * far, s * 0.16, cos(rad(a)) * far, color or "rubble", { r = { w:rand(-24, 24), w:rand(360), w:rand(-24, 24) } })
		end
	end
	lay(n // 2)
	w:fine(function()
		lay(n - n // 2)
	end)
end

-- worn flagstones, wide x deep around the current place. gone = 0 none missing to 1 all missing. No stone has its middle in
-- the circle free = { x, z, radius }, where an emblem lies
function Stone.paving(w: W, wide: number, deep: number, size: number, gone: number, free: { number }?)
	local z = -deep / 2
	while z < deep / 2 - size * 0.4 do
		local sz = size * w:rand(0.75, 1.25)
		local x = -wide / 2 + w:rand(-1, 1)
		while x < wide / 2 - size * 0.4 do
			local sx = size * w:rand(0.8, 1.7)
			if w:rand() > gone then
				local at = Vector3.new(x + sx / 2, -0.44 + w:rand(-0.05, 0.05), z + sz / 2)
				local color = if w:rand() < 0.5 then "paving" else "pavingB"
				local lean = { w:rand(-0.8, 0.8), w:rand(-2, 2), w:rand(-0.8, 0.8) }
				if not free or (at.X - free[1]) ^ 2 + (at.Z - free[2]) ^ 2 > free[3] ^ 2 then
					w:box(sx - 0.35, 1, sz - 0.35, at.X, at.Y, at.Z, color, { r = lean, shade = false })
				end
			end
			x += sx
		end
		z += sz
	end
end

-- a chain from a to b. link = how long one link is
function Stone.chain(w: W, a: { number }, b: { number }, sag: number, link: number, color: string?)
	local long = math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
	local n = math.max(3, math.floor(long / link))
	local lx, ly, lz = a[1], a[2], a[3]
	for i = 1, n do
		local f = i / n
		local x, y, z = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f - sag * 4 * f * (1 - f), a[3] + (b[3] - a[3]) * f
		if i % 2 == 0 then
			w:bar(lx, ly, lz, x, y, z, link * 0.46, color or "iron", { shade = false }, false, link * 0.16)
		else
			w:bar(lx, ly, lz, x, y, z, link * 0.16, color or "iron", { shade = false }, false, link * 0.46)
		end
		lx, ly, lz = x, y, z
	end
end

-- one letter of the ink script on the plane z, about s wide and 1.6 s high. Weak phones see every fourth letter
function Stone.glyph(w: W, x: number, y: number, z: number, s: number, color: string)
	local letter = w:pick(Letters)
	w.letters += 1
	w:fineIf(w.letters % 4 > 0, function()
		for _, m in letter do
			local mx, my = x + m[2] * s, y + m[3] * s
			if m[1] == "drop" then
				w:cyl(m[4] * s, 0.2 * s, mx, my, z, color, { r = { 90, 0, 0 }, shade = false })
			elseif m[1] == "leaf" then
				w:box(m[4] * s, m[4] * s, 0.2 * s, mx, my, z, color, { r = { 0, 0, 45 }, shade = false })
			else
				w:box(m[4] * s, m[5] * s, 0.2 * s, mx, my, z, color, { shade = false })
			end
		end
	end)
end

-- an iron bowl with a fire in it, s studs high. far = nobody comes close: no lamp and no sparks
function Stone.brazier(w: W, s: number, far: boolean?)
	w:fine(function()
		w:post(s * 0.3, s * 0.08, 0, 0, 0, "iron")
		w:post(s * 0.1, s * 0.66, 0, 0, 0, "iron")
	end)
	w:post(s * 0.62, s * 0.1, 0, s * 0.66, 0, "iron")
	w:post(s * 0.76, s * 0.16, 0, s * 0.74, 0, "rustIron")
	w:put(0, s * 0.92, 0, 0, function()
		w:moving("sway", 7, 0.5, function()
			w:box(s * 0.34, s * 0.34, s * 0.34, 0, 0, 0, "fire", { r = { 35, 20, 45 }, shade = false })
			w:box(s * 0.2, s * 0.42, s * 0.2, 0, s * 0.18, 0, "fireCore", { r = { 0, 45, 8 }, shade = false })
		end, 0, w:tempo())
	end)
	if not far then
		w:light(0, s * 1.2, 0, "lamp", 26, 0.9)
		w:motes(s * 0.5, s * 0.4, s * 0.5, 0, s * 1.3, 0, 2)
	end
end

-- a tall banner on an iron arm. mark(…) draws on the cloth
function Stone.banner(w: W, wide: number, high: number, cloth: string, mark: (() -> ())?)
	local n = 5
	local h = high / n
	w:box(wide + 1, 0.5, 0.5, 0, 0.1, 0, "iron")
	for i = 1, n do
		w:moving("cloth", i, 3, function()
			if i < n then
				w:box(wide, h + 0.1, 0.16, 0, -(i - 0.5) * h, 0, cloth, { tint = -0.03 * i })
				w:fine(function()
					for side = -1, 1, 2 do
						w:box(wide * 0.07, h + 0.1, 0.22, side * wide * 0.42, -(i - 0.5) * h, 0, "clothTrim", { shade = false })
					end
				end)
			else
				-- two torn tails
				w:wedge(0.16, h, wide / 2, -wide / 4, -n * h, 0, cloth, { r = { 180, 90, 0 }, tint = -0.16 })
				w:wedge(0.16, h, wide / 2, wide / 4, -n * h, 0, cloth, { r = { 180, -90, 0 }, tint = -0.16 })
			end
			if mark and i == 2 then
				w:put(0, -high * 0.32, -0.14, 0, mark)
			end
		end, h, w:tempo())
	end
end

-- a drop of ink, s studs wide, its tail up
function Stone.drop(w: W, s: number, color: string)
	w:cyl(s, 0.2, 0, 0, 0, color, { r = { 90, 0, 0 }, shade = false })
	-- a square on its corner: two of its sides leave the round where they touch it and meet above it
	w:box(s * 0.5, s * 0.5, 0.2, 0, s * 0.354, 0, color, { r = { 0, 0, 45 }, shade = false })
end

-- the nib of a pen, s studs high, its point down. The slit runs from the point to the hole and ends there: a slit that
-- goes on above the hole reads as a cross from a player's height
function Stone.nib(w: W, s: number, color: string)
	w:box(s * 0.21, s * 0.08, 0.14, 0, s * 0.46, 0, color, { shade = false })
	w:box(s * 0.212, s * 0.32, 0.14, 0, s * 0.22, 0, color, { shade = false })
	for side = -1, 1, 2 do
		w:wedge(0.14, s * 0.56, s * 0.2, side * s * 0.112, -s * 0.5, 0, color, { r = { 0, -side * 90, 180 }, shade = false })
		w:wedge(0.14, s * 0.32, s * 0.106, side * s * 0.159, s * 0.06, 0, color, { r = { 0, -side * 90, 0 }, shade = false })
	end
end

-- the emblem of the Ink Knights: the nib of a pen between eight drops for the eight inks, inside a ring.
-- small = the nib and one drop under it
function Stone.emblem(w: W, s: number, color: string, small: boolean?)
	if small then
		w:put(0, s * 0.12, 0, 0, function()
			Stone.nib(w, s * 0.7, color)
		end)
		w:put(0, -s * 0.43, 0, 0, function()
			Stone.drop(w, s * 0.12, color)
		end)
		return
	end
	Stone.nib(w, s * 0.6, color)
	w:cyl(s * 0.055, 0.2, 0, s * 0.04, 0, "hole", { r = { 90, 0, 0 }, shade = false })
	w:fine(function()
		for k = 0, 7 do
			local a = rad(k * 45 + 22.5)
			w:put(sin(a) * s * 0.345, cos(a) * s * 0.345, 0, 0, function()
				Stone.drop(w, s * 0.065, color)
			end, 0, -k * 45 - 22.5)
		end
	end)
	for k = 0, 15 do
		w:fineIf(k % 2 == 1, function()
			w:box(s * 0.17, s * 0.03, 0.14, sin(rad(k * 22.5)) * s * 0.48, cos(rad(k * 22.5)) * s * 0.48, 0, color, { r = { 0, 0, -k * 22.5 }, shade = false })
		end)
	end
end

-- a slab that says what stands near it: a name, and one or two short lines. It faces -z
function Stone.plaque(w: W, name: string, lines: { string })
	w:on(6.6, 1.7, 3.2, 0, -1.3, 0.5, "base")
	w:put(0, 0.2, 0, 0, function()
		w:on(6, 4, 0.7, 0, 0, 0, "stoneB")
		w:on(6.4, 0.5, 1, 0, 3.8, 0, "trimStone")
		w:on(5.4, 3.2, 0.2, 0, 0.4, -0.32, "hole", { shade = false })
		w:page(5, 2.7, 0, 2.05, -0.46, name, lines, "plaqueGold", "plaqueText")
	end, 24)
end

-- ───────────── light on stone ─────────────
-- Light that water throws on stone: two nets of thin bright lines that drift over each other. They lie flat, wide studs
-- across. wall = true when the place is turned by -90 and they lie on a wall
function Stone.ripples(w: W, wide: number, color: string?, a: number?, wall: boolean?)
	w:fine(function()
		for layer = 0, 1 do
			w:put(0, layer * 0.04, 0, layer * 77, function()
				w:moving(if wall then "bob" else "drift", wide * 0.05, 7 + layer * 3.4, function()
					w:net("water", wide * (1 + layer * 0.12), color or "ripple", (a or 0.6) * (1 - layer * 0.35))
				end, 0, layer * 0.4)
			end)
		end
	end)
end

-- spots of evening sun that wander under a tree
function Stone.dapples(w: W, wide: number)
	w:fine(function()
		w:moving("drift", wide * 0.025, 9, function()
			w:net("leaves", wide, "dapple", 0.7)
		end, 0)
	end)
end

-- ───────────── walls and arches ─────────────
export type WallLook = { wall: string?, trim: string?, base: string?, piers: number?, slits: number?, broken: number?, moss: number? }
-- a fortress wall along x: long, high, thick. broken = 0 whole to 1, how much of its top has fallen
function Stone.wall(w: W, long: number, high: number, thick: number, o: WallLook?)
	local look = (o or {}) :: WallLook
	local wall, trim, base, broken = look.wall or "stone", look.trim or "trimStone", look.base or "base", look.broken or 0
	w:on(long, high * 0.14, thick + 2.4, 0, 0, 0, base)
	w:on(long, high * 0.05, thick + 1.2, 0, high * 0.14, 0, trim)
	-- courses, each a little different
	local y, i = high * 0.19, 0
	local rows = math.max(3, math.floor(high / 9))
	local step = high * 0.81 / rows
	while i < rows do
		i += 1
		w:on(long, step + 0.05, thick - (i % 2) * 0.35, 0, y, 0, if i % 3 == 0 then "stoneB" else wall)
		y += step
	end
	w:on(long, high * 0.035, thick + 1.4, 0, high * 0.72, 0, trim)
	-- the top: teeth, or what is left of them
	local tooth = 5.2
	local n = math.floor(long / tooth)
	for k = 1, n do
		local x = (k - (n + 1) / 2) * long / n
		if broken == 0 or w:rand() > broken then
			if k % 2 == 1 or broken > 0 then
				w:on(tooth * 0.62, 3.4 + (if broken > 0 then w:rand(-2.4, 2.8) else 0), thick, x, high - 0.1, 0, if broken > 0 then "stoneB" else wall)
			end
		end
	end
	local piers = look.piers or math.floor(long / 16)
	for k = 1, piers do
		w:put((k - (piers + 1) / 2) * long / piers, 0, -thick / 2, 0, function()
			w:on(3.4, high * 0.5, 4.6, 0, 0, -1.4, wall)
			w:wedge(3.4, 3.6, 4.6, 0, high * 0.5, -1.4, trim)
			w:on(2.6, high * 0.3, 2.4, 0, high * 0.5, -0.8, wall)
			w:wedge(2.6, 2.6, 2.4, 0, high * 0.8, -0.8, trim)
		end)
	end
	for k = 1, look.slits or 0 do
		Stone.slit(w, (k - ((look.slits or 0) + 1) / 2) * long / (look.slits or 1), high * 0.56, -thick / 2, 4)
	end
	Stone.relief(w, long, high * 0.5, high * 0.18, -thick / 2 + 0.05, math.floor(long * high / 170), "stoneB")
	if (look.moss or 0) > 0 then
		Stone.moss(w, long, high * 0.755, -thick / 2 - 0.4, look.moss or 0)
	end
end

-- stones of an arch from side to side: span wide, rise high, standing on y = 0. keep(i, n) says which stones are still there
function Stone.arch(w: W, span: number, rise: number, thick: number, deep: number, n: number, color: string, keep: ((number, number) -> boolean)?)
	for i = 1, n do
		if not keep or keep(i, n) then
			local a0, a1 = math.pi * (i - 1) / n, math.pi * i / n
			local x0, y0, x1, y1 = -cos(a0) * span / 2, sin(a0) * rise, -cos(a1) * span / 2, sin(a1) * rise
			local a = (a0 + a1) / 2
			local ox, oy = -cos(a) * thick / 2, sin(a) * thick / 2
			w:bar(x0 + ox, y0 + oy, 0, x1 + ox, y1 + oy, 0, thick, color, nil, false, deep + (i % 2) * 0.5)
		end
	end
end

-- a pillar of drums. broken = how much of it is left, 1 for all of it
function Stone.column(w: W, d: number, h: number, left: number)
	w:on(d * 1.7, d * 0.4, d * 1.7, 0, 0, 0, "base")
	w:fine(function()
		w:post(d * 1.36, d * 0.36, 0, d * 0.4, 0, "trimStone")
	end)
	local n = math.max(1, math.floor(h * left / (d * 1.5)))
	for i = 1, n do
		w:post(d * (1 - i * 0.012), d * 1.5, w:rand(-0.05, 0.05) * d * (if left < 1 then 1 else 0), d * 0.76 + (i - 1) * d * 1.5, 0, if i % 2 == 0 then "stone" else "stoneB")
	end
	local top = d * 0.76 + n * d * 1.5
	if left >= 1 then
		w:post(d * 1.3, d * 0.3, 0, top, 0, "trimStone")
		w:on(d * 1.6, d * 0.36, d * 1.6, 0, top + d * 0.3, 0, "trimStone")
	else
		w:post(d * 0.94, d * 0.8, d * 0.06, top - d * 0.2, 0, "stone", { r = { w:rand(8, 18), w:rand(360), 0 } })
	end
end

-- ───────────── towers ─────────────
export type TowerLook = { wall: string?, trim: string?, base: string?, roof: string?, top: string?, windows: number?, glass: string?, blind: number? }
-- a square tower d wide, h high to the edge of its roof. top = "spire" (slate roof), "flat" (teeth) or "ruin". blind = the
-- side without windows because nobody can ever see it: 0 the front, 2 the back
function Stone.tower(w: W, d: number, h: number, o: TowerLook?)
	local look = (o or {}) :: TowerLook
	local wall, trim, base, top = look.wall or "stone", look.trim or "trimStone", look.base or "base", look.top or "spire"
	w:on(d + 5, h * 0.05 + 24, d + 5, 0, -24, 0, base)
	w:on(d + 3, h * 0.07, d + 3, 0, h * 0.05, 0, base)
	w:fine(function()
		w:on(d + 1.8, h * 0.02, d + 1.8, 0, h * 0.12, 0, trim)
		w:on(d + 1.4, h * 0.018, d + 1.4, 0, h * 0.46, 0, trim)
		w:on(d + 1.4, h * 0.018, d + 1.4, 0, h * 0.74, 0, trim)
	end)
	local rows = math.max(3, math.floor(h / 16))
	local step = h * 0.86 / rows
	for i = 1, rows do
		w:on(d - (i % 2) * 0.4, step + 0.05, d - (i % 2) * 0.4, 0, h * 0.14 + (i - 1) * step, 0, if i % 3 == 0 then "stoneB" else wall)
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			w:on(d * 0.2, h * 0.86, d * 0.2, sx * d * 0.47, h * 0.12, sz * d * 0.47, trim)
		end
	end
	local n = look.windows or 1
	for face = 0, 3 do
		if face ~= look.blind then
			w:put(0, 0, 0, face * 90, function()
				for k = 1, n do
					local x = (k - (n + 1) / 2) * d * 0.34
					Stone.window(w, x, h * 0.6, -d / 2, d * 0.12, h * 0.1, look.glass)
				end
				w:fine(function()
					w:box(d * 0.05, h * 0.07, 0.5, 0, h * 0.3, -d / 2, "hole", { shade = false })
				end)
				Stone.relief(w, d * 0.7, h * 0.7, h * 0.16, -d / 2 + 0.1, 2, "stoneB")
			end)
		end
	end
	if top == "ruin" then
		for k = 0, 7 do
			local a = rad(k * 45 + 10)
			if k ~= 2 and k ~= 3 then
				w:on(d * 0.36, h * w:rand(0.03, 0.17), d * 0.34, sin(a) * d * 0.34, h - 0.2, cos(a) * d * 0.34, if k % 2 == 0 then wall else "stoneB", { r = { w:rand(-3, 3), w:rand(-6, 6), w:rand(-3, 3) } })
			end
		end
		return
	end
	-- a wider head on small brackets
	w:fine(function()
		for face = 0, 3 do
			w:put(0, 0, 0, face * 90, function()
				for k = -1, 1, 2 do
					w:wedge(d * 0.12, h * 0.05, 2, k * d * 0.24, h * 0.95, -d / 2 - 0.9, trim, { r = { 180, 0, 0 } })
				end
			end)
		end
	end)
	w:on(d + 3.6, h * 0.02, d + 3.6, 0, h, 0, trim)
	w:on(d + 3, h * 0.08, d + 3, 0, h * 1.02, 0, wall)
	if top == "flat" then
		for face = 0, 3 do
			w:put(0, h * 1.1, 0, face * 90, function()
				for k = -1, 1 do
					w:on(d * 0.2, h * 0.05, 1.6, k * d * 0.42, 0, -(d + 3) / 2 + 0.8, wall)
				end
			end)
		end
		return
	end
	w:on(d + 4.4, h * 0.012, d + 4.4, 0, h * 1.1, 0, "hole", { shade = false })
	w:spire(d + 5, d * 1.9, d + 5, 0, h * 1.11, 0, look.roof or "slateRoof")
	w:spire(d * 0.72, d * 1.3, d * 0.72, 0, h * 1.11 + d * 0.86, 0, look.roof or "slateRoof", { tint = -0.1 })
	w:post(d * 0.05, d * 0.5, 0, h * 1.11 + d * 1.96, 0, "gold")
	w:ball(d * 0.12, d * 0.12, d * 0.12, 0, h * 1.11 + d * 2.2, 0, "goldBright")
end

-- ───────────── houses ─────────────
-- a stone and timber house: sx wide, sz deep, h high to its eaves. broken = its roof has fallen in
function Stone.house(w: W, sx: number, sz: number, h: number, i: number, broken: boolean?)
	local roof = if i % 2 == 0 then "slateRoof" else "slateRoofB"
	local low = h * 0.44
	w:on(sx + 1.4, 15.6, sz + 1.4, 0, -14, 0, "base")
	w:on(sx, low, sz, 0, 0, 0, "stone")
	for a = -1, 1, 2 do
		for b = -1, 1, 2 do
			w:on(1.8, low, 1.8, a * (sx / 2 - 0.5), 0, b * (sz / 2 - 0.5), "trimStone")
		end
	end
	Stone.relief(w, sx * 0.8, low * 0.8, 1.6, -sz / 2 + 0.05, 5, "stoneB")
	-- the door, deep under its arch
	w:put(-sx * 0.2, 0, -sz / 2, 0, function()
		w:on(4.6, 6.8, 0.9, 0, 0, -0.2, "trimStone")
		w:on(3.2, 6, 1.1, 0, 0, -0.24, "plank")
		w:box(3.3, 0.35, 1.2, 0, 1.8, -0.26, "iron")
		w:box(3.3, 0.35, 1.2, 0, 4.4, -0.26, "iron")
		w:on(6, 0.7, 3, 0, 0, -1.4, "base")
	end)
	Stone.window(w, sx * 0.24, low * 0.6, -sz / 2, 1.8, 3, if broken then "hole" else "lit")
	if broken then
		-- what fire and years left of the upper floor
		for k = 1, 7 do
			local x = (k - 4) * sx / 7
			w:on(sx / 7, h * w:rand(0.06, 0.42), 1.2, x, low, sz / 2 - 0.6, "stoneB")
			if k ~= 3 and k ~= 4 then
				w:on(sx / 7, h * w:rand(0.02, 0.24), 1.2, x, low, -sz / 2 + 0.6, "stone")
			end
		end
		for k = -1, 1 do
			w:bar(k * sx * 0.3, low, -sz / 2 + 1, k * sx * 0.3 + w:rand(-3, 3), low + h * 0.5, sz * w:rand(0, 0.4), 0.9, "timber")
		end
		Stone.rubble(w, sx * 0.6, 6, 2.6)
		return
	end
	local ux, uz, up = sx + 1.8, sz + 1.8, h - low
	w:on(ux + 0.5, 0.9, uz + 0.5, 0, low, 0, "timber")
	w:on(ux, up, uz, 0, low, 0, "plaster")
	for a = -1, 1, 2 do
		for b = -1, 1, 2 do
			w:on(1, up, 1, a * (ux / 2 - 0.3), low, b * (uz / 2 - 0.3), "timber")
		end
	end
	w:on(ux + 0.4, 0.9, uz + 0.4, 0, h - 0.8, 0, "timber")
	for k = -1, 1 do
		if k ~= 0 then
			w:bar(k * ux * 0.48, low + 0.8, -uz / 2, k * ux * 0.26, h - 0.8, -uz / 2, 0.7, "timber")
		end
		w:on(0.7, up, 0.7, k * ux * 0.24, low, -uz / 2, "timber")
	end
	Stone.window(w, -ux * 0.12, low + up * 0.52, -uz / 2, 1.7, up * 0.36, "lit", "timber")
	Stone.window(w, ux * 0.12, low + up * 0.52, -uz / 2, 1.7, up * 0.36, if i % 3 == 0 then "hole" else "lit", "timber")
	-- a steep roof with a shadow under its edge, a thinner skirt and a ridge
	local rh = uz * 0.92
	w:on(ux + 2.6, 0.5, uz + 2.6, 0, h - 0.1, 0, "hole", { shade = false })
	w:gable(ux + 3, rh, uz + 3.4, 0, h + 0.3, 0, roof)
	for side = -1, 1, 2 do
		w:box(ux + 3.4, 0.7, 3.2, 0, h + 0.3, side * (uz / 2 + 2), roof, { r = { side * 24, 0, 0 }, tint = -0.08 })
		-- plaster and beams in the gable
		w:put(side * (ux / 2 + 1.46), 0, 0, 0, function()
			w:gable(0.2, rh - 2, uz + 0.6, 0, h + 0.3, 0, "plaster")
			for b = -1, 1, 2 do
				w:on(0.5, rh * 0.36, 0.7, 0, h + 0.3, b * uz * 0.13, "timber")
			end
			w:on(0.5, 0.7, uz * 0.56, 0, h + rh * 0.36, 0, "timber")
		end)
	end
	w:box(ux + 3.8, 0.9, 0.9, 0, h + rh + 0.3, 0, "ridge")
	-- a dormer and a chimney
	w:put(ux * 0.2, h + rh * 0.26, -uz * 0.36, 0, function()
		w:on(3.4, 3.6, 4, 0, -0.6, 0, "plaster")
		w:box(1.5, 2, 0.4, 0, 1.2, -2, "lit", { shade = false })
		w:put(0, 3, 0, 90, function()
			w:gable(5.2, 2.6, 4.8, 0, 0, 0, roof)
		end)
	end)
	w:put(-ux * 0.3, h + rh * 0.3, uz * 0.12, 0, function()
		w:on(2.6, rh * 0.9, 2.6, 0, 0, 0, "stoneB")
		w:on(3.4, 0.8, 3.4, 0, rh * 0.9, 0, "trimStone")
		if i % 2 == 1 then
			w:smoke(0, rh * 0.96, 0, 3.4)
		end
	end)
	w:fine(function()
		w:box(ux * 0.4, 0.5, 2, -ux * 0.24, h + rh * 0.22, -uz * 0.46, "moss", { r = { -45, 0, 0 }, shade = false })
	end)
end

-- ───────────── statues ─────────────
-- one of the Wardens: a hooded giant of stone leaning on a sword, h studs high with its base
function Stone.warden(w: W, h: number, glow: string)
	w:on(h * 0.44, h * 0.06, h * 0.4, 0, 0, 0, "base")
	w:on(h * 0.38, h * 0.09, h * 0.34, 0, h * 0.06, 0, "stoneB")
	w:on(h * 0.4, h * 0.02, h * 0.36, 0, h * 0.15, 0, "trimStone")
	for k = -2, 2 do
		Stone.glyph(w, k * h * 0.065, h * 0.105, -h * 0.172, h * 0.026, glow)
	end
	w:put(0, h * 0.17, h * 0.02, 0, function()
		-- the robe: long folds, wide at the ground
		for k = 0, 8 do
			local a = rad(k * 40)
			local r0, r1 = h * (0.135 + (k % 2) * 0.012), h * 0.07
			w:bar(sin(a) * r0, 0, cos(a) * r0 * 0.8, sin(a) * r1, h * 0.4, cos(a) * r1 * 0.8, h * 0.1, if k % 2 == 0 then "stone" else "stoneB", nil, false, h * 0.06)
		end
		w:on(h * 0.17, h * 0.4, h * 0.12, 0, 0, 0, "stoneB")
		-- belt, chest and shoulders in plate
		w:on(h * 0.19, h * 0.03, h * 0.15, 0, h * 0.38, 0, "trimStone")
		w:wedge(h * 0.22, h * 0.17, h * 0.09, 0, h * 0.41, -h * 0.03, "stone", { r = { 0, 180, 0 } })
		w:on(h * 0.23, h * 0.16, h * 0.1, 0, h * 0.41, h * 0.02, "stone")
		for side = -1, 1, 2 do
			w:box(h * 0.12, h * 0.07, h * 0.15, side * h * 0.145, h * 0.565, 0, "trimStone", { r = { 0, 0, -side * 22 } })
			w:box(h * 0.1, h * 0.06, h * 0.13, side * h * 0.165, h * 0.525, 0, "stoneB", { r = { 0, 0, -side * 30 } })
			w:bar(side * h * 0.16, h * 0.53, 0, side * h * 0.13, h * 0.4, -h * 0.05, h * 0.06, "stone")
			w:bar(side * h * 0.13, h * 0.4, -h * 0.05, side * h * 0.02, h * 0.42, -h * 0.13, h * 0.05, "stoneB")
			w:box(h * 0.045, h * 0.05, h * 0.05, side * h * 0.018, h * 0.425 - side * h * 0.012, -h * 0.135, "trimStone")
		end
		-- a cloak down the back
		w:wedge(h * 0.32, h * 0.6, h * 0.1, 0, 0, h * 0.09, "stoneB")
		-- the hood, dark inside
		w:put(0, h * 0.62, -h * 0.012, 0, function()
			w:on(h * 0.09, h * 0.1, h * 0.09, 0, 0, 0, "hole", { shade = false })
			for side = -1, 1, 2 do
				w:box(h * 0.035, h * 0.13, h * 0.13, side * h * 0.055, h * 0.05, h * 0.01, "stone", { r = { 0, 0, side * 12 } })
				w:box(h * 0.075, h * 0.03, h * 0.15, side * h * 0.028, h * 0.125, h * 0.005, "stone", { r = { 0, 0, -side * 34 } })
				w:box(h * 0.012, h * 0.007, h * 0.01, side * h * 0.018, h * 0.055, -h * 0.047, glow, { shade = false })
			end
			w:on(h * 0.12, h * 0.13, h * 0.05, 0, 0, h * 0.055, "stone")
		end)
		-- a ring of broken stone behind the head, like the edge of a coin
		w:put(0, h * 0.68, h * 0.09, 0, function()
			for k = 0, 13 do
				if k ~= 3 and k ~= 9 then
					w:box(h * 0.058, h * 0.026, h * 0.02, sin(rad(k * 360 / 14)) * h * 0.145, cos(rad(k * 360 / 14)) * h * 0.145, 0, "trimStone", { r = { 0, 0, -k * 360 / 14 } })
				end
			end
		end)
		-- the sword, point down between the feet
		w:put(0, 0, -h * 0.15, 0, function()
			w:on(h * 0.05, h * 0.36, h * 0.018, 0, h * 0.01, 0, "stoneB")
			w:on(h * 0.012, h * 0.3, h * 0.022, 0, h * 0.05, 0, glow, { shade = false })
			w:box(h * 0.17, h * 0.022, h * 0.034, 0, h * 0.375, 0, "trimStone")
			w:on(h * 0.024, h * 0.08, h * 0.024, 0, h * 0.38, 0, "iron")
			w:box(h * 0.045, h * 0.045, h * 0.045, 0, h * 0.475, 0, "trimStone", { r = { 45, 0, 45 } })
		end)
	end)
	w:put(0, h * 0.17, 0, 0, function()
		Stone.moss(w, h * 0.3, 0, -h * 0.17, 4)
	end)
end

-- ───────────── seals ─────────────
-- the light of a seal around the current place, r wide, facing -z: rings of writing that turn against each other
function Stone.seal(w: W, r: number, color: string, pale: string)
	-- stitched = weak phones see every second piece
	local function band(n: number, far: number, wide: number, tone: string, stitched: boolean?)
		-- so long that the pieces meet at their outer corners, else the circle shows notches there
		local long = 2 * (far + wide / 2) * math.tan(rad(180 / n)) + 0.02
		for k = 1, n do
			w:fineIf(stitched == true and k % 2 == 0, function()
				w:box(long, wide, 0.3, sin(rad(k * 360 / n)) * far, cos(rad(k * 360 / n)) * far, 0, tone, { r = { 0, 0, -k * 360 / n }, shade = false })
			end)
		end
	end
	local function turning(speed: number, back: number, draw: () -> ())
		w:put(0, 0, back, 0, function()
			-- the mover turns around y, so lay it on its side and draw standing up again
			w:moving("spin", 1, speed, function()
				w:put(0, 0, 0, 0, draw, 90)
			end, 0, 0)
		end, -90)
	end
	-- the small ones stand seven in a row, so they are drawn with half the pieces
	local large = r > 9
	turning(46, 0, function()
		band(if large then 36 else 24, r, 0.5, pale, not large)
		w:fine(function()
			band(if large then 30 else 18, r * 0.8, 0.3, color)
			local n = if large then 10 else 4
			for k = 1, n do
				local a = k * 360 / n
				w:put(sin(rad(a)) * r * 0.9, cos(rad(a)) * r * 0.9, 0, 0, function()
					Stone.glyph(w, 0, 0, 0, r * 0.074, color)
				end, 0, -a)
			end
		end)
	end)
	turning(-32, -0.3, function()
		-- eight drops for the eight inks, in the gaps of a broken ring
		for k = 0, 7 do
			w:fineIf(k % 2 == 1, function()
				w:put(sin(rad(k * 45)) * r * 0.56, cos(rad(k * 45)) * r * 0.56, 0, 0, function()
					Stone.drop(w, r * 0.1, color)
				end, 0, -k * 45)
			end)
			for half = -1, if large then 1 else -1, 2 do
				local a = k * 45 + 22.5 + (if large then half * 6.5 else 0)
				w:box(r * (if large then 0.15 else 0.24), 0.5, 0.3, sin(rad(a)) * r * 0.62, cos(rad(a)) * r * 0.62, 0, pale, { r = { 0, 0, -a }, shade = false })
			end
		end
		if large then
			w:fine(function()
				band(24, r * 0.4, 0.35, pale)
			end)
		end
	end)
	Stone.nib(w, r * 0.58, pale)
end

return Stone
