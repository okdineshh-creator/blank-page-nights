--!strict
-- The aura walk: hands in the pockets, chest out, chin down, long and slow and heavy steps. This is the movement itself as
-- numbers, one for everybody: Controllers/Stroll writes it into the joints of an avatar, the preview figure (Kit/Standin) plays it.
-- A body says where its joints are, so the hands land in the pockets and the soles on the ground whatever its size.
--   local now = Stroll.at(body, phase, walk, beat)     phase 0 to 1: the right foot lands at 0, the left one at 0.5
--                                                      walk 0: stands with the hands in the pockets, 1: walks     beat: a clock
-- All angles are turns of a joint from the rest position with every axis straight. Forward is -Z, right is +X.
local Stroll = {}

export type Body = { -- seen for the right side. The left one is its mirror picture
	waist: Vector3, -- the waist joint from the middle of the pelvis
	chest: Vector3, -- the middle of the chest from the waist joint
	shoulder: Vector3, -- the shoulder joint from the middle of the chest
	elbow: Vector3, -- the elbow from the shoulder joint, with the arm hanging
	fore: number, -- elbow to wrist
	hip: Vector3, -- the hip joint from the middle of the pelvis
	thigh: number, shin: number, -- hip to knee, knee to ankle
	foot: number, toe: number, -- ankle to sole, half the length of a foot
	pocket: Vector3, -- where the wrist goes, from the middle of the pelvis
}
export type Limbs = { shoulder: CFrame, elbow: CFrame, hip: CFrame, knee: CFrame, ankle: CFrame }
export type Now = { pelvis: CFrame, waist: CFrame, neck: CFrame, R: Limbs, L: Limbs }

-- Roblox's own plain body, for previews and wherever an avatar does not say
Stroll.plain = {
	waist = Vector3.new(0, 0.2, 0), chest = Vector3.new(0, 0.8, 0), shoulder = Vector3.new(1, 0.563, 0), elbow = Vector3.new(0.5, -0.728, 0), fore = 0.759,
	hip = Vector3.new(0.5, -0.2, 0), thigh = 0.82, shin = 0.88, foot = 0.3, toe = 0.5, pocket = Vector3.new(1.1, 0.12, -0.12),
} :: Body

Stroll.STEP = 0.54 -- seconds from one foot to the other
Stroll.SPEED = 5.45 -- studs a second: as far as the legs of a plain body really reach in that time

local rad = math.rad

-- One leg over a whole round of two steps, ten moments of it. It lands at the first one and leaves the ground at the seventh.
local HIP = { 35, 27, 14, 1, -11, -23, -26, -5, 21, 36 }
local KNEE = { -3, -15, -10, -4, -5, -13, -42, -58, -40, -10 }
local SOLE = { 17, 1, 0, 0, -1, -14, -38, -32, -6, 14 } -- how far the toes point up, against the ground

-- a smooth way through values at even distances that goes round and round
local function along(list: { number }, at: number): number
	local n = #list
	local x = (at % 1) * n
	local i = math.floor(x)
	local f = x - i
	local a, b, c, d = list[(i - 1) % n + 1], list[i % n + 1], list[(i + 1) % n + 1], list[(i + 2) % n + 1]
	return b + 0.5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)))
end

-- The shortest turn that brings one direction onto another.
local function onto(from: Vector3, to: Vector3): CFrame
	local axis = from:Cross(to)
	local size = axis.Magnitude
	if size < 1e-6 then
		return CFrame.new()
	end
	return CFrame.fromAxisAngle(axis / size, math.atan2(size, from:Dot(to)))
end

-- An arm whose wrist reaches a place. The elbow bends like a hinge and points toward `pole`.
-- Returns the turn of the shoulder and how far the elbow is bent.
function Stroll.reach(shoulder: Vector3, elbow: Vector3, fore: number, goal: Vector3, pole: Vector3): (CFrame, number)
	local way = goal - shoulder
	local far = math.max(way.Magnitude, 0.05)
	local cos = math.clamp((far * far - elbow:Dot(elbow) - fore * fore) / (2 * -elbow.Y * fore), -0.7, 1)
	local bend = math.acos(cos)
	local rest = elbow + Vector3.new(0, -fore * cos, -fore * math.sin(bend))
	local u = way / far
	local turn = onto(rest.Unit, u)
	local e = turn:VectorToWorldSpace(elbow)
	e -= u * e:Dot(u)
	local p = pole - u * pole:Dot(u)
	return CFrame.fromAxisAngle(u, math.atan2(u:Dot(e:Cross(p)), e:Dot(p))) * turn, bend
end

-- the same turn seen in a mirror
local function mirror(cf: CFrame): CFrame
	local x, y, z, a, b, c, d, e, f, g, h, i = cf:GetComponents()
	return CFrame.new(-x, y, z, a, -b, -c, -d, e, f, -g, h, i)
end

local POLE = Vector3.new(0.34, 0, 1) -- the elbows point out and back

local function turn(x: number, y: number, z: number): CFrame
	return CFrame.fromEulerAnglesYXZ(rad(x), rad(y), rad(z))
end

