--!strict
-- What the old war left in the land: weapons as big as hills, broken bells, stones that still float. The story behind each
-- of them is in the kingdom's history (docs in the shared folder: world-look/HISTORY.md).
local Kit = require(script.Parent.Kit)
local Stone = require(script.Parent.Stone)
type W = Kit.Kit

local Relic = {}

local sin, cos, rad = math.sin, math.cos, math.rad

local palette: { [string]: string } = {
	bronze = "6B5A38 rock metal", bronzeB = "57503A rock rust", bronzeEdge = "8E7440 light metal", verdigris = "4C6B5E rock rust",
	steel = "6E737C rock metal", steelB = "5A5F69 rock metal", steelEdge = "9AA0A9 rock metal", grip = "3A2A26 wood leather",
	islandRock = "68666A rock slate", islandRockB = "57565C rock slate", islandTop = "55663A leaf grass",
	bone = "C9BFA8 wall sandstone", boneB = "B3A68D wall sandstone",
}
Relic.palette = palette

-- a shape turned on a wheel: profile = { { radius, height }, … } from bottom to top, n flat sides, thick = how thick the shell
-- is. keep(level, side) = false leaves a piece out
function Relic.shell(w: W, n: number, profile: { { number } }, thick: number, color: (number, number) -> string, keep: ((number, number) -> boolean)?)
	for i = 1, #profile - 1 do
		local r0, y0, r1, y1 = profile[i][1], profile[i][2], profile[i + 1][1], profile[i + 1][2]
		local long = math.sqrt((r1 - r0) ^ 2 + (y1 - y0) ^ 2)
		local lean = -math.deg(math.atan2(r1 - r0, y1 - y0))
		local wide = 2 * math.max(r0, r1) * math.tan(math.pi / n) * 1.03
		for k = 1, n do
			if not keep or keep(i, k) then
				w:put(0, 0, 0, k * 360 / n, function()
					w:box(wide, long * 1.04, thick, 0, (y0 + y1) / 2, -(r0 + r1) / 2, color(i, k), { r = { lean, 0, 0 } })
				end)
			end
		end
	end
end

-- Old Dolour, the war bell: d wide at its mouth, hanging from y = 0 downward. It was rung once, and split
function Relic.bell(w: W, d: number, glow: string)
	local r = d / 2
	local profile = { { r, -d * 1.02 }, { r * 0.86, -d * 0.88 }, { r * 0.74, -d * 0.7 }, { r * 0.66, -d * 0.5 }, { r * 0.6, -d * 0.3 }, { r * 0.48, -d * 0.14 }, { r * 0.24, -d * 0.04 } }
	-- one bite is missing from the rim on the side that faces -z, and the crack runs up from there
	Relic.shell(w, 16, profile, d * 0.035, function(i, k)
		return if (i * 7 + k * 5) % 9 == 0 then "verdigris" elseif (i + k) % 4 == 0 then "bronzeB" else "bronze"
	end, function(i, k)
		return not (i == 1 and (k == 16 or k == 1))
	end)
	-- the light that is still inside
	w:cyl(d * 0.56, d * 0.5, 0, -d * 0.62, 0, glow, { shade = false })
	local crack = { { 0.02, -0.9, 0.86 }, { -0.05, -0.76, 0.785 }, { 0.03, -0.64, 0.73 }, { -0.03, -0.53, 0.685 }, { 0.05, -0.42, 0.655 }, { 0.01, -0.33, 0.625 } }
	for i = 1, #crack - 1 do
		local a, b = crack[i], crack[i + 1]
		w:bar(a[1] * d, a[2] * d, -a[3] * r - d * 0.012, b[1] * d, b[2] * d, -b[3] * r - d * 0.012, d * (0.034 - i * 0.004), glow, { shade = false }, false, d * 0.03)
	end
	for i, y in { -0.98, -0.7, -0.3 } do
		local at = ({ 1.02, 0.79, 0.635 })[i] * r
		w:around(16, at, function(k)
			if not (i == 1 and (k == 1 or k == 2)) then
				w:box(2 * at * math.tan(math.pi / 16) * 1.04, d * 0.035, d * 0.03, 0, y * d, 0, "bronzeEdge")
			end
		end, 0, 360)
	end
	-- writing around its waist
	w:around(16, r * 0.735, function(k)
		if k > 1 then
			Stone.glyph(w, 0, -d * 0.6, 0, d * 0.055, glow)
		end
	end, 0, 360)
	-- the crown it hangs by
	w:post(d * 0.3, d * 0.06, 0, -d * 0.04, 0, "bronzeB")
	for k = 0, 2 do
		w:put(0, 0, 0, k * 60, function()
			Stone.arch(w, d * 0.2, d * 0.13, d * 0.045, d * 0.05, 5, "bronzeEdge")
		end)
	end
	-- the clapper
	w:post(d * 0.03, d * 0.9, 0, -d * 1.0, 0, "steelB")
	w:ball(d * 0.13, d * 0.13, d * 0.13, 0, -d * 1.06, 0, "steelB")
