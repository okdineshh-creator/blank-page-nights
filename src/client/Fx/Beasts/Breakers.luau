--!strict
-- Rivetclaw closes two shears, Squallfin conducts a storm, Frostmaul cracks a lake.
-- Friendly and wild attacks share their footprint. Their warning and impact times come from the server.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local G = require(script.Parent.Grimfx)
local Steps = require(script.Parent.Steps)
local Ease, hex, up = Kit.Ease, Color3.fromHex, Vector3.new(0, 1, 0)
type D = Kit.Draw
type Style = { id: string, element: string, main: string, rim: string, deep: string, start: string, strike: string, prowl: G.Prowl }
return function(style: Style): { [string]: any }
	local id = style.id
	local ice, ray = id == "frostmaul", id == "squallfin"
	local main, rim, deep = hex(style.main), hex(style.rim), hex(style.deep)
	local tone: G.Blow = { hot = hex("FFFAED"), light = rim, main = main, deep = deep, points = if ice then 6 else 4, sparks = 8 }
	local fx: { [string]: any } = {}
	-- The broad ice shoulders hide a warning if they cross in front of the target.
	local function flank(t: number, c: any): CFrame
		local phase = t / style.prowl.beat
		local here = Steps.beyond(c, 56 + 15 * math.sin(phase), 10 + 1.6 * math.cos(phase * 2))
		return Steps.facing(here, c.target(), c.home)
	end
	fx[id .. ".fight"] = { move = if ice then flank else G.prowl(style.prowl), clip = "run" }
	local function contact(d: D, t: number, c: any)
		local h = t - c.hit
		local target = S.chest(S.hit(c, 1).at)
		local dir = Steps.toward(c, target)
		local f = Steps.facing(target, target + dir, c.root)
		local shape = 1 - Ease.at(h, 0.04, 0.32)
		local open = 1 - Ease.at(h, -0.2, 0)
		if h >= -0.21 and shape > 0 then
			if ray then
				d:zap(c.root.Position + up * 2.2, target, 0.21, rim, shape, math.floor(t * 19), 0.22)
			elseif ice then
				G.claws(d, c, target, 1 - open, 5.1, -0.57, rim, main, 3)
			else
				G.jaws(d, f * CFrame.Angles(0, 0, math.pi * 0.5), open, 1.64, shape, rim, main, 2)
			end
		end
		G.blow(d, c, target, dir, h, if ice then 1.25 else 0.86, tone, c.seed or 2)
	end
	local function basic(wild: boolean)
		return {
			length = function(c: any)
				return c.hit + 0.77
			end,
			draw = contact,
			move = if wild
				then nil
				elseif ice then Steps.behind(48, 72, 7, 0.13)
				else function(t: number, c: any): CFrame?
					if t > c.hit + 0.13 then
						return nil
					end
					return G.dash(t, c, 3.7, if ray then 6 else 2, if ray then 2 else 0.35)
				end,
			cues = { { 0, "sound", style.start }, { "hit", "sound", style.strike }, { "hit", "shake", 0.17 } },
		}
	end
	fx[id .. ".basic"] = basic(false)
	fx[id .. ".wild1"] = basic(true)
	local function surge(d: D, c: any, at: Vector3, h: number, r: number, seed: number)
		if h < 0 or h >= 0.85 then
			return
		end
		local x = Ease.outQuad(Ease.at(h, 0, 0.65))
		local show = 1 - Ease.at(h, 0.18, 0.85)
		local radius = math.max(0.3, r * x)
		d:ring(at, radius, r * 0.054, rim, show * 0.85)
		d:ring(at + up * 0.13, radius * 0.82, r * 0.027, main, show)
		local n = if d.low then 5 else 10
		for i = 1, n do
			local f = CFrame.new(at) * CFrame.Angles(0, i * 2 * math.pi / n + seed + 0.44 * x, 0) * CFrame.new(0, 0, -radius * 0.77)
			if ray then
				if i % 2 == 1 then
					d:zap(f.Position, at + up * (6 + 7 * x), 0.22, if i % 3 == 0 then main else rim, show, i + math.floor(h * 17), 0.24)
				end
			elseif ice then
				local height = (3 + i % 4) * show
				d:cone(f * CFrame.Angles(-0.4, 0, 0), 1.05, height, main, show)
				d:beam(at + up * 0.05, f.Position + up * 0.05, 0.17, rim, show)
			else
				d:ball(f.Position + up * (0.7 + 4 * x), Vector3.new(1.1, 1.5 + x * 2, 1.1), rim, show * 0.43, "smooth")
				d:box(
					f * CFrame.new(0, 1 + 4 * math.sin(x * math.pi), 0) * CFrame.Angles(x * 6, 0, 0.7),
					Vector3.new(0.55, 0.55, 0.55),
					main,
					show,
					"metal"
				)
			end
		end
		G.blow(d, c, at + up * 1.1, c.root.LookVector, h, 1.38, tone, seed)
	end
	local function skill(d: D, t: number, c: any)
		local a = c.attack
		if ray then
			for i = 1, a.count or 1 do
				local hit = S.hit(c, i)
				surge(d, c, S.ground(c, hit.at, 0.08).Position, t - hit.t, a.radius or 9, i)
			end
			return
		end
		local start = S.ground(c, c.root.Position, 0.09).Position
		local dir = Steps.toward(c, c.to)
		local f = Steps.facing(start, start + dir, c.root)
		local x = Ease.at(t, c.hit - 0.38, c.hit)
		local on = x * (1 - Ease.at(t, c.hit + 0.14, c.hit + 0.79))
		local r = a.radius or 5
		local length = a.range or 30
		if on <= 0 then
			return
		end
		for _, side in { -1, 1 } do
			local edge = side * r * (1 - 0.91 * x)
			d:beam((f * CFrame.new(edge, 0, 0)).Position, (f * CFrame.new(edge, 0, -length)).Position, 0.3, rim, on)
			for j = 1, 6 do
				local foot = f * CFrame.new(edge, 0, -length * j / 6)
				if ice then
					d:cone(foot * CFrame.Angles(-0.6, 0, side * 0.35), 0.84, (2 + j * 0.55) * on, main, on)
				else
					d:box(foot * CFrame.Angles(0, side * 0.3, 0), Vector3.new(0.39, 0.37, length / 8), main, on, "metal")
				end
			end
		end
		G.blow(d, c, S.chest(S.hit(c, 1).at), dir, t - c.hit, 1.28, tone, 2)
	end
	local special = {
		length = function(c: any)
			return c.hit + 1.45
		end,
		draw = skill,
		cues = { { 0, "sound", style.element .. ".cast" }, { "hit", "sound", style.strike }, { "hit", "shake", 0.32 }, {
			"hit",
			"split",
			0.18,
		} },
	}
	if ray then
		special.cues = { { 0, "sound", "storm.static" }, { "hit", "sound", "storm.zap" }, { "hit", "shake", 0.26 }, {
			"last",
			"sound",
			"storm.thunder",
		} }
	end
	fx[id .. ".special"] = special
	fx[id .. ".wild2"] = special
	local hit, over = if ice then 1.6 elseif ray then 0.9 else 0.8, if ice then 2.8 elseif ray then 1.7 else 1.5
	local function leap(t: number, c: any): (CFrame, number)
		local f = Steps.stage(c)
		local x = Ease.at(t, 0, hit)
		local on = Steps.span(t, 0, hit * 0.65, hit + 0.15, over)
		local lift = math.sin(math.pi * x)
		local at = (f * CFrame.new(if ray then lift * 6 else 0, lift * (if ray then 9 elseif ice then 7 else 3), if ice then 8 else 3)).Position
		return Steps.facing(c.root.Position:Lerp(at, on), f.Position, c.root), 1 + on * (if ice then 1.38 else 0.46)
	end
	local function camera(t: number, c: any): (Vector3, Vector3, number, number)
		local f = Steps.stage(c)
		local x = Ease.at(t, 0, hit)
		local shock = Ease.outQuad(Ease.at(t, hit, hit + 0.53))
		-- Keep the boss to one side. Track the leap, then pull up to show the fracture.
		local body = leap(t, c)
		local focus = f.Position:Lerp(body.Position, 0.58 - 0.36 * shock)
		local eye = focus + f:VectorToWorldSpace(Vector3.new(-32 + 7 * x - 8 * shock, 6 + 5 * x + 13 * shock, 5 - 14 * x))
		return eye, focus + up * (5 - 3 * shock), 53 - 4 * x + 11 * shock, 0.045 * (x - shock)
	end
	local function lake(d: D, t: number, c: any)
		local f = Steps.stage(c)
		for j = 1, 12 do
			local p = f * CFrame.Angles(0, j * math.pi / 6, 0) * CFrame.new(0, -3, -41)
			d:cone(p * CFrame.Angles(-0.24, 0, 0), 5, 13 + 6 * (j % 3) + math.sin(t + j), main, 0.58)
		end
	end
	local function finale(d: D, t: number, c: any)
		local floor = S.ground(c, c.to, 0.08).Position
		local h = t - c.hit
		local range = math.min(c.attack.radius or 14, if ice then 24 else 17)
		if h < 0 then
			local k = Ease.at(t, 0, c.hit)
			d:ring(floor, range * (1 - 0.91 * k), 0.31, rim, k)
			G.rays(d, CFrame.new(floor), 1 + 5 * (1 - k), range, if d.low then 4 else 8, 0.15, main, k, t)
		else
			surge(d, c, floor, h, range, 3)
			if ice then
				surge(d, c, floor, h - 0.19, range * 0.59, 1)
				if h > 0 and h < 0.95 then
					local spread = Ease.outQuad(Ease.at(h, 0, 0.35)) * range
					local fade = 1 - Ease.at(h, 0.28, 0.95)
					for i = 1, 6, if d.low then 2 else 1 do
						local rayFrame = CFrame.new(floor + up * 0.14) * CFrame.Angles(0, i * math.pi / 3 + 0.2, 0)
						local joint = rayFrame * Vector3.new(spread * 0.11, 0, -spread * 0.48)
						d:beam(rayFrame.Position, joint, 0.35, rim, fade)
						d:beam(joint, rayFrame * Vector3.new(-spread * 0.08, 0, -spread * 0.96), 0.22, rim, fade)
						if not d.low then
							d:beam(joint, rayFrame * Vector3.new(spread * 0.39, 0, -spread * 0.73), 0.12, main, fade)
						end
					end
				end
			end
		end
	end
	fx[id .. ".ultimate"] = {
		hit = hit,
		length = over,
		scene = {
			beast = leap,
			camera = if ice then camera else nil,
			realm = if ice
				then { sky = { "37527E", "244167", "162845", "10152F" }, floor = { "193353" }, rim = "78DEEF", things = lake }
				else nil,
			dim = function(t: number)
				return 0.27 * Steps.span(t, 0, hit * 0.6, hit, hit + 0.24)
			end,
		},
		draw = finale,
		cues = {
			{ 0, "sound", style.element .. ".charge" },
			{ hit, "sound", style.element .. ".burst" },
			{ hit, "sound", style.strike },
			{ hit, "shake", if ice then 0.84 else 0.48 },
			{ hit, "split", 0.31 },
		},
	}
	fx[id .. ".wild3"] = {
		length = function(c: any)
			return c.hit + 1.12
		end,
		draw = finale,
		cues = { { 0, "sound", style.element .. ".charge" }, { "hit", "sound", style.element .. ".burst" }, { "hit", "shake", 0.5 } },
	}
	fx[id .. ".linger"] = {
		length = function(c: any)
			return c.time or 3
		end,
		draw = function(d: D, t: number, c: any)
			local on = 1 - Ease.at(t, 0, c.time or 3)
			local floor = S.ground(c, c.to, 0.065).Position
			d:ring(floor, c.radius or 10, 0.22, main, 0.5 * on)
			G.rays(d, CFrame.new(floor), 2, c.radius or 10, 6, 0.09, rim, on * 0.65, t * 0.08)
		end,
	}
	return fx
end
