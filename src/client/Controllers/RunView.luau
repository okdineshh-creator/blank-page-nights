--!strict
-- The run this player is in, as their phone sees it: enemies, barriers, health, cooldowns, and every event in order.
-- Moves the enemy models and starts every attack's effect. Others read the fields and listen with Run.on.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Depth = require(Shared.Kit.Depth)
local Ease = require(Shared.Kit.Ease)
local Feel = require(Shared.Kit.Feel)
local Net = require(Shared.Net)
local Path = require(Shared.Rules.Path)
local Rounds = require(Shared.Rules.Rounds)
local Shapes = require(Shared.Rules.Shapes)
local Try = require(Shared.Util.Try)
local Types = require(Shared.Types)
local Blaze = require(script.Parent.Blaze)
local Plain = require(script.Parent.Plain)
local Pose = require(script.Parent.Pose)
local State = require(script.Parent.State)
local Tempo = require(script.Parent.Tempo)

type Sample = { t: number, x: number, z: number, face: number, state: number }

-- A barrier: where it stands, and what the round behind it asks for. next = it leads into the next level
export type Wall = { n: number, x: number, z: number, face: number, width: number, height: number, recommended: number, round: number, boss: string?, next: boolean? }

export type Foe = {
	id: number, kind: string, content: string, name: string, pos: Vector3, face: number,
	hp: number, max: number, boss: boolean, rig: any, state: number,
	size: number?, -- so many times as big as usual
	track: { Sample }, hang: { at: number, time: number, height: number }?, color: Types.Element,
	flinchAt: number?, -- next light hit allowed to restart a reaction
	act: Pose.Act?, -- a wild beast's own move during an attack
	fires: { () -> () }?, -- puts out the ground it set on fire
	marks: { { till: number, stop: () -> () } }?, -- what it has marked on the ground and has not landed yet
}

local BEHIND = 0.14 -- seconds the picture runs behind the server, so movement is smooth
local GONE = 1.2 -- seconds a fallen enemy stays
local HIGH = 17 -- how high a barrier stands
local BEFORE, BEYOND = 8, 12 -- studs: where to walk while a barrier is whole, and once it has burst

local me = Players.LocalPlayer

local Run = {
	area = nil :: string?, phase = "hub", -- hub gate fight down
	level = 1, tier = 1, index = 1, count = 1, bonus = 0, -- only during a run
	gate = nil :: any, -- between two rounds: the last "gate" event, what waits behind the next barrier. open = it has burst
	barrier = nil :: any, -- the barrier behind this round: { hp, max, crack, pos }, hp = the share of the round's health that is left
	-- the barriers that still stand, in the order the player meets them. "walls" says when this changes. In the lobby it is
	-- the first one of the level behind the door
	walls = {} :: { Wall },
	round = nil :: any, me = { hp = 1, max = 1 },
	enemies = {} :: { [number]: Foe }, boss = nil :: Foe?,
	small = {} :: { [number]: Foe }, -- the little ones that pour in: not counted, no bar, nothing to aim at
	cool = {} :: { [string]: { ready: number, length: number } }, auto = false,
	centre = nil :: Vector3?, radius = 48, -- the circle that is fought in
	inside = false, -- the player has stepped into it since the round began. The event "inside" says when
	-- the speed run while it is on: { from = server time it began, waves = won in a row, x, z = where the player dashes to }
	-- (no place while the next level is on its way)
	race = nil :: { from: number, waves: number, x: number?, z: number? }?,
	-- only in the very first fight, while the world waits for a button: which one, and seconds until the game presses it.
	-- The event "lesson" says when it begins, and with nothing in it when it is over
	lesson = nil :: { step: string, slot: string, seconds: number }?,
}
local origin = Vector3.zero -- enemy places arrive relative to this, the middle of the circle that is fought in
local asked: { number } = {} -- what every barrier of this level asks for

local listeners: { [string]: { (any) -> () } } = {}
local Rigs: any, Fx: any, Stage: any, Screen: any = nil, nil, nil, nil
local late = 0 -- seconds the picture has fallen behind in a hit-stop
local KIND = { knight = "Knights", boss = "Bosses", beast = "Beasts", swarm = "Knights" }
local ANIMAL = 1.25 -- size of an animal that runs with the knights
local COLOUR = 0.85 -- enemies are a little pale until they fall, then they get all their colour back

