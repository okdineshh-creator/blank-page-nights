--!nocheck
-- Turns every visible part, ring, cone and lamp of the test machine's world into shapes for tools/view/shoot.js.
local roblox = require("@lune/roblox")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local UP = CFrame.Angles(0, 0, math.rad(-90)) -- the viewer's cylinders stand up, Roblox's lie along x
local STAND = CFrame.Angles(math.rad(-90), 0, 0)
local NEON, FIELD = roblox.Enum.Material.Neon, roblox.Enum.Material.ForceField

local function round(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function frame(cf)
	local out = {}
	for _, n in { cf:GetComponents() } do
		table.insert(out, round(n))
	end
	return out
end

return function(world, skip)
	local list, lit, glow = {}, {}, {}
	for _, h in world:GetDescendants() do
		if h.ClassName == "Highlight" and h.Enabled then
			glow[h.Adornee or h.Parent] = h
		end
	end
	for _, p in world:GetDescendants() do
		local class = p.ClassName
		if class == "Part" and p.Transparency < 0.99 and p.CFrame.Position.Y < 5000 and p.Parent.Name ~= "Tester" and not (skip and skip(p)) then
			local size, cf, k = p.Size, p.CFrame, "box"
			local mesh = p:FindFirstChildOfClass("SpecialMesh")
			if mesh or p.Shape == roblox.Enum.PartType.Ball then
				k = "ball"
			elseif p.Shape == roblox.Enum.PartType.Cylinder then
				k, size, cf = "cyl", Vector3.new(size.Y, size.X, size.Z), cf * UP
			elseif p.Shape == roblox.Enum.PartType.Wedge then
				k = "wedge"
			elseif p.Shape == roblox.Enum.PartType.CornerWedge then
				k = "corner"
			end
			local mat = if p.Material == NEON then "neon" elseif p.Material == FIELD then "field" elseif p.Reflectance > 0.1 then "metal" else "smooth"
			local h = glow[p.Parent]
			local color = if h and h.FillTransparency < 0.98 then p.Color:Lerp(h.FillColor, 1 - h.FillTransparency) else p.Color
			table.insert(list, {
				k = k, p = frame(cf), s = { round(size.X), round(size.Y), round(size.Z) }, c = "#" .. color:ToHex(), a = round(1 - p.Transparency), m = mat,
				o = if h and h.OutlineTransparency < 0.9 then 1 else nil,
			})
		elseif class == "CylinderHandleAdornment" and p.Visible and p.Transparency < 0.99 then
			table.insert(list, { k = "ring", p = frame(p.CFrame * STAND * CFrame.Angles(0, math.rad(-(90 + p.Angle / 2)), 0)), r = round(p.Radius), i = round(p.InnerRadius / math.max(p.Radius, 0.001)), c = "#" .. p.Color3:ToHex(), a = round(1 - p.Transparency), arc = math.floor(p.Angle) })
		elseif class == "ConeHandleAdornment" and p.Visible and p.Transparency < 0.99 then
			table.insert(list, { k = "cone", p = frame(p.CFrame * STAND), s = { round(p.Radius), round(p.Height), round(p.Radius) }, c = "#" .. p.Color3:ToHex(), a = round(1 - p.Transparency), m = "flat" })
		elseif class == "PointLight" and p.Enabled and p.Parent.ClassName == "Attachment" then
			local at = p.Parent.WorldPosition
			table.insert(lit, { k = "light", p = { round(at.X), round(at.Y), round(at.Z) }, c = "#" .. p.Color:ToHex(), r = p.Range, power = p.Brightness })
		end
	end
	for _, one in lit do
		table.insert(list, one)
	end
	return list
end
