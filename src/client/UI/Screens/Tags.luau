--!strict
-- What floats above every player: the clan's sign, the name, the rank and the power, with a gold VIP mark for those who
-- have it. Your own shows in the lobby only, so nothing hides the enemies in front of you, and not while the sign of a
-- barrier hangs right there.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Guide = require(script.Parent.Guide)
local Walls = require(script.Parent.Walls)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local WIDE, HIGH = 340, 62
local TITLE = 30 -- a title from the owner of the game stands above all that
local NEAR, FAR = 26, 95 -- studs: up to NEAR a tag has its full size, beyond FAR there is none
local LEAST = 0.45 -- the smallest it gets
local ABOVE = Vector3.new(0, 1.7, 0) -- how high it floats over the head
local SEEN = { "Clan", "Rank", "Power", "Vip", "Title", "TitleColor" } -- the attributes it shows

local Tags = {}

export type Look = { name: string, rank: string, power: number, clan: string, vip: boolean, title: string?, tint: Color3? }

-- words with a dark edge, because they stand in front of the world
local function loud(parent: Instance, kind: string, size: number, words: string, color: Color3, order: number)
	local label = Make.word(parent, kind, size, words, color, { LayoutOrder = order })
	Make.outline(label, C.ink, math.clamp(size * 0.09, 1.4, 2.6))
end

