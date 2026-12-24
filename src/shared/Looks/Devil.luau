--!strict
-- What every devil is made of, Kid and Adult: blocks with cut edges, raised pale marks, heavy horns in segments, hair cut like
-- paper, angular wings with a glowing edge; and round it broken rocks, rings of light and burst ground.
-- Points are { x, y, z } on a bone; side is -1 or 1 from s:mirror. The shapes are shared, every devil brings its own drawing.
local Kit = require(script.Parent.Parent.Kit)
local Ease = Kit.Ease

type V = { number }
type S = Kit.Builder
local Devil = {}

local function vec(p: V): Vector3
	return Vector3.new(p[1], p[2], p[3])
end
local function list(v: Vector3): V
	return { v.X, v.Y, v.Z }
end

-- how a long thing lies: its y runs along dir, its flat side (z) looks to face
function Devil.lay(dir: V, face: V, roll: number?): V
	local y = vec(dir).Unit
	local x = y:Cross(vec(face))
	x = if x.Magnitude < 0.01 then y:Cross(Vector3.new(1, 0.1, 0)).Unit else x.Unit
	local cf = CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y)) * CFrame.Angles(0, math.rad(roll or 0), 0)
	local rx, ry, rz = cf:ToEulerAnglesYXZ()
	return { math.deg(rx), math.deg(ry), math.deg(rz) }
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

-- a thin pointed bar from a to b
function Devil.needle(s: S, bone: string, a: V, b: V, thick: number, color: string, o: any?)
	local p, q = vec(a), vec(b)
	local way = q - p
	s:ball(bone, { thick, way.Magnitude * 1.06, thick }, list((p + q) / 2), color, with(o, { rot = Devil.lay(list(way), { 0, 0, -1 }) }))
end

-- a straight bar with square edges, for seams and rims that glow
function Devil.bar(s: S, bone: string, a: V, b: V, wide: number, thick: number, color: string, o: any?, face: V?)
	local p, q = vec(a), vec(b)
	local way = q - p
	s:box(bone, { wide, way.Magnitude, thick }, list((p + q) / 2), color, with(o, { rot = Devil.lay(list(way), face or { 0, 0, -1 }) }))
end

