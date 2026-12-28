--!strict
-- The mage robe and cape that every player wears over their own avatar: clan colours, the clan's mark, richer with every rank.
-- The avatar's limbs hold the bones of the robe, so it fits every body and every animation. All parts exist on this phone only.
-- Yourself and the two nearest players get the fine one, everybody else a light one of about 15 parts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Kit = require(Shared.Kit)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)
local Rigs = require(script.Parent.Rigs)

type Body = Kit.Body
type Limb = { bone: string, index: number, part: BasePart, shift: CFrame }
type Near = { player: Player, far: number }
type Worn = {
	character: Model, root: BasePart, limbs: { Limb }, body: Body, shape: string, head: BasePart?, feet: number,
	rig: any, key: string, clan: string, rank: number, cape: string, fine: number, lookAt: number, far: number,
}

local FAR = 150 -- studs beyond which nobody can tell whether somebody wears a robe
local NEAR = 70 -- the fine robe only this close
local FINE = 2 -- how many others get it
local LOOK = 0.5 -- seconds between two looks at who wears what
-- how a spell blows the cape: back, up
local BLAST: { [string]: Vector3 } = {
	quick1 = Vector3.new(3, 2, 12), quick2 = Vector3.new(-3, 2, 12), heavy = Vector3.new(0, 7, 26), skill = Vector3.new(5, 7, 22), call = Vector3.new(0, 24, 18),
}

local Robes = {}
local worn: { [Player]: Worn } = {}
local me = Players.LocalPlayer
local robe: any = nil

local function part(character: Model, name: string): BasePart?
	local p = character:FindFirstChild(name)
	return if p and p:IsA("BasePart") then p else nil
end

-- clothes that stand out from the body need a wider robe
local THICK: { [string]: number } = { Jacket = 0.24, Sweater = 0.16, DressSkirt = 0.2, Shirt = 0.1, TShirt = 0.06, Pants = 0.1, Shorts = 0.1 }
local function clothes(character: Model): number
	local most: number = 0
	for _, thing in character:GetChildren() do
		if thing:IsA("Accessory") then
			most = math.max(most, THICK[thing.AccessoryType.Name] or 0)
		end
	end
	return most
end

-- How high the middle of a limb is above the middle of the chest while the avatar stands at rest: both carry the same joint.
-- nil: the old body, or one that somebody built without these points
local function above(chest: BasePart?, limb: BasePart?, joint: string): number?
	local a, b = chest and chest:FindFirstChild(joint), limb and limb:FindFirstChild(joint)
	return if a and b and a:IsA("Attachment") and b:IsA("Attachment") then a.CFrame.Position.Y - b.CFrame.Position.Y else nil
end

-- the limbs that lead, and how big they are. nil while the avatar is still loading
local function measure(character: Model): ({ Limb }?, Body?, string)
	local new = part(character, "UpperTorso") ~= nil
	local pad = clothes(character)
	local limbs: { Limb } = {}
	local size: { [string]: Vector3 } = {}
	for bone, row in Kit.Avatar.parts do
		local p = part(character, row[if new then 1 else 2])
		if not p then
			return nil, nil, ""
		end
		local s = p.Size
		local at = CFrame.new()
		if not new and bone ~= "Head" then -- the old body has one part where the new one has two
			at = CFrame.new(0, row[3] * s.Y / 2, 0)
			s = Vector3.new(s.X, s.Y * (if bone == "Chest" then 0.8 elseif bone == "Hips" then 0.2 else 0.56), s.Z)
		end
		local x, y, z = math.clamp(s.X, 0.3, 5), math.clamp(s.Y, 0.15, 5), math.clamp(s.Z, 0.3, 4)
		size[bone] = Vector3.new(x + (if bone == "Head" then 0 else pad), y, z + (if bone == "Head" then 0 else pad))
		table.insert(limbs, { bone = bone, index = 0, part = p, shift = at })
	end
	local head = size.Head
	local chest, skull, upper = part(character, "UpperTorso"), part(character, "Head"), part(character, "RightUpperArm")
	local neck, shoulder = above(chest, skull, "NeckRigAttachment"), above(chest, upper, "RightShoulderRigAttachment")
	local body: Body = {
		chin = if neck and skull then neck - skull.Size.Y / 2 else nil, arms = if shoulder and upper then shoulder + upper.Size.Y / 2 else nil,
		chest = size.Chest, hips = size.Hips, head = Vector3.new(math.clamp(head.X, 0.5, 1.5), math.clamp(head.Y, 0.5, 1.8), math.clamp(head.Z, 0.5, 1.5)),
		arm = size.ArmL:Max(size.ArmR), fore = size.ForeL:Max(size.ForeR), leg = size.LegL:Max(size.LegR), shin = size.ShinL:Max(size.ShinR),
	}
	local shape = ""
	for _, v in { body.chest, body.hips, body.arm, body.fore, body.leg, body.shin, body.head } do
		shape ..= string.format("%.1f%.1f%.1f", v.X, v.Y, v.Z)
	end
	shape ..= string.format("%.1f%.1f", body.chin or 9, body.arms or 9)
	return limbs, body, shape
