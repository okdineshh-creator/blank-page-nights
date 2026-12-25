--!strict
-- Builds a model sheet: bones, shapes, colours, animation clips and aura for one creature or book.
-- A look file returns function(s) ... end and calls the functions below on s. docs/LOOKS.md has the guide.
--
-- Space: studs, feet at y = 0, facing -z, right side is +x. Turns are in degrees.
-- Shapes hang on bones; `at` and `rot` are measured from the bone.

local Cloth = require(script.Parent.Cloth)
local Ease = require(script.Parent.Ease)

export type V = { number }
export type Opts = {
	rot: V?,
	mat: string?, -- smooth metal foil rust cloth leather wood stone marble brick sand ice glass neon field
	a: number?, -- 1 solid, 0 gone
	d: number?, -- detail: 1 always, 2 medium phones and up, 3 full only. Default 1
	face: string?, -- shown only with these faces: "open|angry". Faces: open blink angry hurt happy
	on: string?, -- "drained" or "full": only wiped or only coloured. "small" or "big": only at your side or only in the ultimate
	shadow: boolean?,
	line: boolean?, -- false = not part of the outline
	roll: number?, -- only for patch: turns it on the surface
	long: number?, -- only for curve: how far the pieces overlap. 2.5 shows soft rings, 4 is smooth
}
export type Shape = {
	kind: string, -- box ball cyl wedge corner cone
	bone: number,
	size: Vector3,
	offset: CFrame,
	color: string, -- palette name or six letter hex
	mat: string,
	a: number,
	d: number,
	face: { [string]: boolean }?,
	on: string?,
	shadow: boolean,
	line: boolean,
}
export type Key = { [any]: any } -- { time, rx, ry, rz, x =, y =, z =, e = "out" }
export type Clip = {
	name: string,
	length: number,
	loop: boolean,
	hold: boolean,
	hit: number?, -- when the strike lands. The game stretches the clip so this matches the real hit
	fade: number,
	keys: { [number]: { Key } }, -- by bone
	waves: { { bone: number, channel: number, amp: number, period: number, phase: number } },
	faces: { { any } },
	cues: { { any } },
	touched: { [number]: boolean }, -- bones this clip moves
}
export type Sway = { bones: { number }, stiff: number, damp: number, lift: number, wind: number, hang: number }
export type Aura = (d: any, t: number, c: any) -> ()
-- Moves bones from other bones, every frame: function(pose, turn, dt). turn(bone, rx, ry, rz) adds degrees to a bone.
export type Drive = (pose: any, turn: (bone: string, rx: number, ry: number, rz: number) -> (), dt: number) -> ()
export type Sheet = {
	id: string,
	names: { string },
	index: { [string]: number },
	parent: { number },
	rest: { CFrame },
	shapes: { Shape },
	colors: { [string]: Color3 },
	blank: { [string]: Color3 },
	clips: { [string]: Clip },
	sockets: { [string]: { bone: number, offset: CFrame } },
	sways: { Sway },
	auras: { Aura },
	trails: { { bone: number, a: Vector3, b: Vector3, color: string } }, -- blades, claws and tails that leave a slash behind
	twin: { number }, -- the same bone on the other side, for mirrored moves
	cloths: { Cloth.Def },
	laid: { [number]: boolean }, -- bones that a cloth moves
	drives: { Drive },
	height: number,
	radius: number,
	info: { [string]: any },
}

local CHANNEL = { rx = 1, ry = 2, rz = 3, x = 4, y = 5, z = 6 }
local MATS = { smooth = true, metal = true, foil = true, rust = true, cloth = true, leather = true, wood = true, stone = true, marble = true, brick = true, sand = true, ice = true, glass = true, neon = true, field = true }
-- the same with other grain, for serious creatures: s:grain({ skin = "basalt" }) gives it to every shape of that colour
for _, name in { "basalt", "rock", "slate", "lava", "limestone", "steel", "hide", "weave", "bark", "glacier", "granite", "snow", "mud", "concrete" } do
	(MATS :: any)[name] = true
end

local Sheet = {}
Sheet.__index = Sheet

export type Builder = typeof(setmetatable({} :: Sheet, Sheet))

