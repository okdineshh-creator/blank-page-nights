--!strict
-- Two pieces the small tier beasts share: a long cut, and the place in front of something where it is seen best.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease
type D = Kit.Draw

local Tierfx = {}

-- one long cut through a place. h: seconds since it fell, roll: degrees it leans, long: length, tone: its edge and its core
-- A cut close to the camera gets shorter and thinner, so that it never covers the fight.
function Tierfx.cut(d: D, c: any, at: Vector3, h: number, roll: number, long: number, thick: number, tone: { { Color3 } })
	if h < 0 or h > 0.34 then
		return
	end
	local small = math.min(1, 1.1 * (S.eye(d, c).Position - at).Magnitude / long)
	local far, wide = long * small, thick * small
	local face = S.facing(d, c, at, math.rad(roll))
	local open, gone = Ease.outQuint(math.min(1, h / 0.1)), Ease.at(h, 0.12, 0.34)
	local a, b = (face * CFrame.new(-far * 0.5, 0, 0)).Position, (face * CFrame.new(far * (open - 0.5), 0, 0)).Position
	local mid = (face * CFrame.new(far * (open - 1) * 0.5, 0, far * 0.09)).Position
	Blow.slash(d, a, mid, b, wide * (1 - gone), tone, 1 - gone * gone)
end

-- a place moved towards whoever looks: what goes through something is seen on its outside. most: share of the way at most
function Tierfx.nearer(d: D, c: any, at: Vector3, far: number, most: number?): Vector3
	local way = S.eye(d, c).Position - at
	return at + way.Unit * math.min(far, way.Magnitude * (most or 0.5))
end

return Tierfx
