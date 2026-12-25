--!strict
-- What the Kid and the Adult of Halfpast share: a pale face with a monocle that is a clock, silver hair with clock hands stuck in it,
-- a striped waistcoat, a dial behind its back and wings made of clock hands. Below that: the gears, splinters and clocks of light that
-- float round it and that its moves are made of (client/Fx/Ten/halfpast).
-- The head is drawn on the bone "Head", chin at y 0, 1.6 wide; the Adult hands in a builder that draws smaller (Ten.scaled).
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent)
local Ease = Kit.Ease
local bar, cut = Devil.bar, Devil.cut
local NEON, MARK = Ten.NEON, Ten.MARK
local rad = math.rad

type S = Kit.Builder
type V = { number }
local Half = {}

function Half.paint(s: S)
	Ten.paint(s, {
		silver = "A6A7AF", shade = "7F8089", -- hair, in front and behind
		vest = "343640", stripe = "61636F", trousers = "1A1B20",
		frame = "3B3D46", rim = "5E606C", -- the monocle, the edge of a blade
		grey = "9495A0", garnet = "3A0408",
	})
end

-- a flat leaf with two points, two parts: from a to b, w wide where it is widest (at, as a share of the way)
function Half.kite(s: S, bone: string, a: V, b: V, w: number, at: number, color: string, thick: number, o: any?, face: V?)
	local mid: V = { a[1] + (b[1] - a[1]) * at, a[2] + (b[2] - a[2]) * at, a[3] + (b[3] - a[3]) * at }
	Ten.thorn(s, bone, mid, b, w, { color }, o, thick / w, face)
	Ten.thorn(s, bone, mid, a, w, { color }, o, thick / w, face)
end

-- A clock hand like the old ones: white, with a black heart where it is widest, and a thin foot
function Half.pin(s: S, bone: string, a: V, b: V, w: number, o: any?, face: V?)
	Half.kite(s, bone, a, b, w, 0.62, "white", w * 0.3, o, face)
	local function on(x: number): V
		return { a[1] + (b[1] - a[1]) * x, a[2] + (b[2] - a[2]) * x, a[3] + (b[3] - a[3]) * x }
	end
	Half.kite(s, bone, on(0.26), on(0.86), w * 0.5, 0.6, "ink", w * 0.36, { d = 2, shadow = false, line = false }, face)
end

-- ───────────── the head ─────────────

-- lit, whatever the light: the white of an eye
local function look(on: string, more: { [string]: any }?): any
	local out: any = { face = on, shadow = false, line = false }
	for k, v in more or {} do
		out[k] = v
	end
	return out
end

-- its smile: high at its right corner, pointed teeth in a black bow. The upper edge as points { x, y }
local LIP: { V } = { { 0.37, 0.42 }, { 0.27, 0.3 }, { 0.12, 0.225 }, { -0.02, 0.195 }, { -0.15, 0.205 } }
local function lip(x: number): number
	for i = 1, #LIP - 1 do
		local a, b = LIP[i], LIP[i + 1]
		if x <= a[1] and x >= b[1] then
			return a[2] + (b[2] - a[2]) * (a[1] - x) / (a[1] - b[1])
		end
	end
	return LIP[1][2]
end

