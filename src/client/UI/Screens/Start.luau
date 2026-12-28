--!strict
-- The first minute: pick a kind of magic, watch the free book arrive (the Library shows that), then choose a clan.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Config = require(Shared:WaitForChild("Config"))
local Developer = require(Shared:WaitForChild("Developer"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Show = require(Parts.Show)
local Choice = require(script.Parent.Choice)

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)

local Start = {}

local FEELS = { fire = "Hits all around you", water = "Pushes and pulls", air = "Blows them back", earth = "Stuns and crushes" }

-- the four spells as small round signs
local function spells(box: Frame, element: any)
	Make.list(box, true, 9, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local set: any = Content.spells[element.id]
	for _, slot in { "basic", "skill1", "skill2", "burst" } do
		local well = Make.box(box, at(0, 38, 0, 38), nil, { BackgroundColor3 = C.ink, Name = slot })
		Make.round(well)
		Make.stroke(well, C.gold, 1.6)
		local sign = Icon.draw(well, Icon.ofAttack(set[slot]), 25, element.light, C.ink, C.white)
		sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	end
end

local function starterOf(element: string): string
	for _, book in Content.books do
		if book.element == element and book.starter and book.rarity == "common" then
			return book.id
		end
	end
	return ""
end

local function magics(): { Choice.Item }
	local items = {}
	for _, id in Config.Starter.elements do
		local e = Content.element[id]
		table.insert(items, {
			id = id, name = e.name, preview = Content.book[starterOf(id)].name, line = (FEELS :: any)[id] or "", take = `Choose {e.name}`, color = e.deep, ray = e.main, light = e.light,
			art = function(box: Frame, size: number)
				local sign = Icon.draw(box, Icon.ofElement(id), size * 1.08, e.main, e.deep, e.light)
				sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
				Show.model(box, "Grimoires", starterOf(id), UDim2.fromScale(0.94, 0.94), UDim2.fromScale(0.03, 0.05))
			end,
			more = function(box: Frame)
				spells(box, e)
			end,
		})
	end
	return items
end

local function clans(): { Choice.Item }
	local items = {}
	for _, clan in Content.clans do
		table.insert(items, {
			id = clan.id, name = clan.name, preview = "Clan bonuses", line = clan.line, take = "Join", color = clan.cloak, ray = clan.trim:Lerp(clan.cloak, 0.45), light = clan.trim,
			art = function(box: Frame, size: number)
				local sign = Icon.draw(box, clan.emblem, size, clan.trim, clan.cloak, C.pageWhite)
				sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
			end,
			more = function(box: Frame)
				Make.list(box, false, 0, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
				for _, perk in clan.perks do
					local label = Make.word(box, "number", if #clan.perks > 1 then 18 else 23, perk.text, C.white)
					Make.outline(label, C.ink, 1.7)
				end
			end,
		})
	end
	return items
end

-- hide(true) takes the health bars and buttons away while a choice is open
function Start.build(clean: any, hide: (boolean) -> (), wait: number?)
	local State, Actions = Link.State, Link.Actions
	if not State then
		return
	end
	local shown: string? = nil
	local close: (() -> ())? = nil
	local bookAt = 0
	local function away()
		if close then
			close()
		end
		close, shown = nil, nil
		hide(false)
	end
	clean:add(function()
		if close then
			away()
		end
	end)
	local function open(what: string, title: string, items: { Choice.Item }, send: string, after: number?)
		away()
		shown = what
		hide(true)
		close = Choice.open(title, items, function(id)
			Link.call(Actions, send, id)
			-- nothing came back: let them choose again
			task.delay(6, function()
				if shown == what then
					away()
				end
			end)
		end, after)
	end
	-- looks a few times a second, because the next step may wait for the Library to finish its show
	local alive = true
	clean:add(function()
		alive = false
	end)
	task.spawn(function()
		while alive do
			local view = State.view
			if view then
				local needBook, needClan = view.book == "", view.book ~= "" and view.clan == "" and not view.opening
				if needBook then
					bookAt = os.clock()
					if not shown then
						open("book", "Choose your grimoire", magics(), "chooseElement", wait)
					end
				elseif shown == "book" then
					task.wait(0.5)
					away()
				elseif needClan and not shown and not Link.showing() and os.clock() - bookAt > 1.2 then
					open("clan", "Choose your clan", clans(), "chooseClan")
				elseif shown == "clan" and not needClan then
					task.wait(0.7)
					away()
				elseif not needBook and view.clan ~= "" and not Developer.is(Players.LocalPlayer) then
					return -- the TEST tab can start everything over
				end
			end
			task.wait(0.2)
		end
	end)
end

return Start
