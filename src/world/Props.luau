--!strict
-- Things that stand in more than one place: book houses, lamps, bells, bridges, trees, clouds, the sky palace.
-- Fronts face -z. They use palette names from Props.palette, which an area may override.
local Kit = require(script.Parent.Kit)
type W = Kit.Kit

local P = {}

P.palette = {
	-- paper, stone, wood and metal
	pages = "FFF3D6 wall", timber = "6E4A34 wood", ink = "2B2433 trim", gold = "F2BE4E trim metal", goldDeep = "B57E2A trim",
	stone = "DCCBAA rock", stoneDark = "AFA095 rock", iron = "4A4552 trim", moss = "8FAE5A leaf",
	-- light. A pane is glass by day and lit after sunset
	glow = "9CCBE4 pane", lamp = "FFC861 light neon", pane = "7FB2D2 pane", white = "FFFFFF light neon",
	inkWater = "2F86CC water", inkShine = "9FE0FF light neon",
	skin = "F6CFA6 wall", grass = "9DBB58 leaf", grassTip = "C3D479 leaf", bloom = "FFF3D8 leaf",
	-- far away things are paler and bluer
	giantSkin = "CDBFB6 sky2", giantMoss = "93B79A sky2", giantLeaf = "7BA497 sky2", paperBright = "FFFFFF sky2",
	palace = "FFF1CC sky2", palaceDark = "8E95CC sky2", palaceGlow = "FFE39A light neon",
}

local cos, sin, atan2, deg, sqrt = math.cos, math.sin, math.atan2, math.deg, math.sqrt

-- ───────────── books ─────────────
-- lying flat, standing on y. wide x, deep z, thick y. The spine is on the -x side
function P.book(w: W, sx: number, t: number, sz: number, y: number, cover: string, bands: boolean?)
	local c = math.min(0.7, t * 0.16)
	w:on(sx, c, sz, 0, y, 0, cover)
	w:on(sx - 0.9, t - 2 * c, sz - 1.1, 0.1, y + c, 0, "pages")
	w:on(sx, c, sz, 0, y + t - c, 0, cover)
	w:on(0.7, t, sz, -sx / 2 + 0.1, y, 0, cover, { tint = -0.12 })
	if bands then
		w:fine(function()
			w:on(0.8, t + 0.1, 0.5, -sx / 2 + 0.05, y, sz * 0.3, "gold")
			w:on(0.8, t + 0.1, 0.5, -sx / 2 + 0.05, y, -sz * 0.3, "gold")
		end)
	end
end

-- a roof that is an open book laid face down: covers on top, pages showing under them. Ridge runs front to back
function P.bookRoof(w: W, sx: number, rise: number, sz: number, y: number, cover: string, wall: string, over: number?)
	local half = sx / 2 + (over or 1.7)
	local a = atan2(rise, half)
	local len = sqrt(rise * rise + half * half)
	for side = -1, 1, 2 do
		local nx, ny = side * sin(a), cos(a)
		local cx, cy = side * half / 2, y + rise / 2
		w:box(len + 0.5, 0.55, sz + 2.8, cx + nx * 0.62, cy + ny * 0.62, 0, cover, { r = { 0, 0, -side * deg(a) } })
		w:box(len - 0.7, 0.8, sz + 1.8, cx - nx * 0.02 - side * 0.1, cy - ny * 0.02, 0, "pages", { r = { 0, 0, -side * deg(a) } })
	end
	w:cyl(1.3, sz + 3, 0, y + rise + 0.75, 0, cover, { r = { 90, 0, 0 }, tint = -0.15 })
	w:put(0, y, 0, 90, function()
		w:gable(sz - 0.1, rise * (sx / 2) / half + 0.2, sx, 0, 0, 0, wall)
	end)
	w:fine(function()
		for side = -1, 1, 2 do
			w:cyl(1.45, 0.5, 0, y + rise + 0.75, side * (sz / 2 - 0.6), "gold", { r = { 90, 0, 0 } })
		end
	end)
end