local OPEN = "open|angry" -- the faces with open eyes
function Half.head(s: S)
	local size = { 1.6, 1.28, 1.28 }
	Ten.skull(s, "Head", size, { 0, 0.64, 0 }, 0.16, "skin")
	local face = -0.655
	local dark, lit = look(OPEN), look(OPEN, { mat = "neon" })

	-- its own eye: grey, with a slit, a heavy lid and one long lash
	local x, y = 0.31, 0.69
	s:ball("Head", { 0.52, 0.42, 0.04 }, { x, y, face }, "ink", dark)
	cut(s, "Head", { x + 0.1, y + 0.2, face - 0.008 }, { x + 0.16, y - 0.02, face - 0.008 }, { x + 0.4, y + 0.27, face - 0.008 }, 0.03, "ink", dark)
	cut(s, "Head", { x - 0.1, y + 0.14, face - 0.008 }, { x - 0.1, y - 0.1, face - 0.008 }, { x - 0.33, y + 0.05, face - 0.008 }, 0.03, "ink", dark)
	s:ball("Head", { 0.45, 0.32, 0.04 }, { x, y - 0.025, face - 0.014 }, "FFFFFF", lit)
	s:ball("Head", { 0.21, 0.31, 0.04 }, { x + 0.01, y - 0.01, face - 0.024 }, "grey", lit)
	s:ball("Head", { 0.085, 0.21, 0.04 }, { x + 0.01, y - 0.03, face - 0.036 }, "ink", dark)
	s:box("Head", { 0.05, 0.05, 0.03 }, { x - 0.03, y + 0.04, face - 0.056 }, "FFFFFF", look(OPEN, { mat = "neon", d = 2 }))
	-- the lid lies flat over the upper part of the eye
	bar(s, "Head", { x - 0.24, y + 0.13, face - 0.05 }, { x + 0.26, y + 0.19, face - 0.05 }, 0.08, 0.03, "ink", dark)
	Ten.lids(s, "Head", 1, { x, y - 0.02 }, 0.46, 0.26, face - 0.012, 0.055)

	-- the brows: broad strokes that fall towards the middle
	for _, b in { { 0.44, 1.17, 0.03, 1.0 }, { -0.5, 1.15, -0.15, 1.02 } } do
		bar(s, "Head", { b[1], b[2], face - 0.03 }, { b[3], b[4], face - 0.03 }, 0.065, 0.035, "ink", MARK)
		cut(s, "Head", { b[3], b[4] - 0.075, face - 0.032 }, { b[3], b[4] + 0.045, face - 0.032 }, { b[1], b[2] + 0.02, face - 0.032 }, 0.035, "ink", MARK)
	end

	-- the monocle: a thick ring with the minutes on it, and in it an eye whose pupil is the two hands of a clock
	local mx, my, ring, n = -0.41, 0.65, 0.345, 14
	for i = 1, n do
		local a = i / n * 360
		local dx, dy = math.cos(rad(a)), math.sin(rad(a))
		s:box("Head", { 0.085, 2 * ring * math.tan(math.pi / n) * 1.12, 0.1 }, { mx + dx * ring, my + dy * ring, face - 0.035 }, "frame", { rot = { 0, 0, a }, shadow = false })
		if i % 4 == 1 then
			s:box("Head", { 0.07, 0.04, 0.03 }, { mx + dx * 0.275, my + dy * 0.275, face - 0.006 }, "ink", { rot = { 0, 0, a }, d = 2, shadow = false, line = false })
		end
	end
	s:ball("Head", { 0.5, 0.37, 0.04 }, { mx, my + 0.035, face }, "ink", dark)
	s:ball("Head", { 0.44, 0.27, 0.05 }, { mx, my - 0.015, face - 0.014 }, "FFFFFF", lit)
	cut(s, "Head", { mx + 0.065, my - 0.13, face - 0.05 }, { mx - 0.015, my - 0.13, face - 0.05 }, { mx - 0.005, my + 0.06, face - 0.05 }, 0.03, "ink", dark)
	Ten.lids(s, "Head", -1, { mx, my - 0.02 }, 0.44, 0.24, face - 0.012, 0.05)
	-- two stitches under it
	bar(s, "Head", { 0.07 + mx, 0.21, face - 0.004 }, { 0.07 + mx, 0.12, face - 0.004 }, 0.035, 0.03, "ink", MARK)
	bar(s, "Head", { mx - 0.09, 0.24, face - 0.004 }, { mx - 0.09, 0.2, face - 0.004 }, 0.03, 0.03, "ink", { d = 2, shadow = false, line = false })
	s:tri("Head", { -0.04, 0.44, face - 0.006 }, { 0.04, 0.44, face - 0.006 }, { 0, 0.52, face - 0.006 }, 0.03, "fold", MARK)

	-- the smile, and the same mouth wide open
	local shut = look("open|blink")
	local low: { V } = { { 0.37, 0.415 }, { 0.275, 0.27 }, { 0.125, 0.187 }, { -0.02, 0.166 }, { -0.16, 0.203 } }
	for i, w in { 0.055, 0.095, 0.095, 0.06 } do
		bar(s, "Head", { low[i][1], low[i][2], face - 0.004 }, { low[i + 1][1], low[i + 1][2], face - 0.004 }, w, 0.03, "ink", shut)
	end
	for i = 0, 5 do
		local tx = 0.3 - i * 0.078
		local top, long = lip(tx) + 0.012, 0.085 - 0.006 * i
		Ten.thorn(s, "Head", { tx, top, face - 0.02 }, { tx - 0.012, top - long, face - 0.026 }, 0.08, { "white" }, shut, 0.4)
	end
	Ten.maw(s, "Head", { 0.1, 0.4 }, 0.62, face, "skin", { on = "angry|happy" })

	-- ───── silver hair in thick strands ─────
	Ten.cap(s, "Head", size, "silver")
	local soft: any = { shadow = false, long = 3.6 }
	s:curve("Head", { { 0.72, 1.6, -0.4, 0.2 }, { 0.92, 1.3, -0.5, 0.2 }, { 1.0, 0.6, -0.5, 0.15 }, { 0.97, 0.02, -0.52, 0.05 } }, 5, "silver", soft)
	s:curve("Head", { { 0.1, 1.62, -0.52, 0.2 }, { 0.42, 1.42, -0.74, 0.22 }, { 0.58, 1.02, -0.79, 0.16 }, { 0.61, 0.4, -0.78, 0.05 } }, 5, "silver", soft)
	s:curve("Head", { { 0.06, 1.62, -0.56, 0.22 }, { -0.3, 1.36, -0.78, 0.29 }, { -0.76, 1.02, -0.78, 0.1 } }, 4, "silver", soft)
	s:curve("Head", { { -0.18, 1.68, -0.5, 0.17 }, { -0.42, 1.48, -0.84, 0.16 }, { -0.46, 1.13, -0.9, 0.05 } }, 3, "silver", soft)
	s:curve("Head", { { -0.24, 1.66, -0.4, 0.26 }, { -0.78, 1.44, -0.66, 0.28 }, { -1.17, 0.9, -0.68, 0.05 } }, 4, "silver", soft)
	s:curve("Head", { { -0.8, 1.36, -0.4, 0.2 }, { -0.97, 0.94, -0.5, 0.18 }, { -0.92, 0.36, -0.52, 0.12 }, { -0.86, -0.16, -0.5, 0.04 } }, 5, "silver", soft)
	-- behind the ears it falls on the shoulders
	s:mirror(function(side)
		s:curve("Head", { { side * 0.8, 1.36, -0.05, 0.3 }, { side * 0.97, 0.86, 0, 0.32 }, { side * 0.98, 0.3, 0.04, 0.24 }, { side * 0.92, -0.3, 0.1, 0.06 } }, 4, "shade", { shadow = false, long = 3.4 })
		s:curve("Head", { { side * 0.7, 1.3, 0.5, 0.36 }, { side * 0.82, 0.7, 0.66, 0.36 }, { side * 0.72, -0.34, 0.74, 0.08 } }, 3, "shade", { shadow = false, long = 3.4, d = 2 })
		s:curve("Head", { { side * 0.24, 1.4, 0.62, 0.4 }, { side * 0.3, 0.7, 0.78, 0.4 }, { side * 0.26, -0.44, 0.84, 0.08 } }, 3, "silver", { shadow = false, long = 3.4, d = 2 })
	end)
	-- two clock hands at one side, at the other the black leaf of a third one
	Half.pin(s, "Head", { 0.8, 1.36, -0.1 }, { 1.13, 2.26, -0.16 }, 0.2)
	Half.pin(s, "Head", { 0.86, 1.2, 0.06 }, { 1.4, 1.86, 0.06 }, 0.15, { d = 2 })
	bar(s, "Head", { -0.82, 1.04, -0.36 }, { -1.02, 1.18, -0.36 }, 0.06, 0.06, "white", MARK)
	Half.kite(s, "Head", { -0.95, 1.08, -0.36 }, { -1.4, 1.62, -0.36 }, 0.5, 0.46, "white", 0.06)
	Half.kite(s, "Head", { -1.0, 1.14, -0.36 }, { -1.34, 1.55, -0.36 }, 0.35, 0.46, "vest", 0.09, MARK)
	s:socket("Mouth", "Head", { 0.1, 0.3, -0.8 })
