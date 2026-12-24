--!strict
-- Naberius changes inside a room of his own. Six windows shut round the Kid, click after click, until there is a cube without a
-- way out. Then it unfolds: the walls fall outward, and he stands on them with the lid behind him, a window as high as a house.
-- Kit/Change draws what all devils share, this is drawn on top of it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Devil = require(ReplicatedStorage.Shared.Looks.Devil)
local Ease = Kit.Ease
local T = Kit.Change.Times
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, PALE, DEEP, BLACK, BLUE = hex("F2F7FF"), hex("B4C8F2"), hex("3440A8"), hex("0C0D14"), hex("7F9CF0")
local UP = Vector3.new(0, 1, 0)
local HALF, TAU = math.pi / 2, 2 * math.pi
local GLASS: { Color3 } = { hex("8FA6FF"), hex("5A48C8"), hex("23276E") }
local MIST: { Color3 } = { hex("6E86E8"), hex("2A3590"), hex("0C1030") }
local STAR: { Color3 } = { hex("F2F7FF"), hex("9DB6FF"), hex("3A46B8") }
local BARE: Devil.Night = { pane = hex("0E1236"), glow = GLASS, frame = PALE, star = WHITE, seed = 9, stars = 10, deep = 2.2, bare = true }

local function square(d: D, cf: CFrame, half: number, wide: number, color: Color3, alpha: number)
	for i = 0, 3 do
		d:box(cf * CFrame.Angles(0, i * HALF, 0) * CFrame.new(0, 0, -half), Vector3.new(half * 2 + wide, 0.12, wide), color, alpha)
	end
end

local function shock(d: D, cf: CFrame, x: number, r0: number, r1: number, wide: number)
	if x > 0 and x < 1 then
		local r = Ease.lerp(r0, r1, Ease.outQuint(x))
		square(d, cf, r, math.max(0.08, wide * 0.2 * (1 - x)), WHITE, 1 - x)
		square(d, cf * CFrame.new(0, -0.04, 0), math.max(0.2, r - wide * 0.6 * (1 - x)), wide * (1 - x), DEEP, 0.4 * (1 - x))
	end
end

-- the walls of the room: the way from the middle to each. The lid comes last
local WALLS = { CFrame.Angles(0, math.pi, 0), CFrame.Angles(0, HALF, 0), CFrame.Angles(0, -HALF, 0), CFrame.identity }

local Own = {}

