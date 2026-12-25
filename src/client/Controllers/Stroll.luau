--!strict
-- The aura walk: one press, and the player walks on slowly with the hands in the pockets of the coat, chest out, while the ground
-- answers every step in the colour of their grimoire. Free for everybody: in the square, on the hill, at a wall, and in a fight
-- as long as book and beast fight by themselves. An own attack, a dash, a speed run or a fall ends it.
-- The server passes on who does it (attribute Stroll), and every phone plays it for everybody it sees: the movement of
-- Kit/Stroll in the joints of the avatar, pockets that hide the hands, the aura, and air that lifts the cape.
--   Stroll.toggle()   Stroll.can()   Stroll.on   Stroll.changed(fn(on))   Stroll.is(player)   Stroll.stop()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Kit = require(Shared.Kit)
local Net = require(Shared.Net)
local Try = require(Shared.Util.Try)
local Walk = require(Shared.Kit.Stroll)
local Aura = require(script.Parent.StrollAura)
local Joints = require(script.Parent.Joints)
local Painter = require(script.Parent.Painter)
local Rigs = require(script.Parent.Rigs)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

type Walker = {
	player: Player, character: Model, root: BasePart, head: BasePart?, joints: { [string]: Joints.Joint }, body: Walk.Body, old: boolean, feet: number,
	on: boolean, up: number, walk: number, phase: number, beat: number, last: Vector3?, speed: number,
	worn: any, rig: any, robe: any, layer: any, steps: { Aura.Step }, hidden: boolean, might: number, lookAt: number,
}

local FAR = 140 -- studs beyond which nobody is dressed for it
local CLOSE, FULL = 55, 5 -- the whole aura is drawn for this many people within so many studs, all others have a plain one
local BLEND = 0.38 -- seconds until the hands are in the pockets
local KEYS: { [Enum.KeyCode]: boolean } = { [Enum.KeyCode.V] = true, [Enum.KeyCode.DPadUp] = true }
local LEATHER: { [string]: Color3 } = { robe = Color3.fromHex("3B2A22"), deep = Color3.fromHex("271C18"), trim = Color3.fromHex("8A6A3C") } -- for those without a robe

local Stroll = {}
Stroll.on = false

local me = Players.LocalPlayer
local walkers: { [Player]: Walker } = {}
local listeners: { (boolean) -> () } = {}
local Robes: any, Pose: any, Sound: any, Stage: any, Library: any = nil, nil, nil, nil, nil
local pockets: any = nil
local slowed: Humanoid? = nil

local function part(character: Model, name: string): BasePart?
	local p = character:FindFirstChild(name)
	return if p and p:IsA("BasePart") then p else nil
end

local function mine(): Humanoid?
	local character = me.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function play(name: string, options: any)
	if Sound then
		Sound.play(name, options)
	end
end

-- ───────────────────────── who walks ─────────────────────────

-- How strong the aura is, 0 to 1: a hundredfold more power is a third more of it, and every rank adds a little.
local function mightOf(player: Player): number
	local stats = player:FindFirstChild("leaderstats")
	local power, rebirths = stats and stats:FindFirstChild("Power"), stats and stats:FindFirstChild("Rebirths")
	local p: number = if power and power:IsA("NumberValue") then power.Value else 0
	local count: number = if rebirths and rebirths:IsA("IntValue") then rebirths.Value else 0
	local rank = 1
	for i, row in Config.Ranks do
		if count >= row.rebirths then
			rank = i
		end
	end
	return math.clamp((math.log10(math.max(p, 10)) - 1.4) / 6 + (rank - 1) * 0.045, 0, 1)
end

-- Where the joints of this avatar are. The old body has fewer of them and gets the plain one's numbers.
local function measure(character: Model, joints: { [string]: Joints.Joint }): (Walk.Body, boolean)
	local lower, fore, foot = part(character, "LowerTorso"), part(character, "RightLowerArm"), part(character, "RightFoot")
	local j: any = joints
	if not (lower and fore and foot and j.Root and j.Waist and j.RightShoulder and j.RightElbow and j.RightWrist and j.RightHip and j.RightKnee and j.RightAnkle) then
		return Walk.plain, true
	end
	local pelvis = j.Root.limb.Position
	local body: Walk.Body = {
		waist = j.Waist.at.Position - pelvis, chest = -j.Waist.limb.Position, shoulder = j.RightShoulder.at.Position,
		elbow = j.RightElbow.at.Position - j.RightShoulder.limb.Position, fore = math.max(0.1, j.RightElbow.limb.Position.Y - j.RightWrist.at.Position.Y),
		hip = j.RightHip.at.Position - pelvis, thigh = math.max(0.1, j.RightHip.limb.Position.Y - j.RightKnee.at.Position.Y),
		shin = math.max(0.1, j.RightKnee.limb.Position.Y - j.RightAnkle.at.Position.Y),
		foot = math.max(0.02, j.RightAnkle.limb.Position.Y + foot.Size.Y / 2), toe = foot.Size.Z / 2, pocket = Vector3.zero,
	}
	body.pocket = Walk.pocket(body, lower.Size, fore.Size)
	return body, false