end

-- ───────────── the coat ─────────────

-- The waistcoat with everything on it, on the front of a chest. kx, ky: 1 for a chest 2.34 wide and 1.9 high. z: its front
function Half.vest(s: S, bone: string, kx: number, ky: number, z: number)
	local function p(x: number, y: number, lift: number?): V
		return { x * kx, y * ky, z - (lift or 0) }
	end
	local k = math.min(kx, ky)
	s:box(bone, { 1.9 * kx, 1.86 * ky, 0.05 }, p(0, 0.95), "vest", MARK)
	for i = 1, 4 do
		local x = 0.05 + i * 0.185
		for side = -1, 1, 2 do
			bar(s, bone, p(side * x, 0.1, 0.026), p(side * x, 1.86, 0.026), 0.022 * k, 0.02, "stripe", { d = 2, shadow = false, line = false })
		end
	end
	s:mirror(function(side)
		local function q(x: number, y: number, lift: number?): V
			return p(side * x, y, lift)
		end
		-- the jacket covers the shoulders of it, with a lapel that is torn into teeth
		cut(s, bone, q(1.17, 1.9, 0.03), q(0.52, 1.9, 0.03), q(1.17, 0.78, 0.03), 0.05, "ink", MARK)
		cut(s, bone, q(0.8, 1.9, 0.035), q(0.8, 1.1, 0.035), q(1.17, 1.5, 0.035), 0.05, "ink", { d = 2, shadow = false, line = false })
		s:box(bone, { 0.4 * kx, 0.86 * ky, 0.05 }, q(0.98, 1.46, 0.03), "ink", MARK)
		local edge: any = { shadow = false, line = false }
		Devil.line(s, bone, { q(0.52, 1.9, 0.07), q(0.78, 1.52, 0.07), q(0.72, 1.06, 0.07) }, 0.065 * k, 0.065 * k, 0.05, "white", edge)
		Devil.line(s, bone, { q(1.17, 1.56, 0.07), q(0.94, 1.5, 0.07), q(1.14, 1.3, 0.07), q(0.72, 1.05, 0.07) }, 0.055 * k, 0.055 * k, 0.05, "white", edge)
		Devil.line(s, bone, { q(0.72, 1.06, 0.06), q(1.0, 0.84, 0.06), q(1.0, 0.02, 0.06) }, 0.08 * k, 0.1 * k, 0.05, "white", edge)
		bar(s, bone, q(0.95, 0.03, 0.06), q(0.28, -0.03, 0.06), 0.05 * k, 0.05, "pale", edge)
		bar(s, bone, q(0.3, -0.03, 0.06), q(0, 0.16, 0.06), 0.05 * k, 0.05, "pale", edge)
		cut(s, bone, q(0, -0.06, 0.03), q(0.3, -0.06, 0.03), q(0, 0.14, 0.03), 0.05, "ink", edge)
		-- the collar
		cut(s, bone, q(0.44, 1.91, 0.06), q(0.1, 1.91, 0.06), q(0.2, 1.42, 0.06), 0.05, "white", edge)
		-- the white tie: wide below its knot, then a point
		cut(s, bone, q(0, 1.36, 0.09), q(0.34, 1.36, 0.09), q(0, 1.08, 0.09), 0.05, "white", edge)
		cut(s, bone, q(0, 1.36, 0.09), q(0.34, 1.36, 0.09), q(0.02, 2.1, 0.09), 0.05, "white", edge)
	end)
	-- the brooch: a red eye of glass with a tick in it
	Ten.disc(s, bone, 0.31 * k, p(0, 1.63, 0.13), "garnet", MARK, 0.06)
	bar(s, bone, p(0.09, 1.71, 0.17), p(-0.01, 1.61, 0.17), 0.05 * k, 0.03, "red", NEON)
	for i = 0, 3 do
		s:ball(bone, { 0.13 * k, 0.13 * k, 0.09 * k }, p(0, 0.98 - i * 0.23, 0.04), "white", MARK)
	end
	-- the chain of its watch
	Devil.line(s, bone, { p(0.62, 0.79, 0.05), p(0.47, 0.63, 0.05), p(0.22, 0.62, 0.05), p(0.04, 0.76, 0.05) }, 0.04 * k, 0.04 * k, 0.03, "white", { shadow = false, line = false })
