--!strict
-- What the books of the ten devils share: black, grey, white and one red, white edges round black shapes, and films told in
-- short words. Nothing in here has a look of its own. Shapes, pages, habits and throws are in the file of each book.
local Binding = require(script.Parent.Binding)
local Ink = require(script.Parent.Ink)

local Dark = {}

-- the same tones as the bodies of the ten (Looks/Beasts), as words for s:palette
Dark.tones = {
	black = "131217", coal = "1E1C21", slate = "2D2E36", ash = "4B4C55", steel = "565863", pale = "A7A8B4", white = "CACAD4",
	edge = "DADAE3", red = "F0142E", blood = "4A0610",
	page = "17171C", pageEdge = "0B0B0E", pageLine = "A7A8B4", gilt = "7C7D8A",
} :: { [string]: string }
-- and as colours for what is drawn on the pages and in the air. Pure white neon burns out, so there is none
local hex = Color3.fromHex
Dark.INK, Dark.COAL, Dark.SLATE = hex("0A0A0D"), hex("1E1C21"), hex("34353E")
Dark.ASH, Dark.SOFT, Dark.PALE, Dark.LINE = hex("565863"), hex("83848F"), hex("B4B5C0"), hex("DADAE3")
Dark.RED, Dark.BLOOD = hex("F0142E"), hex("7A0A18")
Dark.SHINE = hex("23232B") -- the light that lies on black pages

-- ───────────────────────── black shapes with a white edge, for the pens of Binding ─────────────────────────
-- The white one is a little larger and thinner than the black one, so the edge shows from both sides.
type Pen = Binding.Pen
type Opts = { [string]: any }
local EDGE: Opts = { mat = "neon", shadow = false, line = false }
local EDGE2: Opts = { mat = "neon", shadow = false, line = false, d = 2 }
Dark.edge, Dark.edge2 = EDGE, EDGE2
-- a shape that only stronger devices draw takes its white edge with it
local function edgeOf(o: Opts?): Opts
	local d: any = if o then o.d else nil
	return if d and d > 1 then EDGE2 else EDGE
end

function Dark.blade(p: Pen, x0: number, y0: number, x1: number, y1: number, d: number, z: number, fill: string, o: Opts?, rim: number?)
	local e = rim or 0.05
	local dx, dy = x1 - x0, y1 - y0
	local k = e / math.max(0.01, math.sqrt(dx * dx + dy * dy))
	p:spike(x0, y0, x1 + dx * k * 2.6, y1 + dy * k * 2.6, d + e * 2, z, "edge", edgeOf(o), 0.05)
	p:spike(x0, y0, x1, y1, d, z, fill, o, 0.13)
end
function Dark.leaf(p: Pen, x0: number, y0: number, x1: number, y1: number, width: number, z: number, fill: string, o: Opts?, rim: number?)
	local e = rim or 0.045
	local dx, dy = x1 - x0, y1 - y0
	local k = e / math.max(0.01, math.sqrt(dx * dx + dy * dy))
	p:oval(x0 - dx * k, y0 - dy * k, x1 + dx * k * 1.4, y1 + dy * k * 1.4, width + e * 2, z, 0.05, "edge", edgeOf(o))
	p:oval(x0, y0, x1, y1, width, z, 0.13, fill, o)
end
function Dark.disc(p: Pen, x: number, y: number, d: number, z: number, th: number, fill: string, o: Opts?, rim: number?)
	p:disc(x, y, d + (rim or 0.05) * 2, z, th * 0.5, "edge", edgeOf(o))
	p:disc(x, y, d, z, th, fill, o)
end
-- any flat shape without dents. bare: numbers of the sides that get no white line (1 runs from the first point to the second)
function Dark.plate(p: Pen, points: { { number } }, z: number, th: number, fill: string, o: Opts?, bare: { [number]: boolean }?, width: number?)
	p:poly(points, z, th, fill, o)
	Dark.rim(p, points, z, th * 0.6, bare, width, o)