end

-- a colossal sword standing on its point, h studs long, point at y = 0. glow = the writing on the blade
function Relic.sword(w: W, h: number, glow: string)
	local wide, thick, long = h * 0.12, h * 0.034, h * 0.66
	-- the blade: four long wedges make a diamond, so each side catches the light on its own
	for side = -1, 1, 2 do
		for face = -1, 1, 2 do
			local at = CFrame.fromMatrix(Vector3.new(side * wide / 4, h * 0.06 + long / 2, face * thick / 4), Vector3.new(0, -face * side, 0), Vector3.new(0, 0, face), Vector3.new(-side, 0, 0))
			w:place("wedge", long, thick / 2, wide / 2, at, if side * face > 0 then "steel" else "steelB")
		end
	end
	-- the point, in the ground
	w:put(0, h * 0.06, 0, 0, function()
		w:spire(wide, h * 0.13, thick, 0, 0, 0, "steelEdge")
	end, 180)
	w:on(wide * 0.12, long * 0.96, thick * 1.06, 0, h * 0.08, 0, "steelB")
	for k = 1, 9 do
		for face = -1, 1, 2 do
			Stone.glyph(w, 0, h * (0.14 + k * 0.058), face * thick * 0.56, h * 0.02, glow)
		end
	end
	-- the guard, the grip and the ring at its end
	w:put(0, h * 0.72, 0, 0, function()
		w:box(h * 0.24, h * 0.034, thick * 1.7, 0, 0, 0, "bronzeEdge")
		w:box(h * 0.1, h * 0.06, thick * 2, 0, 0, 0, "bronze")
		for side = -1, 1, 2 do
			w:box(h * 0.045, h * 0.045, thick * 1.9, side * h * 0.12, 0, 0, "bronze", { r = { 0, 0, 45 } })
			w:box(h * 0.08, h * 0.022, thick * 1.4, side * h * 0.135, -h * 0.028, 0, "bronzeEdge", { r = { 0, 0, side * 40 } })
		end
		w:box(h * 0.035, h * 0.035, thick * 2.3, 0, 0, 0, glow, { r = { 0, 0, 45 }, shade = false })
		w:post(h * 0.026, h * 0.17, 0, h * 0.02, 0, "grip")
		for k = 1, 5 do
			w:post(h * 0.031, h * 0.008, 0, h * (0.025 + k * 0.028), 0, "bronzeB")
		end
		w:put(0, h * 0.215, 0, 0, function()
			for k = 0, 7 do
				w:box(h * 0.026, h * 0.014, thick * 0.9, sin(rad(k * 45)) * h * 0.028, cos(rad(k * 45)) * h * 0.028, 0, "bronzeEdge", { r = { 0, 0, -k * 45 } })
			end
		end)
	end)
end

