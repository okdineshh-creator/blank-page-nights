--!strict
-- Fire for the bosses of Kiln Deep: a stream out of a mouth, and flames that run over the floor in a wave.
-- Ribbons give the fire its shape, the engine's particles its body. Like every effect, a call draws one frame.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)

local Ease = Kit.Ease
local rand = Ease.rand
local TONE = Kit.Blaze.fireTone
local UP = Vector3.yAxis
local JET = { 0.7, 1, 0.8, 0 }
local SPIN = { 0, 0.9, 0.8, 0 }

local Blaze = {}

-- A stream of fire from a to b that spreads on its way and never stands still. on: 0 to 1
function Blaze.jet(d: any, a: Vector3, b: Vector3, wide: number, t: number, on: number)
	local way = b - a
	local long = way.Magnitude
	if on <= 0.03 or long < 1 then
		return
	end
	local dir = way.Unit
	local side = dir:Cross(d.eye.LookVector)
	side = if side.Magnitude < 0.05 then d.eye.RightVector else side.Unit
	local up = dir:Cross(side)
	local w = wide * on * (1 + 0.06 * math.sin(t * 43))
	local bend = side * w * 0.3 * math.sin(t * 15)
	local p1, p2 = a:Lerp(b, 0.33) + bend, a:Lerp(b, 0.66) - bend
	d:lick(a, p1, p2, b + dir * w, w * 1.2, w * 4, TONE.edge, JET, 0.9, "dark")
	d:lick(a, p1, p2, b, w, w * 3, TONE.body, JET, 1, "soft")
	d:lick(a, p1, p2, a:Lerp(b, 0.8), w * 0.7, w * 1.3, TONE.heart, JET, 1, "soft")
	-- tongues tear off it and race ahead
	for i = 1, if d.low then 3 else 9 do
		local x, turn = (t * (2.2 + rand(i)) + rand(i * 3)) % 1, i * 2.4 + t * 8
		local out = side * math.cos(turn) + up * math.sin(turn)
		local from = a:Lerp(b, x * 0.8) + out * w * (0.3 + 0.8 * x)
		local to = from + dir * long * 0.24 + out * w * 0.5
		d:lick(from, from:Lerp(to, 0.3) + out * w * 0.25, from:Lerp(to, 0.7) + out * w * 0.3, to, w * 0.6, w * 0.15, if i % 3 == 0 then TONE.edge else TONE.body, SPIN, on * Ease.bump(math.clamp(0.1 + x * 0.85, 0, 1)), if i % 3 == 0 then "dark" else "soft")
	end
	local mid = CFrame.lookAt(a:Lerp(b, 0.56), b)
	d:emit("blaze", mid, Vector3.new(w * 0.8, w * 0.8, long * 0.8), w / 2.4, 2.4 * on)
	d:emit("embers", mid, Vector3.new(w * 2, w * 1.4, long), 1.2, 2 * on)
	d:emit("fireball", CFrame.new(b), Vector3.new(w * 2, 0.6, w * 2), w / 3.4, 0.5 * on)
	d:light(a:Lerp(b, 0.6), TONE.glow, wide * 8, 1.3 * on)
end

-- Fire that runs outward in a ring and leaves an opening where `floor` looks. r: where it is now, gap: degrees, on fades it
function Blaze.ring(d: any, floor: CFrame, t: number, r: number, high: number, on: number, gap: number)
	if on <= 0.03 or r < 1 then
		return
	end
	local open = math.rad(gap)
	local full = 2 * math.pi - open
	local n = if d.low then 6 else 11
	for i = 1, n do
		local at = floor * CFrame.Angles(0, open / 2 + (i - 0.5) / n * full, 0) * CFrame.new(0, high * 0.12, -r) * CFrame.Angles(math.rad(-24), 0, 0)
		d:emit("blaze", at, Vector3.new(r * full / n, high * 0.16, 2.4), high / 3.6, 1.5 * on)
		if i % 2 == 0 then
			d:emit("roll", at * CFrame.new(0, 0, 3), Vector3.new(r * full / n, 0.5, 2), high / 5, 0.22 * on)
		end
	end
	local many = if d.low then 8 else 15
	for i = 1, many do
		local way = floor * CFrame.Angles(0, open / 2 + (i - 0.5 + 0.5 * (rand(i) - 0.5)) / many * full, 0)
		local own = (t * 3.1 + rand(i * 3.3)) % 1
		Kit.Blaze.tongue(d, way * Vector3.new(0, 0, -r), UP + way.LookVector * 0.55, high * (0.8 + 0.5 * rand(i * 1.7)) * on, 0.12 + own * 0.8, t, i * 1.31, TONE, i % 2 == 0)
	end
end

-- Flames leave the middle of `floor` and run outward inside an angle; the ground behind them goes on burning for a moment.
-- sweep: seconds from the right side to the left one, 0 = everywhere at once
export type Wave = { range: number, angle: number, tall: number, sweep: number, time: number, lanes: number, seed: number }
function Blaze.wave(d: any, floor: CFrame, since: number, t: number, o: Wave)
	local lanes = if d.low then math.ceil(o.lanes * 0.5) else o.lanes
	local step = math.rad(o.angle) / lanes
	for i = 1, lanes do
		local s = o.seed + i * 3.1
		local age = (since - o.sweep * (i - 0.5) / lanes) / o.time
		if age > 0 and age < 1.9 then
			local way = floor * CFrame.Angles(0, step * (i - 0.5 - lanes / 2), 0)
			local far = 6 + (o.range - 7) * Ease.outQuad(math.min(1, age))
			local fade = 1 - Ease.at(age, 0.9, 1.9)
			local grow = 0.6 + 0.4 * far / o.range
			-- the front: high flames with their tips blown back
			if age < 1.1 then
				for k = 0, 1 do
					local x = (since * 3.4 + rand(s + k * 2.3)) % 1
					local foot = way * CFrame.new((k - 0.5) * far * step * 0.6, 0, -far + k * 1.6)
					Kit.Blaze.tongue(d, foot.Position, UP - way.LookVector * 0.35, o.tall * grow * (0.8 + 0.5 * rand(s + k)) * math.min(1, age * 6), 0.12 + x * 0.76, t, s + k, TONE, d.low)
				end
			end
			-- and what it leaves burning
			if not d.low and age > 0.3 then
				for k = 5, 6 do
					local own = since * 2.1 + rand(s + k)
					local back = far * (0.3 + 0.6 * rand(s + k + math.floor(own) * 1.3))
					Kit.Blaze.tongue(d, (way * CFrame.new(0, 0, -back)).Position, UP, o.tall * 0.55 * fade, own % 1, t, s + k, TONE, true)
				end
			end
			if i % 2 == 1 then
				local at = way * CFrame.new(far * step * 0.5, o.tall * 0.12, -far) * CFrame.Angles(math.rad(-20), 0, 0)
				d:emit("blaze", at, Vector3.new(far * step * 2, 0.6, 2.4), o.tall * grow / 3.6, 1.7 * fade)
				d:emit("roll", at * CFrame.new(0, 0, 3), Vector3.new(far * step * 2, 0.4, 2), o.tall / 5, 0.25 * fade)
				d:emit("embers", at, Vector3.new(far * step * 2, 1, 3), 1.2, 1 * fade)
			end
		end
	end
end

return Blaze
