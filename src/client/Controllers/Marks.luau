--!strict
-- What the bond with a beast does to its player, for everybody to see: burning ink, armour, horns, wings. The look is in
-- Looks/Robes/bond.luau. It is worn over the avatar and over the robe, and stays on when the robe is switched off.
-- A new stage appears at its moment in the scene of Fx/Bond. All parts exist on this phone only.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Kit = require(Shared.Kit)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)
local Rigs = require(script.Parent.Rigs)
local Robes = require(script.Parent.Robes)

type Near = { player: Player, far: number }
type Worn = { character: Model, root: BasePart, head: BasePart?, limbs: any, body: any, feet: number, rig: any, key: string }
type Seen = { beast: string, stage: number, due: number? } -- due: when the stage that has just been reached shows

local FAR = 150 -- studs beyond which nobody can tell what somebody wears
local NEAR = 70 -- the fine ones only this close
local FINE = 2 -- how many others get them
local MANY, FEW = 8, 3 -- how many others wear anything at all, on a good phone and on a weak one
local LOOK = 0.5 -- seconds between two looks at who wears what
-- seconds into the scene: the heart beats, the last plate closes, the wings break out, the pillar of light
local SHOWS = { 0.9, 1.2, 0.48, 1.75 }
local BLADES: { [string]: boolean } = { water = true, air = true, paper = true, glass = true, storm = true, frost = true } -- the others have wings of skin

local Marks = {}
local worn: { [Player]: Worn } = {}
local seen: { [Player]: Seen } = {}
local me = Players.LocalPlayer
local bond: any = nil
local nextLook = 0

local function part(character: Model, name: string): BasePart?
	local p = character:FindFirstChild(name)
	return if p and p:IsA("BasePart") then p else nil
end

local function undress(player: Player)
	local w = worn[player]
	if w then
		if w.rig then
			w.rig:Destroy()
		end
		worn[player] = nil
	end
end

-- The beast and the stage that show now, and whether that stage is new.
local function stageOf(player: Player, now: number): (string, number, boolean)
	local id, level = player:GetAttribute("Beast"), player:GetAttribute("Bond")
	local beast = if type(id) == "string" and Content.beast[id] then id else ""
	local stage = if beast ~= "" and type(level) == "number" then math.clamp(math.floor(level), 0, 4) else 0
	local s = seen[player]
	if not s or s.beast ~= beast or stage < s.stage then -- another beast, or somebody who was here before us
		seen[player] = { beast = beast, stage = stage, due = nil }
	elseif stage > s.stage then
		local due = s.due or now + SHOWS[stage] + LOOK -- the scene sets it better, see start
		s.due = due
		if now >= due then
			s.stage, s.due = stage, nil
			return beast, stage, true
		end
		nextLook = math.min(nextLook, due)
		return beast, s.stage, false
	end
	return beast, stage, false
end

local function forge(w: Worn, beast: string, stage: number, fine: number, fresh: boolean)
	local color = Content.element[Content.beast[beast].element]
	local s = Kit.Sheet.new("bond")
	Kit.Avatar.bones(s, w.body)
	bond(s, { stage = stage, fine = fine, body = w.body, main = color.main, light = color.light, wing = if BLADES[color.id] then "blade" else "skin" })
	local sheet = s:finish()
	if w.rig then
		w.rig:Destroy()
	end
	w.rig = Rigs.build(sheet, {
		at = w.root.CFrame, detail = fine, colour = if fresh then 0 else 1, still = true, loose = true,
		worn = function(rig: any)
			Robes.hold(w, rig)
		end,
	})
	if fresh then
		w.rig:colour(1)
	end
end

local function dress(player: Player, fine: number, now: number)
	local character = player.Character
	local root = character and part(character, "HumanoidRootPart")
	local beast, stage, fresh = stageOf(player, now)
	if not character or not root or stage < 1 then
		undress(player)
		return
	end
	local w = worn[player]
	if w and w.character ~= character then
		undress(player)
		w = nil
	end
	local limbs, body, shape = Robes.measure(character)
	if not limbs or not body then
		undress(player)
		return
	end
	local key = `{beast} {stage} {fine} {shape}`
	if w and w.key == key and w.limbs[1].part.Parent then
		return
	end
	local human = character:FindFirstChildOfClass("Humanoid")
	local it: Worn = w or { character = character, root = root, head = nil, limbs = limbs, body = body, feet = 0, rig = nil, key = key }
	it.root, it.head, it.limbs, it.body, it.key = root, part(character, "Head"), limbs, body, key
	it.feet = -(root.Size.Y / 2 + (if human and human.HipHeight > 0 then human.HipHeight else 2))
	worn[player] = it
	forge(it, beast, stage, fine, fresh)
end

local function look(eye: Vector3, now: number)
	local list: { Near } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and part(character, "HumanoidRootPart")
		local far = if root then (root.CFrame.Position - eye).Magnitude else math.huge
		if player == me then
			dress(player, if Painter.low then 2 else 3, now)
		elseif far < (if Painter.low then NEAR else FAR) then
			table.insert(list, { player = player, far = far })
		else
			undress(player)
		end
	end
	table.sort(list, function(a: Near, b: Near)
		return a.far < b.far
	end)
	local many = if Painter.low then FEW else MANY
	for i, row in list do
		local on = worn[row.player] ~= nil
		if i > (if on then many + 2 else many) then -- nobody changes back and forth at the line
			undress(row.player)
		else
			dress(row.player, if not Painter.low and i <= FINE and row.far < NEAR then 2 else 1, now)
		end
	end
end

local function step(_dt: number, eye: CFrame)
	local now = os.clock()
	if now >= nextLook then
		nextLook = now + LOOK
		look(eye.Position, now)
	end
	for _, w in worn do
		-- in first person the avatar is invisible, and so is all it wears
		local head = w.head
		w.rig:show(not (head ~= nil and head.LocalTransparencyModifier > 0.6))
		if w.rig.shown and w.root.Parent then
			w.rig.at = w.root.CFrame * CFrame.new(0, w.feet, 0)
		end
	end
end

-- What a player wears right now. nil: nothing yet.
function Marks.of(player: Player): any
	local w = worn[player]
	return if w then w.rig else nil
end

function Marks.start()
	local looks = Shared:FindFirstChild("Looks")
	bond = Try.load(looks and looks:FindFirstChild("Robes"), "bond")
	if not bond then
		return
	end
	-- the scene of a new stage says when the armour is there
	local Scene: any = Try.load(script.Parent.Parent:FindFirstChild("Fx"), "Bond")
	local play: ((Player, string, number) -> ())? = if Scene and type(Scene.play) == "function" then Scene.play else nil
	if play then
		Scene.play = function(player: Player, beast: string, stage: number)
			local s = seen[player]
			if s and s.beast == beast and stage > s.stage and SHOWS[stage] then
				s.due = os.clock() + SHOWS[stage]
				nextLook = math.min(nextLook, s.due :: number)
			end
			play(player, beast, stage)
		end :: any
	end
	-- what blows the cape throws the wings open
	local blow = Robes.blow
	Robes.blow = function(player: Player, push: Vector3)
		blow(player, push)
		local w = worn[player]
		if w then
			w.rig.pose:kick("wings", push.Magnitude * 0.4)
		end
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		undress(player)
		seen[player] = nil
	end)
	Painter.each(0, step)
end

return Marks
