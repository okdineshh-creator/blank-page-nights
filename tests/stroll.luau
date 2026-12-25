--!nocheck
-- The aura walk (Kit/Stroll, Controllers/Stroll, Controllers/Joints): real joints of every kind Roblox builds bodies from, bodies
-- of any size, hands that end in the pockets, soles on the ground, everything that ends it, others who do it, what stays
-- behind and what it costs.
-- Usage: tools/bin/lune run tests/stroll
local roblox = require("@lune/roblox")
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local check, done = Harness.checks("stroll")

local sim = Harness.server()
local V3, CF, Enum = sim.env.Vector3, sim.env.CFrame, sim.env.Enum
local me, friend = sim:join("Tester", 101), sim:join("Friend", 102)
sim:run(0.5)
local get = Harness.client(sim, me)
local Stroll, Pose, Robes, Run, Joints, Sound = get("Stroll"), get("Pose"), get("Robes"), get("RunView"), get("Joints"), get("Sound")
local Walk = sim:need("ReplicatedStorage/Shared/Kit/Stroll")
local space = sim.env.workspace

-- ───────────────────────── bodies with real joints ─────────────────────────

-- limb, what carries it, the joint, where it sits in each of the two, and the size of the limb
local NEW = {
	{ "LowerTorso", "HumanoidRootPart", "Root", { 0, -1, 0 }, { 0, -0.2, 0 }, { 2, 0.4, 1 } }, { "UpperTorso", "LowerTorso", "Waist", { 0, 0.2, 0 }, { 0, -0.8, 0 }, { 2, 1.6, 1 } },
	{ "Head", "UpperTorso", "Neck", { 0, 0.8, 0 }, { 0, -0.6, 0 }, { 1.2, 1.2, 1.2 } },
}
for side, s in { Right = 1, Left = -1 } do
	for _, row in {
		{ "UpperArm", "UpperTorso", "Shoulder", { s, 0.56, 0 }, { -s * 0.5, 0.39, 0 }, { 1, 1.17, 1 } }, { "LowerArm", side .. "UpperArm", "Elbow", { 0, -0.33, 0 }, { 0, 0.26, 0 }, { 1, 1.05, 1 } },
		{ "Hand", side .. "LowerArm", "Wrist", { 0, -0.5, 0 }, { 0, 0.125, 0 }, { 1, 0.3, 1 } }, { "UpperLeg", "LowerTorso", "Hip", { s * 0.5, -0.2, 0 }, { 0, 0.42, 0 }, { 1, 1.22, 1 } },
		{ "LowerLeg", side .. "UpperLeg", "Knee", { 0, -0.4, 0 }, { 0, 0.38, 0 }, { 1, 1.19, 1 } }, { "Foot", side .. "LowerLeg", "Ankle", { 0, -0.55, 0 }, { 0, 0.1, 0 }, { 1, 0.3, 1 } },
	} do
		table.insert(NEW, { side .. row[1], row[2], side .. row[3], row[4], row[5], row[6] })
	end
end
local FACE, RIGHT, LEFT = CF.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0), CF.new(0, 0, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0), CF.new(0, 0, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0)
local OLD = { -- the numbers of Roblox's blocky old body, with its turned joints
	{ "Torso", "HumanoidRootPart", "RootJoint", { 0, 0, 0 }, { 0, 0, 0 }, { 2, 2, 1 }, FACE }, { "Head", "Torso", "Neck", { 0, 1, 0 }, { 0, -0.5, 0 }, { 2, 1, 1 }, FACE },
	{ "Right Arm", "Torso", "Right Shoulder", { 1, 0.5, 0 }, { -0.5, 0.5, 0 }, { 1, 2, 1 }, RIGHT }, { "Left Arm", "Torso", "Left Shoulder", { -1, 0.5, 0 }, { 0.5, 0.5, 0 }, { 1, 2, 1 }, LEFT },
	{ "Right Leg", "Torso", "Right Hip", { 1, -1, 0 }, { 0.5, 1, 0 }, { 1, 2, 1 }, RIGHT }, { "Left Leg", "Torso", "Left Hip", { -1, -1, 0 }, { -0.5, 1, 0 }, { 1, 2, 1 }, LEFT },
}

