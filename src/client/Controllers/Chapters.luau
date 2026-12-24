--!strict
-- The Lost Chapters on a phone: a second grimoire at every player's side and its spells, beasts that grow into giants,
-- red ink around the feet, and the moment a chapter opens. The server decides all of it, this file only shows it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Rules = require(Shared.Rules.Chapters)
local Try = require(Shared.Util.Try)
local Types = require(Shared.Types)
local Casting = require(script.Parent.Casting)
local Painter = require(script.Parent.Painter)
local Pose: any = require(script.Parent.Pose)
local Run: any = require(script.Parent.RunView)
local State = require(script.Parent.State)

type Twin = { id: string, rig: any, at: CFrame, castAt: number }
type Giant = { til: number, since: number } -- server time it ends, os.clock it began

local Chapters = {}

-- The first book floats at the left arm, the second one at the right, a little higher.
local TWIN = { scale = 0.42, at = Vector3.new(2.7, 0.9, -1.7), tip = 22, reach = 1.4 }
local FAR = 120 -- studs beyond which others wear nothing of this
local DARK, RED = Color3.fromHex("3D0A14"), Color3.fromHex("C3202F")
local TAU = 2 * math.pi

local me = Players.LocalPlayer
local twins: { [Player]: Twin } = {}
local giants: { [Player]: Giant } = {}
local curses: { [Player]: number } = {}
local Rigs: any, Fx: any, Sound: any = nil, nil, nil
local ink: any, brush: any = nil, nil -- the layer red ink is drawn on
local blows = 0

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function floorOf(player: Player): Vector3
	local root = rootOf(player)
	return if root then root.CFrame.Position - Vector3.new(0, 3, 0) else Vector3.zero
end

local function sound(name: string, at: Vector3, heavy: boolean?)
	if Sound then
		Sound.play(name, { at = at, heavy = heavy })
	end
end

-- An effect that belongs to a place or a player, not to an attack.
local function show(id: string, player: Player, color: Types.Element?, target: (() -> Vector3)?, word: string?)
	local root = rootOf(player)
	if root and Fx then
		local at = floorOf(player)
		local frame = CFrame.new(at) * root.CFrame.Rotation
		local c = {
			attack = { id = id }, color = color or Pose.color(player, "book"), root = frame, from = frame, to = at, hit = 0, hits = {}, seed = player.UserId % 97,
			power = 1, mine = player == me, low = Painter.low, word = word, target = target or function()
				return floorOf(player)
			end,
		}
		Fx.play(id, c)
	end
end

-- ───────────── Twin Books ─────────────

local function carry(player: Player, twin: Twin, now: number, dt: number)
	local root = rootOf(player)
	if not root then
		return
	end
	local frame = root.CFrame
	local out = Ease.bump(math.clamp((now - twin.castAt) / 0.5, 0, 1)) * TWIN.reach
	local at = frame * (TWIN.at + Vector3.new(math.sin(now * 1.2 + 2) * 0.12, math.sin(now * 2 + 1) * 0.16, -out))
	local camera = Workspace.CurrentCamera
	local toward = (if player == me and camera then camera.CFrame.Position else frame * Vector3.new(0, 3, 9)) - at
	local flat = Vector3.new(toward.X, 0, toward.Z)
	if flat.Magnitude < 0.5 then
		flat = -frame.LookVector
	end
	local goal = CFrame.lookAt(at, at + flat) * CFrame.Angles(math.rad(TWIN.tip), 0, math.sin(now * 1.3 + 1) * 0.05)
	twin.at = twin.at:Lerp(goal, 1 - math.exp(-16 * dt))
	twin.rig:move(twin.at)
end

-- When a blow lands, in seconds from now.
local function due(e: any): number
	return math.clamp((e.hitAt or 0) - Workspace:GetServerTimeNow(), 0.05, 1.5)
end

local function twinStrikes(e: any)
	local twin, book = twins[me], Content.book[e.book]
	if not twin or not book or not Fx then
		return
	end
	blows += 1
	local attack, color, feet = Content.spellsOf(e.book).basic, Content.element[book.element], floorOf(me)
	local to, hit = Vector3.new(e.x, feet.Y, e.z), due(e)
	local c = Casting.of({
		attack = attack, color = color, stand = feet, to = to, hit = hit, seed = blows, step = if e.mix then 3 else blows % 2 + 1, big = true, mine = true, arena = Run.radius,
		socket = function(): CFrame
			return CFrame.lookAt(twin.at.Position, Vector3.new(e.x, twin.at.Position.Y, e.z))
		end,
	})
	twin.castAt = os.clock()
	twin.rig:play(if e.mix then "skill1" else "basic", { hit = hit })
	if e.mix then
		c.color, c.second, c.radius = Pose.color(me, "book"), color, e.radius
		function c.other(): CFrame
			return Pose.from(me, "book")
		end
		Fx.play("chapter.mix", c)
		sound(`{c.color.id}.burst`, to)
		sound(`{color.id}.burst`, to)
	else
		Fx.play(attack.fx or attack.id, c)
	end
end

-- ───────────── Colossus ─────────────

-- It grows in three jumps, like something waking up.
local function growth(seconds: number): number
	local sum = 0
	for i = 0, 2 do
		sum += Ease.outCubic(math.clamp((seconds / Rules.colossus.grow - i / 3) * 3.2, 0, 1)) / 3
	end
	return 1 + (Rules.colossus.size - 1) * sum