function Run.on(event: string, fn: (any) -> ()): () -> ()
	listeners[event] = listeners[event] or {}
	table.insert(listeners[event], fn)
	return function()
		local i = table.find(listeners[event], fn)
		if i then
			table.remove(listeners[event], i)
		end
	end
end

-- Where to walk next to get somewhere in this level: between two circles the way leads through the gap of their barrier.
function Run.way(at: Vector3, to: Vector3): Vector3
	local area = if Run.area then Content.area[Run.area] else nil
	if not area then
		return to
	end
	local o = area.origin
	local x, z = Path.next(at.X - o.x, at.Z - o.z, to.X - o.x, to.Z - o.z, area)
	return Vector3.new(o.x + x, 0, o.z + z)
end

-- Between two rounds, where the way on leads: up to the barrier, and once it has burst through it. nil = there is no way on,
-- or auto-farm goes home from here.
function Run.front(): Vector3?
	local gate = Run.gate
	if not gate or gate.shut or (gate.stay and Run.auto) then
		return nil
	end
	local dx, dz = Shapes.dir(gate.face)
	local far = if gate.open then BEYOND else -BEFORE
	return Vector3.new(gate.x + dx * far, 0, gate.z + dz * far)
end

-- The clock of the fight: server time, except while a lesson slows it down.
local function clock(): number
	return Workspace:GetServerTimeNow() - Tempo.lag()
end

local function low(): boolean
	local slow: boolean = if Screen then Screen.low() else false -- true when this phone cannot keep up
	local view = State.view
	return slow or (view ~= nil and view.settings.effects == "light")
end

local function calm(): boolean
	local view = State.view
	return view ~= nil and view.settings.flashes == "off"
end

