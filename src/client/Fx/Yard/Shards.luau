--!strict
-- Shards of golden power: a blow on the grinding hill knocks them out of the target. They jump, bounce on the stone, and
-- shoot into the player they belong to, who flares up. The better the station, the more of them and the bigger.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DrawModule = require(Shared.Kit.Draw)
local Ease = require(Shared.Kit.Ease)
local S = require(script.Parent.Parent.Common.Shapes)

type Draw = DrawModule.Draw
type Shard = {
	who: Player, at: Vector3, speed: Vector3, floor: number, -- whose it is, where, studs a second, and how high the stone lies
	t: number, rest: number, -- seconds since it jumped out, and after how many it flies to its player
	from: Vector3?, -- where it was when it took off
	size: number, turn: number,
}

local Shards = {}

-- for each place in a level, the free stations first: shards in one blow, and how tall they are
local MANY = { 3, 4, 5, 6, 8, 10, 12, 16 }
local TALL = { 0.75, 0.8, 0.85, 0.9, 1, 1.05, 1.15, 1.3 }
local MOST = { full = 90, low = 24 } -- in the air at once
local FALL, HOP = 60, 0.46 -- studs a second more every second, and what a bounce leaves of the speed
local FLY = 0.3 -- seconds from the ground into the player
local FLARE = 0.35 -- seconds the player shines after the last one
local GOLD, PALE, RIM = Color3.fromHex("FFC233"), Color3.fromHex("FFF6D2"), Color3.fromHex("8A4A0E")

local shards: { Shard } = {}
local flares: { [Player]: { t: number, hard: number } } = {}
local seed = 0

local function rand(): number
	seed += 1
	return Ease.rand(seed * 1.618)
end

-- from: the front of the target looks along it. floor: how high the stone lies. wild: 1 to 8, see Rules/Yard. own: this
-- player's blow, of all others only some are shown.
function Shards.burst(who: Player, from: CFrame, floor: number, wild: number, big: boolean, own: boolean, low: boolean)
	local place = math.clamp(wild, 1, #MANY)
	local n = MANY[place] * (if big then 1.5 else 1) * (if own then 1 else 0.35) * (if low then 0.5 else 1)
	for i = 1, math.ceil(n) do
		if #shards >= (if low then MOST.low else MOST.full) then
			return
		end
		local side = (rand() - 0.5) * 2
		local fast = (7 + place) * (0.6 + 0.6 * rand())
		table.insert(shards, {
			who = who, at = from.Position, floor = floor + 0.35, t = 0, rest = 0.62 + 0.5 * i / n, from = nil, turn = rand() * 6,
			speed = from:VectorToWorldSpace(Vector3.new(side * fast, 13 + 9 * rand(), -(0.35 + 0.65 * rand()) * fast)),
			size = TALL[place] * (0.75 + 0.5 * rand()) * (if big then 1.15 else 1),
		})
	end
end

-- Is anything left to draw?
function Shards.busy(): boolean
	return #shards > 0 or next(flares) ~= nil
end

local function gem(d: Draw, at: Vector3, s: Shard, size: number)
	local cf = CFrame.new(at) * CFrame.Angles(0.35, s.turn + s.t * 7, 0.3)
	S.gem(d, nil :: any, cf, size * 0.62, size, RIM, GOLD, PALE, 1, 0.7)
end

-- where: the middle of a player's body, nil = not here any more
function Shards.draw(d: Draw, dt: number, where: (Player) -> Vector3?)
	for i = #shards, 1, -1 do
		local s = shards[i]
		s.t += dt
		local fly = (s.t - s.rest) / FLY
		if fly < 0 then
			s.speed -= Vector3.new(0, FALL * dt, 0)
			s.at += s.speed * dt
			if s.at.Y < s.floor and s.speed.Y < 0 then
				s.at = Vector3.new(s.at.X, s.floor, s.at.Z)
				s.speed = Vector3.new(s.speed.X * 0.5, -s.speed.Y * HOP, s.speed.Z * 0.5)
			end
			gem(d, s.at, s, s.size * math.min(1, s.t * 9))
			continue
		end
		local goal = where(s.who)
		if fly >= 1 or not goal then
			if goal then
				local flare = flares[s.who]
				flares[s.who] = { t = 0, hard = math.min(1, (if flare then flare.hard else 0) + 0.12) }
			end
			table.remove(shards, i)
			continue
		end
		local from = s.from or s.at
		s.from = from
		local top = Vector3.new(0, 2.5 * math.sin(fly * math.pi), 0)
		local x, back = fly * fly, math.max(0, fly - 0.28) ^ 2
		local at, tail = from:Lerp(goal, x) + top, from:Lerp(goal, back) + top
		d:beam(tail, at, s.size * 0.3, GOLD, 0.85)
		gem(d, at, s, s.size * (1 - 0.45 * x))
	end
	for who, flare in flares do
		flare.t += dt
		local at, x = where(who), flare.t / FLARE
		if x >= 1 or not at then
			flares[who] = nil
			continue
		end
		local bright = flare.hard * (1 - x)
		d:ring(CFrame.new(at - Vector3.new(0, 2.7 - 5 * x, 0)), 2.1 + 0.5 * flare.hard, 0.3, PALE, bright)
		d:light(at, GOLD, 12, 1.4 * bright)
	end
end

return Shards
