--!strict
-- What the VIP pass shows: gold light around the player and VIP in front of the name in the chat. The gold sign above
-- the head is part of the name tag (UI/Screens/Tags). The server says who has the pass, in the attribute Vip.
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Aura = require(Shared.Kit.Aura)
local Theme = require(Shared.Theme)
local Painter = require(script.Parent.Painter)

local Vip = {}

local C = Theme.Color
local FAR, MOST = 130, 8 -- studs, and how many auras are drawn at once: the nearest ones
local TAG = `<font color="#{C.gold:ToHex()}"><b>[VIP]</b></font> `
local shown: { [Player]: Painter.Layer } = {}
local lookAt = 0

local ring = Aura.ring({ radius = 2.5, color = C.gold, dashes = 4, speed = 0.7, width = 0.12 })
local motes = Aura.motes({ n = 9, radius = 1.9, height = 6, color = C.goldPale, size = 0.16, period = 2.6, spin = 0.5, mat = "neon" })
local shards = Aura.orbit({
	n = 3, radius = 2.3, y = 2.7, speed = 1.1, bob = 0.5,
	draw = function(d, at, i)
		d:box(at * CFrame.Angles(math.rad(45), math.rad(i * 30), math.rad(35)), Vector3.new(0.24, 0.24, 0.24), C.gold, 0.95, "neon")
	end,
})

local function hide(player: Player)
	local layer = shown[player]
	if layer then
		shown[player] = nil
		layer:clear()
	end
end

-- where the player's feet are
local function feet(character: Model, root: BasePart): CFrame
	local human = character:FindFirstChildOfClass("Humanoid")
	local legs = if human and human.HipHeight > 0.5 then human.HipHeight else 2
	return root.CFrame * CFrame.new(0, -root.Size.Y / 2 - legs, 0)
end

type Near = { player: Player, at: CFrame, far: number }

local function near(eye: Vector3): { Near }
	local found: { Near } = {}
	for player in shown do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if character and root and root:IsA("BasePart") then
			local far = (root.CFrame.Position - eye).Magnitude
			if far < FAR then
				table.insert(found, { player = player, at = feet(character, root), far = far })
			end
		end
	end
	table.sort(found, function(a: Near, b: Near)
		return a.far < b.far
	end)
	return found
end

-- Once a second: who has the pass now.
local function look(now: number)
	if now < lookAt then
		return
	end
	lookAt = now + 1
	for _, player in Players:GetPlayers() do
		local has = player:GetAttribute("Vip") == true
		if has and not shown[player] then
			shown[player] = Painter.layer()
		elseif not has then
			hide(player)
		end
	end
end

local function step()
	local t, camera = os.clock(), Workspace.CurrentCamera
	look(t)
	if not camera or not next(shown) then
		return
	end
	local list = near(camera.CFrame.Position)
	for _, layer in shown do
		layer:open()
	end
	for i = 1, math.min(#list, if Painter.low then 3 else MOST) do
		local d: any = shown[list[i].player]:draw()
		local c = { root = list[i].at, power = 1 }
		ring(d, t, c)
		motes(d, t, c)
		shards(d, t, c)
		d:light(list[i].at.Position + Vector3.new(0, 2.5, 0), C.gold, 11, 0.5)
	end
	for _, layer in shown do
		layer:close()
	end
end

local function tag(message: TextChatMessage): TextChatMessageProperties?
	local source = message.TextSource
	local player = source and Players:GetPlayerByUserId(source.UserId)
	if not player then
		return nil
	end
	local front = if player:GetAttribute("Vip") == true then TAG else ""
	-- a title from the owner of the game, filtered by the server
	local title, tint = player:GetAttribute("Title"), player:GetAttribute("TitleColor")
	if type(title) == "string" and typeof(tint) == "Color3" then
		local safe = string.gsub(title, "[&<>\"']", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" })
		front ..= `<font color="#{tint:ToHex()}"><b>[{safe}]</b></font> `
	end
	if front == "" then
		return nil
	end
	local how = Instance.new("TextChatMessageProperties")
	how.PrefixText = front .. message.PrefixText
	return how
end

function Vip.start()
	Players.PlayerRemoving:Connect(hide)
	Painter.each(22, step)
	TextChatService.OnIncomingMessage = tag :: any
end

return Vip
