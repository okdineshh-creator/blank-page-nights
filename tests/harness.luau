--!nocheck
-- Starts the built game on the test machine and adds the few Roblox parts the machine itself does not have.
--   local sim = Harness.server()        a server that has just started
local Sim = require("../tools/lune/sim")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local V2, V3 = roblox.Vector2, roblox.Vector3

local Harness = {}

-- Roblox's shop, as far as the game needs it. owned["101 555"] = that player has that pass, prompts = windows opened,
-- restricted = their country forbids paid random items, receipt = what the game set as ProcessReceipt,
-- products = the developer products in Creator Hub as { ProductId, Name, PriceInRobux }, or nil while Roblox does not answer
Harness.market = { owned = {}, prompts = {}, restricted = false, receipt = nil, asked = 0, products = {} }

Harness.teleports = {} -- players the game has sent to another server
Harness.log = {} -- what the Output window of Studio would show

local ready = false
local function install()
	if ready then
		return
	end
	ready = true
	local events = {
		UserInputService = { "WindowFocusReleased", "WindowFocused" },
		ProximityPromptService = { "PromptShown", "PromptHidden", "PromptTriggered" },
		MarketplaceService = { "PromptGamePassPurchaseFinished", "PromptProductPurchaseFinished" },
	}
	for class, names in events do
		for _, event in names do
			roblox.implementProperty(class, event, function(self)
				return Sim.signalOf(self, event)
			end, function() end)
		end
	end
	roblox.implementMethod("PhysicsService", "RegisterCollisionGroup", function() end)
	roblox.implementMethod("PhysicsService", "CollisionGroupSetCollidable", function() end)
	for _, name in { "Play", "Stop" } do
		roblox.implementMethod("HapticEffect", name, function() end)
	end
	local market = Harness.market
	roblox.implementProperty("MarketplaceService", "ProcessReceipt", function()
		return market.receipt
	end, function(_, fn)
		market.receipt = fn
	end)
	roblox.implementProperty("TextChatService", "OnIncomingMessage", function()
		return Harness.chatTag
	end, function(_, fn)
		Harness.chatTag = fn
	end)
	for _, name in { "PromptProductPurchase", "PromptGamePassPurchase" } do
		roblox.implementMethod("MarketplaceService", name, function(_, player, number)
			table.insert(market.prompts, { player = player, number = number, kind = name })
		end)
	end
	roblox.implementMethod("MarketplaceService", "UserOwnsGamePassAsync", function(_, userId, number)
		market.asked += 1
		return market.owned[`{userId} {number}`] == true
	end)
	roblox.implementMethod("MarketplaceService", "GetProductInfoAsync", function(_, number)
		for _, product in market.products or {} do
			if product.ProductId == number then
				return product
			end
		end
		return { PriceInRobux = number, Name = "Item" }
	end)
	roblox.implementMethod("MarketplaceService", "GetDeveloperProductsAsync", function()
		assert(market.products, "HTTP 500 (pretend)")
		local all, page, size = market.products, 1, 50
		local pages
		pages = {
			IsFinished = #all <= size,
			GetCurrentPage = function()
				return table.move(all, (page - 1) * size + 1, math.min(page * size, #all), 1, {})
			end,
			AdvanceToNextPageAsync = function()
				page += 1
				pages.IsFinished = page * size >= #all
			end,
		}
		return pages
	end)
	roblox.implementMethod("PolicyService", "GetPolicyInfoForPlayerAsync", function()
		return { ArePaidRandomItemsRestricted = market.restricted }
	end)
	roblox.implementMethod("AnalyticsService", "LogOnboardingFunnelStepEvent", function() end)
	-- auto-farm and the race walk for the player: here they get there at the speed of the body
	local moved = {}
	roblox.implementMethod("Player", "Move", function(self, way)
		local root = self.Character and self.Character:FindFirstChild("HumanoidRootPart")
		local human = self.Character and self.Character:FindFirstChildOfClass("Humanoid")
		local now = Harness.sim.now
		local dt = math.clamp(now - (moved[self.UserId] or 0), 0, 0.05)
		moved[self.UserId] = now
		if root and way.Magnitude > 0.1 then
			root.CFrame += way.Unit * (if human then human.WalkSpeed else 16) * dt
		end
	end)
	roblox.implementMethod("TeleportOptions", "SetTeleportData", function(self, data)
		Sim.extraOf(self).data = data
	end)
	roblox.implementMethod("TeleportService", "TeleportAsync", function(_, place, players, options)
		table.insert(Harness.teleports, { place = place, players = players, data = Sim.extraOf(options).data })
	end)
	roblox.implementMethod("Stats", "GetTotalMemoryUsageMb", function()
		return 900
	end)
	roblox.implementMethod("LogService", "GetLogHistory", function()
		return Harness.log
	end)
	for i, name in { "GetSunDirection", "GetMoonDirection" } do
		pcall(roblox.implementMethod, "Lighting", name, function(self) -- a test may bring its own
			local turn = self.ClockTime / 24 * 2 * math.pi + (i - 1) * math.pi
			local lean = math.rad(self.GeographicLatitude)
			return V3.new(math.sin(turn) * math.cos(lean), -math.cos(turn) * math.cos(lean), math.sin(lean))
		end)
	end
end

-- The machine does not lay screens out, so every new piece gets a size to work with.
local function sized(class, parent)
	local i = roblox.Instance.new(class)
	if i:IsA("ScreenGui") then
		i.AbsolutePosition, i.AbsoluteSize = V2.new(0, 0), V2.new(812, 375)
	elseif i:IsA("GuiObject") then
		i.AbsolutePosition, i.AbsoluteSize = V2.new(0, 0), V2.new(100, 100)
	end
	if parent then
		i.Parent = parent
	end
	return i
end

-- Data stores that take a moment to answer, as the real ones do.
local function slowStores(sim, seconds)
	function sim:store(name)
		local quick, slow = Sim.store(self, name), {}
		for _, call in { "GetAsync", "SetAsync", "UpdateAsync", "RemoveAsync" } do
			slow[call] = function(_, ...)
				sim.env.task.wait(seconds / 2)
				local out = quick[call](quick, ...)
				sim.env.task.wait(seconds / 2)
				return out
			end
		end
		return slow
	end
end

-- options: stores (shared between servers), jobId, quiet, strict, storeLag (seconds), flags = { studio, touch },
-- opening = true: the real start of a new player, with the short first fight and the closed gate. Most tests go straight in.
function Harness.new(options)
	options = options or {}
	local sim = Sim.new("dist/game.rbxl", options)
	Harness.sim = sim
	install()
	sim.game.JobId = options.jobId or "server-1"
	sim.game.PlaceId = 1
	sim.game.GameId = 1
	sim.game.CreatorId = options.owner or 0
	sim.game.CreatorType = roblox.Enum.CreatorType.User
	local stats = sim.game:GetService("Stats")
	stats.SceneDrawcallCount, stats.SceneTriangleCount = 700, 300000
	if options.storeLag then
		slowStores(sim, options.storeLag)
	end
	sim.env.Instance = { new = sized }
	function sim:join(name, userId)
		local player = Sim.join(self, name, userId)
		player.DisplayName = name
		return player
	end
	sim:need("ReplicatedStorage/Shared/Config").Flags.opening = options.opening == true
	sim.camera.ViewportSize = V2.new(812, 375)
	for _, thing in sim.game:GetService("Workspace"):GetChildren() do
		if thing.ClassName == "Camera" then -- a finished place file brings Studio's camera along, which has no screen size here
			thing.ViewportSize = V2.new(812, 375)
		end
	end
	local pads, gui = sim.game:GetService("UserInputService"), sim.game:GetService("GuiService")
	local touch = options.flags ~= nil and options.flags.touch == true
	pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = touch, not touch, not touch, false
	gui.TopbarInset, gui.ReducedMotionEnabled, gui.TouchControlsEnabled = roblox.Rect.new(170, 0, 812, 58), false, touch
	return sim
end

function Harness.server(options)
	local sim = Harness.new(options)
	sim:start("ServerScriptService/Server")
	sim:run(0.2)
	return sim
end

-- Starts the phone side for one player who has joined. Only one player per machine can have it.
-- In Roblox a model inside a picture hears when the picture is destroyed together with its page. The test machine
-- does not tell things further down, so models whose picture is gone are taken away here.
local function tidyPictures(sim, Rigs)
	local shown, show = {}, Rigs.show
	Rigs.show = function(kind, id, view, options)
		local rig = show(kind, id, view, options)
		table.insert(shown, { rig = rig, view = view })
		return rig
	end
	Sim.signalOf(sim.game:GetService("RunService"), "Stepped"):Connect(function()
		for i = #shown, 1, -1 do
			local ok, there = pcall(function()
				return shown[i].view:IsDescendantOf(sim.game)
			end)
			if not ok or not there then
				pcall(function()
					shown[i].rig:Destroy()
				end)
				table.remove(shown, i)
			end
		end
	end)
end

function Harness.client(sim, player)
	local players = sim.game:GetService("Players")
	sim.keep = { players } -- the machine forgets values of things nobody holds
	sim.localPlayer, players.LocalPlayer = player, player
	local function get(name)
		return sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/" .. name)
	end
	tidyPictures(sim, get("Rigs"))
	sim:start("StarterPlayer/StarterPlayerScripts/Client")
	sim:run(0.5)
	return get
end

-- Brings a player through the barrier ahead: up to it, so that it bursts, then a few studs behind it. The next round begins.
function Harness.onward(sim, person)
	local run = person.run
	local turn = math.rad(run.wall.face)
	local dx, dz = -math.sin(turn), -math.cos(turn)
	for _, far in { -6, 6 } do
		local root = person.player.Character:FindFirstChild("HumanoidRootPart")
		root.CFrame = roblox.CFrame.new(run.wall.x + dx * far, 3, run.wall.z + dz * far)
		sim:run(0.2)
	end
end

-- Numbers to try without touching a file: "Level.later=1.6;Pay.power=0.05". Grind. in front means Content/Grind, else Config.
function Harness.change(sim, changes)
	local Config, grind = sim:need("ReplicatedStorage/Shared/Config"), sim:need("ReplicatedStorage/Shared/Content").grind
	for path, value in string.gmatch(changes, "([%w%.]+)=([%d%.]+)") do
		local names = string.split(path, ".")
		local at, first = Config, 1
		if names[1] == "Grind" then
			at, first = grind, 2
		end
		for i = first, #names - 1 do
			at = at[tonumber(names[i]) or names[i]]
		end
		at[tonumber(names[#names]) or names[#names]] = tonumber(value)
	end
end

-- Counts checks: local check, done = Harness.checks("shop"). done() ends the script, with an error code if one failed.
function Harness.checks(title)
	local good, bad = 0, 0
	local function check(what, ok, more)
		if ok then
			good += 1
		else
			bad += 1
			print(`  FAIL {what}{if more ~= nil then ` ({more})` else ""}`)
		end
	end
	return check, function()
		print(`{title}: {good} checks passed{if bad > 0 then `, {bad} FAILED` else ""}`)
		process.exit(if bad == 0 then 0 else 1)
	end
end

return Harness
