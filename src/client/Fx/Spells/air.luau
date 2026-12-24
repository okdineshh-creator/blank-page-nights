--!strict
-- Air spells. Air is thin and sharp: curved blades with a teal edge, long lines of wind and a few loose leaves.
-- Cutter slices, Gust sweeps the front, Twister walks around you, Big Gale lifts everything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

-- small leaf that turns over in the wind
local function leaf(d: Draw, at: Vector3, t: number, seed: number, size: number, color: Color3, alpha: number)
	d:ball(CFrame.new(at) * CFrame.Angles(t * 6 + seed, seed * 2, t * 8 + seed * 3), Vector3.new(size * 0.55, size * 0.1, size), color, alpha, "smooth")
end

-- Funnel of turning rings from the floor up. top is the width at the top.
local function funnel(d: Draw, c: S.Cast, at: Vector3, t: number, height: number, foot: number, top: number, alpha: number, n: number)
	local col = c.color
	local count = if d.low then math.ceil(n * 0.6) else n
	for i = 1, count do
		local f = (i - 0.5) / count
		local r = foot + (top - foot) * f ^ 1.5
		local swing = Vector3.new(math.sin(t * 5 - f * 4), 0, math.cos(t * 4.3 - f * 4)) * (0.25 + f) * top * 0.16
		local cf = CFrame.new(at + swing + Vector3.new(0, f * height, 0)) * CFrame.Angles(0.12 * math.sin(t * 6 + i), -t * (15 - 7 * f) + i * 1.9, 0.1 * math.cos(t * 5 + i))
		S.blade(d, cf, r, 240, math.max(0.35, r * 0.34), if i % 2 == 0 then col.main else col.light, alpha, col.deep, if r > 6 then 5 else 3)
	end
end

