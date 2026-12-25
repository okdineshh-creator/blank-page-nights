--!strict
-- Bookbinding: the skeleton, curved pages, turning leaves and flat cover shapes that every grimoire is made from.
-- Only the craft lives here. Outline, colours, habits and moves belong to each book's own file.
--
-- An open book looks toward -z: front cover on +x, back cover on -x, spine in the middle.
-- Cover pens measure x from the spine outward and y up, z out of the cover (0 is the inner face), the same on both sides.
local Kit = require(script.Parent.Parent.Parent.Parent.Kit)

type Opts = { [string]: any }
type P2 = { number }
export type Size = {
	w: number, -- cover width, spine to outer edge
	thick: number, -- space between the covers when shut
	pw: number, -- page width
	ph: number, -- page height
	py: number?, -- middle of the page, up from the middle of the spine
	lean: number?, -- how far each cover leans toward the reader while open
	leaves: { number }?, -- where loose pages rest: 1 on the left page, 0 straight up, -1 on the right page
	detail: { number }?, -- detail of each loose page
	moment: number?, -- the second at which its pages look best: a card shows that picture
	page: string?, -- palette names, default page and pageEdge
	edge: string?,
	plain: boolean?, -- true: the book draws its own pages
	flat: boolean?, -- true: loose pages are one flat piece and do not bend
}
export type Moment = { [any]: any } -- { time, { open =, yaw =, y =, leaves =, spark =, AnyBone = {..} }, e = "out" }

local function rad(x: number): number
	return math.rad(x)
end
local function with(o: Opts?, rot: { number }): any
	local t: Opts = if o then table.clone(o) else {}
	t.rot = rot
	return t
end

-- ───────────────────────── pens: flat shapes on a cover, spine or page ─────────────────────────
local Pen = {}
Pen.__index = Pen
export type Pen = typeof(setmetatable({} :: { s: Kit.Builder, bone: string, side: number }, Pen))

local function pen(s: Kit.Builder, bone: string, side: number): Pen
	return setmetatable({ s = s, bone = bone, side = side }, Pen)
end

-- round plate, d across and th thick
function Pen.disc(self: Pen, x: number, y: number, d: number, z: number, th: number, color: string, o: Opts?)
	self.s:cyl(self.bone, d, th, { x * self.side, y, z }, color, with(o, { 90, 0, 0 }))
end
-- half round button, h high
function Pen.dome(self: Pen, x: number, y: number, d: number, z: number, h: number, color: string, o: Opts?)
	self.s:ball(self.bone, { d, d, h * 2 }, { x * self.side, y, z }, color, o :: any)
end
-- upright plate between two corners
function Pen.plate(self: Pen, x0: number, y0: number, x1: number, y1: number, z: number, th: number, color: string, o: Opts?)
	self.s:box(self.bone, { math.abs(x1 - x0), math.abs(y1 - y0), th }, { (x0 + x1) / 2 * self.side, (y0 + y1) / 2, z }, color, o :: any)
end
local function line(self: Pen, x0: number, y0: number, x1: number, y1: number): (number, { number }, number)
	local dx, dy = (x1 - x0) * self.side, y1 - y0
	return math.sqrt(dx * dx + dy * dy), { (x0 + x1) / 2 * self.side, (y0 + y1) / 2 }, math.deg(math.atan2(dy, dx))
end
-- flat bar from one point to another
function Pen.bar(self: Pen, x0: number, y0: number, x1: number, y1: number, width: number, z: number, th: number, color: string, o: Opts?)
	local len, mid, a = line(self, x0, y0, x1, y1)
	self.s:box(self.bone, { len, width, th }, { mid[1], mid[2], z }, color, with(o, { 0, 0, a }))
end
-- round bar from one point to another
function Pen.rod(self: Pen, x0: number, y0: number, x1: number, y1: number, d: number, z: number, color: string, o: Opts?)
	local len, mid, a = line(self, x0, y0, x1, y1)
	self.s:cyl(self.bone, d, len, { mid[1], mid[2], z }, color, with(o, { 0, 0, a - 90 }))
end
-- petal, feather or drop from one point to another
function Pen.oval(self: Pen, x0: number, y0: number, x1: number, y1: number, width: number, z: number, depth: number, color: string, o: Opts?)
	local len, mid, a = line(self, x0, y0, x1, y1)
	self.s:ball(self.bone, { len, width, depth }, { mid[1], mid[2], z }, color, with(o, { 0, 0, a }))