function Stroll.at(body: Body, phase: number, walk: number, beat: number): Now
	local round = phase * 2 * math.pi
	local still = 1 - walk
	local cos, sin = math.cos(round) * walk, math.sin(round) * walk
	local breath = math.sin(beat * 1.7)

	-- legs first: standing, the weight is on the right one and the left one rests a little ahead
	local function leg(side: number): (number, number, number, number, number)
		local at = if side > 0 then phase else phase + 0.5
		local hip = along(HIP, at) * walk + (if side > 0 then -2 else 9) * still
		local knee = along(KNEE, at) * walk + (if side > 0 then -1 else -10) * still
		local sole = along(SOLE, at) * walk
		local out = (if side > 0 then 1 else 6) * still + 1.5 * walk
		local a, b, c = rad(hip), rad(hip + knee), rad(sole)
		local down = -body.hip.Y + body.thigh * math.cos(a) + body.shin * math.cos(b) + body.foot * math.cos(c) + body.toe * math.abs(math.sin(c))
		return hip, knee, sole, out, down
	end
	local hipR, kneeR, soleR, outR, downR = leg(1)
	local hipL, kneeL, soleL, outL, downL = leg(-1)
	local high = -body.hip.Y + body.thigh + body.shin + body.foot
	-- the longer leg carries the body. Where both are equally long the change is soft
	local gap = math.clamp((downR - downL) / 0.12, -1, 1)
	local drop = (downR + downL) / 2 + math.abs(downR - downL) / 2 + 0.03 * (1 - math.abs(gap)) ^ 2 - high

	-- the pelvis goes with the leg in front and over the leg that stands, the chest turns against it
	local lean = 2 * sin + 2.4 * still
	local yaw = 8 * cos
	local pelvis = CFrame.new(body.hip.X * (0.2 * sin + 0.16 * still), math.min(drop, 0), 0) * turn(-1.5 * walk, yaw - 4 * still, lean)
	local thud = math.cos(2 * round - 0.9) * walk -- each landing goes up through the back
	local waist = turn(6.5 * walk + 5.5 * still - 1.5 * thud + 0.8 * breath * still, -12.5 * cos + 3 * still, -1.9 * lean)
	local neck = turn(-11 * walk - 10 * still + 1.2 * thud - 0.5 * breath * still, 4.5 * cos + still * (1 + 5 * math.sin(beat * 0.45)), 0.9 * lean)

	-- the hands stay in the pockets, so the arms follow from where chest and pelvis are
	local chest = CFrame.new(body.waist) * waist * CFrame.new(body.chest)
	local function arm(side: number): (CFrame, CFrame)
		local goal = chest:PointToObjectSpace(Vector3.new(side * body.pocket.X, body.pocket.Y, body.pocket.Z))
		local shoulder, bend = Stroll.reach(body.shoulder, body.elbow, body.fore, Vector3.new(goal.X * side, goal.Y, goal.Z), POLE)
		return if side > 0 then shoulder else mirror(shoulder), CFrame.Angles(bend, 0, 0)
	end
	local function limbs(side: number, hip: number, knee: number, sole: number, out: number): Limbs
		local shoulder, elbow = arm(side)
		-- legs hang straight down from a pelvis that turns and tilts
		local swing = turn(hip + 1.5 * walk, -yaw * 0.8 + side * -3, side * out - lean)
		return { shoulder = shoulder, elbow = elbow, hip = swing, knee = CFrame.Angles(rad(knee), 0, 0), ankle = CFrame.Angles(rad(sole - hip - knee), 0, 0) }
	end
	return { pelvis = pelvis, waist = waist, neck = neck, R = limbs(1, hipR, kneeR, soleR, outR), L = limbs(-1, hipL, kneeL, soleL, outL) }
end

-- Where the pocket is: beside the hip and a little ahead, so high that the elbow is bent as much as it looks good.
-- hips and fore: the size of the pelvis and of a forearm
function Stroll.pocket(body: Body, hips: Vector3, fore: Vector3): Vector3
	local bend = rad(34)
	local far = (body.elbow + Vector3.new(0, -body.fore * math.cos(bend), -body.fore * math.sin(bend))).Magnitude
	local x, z = hips.X / 2 + fore.X * 0.1, -hips.Z * 0.12
	local from = body.waist + body.chest + body.shoulder
	local side = Vector3.new(x - from.X, 0, z - from.Z).Magnitude
	local y = from.Y - math.sqrt(math.max(far * far - side * side, 0.04))
	return Vector3.new(x, math.clamp(y, body.hip.Y - body.thigh * 0.4, hips.Y / 2 + 0.25), z)
end

-- The blocky old body has one part for a whole arm or leg, so nothing bends: straight arms run into the pockets, straight legs swing.
-- torso, neck, and for each side shoulder and hip
Stroll.oldPocket = Vector3.new(1.12, -0.12, -0.3)
function Stroll.old(phase: number, walk: number, beat: number): { torso: CFrame, neck: CFrame, R: { shoulder: CFrame, hip: CFrame }, L: { shoulder: CFrame, hip: CFrame } }
	local round, still = phase * 2 * math.pi, 1 - walk
	local cos, sin = math.cos(round) * walk, math.sin(round) * walk
	local swing = 27 * cos
	local breath = math.sin(beat * 1.7) * still
	local function side(way: number): { shoulder: CFrame, hip: CFrame }
		return {
			shoulder = turn(13 - 2 * way * cos + breath, 0, way * (-9 + 1.5 * breath)),
			hip = turn(way * swing + (if way < 0 then 7 * still else 0), 0, way * 3 * still - 1.5 * sin),
		}
	end
	local lean = rad(math.abs(swing))
	local lift = 2 * math.cos(lean) + 0.5 * math.sin(lean) - 2 -- a straight leg stands on the edge of its block
	return {
		torso = CFrame.new(0.06 * sin, lift, 0) * turn(4 + breath, 5 * cos, 1.5 * sin), neck = turn(-8, -4 * cos + 4 * math.sin(beat * 0.45) * still, -1.2 * sin),
		R = side(1), L = side(-1),
	}
end

-- The foot that landed between two moments: "R", "L" or nothing.
function Stroll.landed(before: number, now: number): string?
	if math.floor(now) > math.floor(before) then
		return "R"
	elseif math.floor(now + 0.5) > math.floor(before + 0.5) then
		return "L"
	end
	return nil
end

return Stroll