-- a line of bars through some points, each a little thinner
function Devil.line(s: S, bone: string, points: { V }, w0: number, w1: number, thick: number, color: string, o: any?, face: V?)
	for i = 1, #points - 1 do
		Devil.bar(s, bone, points[i], points[i + 1], w0 + (w1 - w0) * (i - 1) / math.max(1, #points - 2), thick, color, o, face)
	end
end

-- A sharp cut piece, one part: a straight edge from a to its point, wide at a toward b. Locks of hair, claws, blades, marks.
function Devil.cut(s: S, bone: string, a: V, b: V, tip: V, thick: number, color: string, o: any?)
	local p, q = vec(a), vec(tip)
	local z = p - q
	local long = z.Magnitude
	z = z.Unit
	local up = vec(b) - p
	up = up - z * up:Dot(z)
	local wide = up.Magnitude
	local y = up.Unit
	-- a ramp is tall at its back: the back lies at a, the foot of the slope is the point
	local mid = (p + q) / 2 + y * wide / 2
	local rx, ry, rz = CFrame.fromMatrix(Vector3.zero, y:Cross(z), y, z):ToEulerAnglesYXZ()
	s:wedge(bone, { thick, wide, long }, list(mid), color, with(o, { rot = { math.deg(rx), math.deg(ry), math.deg(rz) } }))
end

-- a raised stroke like one of a wide pen: wide at a, a point at b. face: where the surface looks that it lies on
function Devil.stroke(s: S, bone: string, a: V, b: V, wide: number, color: string, o: any?, face: V?, thick: number?)
	local p, q = vec(a), vec(b)
	local across = (q - p).Unit:Cross(vec(face or { 0, 0, -1 })).Unit * wide / 2
	Devil.cut(s, bone, list(p + across), list(p - across), b, thick or 0.12, color, o)
end

-- a mark like a V: its low point, how far its arms reach to the side and up, and how thick it is in the middle
function Devil.vee(s: S, bone: string, low: V, reach: number, rise: number, band: number, color: string, o: any?, right: V?, thick: number?)
	local r = vec(right or { 1, 0, 0 })
	local p = vec(low)
	for side = -1, 1, 2 do
		Devil.cut(s, bone, low, list(p + Vector3.yAxis * band), list(p + r * side * reach + Vector3.yAxis * rise), thick or 0.12, color, o)
	end
end

-- a block whose upright edges are cut off, two parts
function Devil.block(s: S, bone: string, size: V, at: V, color: string, cut: number, o: any?)
	s:box(bone, { size[1], size[2], size[3] - 2 * cut }, at, color, o)
	s:box(bone, { size[1] - 2 * cut, size[2] - cut * 0.6, size[3] }, at, color, o)
end

-- places along a spline, the same distance from each other: middle, direction, thickness, gap
function Devil.spline(points: { V }, n: number): ({ { at: Vector3, up: Vector3, d: number } }, number)
	local function at(i: number): (Vector3, number)
		local p = points[math.clamp(i, 1, #points)]
		return vec(p), p[4]
	end
	local spots, thick, far = {}, {}, { 0 }
	for k = 0, (#points - 1) * 12 do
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
	local gap, k, out = far[#far] / n, 1, {}
	for i = 1, n do
		local want = (i - 0.5) * gap
		while k < #far - 1 and far[k + 1] < want do
			k += 1
		end
		local x = (want - far[k]) / math.max(1e-4, far[k + 1] - far[k])
		out[i] = { at = spots[k]:Lerp(spots[k + 1], x), up = (spots[math.min(#spots, k + 4)] - spots[math.max(1, k - 3)]).Unit, d = thick[k] + (thick[k + 1] - thick[k]) * x }
	end
	return out, gap
end

-- A heavy horn in segments, each one a step thinner, with a seam that glows between some of them.
-- points = { { x, y, z, thickness }, ... } for the right side. o.seam colour, o.seams = which segments have one, o.roll turns the edges
function Devil.horn(s: S, bone: string, side: number, points: { V }, n: number, color: string, tip: string, o: any?)
	local own: any = o or {}
	local mine = {}
	for i, p in points do
		mine[i] = { side * p[1], p[2], p[3], p[4] }
	end
	local spots, gap = Devil.spline(mine, n)
	for i, p in spots do
		local rot = Devil.lay(list(p.up), { 0, 0, -1 }, own.roll or 0)
		local last = i == n
		if last then
			local a, b = p.at - p.up * gap * 0.55, p.at + p.up * gap * 0.75
			local x = p.up:Cross(Vector3.zAxis).Unit * p.d * 0.62
			s:tri(bone, list(a + x), list(a - x), list(b), p.d * 0.9, tip, { mat = own.tipMat, d = own.d })
		else
			s:box(bone, { p.d, gap * 0.62, p.d }, list(p.at - p.up * gap * 0.2), color, { rot = rot, d = own.d })
			s:box(bone, { p.d * 0.86, gap * 0.6, p.d * 0.86 }, list(p.at + p.up * gap * 0.24), color, { rot = rot, d = math.max(own.d or 1, 2) })
			if own.seam and i > 1 and i % 2 == (own.odd or 0) then
				s:box(bone, { p.d * 1.05, 0.07, p.d * 1.05 }, list(p.at - p.up * gap * 0.5), own.seam, { rot = rot, mat = "neon", shadow = false, line = false, d = 2 })
			end
		end
	end
end

-- ───────────── wings ─────────────
export type Wing = {
	name: string, -- "Wing", or "Low" for a second pair
	root: V, arm: V, fore: V, -- on the bone it grows from, then from joint to joint
	fingers: { { any } }, -- { angle folded, angle open, length, how far it turns back when folded }, the outermost first. 0 hangs down, 90 points out
	web: number, -- degrees of skin inside of every finger
	bay: number?, -- how deep the skin is cut between two fingers, 1 not at all
	bone: string, skin: string, fold: string, rim: string, -- colours: bars, skin, every second fold of the skin, the glowing edge
	thick: number, edge: number, open: V?, -- turn of arm, of fore, and how far the whole wing sweeps back, when it is open
	d: number?, a: number?, mat: string?,
}

-- an angular wing with bones <name><L>, <name><L>a and <name><L>1, 2, 3 ... Without shapes (bare) it only makes the bones.
function Devil.wing(s: S, from: string, side: number, L: string, w: Wing, bare: boolean?)
	local a = w.name .. L
	local b = a .. "a"
	s:bone(a, from, { side * w.root[1], w.root[2], w.root[3] })
	s:bone(b, a, { side * w.arm[1], w.arm[2], w.arm[3] })
	if bare then
		for i in w.fingers do
			s:bone(a .. i, b, { side * w.fore[1], w.fore[2], w.fore[3] + 0.06 * i })
		end
		return
	end
	local t, e = w.thick, w.edge
	local glow: any = { mat = "neon", shadow = false, line = false, d = w.d }
	local function out(p: V, q: V, far: number): (V, V) -- a line beside the bar, on its outer side
		local way = vec(q) - vec(p)
		local n = Vector3.new(-way.Y, way.X, 0).Unit * far * -side
		return list(vec(p) + n), list(vec(q) + n)
	end
	local arm, fore = { side * w.arm[1], w.arm[2], w.arm[3] }, { side * w.fore[1], w.fore[2], w.fore[3] }
	Devil.bar(s, a, { 0, 0, 0 }, arm, t * 1.25, t * 1.1, w.bone)
	Devil.bar(s, b, { 0, 0, 0 }, fore, t, t * 0.95, w.bone)
	local p, q = out({ 0, 0, 0 }, arm, t * 0.66)
	Devil.bar(s, a, p, q, e, e, w.rim, glow)
	p, q = out({ 0, 0, 0 }, fore, t * 0.54)
	Devil.bar(s, b, p, q, e, e, w.rim, glow)
	-- the thumb is a hook
	local up = vec(fore)
	Devil.cut(s, b, list(up + Vector3.new(-side * t * 0.8, -t * 0.5, 0)), list(up + Vector3.new(side * t * 0.8, -t * 0.5, 0)), list(up + Vector3.new(-side * t * 0.9, t * 2.8, -t * 0.4)), t * 0.85, w.bone)
	for i, f in w.fingers do
		local name = a .. i
		s:bone(name, b, { side * w.fore[1], w.fore[2], w.fore[3] + 0.06 * i })
		local long: number = f[3]
		local inner: number = if w.fingers[i + 1] then w.fingers[i + 1][3] else long * 0.78
		local turn, bay = math.rad(w.web), w.bay or 0.74
		local low, z = { 0, -long, 0.05 }, 0.05
		local mid: V = { -side * math.sin(turn * 0.5) * long * bay, -math.cos(turn * 0.5) * long * bay, z }
		local far: V = { -side * math.sin(turn) * inner * 0.985, -math.cos(turn) * inner * 0.985, z }
		s:tri(name, { 0, 0.05, z }, { 0, -long * 0.985, z }, mid, 0.1, w.skin, { a = w.a, mat = w.mat, d = w.d })
		s:tri(name, { 0, 0.05, z }, mid, far, 0.1, w.fold, { a = w.a, mat = w.mat, d = w.d })
		Devil.cut(s, name, { 0, 0.1, -0.02 }, { -side * t * 0.8, 0.1, -0.02 }, low, t * 0.62, w.bone, { d = w.d })
		Devil.bar(s, name, low, mid, e, e, w.rim, glow)
		Devil.bar(s, name, mid, far, e, e, w.rim, glow)
		if i == 1 then
			Devil.bar(s, name, { side * t * 0.5, 0.05, 0 }, { side * 0.02, -long * 1.01, 0.05 }, e, e, w.rim, glow)
		end
	end
end

-- keys for both wings: rows of { time, open 0 to 1 (more is thrown back), lift in degrees, sweep in degrees (forward is less), e = }
function Devil.wings(keys: { [string]: any }, w: Wing, rows: { { [any]: any } }): { [string]: any }
	local open = w.open or { -6, -10, 14 }
	for _, half in { { "L", -1 }, { "R", 1 } } do
		local L, side = half[1] :: string, half[2] :: number
		local arm, fore = {}, {}
		for k, r in rows do
			local x, lift, sweep = r[2] or 0, r[3] or 0, r[4] or 0
			arm[k] = { r[1], 0, side * -(open[3] * x + sweep), side * (open[1] * x + lift), e = r.e }
			fore[k] = { r[1], 0, 0, side * open[2] * x, e = r.e }
		end
		keys[w.name .. L], keys[w.name .. L .. "a"] = arm, fore
		for i, f in w.fingers do
			local out = {}
			local back: number = f[4] or 58
			for k, r in rows do
				local x = r[2] or 0
				local shut = math.clamp(x, 0, 1)
				-- where it should point, less what the arm has turned already
				local want = f[1] + (f[2] - f[1]) * x
				out[k] = { r[1] + (if k > 1 and k < #rows then i * 0.016 else 0), 0, side * -back * (1 - shut) ^ 1.3, side * (want - (open[1] + open[2]) * x), e = r.e }
			end
			keys[w.name .. L .. i] = out
		end
	end
	return keys
end

-- wing beats for a clip that lasts: up and down, the fingers a little behind. n beats need a period that fits the clip
function Devil.beat(waves: { any }, w: Wing, amp: number, period: number, phase: number?): { any }
	local ph = phase or 0
	for _, half in { { "L", -1 }, { "R", 1 } } do
		local L, side = half[1] :: string, half[2] :: number
		table.insert(waves, { w.name .. L, "rz", side * amp, period, ph })
		table.insert(waves, { w.name .. L .. "a", "rz", side * amp * 0.5, period, ph - 0.08 })
		table.insert(waves, { w.name .. L, "ry", side * amp * 0.5, period, ph + 0.25 })
		for i = 1, #w.fingers do
			table.insert(waves, { w.name .. L .. i, "rz", side * amp * (0.3 + 0.12 * i), period, ph - 0.14 - 0.03 * i })
		end
	end
	return waves
end

-- ───────────── what floats round it ─────────────
local ROUND = 0.5523 -- how far a curve has to bend to be a quarter of a circle
local FADES: { { number } } = { { 0.95, 0.8 }, { 0.8, 0.5 }, { 0.5, 0.22 }, { 0.22, 0 } }

-- A ring of light that leans and turns, brightest at its head, like the path of something fast: a broad glow, a hard line in it and
-- a second thin line beside it. colors: one table kept for good.
function Devil.halo(d: any, cf: CFrame, radius: number, turn: number, wide: number, colors: { Color3 }, alpha: number, quarters: number?)
	local function round(r: number, from: number, w: number, look: string, a0: number, many: number)
		for i = 1, many do
			local a = from - (i - 1) * math.pi / 2
			local b = a - math.pi / 2
			local p, q = Vector3.new(math.cos(a), 0, math.sin(a)) * r, Vector3.new(math.cos(b), 0, math.sin(b)) * r
			local u, v = Vector3.new(math.sin(a), 0, -math.cos(a)) * r * ROUND, Vector3.new(-math.sin(b), 0, math.cos(b)) * r * ROUND
			d:lick(cf * p, cf * (p + u), cf * (q + v), cf * q, w * (1 - (i - 1) * 0.2), w * (1 - i * 0.2), colors, FADES[i], a0, look)
		end
	end
	local many = quarters or 4
	round(radius, turn, wide, "soft", alpha * 0.75, many)
	if not d.low then
		round(radius, turn, wide * 0.24, "hard", alpha, many)
		round(radius * 1.05, turn - 0.5, wide * 0.1, "hard", alpha * 0.8, math.min(many, 3))
	end
end

local BEHIND = { 0, 1, 1, 0 }
-- The air goes dark behind it, so it stands out from everything: a broad shadow and black smoke that rolls up at its back, always on
-- the side away from who looks. at: its middle, tall and wide in studs. colors: one table kept for good, near black
function Devil.gloom(d: any, at: Vector3, tall: number, wide: number, colors: { Color3 }, alpha: number)
	local away = at - d.eye.Position
	away = Vector3.new(away.X, 0, away.Z)
	local flat = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
	-- the picture on a ribbon is strong only in its middle, so it is much wider than what one sees
	for i = 1, if d.low then 1 else 2 do
		local back = at + flat * wide * (0.2 + 0.14 * i)
		local a, b = back - Vector3.yAxis * tall * (0.95 - 0.2 * i), back + Vector3.yAxis * tall * (1.0 + 0.15 * i)
		d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, wide * (2.3 - 0.5 * i), wide * (1.9 - 0.4 * i), colors, BEHIND, alpha, "dark")
	end
	local back = at + flat * wide * 0.34 - Vector3.yAxis * tall * 0.34
	d:emit("soot", CFrame.lookAt(back, back + flat), Vector3.new(wide * 1.15, tall * 0.35, wide * 0.1), tall * 0.17, 1.5 * alpha, colors)
end

local UPWARD = { 0.9, 0.35, 0 }
-- Light that stands up out of broken ground, in thin shafts that waver. n shafts on a circle
function Devil.shafts(d: any, at: Vector3, t: number, radius: number, high: number, n: number, colors: { Color3 }, alpha: number, seed: number)
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a, b = Ease.rand(i * 5 + seed), Ease.rand(i * 9 + seed)
		local turn = (i / n + a * 0.06) * math.pi * 2
		local way = Vector3.new(math.cos(turn), 0, math.sin(turn))
		local foot = at + way * radius * (0.55 + 0.5 * b)
		local top = foot + way * high * 0.22 + Vector3.yAxis * high * (0.55 + 0.6 * a) * (0.85 + 0.15 * math.sin(t * 3 + i * 2))
		d:lick(foot, foot:Lerp(top, 0.33), foot:Lerp(top, 0.66), top, radius * 0.24, radius * 0.42, colors, UPWARD, alpha * (0.55 + 0.45 * math.sin(t * (2 + b) + i)), "soft")
	end
end

export type Rocks = { n: number, near: number, far: number, low: number, high: number, size: number, dark: Color3, glow: Color3, seed: number?, rise: number?, spin: number?, mat: string? }
-- Broken rocks that hang in the air, each with a crack that glows. at: the ground under it. rise 0 to 1: how far they have come up
function Devil.rocks(d: any, at: CFrame, t: number, o: Rocks)
	local seed, up = o.seed or 1, o.rise or 1
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, c = Ease.rand(i * 7 + seed), Ease.rand(i * 13 + seed), Ease.rand(i * 29 + seed)
		local turn = (i / o.n + a * 0.08) * math.pi * 2 + t * (o.spin or 0.12) * (0.7 + 0.6 * c)
		local far = o.near + (o.far - o.near) * b
		local high = o.low + (o.high - o.low) * ((i * 0.618) % 1) + math.sin(t * (0.7 + 0.5 * a) + i * 2) * 0.22 * o.size
		local own = Ease.back(math.clamp(up * 1.5 - a * 0.5, 0, 1))
		if own > 0.02 then
			local size = o.size * (0.45 + 0.85 * c)
			local cf = at * CFrame.new(math.cos(turn) * far, high * own, math.sin(turn) * far) * CFrame.Angles(t * (0.2 + 0.4 * a) + i, t * (0.3 - 0.5 * b) + i * 2, i)
			d:box(cf, Vector3.new(size, size * (0.75 + 0.4 * b), size * 0.85) * math.min(1, own), o.dark, 1, o.mat or "slate")
			if size > o.size * 0.62 then
				d:box(cf * CFrame.new(size * 0.12, 0, 0) * CFrame.Angles(0, 0, 0.4), Vector3.new(size * 0.09, size * 0.95, size * 0.88), o.glow, 0.75 + 0.25 * math.sin(t * 2 + i), "neon")
			end
		end
	end
end

export type Slabs = { dark: Color3, glow: Color3, hot: Color3, seed: number?, mat: string? }
-- Three rings of slabs, flat in the middle and pushed up at the rim: { how many, how far out, long, wide, tilt, how high }
local RINGS = { { 5, 0.3, 0.34, 0.36, 3, 0 }, { 9, 0.63, 0.32, 0.38, 9, 0.01 }, { 12, 0.95, 0.3, 0.32, 27, 0.07 } }
-- The floor under it is broken into slabs, and it burns below: light in every gap. radius in studs, open 0 to 1
function Devil.slabs(d: any, at: CFrame, t: number, radius: number, open: number, o: Slabs)
	if open <= 0.02 then
		return
	end
	local seed = o.seed or 1
	local beat = 0.85 + 0.15 * math.sin(t * 2.2)
	d:disc(at * CFrame.new(0, 0.05, 0), radius * 0.8 * math.min(1, open * 1.3), o.glow, 0.95 * beat)
	if not d.low then
		d:disc(at * CFrame.new(0, 0.08, 0), radius * 0.55 * open, o.hot, 0.55 * beat)
	end
	for k, ring in RINGS do
		if not (d.low and k == 2) then
			for i = 1, ring[1] do
				local a, b, c = Ease.rand(i * 11 + seed + k * 31), Ease.rand(i * 17 + seed + k * 7), Ease.rand(i * 23 + seed + k * 3)
				local up = Ease.outCubic(math.clamp(open * 1.5 - 0.3 * c - 0.1 * k, 0, 1))
				local turn = (i / ring[1] + (a - 0.5) * 0.02 + k * 0.37) * 360
				local long, wide = radius * ring[3] * (0.88 + 0.2 * a), radius * ring[4] * (0.88 + 0.22 * c)
				local thick = radius * 0.075 * (0.8 + 0.6 * b)
				-- the outer edge is lifted, the inner one hangs over the light
				local cf = at * CFrame.Angles(0, math.rad(-turn), 0) * CFrame.new(radius * ring[2], 0.1 + (ring[6] + 0.03 * b) * radius * up + (if k == 3 then 0.06 * radius * up else 0), 0)
					* CFrame.Angles(math.rad((a - 0.5) * ring[5] * 1.3 * up), math.rad((c - 0.5) * 22), math.rad(ring[5] * (0.6 + 0.8 * b) * up))
				d:box(cf, Vector3.new(long, thick, wide), o.dark, 1, o.mat or "slate")
			end
		end
	end
end

-- ───────────── windows onto the night ─────────────
export type Night = { pane: Color3, glow: { Color3 }, frame: Color3, star: Color3, seed: number?, stars: number?, edge: number?, deep: number?, bare: boolean? }
local THICK_IN_MIDDLE = { 0, 1, 1, 0 }
-- Not a picture but a hole: the stars behind it move when you walk past, because they are far away. cf: its middle, x to the side,
-- y up. alpha also closes it. Costs about 8 + stars pieces.
function Devil.window(d: any, cf: CFrame, wide: number, high: number, t: number, alpha: number, o: Night)
	if wide < 0.1 or high < 0.1 or alpha <= 0.02 then
		return
	end
	local seed, small = o.seed or 1, math.min(wide, high)
	local e = (o.edge or 0.06) * small
	d:box(cf, Vector3.new(wide, high, math.min(0.16, small * 0.03)), o.pane, alpha, "neon")
	local eye = cf:PointToObjectSpace(d.eye.Position)
	local face = if eye.Z < 0 then -1 else 1
	local off = face * (math.min(0.16, small * 0.03) * 0.5 + 0.03)
	local far = math.max(math.abs(eye.Z), 1)
	-- light that drifts across it, slowly
	if small > 1.2 then
		for i = 1, if d.low then 1 else 2 do
			local lean = 0.7 + i * 1.5 + 0.12 * math.sin(t * 0.3 + i + seed)
			local dir = Vector3.new(math.cos(lean), math.sin(lean), 0) * small * 0.42
			local mid = Vector3.new((Ease.rand(seed + i * 3) - 0.5) * wide * 0.3, (Ease.rand(seed + i * 7) - 0.5) * high * 0.3, off)
			local bend = Vector3.new(-dir.Y, dir.X, 0) * 0.25
			d:lick(cf * (mid - dir), cf * (mid - dir * 0.33 + bend), cf * (mid + dir * 0.33 - bend), cf * (mid + dir), small * 0.5, small * 0.5, o.glow, THICK_IN_MIDDLE, 0.75 * alpha, "soft")
		end
	end
	local n = o.stars or 9
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a, b, c = Ease.rand(seed + i * 7.3), Ease.rand(seed + i * 3.1), Ease.rand(seed + i * 11.7)
		local deep = (o.deep or 2) * small * (0.4 + 2.6 * c)
		local k = deep / (far + deep)
		local x = (a + k * eye.X / wide) % 1 - 0.5
		local y = (b + k * eye.Y / high) % 1 - 0.5
		local size = small * (0.016 + 0.03 * c * c) * (0.8 + 0.3 * math.sin(t * (1.5 + 3 * a) + i))
		d:ball(cf * Vector3.new(x * wide * 0.94, y * high * 0.94, off), size, o.star, alpha)
	end
	if not o.bare then
		d:box(cf * CFrame.new(0, high / 2 + e / 2, 0), Vector3.new(wide + e * 2, e, e * 1.3), o.frame, alpha, "neon")
		d:box(cf * CFrame.new(0, -high / 2 - e / 2, 0), Vector3.new(wide + e * 2, e, e * 1.3), o.frame, alpha, "neon")
		d:box(cf * CFrame.new(wide / 2 + e / 2, 0, 0), Vector3.new(e, high, e * 1.3), o.frame, alpha, "neon")
		d:box(cf * CFrame.new(-wide / 2 - e / 2, 0, 0), Vector3.new(e, high, e * 1.3), o.frame, alpha, "neon")
	end
end

-- a window in black wood with a line of light inside. glass and frame: how much of each is there (0 to 1)
function Devil.sash(d: any, cf: CFrame, wide: number, high: number, t: number, glass: number, frame: number, thick: number, dark: Color3, o: Night)
	Devil.window(d, cf, wide, high, t, glass, o)
	if frame > 0.02 then
		local line = math.max(0.06, thick * 0.26)
		local w, h = math.max(0.05, wide - thick * 1.9), math.max(0.05, high - thick * 1.9)
		for k = -1, 1, 2 do
			d:box(cf * CFrame.new(0, k * high / 2, 0), Vector3.new(wide + thick * 1.9, thick * 1.9, thick * 1.7), dark, frame, "smooth")
			d:box(cf * CFrame.new(k * wide / 2, 0, 0), Vector3.new(thick * 1.9, high, thick * 1.7), dark, frame, "smooth")
			d:box(cf * CFrame.new(0, k * h / 2, 0), Vector3.new(w + line, line, thick * 1.8), o.frame, frame)
			d:box(cf * CFrame.new(k * w / 2, 0, 0), Vector3.new(line, h, thick * 1.8), o.frame, frame)
		end
	end
end

-- the same as a part of a body: its stars stand still, the frame glows. rot leans it
function Devil.pane(s: S, bone: string, at: V, wide: number, high: number, edge: number, night: string, frame: string, star: string, stars: number, o: any?)
	local own: any = o or {}
	local glow: any = { mat = "neon", shadow = false, line = false, d = own.d }
	s:box(bone, { wide, high, own.thick or 0.1 }, at, night, { mat = "neon", shadow = false, d = own.d, line = own.line } :: any)
	for side = -1, 1, 2 do
		s:box(bone, { edge, high + edge * 2, edge * 1.3 }, { at[1] + side * (wide + edge) / 2, at[2], at[3] }, frame, glow)
		s:box(bone, { wide, edge, edge * 1.3 }, { at[1], at[2] + side * (high + edge) / 2, at[3] }, frame, glow)
	end
	for i = 1, stars do
		local a, b, c = Ease.rand(i * 7.3 + (own.seed or 1)), Ease.rand(i * 3.7 + (own.seed or 1)), Ease.rand(i * 5.9 + (own.seed or 1))
		local size = math.min(wide, high) * (0.035 + 0.05 * c * c)
		for side = if own.both then -1 else (own.side or -1), own.side or -1, 2 do
			s:ball(bone, { size, size, size * 0.6 }, { at[1] + (a - 0.5) * wide * 0.86, at[2] + (b - 0.5) * high * 0.86, at[3] + side * (own.thick or 0.1) * 0.6 }, star, { mat = "neon", shadow = false, line = false, d = math.max(own.d or 1, if i > 3 then 2 else 1) })
		end
	end
end

-- cubes instead of rocks: black, with a line of light all the way round, and one or two that are only their own edges
function Devil.cubes(d: any, at: CFrame, t: number, o: Rocks)
	local seed, up = o.seed or 1, o.rise or 1
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, c = Ease.rand(i * 7 + seed), Ease.rand(i * 13 + seed), Ease.rand(i * 29 + seed)
		local own = Ease.back(math.clamp(up * 1.5 - a * 0.5, 0, 1))
		if own > 0.02 then
			local turn = (i / o.n + a * 0.08) * math.pi * 2 + t * (o.spin or 0.12) * (0.7 + 0.6 * c)
			local far = o.near + (o.far - o.near) * b
			local high = o.low + (o.high - o.low) * ((i * 0.618) % 1) + math.sin(t * (0.7 + 0.5 * a) + i * 2) * 0.22 * o.size
			-- it turns in clicks, a quarter at a time
			local beat = t * (0.35 + 0.3 * a) + b
			local click = math.floor(beat) + Ease.smooth(math.clamp((beat % 1 - 0.72) / 0.28, 0, 1))
			local size = o.size * (0.45 + 0.85 * c) * math.min(1, own)
			local cf = at * CFrame.new(math.cos(turn) * far, high * own, math.sin(turn) * far) * CFrame.Angles(0.5 + i, click * math.pi / 2, 0.6 * a)
			d:box(cf, Vector3.new(size, size, size), o.dark, 1, o.mat or "smooth")
			d:box(cf * CFrame.new(0, size * (a - 0.5) * 0.4, 0), Vector3.new(size * 1.03, size * 0.05, size * 1.03), o.glow, 1, "neon")
			d:box(cf * CFrame.new(size * (b - 0.5) * 0.4, 0, 0), Vector3.new(size * 0.05, size * 1.03, size * 1.03), o.glow, 1, "neon")
		end
	end
end

-- a cube that is only its edges. turn: how it lies
function Devil.wire(d: any, cf: CFrame, size: number, thick: number, color: Color3, alpha: number)
	local h = size / 2
	for i = -1, 1, 2 do
		for k = -1, 1, 2 do
			d:box(cf * CFrame.new(0, i * h, k * h), Vector3.new(size + thick, thick, thick), color, alpha, "neon")
			d:box(cf * CFrame.new(i * h, 0, k * h), Vector3.new(thick, size + thick, thick), color, alpha, "neon")
			d:box(cf * CFrame.new(i * h, k * h, 0), Vector3.new(thick, thick, size + thick), color, alpha, "neon")
		end
	end
end

-- ───────────── honeycomb and flies ─────────────
local HALF_WIDE = math.sqrt(3) / 2 -- from the middle of a hexagon to its sides, when its corners are 1 away
-- a hexagon, y is up out of it. r: from the middle to a corner. Three pieces
function Devil.comb(d: any, cf: CFrame, r: number, thick: number, color: Color3, alpha: number, mat: string?)
	if r < 0.03 or alpha <= 0.02 then
		return
	end
	for i = 0, 2 do
		d:box(cf * CFrame.Angles(0, i * math.pi / 3, 0), Vector3.new(r, thick * (1 + 0.012 * i), r * HALF_WIDE * 2), color, alpha, mat)
	end
end

-- only its six sides
function Devil.comb6(d: any, cf: CFrame, r: number, wide: number, tall: number, color: Color3, alpha: number, mat: string?)
	if r < 0.03 or alpha <= 0.02 then
		return
	end
	for i = 0, 5 do
		d:box(cf * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0, -r * HALF_WIDE), Vector3.new(r + wide * 0.58, tall, wide), color, alpha, mat)
	end
end

export type Flies = { n: number, near: number, far: number, low: number, high: number, size: number, dark: Color3, glow: Color3, seed: number?, speed: number?, rise: number? }
-- flies: each has its own way round, and it goes in jerks. Every third carries a light. rise: 0 none are there, 1 all of them
function Devil.flies(d: any, at: CFrame, t: number, o: Flies)
	local seed, up, speed = o.seed or 1, o.rise or 1, o.speed or 1
	if up <= 0.02 then
		return
	end
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, c = Ease.rand(i * 7.1 + seed), Ease.rand(i * 13.3 + seed), Ease.rand(i * 29.7 + seed)
		local own = math.clamp(up * 1.4 - 0.4 * a, 0, 1)
		if own > 0.02 then
			local w = speed * (0.8 + 1.5 * a) * (if i % 3 == 0 then -1 else 1)
			local function place(q: number): Vector3
				local turn = q * w + i * 2.4 + 0.6 * math.sin(q * speed * (2 + 2 * b) + i)
				local far = o.near + (o.far - o.near) * (0.5 + 0.5 * math.sin(q * speed * (0.7 + a) + i * 1.7))
				local high = o.low + (o.high - o.low) * (0.5 + 0.5 * math.sin(q * speed * (0.5 + 0.8 * c) + i * 2.9)) + o.size * math.sin(q * speed * (7 + 5 * b) + i)
				return Vector3.new(math.cos(turn) * far, high, math.sin(turn) * far)
			end
			local p, q = at * place(t), at * place(t + 0.03)
			local cf = if (q - p).Magnitude > 1e-4 then CFrame.lookAt(p, q) else CFrame.new(p)
			local size = o.size * (0.6 + 0.8 * c) * own
			d:box(cf, Vector3.new(size * 0.62, size * 0.52, size * 1.3), o.dark, 1, "smooth")
			if i % 3 == 0 then
				d:box(cf * CFrame.new(0, size * 0.08, size * 0.5), Vector3.new(size * 0.5, size * 0.42, size * 0.5), o.glow, 1)
			end
		end
	end
end

return Devil