end
-- flame, thorn or claw: a full foot and a narrow tip that bends by `bend`
function Pen.tongue(self: Pen, x0: number, y0: number, x1: number, y1: number, width: number, z: number, depth: number, color: string, o: Opts?, bend: number?)
	local dx, dy, k = x1 - x0, y1 - y0, bend or 0.12
	local mx, my = x0 + dx * 0.36 - dy * k, y0 + dy * 0.36 + dx * k
	self:oval(x0 - (mx - x0) * 0.35, y0 - (my - y0) * 0.35, x0 + dx * 0.72 - dy * k * 0.8, y0 + dy * 0.72 + dx * k * 0.8, width, z, depth, color, o)
	self:oval(mx, my, x1, y1, width * 0.56, z, depth * 0.8, color, o)
end

-- smooth bent bar through { x, y, z, thickness } points, made of n ovals: roots, gusts, vines, staves
function Pen.vine(self: Pen, points: { { number } }, n: number, color: any, o: Opts?)
	local out = {}
	for i, p in points do
		out[i] = { p[1] * self.side, p[2], p[3], p[4] }
	end
	self.s:curve(self.bone, out, n, color, o :: any)
end

-- one right-angled piece: corner at f, legs to p and r
local function half(self: Pen, fx: number, fy: number, px: number, py: number, rx: number, ry: number, z: number, th: number, color: string, o: Opts?)
	local ux, uy, vx, vy = px - fx, py - fy, rx - fx, ry - fy
	local a, b = math.sqrt(ux * ux + uy * uy), math.sqrt(vx * vx + vy * vy)
	if a < 0.012 or b < 0.012 then
		return
	end
	local u, v = Vector3.new(ux / a, uy / a, 0), Vector3.new(vx / b, vy / b, 0)
	self.s:wedge(self.bone, { th, b, a }, nil, color, o :: any)
	local mid = Vector3.new(fx, fy, z) + u * (a / 2) + v * (b / 2)
	self.s.shapes[#self.s.shapes].offset = CFrame.fromMatrix(mid, u:Cross(v), v, -u)
end
-- right-angled flat piece: its square corner, then the ends of both legs. One part
function Pen.corner(self: Pen, f: P2, p: P2, r: P2, z: number, th: number, color: string, o: Opts?)
	local k = self.side
	half(self, f[1] * k, f[2], p[1] * k, p[2], r[1] * k, r[2], z, th, color, o)
end
-- any flat triangle, from two ramps
function Pen.tri(self: Pen, a: P2, b: P2, c: P2, z: number, th: number, color: string, o: Opts?)
	local k = self.side
	local pts = { { a[1] * k, a[2] }, { b[1] * k, b[2] }, { c[1] * k, c[2] } }
	local best, top = 0, 3
	for i = 1, 3 do
		local p, q = pts[i], pts[i % 3 + 1]
		local d = (p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2
		if d > best then
			best, top = d, (i + 1) % 3 + 1
		end
	end
	local r, p, q = pts[top], pts[top % 3 + 1], pts[(top + 1) % 3 + 1]
	local dx, dy = q[1] - p[1], q[2] - p[2]
	local f = ((r[1] - p[1]) * dx + (r[2] - p[2]) * dy) / best
	local fx, fy = p[1] + dx * f, p[2] + dy * f
	half(self, fx, fy, p[1], p[2], r[1], r[2], z, th, color, o)
	half(self, fx, fy, q[1], q[2], r[1], r[2], z, th, color, o)
end
-- blade, icicle or crown point: a foot `d` wide at the first point, sharp at the second. Two parts, while a cone
-- costs seven in Roblox
function Pen.spike(self: Pen, x0: number, y0: number, x1: number, y1: number, d: number, z: number, color: string, o: Opts?, th: number?)
	local dx, dy = x1 - x0, y1 - y0
	local k = d / 2 / math.max(0.001, math.sqrt(dx * dx + dy * dy))
	self:tri({ x0 - dy * k, y0 + dx * k }, { x0 + dy * k, y0 - dx * k }, { x1, y1 }, z, th or d * 0.62, color, o)
end
-- half a blade, one part: small barbs and rays. The sign of `d` picks the side that is cut off
function Pen.shard(self: Pen, x0: number, y0: number, x1: number, y1: number, d: number, z: number, color: string, o: Opts?)
	local dx, dy = x1 - x0, y1 - y0
	local k = d / math.max(0.001, math.sqrt(dx * dx + dy * dy))
	self:corner({ x0, y0 }, { x1, y1 }, { x0 - dy * k, y0 + dx * k }, z, math.abs(d) * 0.8, color, o)
end
-- any flat shape without dents, corner by corner
function Pen.poly(self: Pen, points: { P2 }, z: number, th: number, color: string, o: Opts?)
	for i = 2, #points - 1 do
		self:tri(points[1], points[i], points[i + 1], z, th, color, o)
	end
end
-- curved strip made of n bars. Degrees: 0 points away from the spine, 90 up
function Pen.arc(self: Pen, x: number, y: number, r: number, from: number, to: number, n: number, width: number, z: number, th: number, color: string, o: Opts?)
	for i = 1, n do
		local a, b = rad(from + (to - from) * (i - 1) / n), rad(from + (to - from) * i / n)
		local grow = width * 0.22 / r
		if b < a then
			grow = -grow
		end
		a -= grow
		b += grow
		self:bar(x + math.cos(a) * r, y + math.sin(a) * r, x + math.cos(b) * r, y + math.sin(b) * r, width, z, th, color, o)
	end
end
-- runs fn(px, py, degrees, i) around a circle
function Pen.around(_self: Pen, x: number, y: number, r: number, from: number, to: number, n: number, fn: (number, number, number, number) -> ())
	for i = 1, n do
		local a = if n == 1 then from else from + (to - from) * (i - 1) / (n - 1)
		fn(x + math.cos(rad(a)) * r, y + math.sin(rad(a)) * r, a, i)
	end
end

-- ───────────────────────── the book ─────────────────────────
local Binding = {}
Binding.pen = pen
Binding.__index = Binding

type Page = { u: number, v: number }
export type Book = typeof(setmetatable(
	{} :: {
		s: Kit.Builder,
		size: Size,
		lean: number,
		py: number,
		curve: { Page }, -- top of the left page, from the gutter out: u along the cover, v up from it
		lie: { number }, -- angles of a loose page lying on the left page
		long: { number }, -- lengths of its three pieces
		rests: { number },
		F: Pen,
		B: Pen,
		S: Pen,
	},
	Binding
))

-- place t from -1 to 1 -> turn of the three pieces of a loose page
local function leafTurn(self: Book, t: number): (number, number, number)
	local k, side = math.abs(t), if t < 0 then -1 else 1
	local soft = k ^ 1.6 * side
	local droop = math.sin(math.min(k, 1) * math.pi) * side -- pages in the air bow outward
	return 90 - (90 - self.lie[1]) * t, self.lie[2] * soft - 9 * droop, self.lie[3] * soft - 17 * droop
end

function Binding.new(s: Kit.Builder, size: Size): Book
	local lean, py = size.lean or 18, size.py or 0
	local pw, half0 = size.pw, size.thick / 2
	local curve: { Page } = {
		{ u = 0.03, v = 0.1 },
		{ u = 0.17 * pw, v = half0 + 0.1 },
		{ u = 0.56 * pw, v = half0 + 0.12 },
		{ u = pw, v = half0 - 0.07 },
	}
	-- the same curve seen from the middle of the spine
	local a = rad(lean)
	local pts = { Vector2.new(0, 0.05) }
	for i = 2, 4 do
		local u, v = curve[i].u, curve[i].v + 0.03
		pts[i] = Vector2.new(half0 + u * math.cos(a) - v * math.sin(a), u * math.sin(a) + v * math.cos(a))
	end
	local lie, long = {}, {}
	local before = 0
	for i = 1, 3 do
		local gap = pts[i + 1] - pts[i]
		local angle = math.deg(math.atan2(gap.Y, gap.X))
		lie[i] = if i == 1 then angle else angle - before
		long[i] = gap.Magnitude
		before = angle
	end
	if size.flat then
		lie = { lean, 0, 0 }
	end
	local self = setmetatable({
		s = s, size = size, lean = lean, py = py, curve = curve, lie = lie, long = long,
		rests = size.leaves or { 0.985, 0.9, -0.9, -0.985 },
		F = pen(s, "CoverF", 1), B = pen(s, "CoverB", -1), S = pen(s, "Spine", 1),
	}, Binding)

	s:bone("Book", "Root", { 0, 0, 0 })
	s:bone("Spine", "Book", { 0, 0, 0 })
	s:bone("Spark", "Book", { 0, 0, 0 }) -- no shape: clips move it and the aura reads it, see drive()
	s:bone("Ink", "Book", { 0, 0, 0 }) -- the same for the drawings on the pages, see Shared/Ink
	s:bone("CoverF", "Book", { half0, 0, 0 }, { 0, lean, 0 })
	s:bone("CoverB", "Book", { -half0, 0, 0 }, { 0, -lean, 0 })
	for i, t in self.rests do
		local r1, r2, r3 = leafTurn(self, t)
		local name = "Leaf" .. i
		s:bone(name, "Book", { 0, py, if size.flat then -0.34 else -0.05 }, { 0, r1, 0 })
		s:bone(name .. "b", name, { long[1], 0, 0 }, { 0, r2, 0 })
		s:bone(name .. "c", name .. "b", { long[2], 0, 0 }, { 0, r3, 0 })
	end
	if not size.plain then
		self:pages()
	end
	s:socket("Mouth", "Spine", { 0, py, -size.thick / 2 - 0.35 })
	s:socket("Emblem", "CoverF", { size.w * 0.5, 0, 0.2 })
	s.info.floats = 3
	s.info.moment = size.moment
	self:slim(#s.shapes)
	return self
end

-- The boards stand out from the pages by a finger, not by a hand. Everything a book draws on its covers is made smaller by the
-- same share when the drawing is finished, so a stone still fits its ring. The pages (the first `pages` shapes) keep their size.
function Binding.slim(self: Book, pages: number)
	local s, size = self.s, self.size
	local k = math.clamp((size.pw + 0.13) / size.w, 0.86, 1)
	local old = (s :: any).finish
	s.finish = function(b: any)
		local on: { [number]: boolean } = {}
		for i, name in b.names do
			if name == "CoverF" or name == "CoverB" then
				on[i] = true
			elseif on[b.parent[i]] then
				on[i] = true
				local rest = b.rest[i]
				b.rest[i] = rest.Rotation + rest.Position * k
			end
		end
		for i, shape in b.shapes do
			if i > pages and on[shape.bone] then
				shape.size *= k
				shape.offset = shape.offset.Rotation + shape.offset.Position * k
			end
		end
		return old(b)
	end
end

-- both covers with the same drawing
function Binding.both(self: Book, fn: (pen: Pen, side: number) -> ())
	fn(self.F, 1)
	fn(self.B, -1)
end

function Binding.pages(self: Book)
	local s, size, curve, py = self.s, self.size, self.curve, self.py
	local page, edge = size.page or "page", size.edge or "pageEdge"
	for _, side in { 1, -1 } do
		local bone = if side == 1 then "CoverF" else "CoverB"
		s:box(bone, { size.pw * 0.97, size.ph * 0.98, size.thick / 2 }, { side * size.pw * 0.5, py, -size.thick / 4 }, edge)
		for i = 1, 3 do
			local a, b = curve[i], curve[i + 1]
			local du, dv = b.u - a.u, b.v - a.v
			local len, angle = math.sqrt(du * du + dv * dv), math.deg(math.atan2(dv, du))
			local th = if i == 1 then 0.1 else 0.14
			local mu, mv = (a.u + b.u) / 2 + dv / len * th / 2, (a.v + b.v) / 2 - du / len * th / 2
			s:box(bone, { len + 0.02, size.ph, th }, { side * mu, py, -mv }, page, { rot = { 0, side * angle, 0 } })
		end
		for i = 1, 2 do
			s:box(bone, { 0.02, size.ph * 0.985, 0.018 }, { side * size.pw * 0.986, py, -size.thick / 2 * i / 3 }, "pageLine", { d = 3, shadow = false, line = false })
		end
	end
	-- a line of metal runs round the paper, with a stud on each outer corner
	local colors = (s :: any).colors
	if colors and not colors.gilt then
		s:palette({ gilt = "D9A24A" })
	end
	local far, top, low = size.pw + 0.02, py + size.ph / 2, py - size.ph / 2
	for _, p in { self.F, self.B } do
		p:bar(0.12, top, far, top, 0.055, -0.05, 0.09, "gilt", { mat = "metal", shadow = false })
		p:bar(0.12, low, far, low, 0.055, -0.05, 0.09, "gilt", { mat = "metal", shadow = false })
		p:bar(far, low, far, top, 0.055, -0.05, 0.09, "gilt", { mat = "metal", shadow = false })
		p:dome(far, top, 0.17, -0.06, 0.08, "gilt", { mat = "metal", shadow = false, d = 2 })
		p:dome(far, low, 0.17, -0.06, 0.08, "gilt", { mat = "metal", shadow = false, d = 2 })
	end
	local detail = size.detail or { 1, 1, 2, 3 }
	for i in self.rests do
		self:sheet("Leaf" .. i, page, detail[i] or 3)
	end
end

-- the three bending pieces of one loose page
function Binding.sheet(self: Book, name: string, color: string, d: number, o: Opts?)
	local long, h = self.long, self.size.ph * 0.96
	local opts: Opts = if o then table.clone(o) else {}
	opts.d = d
	opts.shadow = false
	self.s:box(name, { long[1] + 0.02, h, 0.026 }, { long[1] / 2, 0, 0 }, color, opts :: any)
	self.s:box(name .. "b", { long[2] + 0.02, h, 0.026 }, { long[2] / 2, 0, 0 }, color, opts :: any)
	self.s:box(name .. "c", { long[3], h, 0.026 }, { long[3] / 2, 0, 0 }, color, opts :: any)
end

-- a place on the open page. side 1 left, -1 right; u 0 gutter to 1 edge. Gives the place and the page's own slope
function Binding.spot(self: Book, side: number, u: number, y: number, lift: number?): ({ number }, number)
	local curve = self.curve
	local x = u * self.size.pw
	local i = if x > curve[3].u then 3 elseif x > curve[2].u then 2 else 1
	local a, b = curve[i], curve[i + 1]
	local f = (x - a.u) / (b.u - a.u)
	local angle = math.atan2(b.v - a.v, b.u - a.u)
	local up = lift or 0.012
	return { side * (x - math.sin(angle) * up), self.py + y, -(a.v + (b.v - a.v) * f + math.cos(angle) * up) }, side * math.deg(angle)
end
function Binding.cover(_self: Book, side: number): string
	return if side == 1 then "CoverF" else "CoverB"
end
-- ink on the page: bar, dot and petal. y is measured from the middle of the page, up lifts one layer over another
function Binding.ink(self: Book, side: number, u0: number, y0: number, u1: number, y1: number, width: number, color: string, o: Opts?)
	local at, slope = self:spot(side, (u0 + u1) / 2, (y0 + y1) / 2, o and o.up)
	local dx, dy = (u1 - u0) * self.size.pw * side, y1 - y0
	local opts = with(o, { 0, slope, math.deg(math.atan2(dy, dx)) })
	opts.shadow, opts.line = false, false
	self.s:box(self:cover(side), { math.sqrt(dx * dx + dy * dy), width, 0.02 }, at, color, opts)
end
function Binding.dot(self: Book, side: number, u: number, y: number, d: number, color: string, o: Opts?)
	local at, slope = self:spot(side, u, y, o and o.up)
	local opts = with(o, { 90, slope, 0 })
	opts.shadow, opts.line = false, false
	self.s:cyl(self:cover(side), d, 0.024, at, color, opts)
end
function Binding.petal(self: Book, side: number, u0: number, y0: number, u1: number, y1: number, width: number, color: string, o: Opts?)
	local at, slope = self:spot(side, (u0 + u1) / 2, (y0 + y1) / 2, o and o.up)
	local dx, dy = (u1 - u0) * self.size.pw * side, y1 - y0
	local opts = with(o, { 0, slope, math.deg(math.atan2(dy, dx)) })
	opts.shadow, opts.line = false, false
	self.s:ball(self:cover(side), { math.sqrt(dx * dx + dy * dy), width, 0.045 }, at, color, opts)
end
-- rows of handwriting: { {side, y, from, to}, ... }
function Binding.script(self: Book, rows: { { number } }, color: string, o: Opts?)
	for _, r in rows do
		self:ink(r[1], r[3], r[2], r[4], r[2], 0.035, color, o)
	end
end

-- handwriting on a loose page, on the side the reader sees. Rows are { y, from, to }, 0 gutter to 1 edge
function Binding.write(self: Book, i: number, rows: { { number } }, color: string, o: Opts?)
	local l1, l2, l3 = self.long[1], self.long[2], self.long[3]
	local wide = l1 + l2 + l3
	local z = if self.rests[i] >= 0 then -0.022 else 0.022
	local opts: Opts = if o then table.clone(o) else {}
	opts.shadow, opts.line, opts.d = false, false, opts.d or 2
	for _, r in rows do
		local a, b = r[2] * wide, r[3] * wide
		for k, piece in { { "b", l1, l1 + l2 }, { "c", l1 + l2, wide } } do
			local from, to = math.max(a, piece[2] :: number), math.min(b, piece[3] :: number)
			if to - from > 0.04 then
				self.s:box("Leaf" .. i .. piece[1] :: string, { to - from + (if k == 1 then 0.01 else 0), opts.high or 0.035, 0.02 }, { (from + to) / 2 - (piece[2] :: number), r[1], z }, color, opts :: any)
			end
		end
	end
end

-- a pen for the outer half of a loose page, and the side of it that the reader sees
function Binding.leaf(self: Book, i: number): (Pen, number)
	return pen(self.s, "Leaf" .. i .. "c", 1), if self.rests[i] >= 0 then -0.02 else 0.02
end

-- a hanging bookmark. It always arrives last
function Binding.ribbon(self: Book, name: string, at: { number }, n: number, long: number, width: number, color: string, o: Opts?)
	local s = self.s
	local opts = (o or {}) :: any
	local names = s:chain(name, opts.bone or "Spine", n, at, { 0, -long, 0 })
	for i, bone in names do
		s:box(bone, { width, long + 0.03, 0.045 }, { 0, -long / 2, 0 }, color, { d = opts.d, shadow = false })
		if i == n then
			local p = pen(s, bone, 1)
			local w = width / 2
			p:tri({ -w, -long }, { 0, -long }, { -w, -long - width * 0.8 }, 0, 0.045, color, { d = opts.d or 2, shadow = false })
			p:tri({ w, -long }, { 0, -long }, { w, -long - width * 0.8 }, 0, 0.045, color, { d = opts.d or 2, shadow = false })
		end
	end
	s:sway(names, { stiff = opts.stiff or 46, damp = opts.damp or 6, lift = opts.lift or 55, wind = opts.wind or 5, hang = opts.hang or 0 })
	return names
end

-- ───────────────────────── moving it ─────────────────────────
-- One moment of the whole book as bone turns.
-- open: 0 shut, 1 as built, above 1 bent back. yaw pitch roll x y z: the whole book.
-- leaves: places of the loose pages, curl: how much they trail, jump: leaves that hop there unseen. spark: numbers for the aura.
-- Any other name is a bone.
function Binding.pose(self: Book, o: Opts): { [string]: any }
	local out: { [string]: any } = {}
	local open = o.open
	if open or o.yaw or o.pitch or o.roll or o.x or o.y or o.z then
		local shut = 1 - math.min(open or 1, 1)
		out.Book = { o.pitch or 0, (o.yaw or 0) + 90 * shut, o.roll or 0, x = (o.x or 0) + self.size.w / 2 * shut, y = o.y or 0, z = o.z or 0 }
	end
	if open then
		local turn = (90 - self.lean) * (1 - open)
		out.CoverF = { 0, turn, 0 }
		out.CoverB = { 0, -turn, 0 }
	end
	if o.leaves or (open and open < 1) then
		for i, rest in self.rests do
			local want = if o.leaves then o.leaves[i] or rest else rest * open
			local a1, a2, a3 = leafTurn(self, want)
			local b1, b2, b3 = leafTurn(self, rest)
			local curl = o.curl or 0
			local e = if o.jump and o.jump[i] then "hold" else nil
			out["Leaf" .. i] = { 0, a1 - b1, 0, e = e } :: any
			out["Leaf" .. i .. "b"] = { 0, a2 - b2 + curl, 0, e = e } :: any
			out["Leaf" .. i .. "c"] = { 0, a3 - b3 + curl * 1.3, 0, e = e } :: any
		end
	end
	if o.spark then
		out.Spark = { 0, 0, 0, x = o.spark[1] or 0, y = o.spark[2] or 0, z = o.spark[3] or 0 }
	end
	for name, value in o do
		if self.s.index[name] and type(value) == "table" then
			out[name] = value
		end
	end
	return out
end

-- one loose page on its own: place as in leaves, curl as in pose. For a moment of a film
function Binding.leafAt(self: Book, i: number, place: number, curl: number?, unseen: boolean?): Opts
	local a1, a2, a3 = leafTurn(self, place)
	local b1, b2, b3 = leafTurn(self, self.rests[i])
	local e, k = if unseen then "hold" else nil, curl or 0
	return {
		["Leaf" .. i] = { 0, a1 - b1, 0, e = e },
		["Leaf" .. i .. "b"] = { 0, a2 - b2 + k, 0, e = e },
		["Leaf" .. i .. "c"] = { 0, a3 - b3 + k * 1.3, 0, e = e },
	}
end

-- Things that stand on the spine (a tree, an umbrella) move to the middle of the shut book and keep facing the reader.
function Binding.mid(self: Book, open: number?, more: any?): any
	local shut = 1 - math.clamp(open or 1, 0, 1)
	local o: any = more or {}
	return { o[1] or 0, (o[2] or 0) - 90 * shut, o[3] or 0, x = o.x or 0, y = o.y or 0, z = (o.z or 0) - self.size.w / 2 * shut }
end

-- Things that fly around the book on their own (a quill). They hang on the bone Book; at is a place seen by the reader:
-- x left, y up, z away from the reader, from the middle of the book whether it is open or shut.
function Binding.free(self: Book, open: number?, at: { number }): any
	local shut = 1 - math.clamp(open or 1, 0, 1)
	local a = rad(-90 * shut)
	local x, z = at[1] - self.size.w / 2 * shut, at[3]
	return { 0, -90 * shut, 0, x = x * math.cos(a) + z * math.sin(a), y = at[2], z = -x * math.sin(a) + z * math.cos(a) }
end
-- a place on the open page, seen from the middle of the book. side 1 is the page on the reader's left
function Binding.onPage(self: Book, side: number, u: number, y: number, lift: number?): { number }
	local at = self:spot(side, u, y, lift)
	local v = CFrame.new(side * self.size.thick / 2, 0, 0) * CFrame.Angles(0, rad(side * self.lean), 0) * Vector3.new(at[1], at[2], at[3])
	return { v.X, v.Y, v.Z }
end

-- A clip told in moments. Name only what changes; what is left out of the first and last moment is as built.
-- Covers lead and loose pages follow by themselves.
-- cues: { { when, word } }, what is heard, for the book you hold yourself. The words are in Content/Sounds.
-- peak (big attacks): the moment in the list when the book bursts open. It is played at EARLY, while the camera of the big
-- attack is still at the book; what comes before hurries, what comes after takes its time.
local EARLY = 0.8
function Binding.film(self: Book, name: string, def: Opts, moments: { Moment }, cues: { any }?)
	local keys: { [string]: { any } } = {}
	local length: number, peak: number? = def.length, def.peak
	local function when(t: number): number
		if not peak then
			return t
		end
		return if t < peak then t * EARLY / peak else EARLY + (t - peak) * (length - EARLY) / (length - peak)
	end
	local first, last = self:pose(moments[1][2]), self:pose(moments[#moments][2])
	for _, m in moments do
		for bone in self:pose(m[2]) do
			if not keys[bone] then
				keys[bone] = {}
			end
		end
	end
	for i, m in moments do
		local pose = self:pose(m[2])
		for bone, list in keys do
			local k = pose[bone]
			if not k and ((i == 1 and not first[bone]) or (i == #moments and not last[bone])) then
				k = { 0, 0, 0 }
			end
			if k then
				local t = when(m[1])
				if not def.loop and i > 1 and i < #moments then
					local n = string.match(bone, "^Leaf(%d)")
					if n then
						t += 0.025 + 0.02 * tonumber(n) :: number + (if #bone > 5 then 0.02 else 0)
					end
				end
				local before = list[#list]
				if before and t <= before[1] then
					t = before[1] + 0.001
				end
				table.insert(list, { math.min(t, length), k[1] or 0, k[2] or 0, k[3] or 0, x = k.x or 0, y = k.y or 0, z = k.z or 0, e = k.e or m.e })
			end
		end
	end
	local clip = table.clone(def)
	clip.peak = nil
	clip.keys = keys
	clip.cues = table.clone(def.cues or {})
	for _, cue in cues or {} do
		table.insert(clip.cues, cue)
	end
	clip.waves = self:even(def.waves or {}, length, def.loop)
	self.s:clip(name, clip :: any)
end

-- makes every wave fit a loop a whole number of times, so it never jumps
function Binding.even(_self: Book, waves: { { any } }, length: number, loop: boolean?): { { any } }
	local out = {}
	for i, w in waves do
		local period = w[4]
		if loop then
			period = length / math.max(1, math.floor(length / period + 0.5))
		end
		out[i] = { w[1], w[2], w[3], period, w[5] or 0 }
	end
	return out
end

-- waves for loose pages moving in a light wind
function Binding.flutter(self: Book, amount: number, period: number, waves: { { any } }?): { { any } }
	local out = waves or {}
	amount *= 0.4 -- the pages lie close: a bigger wave would dip one into the next
	for i in self.rests do
		table.insert(out, { "Leaf" .. i, "ry", amount, period * (1 + 0.17 * i), i * 0.23 })
		table.insert(out, { "Leaf" .. i .. "b", "ry", amount * 1.1, period * (1 + 0.17 * i), i * 0.23 - 0.14 })
		table.insert(out, { "Leaf" .. i .. "c", "ry", amount * 1.5, period * (1 + 0.17 * i), i * 0.23 - 0.26 })
	end
	return out
end

-- What the clip says about the aura right now: the three spark numbers.
function Binding.drive(c: any): (number, number, number)
	local p = c.bone("Book"):PointToObjectSpace(c.bone("Spark").Position)
	local throw = p.Z
	if p.Y > 0.02 and math.abs(throw - math.round(throw)) > 0.02 then
		-- between two moments the number runs past all the others. Nobody has thrown those: 0.55 is nothing at all
		throw = 0.55
	end
	return p.X, p.Y, throw
end

-- 0 while the book is shut, 1 while it lies open
function Binding.ajar(c: any): number
	return math.clamp((c.bone("CoverF").LookVector:Dot(c.bone("CoverB").LookVector) + 1) / 1.7, 0, 1)
end

-- ───────────────────────── small pieces of aura ─────────────────────────
-- a living flame standing on `at`, tall studs high: a round foot, a leaning tip and a bright heart
function Binding.flame(d: any, at: Vector3, tall: number, t: number, seed: number, main: Color3, light: Color3, alpha: number?)
	local a = alpha or 1
	if tall < 0.05 or a < 0.05 then
		return
	end
	local w = math.min(tall * 0.44, 0.3 + tall * 0.2)
	local sway = math.sin(t * 6.1 + seed * 2.1) * 0.13 + math.sin(t * 11.3 + seed) * 0.06
	local beat = 1 + 0.1 * math.sin(t * 15 + seed * 5) + 0.06 * math.sin(t * 27 + seed)
	local cf = CFrame.new(at) * CFrame.Angles(0, seed, 0)
	d:ball(cf * CFrame.new(0, w * 0.5, 0), Vector3.new(w, w * 1.2, w), main, 0.6 * a)
	d:cone(cf * CFrame.new(0, w * 0.66, 0) * CFrame.Angles(sway * 0.5, 0, sway), w * 0.47, (tall - w * 0.66) * beat, main, 0.6 * a)
	d:ball(cf * CFrame.new(0, w * 0.42, 0), Vector3.new(w * 0.6, w * 0.8, w * 0.6), light, a)
	d:cone(cf * CFrame.new(0, w * 0.55, 0) * CFrame.Angles(sway * 0.4, 0, sway * 0.8), w * 0.27, tall * 0.46 * beat, light, a)
	if d.low then
		return
	end
	if tall > 0.95 then
		for i = 0, 1 do
			local x = (t * 1.3 + i * 0.5 + seed * 0.31) % 1
			local side = if i == 0 then 1 else -1
			d:cone(cf * CFrame.new(side * w * 0.3, w * 0.35 + x * tall * 0.25, 0) * CFrame.Angles(0, 0, side * -0.42), w * 0.26 * (1 - x * 0.5), tall * 0.5 * (1 - x * 0.6), main, 0.6 * a * (1 - x))
		end
	end
	local x = (t * 1.7 + seed * 0.37) % 1
	d:ball(cf * CFrame.new(math.sin(seed * 9 + t * 5) * w * 0.4, tall * (0.85 + x * 0.7), 0), Vector3.new(w * 0.24 * (1 - x), w * 0.5 * (1 - x), w * 0.24 * (1 - x)), main, (1 - x) * a)
end

-- the book's own light. It hangs well in front of the pages, or of the front cover while shut, so nothing bleaches
function Binding.glow(d: any, c: any, color: Color3, strong: number, power: number)
	local cover = c.bone("CoverF")
	local open = Binding.ajar(c)
	local at = (cover * CFrame.new(1, 0, 1.8)).Position:Lerp((c.bone("Spine") * CFrame.new(0, 0.1, -2.1)).Position, open)
	d:light(at, color, 8, (0.12 + math.min(strong, 3) * 0.06) * power)
end

-- a wheel of thin rays, standing upright behind something. r0 and r1: where they begin and end
function Binding.rays(d: any, at: CFrame, r0: number, r1: number, n: number, wide: number, color: Color3, alpha: number, turn: number)
	if alpha > 0.02 and not d.low then
		for i = 1, n do
			local far = r1 * (0.95 + 0.25 * math.sin(i * 12.9))
			d:ball(at * CFrame.Angles(0, 0, i / n * 2 * math.pi + turn) * CFrame.new(0, (r0 + far) / 2, 0), Vector3.new(wide, math.max(far - r0, 0.05), wide * 0.4), color, alpha)
		end
	end
end

-- a wave of magic leaving the open book. x runs 0 to 1
function Binding.wave(d: any, at: CFrame, x: number, reach: number, main: Color3, light: Color3)
	if x > 0.01 and x < 0.99 then
		local out = 1 - (1 - x) ^ 2
		local flat = at * CFrame.Angles(math.rad(90), 0, 0)
		d:ring(flat, 0.8 + out * reach, 0.32 * (1 - x), light, 1 - x)
		d:ring(flat, 0.5 + out * reach * 0.72, 0.18 * (1 - x), main, 1 - x)
	end
end

-- the seal that stands behind a book when it gives everything. k 0 to 1
function Binding.seal(d: any, at: CFrame, radius: number, t: number, k: number, main: Color3, light: Color3, sides: number)
	if k > 0.02 then
		local flat = at * CFrame.Angles(math.rad(90), 0, 0)
		d:glyph(flat, radius * (0.7 + 0.3 * k), main, math.min(1, k * 1.2) * 0.95, t, k, sides)
		d:ring(flat, radius * 1.09, 0.05, light, 0.8 * k)
	end
end

return Binding
