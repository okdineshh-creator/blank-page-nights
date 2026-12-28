--!strict
-- Turns what happens in a fight into what you see, hear and feel: hits, numbers, throws, falls, the finishing blow,
-- rewards flying in, barriers, bosses dropping in, footprints. init.client starts it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Blows = require(Shared.Kit.Feel)
local Controllers = script.Parent.Parent.Parent:WaitForChild("Controllers")
local Pose = require(Controllers.Pose)
local Run = require(Controllers.RunView)
local Screen = require(Controllers.Screen)
local Sound = require(Controllers.Sound)
local State = require(Controllers.State)
local Tempo = require(Controllers.Tempo)
local Heard = require(script.Parent.Heard)

local CROWD = 5 -- this many hits at once are drawn in full, the next ones small, after twice as many only the number
local STRIDE = 5.4 -- studs between footsteps
local LANDING = 26 -- studs a second: slower falls, like a stair, make no dust

local Feel = {}
local me = Players.LocalPlayer
local Fx: any = nil
local rand = Random.new()

-- ───────────────────────── playing effects ─────────────────────────

local function feet(): Vector3?
	local character = me.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and root:IsA("BasePart")) then
		return nil
	end
	return root.CFrame.Position - Vector3.new(0, root.Size.Y / 2 + (if human then math.max(human.HipHeight, 0) else 2), 0)
end

-- Fills in what every shared effect needs. more: anything else it asks for.
-- now: where something that moves is this very moment. The effect reads it as c.from.
local function play(id: string, at: Vector3, color: any, more: { [string]: any }?)
	if not Fx then
		return
	end
	local now: (() -> Vector3)? = if more then more.now else nil
	local c: { [string]: any } = {
		to = at, color = color, element = color.id, root = CFrame.new(at), hit = 0, hits = {}, spots = {},
		seed = rand:NextInteger(1, 999), power = 1, mine = true, low = Screen.low(), calm = Screen.calm(), attack = { id = id, fx = id },
		target = function(): Vector3
			return at
		end,
		socket = function(): CFrame
			return CFrame.new(at)
		end,
		bone = function(): CFrame
			return CFrame.new(at)
		end,
	}
	for key, value in more or {} do
		c[key] = value
	end
	setmetatable(c :: any, {
		__index = function(_, key)
			return if key == "from" then CFrame.new(if now then now() else at) else nil
		end,
	})
	local ok, why = pcall(Fx.play, id, c)
	if not ok then
		warn(`[Blank Page Nights] effect {id}: {why}`)
	end
end

-- For everybody: any shared effect at a place, with its sounds. Feel.at("hit", place), Feel.at("forge.S", place, Content.rank.S).
-- color: an element, a rank, a colour or its hex code. more: whatever else the effect asks for.
function Feel.at(id: string, at: Vector3, color: any?, more: { [string]: any }?)
	local look: any = color or Pose.color(me, "book")
	local plain: Color3? = if typeof(color) == "Color3" then color elseif type(color) == "string" then Color3.fromHex(color) else nil
	if plain then
		look = { id = "ink", main = plain, light = plain:Lerp(Color3.new(1, 1, 1), 0.6), deep = plain:Lerp(Color3.new(), 0.6) }
	elseif not look.main then
		look = { id = "ink", main = look.color, light = look.light, deep = look.deep }
	end
	play(id, at, look, more)
end

-- An effect that stays with the player.
local function onMe(id: string, more: { [string]: any }?)
	local at = feet()
	if at then
		local c = more or {}
		local last = at
		c.target = function(): Vector3
			last = feet() or last
			return last
		end
		play(id, at, Pose.color(me, "book"), c)
	end
end

local function areaColor(): any
	local area = Run.area and Content.area[Run.area]
	return Content.element[if area then area.element else "ink"]
end

-- ───────────────────────── hits ─────────────────────────

local combo: { [number]: { attack: string, step: number } } = {} -- the last basic spell of each caster
local crowd, crowdFrom = 0, 0
local lastBig = 0

-- How many hits landed in the last fifth of a second.
local function crowded(): number
	local now = Tempo.clock()
	if now - crowdFrom > 0.2 then
		crowd, crowdFrom = 0, now
	end
	crowd += 1
	return crowd