return {
	-- A curved blade flies edge first and leaves two pale copies behind it.
	["air.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.21
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local fly = S.flight(c, 1, S.swing(c, 5))
			local roll = if S.heavy(c) then 1.45 elseif c.step == 2 then -0.75 else 0.75
			local big = S.grow(c)
			S.launch(d, c, t, 1.9 * big)
			for i = if d.low then 1 else 2, 0, -1 do
				local p, x = fly(t - i * 0.035)
				if x > 0 and x < 1 then
					local dir = p - fly(t - i * 0.035 - 0.02)
					if dir.Magnitude > 0.01 then
						local cf = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, roll) * CFrame.new(0, 0, 1.7)
						if i == 0 then
							-- a wide dark edge, the teal body, and only the cutting line is white
							S.blade(d, cf * CFrame.new(0, -0.06, 0), 3.5 * big, 172, 2 * big, col.deep, 1)
							S.blade(d, cf, 3.4 * big, 160, 1.5 * big, col.main, 1)
							S.blade(d, cf * CFrame.new(0, 0.05, 0), 3.4 * big, 140, 0.55 * big, S.white, 1)
						else
							d:ring(cf, (3.3 - i * 0.2) * big, (1.3 - i * 0.3) * big, if i == 1 then col.main else col.deep, 0.75 - i * 0.2, 140 - i * 20)
						end
					end
				end
			end
			S.streak(d, fly, t, 0.2, 5, 0.32 * big, col.light, 0.8)
			for i = 1, if d.low then 1 else 4 do -- torn air stays hanging on its way
				local at = 0.05 * i - 0.02
				local q, qx = fly(at)
				if qx > 0 and qx < 1 then
					S.soft(d, c, t, at, "mist", q, { n = 2, size = 2 * big, colors = { S.white, col.light }, speed = { 1, 5 }, see = 0.8, seed = i })
				end
			end
			S.land(d, c, t, S.hit(c, 1), 3 * big, c.seed)
		end,
		cues = { { 0, "sound", "air.cast" } },
	},

	-- Three fronts of wind open like a fan, carrying lines and leaves.
	["air.skill1"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.6
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local far, wide = c.attack.range or 32, c.attack.angle or 80
			local root: CFrame = c.root
			local begin = math.max(0, c.hit - 0.22)
			S.launch(d, c, t, 3)
			-- wind-up: a thin curl gathers at the hand
			if t < c.hit then
				local x = t / c.hit
				S.blade(d, root * CFrame.new(0, 2.4, 0) * CFrame.Angles(0.1, -t * 16, 0), 3.4 - 1.4 * x, 200, 0.7 * x, col.light, x, col.deep)
			end
			for i = 0, 2 do
				local x = Ease.at(t, begin + i * 0.08, begin + i * 0.08 + 0.42)
				if x > 0 and x < 1 then
					local r = 3 + (far - 2) * Ease.outQuad(x)
					local cf = root * CFrame.new(0, 0.7 + i * 1.7 + x * 0.8, 0) * CFrame.Angles(0.02 * i, (i - 1) * 0.12, 0)
					S.blade(d, cf, r, wide, (4.6 - i * 0.7) * (1 - x * 0.55), if i == 1 then col.main else col.light, 1 - x * x * x, col.deep, 5)
				end
			end
			-- lines of wind and leaves run out with it
			local n = if d.low then 6 else 14
			for i = 1, n do
				local s = c.seed + i * 1.7
				local x = Ease.at(t, begin + 0.16 * rand(s), begin + 0.3 + 0.24 * rand(s + 1))
				if x > 0 and x < 1 then
					local a = math.rad((rand(s + 2) - 0.5) * wide * 0.92)
					local turn = root * CFrame.Angles(0, a, 0)
					local r = 3 + far * 0.95 * Ease.outQuad(x)
					local long = 6.5 * Ease.bump(x)
					local y = 0.6 + 4.6 * rand(s + 3)
					d:ball(turn * CFrame.new(0, y, -r), Vector3.new(0.18, 0.18, long), if i % 2 == 0 then S.white else col.main, 1 - x * x)
					if i % 3 == 0 then
						leaf(d, (turn * CFrame.new(math.sin(t * 9 + s) * 1.2, y + 1 + math.sin(t * 7 + s), -r * 0.9)).Position, t, s, 0.95, col.deep, 1 - x ^ 4)
					end
				end
			end
		end,
		cues = { { 0, "sound", "air.skill1" }, { "hit", "shake", 0.16 } },
	},

	-- A whirlwind leans into a full circle around the caster and drags long blades behind it.
	["air.skill2"] = {
		length = function(c: S.Cast): number
			return c.hit + (c.attack.time or 1.2) + 0.45
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local far = c.attack.range or 36
			local whole = c.attack.time or 1.2
			local grow = Ease.back(Ease.at(t, 0, c.hit + 0.1))
			local left = 1 - Ease.inQuad(Ease.at(t, c.hit + whole, c.hit + whole + 0.4))
			if left <= 0 then
				return
			end
			local arm = S.arm(c, t)
			local r = far * 0.4
			local at = (arm * CFrame.new(0, 0, -r * math.min(1, grow))).Position
			-- wind that stays around the caster's feet
			for i = 0, 1 do
				S.blade(d, (c.root :: CFrame) * CFrame.new(0, 0.5 + i * 1.1, 0) * CFrame.Angles(0.06, -t * (13 - i * 3) + i * 3, 0), 5.2 - i, 150, 1.2, if i == 0 then col.light else col.main, left, col.deep)
			end
			-- the long blades: the reach of the arm drawn on the way it came
			if t > c.hit then
				local swept = math.min((t - c.hit) / whole * (c.attack.angle or 360), 105) * left
				for i, share in { 0.42, 0.72, 1 } do
					local arc = swept * (1 - (i % 2) * 0.22)
					if arc > 4 then
						local behind = arm * CFrame.new(0, 0.5 + i * 0.75, 0) * CFrame.Angles(0, -math.rad(arc / 2 + 4), 0)
						S.blade(d, behind, far * share, arc, (2.6 - i * 0.4) * (0.3 + 0.7 * left), if i % 2 == 0 then col.light else col.main, 1, col.deep, 5)
					end
				end
			end
			local near = S.clear(d, c, at + Vector3.new(0, 8, 0), 12) -- thinner while it passes in front of the camera
			funnel(d, c, at, t, 12 * grow * (1.6 - 0.6 * left), 1.1 * left, 5.4 * left * (0.45 + 0.55 * near), 0.3 + 0.7 * near, 9)
			S.wave(d, CFrame.new(at.X, 0.12, at.Z), (t * 3.2) % 1, 1.4, 6, 0.6, col.light, 0.8 * left, col.deep)
			local n = if d.low then 4 else 9
			for i = 1, n do
				local s = i * 2.17
				local up = (t * (0.9 + 0.4 * rand(s)) + rand(s)) % 1
				local a = -t * 13 + i * 0.9
				local wide = 1.6 + 5.5 * up
				leaf(d, at + Vector3.new(math.cos(a) * wide, up * 13, math.sin(a) * wide), t, s, 1.1, if i % 2 == 0 then col.deep else col.main, left * Ease.bump(up))
			end
		end,
		cues = { { 0, "sound", "air.skill2" }, { "hit", "shake", 0.18 } },
	},

	-- Wind is pulled in and wound tight, then let go: a storm column, blades to the edge of the field and three huge cuts.
	["air.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.4
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.12, 0)
			local hit = c.hit
			if t < hit then
				local x = t / hit
				S.glyph(d, ground, 11, col.main, 0.95, -t * 2.2, Ease.at(x, 0, 0.5), 3)
				local n = if d.low then 6 else 11
				for i = 1, n do
					local own = (t * 1.25 + i / n) % 1
					local r = 30 * (1 - Ease.inQuad(own)) + 2.5
					local cf = root * CFrame.new(0, 0.6 + 9 * own * rand(i), 0) * CFrame.Angles(0.08, -t * 6 - own * 5 + i * 2.4, 0.06)
					S.blade(d, cf, r, 85 * (1 - own * 0.3), 2.1 * Ease.bump(own), if i % 2 == 0 then col.light else col.main, Ease.bump(own), if d.low then nil else col.deep, 5)
				end
				funnel(d, c, mid, t, 3 + 12 * x * x, 2.2, 4 + 2 * x, math.min(1, x * 3), 8)
				d:light(mid + Vector3.new(0, 6, 0), col.glow, 30, 2 * x)
				return
			end
			local late = t - hit
			local fade = 1 - Ease.at(late, 0.8, 1.4)
			S.split(d, c, 1.8 * (1 - Ease.at(late, 0, 0.32)), 0.75 * (1 - Ease.at(late, 0, 0.32)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.3, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.4)), 2.2, color, alpha)
				S.cut(d, c, mid + off + Vector3.new(0, 9, 0), 84, 1.6 * (1 - Ease.at(late, 0, 0.3)), 0.95, color, alpha)
			end)
			-- the column
			funnel(d, c, mid, t * 0.8, 38 * Ease.outQuint(Ease.at(late, 0, 0.3)), 8, 21 + 10 * late, fade, 13)
			-- earth and mist torn up by it
			S.puffs(d, c, mid, late, { n = 22, size = 8, spread = radius * 0.8, rise = 9, life = 1, color = Color3.fromHex("C9D6C4"), seed = c.seed, up = 2, kind = "dust" })
			for i = 0, if d.low then 0 else 2 do
				S.soft(d, c, t, hit + i * 0.16, "mist", mid + S.UP * (4 + i * 8), { n = 16, size = 9 + i * 3, colors = { S.white, col.light }, wide = Vector3.new(16 + i * 8, 4, 16 + i * 8), speed = { 6, 22 }, life = { 0.6, 1.2 }, rise = 10, see = 0.7, seed = i })
			end
			-- blades thrown to the edge
			local n = if d.low then 8 else 16
			for i = 1, n do
				local s = c.seed + i * 1.37
				local start = 0.2 * rand(s)
				local x = Ease.at(late, start, start + 0.5)
				if x > 0 and x < 1 then
					local a = i / n * TAU
					local cf = root * CFrame.Angles(0, a, 0) * CFrame.new(0, 1 + 8 * rand(s + 1), -radius * Ease.outQuad(x) * 0.98) * CFrame.Angles(0, 0, (rand(s + 2) - 0.5) * 1.5) * CFrame.new(0, 0, 6)
					S.blade(d, cf, 7.5, 115, 3.2 * (1 - x * 0.6), if i % 3 == 0 then S.white else col.light, 1 - x ^ 3, col.deep, 4)
				end
			end
			-- three cuts across the page
			for i = 0, 2 do
				local x = Ease.at(late, 0.05 + i * 0.1, 0.4 + i * 0.1)
				if x > 0 and x < 1 then
					local angle = ({ 0.95, -0.7, 1.5 })[i + 1]
					local long = 96 * Ease.outQuint(math.min(1, x * 2.4))
					local at = mid + Vector3.new(0, 8, 0)
					S.cut(d, c, at, long * 1.05, 4.4 * (1 - x), angle, col.deep, 0.9 * (1 - x))
					S.cut(d, c, at + S.eye(d, c).LookVector * -1.6, long, 2.4 * (1 - x), angle, S.white, 1 - x * x)
				end
			end
			S.wave(d, ground, Ease.at(late, 0, 0.55), 5, radius * 1.12, 4, col.light, 1, col.deep)
			S.wave(d, ground, Ease.at(late, 0.14, 0.8), 3, radius * 0.9, 2, col.main, 1, col.deep)
			local leaves = if d.low then 8 else 26
			for i = 1, leaves do
				local s = i * 1.73
				local x = Ease.at(late, 0, 0.8 + 0.6 * rand(s))
				if x < 1 then
					local a = i / leaves * TAU + late * 4
					local r = 5 + 34 * Ease.outQuad(x) * (0.5 + 0.5 * rand(s + 1))
					leaf(d, mid + Vector3.new(math.cos(a) * r, 2 + 24 * Ease.outQuad(x) * rand(s + 2) - 9 * x * x, math.sin(a) * r), t, s, 1.9, if i % 3 == 0 then S.gold elseif i % 3 == 1 then col.deep else col.main, 1 - x ^ 4)
				end
			end
			d:light(mid + Vector3.new(0, 10, 0), col.glow, 60, 3 * fade)
		end,
		cues = {
			{ 0, "sound", "air.charge" },
			{ "hit", "sound", "air.burst" },
			{ "hit", "shake", 0.7 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.8 },
		},
		scene = S.scene(1),
	},
}