-- a spear as long as a street, point at y = 0, shaft up
function Relic.spear(w: W, h: number, glow: string)
	for k = 0, 1 do
		w:put(0, h * 0.18, 0, k * 90, function()
			w:spire(h * 0.075, h * 0.18, h * 0.018, 0, 0, 0, if k == 0 then "steel" else "steelB")
		end, 180)
	end
	w:post(h * 0.034, h * 0.05, 0, h * 0.17, 0, "bronzeEdge")
	w:post(h * 0.024, h * 0.74, 0, h * 0.2, 0, "grip")
	for k = 1, 5 do
		w:post(h * 0.03, h * 0.012, 0, h * (0.2 + k * 0.12), 0, "bronze")
	end
	w:box(h * 0.02, h * 0.02, h * 0.04, 0, h * 0.2, 0, glow, { r = { 0, 0, 45 }, shade = false })
end

-- a great helm half sunk in the ground, d wide. Its eyes still burn
function Relic.helm(w: W, d: number, glow: string)
	local r = d / 2
	Relic.shell(w, 14, { { r, -d * 0.2 }, { r * 1.02, d * 0.34 }, { r * 0.92, d * 0.62 }, { r * 0.62, d * 0.84 }, { r * 0.18, d * 0.94 } }, d * 0.04, function(i, k)
		return if (i * 5 + k * 3) % 7 == 0 then "bronzeB" elseif (i + k) % 3 == 0 then "steelB" else "steel"
	end)
	w:box(d * 0.86, d * 0.09, d * 0.3, 0, d * 0.4, -r * 0.8, "hole", { shade = false })
	for side = -1, 1, 2 do
		w:box(d * 0.16, d * 0.035, d * 0.05, side * d * 0.19, d * 0.4, -r * 1.02, glow, { r = { 0, 0, -side * 8 }, shade = false })
		-- broken horns
		w:bar(side * r * 0.9, d * 0.6, 0, side * r * 1.5, d * 0.76, -d * 0.06, d * 0.14, "boneB")
		w:bar(side * r * 1.46, d * 0.74, -d * 0.06, side * r * 1.72, d * 1.02, -d * 0.1, d * 0.09, "bone")
	end
	w:box(d * 0.1, d * 0.62, d * 0.16, 0, d * 0.1, -r * 1.02, "bronzeEdge")
	w:put(0, 0, 0, 0, function()
		for k = 0, 5 do
			local a = rad(-50 + k * 26)
			w:box(d * 0.05, d * 0.2, d * 0.26, 0, d * 0.42 + cos(a) * d * 0.52, sin(a) * d * 0.5, "bronzeEdge", { r = { math.deg(a), 0, 0 } })
		end
	end)
end

-- a round shield, d wide, standing on its edge and leaning back
function Relic.shield(w: W, d: number, glow: string)
	w:put(0, d * 0.42, 0, 0, function()
		w:cyl(d, d * 0.04, 0, 0, 0, "steelB", { r = { 90, 0, 0 } })
		w:cyl(d * 0.72, d * 0.05, 0, 0, -d * 0.01, "bronze", { r = { 90, 0, 0 } })
		w:cyl(d * 0.6, d * 0.05, 0, 0, -d * 0.02, "steel", { r = { 90, 0, 0 } })
		w:ball(d * 0.24, d * 0.24, d * 0.24, 0, 0, -d * 0.01, "bronzeEdge")
		for k = 0, 11 do
			local a = rad(k * 30)
			w:box(d * 0.05, d * 0.05, d * 0.07, sin(a) * d * 0.43, cos(a) * d * 0.43, 0, "bronzeEdge", { r = { 0, 0, 45 - k * 30 } })
		end
		for k = 0, 5 do
			w:put(0, 0, -d * 0.05, 0, function()
				Stone.glyph(w, 0, d * 0.21, 0, d * 0.05, glow)
			end, 0, k * 60)
		end
	end, 24)
end

