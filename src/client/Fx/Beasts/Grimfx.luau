--!strict
-- What the attacks of the fierce beasts (rank F to SS) share: ways to hunt, teeth that close, ground that breaks, stones that stand up.
local Shared = game:GetService("ReplicatedStorage").Shared
local Kit = require(Shared.Kit)
local Letters = require(Shared.Looks.Areas.Letters)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local Ease, Draw, Blaze = Kit.Ease, Kit.Draw, Kit.Blaze
type D = Kit.Draw

local UP = Vector3.new(0, 1, 0)
local G = {}

-- ───── ways to hunt ─────
-- never stands still: runs around the enemy in bends. o: beat seconds from bend to bend, near and far studs, high over the floor,
-- bank degrees it leans into a bend, wide degrees it swings around the enemy
export type Prowl = { beat: number, near: number, far: number, high: number?, bank: number?, wide: number?, look: boolean? }
function G.prowl(o: Prowl): (number, any) -> CFrame
	local wide = o.wide or 86
	local function post(i: number, c: any): Vector3
		local side = if i % 2 == 0 then 1 else -1
		local at = Steps.around(c, side * (24 + (wide - 24) * Ease.rand(i * 2.9)), if i % 3 == 0 then o.near else o.near + (o.far - o.near) * (0.4 + 0.6 * Ease.rand(i * 7.3)))
		return if o.high then at + UP * o.high * (0.6 + 0.8 * Ease.rand(i * 4.1)) else at
	end
	local function course(t: number, c: any): Vector3
		local k = math.floor(t / o.beat)
		local x = t / o.beat - k
		local a, b, e, f = post(k - 1, c), post(k, c), post(k + 1, c), post(k + 2, c)
		return b + ((e - a) * x + (a * 2 - b * 5 + e * 4 - f) * x ^ 2 + (b * 3 - a - e * 3 + f) * x ^ 3) / 2
	end
	return function(t: number, c: any): CFrame
		local here, later = course(t, c), course(t + 0.2, c)
		local go = course(t + 0.06, c) - here
		local face = if o.look then c.target() else here + (if go.Magnitude < 0.03 then later - here else go.Unit * 9)
		local cf = Steps.facing(here, face, c.home)
		local bend = cf:PointToObjectSpace(later).X
		return cf * CFrame.Angles(0, 0, math.rad(math.clamp(-bend * 9, -(o.bank or 22), o.bank or 22)))
	end
end

-- leaves the player's side and is on the enemy when the blow lands. reach: how far from the enemy it stops. bend: studs it swings out. hop: studs it jumps
function G.dash(t: number, c: any, reach: number, bend: number?, hop: number?): CFrame
	local to = c.target()
	local dir, far = Steps.toward(c, to)
	local x = Ease.at(t, 0.02, c.hit)
	local go = 0.3 * x + 0.7 * x * x
	local side = if (c.seed or 0) % 2 < 1 then 1 else -1
	local across = Vector3.new(-dir.Z, 0, dir.X) * side
	local base = Vector3.new(to.X, c.root.Y, to.Z)
	local at = base - dir * (far + (reach - far) * go) + across * math.sin(x * math.pi) * math.clamp(far * 0.26, 0, bend or 0) + UP * (hop or 0) * 4 * x * (1 - x)
	return Steps.facing(at, to, c.root)
end

-- ───── pieces ─────
-- one tongue of real fire. x: 0 it licks up, 1 it is gone
function G.flame(d: D, at: Vector3, high: number, x: number, t: number, seed: number, lean: Vector3?, tone: any?)
	Blaze.tongue(d, at, UP + (lean or Vector3.zero), high, x, t, seed, tone or Blaze.fireTone)
end

-- a mouth closes on a place: teeth above, teeth below. open 1 wide, 0 shut. cf looks the way the beast came
function G.jaws(d: D, cf: CFrame, open: number, size: number, alpha: number, rim: Color3, body: Color3, n: number?)
	local half = if d.low then 2 else (n or 3)
	for _, up in { 1, -1 } do
		for i = -half, half do
			local a = i / half * 1.2
			local long = size * (if i % 2 == 0 then 1 else 0.68) * (1 - 0.16 * math.abs(a))
			local at = cf * CFrame.new(math.sin(a) * size * 0.72, up * (long * 0.42 + size * 1.05 * open), -math.cos(a) * size * 0.5 + size * 0.2) * CFrame.Angles(math.rad(up * 16 * (0.4 + open)), 0, math.rad(-up * a * 14))
			local w = size * 0.27
			d:ball(at, Vector3.new(w * 1.45, long * 1.14, w * 1.3), rim, alpha)
			d:ball(at * CFrame.new(0, 0, w * 0.42), Vector3.new(w, long, w * 0.9), body, alpha)
		end
	end
