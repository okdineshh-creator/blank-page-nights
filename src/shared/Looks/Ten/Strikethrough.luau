--!strict
-- What the Kid and the Adult of Strikethrough share: a pale face behind a white blindfold with a red line through it, black shining hair
-- with a knot, a black kimono with one stroke of grey and one of red, forearms wrapped in white ribs, and swords that stand round both
-- shoulders like the spokes of a wheel. Below that: the sword that floats beside it and the smoke behind it.
-- The head is drawn on the bone "Head", chin at y 0, 1.6 wide; the Adult hands in a builder that draws smaller (Ten.scaled).
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent)
local bar, cut = Devil.bar, Devil.cut
local NEON, MARK = Ten.NEON, Ten.MARK

type S = Kit.Builder
type V = { number }
local Strike = {}

function Strike.paint(s: S)
	Ten.paint(s, {
		skin = "C4C4CC", band = "D6D6DE", seam = "8C8C9B", -- face, blindfold and its two edges
		hair = "1C1C22", ink = "121216", trousers = "17181E",
		wrap = "D2D2DA", grey = "9596A2", -- the ribs on its arms, the stroke over its chest
		navy = "161922", bevel = "4C5162", iron = "878B9C", -- a blade: its flat, its back; the grey one of the Kid's sword
		plate = "2A2E3A", claw = "4B4E5B", tip = "8C8F9E",
	})
end

-- a flat thing drawn in light, that no evening sun paints brown: blades, plates
local function flat(d: number?): any
	return { mat = "neon", shadow = false, line = false, d = d }
end

-- ───────────── the head ─────────────

-- a band round a head as wide as `size`, its front corners as round as the head's
local function hoop(s: S, y: number, h: number, grow: number, color: string, o: any?)
	local w, d, r = 1.6 + grow, 1.28 + grow, 0.16 + grow / 2
	s:box("Head", { w - 2 * r, h, d }, { 0, y, 0 }, color, o)
	s:box("Head", { w, h, d - 2 * r }, { 0, y, 0 }, color, o)
	s:mirror(function(side)
		s:cyl("Head", 2 * r, h, { side * (w / 2 - r), y, -d / 2 + r }, color, o)
	end)
end

-- a strip of teeth like a trap that is shut: white, with a black zigzag through it. at { x, y }, w wide, h high, on = the faces that show it
local function teeth(s: S, at: V, w: number, h: number, z: number, on: string)
	local lit: any = { face = on, mat = "neon", shadow = false, line = false }
	local dark: any = { face = on, shadow = false, line = false }
	-- flat above, round below
	s:box("Head", { w * 0.52, h, 0.03 }, { at[1], at[2], z }, "white", lit)
	s:mirror(function(side)
		cut(s, "Head", { at[1] + side * w * 0.26, at[2] + h * 0.5, z }, { at[1] + side * w * 0.26, at[2] - h * 0.5, z }, { at[1] + side * w * 0.5, at[2] + h * 0.5, z }, 0.03, "white", lit)
	end)
	local points: { V } = {}
	for i = 0, 6 do
		points[i + 1] = { at[1] + (i / 6 - 0.5) * w * 0.52, at[2] + (if i % 2 == 0 then 0.36 else -0.42) * h, z - 0.028 }
	end
	Devil.line(s, "Head", points, h * 0.15, h * 0.15, 0.03, "ink", dark)
	s:mirror(function(side)
		for i, far in { 0.34, 0.42 } do
			bar(s, "Head", { at[1] + side * w * far, at[2] + h * (0.36 - 0.02 * i), z - 0.028 }, { at[1] + side * w * (far - 0.035), at[2] - h * (0.24 - 0.16 * (i - 1)), z - 0.028 }, h * 0.12, 0.03, "ink", { face = on, d = 2, shadow = false, line = false })
		end
	end)
end