end

local function giantStrikes(e: any)
	local info = Pose.info(me)
	local beast = Content.beast[info.beast or ""]
	if not beast or not Fx then
		return
	end
	blows += 1
	local feet = floorOf(me)
	local to = Vector3.new(e.x, feet.Y, e.z)
	local c = Casting.of({
		attack = beast.special, color = Content.element[beast.element], stand = feet, to = to, hit = due(e), seed = blows, step = 3, big = true, mine = true, arena = Run.radius,
		socket = function(name: string?): CFrame
			return Pose.from(me, "beast", name)
		end,
	})
	c.radius = e.radius
	Pose.cast(me, "beast", beast.special, c)
	Fx.play("chapter.stomp", c)
	sound(`{beast.id}.cry`, to, true)
end

local function giantBegins(player: Player, til: number)
	giants[player] = { til = til, since = os.clock() }
	show("chapter.grow", player, Pose.color(player, "beast"), function()
		local info = Pose.info(player)
		local at = if info.rig then info.rig:socket(nil).Position else floorOf(player)
		return Vector3.new(at.X, floorOf(player).Y, at.Z)
	end)
	local info = Pose.info(player)
	if info.rig then
		info.rig:play("happy")
		sound(`{info.beast}.cry`, floorOf(player), true)
	end
end

local function giantEnds(player: Player)
	giants[player] = nil
	Pose.times[player] = nil
	show("chapter.shrink", player, Pose.color(player, "beast"))
end

-- ───────────── who wears what ─────────────

local function dress(player: Player, near: boolean)
	local id = if near then player:GetAttribute("Twin") else nil
	local twin = twins[player]
	if twin and twin.id ~= id then
		twin.rig:Destroy()
		twins[player] = nil
	end
	local root = rootOf(player)
	if type(id) == "string" and Content.book[id] and root and not twins[player] then
		local at = root.CFrame * CFrame.new(TWIN.at)
		local rig = Rigs.spawn("Grimoires", id, { at = at, tier = Pose.info(player).tier, detail = if player == me then 2 else 1, colour = 1, scale = TWIN.scale })
		twins[player] = { id = id, rig = rig, at = at, castAt = 0 }
	end
	local curse = if near then tonumber(player:GetAttribute("Curse")) or 0 else 0
	if curse > (curses[player] or 0) and curse > 0 then
		show("chapter.curse", player)
	end
	curses[player] = if curse > 0 then curse else nil
	local til = if near then tonumber(player:GetAttribute("Giant")) else nil
	local giant = giants[player]
	if giant and til ~= giant.til then
		giantEnds(player)
	elseif til and not giant then
		giantBegins(player, til)
	end
end

local function look(eye: Vector3)
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		dress(player, root ~= nil and (player == me or (root.CFrame.Position - eye).Magnitude < FAR))
	end
end

local function forget(player: Player)
	dress(player, false)
	twins[player], giants[player], curses[player], Pose.times[player] = nil, nil, nil, nil
end

-- One drop of red ink circles the feet for every step of the curse.
local function drip(now: number)
	local any = next(curses) ~= nil
	if not any and not ink.busy then
		return
	end
	ink.busy = any
	ink.layer:open()
	for player, n in curses do
		local at = floorOf(player)
		for i = 1, n do
			local a = now * 1.4 + i / n * TAU
			local p = at + Vector3.new(math.cos(a) * 2.4, 0.7 + 0.4 * math.sin(now * 2.3 + i * 2), math.sin(a) * 2.4)
			brush:ball(p, 0.62, DARK, 1)
			brush:ball(p + Vector3.new(0, 0.1, 0), 0.5, RED, 1)
			brush:ball(p - Vector3.new(math.cos(a + 1.57), 0.1, math.sin(a + 1.57)) * 0.5, 0.3, RED, 1)
		end
	end
	ink.layer:close()
end

local wait = 0
local function step(dt: number, eye: CFrame)
	local now = os.clock()
	wait -= dt
	if wait <= 0 then
		wait = 0.3
		look(eye.Position)
	end
	for player, twin in twins do
		carry(player, twin, now, dt)
	end
	for player, giant in giants do
		Pose.times[player] = growth(now - giant.since)
	end
	drip(now)
end

-- ───────────── big moments ─────────────

local function onRebirths(view: any, old: number?)
	if old and Rules.count(view) > Rules.count({ rebirths = old }) then
		show("chapter.open", me, nil, nil, Rules.roman(Rules.count(view)))
	end
end

local function onChapters(view: any, old: any)
	if old and #view.chapters.notes > #old.notes then
		show("chapter.note", me)
	end
end

function Chapters.start()
	local effects: any = script.Parent.Parent
	Rigs, Sound, Fx = Try.load(script.Parent, "Rigs"), Try.load(script.Parent, "Sound"), Try.load(effects, "Fx")
	if not Rigs then
		return
	end
	Pose.times = Pose.times or {}
	local layer = Painter.layer()
	ink, brush = { layer = layer, busy = false }, layer:draw()
	Run.on("strike", function(e: any)
		if e.from == "twin" then
			twinStrikes(e)
		elseif e.from == "giant" then
			giantStrikes(e)
		end
	end)
	State.on("rebirths", onRebirths)
	State.on("chapters", onChapters)
	Players.PlayerRemoving:Connect(forget)
	Painter.each(0, step)
end

return Chapters
