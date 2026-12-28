--!strict
-- Starts the server: every system, every message a phone may send, and the clock that drives the fights.
-- Loot, Forge, Yard and Chapters are found by name, so they can be taken out without touching this file.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Net = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Net)

local Systems = script.Systems
local Access = require(Systems.Access)
local Boards = require(Systems.Boards)
local Books = require(Systems.Books)
local Cheats = require(Systems.Cheats)
local Codes = require(Systems.Codes)
local Flags = require(Systems.Flags)
local Friends = require(Systems.Friends)
local Library = require(Systems.Library)
local Link = require(Systems.Link)
local Offline = require(Systems.Offline)
local Outfit = require(Systems.Outfit)
local People = require(Systems.People)
local Profiles = require(Systems.Profiles)
local Rebirth = require(Systems.Rebirth)
local Runs = require(Systems.Runs)
local SelfTest = require(Systems.SelfTest)
local Shop = require(Systems.Shop)
local Skills = require(Systems.Skills)
local Stay = require(Systems.Stay)
local Steps = require(Systems.Steps)
local View = require(Systems.View)
local World = require(Systems.World)

local WHY = {
	busy = "Your book is still being saved on another server. Join again in a minute.",
	down = "Roblox could not load your progress. It is safe. Join again in a moment.",
	old = "The game has just been updated. Join again to play the new version.",
}

-- ───────────────────────── requests ─────────────────────────

-- fn(person, ...) for players whose save is loaded
local function on(name: string, fn: (People.Person, ...any) -> ())
	Link.on(name, function(player, ...)
		local person = People.get(player)
		if person then
			fn(person, ...)
		end
	end)
end

-- a phone can ask before its save has arrived, so the question is remembered
local asked: { [Player]: boolean } = {}
local function open(person: People.Person)
	person.ready = true
	View.whole(person)
	Boards.show(person.player)
	if Stay.came(person.player) then
		Runs.setAuto(person, true)
	end
end
Link.on("Ready", function(player)
	local person = People.get(player)
	if person then
		open(person)
	else
		asked[player] = true
	end
end)
on("ChooseElement", Books.choose)
on("Opening", Runs.opening)
on("ChooseClan", Rebirth.clan)
on("EnterLevel", function(person, n)
	Runs.enter(person, n)
end)
on("Leave", Runs.leave)
on("Cast", Runs.cast)
on("Dodge", Runs.dodge)
on("SetAuto", Runs.setAuto)
on("Stay", Stay.go)
on("EquipBook", Books.equip)
on("EquipBeast", Library.equipBeast)
on("EquipAlly", Library.equipAlly)
on("UpgradeBook", Books.upgrade)
on("Skill", Skills.raise)
on("RollBook", Books.roll)
on("OpenVessel", Library.open)
on("Rebirth", Rebirth.go)
on("ClaimOffline", function(person)
	People.changed(person, Offline.claim(person))
end)
on("RedeemCode", Codes.redeem)
on("Buy", Shop.buy)
on("SetSetting", function(person, name, value)
	local allowed = (Net.Settings :: any)[name]
	if allowed and table.find(allowed, value) then
		person.profile.settings[name] = value
		Runs.switches(person)
		Outfit.show(person)
		View.push(person)
	end
end)
on("Cheat", Cheats.run) -- answers only the owner of the game, see Systems/Access

-- ───────────────────────── people ─────────────────────────

People.onChange(function(person)
	Outfit.show(person)
	Steps.look(person)
	View.push(person)
end)

Runs.onWin(function(person, _area, info)
	if info.kind == "captain" or info.kind == "wild" then
		Profiles.soon(person.player)
	end
end)

-- offline pay nobody collected goes into the save by itself
Profiles.beforeSave(function(player)
	local person = People.get(player)
	if person and person.offline then
		People.changed(person, Offline.claim(person))
	end
end)

local function join(player: Player)
	player:SetAttribute("TestTools", Access.owner(player))
	local profile, why = Profiles.load(player)
	if not profile then
		if why ~= "left" then
			player:Kick((WHY :: any)[why or "down"] or WHY.down)
		end
		return
	end
	if player.Parent ~= Players then
		Profiles.release(player)
		return
	end
	local person = People.add(player, profile)
	Offline.look(person, os.time())
	Outfit.start(person)
	People.joined(person)
	People.changed(person, true)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart", 10)
		Runs.back(person)
	end)
	if player.Character then
		Runs.back(person)
	end
	if asked[player] then
		open(person)
	end
	task.spawn(Shop.join, person)
	Friends.join(player)
end

local function leave(player: Player)
	asked[player] = nil
	local person = People.get(player)
	if person then
		Runs.quit(person)
		Boards.write(person)
	end
	Friends.leave(player)
	Shop.leave(player)
	Profiles.release(player)
	if person then
		View.forget(person)
	end
	People.remove(player)
end

-- ───────────────────────── start ─────────────────────────

Link.start()
Flags.start()
Profiles.start()
World.start()
Runs.start()
Boards.start()
Shop.start()
for _, name in { "Loot", "Forge", "Tiers", "Yard", "Chapters", "Bond", "Forms", "Daily", "Gifts", "Donations" } do
	local more = Systems:FindFirstChild(name)
	if more then
		(require :: any)(more).start()
	end
end
if RunService:IsStudio() and Flags.on("selfTest") then
	SelfTest.start()
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _, player in Players:GetPlayers() do
	task.spawn(join, player)
end

local STEP = 1 / 20
local owed, tick, slow = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	owed = math.min(owed + dt, STEP * 4) -- after a hiccup skip ahead instead of rushing
	while owed >= STEP do
		owed -= STEP
		local now = Workspace:GetServerTimeNow() - owed
		Runs.step(now, STEP)
		tick += 1
		if tick % 2 == 0 then
			Runs.snap(now)
			View.flush()
		end
	end
	slow += dt
	if slow > 0.4 then
		slow = 0
		Runs.wander(Workspace:GetServerTimeNow())
	end
end)