-- great = the Adult: it shows its teeth, and the red line runs on beyond its face like a spear
function Strike.head(s: S, great: boolean)
	local size = { 1.6, 1.28, 1.28 }
	Ten.skull(s, "Head", size, { 0, 0.64, 0 }, 0.22, "skin")
	local face = -0.655

	-- brows: two broad strokes that fall towards the middle
	s:mirror(function(side)
		bar(s, "Head", { side * 0.06, 0.99, face - 0.012 }, { side * 0.56, 1.2, face - 0.012 }, 0.105, 0.035, "ink", MARK)
		cut(s, "Head", { side * 0.6, 1.1, face - 0.014 }, { side * 0.6, 1.34, face - 0.014 }, { side * 0.16, 1.08, face - 0.014 }, 0.035, "ink", MARK)
	end)

	-- the blindfold, and the line that crosses out whatever is behind it
	hoop(s, 0.69, 0.4, 0.03, "band")
	hoop(s, 0.885, 0.038, 0.06, "seam", MARK)
	hoop(s, 0.5, 0.038, 0.06, "seam", MARK)
	bar(s, "Head", { -0.22, 0.6, face - 0.022 }, { -0.52, 0.84, face - 0.022 }, 0.035, 0.03, "seam", { d = 2, shadow = false, line = false })
	bar(s, "Head", { 0.3, 0.6, face - 0.022 }, { 0.56, 0.78, face - 0.022 }, 0.03, 0.03, "seam", { d = 2, shadow = false, line = false })
	hoop(s, 0.7, 0.115, 0.07, "red", NEON)
	s:box("Head", { 1.36, 0.032, 1.36 }, { 0, 0.7, 0 }, "FFFFFF", NEON)
	s:box("Head", { 1.68, 0.032, 1.0 }, { 0, 0.7, 0.06 }, "FFFFFF", { mat = "neon", shadow = false, line = false, d = 2 })
	if great then
		local z = face - 0.075
		Ten.thorn(s, "Head", { 0.42, 0.7, z }, { 5.1, 0.69, z - 0.5 }, 0.23, { "red" }, NEON, 0.3)
		Ten.thorn(s, "Head", { 0.44, 0.7, z }, { -1.5, 0.76, z }, 0.19, { "red" }, NEON, 0.3)
		s:box("Head", { 0.98, 0.05, 0.03 }, { 0.02, 0.71, z - 0.026 }, "FFFFFF", NEON)
	end

	-- three strokes on its right cheek, a small nose
	for i = 0, 2 do
		Ten.thorn(s, "Head", { 0.35 + i * 0.1, 0.4, face - 0.006 }, { 0.43 + i * 0.1, 0.18, face - 0.006 }, 0.055, { "ink" }, MARK, 0.5)
	end
	s:tri("Head", { -0.035, 0.37, face - 0.006 }, { 0.035, 0.37, face - 0.006 }, { 0, 0.45, face - 0.006 }, 0.03, "seam", MARK)
	if great then
		teeth(s, { -0.03, 0.27 }, 0.62, 0.2, face, "open|blink")
		teeth(s, { -0.03, 0.27 }, 0.78, 0.34, face, "angry|happy|hurt")
	else
		-- a crooked mouth with one tooth
		local calm: any = { face = "open|blink|hurt", shadow = false, line = false }
		Devil.line(s, "Head", { { 0.18, 0.175, face - 0.006 }, { 0.1, 0.22, face - 0.006 }, { -0.06, 0.215, face - 0.006 }, { -0.17, 0.185, face - 0.006 } }, 0.042, 0.036, 0.03, "ink", calm)
		Ten.thorn(s, "Head", { -0.08, 0.215, face - 0.012 }, { -0.095, 0.1, face - 0.02 }, 0.08, { "white" }, calm, 0.4)
		teeth(s, { -0.02, 0.22 }, 0.5, 0.17, face, "angry|happy")
	end

	-- ───── hair: a short fringe in five arches, a knot that leans to its right, two thin strands down to its chest ─────
	s:ball("Head", { 1.74, 0.7, 1.46 }, { 0, 1.43, 0.03 }, "hair")
	s:box("Head", { 1.5, 1.28, 0.26 }, { 0, 0.69, 0.61 }, "hair")
	local soft: any = { shadow = false, long = 2.9 }
	for i, l in { { 0.62, 1.3, 0.34 }, { 0.32, 1.37, 0.37 }, { 0, 1.32, 0.38 }, { -0.32, 1.37, 0.37 }, { -0.62, 1.3, 0.34 } } do
		local x, low, w = l[1], l[2], l[3]
		local out = 0.03 * (i % 2)
		s:curve("Head", { { x * 0.62, 1.7, -0.26, w }, { x * 0.96, 1.6, -0.6 - out, w * 1.06 }, { x * 1.04, low, -0.72 - out, w * 0.24 } }, 3, "hair", soft)
	end
	s:mirror(function(side)
		s:ball("Head", { 0.46, 0.74, 1.46 }, { side * 0.68, 1.14, 0.06 }, "hair")
		s:box("Head", { 0.16, 1.02, 0.72 }, { side * 0.776, 0.66, 0.35 }, "hair")
		s:curve("Head", { { side * 0.6, 1.72, -0.1, 0.34 }, { side * 0.9, 1.46, -0.34, 0.32 }, { side * 0.88, 1.04, -0.54, 0.09 } }, 3, "hair", soft)
		s:curve("Head", { { side * 0.72, 1.6, -0.3, 0.12 }, { side * 0.97, 1.3, -0.4, 0.13 }, { side * 0.97, 0.74, -0.42, 0.12 }, { side * 0.93, 0.2, -0.44, 0.09 }, { side * 0.9, -0.36, -0.44, 0.03 } }, 6, "hair", { shadow = false, long = 3.4 })
		s:curve("Head", { { side * 0.76, 1.3, 0.3, 0.34 }, { side * 0.86, 0.7, 0.5, 0.3 }, { side * 0.74, 0.02, 0.6, 0.08 } }, 3, "hair", { shadow = false, long = 3.4, d = 2 })
	end)
	-- the knot: a thick tail that rises, turns over and falls behind its ear, with a gap one can look through
	s:curve("Head", { { -0.04, 1.66, 0.14, 0.34 }, { 0.14, 1.98, 0.16, 0.38 }, { 0.46, 2.16, 0.18, 0.4 }, { 0.8, 2.02, 0.22, 0.38 }, { 0.92, 1.68, 0.28, 0.3 }, { 0.82, 1.36, 0.32, 0.1 } }, 8, "hair", { long = 3 })
	s:socket("Mouth", "Head", { 0, 0.24, -0.8 })