local function new(class, name, parent)
	local item = roblox.Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end

local SWING = CF.Angles(0.5, 0.1, 0) -- what Roblox's own animation does with every joint
-- Puts a player into a body: kind is motor, constraint, swapped (built the wrong way round) or old, size stretches it.
local built = {}
local function dressed(player, kind, size)
	local from = player.Character.HumanoidRootPart.CFrame
	player:LoadCharacter()
	local model, rows = player.Character, {}
	local human, root = model:FindFirstChildOfClass("Humanoid"), model.HumanoidRootPart
	human.Health, human.Sit, human.WalkSpeed, human.MoveDirection = 100, false, 20, V3.zero
	for _, item in model:GetChildren() do
		if item.ClassName == "Part" and item ~= root then
			item:Destroy()
		end
	end
	root.Size = V3.new(2, 2, 1) * size
	for _, row in if kind == "old" then OLD else NEW do
		local part = new("Part", row[1], model)
		part.Size, part.LocalTransparencyModifier = V3.new(table.unpack(row[6])) * size, 0
		local carrier = model[row[2]]
		local at, limb = CF.new(V3.new(table.unpack(row[4])) * size) * (row[7] or CF.new()), CF.new(V3.new(table.unpack(row[5])) * size) * (row[7] or CF.new())
		local item
		if kind == "motor" or kind == "old" then
			item = new("Motor6D", row[3], part)
			item.Part0, item.Part1, item.C0, item.C1 = carrier, part, at, limb
		else
			local a, b = new("Attachment", row[3] .. "RigAttachment", carrier), new("Attachment", row[3] .. "RigAttachment", part)
			a.CFrame, b.CFrame = at, limb
			item = new("AnimationConstraint", row[3], part)
			local ball = new("BallSocketConstraint", row[3] .. "Ball", part)
			item.Attachment0, item.Attachment1 = if kind == "swapped" then b else a, if kind == "swapped" then a else b
			ball.Attachment0, ball.Attachment1 = a, b
		end
		item.Transform = SWING
		table.insert(rows, { part = part, carrier = carrier, at = at, limb = limb, item = item, back = kind == "swapped" })
	end
	built[player] = { rows = rows, model = model }
	local leg = if kind == "old" then 3 else 3 * size.Y -- from the middle of the root to the sole at rest
	human.HipHeight = if kind == "old" then 0 else leg - root.Size.Y / 2
	root.CFrame = CF.new(from.X, leg, from.Z)
	return leg
end

-- Roblox's part: the joints carry the limbs, then the next animation writes over every joint.
sim.limbs = function()
	for player, body in built do
		if player.Parent and player.Character == body.model then
			for _, row in body.rows do
				local turn = row.item.Transform
				row.part.CFrame = row.carrier.CFrame * row.at * (if row.back then turn:Inverse() else turn) * row.limb:Inverse()
				row.item.Transform = SWING
			end
		end
	end
end
for _, player in { me, friend } do
	dressed(player, "motor", V3.new(1, 1, 1))
end

local function root(player)
	return player.Character.HumanoidRootPart
end
local function watch()
	local at = root(me).CFrame.Position
	space.CurrentCamera.CFrame = CF.lookAt(at + V3.new(6, 7, 14), at)
end
local function press(key)
	Sim.signalOf(sim.game:GetService("UserInputService"), "InputBegan"):Fire({ KeyCode = key, UserInputType = roblox.Enum.UserInputType.Keyboard }, false)
end
local function pieces(player) -- painted things around somebody
	local n, at = 0, root(player).CFrame.Position
	for _, home in space:GetChildren() do
		if home.Name == "Painted" then
			for _, item in home:GetChildren() do
				if item:IsA("BasePart") and (item.CFrame.Position - at).Magnitude < 9 then
					n += 1
				end
			end
		end
	end
	return n
