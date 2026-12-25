--!strict
-- The joints of a player's body, whatever Roblox builds them from: since May 2026 new avatars hang together with
-- AnimationConstraints, the older ones and the blocky old body (R6) with Motor6Ds. Both have a Transform which Roblox's own
-- animations write before every step of physics. Who wants another pose writes it after them, in RunService.Stepped, every frame.
--   local joints = Joints.of(character)              joints.RightShoulder, joints.Waist, ... also for the old body
--   Joints.pose(joints.RightElbow, turn, share)      instead of the animation. share 1: all the way, 0.5: half of it
--   Joints.add(joints.Waist, turn)                   on top of the animation
-- A turn is meant with straight axes (X right, Y up, -Z ahead) from the body at rest. It may also shift the limb.

export type Joint = {
	item: any, -- the Motor6D or the AnimationConstraint
	at: CFrame, -- where it sits in the part that carries
	limb: CFrame, -- where it sits in the part that hangs on it
	back: boolean, -- the two parts are swapped
	before: CFrame?, after: CFrame?, -- what Joints.add found the last time, and what it left there
}

local Joints = {}

-- limb = { the part that carries it, the name of the joint between them }
local LIMB: { [string]: { string } } = {
	LowerTorso = { "HumanoidRootPart", "Root" }, UpperTorso = { "LowerTorso", "Waist" }, Head = { "UpperTorso", "Neck" }, Torso = { "HumanoidRootPart", "Root" },
	["Left Arm"] = { "Torso", "LeftShoulder" }, ["Right Arm"] = { "Torso", "RightShoulder" }, ["Left Leg"] = { "Torso", "LeftHip" }, ["Right Leg"] = { "Torso", "RightHip" },
}
local BOTH: { [string]: { string } } = {
	UpperArm = { "UpperTorso", "Shoulder" }, LowerArm = { "UpperArm", "Elbow" }, Hand = { "LowerArm", "Wrist" },
	UpperLeg = { "LowerTorso", "Hip" }, LowerLeg = { "UpperLeg", "Knee" }, Foot = { "LowerLeg", "Ankle" },
}
for _, side in { "Left", "Right" } do
	for limb, row in BOTH do
		LIMB[side .. limb] = { if string.find(row[1], "Torso") then row[1] else side .. row[1], side .. row[2] }
	end
end
local KNOWN: { [string]: boolean } = {}
for _, row in LIMB do
	KNOWN[row[2]] = true
end

local function made(item: any, at: CFrame, limb: CFrame, back: boolean): Joint
	return { item = item, at = at, limb = limb, back = back }
end

-- One joint, or nothing if this is something else. The second value is its name.
local function read(item: any): (Joint?, string)
	local first: any, second: any, a: CFrame, b: CFrame
	if item.ClassName == "Motor6D" then
		first, second, a, b = item.Part0, item.Part1, item.C0, item.C1
	else
		local one, two = item.Attachment0, item.Attachment1
		if not one or not two then
			return nil, ""
		end
		first, second, a, b = one.Parent, two.Parent, one.CFrame, two.CFrame
	end
	if first and second then -- the limbs say which joint it is, whatever its name and whichever way round it was built
		local row, other = LIMB[second.Name], LIMB[first.Name]
		if row and (row[1] == first.Name or row[2] == "Neck" and first.Name == "Torso") then
			return made(item, a, b, false), row[2]
		elseif other and (other[1] == second.Name or other[2] == "Neck" and second.Name == "Torso") then
			return made(item, b, a, true), other[2]
		end
	end
	local name = string.gsub(item.Name, " ", "")
	name = if name == "RootJoint" then "Root" else name
	return if KNOWN[name] then made(item, a, b, false) else nil, name
end

function Joints.of(character: Instance): { [string]: Joint }
	local joints: { [string]: Joint } = {}
	for _, item: any in character:GetDescendants() do
		if item.ClassName == "Motor6D" or item.ClassName == "AnimationConstraint" then
			local ok, joint, name = pcall(read, item)
			if ok and joint and not joints[name] then
				joints[name] = joint
			end
		end
	end
	return joints
end

-- the same turn as the joint itself counts it
local function own(joint: Joint, want: CFrame): CFrame
	local axes = joint.at.Rotation
	local turn = axes:Inverse() * want * axes
	return if joint.back then turn:Inverse() else turn
end

function Joints.pose(joint: Joint?, want: CFrame, share: number)
	if joint and joint.item.Parent then
		local goal = own(joint, want)
		joint.item.Transform = if share >= 1 then goal else joint.item.Transform:Lerp(goal, share)
	end
end

-- Roblox lets the animations of a body far away rest for some frames. Then the turn of the frame before still stands in the
-- joint, and adding it again and again would spin the limb. So it always goes on top of what the animation itself wrote.
function Joints.add(joint: Joint?, more: CFrame)
	if joint and joint.item.Parent then
		local found = joint.item.Transform
		local before = if joint.before and found == joint.after then joint.before else found
		joint.item.Transform = before * own(joint, more)
		joint.before, joint.after = before, joint.item.Transform
	end
end

return Joints