end

-- ───────────── the kimono ─────────────

-- The front of a chest: the edge of the kimono from the left side of its neck to the right side of its belt, and the cut across it.
-- kx, ky: 1 for a chest 2.34 wide and 1.9 high. z: its front
function Strike.cloth(s: S, bone: string, kx: number, ky: number, z: number)
	local k = math.min(kx, ky)
	local function p(x: number, y: number, lift: number?): V
		return { x * kx, y * ky, z - (lift or 0) }
	end
	-- the half that lies on top is a little thicker
	cut(s, bone, p(0.7, 1.9), p(-0.5, 1.9), p(0.7, 0.52), 0.05, "coal", { d = 2, shadow = false, line = false })
	bar(s, bone, p(-0.5, 1.92, 0.03), p(0.7, 0.52, 0.03), 0.07 * k, 0.05, "grey", MARK)
	bar(s, bone, p(0.7, 0.55, 0.03), p(0.7, 0.02, 0.03), 0.07 * k, 0.05, "grey", MARK)
	Ten.thorn(s, bone, p(0.16, 0.8, 0.07), p(0.98, 1.46, 0.07), 0.075 * k, { "red" }, NEON, 0.5)
	Ten.thorn(s, bone, p(0.2, 0.83, 0.07), p(-0.72, 0.1, 0.07), 0.075 * k, { "red" }, NEON, 0.5)
end