function Own.change(d: D, t: number, c: any)
	local tall: number = c.tall
	local q = tall * 0.4 -- half a side
	local ground: CFrame = c.root
	local floor = ground * CFrame.new(0, 0.16, 0)
	local mid = ground * CFrame.new(0, q + 0.16, 0)
	local out = t - T.burst
	local thick = tall * 0.018
	-- it draws itself together, like the shell inside it, and then
	local breath = 1 - 0.07 * Ease.inCubic(Ease.at(t, T.burst - 0.09, T.burst)) + 0.03 * math.sin(Ease.at(t, T.shut, T.burst) * TAU * 2)
	if out < 0 then
		for i = 0, 5 do
			local begins = 0.2 + 0.115 * i
			local x = Ease.at(t, begins, begins + 0.17)
			if x > 0 then
				local far = 1 + 2.1 * (1 - Ease.back(x))
				local size = 2 * q * breath * (0.25 + 0.75 * Ease.outCubic(x))
				local turn = CFrame.Angles(0, 0, HALF * (1 - Ease.back(x)))
				local cf: CFrame
				if i == 0 then
					cf = mid * CFrame.new(0, -q * breath * far, 0) * CFrame.Angles(-HALF, 0, 0) * turn
				elseif i == 5 then
					cf = mid * CFrame.new(0, q * breath * far, 0) * CFrame.Angles(HALF, 0, 0) * turn
				else
					cf = mid * WALLS[i] * CFrame.new(0, 0, -q * breath * far) * turn
				end
				local front = i > 0 and i < 5 and (cf.Position - mid.Position):Dot(d.eye.Position - mid.Position) > 0
				Devil.sash(d, cf, size, size, t, (if front then 0.3 else 0.8) * math.min(1, x * 2), 1, thick, BLACK, BARE)
				-- the click
				local k = Ease.at(t, begins + 0.15, begins + 0.34)
				if k > 0 and k < 1 then
					shock(d, cf * CFrame.Angles(HALF, 0, 0), k, size * 0.5, size * 0.72, tall * 0.1)
				end
			end
		end
		local close = Ease.at(t, 0.5, T.burst)
		d:light(mid.Position, BLUE, tall * 2.4, 1.2 * close)
		d:emit("mist", CFrame.new(floor.Position + UP * 0.5), Vector3.new(q * 3, 0.4, q * 3), tall * 0.16, 1.4 * close, MIST)
		return
	end
	-- it unfolds
	local gone = Ease.inCubic(Ease.at(out, 1.7, 2.2))
	if gone < 1 then
		local x = Ease.at(out, 0, 0.34)
		local down = x * x * x
		local jump = if out > 0.34 then 0.1 * math.exp(-8 * (out - 0.34)) * math.abs(math.sin((out - 0.34) * 22)) else 0
		for i = 1, 4 do
			local foot = floor * WALLS[i] * CFrame.new(0, 0, -q)
			local cf = foot * CFrame.Angles(-HALF * (down - jump), 0, 0) * CFrame.new(0, q * (1 - gone), 0)
			Devil.sash(d, cf, 2 * q, 2 * q * (1 - gone), t, 0.95, 1, thick, BLACK, BARE)
			local h = out - 0.34
			if h > 0 and h < 0.12 then
				d:emit("dust", (foot * CFrame.new(0, 0.3, -q)).Position, Vector3.new(q * 2, 0.4, q * 2), tall * 0.16, 1.6)
			end
		end
		Devil.sash(d, floor * CFrame.new(0, -0.04, 0) * CFrame.Angles(-HALF, 0, 0), 2 * q, 2 * q * (1 - gone), t, 0.95, 1, thick, BLACK, BARE)
		d:light(floor.Position + UP * tall * 0.2, BLUE, tall * 2.6, 1.3 * (1 - gone))
		shock(d, floor * CFrame.new(0, 0.1, 0), Ease.at(out, 0.34, 0.86), q * 3, q * 5, tall * 0.22)
	end
	-- the lid is behind him now. It is gone before the camera flies back through there
	local rise = Ease.outCubic(Ease.at(out, 0, 0.36))
	local shut = 1 - Ease.inCubic(Ease.at(out, 0.84, 1.06))
	if shut > 0.02 then
		local a = mid * CFrame.new(0, q, 0) * CFrame.Angles(HALF, 0, 0)
		local b = ground * CFrame.new(0, tall * 0.7, tall * 0.62)
		local cf = CFrame.new(a.Position:Lerp(b.Position, rise) + UP * tall * 0.5 * Ease.bump(rise)) * (a.Rotation:Lerp(b.Rotation, rise))
		local wide, high = Ease.lerp(2 * q, tall * 1.7, rise), Ease.lerp(2 * q, tall * 1.36, rise) * shut
		Devil.sash(d, cf, wide, high, t, 1, 1, thick * 1.3, BLACK, BARE)
		-- night comes over the sill
		d:emit("mist", cf * CFrame.new(0, -high * 0.46, -1), Vector3.new(wide, 0.6, 1), tall * 0.2, 2.2 * shut, MIST)
		d:emit("sparkle", cf * CFrame.new(0, 0, -1.4), Vector3.new(wide, high, 1), 0.7, 5 * shut, STAR)
	end
	-- black cubes fly out of it
	local n = if c.low then 8 else 20
	for i = 1, n do
		local r1, r2, r3 = Ease.rand(c.seed + i * 3.3), Ease.rand(c.seed + i * 5.9), Ease.rand(c.seed + i * 8.7)
		local life = 0.9 + 0.6 * r1
		if out < life then
			local turn = (i + r1) / n * TAU
			local speed = tall * (1.4 + 1.6 * r2)
			local p = mid.Position + Vector3.new(math.cos(turn), 0, math.sin(turn)) * speed * out * (1 - 0.3 * out / life) + UP * (tall * (0.9 + 1.4 * r3) * out - 24 * out * out)
			p = Vector3.new(p.X, math.max(p.Y, floor.Position.Y + 0.4), p.Z)
			local size = tall * (0.05 + 0.07 * r3) * (1 - (out / life) ^ 3)
			local cf = CFrame.new(p) * CFrame.Angles(out * 8 * r1 + i, out * 7 * r2, i)
			d:box(cf, Vector3.new(size, size, size), BLACK, 1, "smooth")
			d:box(cf, Vector3.new(size * 1.05, size * 0.08, size * 1.05), PALE, 1)
		end
	end
	for i = 0, 2 do
		shock(d, floor * CFrame.new(0, 0.2 + 0.4 * i, 0) * CFrame.Angles(0, i * math.pi / 4, 0), Ease.at(out, 0.05 * i, 0.55 + 0.05 * i), q, tall * (1.9 - 0.3 * i), tall * 0.24)
	end
end

-- the walls come up again and there is less and less room, until there is only a Kid in it
function Own.back(d: D, t: number, c: any)
	local tall: number = c.tall
	local small = 1 - 0.86 * Ease.inCubic(Ease.at(t, 0.3, T.pop))
	local q = tall * 0.42 * small
	local mid = c.root * CFrame.new(0, tall * 0.42, 0)
	if t < T.pop then
		local up = Ease.back(Ease.at(t, 0, 0.32))
		local turn = CFrame.Angles(0, HALF * Ease.smooth(Ease.at(t, 0.3, T.pop)), 0)
		for i = 1, 4 do
			local cf = mid * turn * WALLS[i] * CFrame.new(0, -q, -q) * CFrame.Angles(-HALF * (1 - up), 0, 0) * CFrame.new(0, q, 0)
			local front = (cf.Position - mid.Position):Dot(d.eye.Position - mid.Position) > 0
			Devil.sash(d, cf, 2 * q, 2 * q, t, if front then 0.35 else 0.85, 1, tall * 0.016 * small, BLACK, BARE)
		end
		d:light(mid.Position, BLUE, tall * 2, 1.2)
	else
		local x = Ease.at(t, T.pop, T.back)
		shock(d, mid * CFrame.Angles(0, x, 0), x, tall * 0.1, tall * 0.5, tall * 0.1)
		if x < 0.1 then
			d:emit("burst", mid.Position, tall * 0.1, tall * 0.1, 1, STAR)
		end
	end
end

return Own
