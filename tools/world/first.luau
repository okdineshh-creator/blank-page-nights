--!nocheck
-- What people see when Studio opens the place, before anybody presses Play: the land under the buildings, the lobby in its
-- evening light with its skyline, the camera on the square, and a label with the version. Runs on a baked place file, twice is
-- fine. The server takes everything called FirstLook away when the game starts.
--   lune run tools/world/first dist/ship.rbxl
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local ground = require("./ground")
local load = require("./load")

local LOBBY = "chimewick"

-- the land in the lobby's own colours, the evening light, the skyline, and the camera on the square
local function lobby(place)
	local workspace = place:GetService("Workspace")
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	local plan = load("src/shared/Looks/Areas/" .. LOBBY)
	for _, names in plan.land do
		if type(names) == "table" then
			for name, text in names do
				terrain:SetMaterialColor(roblox.Enum.Material[name], roblox.Color3.fromHex(string.match(text, "^%x+")))
			end
		end
	end
	if plan.land.water then
		terrain.WaterColor = roblox.Color3.fromHex(plan.land.water)
	end

	local far = place:GetService("ReplicatedStorage").WorldSky[LOBBY]:Clone()
	far.Name, far.Parent = "FirstLook", workspace

	load.place = place
	local lighting = place:GetService("Lighting")
	lighting:ClearAllChildren()
	local Light = load("src/shared/Looks/Areas/Light")
	local mood = Light.of(plan.square)
	Light.show(mood, false)
	lighting.TimeOfDay = string.format("%02d:%02d:00", mood.clock // 1, math.round(mood.clock % 1 * 60)) -- ClockTime is not saved in files

	local camera = workspace:FindFirstChildOfClass("Camera") or roblox.Instance.new("Camera")
	local at, goal = roblox.Vector3.new(48, 26, 128), roblox.Vector3.new(-14, 20, 10)
	camera.CFrame, camera.Focus, camera.FieldOfView = roblox.CFrame.lookAt(at, goal), roblox.CFrame.new(goal), 70
	camera.Name, camera.Parent = "Camera", workspace
	workspace.CurrentCamera = camera
end

local function label(place, version)
	local UDim2 = roblox.UDim2
	local Theme = load("src/shared/Theme")
	local gui = roblox.Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "FirstLook", false
	local function add(class, parent, set)
		local made = roblox.Instance.new(class)
		for key, value in set do
			made[key] = value
		end
		made.Parent = parent
		return made
	end
	local card = add("Frame", gui, {
		Name = "Card", AnchorPoint = roblox.Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(430, 74),
		BackgroundColor3 = Theme.Color.ink, BackgroundTransparency = 0.08, BorderSizePixel = 0,
	})
	add("UICorner", card, { CornerRadius = roblox.UDim.new(0, 12) })
	add("UIStroke", card, { Color = Theme.Color.gold, Thickness = 2 })
	local function line(name, text, size, y, colour)
		add("TextLabel", card, {
			Name = name, Text = text, TextSize = size, TextColor3 = colour, FontFace = Theme.Font.bodyBold, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, size + 6),
		})
	end
	line("Version", `Blank Page Nights, version {version}`, 22, 10, Theme.Color.goldPale)
	line("Hint", "Press Play (F5) to start", 16, 42, Theme.Color.textOnInk)
	gui.Parent = place:GetService("StarterGui")
end

local function run(file)
	local place = roblox.deserializePlace(fs.readFile(file))
	local version = string.match(fs.readFile("src/shared/Config.luau"), 'Version = "([%d%.]+)"')
	for _, home in { place:GetService("Workspace"), place:GetService("StarterGui") } do
		local old = home:FindFirstChild("FirstLook")
		if old then
			old:Destroy()
		end
	end
	local bytes, blocks = ground.all()
	place:GetService("Workspace"):FindFirstChildOfClass("Terrain").SmoothGrid = bytes
	lobby(place)
	label(place, version)
	fs.writeFile(file, roblox.serializePlace(place))
	print(`first look: version {version}, land in {blocks} blocks, {math.round(#bytes / 1024)} KB`)
end

run(process.args[1] or "dist/game.rbxl")