end

local function rankOf(player: Player): number
	local stats = player:FindFirstChild("leaderstats")
	local rebirths = stats and stats:FindFirstChild("Rebirths")
	local count = if rebirths and rebirths:IsA("IntValue") then rebirths.Value else 0
	local rank = 1
	for i, row in Config.Ranks do
		if count >= row.rebirths then
			rank = i
		end
	end
	return if player:GetAttribute("Rank") == Config.TopRank then math.max(rank, 7) else rank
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

-- the avatar's limbs hold their bones
local function hold(w: { limbs: { Limb }, root: BasePart, feet: number }, rig: any)
	local held = rig.pose.held
	if not held then
		held = {}
		rig.pose.held = held
		for _, limb in w.limbs do
			limb.index = rig.sheet.index[limb.bone]
		end
	end
	for _, limb in w.limbs do
		held[limb.index] = limb.part.CFrame * limb.shift
	end
	rig.at = w.root.CFrame * CFrame.new(0, w.feet, 0)
end

-- a cape the owner of the game made for this player
type Cape = { cloak: Color3?, trim: Color3?, sign: string? }
local function capeOf(player: Player): (Cape, string)
	local cloak, trim, sign = player:GetAttribute("Cloak"), player:GetAttribute("Trim"), player:GetAttribute("CapeSign")
	if typeof(cloak) ~= "Color3" or typeof(trim) ~= "Color3" then
		return {}, ""
	end
	return { cloak = cloak, trim = trim, sign = if type(sign) == "string" then sign else nil }, `{cloak:ToHex()}{trim:ToHex()}{sign or ""}`
end

local function sew(w: Worn, clan: string, rank: number, cape: Cape, fine: number, fresh: boolean)
	local s = Kit.Sheet.new("robe")
	Kit.Avatar.bones(s, w.body)
	robe(s, { clan = clan, rank = rank, fine = fine, body = w.body, cloak = cape.cloak, trim = cape.trim, sign = cape.sign })
	local sheet = s:finish()
	if w.rig then
		w.rig:Destroy()
	end
	w.rig = Rigs.build(sheet, {
		at = w.root.CFrame, detail = fine, colour = if fresh then 0 else 1, still = true, loose = true,
		worn = function(rig: any)
			hold(w, rig)
		end,
	})
	if fresh then -- a new clan or a new rank paints itself on
		w.rig:colour(1)
		w.rig.pose:blow(Vector3.new(0, 26, 0))
	end
end