end

-- One arm from its shoulder down: a black sleeve, a cuff in bands, and at the end a white glove ("glove"), a glove with black claws
-- ("claw") or claws alone ("talon"). The bones are A, B and H. k = how thick it is, 1 = a great one. long: upper and lower arm
function Half.arm(s: S, side: number, A: string, B: string, H: string, from: string, root: V, k: number, kind: string, long: V?)
	local l1, l2 = (if long then long[1] else 1.06) * k, (if long then long[2] else 0.98) * k
	s:bone(A, from, root)
	s:box(A, { 1.0 * k, l1 + 0.36 * k, 1.02 * k }, { 0, -l1 / 2 + 0.14 * k, 0 }, "ink")
	s:bone(B, A, { 0, -l1, 0 })
	s:box(B, { 1.04 * k, l2 * 0.72, 1.06 * k }, { 0, -l2 * 0.3, 0 }, "ink")
	s:box(B, { 1.1 * k, 0.05 * k, 1.12 * k }, { 0, -l2 * 0.42, 0 }, "white", { d = 2, shadow = false })
	s:box(B, { 1.18 * k, 0.11 * k, 1.2 * k }, { 0, -l2 * 0.68, 0 }, "white")
	s:box(B, { 1.12 * k, 0.2 * k, 1.14 * k }, { 0, -l2 * 0.82, 0 }, "ink")
	s:box(B, { 1.18 * k, 0.1 * k, 1.2 * k }, { 0, -l2 * 0.95, 0 }, "white")
	s:bone(H, B, { 0, -l2, 0 })
	if kind == "talon" then
		s:box(H, { 0.92 * k, 0.12 * k, 0.94 * k }, { 0, -0.05 * k, 0 }, "ink")
	else
		s:soft(H, { 0.96 * k, 0.74 * k, 0.9 * k }, { 0, -0.36 * k, 0 }, "white", 0.09 * k)
	end
	if kind ~= "glove" then
		local top = if kind == "talon" then 0 else -0.6
		local claws = if kind == "talon" then 3 else 4
		for i = 0, claws - 1 do
			local x = (i - (claws - 1) / 2) * (0.75 / (claws - 1))
			Ten.thorn(s, H, { x * k, top * k, -0.3 * k }, { x * 1.25 * k, (top - 0.72) * k, -0.56 * k }, 0.25 * k, { "hair", "steel" }, nil)
		end
	end
	s:socket(H, H, { 0, -0.5 * k, -0.2 * k })
	local _ = side