-- a standing stone with old writing that wakes when somebody comes near
function Relic.stone(w: W, h: number, glow: string)
	local lean = w:rand(-5, 5)
	w:put(0, -h * 0.05, 0, 0, function()
		w:on(h * 0.3, h * 0.62, h * 0.17, 0, 0, 0, "cragB")
		w:on(h * 0.27, h * 0.3, h * 0.155, h * 0.005, h * 0.6, 0, "cragA")
		w:wedge(h * 0.155, h * 0.16, h * 0.27, h * 0.005, h * 0.9, 0, "cragA", { r = { 0, 90, 0 } })
		w:on(h * 0.4, h * 0.1, h * 0.27, 0, 0, 0, "cragC", { r = { 0, 4, 2 } })
		for face = 0, 1 do
			w:put(0, 0, 0, face * 180, function()
				w:moving("wake", 0.12, 1, function()
					for k = 0, 3 do
						Stone.glyph(w, w:rand(-0.03, 0.03) * h, h * (0.26 + k * 0.165), -h * 0.088, h * 0.075, glow)
					end
				end, 26)
			end)
		end
	end, lean, w:rand(-4, 4))
end

-- a piece of the old wall that never came down: a floating rock s wide, on a chain. drop = how far down the chain goes
function Relic.island(w: W, s: number, drop: number, glow: string, top: (() -> ())?)
	w:moving("bob", s * 0.035, 9, function()
		-- blades of rock that point down, and a worn top
		for k, b in { { 0, 0, 0.84, 0.72, 0.66, 20 }, { 0.17, 0.09, 0.5, 1, 0.44, 52 }, { -0.2, -0.06, 0.52, 0.56, 0.46, -14 }, { 0.02, -0.2, 0.46, 0.44, 0.4, 70 } } do
			w:put(b[1] * s, s * 0.02, b[2] * s, b[6], function()
				w:spire(b[3] * s, b[4] * s, b[5] * s, 0, 0, 0, if k % 2 == 0 then "islandRockB" else "islandRock", { tint = -0.05 * k })
			end, 180)
		end
		w:box(s * 0.74, s * 0.14, s * 0.56, 0, s * 0.03, 0, "islandRock", { r = { 3, 16, -3 } })
		w:box(s * 0.5, s * 0.16, s * 0.66, s * 0.06, s * 0.04, 0, "islandRockB", { r = { -3, -24, 3 } })
		w:box(s * 0.66, s * 0.05, s * 0.5, 0, s * 0.1, 0, "islandTop", { r = { 3, 16, -3 }, shade = false })
		for k = 0, 2 do
			Stone.glyph(w, (k - 1) * s * 0.15, -s * 0.12 + (k % 2) * s * 0.04, -s * 0.3, s * 0.075, glow)
		end
		if drop > 0 then
			w:post(s * 0.16, s * 0.05, 0, -s * 0.98, 0, "iron")
			Stone.chain(w, { 0, -s * 0.95, 0 }, { w:rand(-0.2, 0.2) * s, -s * 0.95 - drop, 0 }, 0, s * 0.17)
		end
		if top then
			w:put(0, s * 0.1, 0, 0, top)
		end
	end, 0, w:tempo())
end

-- a wing of stone, h studs high, that opens toward +x (side = 1) or -x (side = -1): three rows of feathers from one root
function Relic.wing(w: W, h: number, side: number, glow: string)
	w:on(h * 0.42, h * 0.07, h * 0.34, 0, 0, 0, "base")
	w:on(h * 0.36, h * 0.08, h * 0.28, 0, h * 0.07, 0, "stoneB")
	w:on(h * 0.39, h * 0.02, h * 0.31, 0, h * 0.15, 0, "trimStone")
	for k = -2, 2 do
		Stone.glyph(w, k * h * 0.065, h * 0.11, -h * 0.142, h * 0.028, glow)
	end
	w:put(-side * h * 0.05, h * 0.16, 0, 0, function()
		for row, r in { { 9, 0.86, 0.09, 0.075, 72 }, { 8, 0.6, 0.085, 0.02, 64 }, { 6, 0.37, 0.085, -0.035, 56 } } do
			for k = 0, r[1] - 1 do
				local t = k / (r[1] - 1)
				local long = h * r[2] * (1 - 0.42 * t * t) * w:rand(0.95, 1.03)
				local whole = row > 1 or w:rand() > 0.24
				if not whole then
					long *= w:rand(0.6, 0.8)
				end
				local color = if row == 2 then "stoneB" elseif (k + row) % 3 == 0 then "trimStone" else "stone"
				w:put(0, 0, h * (r[4] + (k % 2) * 0.012), 0, function()
					w:on(h * r[3], long, h * 0.03, 0, 0, 0, color, { tint = -0.05 * (k % 2) })
					if whole then
						w:box(h * r[3] * 0.71, h * r[3] * 0.71, h * 0.029, 0, long, 0, color, { r = { 0, 0, 45 }, tint = -0.05 * (k % 2) })
					end
					w:fine(function()
						w:on(h * 0.01, long * 0.98, h * 0.036, 0, 0, 0, "base", { shade = false })
					end)
				end, 0, side * (8 - r[5] * t))
			end
		end
		-- the shoulder it grows from
		w:box(h * 0.17, h * 0.17, h * 0.16, 0, h * 0.02, -h * 0.01, "stoneB", { r = { 0, 0, 45 } })
		w:box(h * 0.11, h * 0.11, h * 0.18, 0, h * 0.02, -h * 0.012, "trimStone", { r = { 0, 0, 45 } })
		w:box(h * 0.05, h * 0.05, h * 0.19, 0, h * 0.02, -h * 0.012, glow, { r = { 0, 0, 45 }, shade = false })
	end)