local function dress(player: Player, fine: number, now: number)
	local character = player.Character
	local root = character and part(character, "HumanoidRootPart")
	local clan = player:GetAttribute("Clan")
	if not character or not root or player:GetAttribute("Robe") == false then
		undress(player)
		return
	end
	local w = worn[player]
	if w and w.character ~= character then
		undress(player)
		w = nil
	end
	local limbs, body, shape = measure(character)
	if not limbs or not body then
		undress(player)
		return
	end
	local human = character:FindFirstChildOfClass("Humanoid")
	local feet = -(root.Size.Y / 2 + (if human and human.HipHeight > 0 then human.HipHeight else 2))
	if not w then
		w = {
			character = character, root = root, limbs = limbs, body = body, shape = shape, head = part(character, "Head"), feet = feet,
			rig = nil, key = "", clan = "", rank = 0, cape = "", fine = 0, lookAt = now, far = 0,
		}
		worn[player] = w :: Worn
	end
	local it = w :: Worn
	local name, rank = if type(clan) == "string" then clan else "", rankOf(player)
	local cape, colours = capeOf(player)
	local key = `{name} {rank} {colours} {fine} {shape}`
	if key ~= it.key or (it.limbs[1] and not it.limbs[1].part.Parent) then
		-- somebody who has just picked a clan or was reborn sees it happen. A closer look alone changes nothing
		local fresh = it.key ~= "" and (name ~= it.clan or rank ~= it.rank or colours ~= it.cape)
		it.limbs, it.body, it.shape, it.feet, it.root = limbs, body, shape, feet, root
		it.key, it.clan, it.rank, it.cape, it.fine = key, name, rank, colours, fine
		sew(it, name, rank, cape, fine, fresh)
	end
end

local nextLook = 0
local function look(eye: Vector3, now: number)
	local list: { Near } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and part(character, "HumanoidRootPart")
		local far = if root then (root.CFrame.Position - eye).Magnitude else math.huge
		if player == me then
			dress(player, if Painter.low then 2 else 3, now)
		elseif far < FAR then
			table.insert(list, { player = player, far = far })
		else
			undress(player)
		end
	end
	table.sort(list, function(a: Near, b: Near)
		return a.far < b.far
	end)
	for i, row in list do
		local w = worn[row.player]
		local near = if w and w.fine == 2 then NEAR + 12 else NEAR -- nobody changes back and forth at the line
		dress(row.player, if not Painter.low and i <= FINE and row.far < near then 2 else 1, now)
	end
end

local function step(_dt: number, eye: CFrame)
	local now = os.clock()
	if now >= nextLook then
		nextLook = now + LOOK
		look(eye.Position, now)
	end
	for _, w in worn do
		local rig = w.rig
		if rig then
			-- in first person the avatar is invisible, and so is the robe
			local head = w.head
			rig:show(not (head ~= nil and head.LocalTransparencyModifier > 0.6))
			if rig.shown and w.root.Parent then
				rig.at = w.root.CFrame * CFrame.new(0, w.feet, 0)
			end
		end
	end
end

-- For everything else that is worn on an avatar, see Marks: the limbs that lead with their sizes, and how they hold a rig.
Robes.measure, Robes.hold = measure, hold

-- What a player wears right now, for whoever wants to make it glow. nil: no robe.
function Robes.of(player: Player): any
	local w = worn[player]
	return if w then w.rig else nil
end

-- Air that pushes the cape: a spell, a landing, something huge beside you. In the world, studs a second.
function Robes.blow(player: Player, push: Vector3)
	local w = worn[player]
	if w and w.rig then
		w.rig.pose:blow(push)
	end
end

function Robes.start()
	local Stroll: any = Try.load(script.Parent, "Stroll") -- the aura walk: it needs the coat for its pockets and lifts the cape
	if Stroll then
		Stroll.start()
	end
	local looks = Shared:FindFirstChild("Looks")
	robe = Try.load(looks and looks:FindFirstChild("Robes"), "robe")
	if not robe then
		return
	end
	local Pose: any = Try.load(script.Parent, "Pose")
	if Pose then
		Pose.onCast = function(player: Player, style: string)
			local character = player.Character
			local root = character and part(character, "HumanoidRootPart")
			if root then
				Robes.blow(player, root.CFrame:VectorToWorldSpace(BLAST[style] or BLAST.quick1))
			end
		end
	end
	Players.PlayerRemoving:Connect(undress)
	Painter.each(0, step)
end

return Robes