end

-- When and where blow number i of an attack lands. The list c.hits can't be counted for that: it has one line for every enemy that is
-- struck, so three enemies under the first blow would look like three blows at once
function G.lands(c: any, i: number): (number, Vector3)
	local a = c.attack
	local at: Vector3? = c.spots and c.spots[i]
	if not at and a.shape == "rain" and i > 1 then
		-- somebody else's rain comes without its places, so it is spread around the middle
		local far = (a.range or 20) * 0.32
		at = c.to + Vector3.new(math.cos(i * 2.4) * far, 0, math.sin(i * 2.4) * far)
	end
	return c.hit + (i - 1) * (a.gap or 0), at or c.to
end

-- everything a hard blow throws up at once. h: seconds since the blow. tone: hot, light, main, deep
export type Blow = { hot: Color3, light: Color3, main: Color3, deep: Color3, dust: boolean?, sparks: number?, points: number?, flat: boolean? }
function G.blow(d: D, c: any, at: Vector3, dir: Vector3, h: number, size: number, tone: Blow, seed: number)
	if h < 0 or h > 1.1 then
		return
	end
	local flash = Ease.at(h, 0, 0.17)
	if flash < 1 then
		S.split(d, c, 0.1 * size * (1 - flash), 0.8 * (1 - flash), function(off, color, alpha)
			S.star(d, c, at + off, size * 0.95 * Ease.outQuint(math.min(1, flash * 2)), color, alpha, 0.4 + seed, tone.points or 7, 0.09)
		end)
		S.star(d, c, at, size * 0.62 * Ease.outQuint(math.min(1, flash * 2)), tone.hot, 1 - flash, 0.1 + seed, 5, 0.14, tone.main)
	end
	if not tone.flat then
		local floor = Vector3.new(at.X, c.root.Y + 0.14, at.Z)
		S.wave(d, CFrame.new(floor), Ease.at(h, 0, 0.34), size * 0.2, size * 1.25, size * 0.2, tone.light, 1, tone.deep)
		if h < 0.12 and tone.dust ~= false then
			d:emit("dust", CFrame.new(floor), Vector3.new(size * 0.7, 0.2, size * 0.7), size * 0.2, 2.2)
		end
	end
	d:sparks(at, h, { n = math.floor((tone.sparks or 12) * (if d.low then 0.5 else 1)), seed = seed * 7 + 1, color = tone.hot, color2 = tone.main, up = UP * 0.7 + dir * 0.6, speed = 12 + size * 2, spread = 0.5, gravity = 34, size = 0.05 * size, long = 4, life = 0.6 })
	d:light(at + UP, tone.light, size * 3.4, 2.6 * (1 - Ease.at(h, 0, 0.42)))
end

-- pens for a page (scene.page). x to the right as the reader sees it, y up, z: how far it stands out of the paper
function G.stroke(d: D, cf: CFrame, x0: number, y0: number, x1: number, y1: number, wide: number, color: Color3, alpha: number, z: number?, mat: any?)
	local dx, dy = x1 - x0, y1 - y0
	local long = math.sqrt(dx * dx + dy * dy)
	if long > 0.01 and alpha > 0.02 then
		d:box(cf * CFrame.new(-(x0 + x1) / 2, (y0 + y1) / 2, -(z or 0.07)) * CFrame.Angles(0, 0, math.atan2(dx, dy)), Vector3.new(wide, long + wide * 0.4, 0.04), color, alpha, mat)
	end
end
function G.path(d: D, cf: CFrame, points: { { number } }, k: number, wide: number, color: Color3, alpha: number, z: number?, mat: any?)
	local n = #points - 1
	for i = 1, n do
		local own = math.clamp(k * n - i + 1, 0, 1)
		if own > 0 then
			local a, b = points[i], points[i + 1]
			G.stroke(d, cf, a[1], a[2], a[1] + (b[1] - a[1]) * own, a[2] + (b[2] - a[2]) * own, wide * (b[3] or 1), color, alpha, z, mat)
		end
	end
end
function G.spot(d: D, cf: CFrame, x: number, y: number, wide: number, high: number, color: Color3, alpha: number, z: number?, deg: number?, mat: any?)
	if wide > 0.01 and high > 0.01 and alpha > 0.02 then
		d:ball(cf * CFrame.new(-x, y, -(z or 0.07)) * CFrame.Angles(0, 0, math.rad(-(deg or 0))), Vector3.new(wide, high, 0.06), color, alpha, mat)
	end
end