end

-- an anchor as high as a tower, standing on its crown
function Relic.anchor(w: W, h: number, glow: string)
	w:on(h * 0.062, h * 0.86, h * 0.05, 0, h * 0.03, 0, "steelB")
	w:on(h * 0.05, h * 0.84, h * 0.05, 0, h * 0.03, 0, "steel", { r = { 0, 45, 0 } })
	w:box(h * 0.11, h * 0.11, h * 0.085, 0, h * 0.045, 0, "rustIron", { r = { 0, 0, 45 } })
	for side = -1, 1, 2 do
		local x0, y0 = 0, h * 0.045
		for k = 1, 6 do
			local a = k / 6 * 1.3
			local x, y = side * h * 0.35 * sin(a), h * (0.045 + 0.32 * (1 - cos(a)))
			w:bar(x0, y0, 0, x, y, 0, h * (0.078 - k * 0.005), if k % 3 == 0 then "rustIron" else "steelB", nil, false, h * (0.066 - k * 0.004))
			x0, y0 = x, y
		end
		-- the fluke
		w:put(x0, y0, 0, 0, function()
			w:spire(h * 0.2, h * 0.17, h * 0.035, 0, 0, 0, "steel")
			w:put(0, 0, 0, 0, function()
				w:spire(h * 0.2, h * 0.09, h * 0.035, 0, 0, 0, "steelB")
			end, 180)
		end, 0, side * -34)
	end
	-- the bar across, with iron bands
	w:box(h * 0.44, h * 0.05, h * 0.05, 0, h * 0.79, 0, "grip")
	for _, x in { -0.21, -0.12, 0.12, 0.21 } do
		w:box(h * 0.022, h * 0.064, h * 0.064, x * h, h * 0.79, 0, "rustIron")
	end
	w:box(h * 0.1, h * 0.09, h * 0.085, 0, h * 0.79, 0, "bronze")
	-- the ring
	for k = 0, 11 do
		local a = rad(k * 30)
		w:box(h * 0.044, h * 0.026, h * 0.03, sin(a) * h * 0.07, h * 0.945 + cos(a) * h * 0.07, 0, "rustIron", { r = { 0, 0, -k * 30 } })
	end
	for k = 0, 4 do
		w:on(h * 0.074, h * 0.016, h * 0.064, 0, h * (0.17 + k * 0.125), 0, "bronzeEdge")
		for face = -1, 1, 2 do
			Stone.glyph(w, 0, h * (0.235 + k * 0.125), face * h * 0.0365, h * 0.032, glow)
		end
	end
end

