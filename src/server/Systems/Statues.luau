--!strict
-- The top three of each leaderboard stand in the Hall of Names as statues of gold, silver and bronze. Every statue is the
-- player's own avatar, posed once and then fixed: no animation, no physics. Until Roblox has given us the avatar, or if
-- it never does, the hooded stone figure that belongs to the hall stays in its place.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Paint = require(Shared.Looks.Areas.Paint)

local TALL = 6.6 -- every statue is this high from its soles to the top of its head, whatever the avatar's own size
local AGAIN = 200 -- seconds until an avatar that did not come may be asked for again: it is with the next list
local METAL = { Color3.fromHex("D9A441"), Color3.fromHex("AEB6C2"), Color3.fromHex("A5673A") }
local PAGES = Color3.fromHex("EFE6D0")

-- What holds what: part, the part it hangs on, and the name of the joint. Parents come first
local BODY = {
	{ "LowerTorso", "HumanoidRootPart", "Root" }, { "UpperTorso", "LowerTorso", "Waist" }, { "Head", "UpperTorso", "Neck" },
	{ "LeftUpperArm", "UpperTorso", "LeftShoulder" }, { "LeftLowerArm", "LeftUpperArm", "LeftElbow" }, { "LeftHand", "LeftLowerArm", "LeftWrist" },
	{ "RightUpperArm", "UpperTorso", "RightShoulder" }, { "RightLowerArm", "RightUpperArm", "RightElbow" }, { "RightHand", "RightLowerArm", "RightWrist" },
	{ "LeftUpperLeg", "LowerTorso", "LeftHip" }, { "LeftLowerLeg", "LeftUpperLeg", "LeftKnee" }, { "LeftFoot", "LeftLowerLeg", "LeftAnkle" },
	{ "RightUpperLeg", "LowerTorso", "RightHip" }, { "RightLowerLeg", "RightUpperLeg", "RightKnee" }, { "RightFoot", "RightLowerLeg", "RightAnkle" },
}
local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
-- Everybody holds an open grimoire in the left hand and stands firm. The other arm is what makes the place:
-- the first lifts it to the sky, the second rests the fist on the hip, the third holds it to the heart.
local function stance(more: { [string]: CFrame }): { [string]: CFrame }
	local pose = {
		LeftShoulder = turn(34, 0, -8), LeftElbow = turn(72, 0, 0), LeftWrist = turn(-12, 0, 0),
		LeftHip = turn(6, 0, -7), RightHip = turn(-5, 0, 7), LeftKnee = turn(-6, 0, 0), RightKnee = turn(-3, 0, 0),
		LeftAnkle = turn(0, 0, 7), RightAnkle = turn(8, 0, -7), Waist = turn(-3, 0, 0),
	}
	for joint, cf in more do
		pose[joint] = cf
	end
	return pose
end
local POSES = {
	stance({ RightShoulder = turn(168, 0, 14), RightElbow = turn(14, 0, 0), Neck = turn(10, -8, 0) }),
	stance({ RightShoulder = turn(-28, 0, 38), RightElbow = turn(88, 0, -40), Neck = turn(3, 12, 0) }),
	stance({ RightShoulder = turn(38, 24, 0), RightElbow = turn(104, 0, -30), Neck = turn(-4, 0, 0) }),
}

local Statues = {}
local wanted: { [string]: { place: number, id: number } } = {} -- spot -> who belongs there, 0 = nobody
local standing: { [string]: { id: number, model: Model? } } = {}
local failed: { [string]: number } = {} -- spot -> when its avatar did not come
local busy, again = false, false

local function hub(): Instance?
	local world = Workspace:FindFirstChild("World")
	return if world then world:FindFirstChild(Content.areas[1].id) else nil
end

local function joint(part: BasePart, name: string): CFrame
	local at = part:FindFirstChild(name .. "RigAttachment")
	return if at and at:IsA("Attachment") then at.CFrame else CFrame.identity
end

-- Puts every part where the pose wants it. Works the same whatever kind of joints Roblox builds avatars with.
local function set(model: Model, root: CFrame, pose: { [string]: CFrame })
	local first = model:FindFirstChild("HumanoidRootPart") :: BasePart
	first.CFrame = root
	for _, bone in BODY do
		local part, on = model:FindFirstChild(bone[1]), model:FindFirstChild(bone[2])
		if part and on and part:IsA("BasePart") and on:IsA("BasePart") then
			part.CFrame = on.CFrame * joint(on, bone[3]) * (pose[bone[3]] or CFrame.identity) * joint(part, bone[3]):Inverse()
		end
	end
	for _, thing in model:GetChildren() do
		local handle = if thing:IsA("Accessory") then thing:FindFirstChild("Handle") else nil
		local weld = if handle then handle:FindFirstChildWhichIsA("Weld") else nil
		if weld and weld.Part1 then
			(handle :: BasePart).CFrame = weld.Part1.CFrame * weld.C1 * weld.C0:Inverse()
		end
	end
end

-- How far the soles and the top of the head are from the middle of the body.
local function reach(model: Model): (number, number)
	local low, high = 0, 0
	local root = (model:FindFirstChild("HumanoidRootPart") :: BasePart).CFrame
	for _, name in { "LeftFoot", "RightFoot", "Head" } do
		local part = model:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			local y = root:PointToObjectSpace(part.CFrame.Position).Y
			low = math.min(low, y - part.Size.Y / 2)
			high = math.max(high, y + part.Size.Y / 2)
		end
	end
	return low, high
end

-- What could move a statue, or has no place on metal.
local function loose(thing: Instance): boolean
	return thing.Name == "HumanoidRootPart" or thing:IsA("Humanoid") or thing:IsA("JointInstance") or thing:IsA("Constraint") or thing:IsA("LuaSourceContainer")
		or thing:IsA("Clothing") or thing:IsA("ShirtGraphic") or thing:IsA("BodyColors")
