--!nocheck
-- Starts the built game on the test machine and adds the few Roblox parts the machine itself does not have.
--   local sim = Harness.server()        a server that has just started
local Sim = require("../tools/lune/sim")
local roblox = require("@lune/roblox")
local V2, V3 = roblox.Vector2, roblox.Vector3

local Harness = {}

-- Roblox's shop, as far as the game needs it. owned["101 555"] = that player has that pass, prompts = windows opened,
-- restricted = their country forbids paid random items, receipt = what the game set as ProcessReceipt
Harness.market = { owned = {}, prompts = {}, restricted = false, receipt = nil, asked = 0 }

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
		return { PriceInRobux = number, Name = "Item" }
	end)
	roblox.implementMethod("PolicyService", "GetPolicyInfoForPlayerAsync", function()
		return { ArePaidRandomItemsRestricted = market.restricted }
	end)
	roblox.implementMethod("AnalyticsService", "LogOnboardingFunnelStepEvent", function() end)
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

-- options: stores (shared between servers), jobId, studio, quiet
function Harness.new(options)
	options = options or {}
	local sim = Sim.new("dist/game.rbxl", options)
	install()
	sim.game.JobId = options.jobId or "server-1"
	sim.env.Instance = { new = sized }
	sim.camera.ViewportSize = V2.new(812, 375)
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
function Harness.client(sim, player)
	local players = sim.game:GetService("Players")
	sim.keep = { players } -- the machine forgets values of things nobody holds
	sim.localPlayer, players.LocalPlayer = player, player
	sim:start("StarterPlayer/StarterPlayerScripts/Client")
	sim:run(0.5)
	return function(name)
		return sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/" .. name)
	end
end

return Harness