end

local function heavyStep(e: any): boolean
	local last = combo[e.by]
	return last ~= nil and last.attack == e.attack and last.step == 3
end

-- Thrown up, then slammed down where the body comes back to the ground.
local function throw(foe: any, color: any, lift: number)
	local blow = Blows.blow(lift, foe.rig.height or 5.5, foe.boss)
	if blow.time <= 0 then
		return
	end
	local size = if lift >= 4 then 1.25 else 0.95
	play("launch", foe.pos, color, { size = size })
	task.delay(blow.time, function()
		play("slam", foe.pos, color, { size = size * (if foe.hp <= 0 then 1.1 else 0.9) })
	end)
end

-- One of our own big spells that hits several enemies also shows what it did in all.
local whole = { attack = "", from = 0, foes = 0, sum = 0 }
local function count(e: any, color: Color3)
	if not string.find(e.attack, "%.burst$") and not string.find(e.attack, "%.ultimate$") then
		return
	end
	local now = Tempo.clock()
	if whole.attack ~= e.attack or now - whole.from > 4 then
		whole.attack, whole.from, whole.foes, whole.sum = e.attack, now, 0, 0
	end
	whole.foes += 1
	whole.sum += e.n
	if whole.foes >= 3 then
		Screen.number("whole", nil, whole.sum, { kind = "total", color = color, big = whole.foes == 3 })
		whole.sum = 0
	end
end

local function onHit(e: any)
	local foe = e.foe
	if not foe then
		return
	end
	local caster = Players:GetPlayerByUserId(e.by)
	local color = if caster then Pose.color(caster, e.source or "book") else foe.color
	local attack = Content.attack[e.attack] or { id = "", fx = "" }
	local heavy = not e.burn and heavyStep(e)
	local power = if e.burn then 0 else e.lift or Blows.power(attack, heavy)
	local tall = (foe.rig.height or (if foe.boss then 12 else 5.5)) + 1
	Screen.number(foe.id, function()
		return foe.pos + Vector3.new(0, tall, 0)
	end, e.n, { big = not e.burn and (e.big or heavy or power >= 3), color = color.light })
	if e.burn then -- they stand on burning ground: it licks at them, but it is no blow
		if crowded() <= CROWD then
			play("singe", foe.pos, color, { size = if foe.boss then 1.7 else 1, seed = foe.id + math.floor(Tempo.clock() * 10) })
		end
		return
	end
	if caster == me then
		count(e, color.light)
	end

	local n = crowded()
	local now = Tempo.clock()
	if n <= CROWD * 2 then
		local strong = power >= 4 and now - lastBig > 0.4
		if strong then
			lastBig = now
		end
		play(if strong then "bigHit" else "hit", foe.pos, color, { size = if foe.boss then 1.5 else 1, heavy = heavy, step = if heavy then 3 else nil, lite = n > CROWD, seed = n * 7 + foe.id })
	end
	if e.lift then
		throw(foe, color, e.lift)
	end
	if n == 1 and power >= 2 then
		local blow = Blows.Blows[math.clamp(math.floor(power), 1, 4)]
		Screen.stop(blow.stop * 0.5) -- the body itself stands still longer, see Kit.Feel
		Screen.shake(blow.shake)
	end
end

-- ───────────────────────── falls ─────────────────────────

local function onDie(e: any)
	local at = Vector3.new(e.x, 0, e.z)
	local foe = e.foe
	local color = if foe then foe.color else areaColor()
	local boss = foe ~= nil and foe.boss
	if boss or e.last then
		local caster = Players:GetPlayerByUserId(e.by)
		if not Run.race then -- a race never slows down
			Screen.slow(if boss then 1 else 0.6)
		end
		Screen.lines(if boss then 1 else 0.6)
		Screen.impact(if boss then 0.09 else 0.06)
		Screen.buzz(1)
		if not Run.race then
			Sound.duck(if boss then 1.6 else 0.8)
		end
		play("finish", at, if caster then Pose.color(caster, "book") else color, { size = if boss then 1.9 else 1.15 })
	end
	local busy = crowded() > CROWD
	if not Run.race then
		if boss and foe then
			play("brokenSeal", at, color, { tall = foe.rig.height or 11 })
		elseif e.last or (not busy and not Screen.low()) then
			play("looseLeaves", at, color)
		end
	end
	play("fall", at, color, { size = if boss then 2.4 else 1, lite = busy })
	task.delay(1.12, play, "poof", at, color, { size = if boss then 2.6 else 1 })