end

-- Turns skin, clothes and hair into one metal. Only the face keeps its picture, so everybody can see who it is.
local function cast(model: Model, metal: Color3)
	local out: { Instance } = {}
	for _, thing in model:GetDescendants() do
		local onHead = thing:FindFirstAncestor("Head") ~= nil
		if loose(thing) or ((thing:IsA("SurfaceAppearance") or thing:IsA("Decal")) and not onHead) then
			table.insert(out, thing)
		elseif thing:IsA("BasePart") then
			thing.Anchored, thing.CanCollide, thing.CanTouch, thing.CanQuery = true, false, false, false
			thing.Material, thing.Color, thing.Reflectance = Enum.Material.Metal, Paint.body(metal, "metal"), 0.08
			if thing:IsA("MeshPart") and thing.Name ~= "Head" then
				thing.TextureID = ""
			end
		elseif thing:IsA("SpecialMesh") and not onHead then
			thing.TextureId = ""
		end
	end
	for i = #out, 1, -1 do -- from the inside out
		out[i]:Destroy()
	end
end

local function block(model: Model, size: Vector3, cf: CFrame, color: Color3)
	local part = Instance.new("Part")
	part.Name = "Book"
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.Material, part.Color, part.Size, part.CFrame = Enum.Material.Metal, Paint.body(color, "metal"), size, cf
	part.Parent = model
end

-- An open grimoire in the left hand, its pages turned to whoever stands in front of the statue.
local function book(model: Model, floor: CFrame, metal: Color3)
	local hand = model:FindFirstChild("LeftHand")
	if hand and hand:IsA("BasePart") then
		local middle = CFrame.new(hand.CFrame.Position) * floor.Rotation * CFrame.new(0, 0.75, -0.35) * turn(-66, 0, 0)
		for side = -1, 1, 2 do
			local leaf = middle * turn(0, 0, side * 20)
			block(model, Vector3.new(1.1, 0.12, 1.6), leaf * CFrame.new(side * 0.55, 0, 0), metal)
			block(model, Vector3.new(0.98, 0.12, 1.42), leaf * CFrame.new(side * 0.52, 0.09, 0), PAGES)
		end
	end
end

local function build(id: number): Model?
	local ok, model = pcall(function()
		local look = Players:GetHumanoidDescriptionFromUserIdAsync(id)
		return Players:CreateHumanoidModelFromDescriptionAsync(look, Enum.HumanoidRigType.R15)
	end)
	local root = if ok then model:FindFirstChild("HumanoidRootPart") else nil
	if not root then
		return nil
	end
	-- soft clothes need a moving body to hang right, so a statue does without them
	for _, thing in model:GetChildren() do
		if thing:IsA("Accessory") and thing.AccessoryType ~= Enum.AccessoryType.Hair and thing:FindFirstChildWhichIsA("WrapLayer", true) then
			thing:Destroy()
		end
	end
	set(model, CFrame.identity, {})
	local low, high = reach(model)
	model:ScaleTo(model:GetScale() * TALL / math.max(1, high - low))
	return model
end

local function put(hall: Instance, spot: string, at: BasePart, place: number, id: number)
	local model = build(id)
	if not model then
		failed[spot] = os.clock()
		return
	end
	local floor = at.CFrame * CFrame.new(0, -at.Size.Y / 2, 0)
	set(model, floor, POSES[place])
	local low = reach(model)
	set(model, floor * CFrame.new(0, -low, 0), POSES[place])
	cast(model, METAL[place])
	book(model, floor, METAL[place])
	model.Name = spot
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local old = standing[spot]
	if old and old.model then
		old.model:Destroy()
	end
	standing[spot] = { id = id, model = model }
	failed[spot] = nil
	model.Parent = hall
end

local function clear(spot: string)
	local old = standing[spot]
	if old and old.model then
		old.model:Destroy()
	end
	standing[spot] = nil
end

-- The stone figure is only seen while nobody has the place. Its small pieces are a second model with the same name.
local function stone(place: Instance, spot: string)
	local empty = standing[spot] == nil
	local named = place:FindFirstChild("Named")
	for _, figure in if named then named:GetChildren() else {} do
		if figure.Name == spot and figure:GetAttribute("Empty") ~= empty then
			figure:SetAttribute("Empty", empty)
			for _, part in figure:GetDescendants() do
				if part:IsA("BasePart") then
					part.Transparency = if empty then 0 else 1
				end
			end
		end
	end
end

-- One avatar after the other, so nine of them never ask Roblox at the same moment.
local function work()
	repeat
		again = false
		local place = hub()
		local spots = place and place:FindFirstChild("Spots")
		for spot, who in if place and spots then table.clone(wanted) else {} do
			local at = (spots :: Instance):FindFirstChild(spot)
			local now = standing[spot]
			if at and at:IsA("BasePart") and (if now then now.id else 0) ~= who.id then
				if who.id == 0 then
					clear(spot)
				elseif os.clock() - (failed[spot] or -AGAIN) >= AGAIN then
					put(place :: Instance, spot, at, who.place, who.id)
				end
				stone(place :: Instance, spot)
				task.wait(0.2)
			end
		end
	until not again
	busy = false
end

-- rows = the board, best first. Only a change in the first three does anything.
function Statues.set(kind: string, rows: { any })
	for place = 1, 3 do
		wanted["statue_" .. kind .. place] = { place = place, id = if rows[place] then rows[place].id else 0 }
	end
	again = true
	if not busy then
		busy = true
		task.spawn(work)
	end
end

return Statues