end

-- the pockets, in the cloth of the coat the player wears
local function sew(w: Walker, near: boolean)
	local robe = Robes and Robes.of(w.player)
	w.robe = robe
	if w.rig then
		w.rig:Destroy()
		w.rig = nil
	end
	local limbs, body = nil :: any, nil :: any
	if Robes then
		limbs, body = Robes.measure(w.character)
	end
	if not pockets or not limbs then
		return
	end
	local s = Kit.Sheet.new("pockets")
	Kit.Avatar.bones(s, body)
	for name, color in LEATHER do
		s.colors[name] = robe and robe.sheet.colors[name] or color
	end
	local root: any = w.joints.Root
	local at = if w.old then Walk.oldPocket else w.body.pocket + root.limb.Position
	local make: any = pockets
	make(s, { body = body, at = at, fine = if near then 3 else 1 })
	w.worn = { limbs = limbs, root = w.root, feet = w.feet }
	w.rig = Rigs.build(s:finish(), {
		at = w.root.CFrame, detail = if near then 3 else 1, colour = 1, still = true, loose = true,
		worn = function(rig: any)
			Robes.hold(w.worn, rig)
		end,
	})
	w.rig:show(false)
end

-- Hands that are in a pocket cannot be seen.
local function hands(w: Walker, hide: boolean)
	if w.hidden ~= hide then
		w.hidden = hide
		for _, name in { "LeftHand", "RightHand" } do
			local hand = part(w.character, name)
			if hand then
				hand.LocalTransparencyModifier = if hide then 1 else (if w.head then w.head.LocalTransparencyModifier else 0)
			end
		end
	end
end

local function forget(player: Player)
	local w = walkers[player]
	if w then
		walkers[player] = nil
		if w.character.Parent then
			hands(w, false)
		end
		if w.rig then
			w.rig:Destroy()
		end
		w.layer:clear()
		local robe = Robes and Robes.of(player)
		if robe then
			robe.pose.wind = nil
		end
		if Pose and Pose.calm then
			Pose.calm[player] = nil
		end
		if player == me and Sound then
			Sound.stop("stroll.hum")
		end
	end
end

local function join(player: Player)
	local character = player.Character
	local root = character and part(character, "HumanoidRootPart")
	if not character or not root then
		return
	end
	local human = character:FindFirstChildOfClass("Humanoid")
	local joints = Joints.of(character)
	local body, old = measure(character, joints)
	local w: Walker = {
		player = player, character = character, root = root, head = part(character, "Head"), joints = joints, body = body, old = old,
		feet = -(root.Size.Y / 2 + (if human and human.HipHeight > 0 then human.HipHeight else 2)),
		on = true, up = 0, walk = 0, phase = 0.42, beat = 0, last = nil, speed = 0,
		worn = nil, rig = nil, robe = nil, layer = Painter.layer(), steps = {}, hidden = false, might = mightOf(player), lookAt = 0,
	}
	walkers[player] = w
	sew(w, player == me)
	play("stroll.on", { at = root.CFrame.Position })
end

-- Is this player walking that way right now? Also true for the moment in which the hands come out again.
function Stroll.is(player: Player): boolean
	return walkers[player] ~= nil
end

-- How far into the walk a player is: up, walk, phase, beat, might. nil: not at all. For films and tests.
function Stroll.of(player: Player): any
	return walkers[player]
end

-- ───────────────────────── ourselves ─────────────────────────

local function ask(on: boolean)
	local folder = ReplicatedStorage:FindFirstChild(Net.Folder)
	local remote: any = folder and folder:FindFirstChild("Stroll")
	if remote then
		remote:FireServer(on)
	end
end

