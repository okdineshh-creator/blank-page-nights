--!strict
-- What the Kid and the Adult of Deadweight share: the head with its crack, crown and ram's horns, the red sun, and the black fire.
-- The head is drawn on the bone "Head", chin at y 0, 1.6 wide; the Adult hands in a builder that draws smaller (Ten.scaled).
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Ten = require(script.Parent)
local Ease = Kit.Ease
local NEON, MARK = Ten.NEON, Ten.MARK

type S = Kit.Builder
local Dead = {}

-- the sun on its chest: every ray from the ring outwards, in ring radii
local RAYS = {
	{ { -0.3, 0.9 }, { -0.76, 1.35 }, { -0.4, 1.5 }, { -0.42, 2.1 } }, { { 0.12, 1.0 }, { -0.05, 1.64 }, { 0.6, 2.25 }, { 0.2, 2.95 } },
	{ { 0.76, 0.1 }, { 1.35, 0.17 }, { 1.48, 0.55 }, { 1.85, 0.2 } }, { { 0.8, -0.42 }, { 1.05, -0.6 }, { 1.0, -0.95 }, { 1.62, -0.62 } },
	{ { -0.8, 0.24 }, { -1.28, 0.26 }, { -1.36, 0.95 }, { -1.8, 0.52 } }, { { -0.76, -0.1 }, { -1.28, -0.1 }, { -1.66, -0.7 }, { -2.2, -0.1 } },
	{ { 0.05, -1.0 }, { -0.07, -1.64 }, { 0.54, -2.15 }, { -0.03, -3.0 } }, { { -0.24, -1.0 }, { -0.28, -1.38 }, { -0.76, -1.6 }, { -0.38, -2.2 } },
}

-- the red sun with its star. at = its middle on the bone, r = the radius of the ring, z = the front it lies on
function Dead.sun(s: S, bone: string, at: { number }, r: number, z: number, top: number)
	for i, ray in RAYS do
		local points = {}
		for k, p in ray do
			points[k] = { at[1] + p[1] * r, at[2] + math.min(p[2] * r, top) }
		end
		Ten.bolt(s, bone, points, r * 0.25, z - 0.005)
	end
	Ten.disc(s, bone, r * 2.06, { at[1], at[2], z - 0.01 }, "blood", MARK)
	Ten.disc(s, bone, r * 1.7, { at[1], at[2], z - 0.025 }, "red", NEON)
	Ten.disc(s, bone, r * 1.04, { at[1], at[2], z - 0.04 }, "blood", MARK)
	Ten.star(s, bone, { at[1], at[2], z - 0.065 }, r * 0.5, "glow", 0, NEON, 0.42, 0.03)
end