end

-- ───────────── the dial and the wings ─────────────

-- The dial behind its back, seen from the front, r = the black ring, n = of how many pieces. A thin ring of light in it, a mark for every
-- hour, a great one at 12
function Half.dial(s: S, bone: string, r: number, n: number)
	local long = 2 * math.tan(math.pi / n) * 1.03
	for i = 1, n do
		local a = i / n * 360
		local dx, dy = math.cos(rad(a)), math.sin(rad(a))
		s:box(bone, { r * 0.135, r * 1.06 * long, r * 0.1 }, { dx * r, dy * r, 0 }, "coal", { rot = { 0, 0, a } })
		s:box(bone, { r * 0.028, r * 0.91 * long, r * 0.06 }, { dx * r * 0.9, dy * r * 0.9, 0 }, "glow", { rot = { 0, 0, a }, mat = "neon", shadow = false, line = false })
	end
	for i = 1, 11 do
		local a = 90 - i * 30
		s:box(bone, { r * 0.17, r * 0.068, r * 0.04 }, { math.cos(rad(a)) * r * 0.76, math.sin(rad(a)) * r * 0.76, 0 }, "glow", { rot = { 0, 0, a }, mat = "neon", shadow = false, line = false })
	end
	s:box(bone, { r * 0.115, r * 0.2, r * 0.05 }, { 0, r * 0.77, 0 }, "glow", NEON)
	Ten.thorn(s, bone, { 0, r * 0.87, 0 }, { 0, r * 0.95, 0 }, r * 0.115, { "glow" }, NEON, 0.42)
	Ten.thorn(s, bone, { 0, r * 0.67, 0 }, { 0, r * 0.59, 0 }, r * 0.115, { "glow" }, NEON, 0.42)
end