local function set(on: boolean)
	if Stroll.on == on then
		return
	end
	Stroll.on = on
	local human = mine()
	if on and human then
		slowed = human
		human.WalkSpeed = Walk.SPEED
	elseif slowed then
		if slowed.Parent and slowed.WalkSpeed <= Walk.SPEED + 0.1 then -- unless a speed run has taken over already
			slowed.WalkSpeed = StarterPlayer.CharacterWalkSpeed
		end
		slowed = nil
	end
	ask(on)
	for _, fn in table.clone(listeners) do
		task.spawn(fn, on)
	end
end

-- Not while somebody else moves the player: a speed run, auto-farm, a scene, a fall, the very first fight.
function Stroll.can(): boolean
	local human = mine()
	if not human or human.Health <= 0 or human.Sit or Run.phase == "down" or Run.race then
		return false
	end
	local view: any = State.view
	return not (Run.auto and Run.phase ~= "hub") and not (view and view.opening) and not (Stage and Stage.busy()) and not (Library and Library.busy())
end

function Stroll.stop()
	set(false)
end

function Stroll.toggle()
	if Stroll.on then
		set(false)
	elseif Stroll.can() then
		set(true)
	end
end

-- fn(on) with every change, also when it ends by itself. Returns a function that stops listening.
function Stroll.changed(fn: (boolean) -> ()): () -> ()
	table.insert(listeners, fn)
	return function()
		local i = table.find(listeners, fn)
		if i then
			table.remove(listeners, i)
		end
	end
end

-- ───────────────────────── every frame ─────────────────────────

local function land(w: Walker, side: string)
	local x = if side == "R" then 0.5 else -0.5
	local at = w.root.CFrame * CFrame.new(x, w.feet, -1.1)
	table.insert(w.steps, { at = at, born = w.beat, side = side })
	if #w.steps > 8 then
		table.remove(w.steps, 1)
	end
	play("stroll.step", { at = at.Position, volume = 0.75 + 0.25 * w.might })
	if Robes then -- the step sends air up under the cape
		Robes.blow(w.player, w.root.CFrame:VectorToWorldSpace(Vector3.new(0, 1.5 + 2 * w.might, 3 + 2 * w.might)))
	end
end

-- After Roblox's own animations and before the physics: the joints.
local function pace(w: Walker, dt: number)
	local up = math.clamp(w.up + (if w.on then dt else -dt) / BLEND, 0, 1)
	w.up = up
	w.beat += dt -- also afterwards: the last prints still have to cool down
	if up <= 0 and not w.on then
		return
	end
	local at = w.root.CFrame.Position
	local last = w.last or at
	w.last = at
	local far = Vector3.new(at.X - last.X, 0, at.Z - last.Z).Magnitude / math.max(dt, 1e-3)
	if far < 60 then -- no jump to another place
		w.speed += (far - w.speed) * (1 - math.exp(-14 * dt))
	end
	w.walk += ((if w.speed > 0.8 then 1 else 0) - w.walk) * (1 - math.exp(-7 * dt))
	if w.walk > 0.05 then
		local before = w.phase
		w.phase += dt / Walk.STEP / 2 * math.clamp(w.speed / Walk.SPEED, 0.35, 1.7)
		local side = Walk.landed(before, w.phase)
		if side and w.walk > 0.6 and w.on then
			land(w, side)
		end
	else
		w.phase = math.floor(w.phase) + 0.42 -- the next one starts with the right foot
	end
	local share, j = Ease.smooth(up), w.joints
	if w.old then
		local now = Walk.old(w.phase, w.walk, w.beat)
		Joints.pose(j.Root, now.torso, share)
		Joints.pose(j.Neck, now.neck, share)
		local both: { [string]: any } = { Right = now.R, Left = now.L }
		for side, limbs in both do
			Joints.pose(j[side .. "Shoulder"], limbs.shoulder, share)
			Joints.pose(j[side .. "Hip"], limbs.hip, share)
		end
		return
	end
	local now = Walk.at(w.body, w.phase, w.walk, w.beat)
	Joints.pose(j.Root, now.pelvis, share)
	Joints.pose(j.Waist, now.waist, share)
	Joints.pose(j.Neck, now.neck, share)
	local both: { [string]: Walk.Limbs } = { Right = now.R, Left = now.L }
	for side, limbs in both do
		Joints.pose(j[side .. "Shoulder"], limbs.shoulder, share)
		Joints.pose(j[side .. "Elbow"], limbs.elbow, share)
		Joints.pose(j[side .. "Wrist"], CFrame.identity, share)
		Joints.pose(j[side .. "Hip"], limbs.hip, share)
		Joints.pose(j[side .. "Knee"], limbs.knee, share)
		Joints.pose(j[side .. "Ankle"], limbs.ankle, share)
	end