end

-- ───────────────────────── arrivals ─────────────────────────

local function onSpawn(list: any)
	for i, one in list do
		local at = Vector3.new(one.x, 0, one.z)
		if one.kind == "knight" then
			task.delay(0.04 * i, play, "spawn", at, areaColor(), { lite = i > CROWD })
		else
			local thing: any = if one.kind == "boss" then Content.boss[one.content] else Content.beast[one.content]
			local color = Content.element[thing.element or Content.area[thing.area].element]
			play("bossEnter", at, color, { size = if thing.kind == "captain" then 2.2 else 1.7, hit = if one.kind == "beast" then 0.35 else 0.55 })
			task.delay(0.55, Screen.buzz, 0.8)
		end
	end
end

-- A boss or a wild beast changes phase: the last blow breaks something in it, it staggers, and then it roars.
local ROAR = Config.Fight.roar - 1.1 -- RunView lets it roar at the same moment, and Common/Heard gives it its voice

local function onPhase(e: any)
	local foe = e.foe
	if not foe then
		return
	end
	local boss = Content.boss[foe.content]
	local size = if boss and boss.kind == "captain" then 2.2 else 1.7
	Screen.stop(0.1)
	Screen.impact(0.05)
	Screen.buzz(0.6)
	play("bossBreak", foe.pos, foe.color, { size = size, hit = ROAR })
	task.delay(ROAR, function()
		if Run.enemies[foe.id] == foe then
			Screen.lines(0.6)
			Screen.buzz(1)
			play("bossRage", foe.pos, foe.color, { size = size })
		end
	end)
end

-- ───────────────────────── barriers ─────────────────────────
-- A barrier cracks three times while the enemies in front of it lose their health. When the last one has fallen it bursts.

local crack, burst = 0, false

local function onBarrier(e: any)
	local area = Run.area and Content.area[Run.area]
	if not area then
		return
	end
	local wall: { face: number, width: number, height: number } = area.barrier
	for _, one in Run.walls do
		if math.abs(one.x - e.x) < 1 and math.abs(one.z - e.z) < 1 then
			wall = one
		end
	end
	local spot = CFrame.new(e.pos) * CFrame.Angles(0, math.rad(wall.face + 180), 0)
	local color = Content.element[area.element]
	local more = { root = spot, wide = wall.width, tall = wall.height }
	if e.hp > 0 then
		if e.crack > crack then
			play("barrierCrack", e.pos, color, more)
			Screen.stop(0.05)
			if e.crack > 1 then -- it holds, but you hear how hard that is
				Sound.play("barrier.strain", { at = (spot * CFrame.new(0, 7, -1)).Position, pitch = 0.6 + 0.1 * e.crack })
			end
		end
		crack, burst = e.crack, false
	elseif not burst then
		crack, burst = 0, true
		if not Run.race then
			Screen.slow(0.5)
		end
		Screen.lines(0.8)
		Screen.buzz(1)
		play("barrierBreak", e.pos, color, more)
	end
end

-- ───────────────────────── rewards ─────────────────────────

-- When each of n pieces reaches the player.
local function arrivals(n: number, first: number, gap: number): { any }
	local list = {}
	for i = 1, n do
		list[i] = { t = first + gap * (i - 1), at = Vector3.zero, big = false }
	end
	return list
end

local function onClear(e: any)
	local from = Vector3.new(e.x or 0, 0, e.z or 0)
	local best = e.kind ~= "wave"
	task.delay(0.55, function()
		onMe("inkDrop", { to = from, hits = arrivals(if Screen.low() then 5 elseif best then 14 else 8, 0.85, 0.06) })
		if (e.torn or 0) > 0 then
			onMe("tornPage", { to = from, hits = arrivals(math.min(e.torn, 5), 1.15, 0.16) })
		end
	end)
end

-- ───────────────────────── the player ─────────────────────────

