--!strict
-- What a player wears and does with their body: the book that floats at their side, the beasts that follow,
-- and the arm that points when they cast. Works for everybody in the server from the attributes on the Player.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Try = require(Shared.Util.Try)
local Types = require(Shared.Types)
local Joints = require(script.Parent.Joints)
local Plain = require(script.Parent.Plain)
local Tempo = require(script.Parent.Tempo)

-- An attack that carries the beast with it: where it is comes from the effect's own `move`.
export type Act = { fx: string, at: number, c: any, last: CFrame?, left: number? }
type Pet = { id: string, bond: number, side: Vector3, rig: any, at: CFrame, shown: CFrame?, clip: string, act: Act?, fight: number, c: any, small: number, big: number, size: number, slow: boolean? }
type Style = { right: number, left: number, out: number, turn: number, lean: number, time: number, push: number }
type Body = {
	player: Player, root: BasePart?, joints: { [string]: Joints.Joint }, jointsAt: number,
	book: any, bookId: string, tier: number, bookAt: CFrame, bookSide: number, bookX: number, bookHop: number, bookEye: Vector3,
	pets: { Pet? }, castAt: number, castTo: Vector3?, style: Style,
}

local FAR = 160 -- studs beyond which others are not dressed
local LOST = 80 -- a beast this far behind, after a jump to another place, is set down beside its player at once
-- The open book floats at chest height, a little in front and beside the arm: small, below the enemies, pages to the reader.
-- For its own reader it keeps its place on the screen instead: `side` studs beside the body as the camera sees it, whatever way
-- player and camera turn, so it is never hidden behind the robe. Seen from far away it is a little larger (scale to far).
local BOOK = { scale = 0.42, far = 0.64, at = Vector3.new(-3.2, 1.05, -1.9), side = 3.7, high = 1.4, ahead = 1.0, reach = 1.4 }
local TILT = 11 -- degrees the books lean back by themselves, in their own idle
-- Beasts trot behind, one on each side, about half as tall as the player. Among the enemies they grow.
local PET = { tall = 2.7, big = 0.85, at = Vector3.new(4.6, 0, 2.6) }
-- How tall a beast rises for its blows, in studs, by its rank. The player is 5.5, a knight as well, the last boss of a level
-- about 13. The thumbnails show them like this. While it circles it stands between this and its size beside the player.
local TALL: { [string]: number } = { F = 8, E = 9.7, D = 11.4, C = 13.1, B = 14.9, A = 16.6, S = 18.3, SS = 20, DEVIL = 21 }
local WIDE = 17 -- one with wide wings stays lower: further than this from its middle nothing of it reaches, or it hides the enemies
local PACE = 0.45 -- how fast its walk goes while its player is on the aura walk (Controllers/Stroll)
local DEVIL = Vector3.new(5.5, 0, 3.5) -- devils are taller than the player and look over the shoulder

-- What the caster's body does: degrees each arm lifts and opens, the turn and lean of the chest, seconds, and how far the book darts.
local STYLE: { [string]: Style } = {
	quick1 = { right = 100, left = 0, out = 8, turn = 16, lean = -5, time = 0.32, push = 1 },
	quick2 = { right = 0, left = 100, out = 8, turn = -16, lean = -5, time = 0.32, push = 1 },
	heavy = { right = 115, left = 115, out = 14, turn = 0, lean = -13, time = 0.6, push = 2 },
	skill = { right = 105, left = 70, out = 20, turn = 10, lean = -8, time = 0.6, push = 1.4 },
	call = { right = 165, left = 165, out = 26, turn = 0, lean = 12, time = 1.3, push = 0 },
}

local Pose = {}
local bodies: { [Player]: Body } = {}
local Rigs: any, Fx: any, Bond: any, Forms: any = nil, nil, nil, nil
local me = Players.LocalPlayer
Pose.nearest = nil :: ((Vector3) -> Vector3?)? -- RunView tells where the nearest enemy is
Pose.times = {} :: { [Player]: number } -- a giant beast: how many times its usual size
Pose.calm = {} :: { [Player]: number } -- on the aura walk, 0 to 1: the hands stay where they are and the beast paces half a step behind
Pose.onCast = nil :: ((Player, string) -> ())? -- a spell leaves the hands: who, and which of the styles above