end

local function joints(_: number, dt: number)
	for player, w in walkers do
		if w.root.Parent and player.Character == w.character then
			pace(w, dt)
			if Pose and Pose.calm then
				Pose.calm[player] = if w.up > 0 then Ease.smooth(w.up) else nil
			end
		end
	end
end

local function look()
	for _, player in Players:GetPlayers() do
		local wants = if player == me then Stroll.on else player:GetAttribute("Stroll") == true
		local w = walkers[player]
		if w and (player.Character ~= w.character or not w.root.Parent) then
			forget(player)
			w = nil :: any
		end
		if w then
			w.on = wants
			if not wants and w.up <= 0 and #w.steps == 0 then
				forget(player)
			end
		elseif wants then
			join(player)
		end
	end
end

local function step(_: number, eye: CFrame)
	if Stroll.on then
		local human = mine()
		if not human or human ~= slowed or human.Health <= 0 or human.Sit or Run.phase == "down" or Run.race or (Run.auto and Run.phase ~= "hub") then
			set(false)
		end
	end
	look()
	local full = 0
	for player, w in walkers do
		local far = (w.root.CFrame.Position - eye.Position).Magnitude
		local seen = far < FAR and not (w.head ~= nil and w.head.LocalTransparencyModifier > 0.6)
		if w.beat > w.lookAt then -- twice a second: a new coat, more power
			w.lookAt = w.beat + 0.5
			w.might = mightOf(player)
			if Robes and Robes.of(player) ~= w.robe then
				sew(w, player == me)
			end
		end
		local inside = w.up > 0.55
		hands(w, inside)
		if w.rig then
			w.rig:show(seen and inside)
			if w.rig.shown then
				w.rig.at = w.root.CFrame * CFrame.new(0, w.feet, 0)
			end
		end
		while w.steps[1] and w.beat - w.steps[1].born > Aura.STAYS do
			table.remove(w.steps, 1)
		end
		local share = Ease.smooth(w.up)
		local color = Content.element.ink
		if Pose then
			color = Pose.color(player, "book")
		end
		w.layer:open()
		if seen then
			local plain = player ~= me and (far > CLOSE or full >= FULL)
			full += if plain then 0 else 1
			Aura.draw(w.layer:draw(), {
				t = w.beat, at = w.root.CFrame * CFrame.new(0, w.feet, 0), share = share, walk = w.walk, might = w.might, color = color, steps = w.steps, mine = player == me, plain = plain,
				head = if w.head then { at = w.head.CFrame, size = w.head.Size } else nil,
			})
		end
		w.layer:close()
		local robe = Robes and Robes.of(player)
		if robe then -- quiet air that rises around the body and carries the cape
			robe.pose.wind = if share > 0.02 then Aura.air(w.root.CFrame, w.beat, w.might) * share + Kit.Cloth.wind(w.root.CFrame.Position, os.clock()) * (1 - share * 0.5) else nil
		end
		if player == me and Sound then -- a low hum, and the music slows down with the steps
			Sound.play("stroll.hum", { at = w.root.CFrame.Position, seconds = 1 })
			Sound.level("stroll.hum", share * (0.35 + 0.65 * w.might), 0.94 + 0.12 * w.might)
			if Sound.slow and w.on then
				Sound.slow(0.85)
			end
		end
	end
end

function Stroll.start()
	Robes, Pose, Sound = Try.load(script.Parent, "Robes"), Try.load(script.Parent, "Pose"), Try.load(script.Parent, "Sound")
	Stage, Library = Try.load(script.Parent, "Stage"), Try.load(script.Parent, "Library")
	local looks = Shared:FindFirstChild("Looks")
	pockets = Try.load(looks and looks:FindFirstChild("Robes"), "pockets")
	local Input: any = Try.load(script.Parent, "Input")
	if Input then
		Input.on("press", function(slot: string)
			-- a click is an attack only where there is somebody to hit
			if slot == "dodge" or (Run.phase == "fight" or Run.phase == "gate") then
				Stroll.stop()
			end
		end)
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, taken: boolean)
		if not taken and KEYS[input.KeyCode] then
			Stroll.toggle()
		end
	end)
	Players.PlayerRemoving:Connect(forget)
	RunService.Stepped:Connect(joints)
	Painter.each(0, step)
end

return Stroll