-- One blade of a wing, upwards from its bone. A leaf: black, with a grey edge and a bar of light down its middle. A needle: only the bar
-- with a grey point. plain = a leaf with fewer corners, for the small one
function Half.blade(s: S, bone: string, long: number, wide: number, leaf: boolean, edge: number, plain: boolean?)
	local skin: any = { mat = "neon", shadow = false, line = false }
	if leaf then
		local w = wide / 2
		-- its outline on one side, from the foot to the point
		local shape: { V } = if plain then { { 0, 0.24 }, { 0.92, 0.5 }, { 0.62, 0.81 }, { 0, 1 } } else { { 0, 0.24 }, { 0.72, 0.4 }, { 0.98, 0.58 }, { 0.66, 0.81 }, { 0, 1 } }
		-- filled row by row: a box as wide as its narrower end, and a corner on both sides
		for i = 1, #shape - 1 do
			local a, b = shape[i], shape[i + 1]
			local least, most = math.min(a[1], b[1]), math.max(a[1], b[1])
			if least > 0 then
				s:box(bone, { least * w * 2, (b[2] - a[2]) * long, 0.04 }, { 0, (a[2] + b[2]) / 2 * long, 0 }, "skinWing", skin)
			end
			local from, to = if a[1] > b[1] then a[2] else b[2], if a[1] > b[1] then b[2] else a[2]
			s:mirror(function(side)
				cut(s, bone, { side * least * w, from * long, 0 }, { side * most * w, from * long, 0 }, { side * least * w, to * long, 0 }, 0.04, "skinWing", skin)
				bar(s, bone, { side * a[1] * w, a[2] * long, 0 }, { side * b[1] * w, b[2] * long, 0 }, edge, 0.1, "rim", { shadow = false, line = false })
			end)
		end
		bar(s, bone, { 0, long * 0.1, 0 }, { 0, long * 0.93, 0 }, edge * 1.6, 0.13, "glow", NEON)
	else
		Half.kite(s, bone, { 0, long * 0.14, 0 }, { 0, long, 0 }, edge * 2.4, 0.72, "rim", 0.06, { shadow = false })
		bar(s, bone, { 0, long * 0.12, 0 }, { 0, long * 0.88, 0 }, edge * 1.1, 0.1, "glow", NEON)
	end
end

-- The wings: blades in a fan. Its row says for every blade how many degrees it stands up from the side, how long and how wide it is
-- (0 = a needle). It is moved like the wings of the others: clips shut it, and then it stands straight up behind the back
export type Fan = { name: string, root: V, blades: { V }, edge: number, up: number }
function Half.wing(fan: Fan): Ten.Wing
	local tips, fold = {}, {}
	for i, b in fan.blades do
		tips[i], fold[i] = { b[2], 0 }, b[1] - fan.up
	end
	return { name = fan.name, root = fan.root, wrist = { 0, 0, 0 }, tips = tips, bulge = {}, body = { 0, 0 }, cut = 0, thick = 0, edge = 0, hooks = {}, fold = fold }
end
function Half.fan(s: S, from: string, side: number, L: string, fan: Fan)
	local a = fan.name .. L
	s:bone(a, from, { side * fan.root[1], fan.root[2], fan.root[3] })
	s:bone(a .. "a", a, { 0, 0, 0 })
	for i, b in fan.blades do
		local name = a .. i
		s:bone(name, a .. "a", { 0, 0, 0.05 * (if i % 2 == 0 then 1 else 0) + 0.012 * i }, { 0, 0, side * (b[1] - 90) })
		Half.blade(s, name, b[2], b[3], b[3] > 0.01, fan.edge, fan.edge < 0.06)
	end
end

-- ───────────── what floats round it (drawn every frame, see Kit/Draw) ─────────────
local WHITE, PURE, RED = Ten.WHITE, Color3.fromHex("FFFFFF"), Ten.RED
local IRON, IRON2, PALE = Color3.fromHex("1D1E24"), Color3.fromHex("2A2B33"), Color3.fromHex("8B8C98")
local NIGHT, RIB, FACE = Color3.fromHex("0C0D11"), Color3.fromHex("7C7E8A"), Color3.fromHex("4A4C58") -- wheels as large as houses
local TAU = 2 * math.pi
Half.IRON, Half.PALE = IRON, PALE

-- a gear. Its axis is the y of cf
function Half.gear(d: any, cf: CFrame, r: number, thick: number, dark: Color3?, light: Color3?, alpha: number?)
	local iron = dark or IRON
	d:post(cf, r * 1.68, thick, iron, alpha, "smooth")
	d:post(cf, r * 0.98, thick * 1.14, light or PALE, alpha, "smooth")
	local n = if d.low then 6 else 11
	for i = 1, n do
		d:box(cf * CFrame.Angles(0, i / n * TAU, 0) * CFrame.new(0, 0, -r * 0.92), Vector3.new(r * 0.27, thick * 0.94, r * 0.25), iron, alpha, "smooth")
	end
end

