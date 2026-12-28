--!strict
-- Small sums every beast shares for getting around: where it stands, which way it looks, how far the enemy is.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local Ease = Kit.Ease
local Tempo = require(script.Parent.Parent.Parent:WaitForChild("Controllers").Tempo)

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

-- Where a giant fights: behind the enemy or at its flanks as this player sees it, never in front, where it would hide the
-- fight. turn: degrees from straight behind. It follows the enemy and the camera slowly, so it walks there and never jumps.
function Steps.beyond(c: any, turn: number, far: number): Vector3
	local now, to = Tempo.clock(), c.target()
	local gone: number = now - (c.beyondAt or -9)
	c.beyondAt = now
	local camera = workspace.CurrentCamera
	local eye: Vector3 = if camera then camera.CFrame.Position else c.home.Position
	local focus: Vector3 = if gone > 0.5 then to else c.focus:Lerp(to, 1 - math.exp(-4 * gone))
	local away = Vector3.new(focus.X - eye.X, 0, focus.Z - eye.Z)
	local want = if away.Magnitude < 1 then c.home.LookVector else away.Unit
	local out: Vector3 = if gone > 0.5 then want else c.out:Lerp(want, 1 - math.exp(-1.8 * gone))
	c.focus, c.out = focus, if out.Magnitude < 0.2 then want else out.Unit
	local dir = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(c.out)
	return Vector3.new(focus.X + dir.X * far, c.home.Y, focus.Z + dir.Z * far)
end

-- where a giant really stands when an attack begins. c.root is the player, and nobody should attack from inside him
function Steps.own(c: any): CFrame
	return c.start or c.root
end

-- A giant's way to its place for an attack: on a bow round the enemies to their back, on the side where it already is. least and
-- most: degrees from straight behind them. near: how far away it stops. span: how long after the last hit it stays there
function Steps.behind(least: number, most: number, near: number, span: number): (number, any) -> CFrame?
	return function(t: number, c: any): CFrame?
		local list = c.hits
		local last = if list and #list > 0 then list[#list].t else c.hit
		if t > last + span then
			return nil
		end
		local to: Vector3, from = c.to, Steps.own(c)
		local way = c.way
		if not way then
			c.home = c.home or from
			Steps.beyond(c, 0, 1)
			local back: Vector3 = c.out
			local side = Vector3.new(from.X - to.X, 0, from.Z - to.Z)
			local zero = math.atan2(back.Z, back.X)
			local gap = (math.atan2(side.Z, side.X) - zero + math.pi) % (2 * math.pi) - math.pi
			local goal = (if gap < 0 then -1 else 1) * math.clamp(math.abs(gap), math.rad(least), math.rad(most))
			way = { zero = zero, gap = gap, goal = goal, far = side.Magnitude, near = math.clamp(side.Magnitude, near, near + 5) }
			c.way = way
		end
		local x = Ease.smooth(Ease.at(t, 0, c.hit * 0.66))
		local a = way.zero + Ease.lerp(way.gap, way.goal, x)
		local far = Ease.lerp(way.far, way.near, x)
		return Steps.facing(Vector3.new(to.X + math.cos(a) * far, c.root.Y, to.Z + math.sin(a) * far), to, from)
	end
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