end
function Dark.rim(p: Pen, points: { { number } }, z: number, th: number, bare: { [number]: boolean }?, width: number?, o: Opts?)
	for i = 1, #points do
		if not bare or not bare[i] then
			local a, b = points[i], points[i % #points + 1]
			p:bar(a[1], a[2], b[1], b[2], width or 0.05, z, th, "edge", edgeOf(o))
		end
	end
end

-- a bent branch, arm or horn through { x, y } points, thick at the first one
function Dark.branch(p: Pen, points: { { number } }, w0: number, w1: number, z: number, fill: string, o: Opts?, rim: number?)
	local n, e = #points - 1, rim or 0.045
	for i = 1, n do
		local a, b = points[i], points[i + 1]
		local dx, dy = (b[1] - a[1]) * 0.22, (b[2] - a[2]) * 0.22
		local w = w0 + (w1 - w0) * (i - 1) / math.max(1, n - 1)
		p:oval(a[1] - dx, a[2] - dy, b[1] + dx, b[2] + dy, w + e * 2, z, 0.05, "edge", edgeOf(o))
		p:oval(a[1] - dx, a[2] - dy, b[1] + dx, b[2] + dy, w, z, math.max(0.1, w * 0.8), fill, o)
	end
end

-- ───────────────────────── the same on a page ─────────────────────────
-- a thick black line with a white edge: fingers, necks, branches
function Dark.limb(p: Ink.Pen, points: { { number } }, width: number, k: number?, lift: number?, rim: number?)
	local up = lift or 0.014
	p:trace(points, width, Dark.LINE, k, 1, up, "neon")
	p:trace(points, width - (rim or 0.1), Dark.INK, k, 1, up + 0.014)
end
-- a black blot with a white edge
function Dark.blot(p: Ink.Pen, x: number, y: number, w: number, h: number, turn: number?, lift: number?, rim: number?, alpha: number?)
	local e, up = rim or 0.1, lift or 0.014
	p:oval(x, y, w + e, h + e, turn, Dark.LINE, alpha, up, "neon")
	p:oval(x, y, w, h, turn, Dark.INK, alpha, up + 0.014)
end
-- a sharp black tooth with a white edge, from its foot to its point
function Dark.tooth(p: Ink.Pen, x0: number, y0: number, x1: number, y1: number, width: number, k: number?, lift: number?)
	local up = lift or 0.014
	local f = k or 1
	local x, y = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
	for i = 0, 2 do
		local a, b = i / 3, (i + 1) / 3
		p:line(x0 + (x - x0) * a, y0 + (y - y0) * a, x0 + (x - x0) * b, y0 + (y - y0) * b, width * (1 - a * 0.86), Dark.LINE, 1, up, "neon")
		if i < 2 then
			p:line(x0 + (x - x0) * a, y0 + (y - y0) * a, x0 + (x - x0) * (b - 0.04), y0 + (y - y0) * (b - 0.04), width * (1 - a * 0.86) - 0.09, Dark.INK, 1, up + 0.014)
		end
	end
end

-- ───────────────────────── films told in short words ─────────────────────────
-- A moment: { 0.4, "o1.3 p-12 z-.5 h2.2 r.3 t1 a1", "in" }. A word is a letter and a number. Name only what changes.
--   o  how far open: 0 shut, 1 as built     p pitch   q yaw   l roll     x y z  where it is
--   h  heat   r  ring, 0 to 1   t  what is thrown: the aura reads these three. Naming one sets the others to 0
--   a b c  whatever the book itself makes of them, see Own.act. Say o as well when you say one of them
export type Own = {
	stands: { string }?, -- bones on the spine: they stay in the middle when the book shuts, and look at the reader
	act: ((o: any, a: number, b: number, c: number, open: number) -> ())?,
	alive: { { any } }?, -- waves that go on in every film
}
local NAMES = { o = "open", p = "pitch", q = "yaw", l = "roll", x = "x", y = "y", z = "z" }
local SPARK = { h = 1, r = 2, t = 3 }

local function moment(b: Binding.Book, own: Own, told: { any }): any
	local o: any = {}
	local extra: { [string]: number } = {}
	for key, value in string.gmatch(told[2], "(%a)(%-?[%d%.]+)") do
		local n = tonumber(value) :: number
		if NAMES[key] then
			o[NAMES[key]] = n
		elseif SPARK[key] then
			o.spark = o.spark or { 0, 0, 0 }
			o.spark[SPARK[key]] = n
		else
			extra[key] = n
		end
	end
	if o.open and own.stands then
		for _, name in own.stands do
			o[name] = b:mid(o.open)
		end
	end
	if own.act and next(extra) then
		own.act(o, extra.a or 0, extra.b or 0, extra.c or 0, o.open or 1)
	end
	return { told[1], o, e = told[3] }
end

local SHAPE: { [string]: any } = {
	idle = { length = 6, loop = true },
	rest = { length = 4.5, loop = true },
	appear = { length = 1.35, fade = 0 },
	basic = { length = 0.42, hit = 0.26, fade = 0.03 },
	skill1 = { length = 1, hit = 0.42, fade = 0.05 },
	skill2 = { length = 1.4, hit = 0.45, fade = 0.06 },
	burst = { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5 },
	open = { length = 2.5, hold = true, fade = 0.1 },
	close = { length = 0.7, hold = true, fade = 0.05 },
}
-- set: { idle = { waves =, flutter =, cues =, turns = (see Ink.turning), page = its sound, moment, moment, ... }, ... }
function Dark.films(b: Binding.Book, own: Own, set: { [string]: any })
	for name, told in set do
		local def = table.clone(SHAPE[name])
		local list = {}
		for i, m in ipairs(told) do
			list[i] = moment(b, own, m :: any)
		end
		local waves = {}
		for _, more in { told.waves or {}, own.alive or {} } do
			for _, w in more do
				table.insert(waves, w)
			end
		end
		def.waves = if told.flutter then b:flutter(told.flutter, 1.5, waves) else waves
		def.cues = told.cues
		if told.turns then
			b:film(name, def, Ink.turning(b, def.length, list, told.turns, told.page))
		else
			b:film(name, def, list)
		end
	end
end

return Dark
