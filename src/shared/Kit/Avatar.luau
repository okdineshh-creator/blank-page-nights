--!strict
-- The body of a player as a set of bones, so that a robe can be drawn for any avatar: its limbs lead, the cloth follows.
-- Every bone is the middle of one limb. In the game an avatar's own parts hold them, in previews the figure in Standin does.
local SheetModule = require(script.Parent.Sheet)

-- chin, arms: how high the chin and the tops of the arms are above the middle of the chest. nil: at its upper edge, as on the plain body
export type Body = { chest: Vector3, hips: Vector3, head: Vector3, arm: Vector3, fore: Vector3, leg: Vector3, shin: Vector3, chin: number?, arms: number? }

local Avatar = {}

-- Roblox's own plain body
Avatar.plain = {
	chest = Vector3.new(2, 1.6, 1), hips = Vector3.new(2, 0.4, 1), head = Vector3.new(1.2, 1.2, 1.2),
	arm = Vector3.new(1, 1.17, 1), fore = Vector3.new(1, 1.05, 1), leg = Vector3.new(1, 1.22, 1), shin = Vector3.new(1, 1.19, 1),
} :: Body

-- The parts of an avatar that hold the bones: bone = { new kind of body, old kind, how far the middle of the limb is from the middle of the old part }
Avatar.parts = {
	Chest = { "UpperTorso", "Torso", 0.2 }, Hips = { "LowerTorso", "Torso", -0.8 }, Head = { "Head", "Head", 0 },
	ArmL = { "LeftUpperArm", "Left Arm", 0.42 }, ArmR = { "RightUpperArm", "Right Arm", 0.42 },
	ForeL = { "LeftLowerArm", "Left Arm", -0.3 }, ForeR = { "RightLowerArm", "Right Arm", -0.3 },
	LegL = { "LeftUpperLeg", "Left Leg", 0.4 }, LegR = { "RightUpperLeg", "Right Leg", 0.4 },
	ShinL = { "LeftLowerLeg", "Left Leg", -0.5 }, ShinR = { "RightLowerLeg", "Right Leg", -0.5 },
} :: { [string]: { any } }

-- How high the shoulders are above the middle of the chest. On many avatars the box around the upper body reaches up the neck,
-- so its upper edge alone would put the collar in front of the face.
function Avatar.shoulder(b: Body): number
	local top = b.chest.Y / 2
	return math.clamp(math.min((b.chin or top) + 0.06, (b.arms or top) + 0.14, top), top * 0.1, top)
end

-- Only the bones, standing at rest. They are held by an avatar.
function Avatar.bones(s: SheetModule.Builder, b: Body)
	local foot = 0.25
	local shin = foot + b.shin.Y * 0.46
	local leg = shin + (b.shin.Y + b.leg.Y) * 0.323
	local hips = leg + b.leg.Y * 0.35 + b.hips.Y * 0.5
	local chest = hips + (b.hips.Y + b.chest.Y) / 2
	local arm = chest + (if b.arms then b.arms - b.arm.Y / 2 else b.chest.Y * 0.35 - b.arm.Y * 0.337)
	local fore = arm - (b.arm.Y + b.fore.Y) * 0.267
	s:bone("Hips", "Root", { 0, hips, 0 })
	s:bone("Chest", "Root", { 0, chest, 0 })
	s:bone("Head", "Root", { 0, chest + (b.chin or b.chest.Y / 2) + b.head.Y / 2, 0 })
	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Root", { side * (b.chest.X + b.arm.X) / 2, arm, 0 })
		s:bone("Fore" .. L, "Root", { side * (b.chest.X + b.arm.X) / 2, fore, 0 })
		s:bone("Leg" .. L, "Root", { side * b.leg.X / 2, leg, 0 })
		s:bone("Shin" .. L, "Root", { side * b.leg.X / 2, shin, 0 })
	end)
end

return Avatar
