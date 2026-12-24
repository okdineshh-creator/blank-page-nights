--!strict
-- Living pages: pages that turn by themselves, and drawings that move on the two pages the reader sees.
-- The player looks at the pages all the time, small and from behind: strokes are fat, shapes are plain, something always moves.
-- A drawing is made anew every frame. Its pen counts from the middle of a page: x to the reader's right, y up.
-- 1 is half the width of a page, so a drawing has room from -1 to 1 across and about -1.4 to 1.4 up and down.
local Letters = require(script.Parent.Parent.Parent.Areas.Letters)
local Binding = require(script.Parent.Binding)
type Book = Binding.Book

local Ink = {}
local FLAT = "smooth"

-- ───────────────────────── a pen for one page ─────────────────────────
export type Pages = { CFrame } -- the pieces of a page from the gutter out
local Pen = {}
Pen.__index = Pen
export type Pen = typeof(setmetatable(
	{} :: {
		d: any,
		side: number, -- 1 the page on the reader's left, -1 the one on the right
		bones: Pages,
		long: { number },
		mid: number, -- from the gutter to the middle of the drawing
		unit: number, -- studs for 1
		low: boolean,
		hot: number, -- 0 quiet, 1 the book is casting
		alpha: number,
	},
	Pen
))

-- a place on the page and where the page looks there
function Pen.at(self: Pen, x: number, y: number, lift: number?): (Vector3, Vector3, CFrame)
	local out = self.mid - self.side * x * self.unit
	local i, from = 1, 0
	while i < #self.bones and out > from + self.long[i] do
		from += self.long[i]
		i += 1
	end
	local cf = self.bones[i]
	return cf * Vector3.new(out - from, y * self.unit, -self.side * (0.03 + (lift or 0))), cf.LookVector * self.side, cf
end

-- a stroke of the pen. Where the paper bends the stroke is parted, so it never sinks in
function Pen.line(self: Pen, x0: number, y0: number, x1: number, y1: number, width: number, color: Color3, alpha: number?, lift: number?, mat: string?)
	local fold = 0
	for i = 1, #self.bones - 1 do
		fold += self.long[i]
		local f = ((self.mid - fold) / (self.side * self.unit) - x0) / (x1 - x0)
		if f > 0.04 and f < 0.96 then
			local x, y = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
			self:line(x0, y0, x, y, width, color, alpha, lift, mat)
			self:line(x, y, x1, y1, width, color, alpha, lift, mat)
			return
		end
	end
	local p0 = self:at(x0, y0, lift)
	local p1 = self:at(x1, y1, lift)
	local _, look = self:at((x0 + x1) / 2, (y0 + y1) / 2, lift)
	local gap = p1 - p0
	if gap.Magnitude < 0.01 then
		return
	end
	local x = gap.Unit
	local y = look:Cross(x).Unit
	local w = width * self.unit
	self.d:box(CFrame.fromMatrix((p0 + p1) / 2, x, y, x:Cross(y)), Vector3.new(gap.Magnitude + w * 0.6, w, 0.02), color, (alpha or 1) * self.alpha, mat or FLAT)
end

-- a line through many points, drawn as far as share k. Gives the place of its end
function Pen.trace(self: Pen, points: { { number } }, width: number, color: Color3, k: number?, alpha: number?, lift: number?, mat: string?): (number, number)
	local n = #points - 1
	local upto = math.clamp(k or 1, 0, 1) * n
	local ex, ey = points[1][1], points[1][2]
	for i = 1, n do
		local f = math.min(upto - (i - 1), 1)
		if f <= 0 then
			break
		end
		local a, b = points[i], points[i + 1]
		ex, ey = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f
		self:line(a[1], a[2], ex, ey, width, color, alpha, lift, mat)
	end
	return ex, ey
end

