--!strict
-- Small sums every beast shares for getting around: where it stands, which way it looks, how far the enemy is.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local Ease = Kit.Ease

local Steps = {}

-- standing at `at`, looking along the ground toward `look`
function Steps.facing(at: Vector3, look: Vector3, spare: CFrame): CFrame
	local flat = Vector3.new(look.X - at.X, 0, look.Z - at.Z)
	return if flat.Magnitude < 0.5 then CFrame.new(at) * spare.Rotation else CFrame.lookAt(at, at + flat)
end

-- from the beast to a place: direction and distance along the ground
function Steps.toward(c: any, to: Vector3): (Vector3, number)
	local flat = Vector3.new(to.X - c.root.X, 0, to.Z - c.root.Z)
	return if flat.Magnitude < 0.5 then c.root.LookVector else flat.Unit, flat.Magnitude
end

-- a place around the enemy: `turn` degrees round it, measured from the player's side, `far` studs away
function Steps.around(c: any, turn: number, far: number): Vector3
	local to = c.target()
	local away = Vector3.new(c.home.X - to.X, 0, c.home.Z - to.Z)
	local dir = if away.Magnitude < 1 then Vector3.new(0, 0, 1) else away.Unit
	local at = to + CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(dir) * far
	return Vector3.new(at.X, c.home.Y, at.Z)
end

-- ground under the enemies in a cutscene, looking away from the caster. The beast stands on its +z side
function Steps.stage(c: any): CFrame
	return Steps.facing(c.to, c.to + (c.to - c.root.Position), c.root)
end

-- 0 to 1 to 0 with a flat top: comes in between a and b, leaves between y and z
function Steps.span(t: number, a: number, b: number, y: number, z: number): number
	return Ease.at(t, a, b) * (1 - Ease.at(t, y, z))
end

return Steps
