--!strict
-- What the ten devils of the person's own design share (Deadweight, Halfpast, Strikethrough, Quillflock, Bottomwell, Rimejaw,
-- Snuffwick, Blockquote, Proofglare, Lastword): blocky bodies in black, grey and white, faces like ink on paper, hair and horns that
-- run from dark to light, wings with a white edge, and a way to write moves as poses. Every devil brings its own drawing.
-- Points are { x, y, z } on a bone, the front is -z, side is -1 (left) or 1 (right) from s:mirror. More shapes are in Devil.luau.
local Kit = require(script.Parent.Parent.Kit)
local Devil = require(script.Parent.Devil)

type V = { number }
type S = Kit.Builder
local Ten = {}

local function vec(p: V): Vector3
	return Vector3.new(p[1], p[2], p[3])
end
local function list(v: Vector3): V
	return { v.X, v.Y, v.Z }
end
local function with(o: any?, more: { [string]: any }): any
	local out: any = if o then table.clone(o) else {}
	for k, v in more do
		if out[k] == nil then
			out[k] = v
		end
	end
	return out
end

-- glows, throws no shadow, has no outline
Ten.NEON = { mat = "neon", shadow = false, line = false } :: any
Ten.MARK = { shadow = false, line = false } :: any
local NEON, MARK = Ten.NEON, Ten.MARK

-- the colours all ten are painted with. Red is for the places the person's list names, and nowhere else
function Ten.paint(s: S, more: { [string]: string }?)
	s:palette({
skin = "B2B1B3", fold = "8D8C90", -- pale skin and the thin lines on it
		ink = "141417", coal = "1F1F22", hair = "26262A", -- jacket, trousers, hair
		slate = "35363B", steel = "606167", -- soles, bands, frames
		ash = "545559", pale = "AEAEB3", white = "CFCFD4", -- spikes from dark to light, claws, torn edges
		skinWing = "0C0C0F", boneWing = "212229",
		glow = "D9D9E2", red = "F0142E", blood = "4A0610", iris = "E90B27",
	})
	if more then
		s:palette(more)
	end
end

-- The same builder, but everything it draws comes out k times as large. For a part of a body that the Kid and the Adult share
function Ten.scaled(s: S, k: number): S
	local function by(v: V?): V
		local p = v or { 0, 0, 0 }
		return { p[1] * k, p[2] * k, p[3] * k }
	end
	local out: any = setmetatable({}, { __index = s })
	for _, name in { "box", "ball", "wedge", "corner" } do
		out[name] = function(_: any, bone: string, size: V, at: V?, color: string, o: any?)
			(s :: any)[name](s, bone, by(size), by(at), color, o)
		end
	end
	function out:cyl(bone: string, d: number, h: number, at: V?, color: string, o: any?)
		s:cyl(bone, d * k, h * k, by(at), color, o)
	end
	function out:tri(bone: string, a: V, b: V, c: V, thick: number, color: string, o: any?)
		s:tri(bone, by(a), by(b), by(c), thick * k, color, o)
	end
	function out:curve(bone: string, points: { V }, n: number, color: any, o: any?)
		local own = {}
		for i, p in points do
			own[i] = { p[1] * k, p[2] * k, p[3] * k, p[4] * k }
		end
		s:curve(bone, own, n, color, o)
	end
	function out:socket(name: string, bone: string, at: V?, rot: V?)
		s:socket(name, bone, by(at), rot)
	end
	return out
end

-- ───────────── shapes ─────────────