-- draws the tag itself, standing on the middle of its lower edge
function Tags.draw(parent: Instance, look: Look): Frame
	local box = Make.box(parent, at(0, WIDE, 0, HIGH + TITLE), UDim2.fromScale(0.5, 1), { AnchorPoint = Vector2.new(0.5, 1), Name = "Tag" })
	if look.title and look.title ~= "" then
		local tint = look.tint or C.gold
		local size = math.min(25, WIDE / math.max(1, utf8.len(look.title) or #look.title) / 0.52)
		local line = Make.text(box, "title", size, look.title, tint, { Size = at(1, 0, 0, TITLE), TextXAlignment = Enum.TextXAlignment.Center, Name = "Title" })
		Make.outline(line, if Make.over(tint) == C.ink then C.ink else C.pageWhite, 2.4)
	end
	local all = Make.box(box, at(0, 0, 0, HIGH), UDim2.fromScale(0.5, 1), { AnchorPoint = Vector2.new(0.5, 1), AutomaticSize = Enum.AutomaticSize.X, Name = "All" })
	Make.list(all, true, 5)
	-- the clan as a stone in its colours
	local clan = Content.clan[look.clan]
	if clan then
		local seal = Make.box(all, at(0, 46, 0, 46), nil, { LayoutOrder = 1, Name = "Clan" })
		Plate.gem(seal, UDim2.fromScale(0.5, 0.5), 46, C.ink)
		Plate.gem(seal, UDim2.fromScale(0.5, 0.5), 40, if look.vip then C.gold else clan.trim, { ZIndex = 2 })
		Plate.gem(seal, UDim2.fromScale(0.5, 0.5), 35, clan.cloak, { ZIndex = 3 })
		local sign = Icon.draw(seal, clan.emblem, 23, clan.trim, clan.cloak, C.pageWhite)
		sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, UDim2.fromScale(0.5, 0.5), 4
	end
	local words = Make.box(all, UDim2.new(0, 0, 1, 0), nil, { LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Name = "Words" })
	Make.list(words, false, 1, { VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Left })
	local top = Make.box(words, at(0, 0, 0, 27), nil, { LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Name = "Name" })
	Make.list(top, true, 7)
	loud(top, "number", 24, look.name, if look.vip then C.goldPale else C.white, 1)
	if look.vip then
		local mark = Make.box(top, at(0, 38, 0, 20), nil, { LayoutOrder = 2, BackgroundColor3 = C.gold, Name = "Vip" })
		Make.corner(mark, 3)
		Make.stroke(mark, C.ink, 2)
		Make.text(mark, "number", 16, "VIP", C.ink, { TextXAlignment = Enum.TextXAlignment.Center })
	end
	local low = Make.box(words, at(0, 0, 0, 24), nil, { LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Name = "Power" })
	Make.list(low, true, 5)
	loud(low, "title", 21, look.rank, C.parchment, 1)
	Icon.draw(low, "power", 22, C.gold, C.ink).LayoutOrder = 2
	loud(low, "number", 21, Fmt.number(look.power), C.goldPale, 3)
	return box
end

type Tag = { gui: BillboardGui, scale: UIScale?, box: Frame?, links: { RBXScriptConnection } }

local function lookOf(player: Player): Look
	local function get(name: string): any
		return player:GetAttribute(name)
	end
	return { name = player.DisplayName, rank = tostring(get("Rank") or ""), power = tonumber(get("Power")) or 0, clan = tostring(get("Clan") or ""), vip = get("Vip") == true, title = get("Title"), tint = get("TitleColor") }
end

function Tags.build(clean: any, _: any): ScreenGui
	-- the tags hang in the world. This empty layer is only there to be switched off with all the others
	local gui = clean:add(Fit.layer("Tags", Theme.Layer.hud - 2, true))
	local me = Players.LocalPlayer
	local tags: { [Player]: Tag } = {}

	local function forget(player: Player)
		local tag = tags[player]
		if tag then
			tags[player] = nil
			for _, link in tag.links do
				link:Disconnect()
			end
			tag.gui:Destroy()
		end
	end
	local function write(player: Player, tag: Tag)
		if tag.box then
			tag.box:Destroy()
		end
		tag.box = Tags.draw(tag.gui, lookOf(player))
		tag.scale = Make.new("UIScale", tag.box)
	end
	-- Roblox's own name and health bar make room
	local function dress(player: Player, tag: Tag, body: Instance)
		local human = body:WaitForChild("Humanoid", 10)
		local head = body:WaitForChild("Head", 10)
		if human and human:IsA("Humanoid") then
			human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			human.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		end
		if tags[player] == tag and head and head:IsA("BasePart") then
			tag.gui.Adornee = head
		end
	end
	local function meet(player: Player)
		if tags[player] then
			return
		end
		local billboard = Make.new("BillboardGui", me:WaitForChild("PlayerGui"), {
			Name = "PlayerTag", AlwaysOnTop = false, LightInfluence = 0, ResetOnSpawn = false, Enabled = false, MaxDistance = FAR,
			Size = UDim2.fromOffset(px(WIDE), px(HIGH + TITLE)), StudsOffsetWorldSpace = ABOVE, SizeOffset = Vector2.new(0, 0.5), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		local tag: Tag = { gui = billboard, links = {} }
		tags[player] = tag
		write(player, tag)
		local waiting = false
		for _, name in SEEN do
			table.insert(tag.links, player:GetAttributeChangedSignal(name):Connect(function()
				if not waiting then
					waiting = true
					task.delay(0.3, function()
						waiting = false
						if tags[player] == tag then
							write(player, tag)
						end
					end)
				end
			end))
		end
		table.insert(tag.links, player.CharacterAdded:Connect(function(body)
			dress(player, tag, body)
		end))
		if player.Character then
			task.spawn(dress, player, tag, player.Character)
		end
	end

	clean:add(Players.PlayerAdded:Connect(meet))
	clean:add(Players.PlayerRemoving:Connect(forget))
	for _, player in Players:GetPlayers() do
		meet(player)
	end
	clean:add(function()
		for player in table.clone(tags) do
			forget(player)
		end
	end)

	-- a few times a second: who shows one, and how big
	local wait = 0
	Motion.each(gui, function(dt)
		wait -= dt
		if wait > 0 then
			return
		end
		wait = 0.1
		local camera = Workspace.CurrentCamera :: Camera
		local eye = camera.CFrame.Position
		local running = Link.Run ~= nil and Link.Run.area ~= nil
		for player, tag in tags do
			local head = tag.gui.Adornee
			local on = false
			if gui.Enabled and tag.scale and head and head:IsA("BasePart") and head.Parent then
				local size = math.clamp(NEAR / math.max((head.CFrame.Position - eye).Magnitude, 1), LEAST, 1)
				tag.scale.Scale = size
				on = player ~= me or not (running or Guide.quiet() or me:GetAttribute("Train")) -- your own is in the way in a run, at a grinding station and behind "You fell"
				if on and player == me then
					local p = camera:WorldToViewportPoint(head.CFrame.Position + ABOVE)
					local free = if tag.gui.Enabled then 0 else px(14) -- a little more room to come back, so that it does not flicker
					on = not Walls.covers(p.X, p.Y + free, px(WIDE * 0.75) * size, px(if me:GetAttribute("Title") then HIGH + TITLE else HIGH) * size + free * 2)
				end
			end
			tag.gui.Enabled = on
		end
	end)
	return gui
end

return Tags
