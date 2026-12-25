--!nocheck
-- Fingers at the real forge, on every kind of screen: they carry emblems from the ledge to a bowl, out of a bowl, over a full
-- one, past the edge, two at a time, and let go at the worst moments. Places are counted like Roblox does it: fingers from
-- below its top bar and beside the notch. After every step the emblems are counted again: none may be lost or doubled.
--   tools/bin/rojo build -o dist/game.rbxl && tools/bin/lune run tools/ui/finger -- phone      phone small tablet desktop
--   a second word runs one part of it, so that parts can run side by side: hands or fire
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local V2, V3 = roblox.Vector2, roblox.Vector3

local args = process.args
if args[1] == "--" then
	args = { args[2], args[3] }
end
local size, part = args[1] or "phone", args[2] or "all"
local real = require("./real")(size)
local check, done = real.Harness.checks(`finger {size} {part}`)
local sim = real.Harness.server()
local Sim = real.Sim
local player = sim:join("Tester", 101)
sim:run(0.5)
local get = real.Harness.client(sim, player)
local State, Actions = get("State"), get("Actions")
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local UI, Library = sim:need(CLIENT .. "UI"), sim:need(CLIENT .. "Library")
local Forge, Fit = sim:need(CLIENT .. "UI/Screens/Forge"), sim:need(CLIENT .. "UI/Parts/Fit")
local Mix = sim:need("ReplicatedStorage/Shared/Rules/Mix")
local service = sim.game:GetService("UserInputService")
local touch = service.TouchEnabled
local gui = player.PlayerGui

-- ───────────── the forge as it is right now ─────────────

local function button(name)
	for _, place in { gui:FindFirstChild("Forge") or gui, gui } do
		for _, item in place:GetDescendants() do
			if item.Name == name and item:IsA("GuiButton") then
				return item
			end
		end
	end
	return nil
end
local function bowls()
	local out = {}
	local mix = Forge.now()
	for i = 1, 5 do
		out[i] = mix[i] or "-"
	end
	return table.concat(out, " ")
end
local function many()
	local n = 0
	for _ in Forge.now() do
		n += 1
	end
	return n
end
-- how many emblems of a kind the ledge still offers, as it is written there
local function left(name)
	local b = button(name)
	return if b then tonumber(b.Count.Text) or 0 else 0
end

-- ───────────── fingers ─────────────

local Finger = {}
Finger.__index = Finger
-- where a button is for a finger, in Roblox's own counting
local function middle(what)
	Sim.place(gui)
	if typeof(what) == "Vector2" then
		return what
	end
	local b = if type(what) == "string" then assert(button(what), "no button " .. what) else what
	return b.AbsolutePosition + b.AbsoluteSize / 2
end
local function down(on)
	local b = assert(button(on), "no button " .. on)
	local at = middle(b)
	local kind = if touch then roblox.Enum.UserInputType.Touch else roblox.Enum.UserInputType.MouseButton1
	local self = setmetatable({ button = b, at = at, input = { UserInputType = kind, Position = V3.new(at.X, at.Y, 0), KeyCode = {} } }, Finger)
	-- a mouse tells about its way with another object than about its button
	self.way = if touch then self.input else { UserInputType = roblox.Enum.UserInputType.MouseMovement, Position = self.input.Position }
	Sim.signalOf(b, "InputBegan"):Fire(self.input)
	sim:run(1 / 30)
	return self
end
function Finger:move(to, steps, told)
	local from, goal = self.at, middle(to)
	for i = 1, steps or 8 do
		self.at = from:Lerp(goal, i / (steps or 8))
		self.way.Position = V3.new(self.at.X, self.at.Y, 0)
		self.input.Position = self.way.Position
		if told ~= false then
			Sim.signalOf(service, "InputChanged"):Fire(self.way)
		end
		sim:run(1 / 30)
	end
	return self
end
function Finger:up(wait)
	Sim.signalOf(service, "InputEnded"):Fire(self.input)
	-- a button reports a press if the finger is still on it
	local b = self.button
	if b.Parent then
		Sim.place(gui)
		local half = b.AbsoluteSize / 2
		local far = self.at - (b.AbsolutePosition + half)
		if math.abs(far.X) <= half.X and math.abs(far.Y) <= half.Y then
			Sim.signalOf(b, "Activated"):Fire()
		end
	end
	sim:run(wait or 0.6)
	return self