local function turn(r: V?): CFrame
	if not r then
		return CFrame.new()
	end
	return CFrame.fromEulerAnglesYXZ(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

function Sheet.new(id: string): Builder
	local self = setmetatable({
		id = id,
		names = { "Root" },
		index = { Root = 1 },
		parent = { 0 },
		rest = { CFrame.new() },
		shapes = {},
		colors = {},
		blank = {},
		clips = {},
		sockets = {},
		sways = {},
		auras = {},
		trails = {},
		twin = {},
		cloths = {},
		laid = {},
		drives = {},
		height = 0,
		radius = 0,
		info = {},
	} :: Sheet, Sheet)
	return self
end

-- s:palette({ cloth = "5A3E8E", trim = "E2B04A" })
function Sheet.palette(self: Builder, colors: { [string]: string })
	for name, hex in colors do
		self.colors[name] = Color3.fromHex(hex)
	end
end

-- The material a colour is made of when a shape names none: s:grain({ skin = "basalt", horn = "slate" })
function Sheet.grain(self: Builder, grains: { [string]: string })
	self.info.grain = grains
end

-- Colours while drained. Anything left out is worked out from its own brightness.
function Sheet.drained(self: Builder, colors: { [string]: string })
	for name, hex in colors do
		self.blank[name] = Color3.fromHex(hex)
	end
end

function Sheet.bone(self: Builder, name: string, parent: string, at: V, rot: V?): string
	assert(not self.index[name], `{self.id}: bone {name} exists twice`)
	local p = self.index[parent]
	assert(p, `{self.id}: bone {name} hangs on {parent}, which does not exist`)
	table.insert(self.names, name)
	table.insert(self.parent, p)
	table.insert(self.rest, CFrame.new(at[1], at[2], at[3]) * turn(rot))
	self.index[name] = #self.names
	return name
end

-- A row of bones for tails, cloaks, ribbons and hair. Returns their names.
function Sheet.chain(self: Builder, name: string, parent: string, count: number, at: V, step: V, rot: V?): { string }
	local out = {}
	for i = 1, count do
		out[i] = self:bone(name .. i, if i == 1 then parent else name .. (i - 1), if i == 1 then at else step, if i == 1 then rot else nil)
	end
	return out
end

-- Makes a row of bones trail behind movement. stiff: 40 loose, 160 firm. lift: most degrees. wind: idle degrees. hang: resting degrees.
function Sheet.sway(self: Builder, bones: { string }, o: { stiff: number?, damp: number?, lift: number?, wind: number?, hang: number? }?)
	local opts = (o or {}) :: any
	local list = {}
	for i, name in bones do
		list[i] = assert(self.index[name], `{self.id}: sway needs bone {name}`)
	end
	table.insert(self.sways, {
		bones = list, stiff = opts.stiff or 70, damp = opts.damp or 9, lift = opts.lift or 40, wind = opts.wind or 3, hang = opts.hang or 0,
	})
end

-- A small program that moves bones from other bones: a skirt that follows the legs. See Drive above.
function Sheet.drive(self: Builder, fn: Drive)
	table.insert(self.drives, fn)
end

local function add(self: Builder, kind: string, bone: string, size: V, at: V?, color: string, o: Opts?)
	local opts = (o or {}) :: Opts
	local b = self.index[bone]
	assert(b, `{self.id}: a {kind} hangs on {bone}, which does not exist`)
	assert(self.colors[color] or string.match(color, "^%x%x%x%x%x%x$"), `{self.id}: unknown colour {color}`)
	local mat = opts.mat or (self.info.grain and self.info.grain[color]) or "smooth"
	assert(MATS[mat], `{self.id}: unknown material {mat}`)
	local faces
	if opts.face then
		faces = {}
		for name in string.gmatch(opts.face, "%a+") do
			faces[name] = true
		end
	end
	local p = at or { 0, 0, 0 }
	table.insert(self.shapes, {
		kind = kind,
		bone = b,
		size = Vector3.new(size[1], size[2], size[3]),
		offset = CFrame.new(p[1], p[2], p[3]) * turn(opts.rot),
		color = color,
		mat = mat,
		a = opts.a or 1,
		d = opts.d or 1,
		face = faces,
		on = opts.on,
		shadow = opts.shadow ~= false and (opts.d or 1) == 1 and mat ~= "neon" and mat ~= "field",
		line = opts.line ~= false and mat ~= "field" and (opts.a or 1) > 0.6,
	})
end

function Sheet.box(self: Builder, bone: string, size: V, at: V?, color: string, o: Opts?)
	add(self, "box", bone, size, at, color, o)
end
-- Any oval. A long thin one makes horns, claws, ears, petals and flames.
function Sheet.ball(self: Builder, bone: string, size: V, at: V?, color: string, o: Opts?)
	add(self, "ball", bone, size, at, color, o)
end
-- Upright round post: d wide, h tall.
function Sheet.cyl(self: Builder, bone: string, d: number, h: number, at: V?, color: string, o: Opts?)
	add(self, "cyl", bone, { d, h, d }, at, color, o)
end
-- Ramp: tall at the back (+z), slope faces up and forward.
function Sheet.wedge(self: Builder, bone: string, size: V, at: V?, color: string, o: Opts?)
	add(self, "wedge", bone, size, at, color, o)
end
-- A real point in one part: a square foot, its tip above the corner at +x and -z. Claws, thorns, teeth. Looks/Ten has thorn, which lays it.
function Sheet.corner(self: Builder, bone: string, size: V, at: V?, color: string, o: Opts?)
	add(self, "corner", bone, size, at, color, o)
end

-- Pointed shape: horns, teeth, icicles, flames. Base at `at`, point along its own +y.
function Sheet.cone(self: Builder, bone: string, radius: number, height: number, at: V?, color: string, o: Opts?)
	add(self, "cone", bone, { radius, height, radius }, at, color, o)
end

-- Flat triangle through three points, made of two thin ramps back to back: sails, wings, petals, crystal faces.
function Sheet.tri(self: Builder, bone: string, a: V, b: V, c: V, thick: number, color: string, o: Opts?)
	local p1, p2, p3 = Vector3.new(a[1], a[2], a[3]), Vector3.new(b[1], b[2], b[3]), Vector3.new(c[1], c[2], c[3])
	local ab, bc, ca = (p2 - p1).Magnitude, (p3 - p2).Magnitude, (p1 - p3).Magnitude
	-- the longest side is the base, so the foot of the height always falls inside it
	if bc >= ab and bc >= ca then
		p1, p2, p3 = p2, p3, p1
	elseif ca >= ab and ca >= bc then
		p1, p2, p3 = p3, p1, p2
	end
	local base = (p2 - p1).Unit
	local foot = p1 + base * (p3 - p1):Dot(base)
	local up = p3 - foot
	for _, corner in { p1, p2 } do
		local run = foot - corner
		if run.Magnitude > 0.01 and up.Magnitude > 0.01 then
			add(self, "wedge", bone, { thick, up.Magnitude, run.Magnitude }, nil, color, o)
			local y, z = up.Unit, run.Unit
			self.shapes[#self.shapes].offset = CFrame.fromMatrix((corner + p3) / 2, y:Cross(z), y, z)
		end
	end
end

-- Smooth bent bar along a spline: horns, necks, tails, arms. points = { { x, y, z, thickness }, ... },
-- n = how many ovals it is made of (more = smoother), color = one colour or a list from start to end.
function Sheet.curve(self: Builder, bone: string, points: { V }, n: number, color: any, o: Opts?)
	local function at(i: number): (Vector3, number)
		local p = points[math.clamp(i, 1, #points)]
		return Vector3.new(p[1], p[2], p[3]), p[4]
	end
	local spots, thick, far = {}, {}, { 0 }
	local steps = (#points - 1) * 12
	for k = 0, steps do
		local u = k / 12
		local i = math.min(math.floor(u) + 1, #points - 1)
		local x = u - (i - 1)
		local p0, p1, p2, p3 = at(i - 1), at(i), at(i + 1), at(i + 2)
		local _, d1 = at(i)
		local _, d2 = at(i + 1)
		spots[k + 1] = p1 + ((p2 - p0) * x + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * x ^ 2 + (p1 * 3 - p0 - p2 * 3 + p3) * x ^ 3) / 2
		thick[k + 1] = d1 + (d2 - d1) * x
		if k > 0 then
			far[k + 1] = far[k] + (spots[k + 1] - spots[k]).Magnitude
		end
	end
	local gap = far[#far] / n
	local k = 1
	for i = 1, n do
		local want = (i - 0.5) * gap
		while k < #far - 1 and far[k + 1] < want do
			k += 1
		end
		local x = (want - far[k]) / math.max(1e-4, far[k + 1] - far[k])
		local mid = spots[k]:Lerp(spots[k + 1], x)
		local d = thick[k] + (thick[k + 1] - thick[k]) * x
		local up = (spots[math.min(#spots, k + 4)] - spots[math.max(1, k - 3)]).Unit
		local side = if math.abs(up.X) > 0.9 then Vector3.new(0, 0, 1) else Vector3.new(1, 0, 0)
		local z = side:Cross(up).Unit
		local name = if type(color) == "table" then color[math.clamp(math.ceil(i / n * #color), 1, #color)] else color
		add(self, "ball", bone, { d, math.max(gap * ((o and o.long) or 2.5), d * 1.25), d }, nil, name, o)
		self.shapes[#self.shapes].offset = CFrame.fromMatrix(mid, up:Cross(z).Unit, up, z)
	end
end

-- Patch of another colour lying on an oval: shine, spots, cheeks, bellies, masks. Give it the oval's own size, at and rot,
-- which way from its middle (dir), and how wide and high the patch should look. lift = how far it stands out.
function Sheet.patch(self: Builder, bone: string, size: V, at: V, rot: V?, dir: V, look: V, color: string, o: Opts?, lift: number?)
	local cf = turn(rot)
	local e = Vector3.new(4 / size[1] ^ 2, 4 / size[2] ^ 2, 4 / size[3] ^ 2)
	local u = cf:VectorToObjectSpace(Vector3.new(dir[1], dir[2], dir[3]).Unit)
	local p = u / math.sqrt((u * u):Dot(e)) -- where that direction leaves the oval
	local slope = p * e
	local normal = slope.Unit
	local up = cf:VectorToObjectSpace(if math.abs((cf * normal).Y) > 0.95 then Vector3.new(0, 0, -1) else Vector3.new(0, 1, 0))
	local x = up:Cross(normal).Unit
	local y = normal:Cross(x)
	if o and o.roll then
		local r = math.rad(o.roll)
		x, y = x * math.cos(r) + y * math.sin(r), y * math.cos(r) - x * math.sin(r)
	end
	local out = lift or 0.03
	-- curved a little more than the oval, so its edge dips under the surface exactly at the wanted size
	local function bend(way: Vector3, wide: number): number
		return 1 / ((way * way):Dot(e) / slope.Magnitude + 8 * out / wide ^ 2)
	end
	local w = look[1] * 0.64
	local deep = w * w / bend(x, look[1])
	local h = math.sqrt(deep * bend(y, look[2]))
	add(self, "ball", bone, { w * 2, h * 2, deep * 2 }, nil, color, o)
	self.shapes[#self.shapes].offset = CFrame.new(at[1], at[2], at[3]) * cf * CFrame.fromMatrix(p + normal * (out - deep), x, y, normal)
end

-- Box with its edges cut off, so it does not look like a plain block. Three parts.
function Sheet.soft(self: Builder, bone: string, size: V, at: V?, color: string, cut: number?, o: Opts?)
	local c = cut or math.min(size[1], size[2], size[3]) * 0.16
	local x, y, z = size[1], size[2], size[3]
	add(self, "box", bone, { x, y - 2 * c, z - 2 * c }, at, color, o)
	local thin = table.clone((o or {}) :: any)
	thin.d = math.max(thin.d or 1, 1)
	add(self, "box", bone, { x - 2 * c, y, z - 2 * c }, at, color, thin)
	add(self, "box", bone, { x - 2 * c, y - 2 * c, z }, at, color, thin)
end

-- Round ended bar between two points on a bone, thick at the start and thin at the end: limbs, horns, tails.
function Sheet.tube(self: Builder, bone: string, points: { V }, d0: number, d1: number, color: string, o: Opts?)
	local n = #points
	for i = 1, n - 1 do
		local a = Vector3.new(points[i][1], points[i][2], points[i][3])
		local b = Vector3.new(points[i + 1][1], points[i + 1][2], points[i + 1][3])
		local f = (i - 0.5) / (n - 1)
		local d = d0 + (d1 - d0) * f
		local gap = b - a
		local len = gap.Magnitude
		local up = gap / len
		local side = if math.abs(up.X) > 0.9 then Vector3.new(0, 0, 1) else Vector3.new(1, 0, 0)
		local z = side:Cross(up).Unit
		local x = up:Cross(z).Unit
		local mid = (a + b) / 2
		local b0 = self.index[bone]
		assert(b0, `{self.id}: a tube hangs on {bone}, which does not exist`)
		add(self, "ball", bone, { d, len + d * 0.75, d }, nil, color, o)
		self.shapes[#self.shapes].offset = CFrame.fromMatrix(mid, x, up, z)
	end
end

-- Round shape from stacked slices, bottom to top: { {width, height}, ... }. Bells, hats, skirts, vases.
function Sheet.stack(self: Builder, bone: string, slices: { V }, at: V?, color: string, o: Opts?)
	local p = at or { 0, 0, 0 }
	local y = p[2]
	for _, s in slices do
		add(self, "cyl", bone, { s[1], s[2], s[1] }, { p[1], y + s[2] / 2, p[3] }, color, o)
		y += s[2]
	end
end

export type ClothOpts = {
	top: { V }, -- left, middle, right end of the upper edge, measured from the bone
	long: number, -- from the edge to the hem
	wide: { number }, -- how wide it hangs at the edge and at the hem
	rows: number?, cols: number?, -- how many pieces. cols has to be odd. 9, 13 or 17 end on a ridge
	ropes: number?, knots: number?, -- how fine it moves: 5 and 8 for yourself, 3 and 5 nearby, 1 and 4 far away
	core: number?, -- width of the strip in the middle that has no folds, for a mark
	full: { number }?, -- how much more cloth than width, at the edge and at the hem: deeper folds. Default 1.03 and 1.2
	cut: { number }?, -- how much of the length every rope shows, for a hem that is not straight
	thick: number?, back: number?,
	legs: { { any } }?, -- limbs it stays clear of: { { bone, thickness, half its length } }
	boards: { { any } }?, -- and flat things that hang down from their bone in front of it, like coat tails: { { bone, width, length, thickness } }
	over: any, gap: number?, -- another cloth that this one lies on, and how far from it
	weight: number?, drag: number?, calm: number?, firm: number?, pace: number?,
	color: any, -- one colour, or a function(row, col, fold) that names one. fold: 1 on a ridge, -1 in a valley. false: only the bones
	mat: string?, d: number?,
}
-- What s:cloth hands back: the names of its bones. The outside of the cloth is +z.
export type Sewn = {
	number: number, cells: { { string } }, -- row by row
	hem: { string }, left: { string }, right: { string }, -- along the edges, +x or +y runs along them
	rest: Cloth.Rest, -- sizes and places while it hangs still
}

-- A cloth that hangs from a bone and flows by itself, see Kit/Cloth. Every one of its pieces is a bone, so hems and marks can hang on it.
function Sheet.cloth(self: Builder, name: string, bone: string, o: ClothOpts): Sewn
	local b = assert(self.index[bone], `{self.id}: cloth {name} hangs on {bone}, which does not exist`)
	local rows, cols, ropes = o.rows or 6, o.cols or 9, o.ropes or 3
	local top = {}
	for i, p in o.top do
		top[i] = Vector3.new(p[1], p[2], p[3])
	end
	local body = {}
	for _, leg in o.legs or {} do
		table.insert(body, (assert(self.index[leg[1]], `{self.id}: cloth {name} needs bone {leg[1]}`)))
		table.insert(body, leg[2])
		table.insert(body, leg[3])
	end
	local boards: { number } = {}
	for _, board in o.boards or {} do
		table.insert(boards, (assert(self.index[board[1]], `{self.id}: cloth {name} needs bone {board[1]}`)))
		table.insert(boards, board[2] / 2)
		table.insert(boards, board[3])
		table.insert(boards, board[4])
	end
	local def, rest = Cloth.make({
		bone = b, top = top, long = o.long, wide = o.wide, rows = rows, cols = cols, ropes = ropes, knots = o.knots or 4, core = o.core or 0,
		full = o.full or { 1.03, 1.2 }, cut = o.cut, back = o.back or 0, body = body, boards = boards, over = if o.over then o.over.number else 0, on = if o.over then self.cloths[o.over.number] else nil, gap = o.gap or 0.1,
		weight = o.weight or 50, drag = o.drag or 2.6, calm = o.calm or 5, firm = o.firm or 9, pace = o.pace or 120,
	})
	table.insert(self.cloths, def)
	local thick = o.thick or 0.03
	local function piece(own: string, at: Vector3, into: { number }): string
		self:bone(own, bone, { at.X, at.Y, at.Z })
		local index = self.index[own]
		table.insert(into, index)
		self.laid[index] = true
		return own
	end
	local out: Sewn = { number = #self.cloths, cells = {}, hem = {}, left = {}, right = {}, rest = rest }
	for r = 1, rows do
		local list = {}
		for i = 1, cols do
			local size = rest.size[r][i]
			list[i] = piece(`{name}{r}_{i}`, rest.cells[r][i].Position, def.cells)
			if o.color then
				local color = if type(o.color) == "function" then (o.color :: any)(r, i, rest.fold[r][i]) else o.color
				-- the pieces reach over each other by a hair, so that no light falls between them when it bends
				self:box(list[i], { size.X + (if cols > 1 then thick * 0.6 else 0), size.Y * 1.03 + thick * 0.6, thick }, nil, color, { mat = o.mat, d = o.d })
			end
		end
		out.cells[r] = list
		out.left[r] = piece(`{name}L{r}`, rest.cells[r][1].Position, def.left)
		out.right[r] = piece(`{name}R{r}`, rest.cells[r][cols].Position, def.right)
	end
	for i = 1, cols do
		out.hem[i] = piece(`{name}H{i}`, rest.cells[rows][i].Position, def.hem)
	end
	return out
end

-- Sews something flat onto a cloth. fn(bone) draws it as if on a stiff board in the middle of one piece. Afterwards every shape
-- hangs on the piece it really lies on, so the whole thing bends with the cloth.
function Sheet.sew(self: Builder, cloth: Sewn, row: number, col: number, fn: (bone: string) -> ())
	local first = #self.shapes + 1
	fn(cloth.cells[row][col])
	local board = cloth.rest.cells[row][col]
	for i = first, #self.shapes do
		local shape = self.shapes[i]
		local at = board * shape.offset
		local best, near: number = shape.bone, math.huge
		local from = board
		for r, list in cloth.rest.cells do
			for c, cell in list do
				local off = cell.Position - at.Position
				local far = off.X * off.X + off.Y * off.Y
				if far < near then
					best, near, from = self.index[cloth.cells[r][c]], far, cell
				end
			end
		end
		shape.bone, shape.offset = best, from:Inverse() * at
	end
end

-- Runs fn for the left (-1, "L") and the right (1, "R") side.
function Sheet.mirror(_self: Builder, fn: (side: number, letter: string) -> ())
	fn(-1, "L")
	fn(1, "R")
end

-- Eyes that blink and change with the mood. Put them on the head bone.
-- at = place of the right eye from the bone, size = { width, height }, iris = colour
function Sheet.eyes(self: Builder, bone: string, at: V, size: V, iris: string, o: { tilt: number?, white: string?, line: string?, brow: string?, turn: number?, on: string? }?)
	local opts = (o or {}) :: any
	local w, h = size[1], size[2]
	local line, on = opts.line or "14121A", opts.on
	local yaw = opts.turn or 12
	self:mirror(function(side)
		local x, y, z = at[1] * side, at[2], at[3]
		local tilt = (opts.tilt or 6) * side
		local rot = { 0, -yaw * side, tilt }
		local seen = "open|angry"
		self:ball(bone, { w, h, 0.12 }, { x, y, z }, opts.white or "FFFFFF", { rot = rot, face = seen, shadow = false, on = on })
		self:ball(bone, { w * 0.7, h * 0.88, 0.14 }, { x * 0.97, y - h * 0.03, z - 0.03 }, iris, { rot = rot, face = seen, shadow = false, on = on })
		self:ball(bone, { w * 0.36, h * 0.5, 0.14 }, { x * 0.97, y, z - 0.055 }, line, { rot = rot, face = seen, shadow = false, d = 2, on = on })
		self:ball(bone, { w * 0.26, w * 0.26, 0.1 }, { x * 0.97 - w * 0.13, y + h * 0.2, z - 0.1 }, "FFFFFF", { mat = "neon", face = seen, shadow = false, on = on, line = false })
		self:box(bone, { w * 1.14, h * 0.15, 0.15 }, { x, y + h * 0.48, z - 0.03 }, line, { rot = { 0, -yaw * side, tilt - 4 * side }, face = "open", shadow = false, on = on })
		-- angry: a heavy lid across the top of the eye
		self:box(bone, { w * 1.25, h * 0.34, 0.17 }, { x, y + h * 0.42, z - 0.05 }, line, { rot = { 0, -yaw * side, 20 * side }, face = "angry", shadow = false, on = on })
		-- closed: one line; happy bends it upward
		self:box(bone, { w * 1.05, h * 0.13, 0.14 }, { x, y - h * 0.08, z }, line, { rot = { 0, -yaw * side, tilt }, face = "blink", shadow = false, on = on })
		self:box(bone, { w * 0.6, h * 0.14, 0.14 }, { x - w * 0.24, y, z }, line, { rot = { 0, -yaw * side, 24 }, face = "happy", shadow = false, d = 2, on = on })
		self:box(bone, { w * 0.6, h * 0.14, 0.14 }, { x + w * 0.24, y, z }, line, { rot = { 0, -yaw * side, -24 }, face = "happy", shadow = false, d = 2, on = on })
		self:box(bone, { w * 0.95, h * 0.15, 0.14 }, { x, y, z }, line, { rot = { 0, -yaw * side, -26 * side }, face = "hurt", shadow = false, on = on })
		if opts.brow then
			self:box(bone, { w * 1.15, h * 0.2, 0.16 }, { x, y + h * 0.84, z + 0.02 }, opts.brow, { rot = { 0, -yaw * side, tilt * 1.6 }, shadow = false, d = 2, on = on })
		end
	end)
	self.info.blinks = true
end

-- Eyes that lie on an oval head, for creatures that look sideways. size and at = the head oval, dir = where the right eye sits.
-- look = { width, height }. Same moods as eyes().
function Sheet.sideEyes(self: Builder, bone: string, size: V, at: V, dir: V, look: V, iris: string, o: { white: string?, line: string?, toward: V? }?)
	local opts = (o or {}) :: any
	local w, h = look[1], look[2]
	local line = opts.line or "14121A"
	local to = opts.toward or { -0.05, 0.02, -0.12 } -- the pupil sits a little toward the front
	self:mirror(function(side)
		local function put(dx: number, dy: number, dz: number, lw: number, lh: number, color: string, face: string, lift: number, roll: number?, mat: string?, d: number?)
			self:patch(bone, size, at, nil, { (dir[1] + dx) * side, dir[2] + dy, dir[3] + dz }, { lw, lh }, color, { face = face, shadow = false, line = false, roll = roll and roll * side, mat = mat, d = d }, lift)
		end
		local seen = "open|angry"
		put(0, 0, 0, w * 1.14, h * 1.12, line, seen, 0.012)
		put(0, 0, 0, w, h, opts.white or "FFFFFF", seen, 0.03)
		put(to[1], to[2], to[3], w * 0.74, h * 0.82, iris, seen, 0.05)
		put(to[1] * 1.2, to[2], to[3] * 1.2, w * 0.42, h * 0.54, line, seen, 0.07, nil, nil, 2)
		put(to[1], h * 0.26, to[3] * 0.4, w * 0.27, w * 0.27, "FFFFFF", seen, 0.09, nil, "neon")
		put(to[1], h * -0.2, to[3] * 1.7, w * 0.14, w * 0.14, "FFFFFF", seen, 0.09, nil, "neon", 3)
		put(0, h * 0.42, 0, w * 1.24, h * 0.36, line, "angry", 0.1, -18)
		put(0, h * -0.06, 0, w * 1.0, h * 0.15, line, "blink", 0.05)
		put(0.1, 0, 0.12, w * 0.62, h * 0.16, line, "happy", 0.05, 34)
		put(-0.1, 0, -0.12, w * 0.62, h * 0.16, line, "happy", 0.05, -34)
		put(0, h * 0.12, 0, w * 0.7, h * 0.16, line, "hurt", 0.05, -26)
		put(0, h * -0.16, 0, w * 0.7, h * 0.16, line, "hurt", 0.05, 26)
	end)
	self.info.blinks = true
end

-- The plain mask a wiped knight wears, with two lit eyes. Put it where the face is; it goes when colour returns.
function Sheet.mask(self: Builder, bone: string, size: V, at: V, o: { color: string?, glow: string?, eye: V?, gap: number?, drop: number? }?)
	local opts = (o or {}) :: any
	local e = opts.eye or { size[1] * 0.17, size[2] * 0.2 }
	local gap = opts.gap or size[1] * 0.21
	self:ball(bone, size, at, opts.color or "FBF8F0", { on = "drained" })
	self:mirror(function(side)
		self:ball(bone, { e[1], e[2], 0.12 }, { side * gap, at[2] - (opts.drop or 0), at[3] - size[3] * 0.46 }, opts.glow or "FFDD66", { mat = "neon", rot = { 0, side * -16, side * -10 }, on = "drained" })
	end)
	self:box(bone, { size[1] * 0.06, size[2] * 0.62, 0.1 }, { 0, at[2] - size[2] * 0.02, at[3] - size[3] * 0.47 }, "2A2536", { on = "drained", d = 2, shadow = false })
end

-- A named point: "Hand", "Mouth", "Top". Effects start here.
function Sheet.socket(self: Builder, name: string, bone: string, at: V?, rot: V?)
	local b = self.index[bone]
	assert(b, `{self.id}: socket {name} hangs on {bone}, which does not exist`)
	local p = at or { 0, 0, 0 }
	self.sockets[name] = { bone = b, offset = CFrame.new(p[1], p[2], p[3]) * turn(rot) }
end

-- s:clip("walk", { length = 0.6, loop = true, keys = { LegL = { {0, 30,0,0}, {0.3, -30,0,0} } }, waves = { {"Body","y",0.1,0.3} } })
-- A looping clip returns to its first key by itself.
function Sheet.clip(self: Builder, name: string, def: { [string]: any })
	local clip: Clip = {
		name = name, length = def.length, loop = def.loop == true, hold = def.hold == true, hit = def.hit, fade = def.fade or 0.12,
		keys = {}, waves = {}, faces = def.faces or {}, cues = def.cues or {}, touched = {},
	}
	assert(type(clip.length) == "number", `{self.id}: clip {name} needs a length`)
	for bone, keys in (def.keys or {}) :: { [string]: { Key } } do
		local b = self.index[bone]
		assert(b, `{self.id}: clip {name} moves {bone}, which does not exist`)
		local list = table.clone(keys)
		if clip.loop and list[#list][1] < clip.length - 1e-3 then
			local first = table.clone(list[1])
			first[1] = clip.length
			table.insert(list, first)
		end
		for i, k in list do
			assert(k.e == nil or Ease.By[k.e], `{self.id}: clip {name}, {bone}: unknown ease {k.e}`)
			assert(i == 1 or k[1] >= list[i - 1][1], `{self.id}: clip {name}, {bone}: keys are out of order`)
		end
		clip.keys[b] = list
		clip.touched[b] = true
	end
	for _, w in (def.waves or {}) :: { { any } } do
		local b = self.index[w[1]]
		assert(b, `{self.id}: clip {name} waves {w[1]}, which does not exist`)
		local channel = (CHANNEL :: any)[w[2]]
		assert(channel, `{self.id}: clip {name}: unknown channel {w[2]}`)
		table.insert(clip.waves, { bone = b, channel = channel, amp = w[3], period = w[4], phase = w[5] or 0 })
		clip.touched[b] = true
	end
	self.clips[name] = clip
end

-- A slash behind a weapon, claw or tail. It shows by itself whenever that part moves fast, so no clip has to ask for it.
-- from = near the hand, to = the tip, both measured from the bone.
function Sheet.trail(self: Builder, bone: string, from: V, to: V, color: string)
	local b = self.index[bone]
	assert(b, `{self.id}: a trail hangs on {bone}, which does not exist`)
	assert(self.colors[color] or string.match(color, "^%x%x%x%x%x%x$"), `{self.id}: unknown colour {color}`)
	table.insert(self.trails, { bone = b, a = Vector3.new(from[1], from[2], from[3]), b = Vector3.new(to[1], to[2], to[3]), color = color })
end

-- Drawn every frame around the model: function(d, t, c). See Kit/Draw for d. c.bone("Head") is a place in the world.
function Sheet.aura(self: Builder, fn: Aura)
	table.insert(self.auras, fn)
end

local PAPER, INK = Color3.fromHex("F6F0E2"), Color3.fromHex("2A2536")

-- The drained colour of anything: paper and ink, by brightness.
function Sheet.drain(c: Color3): Color3
	local l = c.R * 0.3 + c.G * 0.59 + c.B * 0.11
	return INK:Lerp(PAPER, math.clamp(l * 1.25 - 0.02, 0, 1) ^ 0.8)
end

function Sheet.color(self: Sheet, name: string): Color3
	return self.colors[name] or Color3.fromHex(name)
end

function Sheet.finish(self: Builder): Sheet
	for name, c in self.colors do
		if not self.blank[name] then
			self.blank[name] = Sheet.drain(c)
		end
	end
	-- ArmL and ArmR, CoverF and CoverB: partners for mirrored moves
	for i, name in self.names do
		local head, side, tail = string.match(name, "^(.*)([LR])(%d*)$")
		local other = if head and tail then head .. (if side == "L" then "R" else "L") .. tail elseif name == "CoverF" then "CoverB" elseif name == "CoverB" then "CoverF" else name
		self.twin[i] = self.index[other] or i
	end
	-- height and width at rest, for cameras, bars and hit sizes
	local world = {}
	for i, rest in self.rest do
		world[i] = if self.parent[i] == 0 then rest else world[self.parent[i]] * rest
	end
	local top, wide = 0, 0
	for _, s in self.shapes do
		local p = (world[s.bone] * s.offset).Position
		local r = math.min(s.size.X, s.size.Y, s.size.Z) / 2
		top = math.max(top, p.Y + math.max(r, s.size.Y / 2 * 0.8))
		wide = math.max(wide, math.max(math.abs(p.X), math.abs(p.Z)) + r)
	end
	self.height, self.radius = self.info.height or top, self.info.radius or wide
	return self
end

return Sheet