-- a wide window in a dark frame, split into n panes by thin bars, on a wall that faces -z
function P.window(w: W, x: number, y: number, z: number, ww: number, wh: number, n: number?, dark: boolean?)
	local count = n or 1
	local wide = ww * count + 0.4 * (count - 1)
	w:box(wide + 0.8, wh + 0.8, 0.3, x, y, z, "timber")
	w:box(wide, wh, 0.36, x, y, z - 0.05, if dark then "pane" else "glow")
	w:fine(function()
		w:box(wide, 0.24, 0.44, x, y + wh * 0.14, z - 0.06, "timber")
		if count > 1 then
			w:box(0.3, wh, 0.42, x, y, z - 0.06, "timber")
		end
	end)
end

export type House = { sx: number, h: number, sz: number, wall: string, roof: string, rise: number?, door: string?, back: boolean?, chimney: boolean?, bell: boolean? }
-- a tall narrow house with an open book for a roof. The upper floors lean out over the door
function P.house(w: W, o: House)
	local sx, sz = o.sx, o.sz
	local low = math.min(6, o.h * 0.5)
	local high = o.h - low
	local ux, uz = sx + 1.4, sz + 1.4
	w:on(sx + 0.8, 1, sz + 0.8, 0, 0, 0, "stone")
	w:on(sx, low, sz, 0, 1, 0, o.wall, { tint = -0.06 })
	w:on(ux, high, uz, 0, 1 + low, 0, o.wall)
	w:on(ux + 0.5, 0.8, uz + 0.5, 0, 0.6 + low, 0, "timber")
	local rows = if high > 9.5 then 2 else 1
	local across = if sx > 9 then 3 else 2
	for face = 0, if o.back then 1 else 0 do
		w:put(0, 0, 0, face * 180, function()
			for side = -1, 1, 2 do
				w:on(0.6, high, 0.6, side * (ux / 2 - 0.15), 1 + low, -uz / 2 + 0.15, "timber")
			end
			for r = 1, rows do
				P.window(w, 0, 1 + low + high * (r - 0.42) / rows, -uz / 2, (ux - 4) / across - 0.4, math.min(3.2, high / rows * 0.46), across, w:rand() < 0.4)
			end
			-- crossed beams under the lowest window
			local foot, reach = 1 + low + 0.4, high / rows * 0.36
			for side = -1, 1, 2 do
				w:bar(side * (ux / 2 - 0.3), foot, -uz / 2 + 0.1, side * 0.3, foot + reach, -uz / 2 + 0.1, 0.45, "timber")
			end
		end)
	end
	-- the door and one window beside it
	local front = -sz / 2
	local dx = sx * 0.2
	w:on(3, 4.4, 0.3, dx, 1, front, "timber")
	w:on(2.2, 3.9, 0.42, dx, 1, front - 0.05, o.door or "roofTeal")
	P.window(w, -sx * 0.24, 1 + low * 0.55, front, 2, 2.1)
	w:fine(function()
		w:cyl(3, 0.36, dx, 5.3, front, "timber", { r = { 90, 0, 0 } })
		w:on(3.8, 0.5, 1.8, dx, 0, front - 1.2, "stoneDark")
	end)
	local top = o.h + 0.9
	local rise = o.rise or ux * 0.66
	P.bookRoof(w, ux, rise, uz, top, o.roof, o.wall)
	for face = 0, if o.back then 1 else 0 do
		w:put(0, top + rise * 0.3, 0, face * 180, function()
			w:cyl(2.7, 0.3, 0, 0, -uz / 2, "timber", { r = { 90, 0, 0 } })
			w:cyl(1.9, 0.36, 0, 0, -uz / 2 - 0.05, "glow", { r = { 90, 0, 0 } })
		end)
	end
	if o.chimney then
		w:on(2, 5, 2, ux * 0.27, top + rise * 0.3, uz * 0.2, "stoneDark")
		w:on(2.6, 0.7, 2.6, ux * 0.27, top + rise * 0.3 + 5, uz * 0.2, "timber")
	end
	if o.bell then
		w:put(0, top + rise - 0.4, -uz / 2 - 0.9, 0, function()
			w:fine(function()
				w:moving("swing", 9, 3.2, function()
					P.bell(w, 2.3, true)
				end)
			end)
		end)
	end
end