function Dead.head(s: S)
	local size = { 1.6, 1.28, 1.28 }
	Ten.skull(s, "Head", size, { 0, 0.64, 0 }, 0.16, "skin")
	local face = -0.655
	s:mirror(function(side)
		Ten.eye(s, "Head", side, { side * 0.36, 0.63 }, 0.52, 0.37, face - 0.012)
		Ten.lids(s, "Head", side, { side * 0.36, 0.62 }, 0.5, 0.3, face - 0.012, 0.055)
		Ten.brow(s, "Head", side, { 0.05, 0.82 }, { 0.56, 1.12 }, 0.21, face - 0.032)
	end)
	s:tri("Head", { -0.05, 0.39, face - 0.012 }, { 0.05, 0.39, face - 0.012 }, { 0, 0.49, face - 0.012 }, 0.03, "fold", MARK)
	Ten.grin(s, "Head", { 0, 0.31 }, 0.8, face, "skin")
	Ten.maw(s, "Head", { 0, 0.44 }, 0.8, face, "skin")
	-- the crack through its left eye, from the hair to the chin
	Ten.bolt(s, "Head", { { -0.48, 1.27 }, { -0.42, 1.12 }, { -0.55, 0.95 }, { -0.4, 0.74 }, { -0.52, 0.55 }, { -0.34, 0.32 }, { -0.42, 0.05 } }, 0.058, face - 0.075, nil, 0.022)
	s:box("Head", { 0.09, 0.09, 0.03 }, { -0.71, 0.56, face }, "ink", { rot = { 0, 0, 45 }, d = 2, shadow = false, line = false })

	-- hair: a round black cap, a parted fringe that sweeps to both sides, long strands beside the face
	Ten.cap(s, "Head", size, "hair")
	local z = -0.74
	for _, l in {
		{ 0.3, 1.38, 0.82, 0.72, 0.6, 0 }, { 0.1, 1.44, 0.5, 0.98, 0.5, -0.03 }, { -0.04, 1.5, 0.12, 1.06, 0.36, -0.05 },
		{ -0.44, 1.38, -0.86, 0.76, 0.56, 0 }, { -0.24, 1.44, -0.62, 1.02, 0.46, -0.03 }, { -0.12, 1.5, -0.26, 1.12, 0.34, -0.05 },
	} do
		Ten.lock(s, "Head", { l[1], l[2], z - 0.06 }, { l[3], l[4], z + l[6] }, l[5], "hair", 0.16)
	end
	s:mirror(function(side)
		Ten.lock(s, "Head", { side * 0.8, 1.3, -0.44 }, { side * 0.93, 0.08, -0.62 }, 0.3, "hair", 0.2)
		Ten.lock(s, "Head", { side * 0.84, 1.24, -0.16 }, { side * 1.0, -0.12, -0.3 }, 0.4, "hair", 0.18, nil, { 1, 0, 0 })
		Ten.lock(s, "Head", { side * 0.84, 1.1, 0.3 }, { side * 0.96, -0.2, 0.34 }, 0.5, "hair", 0.18, { d = 2 }, { 1, 0, 0 })
	end)
	-- the crown: two rows of spikes, dark at the foot and pale at the point, the tallest in the middle
	for i = 0, 12 do
		local x = i / 12 * 2 - 1 -- from one ear to the other
		local wild = Ease.rand(i * 3 + 5)
		local tall = 1.5 * (1 - 0.56 * x * x) * (0.72 + 0.36 * wild)
		local lean = math.rad(x * 56 + (wild - 0.5) * 16)
		local row = if i % 2 == 0 then -0.2 else 0.22
		local foot = { x * 0.62, 1.22 - 0.16 * x * x, row }
		Ten.thorn(s, "Head", foot, { foot[1] + math.sin(lean) * tall, foot[2] + math.cos(lean) * tall, row * 1.7 }, 0.6 - 0.14 * math.abs(x), { "hair", "ash", "pale" }, if i % 4 == 1 then { d = 2 } else nil)
	end

	-- ram's horns: out, round and forward again, ending in a long pale point
	s:mirror(function(side)
		local points = {}
		for i, p in { { 0.72, 1.2, 0.16, 0.34 }, { 1.12, 1.48, 0.14, 0.42 }, { 1.5, 1.32, 0.06, 0.42 }, { 1.64, 0.9, -0.04, 0.4 }, { 1.54, 0.48, -0.2, 0.36 }, { 1.36, 0.3, -0.38, 0.32 } } do
			points[i] = { side * p[1], p[2], p[3], p[4] }
		end
		local spots, gap = Devil.spline(points, 8)
		for i, p in spots do
			local rot = Devil.lay({ p.up.X, p.up.Y, p.up.Z }, { 0, 0, -1 }, if i % 2 == 0 then 18 else 0)
			s:cyl("Head", p.d, gap * 1.12, { p.at.X, p.at.Y, p.at.Z }, if i < 5 then "slate" else "ash", { rot = rot })
		end
		Ten.thorn(s, "Head", { side * 1.38, 0.26, -0.34 }, { side * 2.04, 1.02, -0.72 }, 0.36, { "ash", "pale" })
	end)
	s:socket("Mouth", "Head", { 0, 0.3, -0.8 })
end

-- Black shards with white edges behind the body. middle: the chest; k: how big (1 = the Kid)
local SHARDS = { { -13, 4.7, 1.1 }, { 16, 4.4, 1.0 }, { -32, 3.7, 0.86 }, { 40, 3.4, 0.8 }, { 124, 2.7, 0.7 }, { -122, 2.8, 0.7 }, { 160, 2.0, 0.6 } }
function Dead.fire(d: any, middle: Vector3, t: number, k: number, alpha: number)
	local away = middle - d.eye.Position
	away = Vector3.new(away.X, 0, away.Z)
	away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
	local right = away:Cross(Vector3.yAxis)
	local rows: { { number } } = {}
	for i, row in SHARDS do
		rows[i] = { row[1], row[2] * k, row[3] * k }
	end
	Ten.shards(d, middle + away * 0.95 * k, right, Vector3.yAxis, t, rows, 1.15, alpha, 0.055 * k)
end

return Dead