end
-- somebody walks straight on, frame by frame, as Roblox moves them
local function go(player, seconds, each)
	local human = player.Character:FindFirstChildOfClass("Humanoid")
	for _ = 1, math.floor(seconds * 30 + 0.5) do
		local at = root(player)
		at.CFrame *= CF.new(0, 0, -(if player == me then human.WalkSpeed else Walk.SPEED) / 30)
		watch()
		sim:run(1 / 30, 1 / 30)
		if each then
			each()
		end
	end
end
local heard = {}
local play = Sound.play
Sound.play = function(name, o)
	heard[name] = (heard[name] or 0) + 1
	return play(name, o)
end
watch()
sim:run(1)

-- ───────────────────────── on and off ─────────────────────────

local human = me.Character:FindFirstChildOfClass("Humanoid")
local usual = human.WalkSpeed
check("nobody walks like that by themselves", not Stroll.on and not Stroll.is(me) and Stroll.can())
local told = {}
local quiet = Stroll.changed(function(on)
	table.insert(told, on)
end)
press(Enum.KeyCode.V)
sim:run(1.2)
check("the key puts the hands into the pockets", Stroll.on and Stroll.is(me) and Stroll.of(me).up == 1)
check("the player goes slowly now", math.abs(human.WalkSpeed - Walk.SPEED) < 0.01 and usual > 12, human.WalkSpeed)
check("the server tells everybody", me:GetAttribute("Stroll") == true)
check("the breath is heard once", heard["stroll.on"] == 1, heard["stroll.on"])
check("the button hears of it", #told == 1 and told[1] == true)
press(Enum.KeyCode.V)
sim:run(1.2)
check("the same key takes them out again", not Stroll.on and not Stroll.is(me) and #told == 2 and told[2] == false)
check("and the player runs as before", human.WalkSpeed == usual, `{human.WalkSpeed}, not {usual}`)
check("the server forgets it", me:GetAttribute("Stroll") == nil)
quiet()

-- ───────────────────────── every body ─────────────────────────

local BODIES = {
	{ "motor", V3.new(1, 1, 1), "Roblox's plain body" }, { "constraint", V3.new(1, 1, 1), "the new kind of joint" }, { "swapped", V3.new(1, 1, 1), "joints built the other way round" },
	{ "constraint", V3.new(0.78, 1.28, 0.85), "a tall thin one" }, { "constraint", V3.new(1.25, 0.8, 1.2), "a short wide one" }, { "old", V3.new(1, 1, 1), "the blocky old body" },
}
for _, row in BODIES do
	local kind, size, name = table.unpack(row)
	local leg = dressed(me, kind, size)
	human = me.Character:FindFirstChildOfClass("Humanoid")
	sim:run(1.1)
	if kind == "constraint" then
		local _, body = Robes.measure(me.Character)
		check(`{name}: the robe knows how high chin and arms are`, math.abs(body.chin - 0.8 * size.Y) < 0.01 and math.abs(body.arms - 0.755 * size.Y) < 0.02, `{body.chin}, {body.arms}`)
	end
	Stroll.toggle()
	sim:run(0.8)
	local w = Stroll.of(me)
	local rig, limbs = w.rig, me.Character
	local old = kind == "old"
	local low, high, inside, chest, sway, steps = 9, -9, 0, 9, 0, heard["stroll.step"] or 0
	local before
	go(me, 3, function()
		-- the lower one of the two soles against the ground
		local sole = 9
		for _, foot in if old then { "Left Leg", "Right Leg" } else { "LeftFoot", "RightFoot" } do
			local part = limbs[foot]
			for x = -1, 1, 2 do
				for z = -1, 1, 2 do
					sole = math.min(sole, (part.CFrame * CF.new(x * part.Size.X / 2, -part.Size.Y / 2, z * part.Size.Z / 2)).Y)
				end
			end
		end
		low, high = math.min(low, sole), math.max(high, sole)
		-- the end of each sleeve, seen from the opening of its pocket
		for side, L in { Right = "R", Left = "L" } do
			local arm = if old then limbs[side .. " Arm"] else limbs[side .. "LowerArm"]
			local bone = rig.pose.world[rig.sheet.index["Pocket" .. L]]
			local at = bone:PointToObjectSpace((arm.CFrame * CF.new(0, -arm.Size.Y / 2, 0)).Position)
			inside = math.max(inside, at.Y, math.abs(at.Z) - 0.35)
		end
		local head = limbs.Head.CFrame
		chest = math.min(chest, head.UpVector.Y)
		local turned = limbs.Head.CFrame.Position - root(me).CFrame.Position
		if before then
			sway = math.max(sway, (turned - before).Magnitude)
		end
		before = turned
	end)
	print(`{name}: soles {string.format("%.2f to %.2f", low, high)}, sleeve over the rim {string.format("%.2f", inside)}, head upright {string.format("%.2f", chest)}, jump {string.format("%.3f", sway)}`)
	check(`{name}: the soles stay on the ground`, low > -0.16 * leg / 3 and high < 0.2 * leg / 3, `{low} to {high}`)
	check(`{name}: the sleeves end in the pockets`, inside < 0.12, inside)
	check(`{name}: the head stays up and nothing jumps`, chest > 0.9 and sway < 0.09, `{chest}, {sway}`)
	local made = (heard["stroll.step"] or 0) - steps
	check(`{name}: a step every half second`, math.abs(made - 3 / Walk.STEP) < 1.2, made)
	local hand = limbs:FindFirstChild("RightHand")
	check(`{name}: hands in a pocket are not seen`, old or hand.LocalTransparencyModifier == 1)
	check(`{name}: the pockets are`, rig.shown == true)
	Stroll.toggle()
	sim:run(3.2)
	check(`{name}: afterwards the hands are back and the animation has its joints`, (old or hand.LocalTransparencyModifier == 0) and Stroll.of(me) == nil and Robes.of(me).pose.wind == nil and Pose.calm[me] == nil)
end

-- the box around the upper body of many modern avatars reaches up the neck, so the head sits deeper than its upper edge
local Bodies = require("../tools/lune/bodies")(sim.env, sim:need("ReplicatedStorage/Shared/Kit"))
dressed(me, "constraint", V3.new(0.65, 1.1, 0.75))
for _, row in built[me].rows do
	if row.part.Name == "Head" then
		row.at = CF.new(0, 0.38, 0)
		row.carrier.NeckRigAttachment.CFrame = row.at
	end
end
sim:run(1.2)
do
	local _, body = Robes.measure(me.Character)
	local front, behind = Bodies.cover(Robes.of(me).sheet, body)
	check("a deep head: its face is free", math.abs(body.chin - 0.38) < 0.01 and front < 0.4 and behind < 0.62, string.format("chin %.2f, in front %.2f, behind %.2f", body.chin, front, behind))
end
dressed(me, "constraint", V3.new(1, 1, 1))
human = me.Character:FindFirstChildOfClass("Humanoid")
sim:run(1.2)

-- ───────────────────────── what ends it ─────────────────────────

local ENDS = {
	["a dash"] = { function()
		press(Enum.KeyCode.Space)
	end },
	["a fall"] = { function()
		Run.phase = "down"
	end, function()
		Run.phase = "hub"
	end },
	["a speed run"] = { function()
		Run.race = { wall = 1 }
	end, function()
		Run.race = nil
	end },
	["sitting down"] = { function()
		human.Sit = true
	end, function()
		human.Sit = false
	end },
	["dying"] = { function()
		human.Health = 0
	end, function()
		human.Health = 100
	end },
	["another model as body"] = { function()
		dressed(me, "motor", V3.new(1, 1, 1))
		human = me.Character:FindFirstChildOfClass("Humanoid")
	end },
}
for name, row in ENDS do
	Stroll.toggle()
	sim:run(0.6)
	local on = Stroll.on
	row[1]()
	sim:run(0.1)
	check(`{name} ends it`, on and not Stroll.on, `on {on}, then {Stroll.on}`)
	if row[2] then
		check(`{name}: no new one meanwhile`, name == "a dash" or not Stroll.can())
		row[2]()
	end
	sim:run(1.2)
	check(`{name}: the usual speed is back`, human.WalkSpeed == usual or name == "a speed run", human.WalkSpeed)
	human.WalkSpeed = usual
end
-- in a fight book and beast go on by themselves, an own blow ends the walk
Stroll.toggle()
sim:run(0.6)
Run.phase = "fight"
sim:run(0.3)
check("it goes on in a fight", Stroll.on)
get("Input").press("skill1")
sim:run(0.1)
check("until the player strikes", not Stroll.on)
Run.phase = "hub"
sim:run(1)
-- the cast does not pull the hands out while somebody walks like that
local arm = built[me].rows[4]
for _, row in built[me].rows do
	if row.part.Name == "RightUpperArm" then
		arm = row
	end
end

-- ───────────────────────── others, and what is left ─────────────────────────

sim:run(3)
root(friend).CFrame = root(me).CFrame * CF.new(40, 0, 0)
sim:run(0.2)
local base = pieces(friend)
friend:SetAttribute("Stroll", true)
go(friend, 2)
local w = Stroll.of(friend)
check("a friend's walk is seen here", w and w.up == 1 and w.walk > 0.9 and w.rig.shown)
check("with its aura", pieces(friend) > base + 10, `{base} then {pieces(friend)}`)
root(friend).CFrame = root(me).CFrame * CF.new(300, 0, 0)
sim:run(1)
check("but not from far away", not w.rig.shown)
root(friend).CFrame = root(me).CFrame * CF.new(9, 0, 0)
sim:run(0.5)
friend:SetAttribute("Stroll", nil)
sim:run(4)
check("it ends for a friend as well", Stroll.of(friend) == nil)
friend:SetAttribute("Stroll", true)
sim:run(1)
sim:leave(friend)
sim:run(1)
check("nothing stays of somebody who left", Stroll.of(friend) == nil)

-- the walk of a whole server
local crowd = {}
for i = 1, 19 do
	local one = sim:join(`Guest{i}`, 200 + i)
	table.insert(crowd, one)
end
sim:run(1)
local function cost()
	local from = os.clock()
	for _ = 1, 30 do
		for _, one in crowd do
			root(one).CFrame *= CF.new(0, 0, -Walk.SPEED / 30)
		end
		sim:run(1 / 30, 1 / 30)
	end
	return (os.clock() - from) / 30 * 1000
end
for i, one in crowd do
	root(one).CFrame = root(me).CFrame * CF.new((i - 10) * 5, 0, 10 + i % 3 * 6)
end
local quietly = cost()
for _, one in crowd do
	one:SetAttribute("Stroll", true)
end
sim:run(1)
local together = cost()
print(string.format("nineteen others at once: %.1f ms a frame, without it %.1f; %d pieces around one of them", together, quietly, pieces(crowd[10])))
check("a whole server may do it", together - quietly < 40, together - quietly)
for _, one in crowd do
	one:SetAttribute("Stroll", nil)
end
sim:run(4)
local after = 0
for _, one in crowd do
	after += if Stroll.of(one) then 1 else 0
end
check("and stop again", after == 0, after)

-- ───────────── Roblox lets the animations of somebody far away rest ─────────────

for _, kind in { "motor", "constraint" } do
	dressed(crowd[1], kind, V3.one)
	local waist, lean = Joints.of(crowd[1].Character).Waist, CF.Angles(-0.2, 0.1, 0)
	waist.item.Transform = SWING
	for _ = 1, 10 do
		Joints.add(waist, lean)
	end
	check(`{kind}: a turn on top of a resting animation stays one turn`, waist.item.Transform:FuzzyEq(SWING * lean, 1e-4))
	waist.item.Transform = CF.new()
	Joints.add(waist, lean)
	check(`{kind}: and it follows the animation again`, waist.item.Transform:FuzzyEq(lean, 1e-4))
end

check("no errors", #sim.errors == 0, sim.errors[1])
done()
