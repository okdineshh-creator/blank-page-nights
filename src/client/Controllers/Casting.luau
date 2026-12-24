--!strict
-- Describes a blow the way every effect wants it (see "Effects" in docs/INTERFACES.md), for blows that are not part of
-- the fight's own messages: beasts at their training targets, the second grimoire, a giant's paw.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Shapes = require(Shared.Rules.Shapes)
local Types = require(Shared.Types)
local Painter = require(script.Parent.Painter)
local Screen = require(script.Parent.Screen)

export type Blow = {
	attack: Types.Attack, color: Types.Element,
	socket: (string?) -> CFrame, -- where it leaves from. Asked again and again, so it may move
	stand: Vector3, -- the ground under whoever strikes
	to: Vector3, -- the ground under what is struck
	hit: number, -- seconds until it lands
	seed: number, step: number, -- 3 = the heavy one of a combo
	big: boolean, mine: boolean, arena: number,
}

local Casting = {}

function Casting.of(o: Blow): any
	local attack, to, stand = o.attack, o.to, o.stand
	local random = Random.new(o.seed)
	local list = Shapes.spots(attack, to.X, to.Z, stand.X, stand.Z, o.arena, function()
		return random:NextNumber()
	end)
	local spots: { Vector3 }? = nil
	if list then
		spots = {}
		for i, s in list do
			(spots :: any)[i] = Vector3.new(s[1], to.Y, s[2])
		end
	end
	local root = CFrame.lookAt(stand, Vector3.new(to.X, stand.Y, to.Z))
	local c = {
		attack = attack, color = o.color, root = root, home = root, to = to, hit = o.hit, spots = spots,
		hits = { { t = o.hit, at = to, big = o.big } }, seed = o.seed % 1000, step = o.step, power = math.clamp(attack.damage / 3, 0.2, 1),
		mine = o.mine, low = Painter.low, calm = Screen.calm(), arena = o.arena, socket = o.socket, bone = o.socket,
		target = function(): Vector3
			return to
		end,
	}
	return setmetatable(c, {
		__index = function(_, key)
			return if key == "from" then o.socket(nil) else nil
		end,
	})
end

return Casting