-- only the stretch of a line between two shares: things that run along a path, and the trail behind them
function Pen.part(self: Pen, points: { { number } }, k0: number, k1: number, width: number, color: Color3, alpha: number?, lift: number?, mat: string?): (number, number)
	local n = #points - 1
	local from, upto = math.clamp(k0, 0, 1) * n, math.clamp(k1, 0, 1) * n
	local ex, ey = points[1][1], points[1][2]
	for i = 1, n do
		local f0, f1 = math.max(from - (i - 1), 0), math.min(upto - (i - 1), 1)
		local a, b = points[i], points[i + 1]
		if f1 > 0 then
			ex, ey = a[1] + (b[1] - a[1]) * f1, a[2] + (b[2] - a[2]) * f1
			if f1 - f0 > 0.02 then
				self:line(a[1] + (b[1] - a[1]) * f0, a[2] + (b[2] - a[2]) * f0, ex, ey, width, color, alpha, lift, mat)
			end
		end
	end
	return ex, ey
end

-- part of a circle, degrees counted from the reader's right and turning left
function Pen.arc(self: Pen, x: number, y: number, r: number, from: number, to: number, n: number, width: number, color: Color3, k: number?, alpha: number?, lift: number?, mat: string?): (number, number)
	local points = {}
	for i = 0, n do
		local a = math.rad(from + (to - from) * i / n)
		points[i + 1] = { x + math.cos(a) * r, y + math.sin(a) * r }
	end
	return self:trace(points, width, color, k, alpha, lift, mat)
end

local function turned(self: Pen, x: number, y: number, degrees: number?, lift: number?): CFrame
	local p, look, cf = self:at(x, y, lift)
	local right, up = cf.RightVector * -self.side, cf.UpVector
	local a = math.rad(degrees or 0)
	local ex = right * math.cos(a) + up * math.sin(a)
	return CFrame.fromMatrix(p, ex, look:Cross(ex), look)
end
-- a blot, w wide and h high before it is turned
function Pen.oval(self: Pen, x: number, y: number, w: number, h: number, degrees: number?, color: Color3, alpha: number?, lift: number?, mat: string?)
	if w > 0.02 and h > 0.02 then
		self.d:ball(turned(self, x, y, degrees, lift), Vector3.new(w * self.unit, h * self.unit, 0.045), color, (alpha or 1) * self.alpha, mat or FLAT)
	end
end
function Pen.box(self: Pen, x: number, y: number, w: number, h: number, degrees: number?, color: Color3, alpha: number?, lift: number?, mat: string?)
	if w > 0.02 and h > 0.02 then
		self.d:box(turned(self, x, y, degrees, lift), Vector3.new(w * self.unit, h * self.unit, 0.02), color, (alpha or 1) * self.alpha, mat or FLAT)
	end
end
-- a leaf or petal that grows from a point
function Pen.petal(self: Pen, x: number, y: number, long: number, wide: number, degrees: number, color: Color3, alpha: number?, lift: number?, mat: string?)
	local a = math.rad(degrees)
	self:oval(x + math.cos(a) * long / 2, y + math.sin(a) * long / 2, long, wide, degrees, color, alpha, lift, mat)
end
-- a small flame drawn in three colours, standing on x, y
function Pen.flame(self: Pen, x: number, y: number, tall: number, t: number, a: Color3, b: Color3, c: Color3)
	local lean = math.sin(t * 7 + x * 3) * 0.1 * tall
	local beat = 1 + 0.12 * math.sin(t * 13 + x)
	self:oval(x, y + tall * 0.34, tall * 0.62, tall * 0.7, 0, a)
	self:oval(x + lean * 0.5, y + tall * 0.58 * beat, tall * 0.34, tall * 0.86 * beat, -lean * 40 / tall, a)
	self:oval(x, y + tall * 0.27, tall * 0.4, tall * 0.48, 0, b, 1, 0.016)
	self:oval(x + lean * 0.3, y + tall * 0.42, tall * 0.2, tall * 0.5 * beat, -lean * 30 / tall, b, 1, 0.016)
	self:oval(x, y + tall * 0.2, tall * 0.2, tall * 0.26, 0, c, 1, 0.032, "neon")
end

-- a row of handwriting that writes itself: dashes with gaps, different for every seed
function Pen.words(self: Pen, y: number, k: number, seed: number, color: Color3, from: number?, upto: number?)
	local x, i = from or -0.92, 0
	local last = upto or 0.92
	while x < last - 0.06 do
		i += 1
		local long = 0.3 + 0.42 * ((math.sin(seed * 12.9 + i * 78.2) * 43758.5) % 1)
		local to = math.min(x + long, last, -0.92 + 1.84 * k)
		if to - x < 0.05 then
			break
		end
		self:line(x, y, to, y, 0.1, color)
		x += long + 0.16
	end
