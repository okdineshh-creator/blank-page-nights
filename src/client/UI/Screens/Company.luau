--!strict
-- Playing together: the faces of friends in this server at the left edge, and one empty place that opens Roblox's own
-- invite window. Shown in the town, and for a moment after a captain has fallen. What it promises is for playing
-- together, never for the invite itself.
local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTER = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local SIZE, GAP = 46, 7 -- of one place, in units
local WAIT, STAY = 5, 10 -- seconds after a captain until it comes, and how long it stays

local Company = {}
local allowed: boolean? = nil -- may this player send invites? Roblox knows, asked once
local greeted: { [number]: boolean } = {} -- friends who have been announced on this visit

local function mayInvite(): boolean
	if allowed == nil then
		local ok, can = pcall(function()
			return SocialService:CanSendGameInviteAsync(Players.LocalPlayer)
		end)
		allowed = ok and can == true
	end
	return allowed == true
end

local function invite()
	pcall(function()
		SocialService:PromptGameInvite(Players.LocalPlayer)
	end)
end

local function disc(parent: Instance, size: number, color: Color3, alpha: number): Frame
	local d = Make.box(parent, at(0, size, 0, size), CENTER, { AnchorPoint = MIDDLE, BackgroundColor3 = color, BackgroundTransparency = 1 - alpha })
	Make.round(d)
	return d
end

-- one place: a friend's face in a gold ring, or somebody who could come, with a plus
local function place(parent: Instance, y: number, id: number?): TextButton
	local b = Button.bare(parent, at(0, SIZE, 0, SIZE), at(0, 0, 0, y), function()
		if not id then
			invite()
		end
	end, nil, if id then "" else "ui.tap")
	b.Name = if id then "Friend" else "Invite"
	if id then
		disc(b, SIZE, C.ink, 1)
		disc(b, SIZE - 4, C.gold, 1)
		local face = disc(b, SIZE - 9, C.night, 1)
		Make.round(Make.new("ImageLabel", face, { Size = UDim2.fromScale(1, 1), Image = `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150` }))
	else
		disc(b, SIZE, C.ink, 0.72)
		local rim = Make.new("UIStroke", disc(b, SIZE - 7, C.ink, 0), { Color = C.parchment, Thickness = Fit.px(1.6), Transparency = 0.45 })
		Motion.sway(rim, 1.4, { Transparency = 0.8 })
		disc(b, 12, C.parchment, 1).Position = at(0.5, 0, 0.5, -6)
		local shoulders = disc(b, 22, C.parchment, 1)
		shoulders.Size, shoulders.Position = at(0, 22, 0, 12), at(0.5, 0, 0.5, 8)
		local corner = at(1, -5, 1, -5)
		disc(b, 18, C.ink, 1).Position = corner
		disc(b, 14.5, C.gold, 1).Position = corner
		local plus = Icon.draw(b, "plus", 8.5, C.ink, C.gold)
		plus.AnchorPoint, plus.Position = MIDDLE, corner
	end
	return b
end

function Company.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Company", Theme.Layer.hud))
	local State, Run = Link.State, Link.Run
	local most = Config.Friends.max
	local tall = most * (SIZE + GAP) + 30
	local rest = at(0, 13, 0.5, -20)
	local away = at(0, -SIZE - 30, 0.5, -20)
	local box = Make.box(gui, at(0, SIZE, 0, tall), away, { AnchorPoint = Vector2.new(0, 0.5), Visible = false, Name = "Friends" })

	local function town(): boolean
		return not (Run ~= nil and Run.area ~= nil)
	end
	local function friends(): { number }
		local view = State and State.view
		return if view and view.company then view.company else {}
	end

	local function draw(new: number?)
		box:ClearAllChildren()
		local ids = friends()
		local n = math.min(#ids, most)
		local places = if n < most and mayInvite() then n + 1 else n
		local top = (tall - places * (SIZE + GAP) - 28) / 2 -- in the middle of the edge, however many there are
		for i = 1, places do
			local id = if i <= n then ids[i] else nil
			local b = place(box, top + (i - 1) * (SIZE + GAP), id)
			if id and id == new then
				Motion.pop(b, 0.2)
				Burst.ring(b, CENTER, C.goldPale, SIZE, SIZE * 2.4, 0.6)
			end
		end
		if n > 0 then -- what they bring right now
			local bonus = Page.loud(box, "number", 28, `+{math.floor(n * Config.Friends.each * 100 + 0.5)}%`, C.goldPale, {
				Size = at(0, 90, 0, 30), Position = at(0.5, 0, 0, top + places * (SIZE + GAP) + 13), AnchorPoint = MIDDLE, TextXAlignment = Enum.TextXAlignment.Center, Name = "Bonus",
			})
			if new then
				Motion.pop(bonus, 0.35)
			end
		end
	end

	local shown, turn = false, 0
	local function slide(on: boolean)
		if on ~= shown then
			shown = on
			box.Visible = true
			Motion.to(box, if on then "big" else "leave", { Position = if on then rest else away })
		end
	end
	local function update()
		local view = State and State.view
		turn += 1
		slide(town() and view ~= nil and view.waves > 0 and view.settings.tutorial ~= "new" and (mayInvite() or #friends() > 0))
	end

	-- a friend comes in: their face pops up, and one line says what that means
	local function came()
		local new: number? = nil
		for _, id in friends() do
			if not greeted[id] then
				greeted[id], new = true, id
			end
		end
		draw(new)
		update()
		local friend = if new then Players:GetPlayerByUserId(new) else nil
		if friend then
			api.toast(`{friend.DisplayName} is here: more ink, power and loot`, "good")
		end
	end

	if State then
		clean:add(State.on("company", came))
		clean:add(State.on("waves", update))
		clean:add(State.on("settings", update))
	end
	if Run then
		clean:add(Run.on("enter", update))
		clean:add(Run.on("leave", update))
		clean:add(Run.on("captain", function()
			turn += 1
			local mine = turn
			task.wait(WAIT)
			if turn == mine and gui.Parent and #friends() < most and mayInvite() then
				slide(true)
				task.wait(STAY)
				if turn == mine and gui.Parent then
					slide(town())
				end
			end
		end))
	end
	task.spawn(came) -- asks Roblox whether invites are allowed, which can take a moment
	return gui
end

return Company