local function swing(b: Body, style: string, to: Vector3?)
	b.style, b.castAt, b.castTo = STYLE[style], Tempo.clock(), to
	if Pose.onCast then
		Pose.onCast(b.player, style)
	end
end

-- a word written on the Player by the server, "" if there is none
local function word(player: Player, name: string): string
	local value = player:GetAttribute(name)
	return if type(value) == "string" then value else ""
end

local function level(player: Player, name: string): number
	local value = player:GetAttribute(name)
	return if type(value) == "number" then value else 0
end

local function tierOf(bookLevel: number): number
	return math.clamp(bookLevel // 5, 0, 4)
end

-- A devil has two bodies, one for peace and one for the fight. Controllers/Forms has both behind one rig.
local function spawn(kind: string, id: string, options: any): any
	if kind == "Beasts" and Forms and Forms.has(id) then
		return Forms.rig(options.player, id, options)
	elseif Rigs then
		local ok, rig = pcall(Rigs.spawn, kind, id, options)
		if ok and rig then
			return rig
		end
	end
	return Plain.rig(if kind == "Beasts" then "pet" else "book", id, options.at)
end

local function body(player: Player): Body
	local b = bodies[player]
	if b then
		return b
	end
	local fresh: Body = {
		player = player, root = nil, joints = {}, jointsAt = 0, book = nil, bookId = "", tier = 0, bookAt = CFrame.new(), bookSide = -1, bookX = -1, bookHop = 0, bookEye = Vector3.zero,
		pets = {}, castAt = -10, castTo = nil, style = STYLE.quick1,
	}
	bodies[player] = fresh
	return fresh
end

local function forget(player: Player)
	local b = bodies[player]
	if b then
		if b.book then
			b.book:Destroy()
		end
		for _, pet in b.pets do
			if pet then
				pet.rig:Destroy()
			end
		end
		bodies[player] = nil
	end
end

-- ───────────────────────── what others ask ─────────────────────────

function Pose.where(player: Player?): Vector3?
	local character = player and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.CFrame.Position else nil
end

-- The colours of what a player attacks with: "book", "beast" or "second".
function Pose.color(player: Player, source: string): Types.Element
	local beast = Content.beast[word(player, if source == "second" then "Second" else "Beast")]
	local book = Content.book[word(player, "Book")]
	if source ~= "book" and beast then
		return Content.magic(beast)
	end
	return if book then Content.magic(book) else Content.element.ink
end

-- The place an attack leaves from.
function Pose.from(player: Player, source: string, name: string?): CFrame
	local b = bodies[player]
	if b and source ~= "book" then
		local pet = b.pets[if source == "second" then 2 else 1]
		if pet then
			local ok, at = pcall(function()
				return pet.rig:socket(name or "Mouth")
			end)
			return if ok and at then at else pet.at * CFrame.new(0, 3, -1.5)
		end
	end
	if b and b.root then
		-- the pages look at the reader, but magic flies the way the player looks
		return if b.book then b.root.CFrame.Rotation + b.bookAt.Position else b.root.CFrame * CFrame.new(1, 0.6, -1.4)
	end
	local at = Pose.where(player)
	return if at then CFrame.new(at) else CFrame.new()
end

function Pose.info(player: Player): any
	local b = bodies[player]
	local pet, second = b and b.pets[1], b and b.pets[2]
	return {
		beast = if pet then pet.id else nil, rig = if pet then pet.rig else nil, bookRig = if b then b.book else nil,
		second = if second then second.id else nil, secondRig = if second then second.rig else nil,
		book = word(player, "Book"), tier = tierOf(level(player, "BookLevel")),
		star = level(player, "BeastStar"), bond = level(player, "Bond"), aspect = word(player, "Aspect"),
	}
end

local CLIP = { basic = "basic", skill1 = "skill1", skill2 = "skill2", burst = "burst" }

-- The effect files may say where a beast stands during an attack, or between attacks.
local function moveOf(fx: string, t: number, c: any): CFrame?
	local has = Fx ~= nil and type(Fx.move) == "function"
	return if has then Fx.move(fx, t, c) else nil
end

-- Where a beast stands while its attack moves it, then a short way back to its usual place. The second result
-- is false once it is over.
function Pose.follow(act: Act, usual: CFrame): (CFrame, boolean)
	local now = Tempo.clock()
	act.c.home = usual
	local at = if act.left then nil else moveOf(act.fx, now - act.at, act.c)
	if at then
		act.last = at
		return at, true
	elseif act.last then
		local left = act.left or now
		act.left = left
		local x = (now - left) / 0.25
		return act.last:Lerp(usual, Ease.smooth(math.min(x, 1))), x < 1
	end
	return usual, false
end

function Pose.cast(player: Player, source: string, attack: Types.Attack, c: any)
	local b = bodies[player]
	if not b then
		return
	end
	local clip: string = (CLIP :: any)[string.match(attack.id, "%.(%w+)$") or ""] or "basic"
	local ultimate = clip == "burst" or string.find(attack.id, "%.ultimate$") ~= nil
	if source == "book" then
		local step = c.step or 1
		swing(b, if ultimate then "call" elseif clip ~= "basic" then "skill" elseif step == 3 then "heavy" elseif step == 2 then "quick2" else "quick1", c.to)
		if b.book then
			b.book:play(clip, { hit = c.hit, mirror = step == 2, power = if step == 3 then 1.5 else 1 })
		end
	else
		local pet = b.pets[if source == "second" then 2 else 1]
		if pet then
			pet.rig:play(attack.clip or "attack", { hit = c.hit })
			c.start = pet.shown or pet.at -- where it really stands. c.root is the player
			c.home = c.start
			pet.act = { fx = attack.fx or attack.id, at = Tempo.clock(), c = c }
		end
		if ultimate then
			swing(b, "call", c.to)
		end
	end
end

function Pose.hurt(player: Player)
	local character = player.Character
	if character then
		local glow = Instance.new("Highlight")
		glow.FillColor = Color3.fromHex("FF5A3C")
		glow.FillTransparency, glow.OutlineTransparency = 0.45, 1
		glow.Parent = character
		task.delay(0.12, function()
			glow:Destroy()
		end)
	end
end

-- Lies down for the seconds a fall takes.
function Pose.fall(player: Player, down: boolean)
	local character = player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if human and player == me then
		human.PlatformStand = down
		human.AutoRotate = not down
		if not down then
			human:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end
end

-- ───────────────────────── every frame ─────────────────────────

-- Its size beside the player, and in a blow.
local function petScale(id: string, rank: string?): (number, number)
	local rigs: any = Rigs
	local ok, sheet = pcall(function(): any
		return rigs.sheet("Beasts", id)
	end)
	if not ok or not sheet then
		return 0.5, PET.big
	end
	local small = sheet.info.side or math.min(1, PET.tall / sheet.height)
	local tall = TALL[rank or ""]
	return small, math.max(small, if tall then math.min(tall / sheet.height, WIDE / sheet.radius) else PET.big)
end

-- The moment a bond reaches its next stage. The effect files may have a scene for it.
local function bonded(player: Player, id: string, stage: number)
	if Bond and type(Bond.play) == "function" then
		task.spawn(Bond.play, player, id, stage)
	end
end

local function dress(b: Body, near: boolean)
	local player, root = b.player, b.root :: BasePart
	local want = if near then word(player, "Book") else ""
	local tier = tierOf(level(player, "BookLevel"))
	if want ~= b.bookId or (want ~= "" and tier ~= b.tier) then
		if b.book then
			b.book:Destroy()
			b.book = nil
		end
		b.bookId, b.tier = want, tier
		if want ~= "" then
			b.bookAt = root.CFrame * CFrame.new(BOOK.at)
			b.book = spawn("Grimoires", want, { at = b.bookAt, tier = tier, detail = if player == me then 3 else 1, colour = 1, scale = if player == me then BOOK.scale else 0.5 })
		end
	end
	for i = 1, 2 do
		local id = if near then word(player, if i == 1 then "Beast" else "Second") else ""
		local bond = if i == 1 then level(player, "Bond") else 0
		local pet = b.pets[i]
		-- a new stage waits while the great one of an ultimate stands in for it, or there would be two
		if (if pet then pet.id else "") ~= id or (pet and pet.bond ~= bond and (pet.rig :: any).shown ~= false) then
			local grown = pet ~= nil and pet.id == id and bond > pet.bond
			if pet then
				pet.rig:Destroy()
				b.pets[i] = nil
			end
			local beast: any = Content.beast[id]
			if beast then
				local side = if beast.rank then DEVIL else PET.at
				local at = if grown and pet then pet.at else root.CFrame * CFrame.new(if i == 1 then side.X else -side.X, -3, side.Z)
				local small, big = petScale(id, beast.rank)
				local rig = spawn("Beasts", id, { at = at, detail = if player == me then 2 else 1, colour = 1, scale = small, tier = bond, player = player })
				b.pets[i] = { id = id, bond = bond, side = side, at = at, shown = nil, clip = "idle", act = nil, fight = 0, c = nil, rig = rig, small = small, big = big, size = small }
				if grown then
					bonded(player, id, bond)
				end
			end
		end
	end
end

-- What a beast needs to know to move by itself between attacks.
local function fightFacts(b: Body, pet: Pet): any
	local c = pet.c
	if not c then
		c = { seed = b.player.UserId % 1000, mine = b.player == me }
		function c.target(): Vector3
			local home = c.home.Position
			local near = if Pose.nearest and b.player == me then Pose.nearest(home) else nil
			return near or b.castTo or home + c.home.LookVector * 14
		end
		pet.c = c
	end
	return c
end

-- Walks a beast to its place beside the player.
local function heel(b: Body, pet: Pet, i: number, frame: CFrame, dt: number, now: number): (CFrame, boolean)
	local far = if i == 1 then 1 + ((Pose.times[b.player] or 1) - 1) * 0.8 else 1
	local rig: any = pet.rig
	local side = Vector3.new(if i == 1 then pet.side.X * far else -pet.side.X, 0, if far > 1 then -5 else pet.side.Z) -- a giant walks ahead, not in the camera
	local spotOf = rig.spot :: any
	if spotOf then
		side = (spotOf :: any)(rig) -- one with two forms says itself where it stands
	end
	local calm = Pose.calm[b.player]
	if calm and far == 1 then
		side = side:Lerp(Vector3.new(side.X * 0.86, side.Y, side.Z + 1.8), calm)
	end
	local spot = frame * side
	local goal = Vector3.new(spot.X, frame.Position.Y - 3, spot.Z)
	local gap = goal - pet.at.Position
	if gap.Magnitude > LOST then
		return frame.Rotation + goal, false
	end
	local speed = math.min(gap.Magnitude * 5, 46)
	local step = if gap.Magnitude > 0.6 then gap.Unit * math.min(speed * dt, gap.Magnitude) else Vector3.zero
	local pos = pet.at.Position + step
	local look = if b.castTo and now - b.castAt < 1.5 then b.castTo - pos else frame.LookVector
	local away = Vector3.new(look.X, 0, look.Z)
	local goalFrame = if away.Magnitude > 0.1 then CFrame.lookAt(pos, pos + away) else pet.at.Rotation + pos
	return CFrame.new(pos) * pet.at.Rotation:Lerp(goalFrame.Rotation, 1 - math.exp(-8 * dt)), step.Magnitude > 2 * dt
end

-- Small beside the player, bigger while it circles among the enemies, biggest while it strikes.
local function swell(pet: Pet, dt: number, times: number)
	local k = if pet.act then 1 else Ease.smooth(pet.fight) * 0.6
	local goal = (pet.small + (pet.big - pet.small) * k) * times
	pet.size += (goal - pet.size) * (1 - math.exp(-9 * dt))
	if math.abs(pet.size - goal) < 0.01 then
		pet.size = goal
	end
	local rig: any = pet.rig
	local shown: number? = rig.scale -- stand-ins have none
	if shown and (math.abs(pet.size - shown) > 0.03 or (pet.size == goal and shown ~= goal)) then
		rig:resize(pet.size)
	end
end

-- Some beasts roll or swing instead of walking while they fight. Their effect file names the clip.
local function ownStep(id: string): string
	local fx: any = Fx
	local entry = if fx then fx.entry(id .. ".fight") else nil
	return if entry and entry.clip then entry.clip else "walk"
end

local function carryPet(b: Body, pet: Pet, i: number, frame: CFrame, dt: number, now: number)
	local at, moving = heel(b, pet, i, frame, dt, now)
	pet.at = at
	-- between attacks a beast may circle and feint in its own way, as long as its player is fighting
	local fighting = now - b.castAt < 3
	pet.fight = math.clamp(pet.fight + (if fighting then dt else -dt) / 0.4, 0, 1)
	if pet.fight > 0 then
		local c = fightFacts(b, pet)
		c.home = at
		local own = moveOf(pet.id .. ".fight", now, c)
		if own then
			moving = moving or (own.Position - (c.last or own.Position)).Magnitude > 2 * dt
			c.last = own.Position
			at = at:Lerp(own, Ease.smooth(pet.fight))
		end
	end
	if pet.act then
		local place, more = Pose.follow(pet.act, at)
		at = place
		if not more then
			pet.act = nil
		end
	end
	local clip = if not moving then "idle" elseif pet.fight > 0.2 then ownStep(pet.id) else "walk"
	local slow = clip == "walk" and (Pose.calm[b.player] or 0) > 0.5
	if clip ~= pet.clip or slow ~= (pet.slow == true) then
		pet.clip, pet.slow = clip, slow
		pet.rig:play(clip, if slow then { speed = PACE } else nil)
	end
	swell(pet, dt, if i == 1 then Pose.times[b.player] or 1 else 1)
	pet.shown = at
	pet.rig:move(at)
end

-- Beside the arm and a little in front. It darts at the enemy with every spell, rises for the big one, and always
-- shows its pages to whoever reads it: the camera for our own book, the player for everybody else's.
local function carryBook(b: Body, frame: CFrame, dt: number, now: number)
	local style = b.style
	local out = Ease.bump(math.clamp((now - b.castAt) / (style.time * 1.4), 0, 1)) * style.push * BOOK.reach
	local rise = if style.push == 0 then Ease.bump(math.clamp((now - b.castAt) / 1.6, 0, 1)) * 1.6 else 0
	local sway = Vector3.new(math.sin(now * 1.3) * 0.12, math.sin(now * 2.1) * 0.16, 0)
	local camera = Workspace.CurrentCamera
	local at: Vector3, reader: Vector3
	local quick = false
	if b.player == me and camera then
		reader = camera.CFrame.Position
		local right = camera.CFrame.RightVector * Vector3.new(1, 0, 1)
		right = if right.Magnitude > 0.01 then right.Unit else frame.RightVector
		-- it stays on the side the player turns their back to, so what they run at is never behind the pages
		local front = frame.LookVector * Vector3.new(1, 0, 1)
		local turned = front:Dot(right)
		if math.abs(turned) > 0.62 and math.sign(turned) == math.sign(b.bookSide) and now > b.bookHop then
			b.bookSide, b.bookHop = -math.sign(turned), now + 2.5
		end
		b.bookX += (b.bookSide - b.bookX) * (1 - math.exp(-5 * dt))
		local hop = 2.6 * (1 - math.min(1, b.bookX * b.bookX)) -- it changes sides over the head
		at = frame.Position + right * (b.bookX * BOOK.side + sway.X) + (front - right * turned) * BOOK.ahead
			+ frame.LookVector * out + Vector3.new(0, BOOK.high + sway.Y + rise + hop, 0)
		quick = (reader - b.bookEye).Magnitude > 9 -- the picture was cut: no flying across the screen
		b.bookEye = reader
		b.book:resize(BOOK.scale + (BOOK.far - BOOK.scale) * Ease.smooth(math.clamp(((reader - at).Magnitude - 11) / 15, 0, 1)))
	else
		local side = if style.left > style.right then out * 0.9 else 0 -- the left hand sends it past the front
		at = frame * (BOOK.at + sway + Vector3.new(side, rise, -out))
		reader = frame * Vector3.new(0, 3, 9)
	end
	local toward = reader - at
	local flat = Vector3.new(toward.X, 0, toward.Z)
	if flat.Magnitude < 0.5 then
		flat = -frame.LookVector
	end
	-- square to the eye: as far up or down as the eye is, less what the book leans by itself
	local lean = math.clamp(math.atan2(toward.Y, flat.Magnitude), -0.7, 1.05) - math.rad(TILT + math.sin(now * 1.7) * 2)
	-- on a skill or a burst it whips once all the way round, on plain spells the pages stay with the reader
	local whirl = if style == STYLE.skill or style == STYLE.call then Ease.outCubic(math.clamp((now - b.castAt) / 0.6, 0, 1)) * math.pi * 2 else 0
	local goal = CFrame.lookAt(at, at + flat) * CFrame.Angles(0, whirl, 0) * CFrame.Angles(lean, 0, math.sin(now * 1.3) * 0.05)
	b.bookAt = if quick then goal else b.bookAt:Lerp(goal, 1 - math.exp(-16 * dt))
	b.book:move(b.bookAt)
end

local function carry(b: Body, dt: number, now: number)
	local root = b.root :: BasePart
	local frame = root.CFrame
	if b.book then
		carryBook(b, frame, dt, now)
	end
	for i, pet in b.pets do
		if pet then
			carryPet(b, pet, i, frame, dt, now)
		end
	end
end

local function frameStep(real: number)
	local dt = real * Tempo.rate
	local now = Tempo.clock()
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for _, player in Players:GetPlayers() do
		local b = body(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			if root ~= b.root then
				b.root = root
				b.joints = Joints.of(character :: Model)
			end
			dress(b, player == me or (root.CFrame.Position - eye).Magnitude < FAR)
			carry(b, dt, now)
		end
	end
end

-- The caster's arms and chest follow the spell, after the walk animation has been worked out.
local function castStep()
	local now = Tempo.clock()
	for _, b in bodies do
		local style, joints = b.style, b.joints
		local x = (now - b.castAt) / style.time
		if x >= 0 and x < 1 and not Pose.calm[b.player] then
			local up = Ease.outQuad(Ease.at(x, 0, 0.25)) * (1 - Ease.smooth(Ease.at(x, 0.5, 1)))
			if not joints.RightShoulder and now > b.jointsAt and b.root and b.root.Parent then -- the body came over the wire bit by bit
				b.joints, b.jointsAt = Joints.of(b.root.Parent), now + 1
				joints = b.joints
			end
			if style.right > 0 then
				Joints.pose(joints.RightShoulder, CFrame.Angles(math.rad(style.right), 0, math.rad(style.out)), up)
			end
			if style.left > 0 then
				Joints.pose(joints.LeftShoulder, CFrame.Angles(math.rad(style.left), 0, math.rad(-style.out)), up)
			end
			Joints.add(joints.Waist, CFrame.Angles(math.rad(style.lean) * up, math.rad(style.turn) * up, 0))
		end
	end
end

function Pose.start()
	Rigs, Fx = Try.load(script.Parent, "Rigs"), Try.load(script.Parent.Parent, "Fx")
	Bond = Try.load(script.Parent.Parent:FindFirstChild("Fx"), "Bond")
	Forms = Try.load(script.Parent, "Forms")
	RunService.RenderStepped:Connect(frameStep)
	RunService.Stepped:Connect(castStep)
	Players.PlayerRemoving:Connect(forget)
end

return Pose
