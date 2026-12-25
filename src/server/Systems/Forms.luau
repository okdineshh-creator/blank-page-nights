--!strict
-- Which body a devil wears: the Kid in peace, the Adult from the first blow until the run is over, also in the pauses at a
-- wall. The phones only read it (attribute Form on the Player) and play the change by themselves, so no phone can ask for it.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Link = require(script.Parent.Link)
local People = require(script.Parent.People)
local Runs = require(script.Parent.Runs)

type Person = People.Person

local EVERY = 0.2 -- seconds between two looks
local CHANGE = 2.4 -- the beast's first blow waits until the Adult stands

local Forms = {}

-- A beast with a model in Looks/Kids has two bodies.
function Forms.has(id: string?): boolean
	local looks = Shared:FindFirstChild("Looks")
	local kids = looks and looks:FindFirstChild("Kids")
	return kids ~= nil and id ~= nil and id ~= "" and kids:FindFirstChild(id) ~= nil
end

local function fighting(person: Person, was: any): string
	local run = person.run :: Runs.Run?
	if not run then
		return "kid"
	elseif run.phase == "fight" then
		return "adult"
	elseif run.phase == "gate" and run.open then -- the barrier has burst, enemies wait behind it
		return "adult"
	end
	return if was == "adult" then "adult" else "kid"
end

function Forms.look(person: Person)
	local player = person.player
	local was = player:GetAttribute("Form")
	local form: string? = nil
	if Forms.has(person.profile.beast) or Forms.has(person.stats.second) then
		form = fighting(person, was)
	end
	if form ~= was then
		player:SetAttribute("Form", form)
		if form == "adult" then
			Runs.holdBeast(person, CHANGE)
		end
	end
	if form == "kid" and person.run then -- a Kid never strikes: the first blow is the book's
		Runs.holdBeast(person, EVERY * 3)
	end
end

function Forms.start()
	-- the aura walk is only a look, so the server passes it on and nothing more (Controllers/Stroll)
	Link.on("Stroll", function(player: Player, on: boolean)
		player:SetAttribute("Stroll", if on then true else nil)
	end)
	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		if since >= EVERY then
			since = 0
			for _, person in People.all() do
				Forms.look(person)
			end
		end
	end)
end

return Forms