-- Six white ribs round a forearm, wider and wider, with the dark between them. The bone's y runs down the arm. w0, w1: how wide at both
-- ends, y0 and y1: from where to where
function Strike.ribs(s: S, bone: string, w0: number, w1: number, y0: number, y1: number, n: number, deep: number)
	local step = (y1 - y0) / n
	local core = (w0 + w1) / 2 - deep * 2
	s:box(bone, { core, math.abs(y1 - y0), core * 1.02 }, { 0, (y0 + y1) / 2, 0 }, "ink")
	for i = 1, n do
		local w = w0 + (w1 - w0) * (i - 1) / (n - 1)
		s:box(bone, { w, math.abs(step) * 0.8, w * 1.02 }, { 0, y0 + step * (i - 0.5), 0 }, "wrap", { shadow = i == n })
	end
end

-- six corners with a white edge, on the front of a shin. w and h: half as wide and as high as it is
function Strike.shield(s: S, bone: string, at: V, w: number, h: number, edge: number)
	local x, y, z = at[1], at[2], at[3]
	local bevel = 0.52
	s:box(bone, { w * 2, h * 2 * bevel, 0.06 }, { x, y, z }, "plate", flat())
	s:box(bone, { w, h * 2, 0.06 }, { x, y, z }, "plate", flat())
	local points: { V } = { { -0.5, 1 }, { 0.5, 1 }, { 1, bevel }, { 1, -bevel }, { 0.5, -1 }, { -0.5, -1 }, { -1, -bevel }, { -1, bevel } }
	for i, p in points do
		local q = points[i % #points + 1]
		bar(s, bone, { x + p[1] * w, y + p[2] * h, z - 0.03 }, { x + q[1] * w, y + q[2] * h, z - 0.03 }, edge, 0.07, "white", MARK)
		if i == 2 or i == 4 or i == 6 or i == 8 then
			-- the cut corners
			local a, b = if i == 2 or i == 6 then p else q, if i == 2 or i == 6 then q else p
			cut(s, bone, { x + a[1] * w, y + b[2] * h, z }, { x + b[1] * w, y + b[2] * h, z }, { x + a[1] * w, y + a[2] * h, z }, 0.055, "plate", flat(2))
		end
	end
end

-- ───────────── swords ─────────────

-- A blade, upwards from its bone: dark, with a grey back and a white edge that runs round its slanted point. edge: -1 or 1, the side (x) of
-- the white edge. r0: where it begins. o.guard: how wide its guard is, o.hilt: a handle down to the bone
export type Blade = { long: number, wide: number, from: number, rim: number, edge: number?, guard: number?, hilt: boolean?, d: number?, slant: number?, dark: string?, back: string? }
function Strike.blade(s: S, bone: string, o: Blade)
	local e, w, r0 = o.edge or -1, o.wide, o.from
	local slope = w * (o.slant or 0.8)
	local tall = o.long - slope - r0
	local dark, back = o.dark or "navy", o.back or "bevel"
	s:box(bone, { w * 0.68, tall, 0.05 }, { e * w * 0.16, r0 + tall / 2, 0 }, dark, flat(o.d))
	local high = r0 + tall + slope * 0.66 -- where the grey back begins to run out into the point
	s:box(bone, { w * 0.32, high - r0, 0.085 }, { -e * w * 0.34, (r0 + high) / 2, 0 }, back, flat(o.d))
	cut(s, bone, { -e * w * 0.5, high, 0 }, { -e * w * 0.18, high, 0 }, { -e * w * 0.5, o.long - 0.02, 0 }, 0.085, back, flat(o.d or 2))
	cut(s, bone, { -e * w * 0.18, r0 + tall, 0 }, { e * w * 0.5, r0 + tall, 0 }, { -e * w * 0.18, o.long - slope * 0.32, 0 }, 0.05, dark, flat(o.d))
	local rim: any = { mat = "neon", shadow = false, line = false, d = o.d }
	bar(s, bone, { e * w * 0.5, r0, 0 }, { e * w * 0.5, r0 + tall + o.rim * 0.3, 0 }, o.rim, 0.075, "glow", rim)
	bar(s, bone, { e * w * 0.52, r0 + tall, 0 }, { -e * w * 0.44, o.long - slope * 0.05, 0 }, o.rim * 1.15, 0.095, "glow", rim)
	if o.guard then
		s:box(bone, { o.guard, 0.17, 0.2 }, { 0, r0, 0 }, "grey", { d = o.d, shadow = false })
	end
	if o.hilt then
		s:box(bone, { w * 0.26, r0 * 0.8, w * 0.26 }, { 0, r0 * 0.55, 0 }, "ink", { d = 2, shadow = false })
	end
end

-- The wheel of swords round one shoulder. Its row says for every sword how many degrees it stands up from the side, how long and how wide
-- it is. Clips move it like the wings of the others: shut, all of them stand straight up behind the shoulder
export type Fan = { name: string, root: V, blades: { V }, rim: number, up: number, hub: number }
function Strike.wing(fan: Fan): Ten.Wing
	local tips, fold = {}, {}
	for i, b in fan.blades do
		tips[i], fold[i] = { b[2], 0 }, b[1] - fan.up
	end
	return { name = fan.name, root = fan.root, wrist = { 0, 0, 0 }, tips = tips, bulge = {}, body = { 0, 0 }, cut = 0, thick = 0, edge = 0, hooks = {}, fold = fold }
end
function Strike.fan(s: S, from: string, side: number, L: string, fan: Fan)
	local a = fan.name .. L
	s:bone(a, from, { side * fan.root[1], fan.root[2], fan.root[3] })
	s:bone(a .. "a", a, { 0, 0, 0 })
	for i, b in fan.blades do
		local small = b[4] == 1
		local name = a .. i
		s:bone(name, a .. "a", { 0, 0, (if small then -0.24 else 0.1 * (i % 2)) + 0.012 * i }, { 0, 0, side * (b[1] - 90) })
		Strike.blade(s, name, { long = b[2], wide = b[3], from = fan.hub * (if small then 0.9 else 1), rim = fan.rim, edge = side, guard = b[3] * 1.35, hilt = not small, d = if small then 2 else nil })
	end
end

-- The sword of the Kid, its point down, its guard at the bone: a broad grey blade, a white guard like a crescent, a black handle with rings
function Strike.sword(s: S, bone: string, k: number)
	local function p(x: number, y: number, z: number?): V
		return { x * k, y * k, (z or 0) * k }
	end
	s:box(bone, p(0.4, 1.9, 0.07), p(0, -1.05), "iron")
	s:box(bone, p(0.09, 1.9, 0.09), p(0.17, -1.05), "seam", { shadow = false, line = false, d = 2 })
	cut(s, bone, p(-0.2, -2.0), p(0.2, -2.0), p(-0.2, -2.36), 0.07 * k, "iron")
	s:mirror(function(side)
		cut(s, bone, p(0, -0.18), p(0, 0.12), p(side * 0.52, -0.3), 0.18 * k, "white")
	end)
	s:cyl(bone, 0.17 * k, 0.66 * k, p(0, 0.44), "ink")
	for i = 0, 3 do
		s:cyl(bone, 0.21 * k, 0.05 * k, p(0, 0.2 + i * 0.15), "white", { d = 2, shadow = false, line = false })
	end
	Ten.thorn(s, bone, p(0, 0.8), p(0, 1.08), 0.22 * k, { "iron" })
	Ten.thorn(s, bone, p(0, 0.82), p(0, 0.72), 0.22 * k, { "iron" }, { d = 2, shadow = false })
end

-- ───────────── what floats round it (drawn every frame, see Kit/Draw) ─────────────
local WHITE, INK, IRON, BACK = Ten.WHITE, Ten.BLACK[1], Color3.fromHex("8F93A4"), Color3.fromHex("4C5162")
local TAU = 2 * math.pi

-- the sword of the Kid as light: its point at -y, its guard at cf. k: how large it is
function Strike.drawn(d: any, cf: CFrame, k: number, alpha: number)
	d:box(cf * CFrame.new(0, -1.05 * k, 0), Vector3.new(0.4, 1.9, 0.07) * k, IRON, alpha, "neon")
	d:box(cf * CFrame.new(0, -2.0 * k, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(0.283, 0.283, 0.068) * k, IRON, alpha, "neon")
	d:box(cf * CFrame.new(0.185 * k, -1.05 * k, 0), Vector3.new(0.05, 1.9, 0.09) * k, WHITE, alpha, "neon")
	d:box(cf * CFrame.new(0, 0.42 * k, 0), Vector3.new(0.15, 0.7, 0.15) * k, INK, alpha, "neon")
	for side = -1, 1, 2 do
		d:box(cf * CFrame.new(side * 0.25 * k, -0.04 * k, 0) * CFrame.Angles(0, 0, side * -0.36), Vector3.new(0.54, 0.12, 0.18) * k, WHITE, alpha, "neon")
	end
	if not d.low then
		d:box(cf * CFrame.new(0, 0.84 * k, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(0.16, 0.16, 0.16) * k, IRON, alpha, "neon")
	end
end

-- Swords that circle round a body, their points down, each turning about itself. at: the middle of the circle, far: how wide it is
function Strike.loose(d: any, at: CFrame, t: number, far: number, n: number, k: number, alpha: number)
	for i = 1, n do
		local own = at * CFrame.Angles(0, i / n * TAU, 0) * CFrame.new(0, 0.3 * math.sin(t * 1.3 + i * 2), far)
		Strike.drawn(d, own * CFrame.Angles(0.12 * math.sin(t * 0.9 + i), t * 0.7 + i, 0.14), k, alpha)
	end
end

-- A sword as long as a tree that stands on its handle or on its point: dark, a grey back, a white edge round its slanted point.
-- cf: the end of its handle, the blade along +y. long: guard to point, w: how wide
function Strike.great(d: any, cf: CFrame, long: number, w: number, alpha: number, lit: number?)
	local slope = w * 0.9
	local tall = long - slope
	d:box(cf * CFrame.new(w * 0.14, tall / 2, 0), Vector3.new(w * 0.72, tall, w * 0.1), INK, alpha, "neon")
	d:box(cf * CFrame.new(-w * 0.36, (tall + slope * 0.7) / 2, 0), Vector3.new(w * 0.28, tall + slope * 0.7, w * 0.16), BACK, alpha, "neon")
	d:box(cf * CFrame.new(w * 0.02, tall + slope * 0.2, 0) * CFrame.Angles(0, 0, math.atan2(slope, w)), Vector3.new(w * 0.86, slope * 0.6, w * 0.08), INK, alpha, "neon")
	local e = w * 0.13 * (lit or 1)
	d:beam(cf * Vector3.new(w * 0.5, 0, 0), cf * Vector3.new(w * 0.5, tall, 0), e, WHITE, alpha, "neon")
	d:beam(cf * Vector3.new(w * 0.52, tall, 0), cf * Vector3.new(-w * 0.5, long, 0), e * 1.3, WHITE, alpha, "neon")
	d:box(cf, Vector3.new(w * 2, w * 0.22, w * 0.3), WHITE, alpha, "neon")
	if not d.low then
		d:box(cf * CFrame.new(0, -w * 0.9, 0), Vector3.new(w * 0.26, w * 1.8, w * 0.26), INK, alpha, "neon")
	end
end

-- A cut: a long thin needle of light from a to b that is thickest in its middle, always turned to who looks. rim: a second colour round it
function Strike.cut(d: any, a: Vector3, b: Vector3, w: number, color: { Color3 }, alpha: number, rim: { Color3 }?, look: string?)
	local mid, way = (a + b) / 2, b - a
	if rim then
		local back = (mid - d.eye.Position).Unit * w * 0.6
		for side = -1, 1, 2 do
			d:lick(mid + back, mid + way * 0.17 * side + back, mid + way * 0.34 * side + back, mid + way * 0.53 * side + back, w * 1.7, 0, rim, Ten.SOLID, alpha, "hard")
		end
	end
	for side = -1, 1, 2 do
		d:lick(mid, mid + way * 0.17 * side, mid + way * 0.34 * side, mid + way * 0.5 * side, w, 0, color, Ten.SOLID, alpha, look or "hard")
	end
end

return Strike