-- A gear as large as a house, that stays black in the sun: grey behind its teeth, so that they are seen before a dark sky
function Half.wheel(d: any, cf: CFrame, r: number, thick: number, alpha: number?)
	local n = if d.low then 7 else 12
	d:post(cf, r * 1.7, thick * 0.9, RIB, alpha)
	d:post(cf, r * 1.6, thick, NIGHT, alpha)
	d:post(cf, r * 0.98, thick * 1.1, RIB, alpha)
	d:post(cf, r * 0.9, thick * 1.16, FACE, alpha)
	for i = 1, n do
		local f = cf * CFrame.Angles(0, i / n * TAU, 0)
		d:box(f * CFrame.new(0, 0, -r * 0.94), Vector3.new(r * 0.29, thick * 0.84, r * 0.34), RIB, alpha)
		if not d.low then
			d:box(f * CFrame.new(0, 0, -r * 0.9), Vector3.new(r * 0.2, thick * 0.96, r * 0.32), NIGHT, alpha)
		end
	end
end

-- the angle of a hand that jumps from second to second and shivers a little when it stops, in turns
function Half.tick(t: number, steps: number): number
	local k, x = math.floor(t), t % 1
	return (k + Ease.back(math.min(1, x * 6)) - 1) / steps
end

-- the red hand over the dial on its back, with a white weight near its end, and the short black one that never moves. r as in Half.dial
function Half.second(d: any, dial: CFrame, t: number, r: number, alpha: number)
	local a = (0.25 - Half.tick(t, 60) * 5) * TAU
	local x, y = math.cos(a), math.sin(a)
	local function on(far: number, z: number): Vector3
		return dial * Vector3.new(x * r * far, y * r * far, z)
	end
	d:beam(on(-0.16, -0.06 * r), on(0.86, -0.06 * r), r * 0.035, RED, alpha, "neon")
	d:beam(on(0.62, -0.05 * r), on(0.76, -0.05 * r), r * 0.075, PURE, alpha, "neon")
	d:post(dial * CFrame.Angles(rad(90), 0, 0), r * 0.2, r * 0.16, IRON, alpha, "smooth")
end

-- the red hand in its monocle. k: how large its head is, 1 = as it is drawn in Half.head
function Half.monocle(d: any, head: CFrame, t: number, k: number, alpha: number)
	local a = (0.25 + Half.tick(t, 60) * 5 + 0.13) * TAU
	local at = Vector3.new(-0.41, 0.645, -0.73)
	d:beam(head * (at * k), head * ((at + Vector3.new(math.cos(a), math.sin(a), 0) * 0.17) * k), 0.032 * k, RED, alpha, "neon")
end

-- White splinters of a broken dial that hang in the air and turn. grow 0 to 1
export type Bits = { n: number, near: number, far: number, low: number, high: number, size: number, seed: number?, spin: number?, drift: number? }
function Half.bits(d: any, at: CFrame, t: number, o: Bits, alpha: number)
	local seed, rand = o.seed or 1, Ease.rand
	for i = 1, if d.low then math.ceil(o.n / 2) else o.n do
		local a, b, c = rand(i * 7 + seed), rand(i * 13 + seed), rand(i * 29 + seed)
		local turn = (i / o.n + a * 0.12) * TAU + t * (o.spin or 0.12)
		local far, high = o.near + (o.far - o.near) * b, o.low + (o.high - o.low) * c + math.sin(t * (0.7 + a) + i) * (o.drift or 0.12)
		local size = o.size * (0.45 + 0.75 * rand(i * 3.7 + seed))
		local cf = at * CFrame.new(math.cos(turn) * far, high, math.sin(turn) * far) * CFrame.Angles(t * (0.3 + a) + i, t * (0.5 - b) + i * 2, i)
		d:box(cf, Vector3.new(size, size * (0.7 + 0.7 * a), size * 0.09), WHITE, alpha, "neon")
	end
end

-- The numbers of a clock as strokes, in heights: { x at the foot, x at the top }
local SIGN: { [string]: { V } } = { I = { { 0, 0 } }, V = { { 0, -0.27 }, { 0, 0.27 } }, X = { { -0.27, 0.27 }, { 0.27, -0.27 } } }
local WIDE: { [string]: number } = { I = 0.27, V = 0.66, X = 0.66 }
local HOURS = { "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII" }
-- where every stroke of the twelve numbers lies: { foot x, foot y, top x, top y } on a dial with radius 1, twelve at +y
local STROKES: { V } = {}
for hour, word in HOURS do
	local a = rad(90 - hour * 30)
	local out, right = Vector2.new(math.cos(a), math.sin(a)), Vector2.new(math.sin(a), -math.cos(a))
	local tall, wide = 0.13, 0
	for k = 1, #word do
		wide += WIDE[string.sub(word, k, k)]
	end
	local x = -wide / 2
	for k = 1, #word do
		local letter = string.sub(word, k, k)
		local mid = x + WIDE[letter] / 2
		for _, line in SIGN[letter] do
			local foot = out * (0.8 - tall / 2) + right * (mid + line[1]) * tall
			local top = out * (0.8 + tall / 2) + right * (mid + line[2]) * tall
			table.insert(STROKES, { foot.X, foot.Y, top.X, top.Y })
		end
		x += WIDE[letter]
	end