end


-- ───────────── counting ─────────────

local profile = sim:need("ServerScriptService/Server/Systems/People").get(player).profile
-- the bowls hold exactly this, nothing hangs in the air, and nothing is used that the player does not have
local function lies(what, wanted)
	check(what, bowls() == wanted, bowls())
	check(`{what}: nothing hangs in the air`, gui.Forge:FindFirstChild("Tag", true) == nil)
	for id, pieces in Mix.needs(State.view, (Forge.now())) do
		check(`{what}: no {id} is doubled`, pieces <= (profile.loot[id] or 0), pieces)
	end
end
local function own(list)
	profile.loot = list
	Actions.cheat("ink", "1")
	sim:run(0.6)
end
local function press(name, wait)
	Sim.signalOf(assert(button(name), "no button " .. name), "Activated"):Fire()
	sim:run(wait or 0.6)
end
-- a place where nothing is, high up on the screen
local function nowhere()
	Sim.place(gui)
	local forge = gui.Forge
	return forge.AbsolutePosition + V2.new(forge.AbsoluteSize.X * 0.36, forge.AbsoluteSize.Y * 0.08)
end

-- ───────────── the very first beast, dragged ─────────────

Actions.chooseElement("fire")
sim:run(1)
profile.loot = { scrap = 4 }
Actions.chooseClan("lanternMoths")
sim:run(1)
Library.stop()
sim:run(0.5)
UI.open("forge")
sim:run(1.5)
for i, to in { 2, 1, 4, 3 } do
	down("Paper Scrap"):move("Socket" .. to):up(0.8)
	check(`the first forge: emblem {i} lies in bowl {to}`, many() == i and (Forge.now())[to] == "scrap", bowls())
end
check("and then the gold button is there", button("Gold") ~= nil)
UI.close()
sim:run(0.8)

-- ───────────── one finger ─────────────

profile.forges, profile.settings.tutorial = 1, "done"
own({ scrap = 9, gem = 4, feather = 12, ["gem.2"] = 8, ["bone.2"] = 20 })
UI.open("forge")
sim:run(1.5)
if button("LevelDown") and select(3, Forge.now()) ~= 1 then
	press("LevelDown")
end
for i = 1, 5 do -- what was left from the first forge goes back
	if (Forge.now())[i] then
		press("Socket" .. i)
	end
end
lies("the forge is empty", "- - - - -")
local a

if part ~= "fire" then
	down("Dawn Gem"):move("Socket1"):up()
	lies("from the ledge into a bowl", "gem - - - -")
	down("Bright Feather"):move(nowhere()):up()
	lies("let go where nothing is", "gem - - - -")
	check("it lies on the ledge again", left("Bright Feather") == 3, left("Bright Feather"))
	down("Bright Feather"):move("Socket3"):up()
	lies("into the middle", "gem - feather - -")
	check("one less on the ledge", left("Bright Feather") == 2, left("Bright Feather"))
	down("Socket3"):move("Socket5"):up()
	lies("from bowl to bowl", "gem - - - feather")
	down("Bright Feather"):move("Socket1"):up()
	lies("onto a full bowl", "feather - - - feather")
	check("the gem is back on the ledge", left("Dawn Gem") == 1, left("Dawn Gem"))
	down("Dawn Gem"):move("Socket2"):up()
	down("Socket2"):move("Socket1"):up()
	lies("two change places", "gem feather - - feather")
	down("Socket5"):move(nowhere()):up()
	lies("out of a bowl", "gem feather - - -")
	Sim.place(gui)
	local first, last = middle("Socket1"), middle("Socket5")
	down("Bright Feather"):move(V2.new((first.X + last.X) / 2, math.min(first.Y, last.Y))):up()
	lies("over the mould, into the next empty bowl", "gem feather feather - -")
	down("Paper Scrap"):move("Socket4", 1, false):up()
	lies("a finger so quick that it never moved", "gem feather feather scrap -")
	down("Paper Scrap"):move(middle("Paper Scrap") + V2.new(3, 2) * Fit.unit, 2):up()
	lies("a finger that trembles is a tap", "gem feather feather scrap scrap")
	down("Socket5"):up()
	lies("a tap takes it out", "gem feather feather scrap -")

	-- ───────────── the numbers while it is in the air ─────────────

	down("Socket1"):move(nowhere()):up()
	a = down("Dawn Gem"):move(nowhere())
	check("the only gem is under the finger, none is left on the ledge", left("Dawn Gem") == 0, left("Dawn Gem"))
	press("Dawn Gem") -- as another finger or a key would
	check("nobody else can take it as well", many() == 3, bowls())
	a:move("Socket1"):up()
	lies("and it still finds its bowl", "gem feather feather scrap -")

	-- ───────────── two fingers ─────────────

	if touch then
		a = down("Bright Feather"):move(nowhere())
		local b = down("Paper Scrap"):move(middle("Paper Scrap") + V2.new(14, 0) * Fit.unit)
		b:move("Socket5"):up()
		check("a second finger cannot carry", (Forge.now())[5] == nil, bowls())
		b = down("Paper Scrap"):up()
		check("but it can tap", (Forge.now())[5] == "scrap", bowls())
		a:move("Socket5"):up()
		lies("the first one still carries", "gem feather feather scrap feather")
		a = down("Bright Feather")
		check("the ledge is out of feathers", left("Bright Feather") == 0, left("Bright Feather"))
		a:move("Socket4"):up()
		lies("and gives none away", "gem feather feather scrap feather")
	end