-- one letter of the ink script, standing at cf (its face looks along -z)
function G.letter(d: D, cf: CFrame, which: number, tall: number, color: Color3, alpha: number, deep: number?)
	if alpha <= 0.02 then
		return
	end
	local k, z = tall / 1.6, deep or 0.12
	for _, m in Letters[(which - 1) % #Letters + 1] :: { any } do
		local at = cf * CFrame.new(-m[2] * k, m[3] * k, 0)
		if m[1] == "bar" then
			d:box(at, Vector3.new(m[4] * k, m[5] * k, z), color, alpha)
		elseif m[1] == "leaf" then
			d:box(at * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(m[4] * k * 0.8, m[4] * k * 0.8, z), color, alpha)
		else
			d:post(at * CFrame.Angles(math.pi / 2, 0, 0), m[4] * k, z, color, alpha)
		end
	end
end

-- a standing stone. foot: on the floor, its marked face along -z. up: how far it has come out. glow: how bright its letters are
local STONE, SHADE = Color3.fromHex("4B4D55"), Color3.fromHex("36383E")
function G.stone(d: D, foot: CFrame, wide: number, tall: number, up: number, glow: number, color: Color3, seed: number, alpha: number?)
	if up <= 0.01 then
		return
	end
	local a = alpha or 1
	local base = foot * CFrame.new(0, -tall * (1 - up), 0)
	local thick = wide * 0.55
	d:box(base * CFrame.new(0, tall * 0.38, 0), Vector3.new(wide, tall * 0.8, thick), STONE, a, "slate")
	d:box(base * CFrame.new(wide * 0.1, tall * 0.78, 0) * CFrame.Angles(0, 0, math.rad(24)), Vector3.new(wide * 0.66, tall * 0.4, thick * 0.94), SHADE, a, "slate")
	if glow > 0.02 then
		for k = 0, if d.low then 0 else 1 do
			G.letter(d, base * CFrame.new(0, tall * (0.58 - 0.3 * k), -thick * 0.5), math.floor(seed) + k * 3 + 1, wide * 0.72, color, glow * a, 0.1 + wide * 0.03)
		end
	end
end

-- pieces of stone thrown up by a blow. h: seconds since
function G.rubble(d: D, at: Vector3, h: number, n: number, size: number, speed: number, seed: number, glow: Color3?)
	if h < 0 or h > 1.2 then
		return
	end
	for i = 1, if d.low then math.ceil(n * 0.5) else n do
		local a, k = i / n * 6.283 + seed, 0.6 + 0.6 * Ease.rand(i * 2.3 + seed)
		local y = 1.5 * speed * k * h - 26 * h * h
		if y > -0.4 then
			local cf = CFrame.new(at + Vector3.new(math.cos(a), 0, math.sin(a)) * speed * 0.55 * k * h + UP * y) * CFrame.Angles(h * 7 + i, h * 5 * k, i)
			local w = size * k * (1 - Ease.at(h, 0.7, 1.2))
			d:box(cf, Vector3.new(w, w * 0.8, w * 1.1), if i % 2 == 0 then STONE else SHADE, 1, "slate")
			if glow and i % 3 == 0 then
				d:box(cf, Vector3.new(w * 0.3, w * 0.86, w * 1.16), glow, 1)
			end
		end
	end
end

-- three claw marks across a place, cut from upper right to lower left. x 0 to 1: how far the cut is
function G.claws(d: D, c: any, at: Vector3, x: number, long: number, roll: number, hot: Color3, edge: Color3, n: number?)
	if x <= 0 or x >= 1 then
		return
	end
	local face = S.facing(d, c, at, roll)
	local cut, gone = Ease.outQuint(math.min(1, x * 2.6)), Ease.at(x, 0.4, 1)
	local count = n or 3
	for i = 1, count do
		local off = (i - (count + 1) / 2) * long * 0.2
		local cf = face * CFrame.new(off, -long * 0.5 * (1 - cut) + off * 0.3, 0.1)
		local wide = long * 0.075 * (1 - gone)
		d:ball(cf, Vector3.new(wide * 1.9, long * cut * (if i == 2 then 1.1 else 0.9), wide), edge, 1 - gone)
		d:ball(cf * CFrame.new(0, 0, 0.12), Vector3.new(wide, long * cut * (if i == 2 then 1 else 0.8), wide), hot, 1 - gone)
	end
end

-- a wheel of thin rays that turns slowly, standing upright behind something
function G.rays(d: D, cf: CFrame, r0: number, r1: number, n: number, wide: number, color: Color3, alpha: number, t: number)
	if alpha <= 0.02 then
		return
	end
	for i = 1, if d.low then math.ceil(n * 0.5) else n do
		local a = i / n * 2 * math.pi + t
		local k = 0.7 + 0.5 * Ease.rand(i * 3.1)
		d:ball(cf * CFrame.Angles(0, 0, a) * CFrame.new(0, (r0 + r1 * k) / 2, 0), Vector3.new(wide, (r1 * k - r0), wide * 0.4), color, alpha)
	end
end

return G