local function flat(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

local function stand(pos: Vector3, face: number): CFrame
	return CFrame.new(pos) * CFrame.Angles(0, math.rad(face), 0)
end

-- ───────────────────────── enemies ─────────────────────────

local function spawnRig(foe: Foe, at: CFrame): any
	local rig: any = nil
	if Rigs then
		local size = if foe.kind == "beast" and not foe.boss then ANIMAL * (foe.size or 1) else foe.size
		local ok, made = pcall(Rigs.spawn, KIND[foe.kind], foe.content, { at = at, detail = if low() then 1 elseif foe.boss then 3 else 2, colour = COLOUR, scale = size })
		rig = if ok then made else nil
	end
	return rig or Plain.rig(foe.kind, foe.content, at)
end

-- The bodies of the round after this one are made one by one while it is still being fought, and wait in Rigs' stock. So the
-- picture does not stop when they step in. The newest round wins.
local ahead = 0
local function prepare(level: number, index: number)
	ahead += 1
	local mine, info = ahead, Rounds.get(level, index)
	local list: { any } = {}
	local count = 0
	for kind, group in { knight = info.knights or {}, beast = info.beasts or {} } :: { [string]: { [string]: number } } do
		for id, n in group do
			for _ = 1, n do
				count += 1
				table.insert(list, { kind = kind, content = id, boss = false })
			end
		end
	end
	local _, size = Rounds.few(math.max(1, count))
	for _, one in list do
		one.size = if size > 1 then size else nil
	end
	if info.boss then
		table.insert(list, { kind = "boss", content = info.boss, boss = true })
	end
	task.spawn(function()
		local made = {}
		for _, one in list do
			task.wait(if Run.race then 0.05 else 0.6)
			if ahead ~= mine or not Run.area then
				break
			end
			table.insert(made, spawnRig(one, CFrame.new(origin + Vector3.new(0, -90, 0)))) -- deep in the ground
		end
		for _, rig in made do
			rig:Destroy()
		end
	end)
end

local function facts(kind: string, id: string): (string, Types.Element)
	if kind == "swarm" then -- they have the colour of the place
		return Content.swarm[id].name, Content.element[Content.area[Run.area or "chimewick"].element]
	end
	local thing = if kind == "knight" then Content.knight[id] elseif kind == "boss" then Content.boss[id] else Content.beast[id]
	local element = (thing :: any).element or Content.area[(thing :: any).area].element
	return thing.name, (thing :: any).color or Content.element[element]
end

local function foeOf(id: number?): Foe?
	return Run.enemies[id or 0] or Run.small[id or 0]
end

local function addFoe(e: any)
	local name, color = facts(e.kind, e.content)
	local foe: Foe = {
		id = e.id, kind = e.kind, content = e.content, name = name, pos = flat(e.x, e.z), face = e.face, hp = e.hp, max = e.max,
		boss = e.kind ~= "knight" and not e.small, size = e.size, rig = nil, state = Net.State.spawn, track = {}, hang = nil, color = color, act = nil,
	}
	foe.rig = spawnRig(foe, stand(foe.pos, foe.face))
	foe.rig:play(if foe.boss and not (Run.race and Run.round and Run.round.known) then "intro" else "spawn")
	local list = if e.kind == "swarm" then Run.small else Run.enemies
	list[foe.id] = foe
	if foe.boss then
		Run.boss = foe
	end
end

-- It fell or lost its balance: what it was about to do is off, and so are the marks.
local function callOff(foe: Foe)
	for _, mark in foe.marks or {} do
		if Tempo.clock() < mark.till then
			mark.stop()
		end
	end
	foe.marks = nil
end

local function removeFoe(foe: Foe, fell: boolean)
	Run.enemies[foe.id], Run.small[foe.id] = nil, nil
	if Run.boss == foe then
		Run.boss = nil
	end
	for _, stop in foe.fires or {} do
		stop()
	end
	callOff(foe)
	local rig = foe.rig
	if fell then
		rig:colour(1)
		-- Fit the final pose before the body dissolves. A long fall used to vanish halfway through.
		local fall = rig.sheet and rig.sheet.clips.fall
		local speed = if fall then math.max(1, fall.length / (GONE - 0.14)) else 1
		rig:play("fall", { speed = speed, fade = 0.05 })
		task.delay(GONE, function()
			rig:Destroy()
		end)
	else
		rig:Destroy()
	end
end

local function clearFoes()
	for _, list in { Run.enemies, Run.small } do
		for _, foe in table.clone(list) do
			removeFoe(foe, false)
		end
	end
	Run.boss = nil
end

local function readSnap(b: buffer)
	if not Run.area then
		return
	end
	local snap = Net.unpack(b, origin.X, origin.Z)
	local now = clock()
	local ago = (now * 1000 - snap.time * 1000) % 4294967296
	local t = now - (if ago > 2147483648 then ago - 4294967296 else ago) / 1000 -- it may be a little ahead of this phone
	for _, s in snap.list do
		local foe = foeOf(s.id)
		if foe then
			local track = foe.track
			local last = track[#track]
			if not last or t > last.t then
				table.insert(track, { t = t, x = s.x, z = s.z, face = s.face, state = s.state })
				if #track > 6 then
					table.remove(track, 1)
				end
			end
		end
	end
end

-- Where a foe is drawn right now: between the two snapshots around that moment.
local function follow(foe: Foe, t: number)
	local track = foe.track
	local a, b = nil :: Sample?, nil :: Sample?
	for _, s in track do
		if s.t <= t then
			a = s
		elseif not b then
			b = s
		end
	end
	local state = foe.state
	if a and b then
		local x = (t - a.t) / math.max(b.t - a.t, 0.001)
		foe.pos = flat(a.x + (b.x - a.x) * x, a.z + (b.z - a.z) * x)
		foe.face = (a.face + Shapes.turn(a.face, b.face) * x) % 360
		state = a.state
	elseif a or b then
		local s = (a or b) :: Sample
		foe.pos, foe.face, state = flat(s.x, s.z), s.face, s.state
	end
	if state ~= foe.state then
		local before = foe.state
		foe.state = state
		if state == Net.State.walk then
			foe.rig:play("walk")
		elseif before == Net.State.walk or before == Net.State.spawn then
			foe.rig:play("idle")
		end
	end
	local up = 0
	if foe.hang then
		local since = Tempo.clock() - foe.hang.at
		up = Ease.lift(since, foe.hang.time, foe.hang.height)
		if since > foe.hang.time then
			foe.hang = nil
		end
	end
	local at = stand(foe.pos + Vector3.new(0, up, 0), foe.face)
	if foe.act then
		local place, more = Pose.follow(foe.act, at)
		at = place
		if not more then
			foe.act = nil
		end
	end
	if Fx and Fx.foe ~= nil then -- an effect may lift, pull or tilt what you see of an enemy
		at = (Fx.foe :: any)(at, foe)
	end
	foe.rig:move(at)
end

-- ───────────────────────── effects ─────────────────────────

-- What an effect needs to know. `from` is worked out each time it is read, so it follows the caster.
local function describe(attack: Types.Attack, e: any, color: Types.Element, o: any): any
	local to = flat(e.tx, e.tz)
	local hit = math.max(0, e.hitAt - clock())
	local spots: { Vector3 }? = nil
	if e.spots then
		spots = {}
		for i, s in e.spots do
			(spots :: any)[i] = flat(s[1], s[2])
		end
	end
	local root = stand(flat(e.x, e.z), e.face)
	local fixed: { [string]: any } = {
		attack = attack, color = color, root = root, home = root, to = to, hit = hit, spots = spots, hits = {},
		seed = math.floor(e.hitAt * 1000) % 1000, power = math.clamp(attack.damage / 3, 0.2, 1), mine = o.mine, low = low(), calm = calm(),
		arena = Run.radius, centre = Run.centre, way = e.way, n = e.n,
		socket = o.socket, bone = o.bone or o.socket,
		target = function(): Vector3
			local foe = if e.target then Run.enemies[e.target] else nil
			return if foe then foe.pos else to
		end,
	}
	return setmetatable(fixed, {
		__index = function(_, key)
			return if key == "from" then o.socket(nil) else nil
		end,
	})
end

-- A beast's ultimate or a book's burst: the attacks that come as a scene, in layers.
local function grand(id: string): boolean
	return string.find(id, "%.ultimate$") ~= nil or string.find(id, "%.burst$") ~= nil
end

-- When and where an attack of ours will land on somebody, for sparks that must sit on enemies.
local function guessHits(attack: Types.Attack, e: any, c: any)
	local start = clock()
	local big = attack.damage >= 1 or c.step == 3
	local blows = if grand(attack.id) then Depth.of(attack.id, c.short).blows else { { at = 0, share = 1 } }
	if attack.shape == "bolt" or attack.shape == "chain" then
		local gap = if attack.shape == "chain" then 0.07 else attack.gap or 0.08
		for i, at in c.spots or { c.to } do
			table.insert(c.hits, { t = c.hit + (i - 1) * gap, at = at, big = big })
		end
		return
	end
	local aim: Shapes.Aim = { x = e.x, z = e.z, face = e.face, tx = e.tx, tz = e.tz, hitAt = e.hitAt, spots = e.spots, arena = Run.radius }
	for _, p in Shapes.pieces(attack, aim) do
		for _, foe in Run.enemies do
			local body = if foe.boss then 4 else 2
			for step = 0, if p.till > p.at then 8 else 0 do
				local at = p.at + (p.till - p.at) * step / 8
				if Shapes.touches(p, at, foe.pos.X, foe.pos.Z, body) then
					for _, blow in blows do
						table.insert(c.hits, { t = math.max(0, at - start) + blow.at, at = foe.pos, big = big and blow.share > 0.2 })
					end
					break
				end
			end
		end
	end
	table.sort(c.hits, function(a: any, b: any)
		return a.t < b.t
	end)
end

local function show(attack: Types.Attack, c: any): (() -> ())?
	if Fx then
		local ok, stop = pcall(Fx.play, attack.fx, c)
		if ok then
			return stop
		end
		warn(`[Blank Page Nights] effect {attack.fx}: {stop}`)
	end
	Plain.effect(attack, c)
	return nil
end

-- Ultimates go to Stage first: it shows the big beast, and moves the camera when the ultimate is ours.
local function staged(attack: Types.Attack, c: any, caster: Player, source: string): boolean
	if not Stage or not grand(attack.id) then
		return false
	end
	local info = Pose.info(caster)
	info.hold = Depth.of(attack.id, c.short).hold
	local ok, took = pcall(Stage.ultimate, c, info)
	return ok and took == true
end

local function onCast(e: any)
	local attack = Content.attack[e.attack]
	local caster = Players:GetPlayerByUserId(e.by)
	if not attack or not caster then
		return
	end
	local mine = caster == me
	local source = e.source or "book"
	local color = Pose.color(caster, source)
	local c = describe(attack, e, color, {
		mine = mine,
		socket = function(name: string?)
			return Pose.from(caster, source, name)
		end,
	})
	c.step, c.short = e.step, e.short
	guessHits(attack, e, c)
	Pose.cast(caster, source, attack, c)
	if not staged(attack, c, caster, source) then
		show(attack, c)
	end
end

local function onWarn(e: any)
	local attack, foe = Content.attack[e.attack], foeOf(e.id)
	if not attack or not foe then
		return
	end
	local rig = foe.rig
	local mouth = if foe.kind == "beast" then "Mouth" else "Hand"
	local c = describe(attack, e, foe.color, {
		mine = false,
		socket = function(name: string?)
			local ok, at = pcall(function()
				return rig:socket(name or mouth)
			end)
			return if ok and at then at else stand(foe.pos + Vector3.new(0, if foe.boss then 7 else 3, 0), foe.face)
		end,
		bone = function(name: string)
			local ok, at = pcall(function()
				return rig:bone(name)
			end)
			return if ok and at then at else stand(foe.pos, foe.face)
		end,
	})
	if not e.n then -- the marks that follow the player are still the same move of the boss
		rig:play(attack.clip or "attack", { hit = c.hit })
	end
	if foe.kind == "beast" and attack.shape ~= "charge" then
		foe.act = { fx = attack.fx or attack.id, at = Tempo.clock(), c = c }
	end
	c.enemy = true
	c.hits = { { t = c.hit, at = c.to, big = foe.boss } }
	local stop = show(attack, c)
	if stop then
		local marks = foe.marks or {}
		table.insert(marks, { till = Tempo.clock() + c.hit + Shapes.length(attack), stop = stop })
		foe.marks = marks
	end
end

local function onSeen(userId: number, attackId: string, x: number, z: number, face: number)
	local attack, caster = Content.attack[attackId], Players:GetPlayerByUserId(userId)
	if attack and caster and caster ~= me then
		local dx, dz = Shapes.dir(face)
		local far = math.min(attack.range or 26, 40)
		local e = { x = x, z = z, face = face, tx = x + dx * far, tz = z + dz * far, hitAt = clock() + (attack.warn or 0.3), by = userId }
		local source = if string.find(attackId, "^%l+%.") and Content.beast[string.match(attackId, "^(%w+)%.") or ""] then "beast" else "book"
		local c = describe(attack, e, Pose.color(caster, source), {
			mine = false,
			socket = function(name: string?)
				return Pose.from(caster, source, name)
			end,
		})
		c.hits = { { t = c.hit, at = c.to, big = false } }
		Pose.cast(caster, source, attack, c)
		if not staged(attack, c, caster, source) then
			show(attack, c)
		end
	end
end

-- An effect that is no attack, at a place on the ground, in the colours of this level.
local function splash(id: string, at: { x: number, z: number }, seed: number, more: { time: number, tall: number }?)
	local to = flat(at.x, at.z)
	local color = Content.element[Content.area[Run.area or "chimewick"].element]
	if Fx then
		local ok, why = pcall(Fx.play, id, {
			attack = { id = id, damage = 0 }, color = color, root = CFrame.new(to), from = CFrame.new(to), to = to, hit = 0, hits = {}, seed = seed, power = 0.3,
			enemy = true, mine = false, low = low(), calm = calm(), time = more and more.time, tall = more and more.tall,
			socket = function()
				return CFrame.new(to)
			end,
			target = function()
				return to
			end,
		})
		if not ok then
			warn(`[Blank Page Nights] effect {id}: {why}`)
		end
	end
end

local function nearest(from: Vector3): Vector3?
	local best: Vector3?, far = nil, math.huge
	for _, foe in Run.enemies do
		local d = (foe.pos - from).Magnitude
		if d < far then
			best, far = foe.pos, d
		end
	end
	return best
end

-- ───────────────────────── events ─────────────────────────

local handle: { [string]: (any) -> () } = {}

local function tell(name: string, e: any)
	for _, heard in table.clone(listeners[name] or {}) do
		task.spawn(heard, e)
	end
end

-- The barriers from round `first` on. asks = what the rounds ask for
local function walls(area: any, asks: { number }, first: number)
	local list: { Wall } = {}
	for n = first, #asks do
		local wall, round = Path.wall(area, n), area.rounds[n]
		table.insert(list, {
			n = n, x = area.origin.x + wall.x, z = area.origin.z + wall.z, face = wall.face, width = wall.width, height = HIGH,
			recommended = asks[n], round = if round then n else 1, boss = if round then round.boss else nil, next = if round then nil else true,
		})
	end
	Run.walls = list
	tell("walls", list)
end

-- In the lobby: what the level behind the door asks for.
local atDoor = 0
local function door()
	local view = State.view
	if not view or Run.phase ~= "hub" then
		return
	end
	local asks = Rounds.get(math.clamp(view.place, 1, math.max(1, view.level)), 1).recommended
	if asks ~= atDoor then
		atDoor = asks
		walls(Content.areas[1], { asks }, 1)
	end
end

local function clearAll()
	clearFoes()
	if Fx then
		Fx.clear()
	end
	if Stage then
		Stage.clear() -- or the scene of an ultimate would keep the camera in the level that has just been left
	end
end

-- A level begins, as a new run or in the middle of one.
function handle.enter(e)
	clearAll()
	Tempo.set(0, 0, 1)
	Run.lesson = nil
	if not Run.area then
		table.clear(Run.cool)
	end
	origin = flat(e.x, e.z)
	Run.area, Run.level, Run.tier, Run.phase = e.area, e.level, e.tier, "gate"
	Run.index, Run.count, Run.bonus = 1, #Content.area[e.area].rounds, e.bonus
	Run.round, Run.gate, Run.barrier = nil, nil, nil
	Run.centre, Run.radius = origin, e.radius
	Run.me = { hp = e.hp, max = e.max }
	Run.auto = e.auto
	if Run.race then
		Run.race = { from = Run.race.from, waves = Run.race.waves }
	end
	asked = if e.opening then {} else e.asks or {}
	walls(Content.area[e.area], asked, 1)
end
-- The run is over. "leave" follows when the player is back in the lobby, after a fall three seconds later.
function handle.over(e)
	Run.gate, Run.barrier, Run.race = nil, nil, nil
	if e.how == "fell" then
		Run.phase = "down"
	end
	if Stage then
		Stage.clear()
	end
end
function handle.leave(_)
	if Run.phase == "down" then
		Pose.fall(me, false)
	end
	clearAll()
	Tempo.set(0, 0, 1)
	Run.lesson = nil
	Run.area, Run.phase, Run.round, Run.centre, Run.gate, Run.barrier, Run.race = nil, "hub", nil, nil, nil, nil, nil
	atDoor = 0
	door()
end
function handle.gate(e)
	Run.phase, Run.gate, Run.bonus, Run.race = "gate", e, e.bonus, e.race
	if e.cut and Stage then
		Stage.release() -- the race goes on, nobody is left for this ultimate
	end
	if not e.next then
		Run.index, Run.count = e.index, e.count
	end
end
-- It cracks while the round in front of it loses its health, bursts with the last enemy, and is whole again when they return.
function handle.barrier(e)
	Run.barrier = { hp = e.hp, max = e.max, crack = e.crack, pos = flat(e.x, e.z) }
	local n = if Run.round then Run.round.index + 1 else 1
	local area = Content.area[Run.area or ""]
	if area and (e.hp <= 0 or e.crack == 0) then
		walls(area, asked, if e.hp <= 0 then n + 1 else n)
	end
end
function handle.round(e)
	clearFoes()
	origin = flat(e.x, e.z)
	Run.round, Run.phase, Run.gate, Run.barrier, Run.inside, Run.race = e, "fight", nil, nil, false, e.race
	Run.index, Run.count, Run.bonus = e.index, e.count, e.bonus
	Run.centre, Run.radius = flat(e.x, e.z), e.radius
	if not e.opening and e.index < e.count then
		prepare(e.level, e.index + 1)
	end
end
function handle.spawn(e)
	for _, one in e do
		addFoe(one)
	end
end
-- The little ones come out of puddles, and are gone with a splash.
function handle.swarm(e)
	for i, one in e do
		addFoe(one)
		splash(one.content .. ".come", one, i)
	end
end
function handle.pop(e)
	local foe = e.foe
	if foe then
		removeFoe(foe, false)
		splash(foe.content .. ".pop", { x = foe.pos.X, z = foe.pos.Z }, foe.id)
		if e.n and Screen then
			Screen.number(foe.id, foe.pos + Vector3.new(0, 3, 0), e.n, { color = foe.color.light })
		end
	end
end
-- The fight runs at another speed from now on.
function handle.tempo(e)
	late -= Tempo.set(e.at, e.lag, e.rate) -- the picture catches up softly with what the message took to arrive
end
function handle.lesson(e)
	Run.lesson = if e.step then e else nil
end
handle.warn = onWarn
handle.cast = onCast
-- Stand-ins and early models cannot do everything yet.
local function can(rig: any, what: string): boolean
	return type(rig[what]) == "function"
end

-- Plays a clip, or another one if this model does not have it.
local function playOr(rig: any, clip: string, other: string)
	rig:play(if can(rig, "has") and not rig:has(clip) then other else clip)
end

-- The body answers a hit: a short stop, a hop back, a throw, or a boss losing its balance.
local function answer(foe: Foe, e: any, away: Vector3)
	local rig = foe.rig
	local blow = Feel.blow(e.lift or (if e.big then 2 else 1), rig.height or 5.5, foe.boss)
	if can(rig, "freeze") then
		rig:freeze(blow.stop, blow.shake)
	end
	if e.stagger then
		playOr(rig, "stagger", "hurt")
	elseif blow.height > 0 and can(rig, "launch") then
		rig:launch(away, blow.height, blow.time, blow.rest, blow.flips)
	elseif blow.height > 0 then
		foe.hang = { at = Tempo.clock(), time = blow.time, height = blow.height }
	else
		rig:shove(away, blow.knock)
		-- Preserve the tell for a pending attack. Light hits get a short flinch between swings.
		if not foe.boss and foe.hp > 0 and foe.state ~= Net.State.windup and not foe.act then
			local now = Tempo.clock()
			if e.big or now >= (foe.flinchAt or 0) then
				foe.flinchAt = now + 0.34
				rig:play("hurt", { speed = if e.big then 1 else 1.6, fade = 0.04 })
			end
		end
	end
end

function handle.hit(e)
	local foe = e.foe
	if not foe then
		return
	end
	foe.hp = e.hp
	local attack = Content.attack[e.attack]
	local caster = Players:GetPlayerByUserId(e.by)
	if e.burn then
		return -- burning ground moves nobody
	end
	foe.rig:flash(if caster then Pose.color(caster, e.source or "book").light else Color3.new(1, 1, 1), if not foe.boss then 1 elseif e.big then 0.5 else 0.22)
	local from = Pose.where(caster) or foe.pos
	local away = Vector3.new(foe.pos.X - from.X, 0, foe.pos.Z - from.Z)
	answer(foe, e, if away.Magnitude > 0.1 then away.Unit else Vector3.new(0, 0, -1))
	if e.stun and attack and attack.lift and not foe.boss then
		foe.hang = { at = Tempo.clock(), time = e.stun, height = attack.lift }
	end
end
-- Ground starts to burn, ours or a wild beast's. The beast's own effect draws it, else a plain one.
function handle.burn(e)
	local foe, caster = Run.enemies[e.id or 0], Players:GetPlayerByUserId(e.by or 0)
	local color = if foe then foe.color elseif caster then Pose.color(caster, "beast") else nil
	if not color then
		return
	end
	local id = (string.match(e.attack, "^%w+") or "") .. ".linger"
	local at = flat(e.x, e.z)
	local stop: () -> ()
	if Fx and Fx.entry(id) then
		stop = Fx.play(id, {
			attack = { id = id, damage = 0 }, color = color, root = CFrame.new(at), from = CFrame.new(at), to = at, hit = 0, hits = {}, radius = e.radius, time = e.time,
			seed = math.floor(e.x * 7 + e.z) % 1000, power = 0.5, enemy = foe ~= nil, mine = caster == me, low = low(), calm = calm(), arena = Run.radius,
			socket = function()
				return CFrame.new(at)
			end,
			target = function()
				return at
			end,
		})
	else
		stop = Blaze.start(at, e.radius, e.time, color, foe ~= nil)
	end
	if foe then
		local fires: { () -> () } = foe.fires or {}
		table.insert(fires, stop)
		foe.fires = fires
	end
end

-- An enemy that was strolling has seen the player: it hops, and a mark pops up over it.
function handle.notice(e)
	local foe = e.foe
	if foe then
		foe.hang = { at = Tempo.clock(), time = 0.34, height = if foe.boss then 0.8 else 1.3 }
		if can(foe.rig, "has") and foe.rig:has("cheer") then
			foe.rig:play("cheer")
		end
		Plain.alert(foe.pos + Vector3.new(0, (foe.rig.height or 5) + 1.6, 0), foe.boss)
	end
end
function handle.die(e)
	if e.foe then
		e.foe.hp = 0
		removeFoe(e.foe, true)
	end
end
-- A boss is out of breath for a moment: every hit counts more now.
function handle.open(e)
	local foe = e.foe
	if foe then
		foe.act = nil
		playOr(foe.rig, "tired", "stagger")
		splash("boss.open", { x = foe.pos.X, z = foe.pos.Z }, foe.id, { time = e.time, tall = foe.rig.height or 11 })
	end
end
-- A boss loses its balance, then roars.
function handle.phase(e)
	local foe = e.foe
	if foe then
		foe.act = nil
		callOff(foe)
		playOr(foe.rig, "stagger", "hurt")
		task.delay(Config.Fight.roar - 1.1, function()
			if Run.enemies[foe.id] == foe then
				foe.rig:play("roar")
			end
		end)
	end
end
function handle.hurt(e)
	Run.me = { hp = e.hp, max = e.max }
	Pose.hurt(me)
end
function handle.heal(e)
	Run.me = { hp = e.hp, max = e.max }
end
function handle.down(_)
	Run.phase = "down"
	Run.me.hp = 0
	Pose.fall(me, true)
end
function handle.up(e)
	Run.me.hp = e.hp
	Pose.fall(me, false)
end
function handle.clear(_)
	Run.phase = "gate"
end
function handle.auto(e)
	Run.auto = e.on
end
function handle.cool(e)
	Run.cool[e.slot] = { ready = os.clock() + e.left, length = e.length }
end

-- The barrier is open, but the fight only counts once the player has walked in.
local function lookInside()
	local character, centre = me.Character, Run.centre
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if centre and root and root:IsA("BasePart") then
		local off = root.CFrame.Position - centre
		if off.X * off.X + off.Z * off.Z < Run.radius * Run.radius then
			Run.inside = true
			tell("inside", {})
		end
	end
end

local function take(list: { any })
	for _, item in list do
		local e = item.fields
		if e.id then
			e.foe = foeOf(e.id)
		end
		if e.foe then
			e.pos = e.foe.pos
		elseif e.x then
			e.pos = flat(e.x, e.z)
		end
		local fn = handle[item.name]
		if fn then
			local ok, why = pcall(fn, e)
			if not ok then
				warn(`[Blank Page Nights] event {item.name}: {why}`)
			end
		end
		tell(item.name, e)
	end
end

-- The button of a lesson was pressed: this phone does not wait for the answer of the server.
function Run.learned(slot: string)
	if Run.lesson and Run.lesson.slot == slot then
		Tempo.go()
		Run.lesson = nil
		tell("lesson", {})
	end
end

function Run.start()
	local folder = ReplicatedStorage:WaitForChild(Net.Folder)
	Rigs, Stage, Screen = Try.load(script.Parent, "Rigs"), Try.load(script.Parent, "Stage"), Try.load(script.Parent, "Screen")
	Fx = Try.load(script.Parent.Parent, "Fx")
	Pose.nearest = nearest;
	(folder:WaitForChild("Run") :: RemoteEvent).OnClientEvent:Connect(take);
	(folder:WaitForChild("Snap") :: UnreliableRemoteEvent).OnClientEvent:Connect(readSnap);
	(folder:WaitForChild("Seen") :: UnreliableRemoteEvent).OnClientEvent:Connect(onSeen)
	State.on("*", door)
	RunService.RenderStepped:Connect(function(dt)
		-- a hit-stop holds the picture back for a moment, then it catches up
		local speed = if Screen and can(Screen, "speed") then Screen.speed() else 1
		late = if speed < 1 then math.min(late + dt * Tempo.rate * (1 - speed), 0.3) else late * math.exp(-10 * dt)
		local t = clock() - BEHIND - late
		if Run.phase == "fight" and not Run.inside then
			lookInside()
		end
		for _, foe in Run.enemies do
			follow(foe, t)
		end
		for _, foe in Run.small do
			follow(foe, t)
		end
	end)
end

return Run