end

-- ───────────── bad moments ─────────────

if part == "fire" then
	down("Dawn Gem"):move("Socket2"):up()
end
a = down("Socket2"):move(nowhere())
press("LevelUp")
check("another level opens while a finger carries", select(3, Forge.now()) == 2, select(3, Forge.now()))
lies("the bowls are empty", "- - - - -")
a:move("Socket2"):up()
lies("and the old emblem does not come along", "- - - - -")

for i = 1, 5 do
	press("Old Bone", 0.4)
end
lies("five of the new level", "bone.2 bone.2 bone.2 bone.2 bone.2")
if part ~= "fire" then
	a = down("Dawn Gem"):move(nowhere())
	press("Details")
	a:move(nowhere() + V2.new(10, 10)):up()
	UI.close()
	sim:run(0.6)
	lies("a page opened in between", "bone.2 bone.2 bone.2 bone.2 bone.2")

	a = down("Socket3"):move(nowhere())
	UI.close()
	sim:run(0.3)
	a:move(V2.new(100, 100)):up()
	check("the forge was closed in between", button("Socket1") == nil and gui.Hud.Enabled)
	UI.open("forge")
	sim:run(1.5)
	check("and it opens again", button("Socket1") ~= nil)
	for i = 1, 5 do
		if not (Forge.now())[i] then
			press("Old Bone")
		end
	end
	lies("full again", "bone.2 bone.2 bone.2 bone.2 bone.2")
end

if touch and part ~= "hands" then
	-- one finger still carries while another one lights the fire
	a = down("Dawn Gem"):move(nowhere())
	local before = State.view.forges
	local gold = down("Gold")
	sim:run(1.4)
	check("the fire is lit", State.view.forges == before + 1, State.view.forges)
	check("the emblem in the air went back", gui.Forge:FindFirstChild("Tag", true) == nil)
	a:move("Socket1"):up()
	gold:up()
	local seconds = 0
	while Library.busy() and seconds < 60 do
		sim:run(0.5)
		seconds += 0.5
		local catch = button("Tap")
		if catch then
			Sim.signalOf(catch, "InputBegan"):Fire(a.input)
			Sim.signalOf(catch, "Activated"):Fire()
		end
		local on = button("close")
		if on and on.Visible then
			Sim.signalOf(on, "Activated"):Fire()
		end
	end
	check("the show ends", seconds < 60, seconds)
	sim:run(1)
	check("the ledge has what it had", profile.loot["gem.2"] == 8, profile.loot["gem.2"])
	lies("and the bowls are empty, their emblems were used", "- - - - -")
end

for i, text in sim.errors do
	if i <= 6 then
		print("  " .. tostring(text))
	end
end
check("no errors", #sim.errors == 0, #sim.errors)
done()