local function onHurt(e: any)
	local share = e.n / math.max(1, e.max)
	onMe("hurt")
	Screen.number("me", function()
		return (feet() or Vector3.zero) + Vector3.new(0, 6, 0)
	end, e.n, { kind = "hurt", big = share > 0.2 })
	Screen.shake(math.clamp(0.15 + share, 0, 0.6))
	Screen.buzz(if share > 0.2 then 0.8 else 0.3)
end

local health = 1
local function onHeal(e: any)
	if e.hp - health > e.max * 0.08 then
		onMe("heal")
		Screen.number("me", function()
			return (feet() or Vector3.zero) + Vector3.new(0, 6, 0)
		end, e.hp - health, { kind = "heal" })
	end
	health = e.hp
end

local lastPrint, side = Vector3.zero, 1
local dodged = 0
local height, falling, since = 0, 0, 0 -- of your feet, the fastest they fell in this jump, and the time since we last looked

-- Dust where you land after a jump.
local function landing(at: Vector3, dt: number)
	since += dt
	if since < 1 / 30 then
		return
	end
	local speed = (height - at.Y) / since
	height, since = at.Y, 0
	if speed > 240 then
		falling = 0 -- you were put somewhere else
	elseif speed > falling then
		falling = speed
	elseif speed < falling * 0.35 then
		if falling > LANDING then
			play("touch", at, Pose.color(me, "book"), { power = math.clamp((falling - LANDING) / 60, 0, 1) })
			Heard.step(at)
		end
		falling = math.max(speed, 0)
	end
end

-- Footsteps and coloured footprints while you run, and the streaks of a dodge.
local function follow(dt: number)
	local dodge = Run.cool.dodge
	if dodge and dodge.ready ~= dodged then
		dodged = dodge.ready
		local character = me.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local at = feet()
		if at and root and root:IsA("BasePart") then
			local start, move = at :: Vector3, root.AssemblyLinearVelocity
			local way = Vector3.new(move.X, 0, move.Z)
			local body = root
			play("dash", at, Pose.color(me, "book"), {
				root = if way.Magnitude > 1 then CFrame.lookAt(start, start + way) else CFrame.new(start) * body.CFrame.Rotation,
				now = function(): Vector3
					return feet() or start
				end,
			})
		end
	end
	local at = feet()
	if not at then
		falling = 0
		return
	end
	landing(at, dt)
	local gone = at - lastPrint
	if gone.Magnitude > STRIDE * 4 then
		lastPrint = at
	elseif gone.Magnitude > STRIDE and math.abs(gone.Y) < 0.6 then
		lastPrint, side = at, -side
		Heard.step(at)
		if not Screen.low() then
			play("step", at + gone.Unit:Cross(Vector3.yAxis) * 0.5 * side, Pose.color(me, "book"))
		end
	end
end

function Feel.start()
	Fx = require(script.Parent.Parent) :: any
	Run.on("cast", function(e)
		combo[e.by] = { attack = e.attack, step = e.step or 1 }
	end)
	Run.on("hit", onHit)
	Run.on("die", onDie)
	Run.on("spawn", onSpawn)
	Run.on("phase", onPhase)
	Run.on("barrier", onBarrier)
	Run.on("clear", onClear)
	Run.on("hurt", onHurt)
	Run.on("heal", onHeal)
	Run.on("enter", function(e)
		crack, burst, health = 0, false, e.hp or health
	end)
	Run.on("round", function() -- a new one, and it is whole
		crack, burst = 0, false
	end)
	Run.on("down", function()
		onMe("down")
		Sound.duck(2)
	end)
	Run.on("up", function(e)
		health = e.hp
		onMe("up")
	end)
	local level, rank, rebirths = 0, "", 0
	State.on("*", function(view)
		if rank ~= "" and view.rebirths == rebirths then -- a rebirth has a scene of its own, see Controllers/Reborn
			if view.rank ~= rank then
				onMe("rankUp")
			elseif view.level > level then
				onMe("levelUp")
			end
		end
		level, rank, rebirths = view.level, view.rank, view.rebirths
	end)
	RunService.Heartbeat:Connect(follow)
	Heard.start(Fx)
end

return Feel