-- far away houses: a few parts, still a book roof and warm windows
function P.farHouse(w: W, sx: number, h: number, sz: number, wall: string, roof: string)
	w:on(sx, h, sz, 0, 0, 0, wall)
	local rise = sx * 0.62
	local half = sx / 2 + 1.2
	local a = atan2(rise, half)
	local len = sqrt(rise * rise + half * half)
	for side = -1, 1, 2 do
		w:box(len + 0.6, 1, sz + 2.4, side * half / 2, h + rise / 2 + 0.2, 0, roof, { r = { 0, 0, -side * deg(a) } })
	end
	w:box(sx * 0.69, sx * 0.69, sz - 0.2, 0, h, 0, wall, { r = { 0, 0, 45 } })
	w:box(sx + 0.5, 0.6, sz + 0.5, 0, h * 0.5, 0, "timber")
	w:box(sx * 0.5, h * 0.17, sz + 0.3, 0, h * 0.76, 0, "glow")
	w:box(sx * 0.5, h * 0.17, sz + 0.3, w:rand(-0.2, 0.2) * sx, h * 0.24, 0, "glow")
end

-- a tower of big books, each turned a little, with windows in the pages
function P.stackTower(w: W, n: number, sx: number, sz: number, covers: { string }, thick: number?, twist: number?): number
	local y = 0
	for i = 1, n do
		local f = 1 - (i - 1) * 0.055
		local t = (thick or 7) * w:rand(0.9, 1.12)
		w:put(w:rand(-0.4, 0.4), 0, w:rand(-0.4, 0.4), (w:rand() - 0.5) * (twist or 16) + (if i % 2 == 0 then 180 else 0), function()
			P.book(w, sx * f, t, sz * f, y, covers[(i - 1) % #covers + 1])
			-- windows cut right through the pages
			w:box(1.6, t * 0.4, sz * f - 0.9, w:rand(-0.2, 0.24) * sx, y + t * 0.5, 0, "glow")
			if i % 2 == 1 then
				w:box(1.6, t * 0.4, sz * f - 0.9, w:rand(-0.32, -0.22) * sx, y + t * 0.5, 0, "glow")
			end
		end)
		y += t
	end
	return y
end

-- ───────────── bells and lamps ─────────────
local BELL = { { 0.34, 0.08 }, { 0.5, 0.12 }, { 0.58, 0.2 }, { 0.65, 0.2 }, { 0.75, 0.13 }, { 0.89, 0.09 }, { 1, 0.07 } }
-- hangs down from the current place. d = width of the mouth
function P.bell(w: W, d: number, small: boolean?, color: string?)
	local c = color or "gold"
	local y = -d * 0.08
	w:ball(d * 0.2, d * 0.2, d * 0.2, 0, 0, 0, c)
	for i, s in BELL do
		if small and (i == 1 or i == 3) then
			y -= s[2] * d
			continue
		end
		local h = s[2] * d * (if small and (i == 2 or i == 4) then 2 else 1)
		w:cyl(s[1] * d, h, 0, (if small then y + (h - s[2] * d) else y) - h / 2, 0, c, if i == 6 then { tint = -0.12 } else nil)
		y -= s[2] * d
	end
	w:ball(d * 0.2, d * 0.2, d * 0.2, 0, y - d * 0.03, 0, "iron")
	return y
end

-- paper lantern hanging from the current place
function P.lantern(w: W, d: number, color: string?, bright: number?)
	w:cyl(d * 0.62, d * 0.14, 0, -d * 0.1, 0, "ink")
	w:ball(d, d, d, 0, -d * 0.62, 0, color or "lamp")
	w:cyl(d * 0.62, d * 0.14, 0, -d * 1.14, 0, "ink")
	if bright then
		w:light(0, -d * 0.62, 0, color or "lamp", bright, 1.1)
	end
end

-- a street lamp: a quill standing in an ink pot, lantern on its hook
function P.lamp(w: W, h: number?, bright: number?)
	local tall = h or 11
	w:post(2.4, 1.3, 0, 0, 0, "ink")
	w:post(0.42, tall, 0, 1.3, 0, "timber")
	w:bar(0, tall + 1.2, 0, 0, tall + 1.7, -2.3, 0.3, "timber")
	w:put(0, tall + 1.6, -2.2, 0, function()
		w:moving("sway", 5, 3.4, function()
			P.lantern(w, 1.9, "lamp", bright or 24)
		end)
	end)
	w:fine(function()
		-- the feather
		w:box(0.12, tall * 0.42, 1.5, 0, tall * 0.98, 0.75, "featherA", { r = { -10, 0, 0 } })
		w:box(0.12, tall * 0.3, 1.1, 0, tall * 1.04, -0.45, "featherB", { r = { 10, 0, 0 } })
	end)
end

-- lanterns on a rope between two points
function P.lanternRope(w: W, ax: number, ay: number, az: number, bx: number, by: number, bz: number, sag: number, n: number, colors: { string })
	w:rope(ax, ay, az, bx, by, bz, sag, 0.16, "ink", n + 1, function(x, y, z, i)
		w:put(x, y, z, 0, function()
			P.lantern(w, 1.35, colors[(i - 1) % #colors + 1])
		end)
	end)
end

-- small flags on a rope
function P.flags(w: W, ax: number, ay: number, az: number, bx: number, by: number, bz: number, sag: number, n: number, colors: { string })
	local turn = deg(atan2(bx - ax, bz - az)) + 90
	w:rope(ax, ay, az, bx, by, bz, sag, 0.12, "ink", n + 1, function(x, y, z, i)
		w:box(1.1, 1.5, 0.1, x, y - 0.8, z, colors[(i - 1) % #colors + 1], { r = { 0, turn, 0 }, shade = false })
	end)
end

-- ───────────── bridge ─────────────
-- an arched bridge along z, centred on the current place. long, wide, high in the middle
function P.bridge(w: W, long: number, wide: number, high: number, deck: string, rail: string, lamps: boolean?)
	local n = 5
	local function at(f: number): (number, number)
		return (f - 0.5) * long, high * 4 * f * (1 - f)
	end
	for i = 1, n do
		local z0, y0 = at((i - 1) / n)
		local z1, y1 = at(i / n)
		local len = sqrt((z1 - z0) ^ 2 + (y1 - y0) ^ 2)
		local tilt = -deg(atan2(y1 - y0, z1 - z0))
		w:box(wide, 0.8, len + 0.2, 0, (y0 + y1) / 2 - 0.35, (z0 + z1) / 2, deck, { r = { tilt, 0, 0 }, solid = true, tint = if i % 2 == 0 then -0.08 else 0 })
		for side = -1, 1, 2 do
			w:box(0.8, 2.4, len + 0.25, side * (wide / 2), (y0 + y1) / 2 + 0.3, (z0 + z1) / 2, rail, { r = { tilt, 0, 0 } })
			w:fine(function()
				w:box(1.1, 0.35, len + 0.25, side * (wide / 2), (y0 + y1) / 2 + 1.65, (z0 + z1) / 2, "gold", { r = { tilt, 0, 0 } })
			end)
		end
	end
	for side = -1, 1, 2 do
		for finish = -1, 1, 2 do
			w:put(side * (wide / 2), 0, finish * long / 2, 0, function()
				w:on(1.4, 3.6, 1.4, 0, 0, 0, rail)
				if lamps then
					w:post(1.2, 1.7, 0, 3.6, 0, "lamp")
					w:post(1.6, 0.4, 0, 5.3, 0, "ink")
					if side == finish and side < 0 then
						w:light(0, 4.5, 0, "lamp", 20, 0.8)
					end
				end
			end)
		end
	end
end

-- a folded paper boat with a candle, floating on the ink
function P.boat(w: W, s: number, color: string)
	w:wedge(1.1 * s, 1.1 * s, 1.6 * s, 0, 0, -1.5 * s, color, { r = { 0, 0, 180 } })
	w:wedge(1.1 * s, 1.1 * s, 1.6 * s, 0, 0, 1.5 * s, color, { r = { 0, 180, 180 } })
	w:on(1.1 * s, 0.6 * s, 1.5 * s, 0, 0, 0, color)
	w:spire(0.9 * s, 1.7 * s, 1.3 * s, 0, 0.5 * s, 0, color)
	w:ball(0.4 * s, 0.4 * s, 0.4 * s, 0, 1.2 * s, -1.2 * s, "lamp")
end

-- ───────────── barrier ─────────────
-- The wall across every fight ground: 60 wide, 34 high, standing at the current place and facing -z (the arrival side).
-- The game shows Crack1 to Crack3 one after another, then throws every Piece away.
-- piece(x, y, w, h, i) draws one piece around 0, 0, 0
function P.barrier(w: W, columns: number, rows: number, light: string, piece: (number, number, number) -> (), seal: () -> ())
	w:named("Glow", function()
		w:on(59, 33.4, 0.4, 0, 0, 1.6, light, { m = "neon" })
	end)
	local pw, ph = 60 / columns, 34 / rows
	local i = 0
	for r = 1, rows do
		for c = 1, columns do
			i += 1
			w:put((c - (columns + 1) / 2) * pw, (r - 0.5) * ph, w:rand(-0.5, 0.5), 0, function()
				w:named("Piece", function()
					piece(pw, ph, i)
				end)
			end, w:rand(-3, 3), w:rand(-4, 4))
		end
	end
	w:put(0, 17, -1.6, 0, function()
		w:named("Seal", seal)
	end)
	-- light that leaks out as it breaks
	for stage, count in { 3, 4, 5 } do
		w:named("Crack" .. stage, function()
			for k = 1, count do
				local a = (k / count + stage * 0.13) * 2 * math.pi
				local x, y = cos(a) * 5, 17 + sin(a) * 4
				for step = 1, 2 + stage do
					local bend = a + w:rand(-0.7, 0.7)
					local long = w:rand(3.4, 5.6)
					local nx, ny = x + cos(bend) * long, y + sin(bend) * long * 0.72
					if math.abs(nx) > 29 or ny > 33 or ny < 0.6 then
						break
					end
					w:bar(x, y, -1.5, nx, ny, -1.5, 0.95 - step * 0.12, light, { m = "neon" }, nil, 0.4)
					x, y = nx, ny
				end
			end
		end)
	end
end

-- a small townsperson: a coat, a round face, a hat
function P.folk(w: W, coat: string, hat: string, s: number)
	w:post(2 * s, 1.5 * s, 0, 0, 0, coat)
	w:post(1.6 * s, 1.1 * s, 0, 1.5 * s, 0, coat)
	w:ball(2 * s, 2 * s, 2 * s, 0, 3.4 * s, 0, "skin")
	w:post(2.5 * s, 0.3 * s, 0, 4 * s, 0, hat)
	w:post(1.5 * s, 1.1 * s, 0, 4.2 * s, 0, hat)
	for side = -1, 1, 2 do
		w:box(0.24 * s, 0.5 * s, 0.2 * s, side * 0.4 * s, 3.4 * s, -0.95 * s, "ink")
	end
end

-- ───────────── ground life ─────────────
-- blades of grass that all lean with the wind, with a flower now and then
function P.tuft(w: W, s: number, flower: string?)
	for i = 1, 3 do
		w:box(0.34 * s, w:rand(1.5, 2.6) * s, 0.14 * s, (i - 2) * 0.42 * s, 0.9 * s, w:rand(-0.3, 0.3) * s, if i == 2 then "grassTip" else "grass", { r = { w:rand(-8, 8), w:rand(360), 16 + i * 5 }, shade = false })
	end
	if flower then
		w:ball(0.7 * s, 0.7 * s, 0.7 * s, 0.7 * s, 2 * s, 0, flower, { shade = false })
	end
end

-- a cliff of broken columns with grass on every ledge, standing on y. The tall side is at the back, +z
function P.cliff(w: W, sx: number, h: number, sz: number, rock: string, top: string)
	for i = 1, 8 do
		local back = i <= 3
		local x = if back then (i - 2) * sx * 0.3 else (i - 6) * sx * 0.24
		local z = if back then sz * 0.2 else -sz * w:rand(0.12, 0.3)
		local tall = h * (if back then w:rand(0.84, 1) else w:rand(0.3, 0.7))
		local wide, deep, turn = sx * w:rand(0.3, 0.42), sz * w:rand(0.5, 0.7), w:rand(-20, 20)
		w:on(wide, tall, deep, x, 0, z, rock, { r = { 0, turn, 0 }, tint = w:rand(-0.12, 0.1) })
		w:on(wide * 1.05, h * 0.045 + 1, deep * 1.05, x, tall - 0.4, z, top, { r = { 0, turn, 0 }, tint = w:rand(-0.05, 0.08) })
	end
	for i = 1, 3 do
		w:wedge(sx * 0.3, h * w:rand(0.14, 0.3), sz * 0.36, (i - 2) * sx * 0.3, 0, -sz * 0.66, rock, { r = { 0, w:rand(-16, 16), 0 }, tint = -0.05 })
	end
end

-- a broken stone arch
function P.ruin(w: W, s: number, rock: string)
	w:on(4 * s, 17 * s, 4 * s, -7 * s, 0, 0, rock)
	w:on(4 * s, 11 * s, 4 * s, 7 * s, 0, 0, rock, { tint = -0.06 })
	w:on(5 * s, 1.4 * s, 5 * s, -7 * s, 17 * s, 0, rock, { tint = 0.1 })
	w:box(9 * s, 3 * s, 3.4 * s, -2.6 * s, 19.4 * s, 0, rock, { r = { 0, 0, 9 } })
	w:box(4 * s, 3 * s, 3.2 * s, 10 * s, 1.5 * s, -5 * s, rock, { r = { 10, 30, 14 } })
	w:box(3 * s, 2.4 * s, 2.6 * s, 2 * s, 1.1 * s, -4 * s, rock, { r = { 0, 50, 6 }, tint = -0.08 })
end

-- a folded paper bird that circles the current place. amount = how wide, period = seconds a round
function P.bird(w: W, s: number, wide: number, period: number, color: string)
	local phase = w:rand()
	w:moving("fly", wide, period, function()
		w:box(0.7 * s, 0.6 * s, 2.6 * s, 0, 0, 0, color, { shade = false })
		w:box(0.4 * s, 0.4 * s, 1.5 * s, 0, 0.5 * s, 1.8 * s, color, { r = { -24, 0, 0 }, shade = false })
	end, 0, phase)
	for side = 1, 2 do
		w:moving("fly", wide, period, function()
			local x = if side == 1 then -1 else 1
			w:box(3 * s, 0.14 * s, 1.7 * s, x * 1.7 * s, 0.1 * s, -0.1 * s, color, { r = { 0, x * 14, 0 }, tint = -0.05, shade = false })
		end, side, phase)
	end
end

-- a very old tree, as tall as a church
function P.oldTree(w: W, h: number, leaf: string, leaf2: string)
	w:post(h * 0.13, h * 0.5, 0, 0, 0, "bark")
	for i = 1, 5 do
		local a = i * 72 * math.pi / 180
		w:bar(0, h * 0.1, 0, cos(a) * h * 0.17, -0.5, sin(a) * h * 0.17, h * 0.06, "bark", nil, true)
		w:bar(0, h * 0.4, 0, cos(a + 0.5) * h * 0.22, h * 0.62, sin(a + 0.5) * h * 0.22, h * 0.045, "bark", nil, true)
		local d = h * w:rand(0.3, 0.38)
		w:ball(d, d, d, cos(a + 0.5) * h * 0.27, h * w:rand(0.62, 0.72), sin(a + 0.5) * h * 0.27, if i % 2 == 0 then leaf else leaf2)
	end
	w:ball(h * 0.46, h * 0.46, h * 0.46, 0, h * 0.84, 0, leaf)
	w:ball(h * 0.26, h * 0.26, h * 0.26, h * 0.16, h * 1, h * 0.05, leaf2)
end

-- paper hills and mountains along x, standing on y. Fronts face +z
function P.cutHills(w: W, wide: number, d0: number, d1: number, color: string)
	local x = -wide / 2
	while x < wide / 2 do
		local d = w:rand(d0, d1)
		w:cyl(d, 2, x, -d * 0.16, w:rand(-1, 1), color, { r = { 90, 0, 0 }, tint = w:rand(-0.05, 0.07), shade = false })
		x += d * w:rand(0.5, 0.72)
	end
end
function P.cutPeaks(w: W, wide: number, s0: number, s1: number, color: string, snow: string?)
	local x = -wide / 2
	while x < wide / 2 do
		local s = w:rand(s0, s1)
		w:box(s, s, 2, x, 0, 0, color, { r = { 0, 0, 45 }, tint = w:rand(-0.05, 0.05), shade = false })
		if snow then
			w:box(s * 0.26, s * 0.26, 2, x, s * 0.707 - s * 0.26 * 0.707, 1.4, snow, { r = { 0, 0, 45 }, shade = false })
		end
		x += s * w:rand(0.6, 0.95)
	end
end

-- ───────────── trees ─────────────
function P.tree(w: W, h: number, leaf: string, leaf2: string, r: number?)
	local round = r or h * 0.36
	w:bar(0, 0, 0, h * 0.05, h * 0.5, 0, h * 0.075, "bark", nil, true)
	w:bar(h * 0.05, h * 0.42, 0, -h * 0.12, h * 0.68, h * 0.05, h * 0.05, "bark", nil, true)
	w:ball(round * 1.5, round * 1.5, round * 1.5, h * 0.06, h * 0.78, 0, leaf)
	w:ball(round * 1.15, round * 1.15, round * 1.15, -h * 0.2, h * 0.66, h * 0.08, leaf2)
	w:ball(round * 1.05, round * 1.05, round * 1.05, h * 0.27, h * 0.62, -h * 0.05, leaf2)
	w:fine(function()
		w:ball(round * 0.8, round * 0.8, round * 0.8, h * 0.02, h * 0.62, -h * 0.2, leaf)
	end)
end

-- ───────────── sky ─────────────
-- a flat paper cloud on strings, facing +z (toward the arrival point), with an ink edge behind it
function P.cloud(w: W, s: number, color: string, edge: string, strings: number?)
	local bumps = { { -9, 0.6, 7 }, { -4, 2.6, 9 }, { 2.5, 3.6, 11 }, { 8.5, 1.4, 8.4 }, { 13, -0.2, 5.5 } }
	w:box(26 * s, 4 * s, 0.8 * s, 1.5 * s, -1.6 * s, 0, color, { shade = false })
	w:box(27.2 * s, 5.1 * s, 0.6 * s, 1.5 * s, -1.6 * s, -0.5 * s, edge, { shade = false })
	for _, b in bumps do
		w:cyl(b[3] * s, 0.8 * s, b[1] * s, b[2] * s, 0, color, { r = { 90, 0, 0 }, shade = false })
		w:cyl((b[3] + 1.2) * s, 0.6 * s, b[1] * s, b[2] * s, -0.5 * s, edge, { r = { 90, 0, 0 }, shade = false })
	end
	if strings then
		for side = -1, 1, 2 do
			w:box(0.35 * s, strings, 0.35 * s, side * 6 * s + 1.5 * s, strings / 2, -0.2 * s, edge, { shade = false })
		end
	end
end

-- The Last Page: a gold and ink palace on a floating page. About 220 studs wide at size 1
function P.palace(w: W, s: number)
	local function tower(x: number, z: number, d: number, h: number, cap: number)
		w:post(d * s, h * s, x * s, 0, z * s, "palace", { shade = false })
		w:post(d * 1.16 * s, h * 0.05 * s, x * s, h * 0.62 * s, z * s, "palaceDark", { shade = false })
		w:post(d * 1.2 * s, h * 0.06 * s, x * s, h * 0.95 * s, z * s, "palaceDark", { shade = false })
		w:spire(d * 1.35 * s, cap * s, d * 1.35 * s, x * s, h * s, z * s, "palaceDark", { shade = false })
		w:box(d * 0.3 * s, h * 0.2 * s, 1 * s, x * s, h * 0.8 * s, (z + d / 2) * s, "palaceGlow")
		w:ball(d * 0.22 * s, d * 0.22 * s, d * 0.22 * s, x * s, (h + cap) * s, z * s, "palaceGlow")
	end
	-- the page it stands on, curling at both ends
	w:box(200 * s, 5 * s, 90 * s, 0, -3 * s, 0, "palace", { shade = false })
	w:box(34 * s, 5 * s, 90 * s, -112 * s, 3.4 * s, 0, "palace", { r = { 0, 0, -22 }, shade = false })
	w:box(34 * s, 5 * s, 90 * s, 112 * s, 3.4 * s, 0, "palace", { r = { 0, 0, 22 }, shade = false })
	w:box(150 * s, 9 * s, 60 * s, 0, -10 * s, 0, "palaceDark", { shade = false })
	w:box(92 * s, 12 * s, 36 * s, 0, -20 * s, 0, "palaceDark", { shade = false })
	w:spire(50 * s, -40 * s, 24 * s, 0, -26 * s, 0, "palaceDark", { shade = false })
	-- keep and wings
	w:on(74 * s, 34 * s, 40 * s, 0, 0, 0, "palace", { shade = false })
	w:on(130 * s, 20 * s, 30 * s, 0, 0, -4 * s, "palace", { shade = false })
	w:on(78 * s, 3 * s, 44 * s, 0, 33 * s, 0, "palaceDark", { shade = false })
	w:on(134 * s, 2.4 * s, 34 * s, 0, 19 * s, -4 * s, "palaceDark", { shade = false })
	-- a gate like an open book
	w:on(20 * s, 26 * s, 2 * s, 0, 0, 20.4 * s, "palaceDark", { shade = false })
	w:on(7.5 * s, 21 * s, 2 * s, -4.4 * s, 0, 21 * s, "palaceGlow")
	w:on(7.5 * s, 21 * s, 2 * s, 4.4 * s, 0, 21 * s, "palaceGlow")
	for i = -3, 3 do
		if math.abs(i) > 1 then
			w:on(4 * s, 9 * s, 1 * s, i * 9.5 * s, 14 * s, 20.4 * s, "palaceGlow")
		end
	end
	tower(0, -6, 24, 86, 46)
	tower(-34, 6, 15, 56, 30)
	tower(34, 6, 15, 56, 30)
	tower(-62, -4, 12, 40, 24)
	tower(62, -4, 12, 40, 24)
	-- a gold ring turning behind the tall tower
	w:put(0, 84 * s, -14 * s, 0, function()
		w:moving("spin", 1, 60, function()
			w:put(0, 0, 0, 0, function()
				w:ring(20, 38 * s, 2 * s, 2 * s, -1 * s, "palaceGlow", { shade = false })
			end, 90)
		end)
	end)
end

-- ───────────── the Sleeping Giant ─────────────
-- a mossy giant asleep on its side, about 330 long, facing -z. Its belly breathes
function P.giant(w: W, s: number)
	local function hill(d: number, x: number, y: number, z: number, c: string, tint: number?)
		w:ball(d * s, d * s, d * s, x * s, y * s, z * s, c, { shade = false, tint = tint })
	end
	-- head on its arm
	hill(96, -112, 30, 0, "giantSkin")
	hill(22, -112, 34, -48, "giantSkin", 0.12)
	hill(100, -106, 40, 14, "giantMoss")
	hill(44, -150, 62, 4, "giantMoss", 0.1)
	hill(26, -66, 40, -22, "giantSkin", -0.06)
	for side = -1, 1, 2 do
		w:box(19 * s, 3.4 * s, 4 * s, (-112 + side * 21) * s, 44 * s, -42 * s, "ink", { r = { 0, side * -22, side * -9 }, shade = false })
	end
	w:box(20 * s, 3 * s, 4 * s, -110 * s, 17 * s, -46 * s, "ink", { r = { 0, 0, 5 }, shade = false })
	hill(52, -84, 0, -46, "giantSkin", -0.05)
	hill(44, -128, -4, -58, "giantSkin", -0.05)
	-- a belly that rises and falls
	w:put(0, 0, 0, 0, function()
		w:moving("bob", 5 * s, 6.5, function()
			hill(168, 10, 14, 14, "giantMoss")
			hill(60, 44, 74, -6, "giantMoss", 0.1)
			hill(46, -28, 78, 6, "giantMoss", -0.08)
			for _, t in { { 4, 96, 4, 34 }, { 30, 94, -10, 26 }, { -22, 94, -8, 24 }, { 62, 82, 0, 28 } } do
				w:post(4 * s, 12 * s, t[1] * s, t[2] * s, t[3] * s, "timber", { shade = false })
				w:spire(t[4] * 0.6 * s, t[4] * s, t[4] * 0.6 * s, t[1] * s, (t[2] + 9) * s, t[3] * s, "giantLeaf", { shade = false })
			end
		end)
	end)
	hill(120, 92, 8, 4, "giantMoss", -0.06)
	hill(86, 142, 6, -14, "giantMoss")
	hill(52, 182, 4, -24, "giantSkin")
	hill(20, 186, 32, -40, "giantSkin", 0.1)
	-- it snores in paper letters
	for i = 1, 3 do
		w:put((-150 - i * 16) * s, (74 + i * 27) * s, -20 * s, 0, function()
			w:moving("bob", 3 * s, 3 + i * 0.4, function()
				local z = (6 + i * 4) * s
				w:box(z, z * 0.2, 2, 0, z * 0.45, 0, "paperBright", { shade = false })
				w:box(z * 1.2, z * 0.2, 2, 0, 0, 0, "paperBright", { r = { 0, 0, 45 }, shade = false })
				w:box(z, z * 0.2, 2, 0, -z * 0.45, 0, "paperBright", { shade = false })
			end)
		end, 0, i * 6)
	end
end

return P
