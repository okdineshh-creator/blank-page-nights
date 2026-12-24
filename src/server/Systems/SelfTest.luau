--!strict
-- Runs once when Play is pressed in Studio and prints one line per system, so a broken part is seen at once.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Net = require(Shared.Net)
local Rounds = require(Shared.Rules.Rounds)
local Blank = require(script.Parent.Blank)
local Fight = require(script.Parent.Fight)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local World = require(script.Parent.World)

local SelfTest = {}

-- A whole fight in one blink: first wave of the first area against a brand new knight.
local function fight(): (boolean, string)
	local profile = Blank.new(0)
	profile.book, profile.books.matchbook = "matchbook", { n = 1 }
	local _, stats = People.numbers(profile, 0)
	local now, ended = 0, false
	local f = Fight.new({ x = 0, z = 0, radius = 48, now = 0, rng = math.random :: any, emit = function(event, fields)
		ended = ended or (event == "die" and fields.last == true)
	end })
	f:join(1, stats).auto = true
	local info = Rounds.get(Content.areas[1], 1)
	f:begin(info :: any, info.recommended, info.recommended * 5)
	while now < 60 and not ended do
		now += 0.05
		f:place(1, 0, 10, 0)
		f:step(now, 0.05)
	end
	return ended, string.format("%.0f s", now)
end

local function remotes(): (boolean, string)
	local folder, n = ReplicatedStorage:FindFirstChild(Net.Folder), 0
	for name in Net.Requests :: any do
		if folder and folder:FindFirstChild(name) then
			n += 1
		end
	end
	return n > 15, `{n} requests`
end

local function world(): (boolean, string)
	local built = {}
	for _, area in Content.openAreas do
		local folder = Workspace:FindFirstChild("World")
		if folder and folder:FindFirstChild(area.id) and not table.find(World.plain, area.id) then
			table.insert(built, area.id)
		end
	end
	return #World.plain == 0, `{#built} of {#Content.openAreas} areas built`
end

local CHECKS: { { name: string, run: () -> (boolean, string) } } = {
	{ name = "Fight", run = fight },
	{ name = "Messages", run = remotes },
	{ name = "World", run = world },
	{ name = "Saving", run = function()
		return Profiles.mode ~= "memory", if Profiles.mode == "memory" then "off: allow Studio access to API services" else Profiles.mode
	end },
	{ name = "Shop", run = function()
		local n = 0
		for _, item in Content.shop do
			n += if item.productId > 0 then 1 else 0
		end
		return n == #Content.shop, `{n} of {#Content.shop} items have a number from Creator Hub`
	end },
	{ name = "Looks", run = function()
		local looks = Shared:FindFirstChild("Looks")
		local n = if looks then #looks:GetDescendants() else 0
		return n > 20, `{n} files`
	end },
	{ name = "World files", run = function()
		return ServerStorage:FindFirstChild("WorldBuild") ~= nil, ""
	end },
}

function SelfTest.start()
	task.delay(3, function()
		print(`[Blank Page Nights] version {Config.Version}`)
		for _, check in CHECKS do
			local ran, good, note = pcall(check.run)
			print(`  {if ran and good then "OK  " else "LOOK"} {check.name} {if ran then note else tostring(good)}`)
		end
	end)
end

return SelfTest