-- a mast that catches lightning, h studs high: four iron legs, copper rings, and sparks that jump between them
function Relic.rod(w: W, h: number, glow: string, pale: string)
	w:on(h * 0.26, h * 0.06, h * 0.26, 0, -h * 0.02, 0, "base")
	for k = 0, 3 do
		w:put(0, 0, 0, k * 90, function()
			w:bar(h * 0.1, h * 0.03, h * 0.1, h * 0.018, h * 0.62, h * 0.018, h * 0.018, "iron")
			w:fine(function()
				w:bar(h * 0.082, h * 0.16, h * 0.082, -h * 0.082, h * 0.16, h * 0.082, h * 0.012, "iron", { shade = false })
				w:bar(h * 0.055, h * 0.36, h * 0.055, -h * 0.055, h * 0.36, h * 0.055, h * 0.012, "iron", { shade = false })
			end)
		end)
	end
	w:post(h * 0.026, h * 0.92, 0, 0, 0, "iron")
	for k = 0, 3 do
		w:post(h * (0.17 - k * 0.03), h * 0.012, 0, h * (0.62 + k * 0.08), 0, "bronzeEdge")
	end
	w:box(h * 0.05, h * 0.05, h * 0.05, 0, h * 0.93, 0, glow, { r = { 45, 0, 45 }, shade = false })
	w:spire(h * 0.024, h * 0.09, h * 0.024, 0, h * 0.95, 0, "bronzeEdge")
	for i = 0, 1 do
		w:moving("blink", 1, 2.6 + i * 1.9, function()
			local x, y, z = sin(i * 3) * h * 0.08, h * 0.62, cos(i * 3) * h * 0.08
			for k = 1, 5 do
				local far = h * 0.07 * (1 - k / 5)
				local nx, ny, nz = sin(i * 3 + k * 1.7) * far, h * (0.62 + k * 0.062), cos(i * 3 + k * 1.7) * far
				w:bar(x, y, z, nx, ny, nz, h * 0.012, pale, { shade = false })
				x, y, z = nx, ny, nz
			end
		end)
	end
end

-- a war kite of the old riders: a dark sail s studs wide at b, on a chain from a. turn = where its face looks
function Relic.kite(w: W, a: { number }, b: { number }, s: number, turn: number, cloth: string, edge: string)
	local period, phase, reach = 10 + s * 0.14, w:tempo(), s * 0.14
	local function sail(wide: number, up: number, down: number, z: number, color: string)
		for side = -1, 1, 2 do
			w:wedge(s * 0.018, up, wide / 2, side * wide / 4, 0, z, color, { r = { 0, -90 * side, 0 }, shade = false, tint = if side > 0 then -0.12 else 0 })
			w:wedge(s * 0.018, down, wide / 2, side * wide / 4, -down, z, color, { r = { 0, -90 * side, 180 }, shade = false, tint = if side > 0 then -0.2 else -0.08 })
		end
	end
	w:tether(a, b, s * 0.014, "iron", reach, period, phase)
	w:put(b[1], b[2], b[3], turn, function()
		w:put(0, 0, 0, 0, function()
			w:moving("kite", 0, period, function()
				sail(s, s * 0.2, s * 0.62, 0, cloth)
				sail(s * 1.06, s * 0.225, s * 0.66, s * 0.016, edge)
				sail(s * 0.44, s * 0.5, s * 0.2, s * 0.03, cloth)
				w:box(s * 0.026, s * 1.16, s * 0.03, 0, -s * 0.06, s * 0.04, "timber", { shade = false })
				w:box(s * 1.04, s * 0.022, s * 0.03, 0, 0, s * 0.04, "timber", { shade = false })
				w:put(0, -s * 0.1, -s * 0.02, 0, function()
					Stone.emblem(w, s * 0.36, "goldBright", true)
				end)
			end, reach, phase)
		end, -18)
		for k = 1, 5 do
			for side = -1, 1, 2 do
				w:put(side * s * 0.09, -s * (0.56 + k * 0.13), s * (0.17 + k * 0.045), 0, function()
					w:moving("kite", k, period, function()
						w:box(s * 0.07, s * 0.15, s * 0.012, 0, 0, 0, if k % 2 == 0 then edge else cloth, { r = { 14, 0, side * 5 }, shade = false })
					end, reach, phase)
				end)
			end
		end
	end)
end

return Relic
