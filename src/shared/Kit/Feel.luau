--!strict
-- How hard things land. One place decides hit-stop, knocks, throws and dust, so every fight in the game feels the same.
--   power 1  quick blow      a short stop and a knock
--   power 2  heavy blow      a longer stop, the enemy hops back
--   power 3  throw           off its feet, over, down on its back, up again
--   power 4  finisher        high, turning over, and it stays down a moment
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)

type Draw = DrawModule.Draw
export type Blow = { stop: number, shake: number, knock: number, height: number, time: number, rest: number, flips: number, camera: number }

local Feel = {}

Feel.Blows = {
	{ stop = 0.035, shake = 0.08, knock = 4.5, height = 0, time = 0, rest = 0, flips = 0, camera = 0.04 },
	{ stop = 0.07, shake = 0.14, knock = 9, height = 0, time = 0, rest = 0, flips = 0, camera = 0.14 },
	{ stop = 0.095, shake = 0.18, knock = 0, height = 4.6, time = 0.52, rest = 0.3, flips = 0, camera = 0.28 },
	{ stop = 0.13, shake = 0.24, knock = 0, height = 8.5, time = 0.8, rest = 0.4, flips = 1, camera = 0.55 },
} :: { Blow }

-- How strong one blow of this attack is. heavy = the last blow of a combo. since = seconds after the attack's first hit,
-- for attacks that hit many times: their last beat throws.
function Feel.power(attack: any, heavy: boolean?, since: number?): number
	local slot = string.match(attack.id, "%.(%a+)%d*$") or ""
	if attack.force then
		return attack.force
	elseif attack.lift then
		return 2 -- it hangs in the air already
	elseif slot == "ultimate" or slot == "burst" then
		return 4
	elseif slot == "basic" then
		return if heavy then 3 else 1
	end
	if attack.gap then
		local whole = attack.time or ((attack.count or 1) - 1) * attack.gap
		return if since and since > whole - attack.gap * 1.05 then 3 else 1
	end
	return if slot == "special" then 3 else 2
end

-- What a body that big does with it. Large ones are hard to move, bosses are never thrown.
function Feel.blow(power: number, height: number, boss: boolean?): Blow
	local b = Feel.Blows[math.clamp(math.floor(power + 0.5), 1, 4)]
	if boss or height > 9 then
		return { stop = b.stop * 0.8, shake = b.shake * 0.7, knock = 2.2 * power, height = 0, time = 0, rest = 0, flips = 0, camera = b.camera }
	end
	return b
end

-- Dust where a body comes down or a foot stamps. t = seconds since, size 1 = a knight.
function Feel.dust(d: Draw, at: Vector3, t: number, size: number, color: Color3, seed: number?)
	if t < 0 or t > 0.6 then
		return
	end
	local floor = CFrame.new(at.X, at.Y + 0.08, at.Z)
	local x = Ease.outCubic(Ease.at(t, 0, 0.4))
	d:ring(floor, size * (1 + 2.6 * x), size * 0.5 * (1 - x), color, 0.8 * (1 - Ease.at(t, 0.1, 0.42)))
	local n = if d.low then 4 else 8
	for i = 1, n do
		local s = (seed or 1) * 5.3 + i * 1.9
		local a = (i + Ease.rand(s) * 0.6) / n * 2 * math.pi
		local own = Ease.at(t, 0, 0.35 + 0.25 * Ease.rand(s + 1))
		if own < 1 then
			local r = size * (0.7 + 2.4 * Ease.outQuad(own))
			local w = size * (0.7 + 0.5 * Ease.rand(s + 2)) * (1 - own) ^ 0.6
			d:ball(floor * CFrame.new(math.cos(a) * r, w * 0.35 + size * 0.7 * own, math.sin(a) * r), w, color, 0.9 * (1 - own * own), "smooth")
		end
	end
end

return Feel