end

-- A clock made of light, lying flat: the y of cf looks at the reader, twelve is at its -z. r: how large. open 0 to 1: it writes itself,
-- hour by hour. hand: where the red hand points, in turns, nil for none. plain: only rings and hours, for far away or weak phones.
-- color: what it is written with
export type Clock = { open: number?, hand: number?, plain: boolean?, wide: number?, color: Color3?, long: number? }
function Half.clock(d: any, cf: CFrame, r: number, o: Clock, alpha: number)
	if alpha < 0.02 or r < 0.05 then
		return
	end
	local open, w, paint = o.open or 1, (o.wide or 1) * r, o.color or PURE
	local plain = o.plain or d.low
	d:ring(cf, r, w * 0.03, paint, alpha, if open < 1 then 360 * open else nil)
	d:ring(cf, r * 0.93, w * 0.008, paint, alpha * 0.9)
	d:ring(cf, r * 0.6, w * 0.014, paint, alpha * Ease.at(open, 0.2, 0.5))
	d:ring(cf, r * 0.28, w * 0.01, paint, alpha * Ease.at(open, 0.4, 0.7))
	local function on(x: number, y: number): Vector3
		return cf * Vector3.new(x * r, 0.01, -y * r)
	end
	if plain then
		for i = 1, 12 do
			if i / 12 <= open + 0.01 then
				local a = rad(90 - i * 30)
				d:beam(on(math.cos(a) * 0.73, math.sin(a) * 0.73), on(math.cos(a) * 0.87, math.sin(a) * 0.87), w * 0.03, paint, alpha, "neon")
			end
		end
	else
		local n = #STROKES
		for i, line in STROKES do
			if i / n > open + 0.01 then
				break
			end
			d:beam(on(line[1], line[2]), on(line[3], line[4]), w * 0.012, paint, alpha, "neon")
		end
		for i = 1, 60 do
			if i / 60 <= open and i % 5 ~= 0 then
				local a = rad(90 - i * 6)
				d:beam(on(math.cos(a) * 0.93, math.sin(a) * 0.93), on(math.cos(a) * 0.985, math.sin(a) * 0.985), w * 0.008, paint, alpha * 0.8, "neon")
			end
		end
	end
	if o.hand then
		local a = TAU * (0.25 - o.hand)
		local x, y, long = math.cos(a), math.sin(a), o.long or 0.9
		d:beam(on(-x * 0.2, -y * 0.2), on(x * long, y * long), w * 0.015, RED, alpha, "neon")
	end
end

-- A clock hand as a blade of light and ink from a to b, always turned to who looks: white edges, a black heart, and a thin foot.
-- w: how wide it is where it is widest
local INK, CLEAR, SOLID = Ten.BLACK, Ten.RIM, Ten.SOLID
function Half.hand(d: any, a: Vector3, b: Vector3, w: number, alpha: number)
	local way = b - a
	local mid = a + way * 0.3
	local front = (d.eye.Position - mid).Unit * w * 0.3
	d:lick(mid, mid + way * 0.2, mid + way * 0.44, b, w, 0, CLEAR, SOLID, alpha, "hard")
	d:lick(mid, mid - way * 0.1, mid - way * 0.2, a, w, w * 0.16, CLEAR, SOLID, alpha, "hard")
	d:lick(mid + front, mid + way * 0.14 + front, mid + way * 0.3 + front, a + way * 0.84 + front, w * 0.56, 0, INK, SOLID, alpha, "ink")
	d:lick(mid + front, mid - way * 0.06 + front, mid - way * 0.12 + front, a + way * 0.12 + front, w * 0.56, 0, INK, SOLID, alpha, "ink")
end

Half.IRON2 = IRON2
return Half