-- A pointed spike with flat sides from the middle of its foot a to its tip b, w wide there, one part for every colour: the first at the
-- foot, the last at the tip. thin: how flat it is across (1 = square). face: where its flat side looks
local REACH = { { 1 }, { 1, 0.5 }, { 1, 0.7, 0.36 } } -- how much of the spike each colour covers, from the tip
function Ten.thorn(s: S, bone: string, a: V, b: V, w: number, colors: { string }, o: any?, thin: number?, face: V?)
	local p, q = vec(a), vec(b)
	local way = q - p
	local dir = way.Unit
	local flat = w * (thin or 1)
	local high = math.sqrt(math.max(way:Dot(way) - (w * w + flat * flat) / 4, 0.01))
	-- in the part: from the middle of the foot to the tip
	local own = Vector3.new(w / 2, high, -flat / 2).Unit
	local z = Vector3.zAxis
	local ownX = own:Cross(z).Unit
	local from = CFrame.fromMatrix(Vector3.zero, ownX, own, ownX:Cross(own))
	local look = -vec(face or { 0, 0, -1 })
	local x = dir:Cross(look)
	x = if x.Magnitude < 0.01 then dir:Cross(Vector3.new(1, 0.1, 0)).Unit else x.Unit
	local turn = CFrame.fromMatrix(Vector3.zero, x, dir, x:Cross(dir)) * from:Inverse()
	local rx, ry, rz = turn:ToEulerAnglesYXZ()
	local rot: V = { math.deg(rx), math.deg(ry), math.deg(rz) }
	for i, color in colors do
		local share = REACH[#colors][i]
		local size = Vector3.new(w, high, flat) * share
		-- every colour sits a hair outside the one before
		local tip = q + dir * (i - 1) * 0.018 * high / math.max(math.min(w, flat), 0.02)
		local at = tip - turn:VectorToWorldSpace(Vector3.new(size.X / 2, size.Y / 2, -size.Z / 2))
		s:corner(bone, list(size), list(at), color, with(o, { rot = rot, d = if i == 2 and #colors == 3 then 2 else nil }))
	end
end

-- a claw, one part: wide at a, its point at b
function Ten.claw(s: S, bone: string, a: V, b: V, w: number, color: string, o: any?)
	Ten.thorn(s, bone, a, b, w, { color }, o)
end

-- a round disc that looks along -z
function Ten.disc(s: S, bone: string, d: number, at: V, color: string, o: any?, h: number?)
	s:cyl(bone, d, h or 0.04, at, color, with(o, { rot = { 90, 0, 0 } }))
end

-- a ring of a chain, seen from the front
function Ten.link(s: S, bone: string, d: number, at: V, color: string, hole: string, o: any?)
	Ten.disc(s, bone, d, at, color, o, 0.07)
	Ten.disc(s, bone, d * 0.56, at, hole, with(o, MARK), 0.09)
end

-- A line of light like a crack: points { x, y } on a flat front at depth z. Thin at both ends, with a dark rim round it (rim = its width)
function Ten.bolt(s: S, bone: string, points: { V }, w: number, z: number, o: any?, rim: number?, color: string?, dark: string?)
	local n = #points - 1
	for i = 1, n do
		local a, b = points[i], points[i + 1]
		local wide = w * (if i == n and n > 1 then 0.62 elseif i == 1 and n > 2 then 0.8 else 1)
		local p, q: V = { a[1], a[2], z }, { b[1], b[2], z }
		if rim then
			Devil.bar(s, bone, { a[1], a[2], z + 0.012 }, { b[1], b[2], z + 0.012 }, wide + rim * 2, 0.03, dark or "blood", with(o, { shadow = false, line = false, d = 2 }))
		end
		Devil.bar(s, bone, p, q, wide, 0.035, color or "red", with(o, NEON))
	end
end

-- A row of arches between a and b, like a torn or scalloped hem: n arches, high at their middle toward `up`, `steps` bars each
function Ten.scallop(s: S, bone: string, a: V, b: V, n: number, high: V, w: number, color: string, o: any?, face: V?, steps: number?)
	local p, q, up = vec(a), vec(b), vec(high)
	local k = steps or 3
	local last = p
	for i = 1, n do
		for j = 1, k do
			local x = j / k
			local at = p:Lerp(q, (i - 1 + x) / n) + up * (1 - (2 * x - 1) ^ 2)
			Devil.bar(s, bone, list(last), list(at), w, w * 0.7, color, with(o, MARK), face)
			last = at
		end
	end
end

-- Pale skin between two jagged edges, on the front of a chest: y from low to high, `half` wide to each side, n teeth, a white rim
function Ten.zigzag(s: S, bone: string, low: number, high: number, half: number, n: number, z: number, skin: string, rim: string, edge: number)
	local step = (high - low) / n
	local side = step / math.sqrt(2)
	s:box(bone, { half * 2 + edge * 1.6, high - low, 0.05 }, { 0, (low + high) / 2, z + 0.012 }, rim, MARK)
	s:box(bone, { half * 2, high - low, 0.05 }, { 0, (low + high) / 2, z }, skin, MARK)
	for i = 1, n do
		local y = low + (i - 0.5) * step
		s:mirror(function(sign)
			s:box(bone, { side + edge * 1.1, side + edge * 1.1, 0.05 }, { sign * half, y, z + 0.012 }, rim, { rot = { 0, 0, 45 }, shadow = false, line = false })
			s:box(bone, { side - edge * 0.3, side - edge * 0.3, 0.05 }, { sign * (half - edge * 0.2), y, z - 0.002 }, skin, { rot = { 0, 0, 45 }, shadow = false, line = false })
		end)
	end
end

-- a star with four points that looks along -z. turn: degrees, 0 = upright. thin: how wide an arm is at its foot, as a share of r.
-- shade: the colour of one half of every arm, so that it looks cut from a block
function Ten.star(s: S, bone: string, at: V, r: number, color: string, turn: number?, o: any?, thin: number?, deep: number?, shade: string?)
	local w = r * (thin or 0.42) / 2
	local mid, thick = vec(at), deep or 0.05
	for i = 0, 3 do
		local a = math.rad((turn or 0) + i * 90)
		local x, y = Vector3.new(math.cos(a), math.sin(a), 0), Vector3.new(-math.sin(a), math.cos(a), 0)
		if shade then
			Devil.cut(s, bone, list(mid), list(mid + y * w), list(mid + x * r), thick, color, o)
			Devil.cut(s, bone, list(mid), list(mid - y * w), list(mid + x * r), thick * 0.9, shade, o)
		else
			Ten.thorn(s, bone, list(mid), list(mid + x * r), w * 2, { color }, o, thick / (w * 2))
		end
	end
	if shade then
		s:box(bone, { w * 1.3, w * 1.3, thick * 1.2 }, at, color, with(o, { rot = { 0, 0, (turn or 0) + 45 } }))
	end
end

-- a block with round upright corners at its front, for heads
function Ten.skull(s: S, bone: string, size: V, at: V, r: number, color: string)
	local w, h, d = size[1], size[2], size[3]
	s:box(bone, { w - 2 * r, h, d }, at, color)
	s:box(bone, { w, h - r * 0.5, d - 2 * r }, at, color)
	s:mirror(function(side)
		s:cyl(bone, 2 * r, h - r * 0.25, { at[1] + side * (w / 2 - r), at[2], at[3] - d / 2 + r }, color)
	end)
end

-- ───────────── faces: everything is drawn on a flat front at depth z ─────────────

-- An eye like an almond with a sharp corner outside. at { x, y }, side: which half of the face, o.iris o.white o.line colours,
-- o.on = the faces that show it, o.slit = false for a round pupil
function Ten.eye(s: S, bone: string, side: number, at: V, w: number, h: number, z: number, o: any?)
	local own: any = o or {}
	local on = own.on or "open|angry"
	local function p(u: number, v: number, lift: number): V
		return { at[1] + side * u * w, at[2] + v * h, z - lift }
	end
	local dark: any = { face = on, shadow = false, line = false }
	local line, white = own.line or "ink", own.white or "FFFFFF"
	local lit: any = { face = on, shadow = false, line = false, mat = "neon" }
	-- a black almond, heavy above, and a white one in it
	s:tri(bone, p(-0.66, -0.3, 0), p(-0.06, 0.78, 0), p(0.02, -0.66, 0), 0.03, line, dark)
	s:tri(bone, p(-0.06, 0.78, 0), p(0.8, 0.74, 0), p(0.02, -0.66, 0), 0.03, line, dark)
	s:tri(bone, p(-0.45, -0.16, 0.012), p(-0.04, 0.42, 0.012), p(0.02, -0.44, 0.012), 0.03, white, lit)
	s:tri(bone, p(-0.04, 0.42, 0.012), p(0.52, 0.36, 0.012), p(0.02, -0.44, 0.012), 0.03, white, lit)
	local eye: any = { face = on, mat = "neon", shadow = false, line = false }
	s:ball(bone, { w * 0.36, h * 0.86, 0.04 }, p(0.0, 0.0, 0.03), own.iris or "iris", eye)
	if own.slit ~= false then
		s:ball(bone, { w * 0.09, h * 0.6, 0.04 }, p(0.0, 0.0, 0.045), "blood", dark)
	else
		s:ball(bone, { h * 0.3, h * 0.3, 0.04 }, p(0.0, 0.0, 0.045), line, dark)
	end
	s:box(bone, { w * 0.09, h * 0.18, 0.03 }, p(0.1, 0.22, 0.062), "glow", with(eye, { d = 2 }))
end

-- the lid when the eye is shut: a line that hangs (blink) or an arch (laughing)
function Ten.lids(s: S, bone: string, side: number, at: V, w: number, h: number, z: number, thick: number, color: string?)
	local function p(u: number, v: number): V
		return { at[1] + side * u * w, at[2] + v * h, z }
	end
	for _, look in { { "blink", -0.3 }, { "happy", 0.42 } } :: { { any } } do
		local rise = look[2]
		Devil.line(s, bone, { p(-0.52, -rise * 0.4), p(-0.18, rise * 0.7), p(0.18, rise * 0.7), p(0.56, -rise * 0.2) }, thick, thick, 0.03, color or "ink", { face = look[1], shadow = false, line = false })
	end
end

-- an angry brow: a point at the inner end, wide outside
function Ten.brow(s: S, bone: string, side: number, a: V, b: V, thick: number, z: number, color: string?, on: string?)
	local p, q: V = { side * a[1], a[2], z }, { side * b[1], b[2], z }
	Devil.cut(s, bone, q, { q[1], q[2] - thick, z }, p, 0.035, color or "ink", { face = on, shadow = false, line = false })
end

-- A grin with pointed teeth. at { x, y } = the middle of its straight upper edge, w wide. skin covers the upper half of a black disc,
-- the teeth of both rows stand in it like the teeth of a trap
function Ten.grin(s: S, bone: string, at: V, w: number, z: number, skin: string, o: any?)
	local own: any = o or {}
	local on = own.on or "open|blink"
	local r = w / 2 * 1.04
	local flat: any = { face = on, shadow = false, line = false }
	local up = r * (own.shut or 0.24) -- how much of the upper half is cut away
	Ten.disc(s, bone, r * 2, { at[1], at[2] + up, z + 0.006 }, "ink", flat, 0.03)
	s:mirror(function(side)
		-- the upper edge falls a little toward the middle
		s:box(bone, { r * 1.12, r * 1.3, 0.03 }, { at[1] + side * r * 0.52, at[2] + r * 0.7, z - 0.004 }, skin, { face = on, rot = { 0, 0, side * 7 }, shadow = false, line = false })
	end)
	local deep = r - up
	local n = own.teeth or 6
	for i = 1, n do
		local u = (i - 0.5) / n * 2 - 1
		local x, half = at[1] + u * r * 0.86, r * 0.86 / n
		local top = at[2] + math.abs(u) * r * 0.1
		local tall = deep * (0.6 - 0.32 * u * u)
		Ten.thorn(s, bone, { x, top + 0.03, z }, { x, top - tall, z - 0.012 }, half * 2.1, { "white" }, flat, 0.05 / half)
	end
	for i = 1, n - 1 do
		local u = i / n * 2 - 1
		local x, half = at[1] + u * r * 0.86, r * 0.72 / n
		local low = at[2] + up - math.sqrt(math.max(0, r * r - (u * r * 0.86) ^ 2)) + 0.01
		Ten.thorn(s, bone, { x, low, z }, { x, low + deep * (0.58 - 0.24 * u * u), z - 0.01 }, half * 2, { "white" }, with(flat, { d = 2 }), 0.05 / half)
	end
end

-- The same mouth wide open: straight above, round below, teeth hanging into the dark and a red tongue. For roaring and laughing (faces
-- angry and happy). at: the middle of its upper edge
function Ten.maw(s: S, bone: string, at: V, w: number, z: number, skin: string, o: any?)
	local own: any = o or {}
	local on = own.on or "angry|happy"
	local r = w / 2
	local flat: any = { face = on, shadow = false, line = false }
	Ten.disc(s, bone, r * 2, { at[1], at[2] - r * 0.17, z + 0.006 }, "ink", flat, 0.03)
	s:mirror(function(side)
		s:box(bone, { r * 1.14, r * 0.86, 0.03 }, { at[1] + side * r * 0.52, at[2] + r * 0.47, z - 0.004 }, skin, { face = on, rot = { 0, 0, side * 4 }, shadow = false, line = false })
	end)
	s:ball(bone, { r * 1.24, r * 0.7, 0.05 }, { at[1], at[2] - r * 0.76, z - 0.004 }, own.color or "red", { face = on, mat = "neon", shadow = false, line = false })
	for i = 1, 6 do
		local u = (i - 3.5) / 3
		local x, top = at[1] + u * r * 0.86, at[2] + 0.02 + math.abs(u) * r * 0.05
		Ten.thorn(s, bone, { x, top, z - 0.012 }, { x * 0.97, top - r * (0.52 - 0.2 * u * u), z - 0.03 }, r * 0.3, { "white" }, flat, 0.2)
	end
end

-- ───────────── hair ─────────────

-- a cap for a head of this size whose chin is at y 0: a dome, round edges in front and at the sides, a straight back
function Ten.cap(s: S, bone: string, size: V, color: string, o: any?)
	local w, h, d = size[1], size[2], size[3]
	s:ball(bone, { w * 1.06, h * 0.56, d * 1.1 }, { 0, h * 0.97, 0.02 }, color, o)
	s:ball(bone, { w * 1.06, h * 0.34, d * 0.34 }, { 0, h * 0.96, -d * 0.4 }, color, o)
	s:box(bone, { w * 0.94, h * 1.0, d * 0.2 }, { 0, h * 0.54, d * 0.48 }, color, o)
	s:mirror(function(side)
		s:ball(bone, { w * 0.3, h * 0.52, d * 1.16 }, { side * w * 0.42, h * 0.88, 0.02 }, color, o)
		s:box(bone, { w * 0.1, h * 0.8, d * 0.56 }, { side * w * 0.485, h * 0.52, d * 0.27 }, color, o)
	end)
end

-- a pointed lock of hair, flat like a leaf: from its root a to its tip b, w wide. face: where its flat side looks
function Ten.lock(s: S, bone: string, a: V, b: V, w: number, color: string, thick: number?, o: any?, face: V?)
	Ten.thorn(s, bone, a, b, w, { color }, o, (thick or 0.16) / w, face)
end

-- ───────────── wings ─────────────
-- A wing like a bat's: from the body to the wrist, and from there fingers with skin between them, cut in arches with a white edge.
-- It is drawn wide open; clips fold it. All points are for the right side, seen from the front.
export type Wing = {
	name: string,
	root: V, -- where it grows, on its bone
	wrist: V, -- from the root to the wrist
	tips: { V }, -- from the wrist to the end of every finger { x, y }, the uppermost first
	bulge: { number }, -- how far every finger bends up in its middle
	body: V, -- where the skin ends at the body, from the wrist
	cut: number, -- how deep the arches are, as a share of the way to the wrist
	thick: number, edge: number, -- the bars, the white rim
	hooks: { V }, -- from the end of every finger to the point of its claw
	thumb: V?, -- from the wrist to the point of a big claw on it
	fold: { number }, -- degrees every finger turns down when the wing is shut
	d: number?,
}

function Ten.wing(s: S, from: string, side: number, L: string, w: Wing, bare: boolean?)
	local a = w.name .. L
	local b = a .. "a"
	s:bone(a, from, { side * w.root[1], w.root[2], w.root[3] })
	s:bone(b, a, { side * w.wrist[1], w.wrist[2], w.wrist[3] })
	for i in w.tips do
		s:bone(a .. i, b, { 0, 0, 0.035 * i })
	end
	if bare then
		return
	end
	local function p(x: number, y: number, z: number?): V
		return { side * x, y, z or 0 }
	end
	local t, e = w.thick, w.edge
	local wrist = p(w.wrist[1], w.wrist[2], w.wrist[3])
	Devil.bar(s, a, { 0, 0, 0 }, wrist, t * 1.7, t * 1.3, "boneWing")
	s:ball(b, { t * 2.1, t * 2.1, t * 1.6 }, { 0, 0, 0 }, "boneWing")
	if w.thumb then
		Ten.thorn(s, b, { 0, -t * 0.3, 0 }, p(w.thumb[1], w.thumb[2], w.thumb[3]), t * 1.9, { "ash", "pale" })
	end
	-- a skin that takes no light stays black in every sun
	local skin: any = { mat = "neon", shadow = false, line = false, d = w.d }
	local rim: any = { mat = "neon", shadow = false, line = false, d = w.d }
	for i, tip in w.tips do
		local name = a .. i
		local far = Vector3.new(tip[1], tip[2], 0)
		local up = Vector3.new(-tip[2], tip[1], 0).Unit -- the upper side of the finger
		local mid = far * 0.5 + up * w.bulge[i]
		local nextTip = w.tips[i + 1] or w.body
		local other = Vector3.new(nextTip[1], nextTip[2], 0)
		-- the deepest point of the arch between this finger and the next one
		local low = (far + other) / 2 * (1 - w.cut)
		s:tri(name, { 0, 0, 0 }, p(mid.X, mid.Y), p(far.X, far.Y), 0.035, "skinWing", { mat = "neon", shadow = false, line = false, d = 2 })
		s:tri(name, { 0, 0, 0 }, p(far.X, far.Y), p(low.X, low.Y), 0.035, "skinWing", skin)
		s:tri(name, { 0, 0, 0 }, p(low.X, low.Y), p(other.X, other.Y), 0.035, "skinWing", skin)
		-- the finger: three bars through its bend
		local q1, q2 = far * 0.22 + up * w.bulge[i] * 0.7, far * 0.64 + up * w.bulge[i] * 0.92
		local z = -0.02
		Devil.bar(s, name, { 0, 0, z }, p(q1.X, q1.Y, z), t, t * 0.8, "boneWing", { line = false })
		Devil.bar(s, name, p(q1.X, q1.Y, z), p(q2.X, q2.Y, z), t * 0.9, t * 0.75, "boneWing", { line = false })
		Devil.bar(s, name, p(q2.X, q2.Y, z), p(far.X, far.Y, z), t * 0.72, t * 0.7, "boneWing", { line = false, d = 2 })
		-- the white edge, thick in its middle
		local ctrl = low * 2 - (far + other) / 2
		local last = far
		for j = 1, 4 do
			local x = j / 4
			local y = 1 - x
			local at = far * (y * y) + ctrl * (2 * x * y) + other * (x * x)
			local more = (at - last).Unit * e * 0.3
			local u, v = last - more, at + more
			Devil.bar(s, name, p(u.X, u.Y, -0.012), p(v.X, v.Y, -0.012), e * (if j == 1 or j == 4 then 0.95 else 1.4), 0.05, "glow", rim)
			last = at
		end
		local hook = w.hooks[i]
		if hook then
			local way = Vector3.new(hook[1], hook[2], 0)
			local foot = far - way.Unit * t * 0.9
			Ten.thorn(s, name, p(foot.X, foot.Y, -0.02), p(far.X + way.X, far.Y + way.Y, -0.02), t * 1.6, { "white" }, { d = w.d, shadow = false })
		end
	end
end

-- ───────────── moves, written as poses ─────────────
-- A pose names bones and how they are turned { rx, ry, rz, x =, y =, z = }. Arm, Armb, Hand, Leg, Legb without a letter mean both sides,
-- as seen from the right one. wing = { open 0 to 1, lift in degrees, sweep back in degrees }, wingL / wingR for one side alone.
-- rx: arms and legs forward, body and head back. ry: to the left. rz: arms and legs out, body to the left.
export type Pose = { [string]: any }

-- name in a pose = what stands before and after the L or R in the bone's name
local BOTH: { [string]: { string } } = { Arm = { "Arm", "" }, Armb = { "Arm", "b" }, Hand = { "Hand", "" }, Leg = { "Leg", "" }, Legb = { "Leg", "b" }, Horn = { "Horn", "" }, Tail = { "Tail", "" },
	-- Halfpast has two more pairs of arms under the first one
	Mid = { "Mid", "" }, Midb = { "Mid", "b" }, Midh = { "Mid", "h" }, Low = { "Low", "" }, Lowb = { "Low", "b" }, Lowh = { "Low", "h" } }

-- the same pose with every name for both sides written out for the left and the right one. What is said for one side alone wins
local function sides(pose: Pose): Pose
	local out: Pose = {}
	for k, v in pose do
		local both = BOTH[k]
		if both then
			for _, half in { { "L", -1 }, { "R", 1 } } do
				local side = half[2] :: number
				local name = both[1] .. (half[1] :: string) .. both[2]
				if pose[name] == nil then
					out[name] = { v[1] or 0, side * (v[2] or 0), side * (v[3] or 0), x = v.x and side * v.x, y = v.y, z = v.z }
				end
			end
		elseif k == "wing" then
			out.wingL = pose.wingL or v
			out.wingR = pose.wingR or v
		else
			out[k] = v
		end
	end
	return out
end

-- one pose on top of another: what the second names replaces what the first says
function Ten.on(base: Pose, more: Pose): Pose
	local out = sides(base)
	for k, v in sides(more) do
		out[k] = v
	end
	return out
end

-- Arms by where they point instead of by their angles. For every arm two directions as { outward, up, front }, first the upper one, then the
-- lower one, both as seen from the chest; the same numbers do for the left and the right side. A third entry turns the hand. Put on `base`:
--   Ten.aim(stand, { ArmR = { { 0.8, -0.5, 0.3 }, { 0.1, 1, 0.3 } }, Mid = { { 1, 0, 0 }, { 0, 1, 0 }, { -20, 0, 0 } } })
local LOWER: { [string]: { string } } = { Arm = { "Arm%sb", "Hand%s" }, Mid = { "Mid%sb", "Mid%sh" }, Low = { "Low%sb", "Low%sh" } }
local function towards(v: Vector3): (number, number)
	return math.deg(math.atan2(-v.Z, -v.Y)), math.deg(math.asin(math.clamp(v.X, -1, 1)))
end
function Ten.aim(base: Pose, arms: { [string]: { V } }): Pose
	local more: Pose = {}
	for name, way in arms do
		local L = string.sub(name, 4)
		local side = if L == "L" then -1 else 1
		local lower = LOWER[string.sub(name, 1, 3)]
		local u, v = way[1], way[2]
		local a, b = towards(Vector3.new(u[1], u[2], -u[3]).Unit)
		local frame = CFrame.fromEulerAnglesYXZ(math.rad(a), 0, math.rad(b))
		local a2, b2 = towards(frame:VectorToObjectSpace(Vector3.new(v[1], v[2], -v[3]).Unit))
		more[name] = { a, 0, side * b }
		more[string.format(lower[1], L)] = { a2, 0, side * b2 }
		if way[3] then
			more[string.format(lower[2], L)] = way[3]
		end
	end
	return Ten.on(base, more)
end

-- Where a thing in a hand points, whatever the arm does. arm = { "ArmR", "ArmRb", "HandR" }, bone = the thing on it, drawn upwards (+y) with
-- its edge at -x. dir and edge are { outward, up, front } as in Ten.aim, both as seen from the chest. The hand itself (claws, drawn downwards)
-- can be turned like that too: Ten.hold(pose, { "ArmL", "ArmLb" }, "HandL", dir, edge, true)
function Ten.hold(base: Pose, arm: { string }, bone: string, dir: V, edge: V, down: boolean?): Pose
	local out = sides(base)
	local side = if string.find(arm[1], "L") then -1 else 1
	local held = CFrame.new()
	for _, name in arm do
		local v = out[name]
		if v then
			held *= CFrame.fromEulerAnglesYXZ(math.rad(v[1] or 0), math.rad(v[2] or 0), math.rad(v[3] or 0))
		end
	end
	local y = Vector3.new(side * dir[1], dir[2], -dir[3]).Unit * (if down then -1 else 1)
	local x = Vector3.new(side * edge[1], edge[2], -edge[3]) * -1
	x = (x - y * x:Dot(y)).Unit
	local rx, ry, rz = (held:Inverse() * CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))):ToEulerAnglesYXZ()
	out[bone] = { math.deg(rx), math.deg(ry), math.deg(rz) }
	return out
end

-- the same turn written so that it lies nearest to `last`: a bone that goes from one to the other takes the short way
local function nearest(last: V, v: any): any
	local best, least = v, math.huge
	for _, other in { { v[1] or 0, v[2] or 0, v[3] or 0 }, { 180 - (v[1] or 0), (v[2] or 0) + 180, (v[3] or 0) + 180 } } do
		local far = 0
		for i = 1, 3 do
			other[i] -= math.round((other[i] - last[i]) / 360) * 360
			far += (other[i] - last[i]) ^ 2
		end
		if far < least - 1 then
			best, least = { other[1], other[2], other[3], x = v.x, y = v.y, z = v.z }, far
		end
	end
	return best
end

local function wingRow(w: Wing, keys: { [string]: any }, L: string, t: number, v: V, ease: string?)
	local side = if L == "L" then -1 else 1
	local open, lift, sweep = v[1] or 1, v[2] or 0, v[3] or 0
	local function put(bone: string, row: any)
		local to = keys[bone]
		if not to then
			to = {}
			keys[bone] = to
		end
		table.insert(to, row)
	end
	local shut = 1 - open
	put(w.name .. L, { t, 0, side * -sweep, side * (lift - shut * 22), e = ease })
	put(w.name .. L .. "a", { t, 0, side * -sweep * 0.4, side * (lift * 0.35 - shut * 14), e = ease })
	for i in w.tips do
		put(w.name .. L .. i, { t, 0, side * -math.max(0, shut) * (10 + 6 * i), side * (-shut * w.fold[i] + lift * 0.12 * (#w.tips - i)), e = ease })
	end
end

export type Move = {
	length: number, loop: boolean?, hold: boolean?, hit: number?, fade: number?,
	poses: { { any } }, -- { time, pose, ease }
	waves: { any }?, faces: { any }?, cues: { any }?, more: { [string]: any }?, -- more: keys that are already written out
	near: { string }?, -- bones that take the short way from pose to pose, for arms and swords that go over the head (Ten.aim, Ten.hold)
}

-- Turns poses into a clip. A bone moves through the poses that name it, at their times.
function Ten.move(s: S, name: string, w: Wing?, m: Move)
	local keys: { [string]: any } = if m.more then table.clone(m.more) else {}
	local function put(bone: string, row: any)
		local to = keys[bone]
		if not to then
			to = {}
			keys[bone] = to
		end
		table.insert(to, row)
	end
	local short: { [string]: boolean }, last: { [string]: any } = {}, {}
	for _, bone in m.near or {} do
		short[bone] = true
	end
	for _, frame in m.poses do
		local t, ease = frame[1] :: number, frame[3]
		for bone, v in sides(frame[2] :: Pose) do
			if bone == "wingL" or bone == "wingR" then
				if w then
					wingRow(w, keys, string.sub(bone, 5), t, v, ease)
				end
			else
				if short[bone] then
					v = if last[bone] then nearest(last[bone], v) else v
					last[bone] = v
				end
				put(bone, { t, v[1] or 0, v[2] or 0, v[3] or 0, x = v.x, y = v.y, z = v.z, e = ease })
			end
		end
	end
	s:clip(name, { length = m.length, loop = m.loop, hold = m.hold, hit = m.hit, fade = m.fade, keys = keys, waves = m.waves, faces = m.faces, cues = m.cues })
end

-- wing beats for a loop: amp degrees up and down, the fingers follow. period has to fit into the length of the clip
function Ten.beat(waves: { any }, w: Wing, amp: number, period: number, phase: number?): { any }
	local ph = phase or 0
	for _, half in { { "L", -1 }, { "R", 1 } } do
		local L, side = half[1] :: string, half[2] :: number
		table.insert(waves, { w.name .. L, "rz", side * amp, period, ph })
		table.insert(waves, { w.name .. L .. "a", "rz", side * amp * 0.45, period, ph - 0.07 })
		table.insert(waves, { w.name .. L, "ry", side * amp * 0.5, period, ph + 0.25 })
		for i = 1, #w.tips do
			table.insert(waves, { w.name .. L .. i, "rz", side * amp * (0.42 - 0.06 * i), period, ph - 0.12 - 0.02 * i })
		end
	end
	return waves
end

-- ───────────── what floats round them (drawn every frame, see Kit/Draw) ─────────────
local BLACK: { Color3 } = { Color3.fromHex("0B0A0E"), Color3.fromHex("060608"), Color3.fromHex("0B0A0E") }
local RIM: { Color3 } = { Color3.fromHex("DADAE3"), Color3.fromHex("F2F2F8"), Color3.fromHex("FFFFFF") }
local SOLID, ENDS = { 1, 1, 1 }, { 0, 1, 1, 0 }
local STONE, STONE2, RED = Color3.fromHex("2A2C36"), Color3.fromHex("3A3D4A"), Color3.fromHex("F0142E")
local WHITE = Color3.fromHex("E6E6EE")
local REDS: { Color3 } = { Color3.fromHex("F0142E"), Color3.fromHex("FF2B45"), Color3.fromHex("F0142E") }
local DUST: { Color3 } = { Color3.fromHex("6C6D78"), Color3.fromHex("4A4B55"), Color3.fromHex("2C2D35") }
Ten.BLACK, Ten.RIM, Ten.REDS, Ten.DUST, Ten.SOLID, Ten.ENDS = BLACK, RIM, REDS, DUST, SOLID, ENDS
Ten.RED, Ten.WHITE, Ten.STONE = RED, WHITE, STONE

-- A black tongue of fire with a white edge from a to b, w wide at its foot, always turned to who looks. bend1 and bend2 pull it aside
function Ten.flame(d: any, a: Vector3, b: Vector3, bend1: Vector3, bend2: Vector3, w: number, alpha: number, rim: number?, tip: number?)
	local way = b - a
	local r = rim or w * 0.11
	local c1, c2 = a + way * 0.36 + bend1, a + way * 0.72 + bend2
	local back = ((a + b) / 2 - d.eye.Position).Unit * 0.1
	local over = (b - c2).Unit * r * 2.6
	local end0 = tip or 0
	d:lick(a + back, c1 + back, c2 + back, b + back + over, w + r * 2.2, end0 + r * 0.7, RIM, SOLID, alpha, "hard")
	d:lick(a, c1, c2, b, w, end0, BLACK, SOLID, alpha, "ink")
end

-- A crown of black shards with white edges that stand out behind a body and keep changing: at, the middle, `right` and `up` as who looks sees
-- them. rows: { degrees from up to the right, how long, how wide at the foot }
function Ten.shards(d: any, at: Vector3, right: Vector3, up: Vector3, t: number, rows: { { number } }, period: number, alpha: number, rim: number?)
	local rand = Kit.Ease.rand
	for i, row in rows do
		if d.low and i > 4 then
			break
		end
		local own = t / period + i * 0.37
		local x, k = own % 1, math.floor(own)
		local out = math.min(1, x * 7) * (1 - math.max(0, x - 0.86) / 0.14)
		local tall = row[2] * (0.66 + 0.34 * rand(k * 3.7 + i)) * (0.5 + 0.5 * out) * (1 + 0.05 * math.sin(t * 9 + i * 2))
		local turn = math.rad(row[1] + (rand(k * 5.1 + i * 2) - 0.5) * 22)
		local dir = right * math.sin(turn) + up * math.cos(turn)
		local side = right * math.cos(turn) - up * math.sin(turn)
		local bend = side * (rand(k * 2.3 + i) - 0.5) * 0.24 * row[2]
		Ten.flame(d, at + dir * 0.3, at + dir * tall, bend, bend * 0.6, row[3], alpha, rim)
	end
end

-- Black fire that stands up round a body while it strikes: great tongues that start at its feet, bow outwards and curl over its head,
-- each with a white edge. foot: the ground under it, high: how tall the body is, grow 0 to 1.
-- One tongue: where it starts, how far out its belly is and how high, where its tip is, how wide, which way the tip curls. In heights
local TONGUES: { { number } } = {
	{ -0.14, -0.66, 0.56, -0.22, 1.66, 0.36, 0.26 },
	{ 0.12, 0.56, 0.52, 0.4, 1.4, 0.34, -0.2 },
	{ 0.02, 0.24, 0.86, 0.1, 1.84, 0.32, -0.24 },
	{ -0.1, -0.4, 0.78, -0.7, 1.42, 0.28, 0.12 },
	{ 0.1, 0.46, 0.74, 0.76, 1.2, 0.26, -0.1 },
	{ -0.18, -0.74, 0.3, -0.92, 0.96, 0.24, 0.1 },
	{ 0.18, 0.72, 0.26, 0.9, 0.82, 0.24, -0.08 },
	{ -0.04, -0.12, 0.8, -0.44, 1.78, 0.28, 0.2 },
}
function Ten.mantle(d: any, foot: Vector3, t: number, high: number, grow: number, alpha: number, rows: { { number } }?)
	if grow < 0.04 or alpha < 0.03 then
		return
	end
	local up = Vector3.yAxis
	local eye: CFrame = d.eye
	local right = Vector3.new(eye.RightVector.X, 0, eye.RightVector.Z)
	right = if right.Magnitude < 0.05 then Vector3.xAxis else right.Unit
	local away = up:Cross(right) * -1
	if away:Dot(foot - eye.Position) < 0 then
		away = -away
	end
	local rim = high * 0.017
	for i, m in rows or TONGUES do
		if d.low and i > 4 then
			break
		end
		local beat = math.sin(t * (4.6 + i * 0.5) + i * 2.1)
		local tall = grow * (0.93 + 0.07 * math.sin(t * 12 + i * 1.7))
		local base = foot + away * high * ((m[8] or 0.16) + 0.012 * i)
		local wide = high * (0.45 + 0.55 * grow)
		local function on(x: number, y: number): Vector3
			return base + right * x * wide + up * y * high * tall
		end
		local p0, belly, tip = on(m[1], 0), on(m[2] + 0.025 * beat, m[3]), on(m[4] + 0.07 * beat, m[5])
		local way = (up * (m[5] - m[3]) + right * (m[4] - m[1]) * 0.5) * high * tall
		local a1, a2 = p0 + right * (m[2] - m[1]) * wide * 0.72 + up * m[3] * high * tall * 0.12, belly - way * 0.24
		local b1, b2 = belly + way * 0.42, tip - way * 0.26 + right * m[7] * wide
		local w = m[6] * high * (0.5 + 0.5 * grow)
		local back, near = away * 0.12, away * -0.05
		local over = (tip - b2).Unit * rim * 2.4
		d:lick(p0 + back, a1 + back, a2 + back, belly + back, w * 0.3 + rim * 2, w + rim * 2, RIM, SOLID, alpha, "hard")
		d:lick(belly + back, b1 + back, b2 + back, tip + over + back, w + rim * 2, rim * 0.5, RIM, SOLID, alpha, "hard")
		d:lick(p0, a1, a2, belly, w * 0.3, w, BLACK, SOLID, alpha, "ink")
		d:lick(belly - way * 0.05 + near, b1 + near, b2 + near, tip + near, w * 0.99, 0, BLACK, SOLID, alpha, "ink")
	end
end

-- one small flame like an S, pointed at both ends: thick in its lower third
function Ten.wisp(d: any, foot: Vector3, up: Vector3, right: Vector3, sway: number, alpha: number, rim: number)
	local belly = foot + up * 0.62 + right * 0.3
	local tip = foot + up * 2.1 + right * (0.34 + sway)
	local wide = right.Magnitude * 0.46
	Ten.flame(d, belly + up * 0.05, foot, up * -0.02 + right * 0.1, right * 0.12, wide, alpha, rim)
	Ten.flame(d, belly - up * 0.05, tip, right * -0.02 + up * 0.02, right * (-0.62 + sway), wide, alpha, rim)
end

-- Small black flames that come loose and drift up, bent like an S. at: the ground under it, near and far from its middle
function Ten.wisps(d: any, at: CFrame, t: number, o: { n: number, near: number, far: number, low: number, high: number, size: number, period: number?, seed: number?, alpha: number? })
	local seed, period = o.seed or 1, o.period or 2.2
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local own = t / period + i * 0.618
		local x, k = own % 1, math.floor(own)
		local r1, r2 = Kit.Ease.rand(k * 3.1 + i + seed), Kit.Ease.rand(k * 5.3 + i * 2 + seed)
		local turn = r1 * math.pi * 2
		local far = o.near + (o.far - o.near) * r2
		local rise = o.low + (o.high - o.low) * x
		local size = o.size * (0.7 + 0.6 * r2) * math.min(1, x * 5) * math.min(1, (1 - x) * 3)
		if size > 0.03 then
			local foot = (at * CFrame.new(math.cos(turn) * far, rise, math.sin(turn) * far)).Position
			local right = d.eye.RightVector * (if i % 2 == 0 then 1 else -1)
			local sway = math.sin(t * 5 + i * 2) * 0.12
			Ten.wisp(d, foot, Vector3.yAxis * size, right * size, sway, o.alpha or 1, size * 0.07)
		end
	end
end

-- Broken stones with flat faces that circle round a place. Every second one has a red edge. rise 0 to 1: how far they are up.
-- front 0 to 1: how large those are that pass in front, for a moment when nothing may hide the body
export type Stones = { n: number, near: number, far: number, low: number, high: number, size: number, seed: number?, spin: number?, rise: number?, red: number?, dark: Color3?, light: Color3?, edge: Color3?, front: number? }
function Ten.stone(d: any, cf: CFrame, size: number, edge: Color3?, dark: Color3?, light: Color3?)
	local a, b = dark or STONE, light or STONE2
	d:box(cf, Vector3.new(size, size * 0.74, size * 0.86), a, 1, "smooth")
	d:box(cf * CFrame.Angles(0.7, 0.5, 0.75), Vector3.new(size * 0.84, size * 0.8, size * 0.8), b, 1, "smooth")
	if edge and not d.low then
		-- a red copy behind it, a little larger, shows as a rim
		local push = (cf.Position - d.eye.Position).Unit * size * 0.72
		d:box(cf + push, Vector3.new(size, size * 0.74, size * 0.86) * 1.05, edge, 1, "neon")
		d:box(cf * CFrame.Angles(0.7, 0.5, 0.75) + push, Vector3.new(size * 0.84, size * 0.8, size * 0.8) * 1.05, edge, 1, "neon")
	end
end
function Ten.stones(d: any, at: CFrame, t: number, o: Stones)
	local seed, up = o.seed or 1, o.rise or 1
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, c = Kit.Ease.rand(i * 7 + seed), Kit.Ease.rand(i * 13 + seed), Kit.Ease.rand(i * 29 + seed)
		local turn = (i / o.n + a * 0.09) * math.pi * 2 + t * (o.spin or 0.5)
		local far = o.near + (o.far - o.near) * b
		local own = math.clamp(up * 1.4 - a * 0.4, 0, 1)
		if own > 0.02 then
			local high = o.low + (o.high - o.low) * c + math.sin(t * (0.9 + 0.5 * a) + i * 2) * 0.16 * o.size
			local size = o.size * (0.4 + 0.75 * Kit.Ease.rand(i * 3.7 + seed)) * own
			if o.front then
				size *= 1 - (1 - o.front) * math.clamp(0.4 - math.sin(turn) * 2.4, 0, 1)
				if size < 0.03 then
					continue
				end
			end
			local cf = at * CFrame.new(math.cos(turn) * far, high * own, math.sin(turn) * far) * CFrame.Angles(t * (0.3 + 0.5 * a) + i, t * (0.4 - 0.6 * b) + i * 2, i)
			Ten.stone(d, cf, size, if i % 2 == 0 then o.edge or RED else nil, o.dark, o.light)
		end
	end
end

-- White dashes that fly out from a place, or into it (phase running backwards), always turned to who looks. r0: where they begin
function Ten.rays(d: any, at: Vector3, r0: number, long: number, n: number, turn: number, phase: number, w: number, alpha: number, colors: { Color3 }?)
	local x, y = d.eye.RightVector, d.eye.UpVector
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a = turn + i / n * math.pi * 2 + Kit.Ease.rand(i * 3.3) * 0.5
		local dir = x * math.cos(a) + y * math.sin(a)
		local own = (phase + Kit.Ease.rand(i * 7.1)) % 1
		local p = at + dir * (r0 + long * 1.6 * own)
		local q = p + dir * long * (0.5 + 0.5 * Kit.Ease.rand(i * 5.7))
		d:lick(p, p:Lerp(q, 0.33), p:Lerp(q, 0.66), q, w, 0, colors or RIM, SOLID, alpha * math.sin(own * math.pi), "hard")
	end
end

-- Red cracks that run out over the ground like roots. open 0 to 1: how far they have come. lit: how bright
function Ten.roots(d: any, at: Vector3, radius: number, n: number, open: number, w: number, alpha: number, seed: number, color: Color3?)
	local rand = Kit.Ease.rand
	local paint = color or RED
	local thin = paint:Lerp(BLACK[1], 0.3)
	local function way(turn: number): Vector3
		return Vector3.new(math.cos(turn), 0, math.sin(turn))
	end
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local turn = (i + rand(i * 3 + seed) * 0.7) / n * math.pi * 2
		local far = radius * (0.55 + 0.55 * rand(i * 5 + seed))
		local last = at + way(turn) * radius * 0.05
		for k = 1, 5 do
			local y = open * 5 - (k - 1)
			if y <= 0 then
				break
			end
			turn += (rand(i * 7 + k * 3 + seed) - 0.5) * 0.62
			local spot = last + way(turn) * far * (0.25 - 0.018 * k)
			local wide = w * (1.3 - 0.23 * k)
			d:beam(last, last:Lerp(spot, math.min(1, y)), wide, paint, alpha, "neon")
			if k > 1 and k < 5 and y > 1 and not (d.low and k ~= 2) then
				-- it forks, and the fork bends back
				local side = if (i + k) % 2 == 0 then 1 else -1
				local off, long = turn + side * (0.5 + 0.4 * rand(i * 11 + k + seed)), far * (0.26 - 0.035 * k)
				local mid = spot + way(off) * long * 0.6 * math.min(1, (y - 1) * 2)
				d:beam(spot, mid, wide * 0.62, thin, alpha, "neon")
				if y > 1.5 then
					d:beam(mid, mid + way(off - side * 0.55) * long * 0.6 * math.min(1, (y - 1.5) * 2), wide * 0.34, thin, alpha, "neon")
				end
			end
			last = spot
		end
	end
end

-- Broken plates of the ground that stand up round a place and lean outwards. rise 0 to 1
function Ten.plates(d: any, at: Vector3, radius: number, n: number, rise: number, size: number, seed: number, lean: number?, dark: Color3?, light: Color3?)
	local rand = Kit.Ease.rand
	for i = 1, if d.low then math.ceil(n * 0.6) else n do
		local a, b, c = rand(i * 3 + seed), rand(i * 7 + seed), rand(i * 11 + seed)
		local own = math.clamp(rise * 1.3 - c * 0.3, 0, 1)
		if own > 0.02 then
			local turn = (i + a * 0.6) / n * math.pi * 2
			local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
			local w = size * (0.75 + 0.7 * b)
			local cf = CFrame.lookAt(at + out * radius * (0.7 + 0.45 * c), at + out * radius * 3)
				* CFrame.new(0, w * 0.3 * own - (1 - own) * w * 0.7, 0)
				* CFrame.Angles(math.rad((lean or 46) * own * (0.6 + 0.7 * a)), 0, (a - 0.5) * 0.9)
			d:box(cf, Vector3.new(w * 1.1, size * 0.34, w), if i % 2 == 0 then dark or STONE else light or STONE2, 1, "slate")
			d:box(cf * CFrame.new(w * 0.22, -size * 0.12, w * 0.12) * CFrame.Angles(0.1, 0.7, 0.2), Vector3.new(w * 0.7, size * 0.4, w * 0.7), if i % 2 == 0 then light or STONE2 else dark or STONE, 1, "slate")
		end
	end
end

-- Something far too heavy has hit the ground here t seconds ago: a white star, a ring of light, a red ring inside it, plates and
-- rubble, red cracks. size 1 is as wide as a small house. stay: how long the broken ground remains
function Ten.crash(d: any, at: Vector3, t: number, o: { size: number, seed: number, stay: number, low: boolean? }, alpha: number)
	local Ease, k = Kit.Ease, o.size
	local up = at + Vector3.yAxis * 0.06
	if t < 0.2 then
		local x = t / 0.2
		for i = 1, if d.low then 6 else 11 do
			local turn, tilt = (i / 11 + Ease.rand(i + o.seed) * 0.05) * math.pi * 2, 0.25 + 1.0 * Ease.rand(i * 3 + o.seed)
			local dir = Vector3.new(math.cos(turn) * math.cos(tilt), math.sin(tilt), math.sin(turn) * math.cos(tilt))
			local long = k * (1.6 + 1.9 * Ease.rand(i * 5 + o.seed)) * Ease.outQuint(math.min(1, x * 2.4))
			d:lick(up, up + dir * long * 0.33, up + dir * long * 0.66, up + dir * long, k * 0.62 * (1 - x), 0, RIM, SOLID, (1 - x * x) * alpha, "hard")
		end
		d:ball(up + Vector3.yAxis * k * 0.2, Vector3.new(1.7, 1.1, 1.7) * k * (0.6 + 0.8 * x), WHITE, (1 - x) * 0.85 * alpha)
	end
	if t < 0.62 then
		local x = t / 0.62
		local r = k * (0.7 + 4.2 * Ease.outCubic(x))
		d:ring(up, r, k * 0.75 * (1 - x) + 0.05, WHITE, (1 - x) * 0.32 * alpha)
		d:ring(up + Vector3.yAxis * 0.03, r, k * 0.13 * (1 - x) + 0.03, WHITE, (1 - x * x) * alpha)
	end
	if t < 0.95 then
		local x = t / 0.95
		d:ring(up + Vector3.yAxis * 0.02, k * (0.5 + 2.4 * Ease.outCubic(x)), k * 0.09 * (1 - x) + 0.03, RED, (1 - x) * alpha)
	end
	local left = 1 - Ease.at(t, o.stay - 0.5, o.stay)
	Ten.roots(d, up, k * 2.6, 8, Ease.outCubic(Ease.at(t, 0.02, 0.3)), k * 0.06, left * alpha, o.seed)
	Ten.plates(d, at, k * 0.8, 8, Ease.back(Ease.at(t, 0, 0.16)) * Ease.smooth(left), k * 0.62, o.seed)
	d:sparks(up, t, { n = 16, seed = o.seed, color = STONE2, color2 = STONE, speed = 9 * math.sqrt(k), spread = 0.7, gravity = 26, size = 0.24 * k, life = 0.9, kind = "box", mat = "smooth" })
	if t < 0.12 then
		d:emit("dust", up, Vector3.new(k * 2, 0.4, k * 2), k * 0.5, 0.9 * alpha, DUST)
	end
end

return Ten