end

-- one letter of the ink script (Areas/Letters), written mark after mark while k goes from 0 to 1
function Pen.letter(self: Pen, which: number, x: number, y: number, tall: number, color: Color3, k: number?, alpha: number?, lift: number?, mat: string?)
	local marks = Letters[(which - 1) % #Letters + 1]
	local s = tall / 1.6
	for i, m in marks do
		local go = math.clamp((k or 1) * #marks - i + 1, 0, 1)
		local mx, my, a, b = x + m[2] * s, y + m[3] * s, m[4] * s, (m[5] or m[4]) * s
		if m[1] == "drop" then
			self:oval(mx, my, a * go, a * go, 0, color, alpha, lift, mat)
		elseif m[1] == "leaf" then
			self:box(mx, my, a * 0.71 * go, a * 0.71 * go, 45, color, alpha, lift, mat)
		elseif a > b then
			self:box(mx - a * (1 - go) / 2, my, a * go, b, 0, color, alpha, lift, mat)
		else
			self:box(mx, my + b * (1 - go) / 2, a, b * go, 0, color, alpha, lift, mat)
		end
	end
end
-- the same letter in the air, flat in cf
function Ink.letter(d: any, cf: CFrame, which: number, tall: number, color: Color3, alpha: number, mat: string?)
	local s = tall / 1.6
	for _, m in Letters[(which - 1) % #Letters + 1] do
		local at = cf * CFrame.new(m[2] * s, m[3] * s, 0)
		if m[1] == "drop" then
			d:ball(at, Vector3.new(m[4] * s, m[4] * s, 0.06), color, alpha, mat)
		elseif m[1] == "leaf" then
			d:box(at * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(m[4] * 0.71 * s, m[4] * 0.71 * s, 0.05), color, alpha, mat)
		else
			d:box(at, Vector3.new(m[4] * s, m[5] * s, 0.05), color, alpha, mat)
		end
	end
end

-- ───────────────────────── pages of the usual book ─────────────────────────
local function make(d: any, bones: Pages, long: { number }, side: number, mid: number, unit: number): Pen
	return setmetatable({ d = d, side = side, bones = bones, long = long, mid = mid, unit = unit, low = d.low, hot = 0, alpha = 1 }, Pen)
end
-- one side of a loose page. side 1: as it is read lying on the left, -1: as it is read lying on the right
function Ink.pen(b: Book, d: any, c: any, name: string, side: number): Pen
	local long = b.long
	local rest = long[2] + long[3]
	return make(d, { c.bone(name), c.bone(name .. "b"), c.bone(name .. "c") }, long, side, long[1] + rest * 0.53, rest * 0.45)
end
-- the bound pages under the loose ones
function Ink.block(b: Book, d: any, c: any, side: number): Pen
	local cover, curve, long = c.bone(b:cover(side)), b.curve, b.long
	local bones: Pages = {}
	for i = 1, 3 do
		local p, q = curve[i], curve[i + 1]
		local slope = math.atan2(q.v - p.v, q.u - p.u)
		bones[i] = cover * CFrame.new(side * p.u, b.py, -p.v) * CFrame.Angles(0, side * slope + (if side == 1 then 0 else math.pi), 0)
	end
	local rest = long[2] + long[3]
	return make(d, bones, long, side, long[1] + rest * 0.53, rest * 0.45)
end
-- a pen for a flat page. cf: its gutter, x along the page away from it
function Ink.flat(d: any, cf: CFrame, side: number, mid: number, unit: number): Pen
	return make(d, { cf }, { 9 }, side, mid, unit)
end

-- a soft light lying on both pages, so they shine by day as well
function Ink.shine(b: Book, d: any, c: any, color: Color3, alpha: number)
	if alpha < 0.02 then
		return
	end
	local tall = b.size.ph * 0.94
	for _, side in { 1, -1 } do
		local name = if side == 1 then "Leaf2" else "Leaf3"
		for i, piece in { "b", "c" } do
			local long = b.long[i + 1]
			d:box(c.bone(name .. piece) * CFrame.new(long / 2, 0, -side * 0.02), Vector3.new(long, tall, 0.012), color, alpha)
		end
	end
end

-- ───────────────────────── showing it ─────────────────────────
-- left and right are the two pages, k is how much of the drawing is there (0 to 1), t runs on
export type Drawing = (left: Pen, right: Pen, k: number, t: number) -> ()
export type Show = {
	hot: number?, -- how hard the book is casting: the pages shine
	words: Color3?, -- colour of the handwriting above and below the drawings
	shine: Color3?, -- light on the pages
	frame: Color3?, -- a fine line round each page, seen from close by
	pen: ((name: string, side: number) -> Pen)?, -- for a book with pages of its own
	-- what the book earns, seen from the page side. rank 0 to 4 is level 1, 5, 10, 15, 20
	rank: number?,
	-- from level 5: an ornament in the outer corners of both pages. out, up: which way that corner points
	corner: ((page: Pen, x: number, y: number, out: number, up: number, rank: number) -> ())?,
	-- from level 10: small things that rise off the pages. at looks to the reader, w is their size
	sign: ((d: any, at: CFrame, w: number, alpha: number, i: number, t: number) -> ())?,
}
-- Can the one who looks see what is on the pages? Not from behind the covers, and not from far away.
-- c.eye is where he stands. Nobody said: yes, he can.
function Ink.seen(book: CFrame, d: any, c: any): boolean
	local eye: CFrame? = c.eye
	if not eye then
		return true
	end
	local from = book:PointToObjectSpace(eye.Position)
	return from.Z < 0.5 and from.Magnitude < (if d.low then 34 else 70)
end

-- Draws what the open pages show. The bone Ink says which drawing (y), how far the next one has come (z)
-- and how many pages are turning over on the way to it (x, 0 for one). See turning.
function Ink.show(b: Book, d: any, t: number, c: any, drawings: { Drawing }, o: Show?)
	local book = c.bone("Book")
	if Binding.ajar(c) < 0.6 or not Ink.seen(book, d, c) then
		return
	end
	local opts: Show = o or {}
	local hot = math.clamp(opts.hot or 0, 0, 1)
	if opts.shine then
		Ink.shine(b, d, c, opts.shine, (0.11 + 0.03 * math.sin(t * 2.3) + 0.17 * hot) * c.power)
	end
	local pen = opts.pen or function(name: string, side: number): Pen
		return Ink.pen(b, d, c, name, side)
	end
	-- 1 the page lies on the right, -1 it lies on the left
	local function place(i: number): number
		return -book:VectorToObjectSpace(c.bone("Leaf" .. i .. "c").RightVector).X
	end
	local rank = opts.rank or 0
	local corner, sign = opts.corner, opts.sign
	local function show(n: number, left: Pen, right: Pen, k: number)
		left.hot, right.hot = hot, hot
		drawings[n % #drawings + 1](left, right, k, t)
		if d.low then
			return
		end
		local dressed = corner ~= nil and rank >= 1
		for i, page in { left, right } do
			if page.alpha < 0.02 then
				continue
			end
			local frame = opts.frame
			if frame then
				local high = b.size.ph * 0.47 / page.unit - 0.04
				for _, way in { 1, -1 } do
					page:line(-0.97, way * high, 0.97, way * high, 0.045, frame, k)
					page:line(way * 0.97, -high, way * 0.97, high, 0.045, frame, k)
				end
			end
			local words = opts.words
			if words and hot < 0.7 then
				-- the corners take the outer end of the row
				local from, upto = if dressed and i == 1 then -0.34 else -0.92, if dressed and i == 2 then 0.34 else 0.92
				page:words(1.3, k * 2, n % #drawings * 5 + i, words, from, upto)
				if not dressed then
					page:words(-1.32, k * 2 - 1, n % #drawings * 5 + i + 2, words)
				end
			end
			if corner and dressed then
				local out, high = if i == 1 then -1 else 1, b.size.ph * 0.47 / page.unit - 0.14
				corner(page, out * 0.92, high, out, 1, rank)
				corner(page, out * 0.92, -high, out, -1, rank)
			end
		end
	end
	if sign and rank >= 2 and not d.low then
		local across, up, near = -book.RightVector, book.UpVector, book.LookVector
		local many = if rank >= 4 then 5 else 4
		for i = 1, many do
			local x = (t * (0.26 + 0.3 * hot) + i / many) % 1
			local side = if i % 2 == 0 then 1 else -1
			local from = book.Position + across * side * (0.35 + 1.0 * ((i * 0.618) % 1)) * b.size.pw * 0.8 + up * b.size.ph * (0.62 * ((i * 0.382) % 1) - 0.3)
			local p = from + near * (0.5 + 0.35 * x) + up * (1.5 * x * x + 0.3 * x) + across * math.sin(t * 2 + i * 2) * 0.12 * x
			sign(d, CFrame.fromMatrix(p, across, up, near), 0.34 + 0.14 * ((i * 0.77) % 1), math.sin(x * math.pi) ^ 0.7 * c.power, i, t)
		end
	end
	local state = book:PointToObjectSpace(c.bone("Ink").Position)
	local n, coming = math.floor(state.Y + 0.5), state.Z
	local over = place(3)
	local left, right = pen("Leaf2", 1), pen("Leaf3", -1)
	if coming < 0.01 then
		right.alpha = if over > -0.1 then 1 else 0
		show(n, left, right, 1)
		return
	end
	-- a page is turning: it carries the old drawing on its face and the new one on its back
	local last = 3 + math.floor(state.X + 0.5)
	left.alpha, right.alpha = math.clamp((over + 0.9) * 4, 0, 1), if over > -0.1 then 1 else 0
	show(n, left, right, 1)
	local back = pen("Leaf" .. last, 1)
	back.alpha = if place(last) < 0.1 then 1 else 0
	show(n + 1, back, if last < #b.rests and place(last + 1) > 0.75 then pen("Leaf" .. last + 1, -1) else Ink.block(b, d, c, -1), math.min(coming, 1))
end

-- ───────────────────────── pages that turn ─────────────────────────
-- Adds turning pages to the moments of a loop. plan: { { when, how many, seconds for one }, ... }
-- When a page has landed it hops back unseen: the page it lies on shows the same drawing by then.
-- Also gives the rustle of every page, which Binding.film takes as its last word.
function Ink.turning(b: Book, length: number, moments: { any }, plan: { { number } }, sound: string?): ({ any }, { any })
	local out: { any }, cues: { any } = table.clone(moments), {}
	local function add(when: number, pose: any, e: string?)
		table.insert(out, { math.min(when, length - 0.02), pose, e = e } :: any)
	end
	for n, turn in plan do
		local when, many, long = turn[1], turn[2] or 1, turn[3] or 0.75
		local landed = when + long + 0.16 * (many - 1)
		for j = 1, many do
			local i = 2 + j -- 3 lies on top, 4 below it
			local from, rest = when + 0.16 * (j - 1), b.rests[i]
			table.insert(cues, { from + long * 0.3, sound or "page" })
			add(from, b:leafAt(i, rest), "smooth")
			add(from + long * 0.2, b:leafAt(i, rest * 0.86, 16), "smooth") -- the outer edge lifts first
			add(from + long * 0.55, b:leafAt(i, 0.02, -24), "in")
			add(from + long, b:leafAt(i, 0.88 + 0.02 * j, 0), "out")
			add(landed + 0.01, b:leafAt(i, rest, 0, true))
		end
		add(when + long * 0.15, { Ink = { 0, 0, 0, x = many - 1, y = n - 1, z = 0 } }, "hold")
		add(landed, { Ink = { 0, 0, 0, x = many - 1, y = n - 1, z = 1 } }, "lin")
		add(landed + 0.01, { Ink = { 0, 0, 0, x = 0, y = n % #plan, z = 0, e = "hold" } })
	end
	table.sort(out, function(x: any, y: any): boolean
		return x[1] < y[1]
	end)
	return out, cues
end

return Ink
