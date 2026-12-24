--!nocheck
-- A pretend avatar service for tests and pictures: Roblox's plain R15 body with a face, a shirt, a hat, a soft jacket
-- and real joints. Avatar.fail = true makes every request fail, Avatar.asked counts them.
local roblox = require("@lune/roblox")
local V3, CF = roblox.Vector3, roblox.CFrame
local Avatar = { fail = false, asked = 0 }

-- part, size, and its joints: name -> where
local PARTS = {
	{ "HumanoidRootPart", 2, 2, 1, { Root = { 0, -1, 0 } } },
	{ "LowerTorso", 2, 0.4, 1, { Root = { 0, -0.2, 0 }, Waist = { 0, 0.2, 0 }, LeftHip = { -0.5, -0.2, 0 }, RightHip = { 0.5, -0.2, 0 } } },
	{ "UpperTorso", 2, 1.6, 1, { Waist = { 0, -0.8, 0 }, Neck = { 0, 0.8, 0 }, LeftShoulder = { -1, 0.56, 0 }, RightShoulder = { 1, 0.56, 0 } } },
	{ "Head", 1.2, 1.2, 1.2, { Neck = { 0, -0.6, 0 } } },
	{ "UpperArm", 1, 1.17, 1, { Shoulder = { 0.5, 0.39, 0 }, Elbow = { 0, -0.33, 0 } } },
	{ "LowerArm", 1, 1.05, 1, { Elbow = { 0, 0.26, 0 }, Wrist = { 0, -0.5, 0 } } },
	{ "Hand", 1, 0.3, 1, { Wrist = { 0, 0.125, 0 } } },
	{ "UpperLeg", 1, 1.22, 1, { Hip = { 0, 0.42, 0 }, Knee = { 0, -0.4, 0 } } },
	{ "LowerLeg", 1, 1.19, 1, { Knee = { 0, 0.38, 0 }, Ankle = { 0, -0.55, 0 } } },
	{ "Foot", 1, 0.3, 1, { Ankle = { 0, 0.1, 0 } } },
}

local function new(class, parent, props)
	local item = roblox.Instance.new(class)
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

local function limb(model, side, row)
	local name = side .. row[1]
	local part = new("Part", model, { Name = name, Size = V3.new(row[2], row[3], row[4]), Color = roblox.Color3.fromRGB(240, 190, 150) })
	for joint, at in row[5] do
		local x = if side == "Right" then -at[1] else at[1]
		new("Attachment", part, { Name = side .. joint .. "RigAttachment", CFrame = CF.new(x, at[2], at[3]) })
		new("Motor6D", part, { Name = side .. joint })
	end
	return part
end

local function build()
	local model = roblox.Instance.new("Model")
	for i, row in PARTS do
		if i <= 4 then
			limb(model, "", row)
		else
			limb(model, "Left", row)
			limb(model, "Right", row)
		end
	end
	model.HumanoidRootPart.Transparency = 1
	new("Decal", model.Head, { Name = "face", Texture = "rbxasset://textures/face.png" })
	new("Shirt", model, {})
	new("LocalScript", model, { Name = "Animate" })
	new("Animator", new("Humanoid", model, {}), {})
	local function wear(name, kind, size, at)
		local thing = new("Accessory", model, { Name = name, AccessoryType = kind })
		local handle = new("MeshPart", thing, { Name = "Handle", Size = size, TextureID = "rbxassetid://1" })
		new("Weld", handle, { Name = "AccessoryWeld", Part0 = handle, Part1 = model.Head, C0 = CF.new(0, -size.Y / 2, 0), C1 = CF.new(at) })
		return handle
	end
	wear("Hat", roblox.Enum.AccessoryType.Hat, V3.new(1.5, 0.7, 1.5), V3.new(0, 0.5, 0))
	new("WrapLayer", wear("Jacket", roblox.Enum.AccessoryType.Jacket, V3.new(2.4, 2, 1.4), V3.new(0, -2, 0)), {})
	return model
end

local scales = setmetatable({}, { __mode = "k" })
function Avatar.install()
	roblox.implementMethod("Model", "GetScale", function(self)
		return scales[self] or 1
	end)
	roblox.implementMethod("Model", "ScaleTo", function(self, to)
		local times = to / (scales[self] or 1)
		scales[self] = to
		for _, thing in self:GetDescendants() do
			if thing:IsA("BasePart") then
				thing.Size *= times
			elseif thing:IsA("Attachment") then
				thing.CFrame = thing.CFrame.Rotation + thing.CFrame.Position * times
			elseif thing:IsA("Weld") then
				thing.C0, thing.C1 = thing.C0.Rotation + thing.C0.Position * times, thing.C1.Rotation + thing.C1.Position * times
			end
		end
	end)
	roblox.implementMethod("Players", "GetHumanoidDescriptionFromUserIdAsync", function(_, id)
		Avatar.asked += 1
		assert(not Avatar.fail and id > 0, "HTTP 500 (pretend)")
		return roblox.Instance.new("HumanoidDescription")
	end)
	roblox.implementMethod("Players", "CreateHumanoidModelFromDescriptionAsync", function()
		return build()
	end)
end

return Avatar
