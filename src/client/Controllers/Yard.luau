--!strict
-- Power Level Grinding on a phone: every trainer's beasts run to their station and strike its target, for all to see, and
-- your own training is played: stand on a plate and it starts, a ring closes, and a strike in time warms it up. What it
-- pays is the server's business, Gains throws the numbers, Auras draws who has trained for minutes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Look = require(Shared.Looks.Loot)
local Rules = require(Shared.Rules.Yard)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Types = require(Shared.Types)
local Actions: any = require(script.Parent.Actions)
local Auras = require(script.Parent.Auras)
local Casting = require(script.Parent.Casting)
local Gains = require(script.Parent.Gains)
local Painter = require(script.Parent.Painter)
local Pose = require(script.Parent.Pose)
local Stage: any = require(script.Parent.Stage)
local Shards = require(script.Parent.Parent.Fx.Yard.Shards)
local Stands = require(script.Parent.Stands)
local State = require(script.Parent.State)
local YardMark = require(script.Parent.YardMark)

type Actor = {
	id: string, book: boolean, rig: any, at: CFrame, home: CFrame, act: any, clip: string, there: boolean,
	basic: Types.Attack, big: Types.Attack, color: Types.Element,
}
type Trainer = {
	player: Player, key: string, target: Rules.Target, wild: number, stand: Stands.Stand, side: number, team: { Actor },
	blow: number, due: { { at: number, big: boolean, from: Actor } }, bank: number, mine: boolean, hidden: { any },
}
type Near = { player: Player, key: string, spot: string, far: number, side: number }

local Yard = {}

local LEAD = 0.45 -- seconds a blow is on its way. The falling star needs exactly as long, see Looks/Targets/stars
local MOST = { full = 12, low = 5 } -- trainers drawn at once, the nearest first
local SIDES = { 36, -36, 82, -82, 126 } -- degrees around a target. The front is left free: there you stand yourself
local FAR = 170 -- studs. Nobody is drawn beyond
local PLAY = 42 -- studs from your target within which the ring shows
local RUN = 44 -- studs a second a beast runs to its place
local SIZE = { low = 5.6, rank = 0.45, wide = 9, team = 0.7 } -- studs a beast is high here, more with every rank, how far its longest part may reach, and the share in a team
local GOLD, PALE = Theme.Color.gold, Theme.Color.goldPale

local me = Players.LocalPlayer
local drawn: { [Player]: Trainer } = {}
local Rigs: any, Fx: any, Feel: any, Screen: any, Sound: any, UI: any = nil, nil, nil, nil, nil, nil
local paint: any, layer: any = nil, nil -- rings and light of our own
local rings: { { at: Vector3, t: number, wide: number, color: Color3 } } = {}
local bursts: { { at: Vector3, floor: number, t: number, wild: number, big: boolean, mine: boolean, color: Types.Element } } = {} -- what flies off a target that is hit
local struck, warm = 0, 0 -- the last ring we struck, and our own warmth
local playing = false
local finds: { { item: any, from: Vector3, t: number } } = {}

-- ───────────── places ─────────────

-- Where the first beast of a trainer stands. side = its place around the target
local function front(stand: Stands.Stand, side: number): CFrame
	local middle = Vector3.new(stand.foot.X, stand.at.Position.Y, stand.foot.Z)
	return CFrame.new(middle) * stand.at.Rotation * CFrame.Angles(0, math.rad(SIDES[side] or 0), 0) * CFrame.new(0, 0, Rules.reach)
end

local function ring(at: Vector3, wide: number, color: Color3)
	table.insert(rings, { at = at, t = 0, wide = wide, color = color })
end

-- ───────────── beasts ─────────────

local function sizeOf(id: string, team: number): number
	local sheet, word = Rigs.sheet("Beasts", id), (Content.beast[id] :: any).rank or ""
	local rank = Content.rank[word]
	local order = if rank then rank.order elseif word == "DEVIL" then #Content.ranks + 2 else 0
	local tall = SIZE.low + SIZE.rank * order
	return math.min(1, tall / sheet.height, SIZE.wide / sheet.radius) * (if team > 1 then SIZE.team else 1)
end

-- Side by side, the first one in the middle.
local function standOf(at: CFrame, i: number, team: number): CFrame
	local x, z = 0, 0
	if team == 2 then
		x = if i == 1 then -3 else 3
	elseif i > 1 then
		x, z = if i == 2 then -5 else 5, 1.6
	end
	return at * CFrame.new(x, 0, z)
end

-- star = the stage of the bond between player and beast
local function actorOf(t: Trainer, id: string, star: number, i: number, team: number): Actor
	local home = standOf(front(t.stand, t.side), i, team)
	local from = Pose.where(t.player)
	local near = from ~= nil and ((from :: Vector3) - home.Position).Magnitude < 130
	local at = if near then CFrame.lookAt(Vector3.new((from :: Vector3).X, home.Position.Y, (from :: Vector3).Z), home.Position) else home
	local detail = if t.mine then 2 else 1
	local beast = Content.beast[id]
	if beast then
		local rig = Rigs.spawn("Beasts", id, { at = at, tier = star, detail = detail, colour = 1, scale = sizeOf(id, team) })
		if not near then
			rig:play("appear")
		end
		return { id = id, book = false, rig = rig, at = at, home = home, act = nil, clip = "idle", there = false, basic = beast.basic, big = beast.special, color = Content.magic(beast) }
	end
	-- no beast yet: the grimoire flies over and casts by itself
	local spells = Content.spellsOf(id)
	local rig = Rigs.spawn("Grimoires", id, { at = at * CFrame.new(0, 3.4, 0), tier = Pose.info(t.player).tier, detail = detail, colour = 1, scale = 0.8 })
	return {
		id = id, book = true, rig = rig, at = at, home = home, act = nil, clip = "idle", there = false,
		basic = spells.basic, big = spells.skill1, color = Content.element[Content.book[id].element],
	}
end

local function strike(t: Trainer, a: Actor, big: boolean)
	local attack, hit = if big then a.big else a.basic, t.stand.hit
	local flies = attack.shape == "bolt" or attack.shape == "chain"
	local c = Casting.of({
		attack = attack, color = a.color, stand = a.home.Position, hit = LEAD, seed = t.blow, step = if big then 3 else t.blow % 2 + 1, big = big, mine = false, arena = 60,
		to = Vector3.new(hit.X, if flies then hit.Y - 2.7 else a.home.Position.Y, hit.Z), -- effects aim at the chest, 2.7 above it
		socket = function(name: string?): CFrame
			return a.rig:socket(name)
		end,
	})
	local fx = attack.fx or attack.id
	a.rig:play(if a.book then (if big then "skill1" else "basic") else attack.clip or (if big then "special" else "attack"), { hit = LEAD, mirror = t.blow % 2 == 0 })
	a.act = { fx = fx, at = os.clock(), c = c }
	Fx.play(fx, c)
	if t.target.id == "stars" and t.stand.rig then
		t.stand.rig:play("call")
	end
	table.insert(t.due, { at = os.clock() + LEAD, big = big, from = a })
end

-- Runs to its place first. There it stays, except while an attack carries it to the target and back.
local function carry(t: Trainer, a: Actor, dt: number)
	local gap = a.home.Position - a.at.Position
	local left = Vector3.new(gap.X, 0, gap.Z)
	if left.Magnitude > 0.4 then
		local step = math.min(RUN * dt, left.Magnitude)
		a.at = CFrame.lookAt(a.at.Position + left.Unit * step, a.home.Position + left.Unit)
	elseif not a.there then
		a.there = true
		ring(a.home.Position, 5, a.color.glow)
		if Sound then
			Sound.play("train.start", { at = a.home.Position })
			Sound.play(a.id .. ".cry", { at = a.home.Position, volume = 0.7 })
		end
	end
	if a.there then
		a.at = a.at:Lerp(a.home, 1 - math.exp(-10 * dt))
	end
	local clip = if a.there or a.book then "idle" else "walk"
	if clip ~= a.clip then
		a.clip = clip
		a.rig:play(clip)
	end
	local at = a.at
	if a.act then
		local place, more = Pose.follow(a.act, at)
		at = place
		if not more then
			a.act = nil
		end
	end
	a.rig:move(if a.book then at * CFrame.new(0, 3.4 + 0.25 * math.sin(os.clock() * 2), 0) else at)
end

-- ───────────── blows ─────────────

-- The middle of a target, looking out at whoever stands in front of it.
local function face(t: Trainer): CFrame
	local hit, at = t.stand.hit, t.stand.at.Position
	return CFrame.lookAt(hit, Vector3.new(at.X, hit.Y, at.Z))
end

-- What has been won since the last numbers jumps out of the target. A light blow keeps a part back for the next heavy one.
local function gain(t: Trainer, big: boolean)
	local whole = math.floor(if big or t.bank < 5 then t.bank else t.bank * 0.7)
	if whole >= 1 then
		t.bank -= whole
		Gains.burst(face(t), t.stand.foot.Y, whole, t.wild, big)
	end
end

local function burst(t: Trainer, big: boolean, color: Types.Element)
	table.insert(bursts, { at = t.stand.hit, floor = t.stand.foot.Y, t = 0, wild = t.wild, big = big, mine = t.mine, color = color })
	Shards.burst(t.player, face(t), t.stand.foot.Y, t.wild, big, t.mine, Painter.low)
end

-- The blow lands: the target answers, and our own gain flies up.
local function land(t: Trainer, big: boolean, a: Actor)
	local hit, rig = t.stand.hit, t.stand.rig
	if rig then
		rig:play(if big then "big" else "hit")
	end
	if big then
		if rig then
			rig:flash(a.color.light)
		end
		ring(t.stand.foot, 9, a.color.glow)
	end
	if Sound then
		Sound.play("train.hit", { at = hit, heavy = big, volume = if t.mine then 1 else 0.5 })
	end
	burst(t, big, a.color)
	if t.mine then
		gain(t, big)
		if big and t.wild > Rules.free and Screen then
			Screen.shake(0.06 * (t.wild - Rules.free)) -- what Robux buy can be felt
		end
	end
end

-- Blows land on the server's clock, so everybody sees the same one at the same time, and yours land as the ring closes.
local function beat(t: Trainer)
	local target = t.target
	local n = math.floor((Workspace:GetServerTimeNow() + LEAD) / target.beat + (t.side - 1) * 0.23)
	if n ~= t.blow then
		t.blow = n
		local a = t.team[n % #t.team + 1]
		if a.there and not a.act then
			strike(t, a, n % target.every == 0)
		end
	end
	local due = t.due[1]
	if due and os.clock() >= due.at then
		table.remove(t.due, 1)
		land(t, due.big, due.from)
	end
end

-- ───────────── our own strikes ─────────────

-- Near your own station, with nothing else on the screen.
local function ready(t: Trainer?): boolean
	local at = Pose.where(me)
	return t ~= nil and at ~= nil and State.view.training ~= nil and (at - t.stand.hit).Magnitude < PLAY and not Stage.busy() and not (UI and UI.isOpen())
end

local function press()
	local t, training = drawn[me], State.view.training
	if not t or not training or not playing then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local grade, number = Rules.grade(t.target, now)
	if number <= struck then
		return
	end
	struck = number
	Actions.ask("Strike", math.max(0, math.floor((now - training.since) * 1000 + 0.5)))
	warm = math.clamp(warm + Rules.heat.up[grade], 0, Rules.heat.steps)
	YardMark.say(grade)
	local hit, rig = t.stand.hit, t.stand.rig
	if grade == "miss" then
		if Sound then
			Sound.play("ui.no", { at = hit })
		end
		return
	end
	local best = grade == "perfect"
	if rig then
		rig:play(if best then "big" else "hit")
		if best then
			rig:flash(PALE)
		end
	end
	ring(t.stand.foot, if best then 12 else 7, if best then PALE else GOLD)
	if best then
		Shards.burst(me, face(t), t.stand.foot.Y, t.wild, false, true, Painter.low)
	end
	gain(t, best)
	if Sound then
		Sound.play(if best then "train.gain" else "train.hit", { at = hit, heavy = best })
	end
	if Feel and best then
		Feel.at("hit", hit, PALE)
	end
	for _, a in if best and warm >= Rules.heat.steps then t.team else {} do -- fully warm: all of them leap at once
		if a.there and not a.act then
			strike(t, a, true)
		end
	end
end

local function onTraining(view: any, old: any)
	local training = view.training
	warm = if training then training.heat else 0
	if not training then
		struck = 0
	elseif old and training.found and training.found.n > (if old.found then old.found.n else 0) then
		local t, item = drawn[me], Content.lootItem[training.found.id]
		if t and item then
			table.insert(finds, { item = item, from = t.stand.hit, t = 0 })
			if UI then
				UI.toast(`Found: {item.name}`, "good")
			end
			if Sound then
				Sound.play("loot.drop", { at = t.stand.hit })
			end
		end
	end
end

-- A find jumps out of the target, turns in the light for a moment and flies to its player.
local function findings(d: any, dt: number, now: number)
	local to = Pose.where(me)
	for i = #finds, 1, -1 do
		local f = finds[i]
		f.t += dt
		if f.t >= 1.7 or not to then
			table.remove(finds, i)
			continue
		end
		local up, go = Ease.outCubic(math.min(f.t / 0.5, 1)), Ease.inQuad(math.clamp((f.t - 1) / 0.7, 0, 1))
		local at = (f.from + Vector3.new(0, 1 + 4 * up, 0)):Lerp(to, go)
		Look.draw(d, f.item.id, CFrame.new(at) * CFrame.Angles(0, now * 5, 0), now, 2.2 * up * (1 - 0.6 * go))
		d:sparks(at, f.t % 0.5, { n = 6, seed = i + math.floor(f.t * 2), color = f.item.light, speed = 8, life = 0.5, size = 0.18, gravity = 6 })
	end
end

-- How warm it is shows on the ground: one light for each step around the stone, and the ring that closes on it.
local LIGHTS = Rules.heat.steps
local function glow(d: any, t: Trainer, now: number, heat: number)
	local foot = CFrame.new(t.stand.foot + Vector3.new(0, 0.1, 0))
	for i = 1, heat do
		local a = i / LIGHTS * 2 * math.pi + now * 0.25
		d:ring(foot * CFrame.Angles(0, a, 0), 5.7, 0.36, if heat >= LIGHTS then PALE else GOLD, 0.9, 360 / LIGHTS - 12)
	end
	if heat > 0 then
		d:motes(foot, now, { n = heat * 2, radius = 5.4, height = 3 + heat * 0.7, color = if heat >= LIGHTS then PALE else GOLD, size = 0.22, period = 1.6 })
	end
end

-- What flies off the targets: sparks in the colour of the beast, and from the Robux stations more of them, with rays of
-- light that shoot up. The higher the station, the more there is to see.
local BURST = 0.7
local function fly(d: any, dt: number)
	for i = #bursts, 1, -1 do
		local b = bursts[i]
		b.t += dt
		local x = b.t / BURST
		if x >= 1 then
			table.remove(bursts, i)
			continue
		end
		local bought = b.wild > Rules.free
		local n = (3 + b.wild * (if bought then 2 else 1)) * (if b.big then 2 else 1)
		d:sparks(b.at, b.t, {
			n = if b.mine then n else math.ceil(n / 3), seed = i + b.wild, color = PALE, color2 = b.color.main, speed = 13 + 1.6 * b.wild, spread = 0.8, gravity = 34,
			size = 0.2 + 0.02 * b.wild, long = 2.4, life = BURST,
		})
		if bought and (b.big or b.mine) then
			local floor = Vector3.new(b.at.X, b.floor + 0.14, b.at.Z)
			d:ring(CFrame.new(floor), 3 + (6 + 2 * (b.wild - Rules.free)) * Ease.outCubic(x), 0.9 * (1 - x), PALE, 1 - x)
			local rays = if b.big then b.wild - Rules.free + 1 else 1
			for k = 1, rays do
				local a = k / rays * 2 * math.pi + b.wild
				local foot = floor + Vector3.new(math.cos(a), 0, math.sin(a)) * (if rays == 1 then 0 else 2.6)
				local tall = (if b.big then 16 else 8) * Ease.outCubic(x)
				d:beam(foot, foot + Vector3.new(0, tall, 0), 0.5 * (1 - x), if k % 2 == 0 then GOLD else PALE, 0.9 * (1 - x))
			end
		end
	end
end

local function play(d: any, now: number)
	local t = drawn[me]
	local on = ready(t)
	if on ~= playing then
		playing = on
		if on and t then
			YardMark.show(t.stand.hit, press)
		else
			YardMark.hide()
		end
	end
	if on and t then
		local pulse = Rules.pulse(t.target)
		local left = (math.floor(now / pulse) + 1) * pulse - now
		YardMark.move(left, Rules.warm(warm), State.view.yard.marks < 3)
		local x = left / 1.25
		if x < 1 then
			d:ring(CFrame.new(t.stand.foot + Vector3.new(0, 0.14, 0)), 5.7 + 8 * x, 0.3 + 0.3 * (1 - x), PALE, 1 - x)
		end
	end
end

-- The very first training: the book closes, so that the player sees the beast run off to its target.
local function seeOff(view: any, old: any)
	local training = view.training
	local owned = if training and not old then view.beasts[training.beast] else nil
	if owned and (owned.train or 0) == 0 and view.yard.marks == 0 and UI then
		UI.close()
	end
end

-- A beast of ours reaches its next training level.
local function onBeasts(view: any, old: any)
	local t = drawn[me]
	for _, a in if t and old then t.team else {} do
		local now, before = view.beasts[a.id], old[a.id]
		if now and before and Rules.beastLevel(now) > Rules.beastLevel(before) then
			a.rig:play("happy")
			ring(a.home.Position, 8, PALE)
			if Sound then
				Sound.play("train.best", { at = a.home.Position })
			end
			if Feel then
				Feel.at("levelUp", a.home.Position, a.color)
			end
		end
	end
end

-- ───────────── who is drawn ─────────────

local function make(near: Near): Trainer?
	local player = near.player
	local parts = string.split(near.key, "|")
	local station, stand = Rules.get(State.view, parts[1]), Stands.get(near.spot)
	if not station or not stand then
		return nil
	end
	local t: Trainer = {
		player = player, key = near.key, target = station.target, wild = Rules.wild(station), stand = stand, side = near.side, team = {}, blow = 0, due = {}, bank = 0, mine = player == me, hidden = {},
	}
	local ids = string.split(parts[2] or "", ",")
	if ids[1] == "" then
		ids = { player:GetAttribute("Book") :: any }
	end
	for i, word in ids do
		local id, star = string.match(word, "^(%w+):?(%d*)$")
		if id and (Content.beast[id] or Content.book[id]) then
			table.insert(t.team, actorOf(t, id, tonumber(star) or 0, i, #ids))
		end
	end
	ring(stand.foot, 7, GOLD)
	return t
end

local function drop(t: Trainer)
	for _, a in t.team do
		a.rig:Destroy()
	end
	for _, rig in t.hidden do
		rig:show(true)
	end
	drawn[t.player] = nil
end

-- Somebody came or went: the others who train at the same target move up.
local function moveTo(t: Trainer, side: number)
	if t.side ~= side then
		t.side = side
		for i, a in t.team do
			a.home, a.there = standOf(front(t.stand, side), i, #t.team), false
		end
	end
end

-- Beasts cannot be in two places: while they train, their player walks alone. The same goes for the book.
local function hideUsual(t: Trainer)
	local info = Pose.info(t.player)
	local usual: { any } = {}
	for _, a in t.team do
		local rig: any = if a.book then info.bookRig elseif a.id == info.beast then info.rig elseif a.id == info.second then info.secondRig else nil
		if rig then
			table.insert(usual, rig)
			rig:show(false)
		end
	end
	for _, rig in t.hidden do
		if not table.find(usual, rig) then
			rig:show(true)
		end
	end
	t.hidden = usual
end

-- Twice a second: who trains, and which of them are near enough.
local function look(eye: Vector3)
	local list: { Near } = {}
	for _, player in Players:GetPlayers() do
		local key = player:GetAttribute("Train")
		local station = if type(key) == "string" and State.view then Rules.get(State.view, string.match(key, "^%w+") or "") else nil
		local stand = if station then Stands.get(station.spot) else nil
		if station and stand then
			local far = (stand.foot - eye).Magnitude - (if drawn[player] then 12 else 0)
			if player == me or far < FAR then
				table.insert(list, { player = player, key = key :: string, spot = station.spot, far = if player == me then -1000 else far, side = 1 })
			end
		end
	end
	table.sort(list, function(a: Near, b: Near)
		return if a.far == b.far then a.player.UserId < b.player.UserId else a.far < b.far
	end)
	local keep, there = {}, {}
	for i = 1, math.min(#list, if Painter.low then MOST.low else MOST.full) do
		local one = list[i]
		there[one.spot] = (there[one.spot] or 0) + 1
		one.side = there[one.spot]
		if one.side <= #SIDES then
			keep[one.player] = one
		end
	end
	for player, t in table.clone(drawn) do
		local one: Near? = keep[player]
		if not one or one.key ~= t.key then
			drop(t)
		end
	end
	for player, one in keep do
		local t = drawn[player]
		if not t then
			t = make(one) :: any
			drawn[player] = t :: any
		end
		if t then
			moveTo(t, one.side)
			hideUsual(t)
		end
	end
end

-- Standing on a plate is enough: the beasts begin there, unless they are already at a better station.
local stood: Stands.Stand? = nil
local function stand()
	local at, view = Pose.where(me), State.view
	local under = if at then Stands.under(at) else nil
	if under ~= stood and view then
		stood = under
		local now = Rules.get(view, view.yard.target) -- also in the moment in which they change places
		if under and under.station.open and (not now or now.times < under.station.times) then
			Actions.ask("Train", under.station.id, view.yard.beast)
		end
	end
end

local wait = 0
local function step(dt: number, eye: CFrame)
	wait -= dt
	if wait <= 0 then
		wait = 0.5
		look(eye.Position)
		stand()
	end
	local own, training = drawn[me], State.view and State.view.training
	if own and training then
		own.bank += training.rate / 60 * dt
	end
	for _, t in drawn do
		for _, a in t.team do
			carry(t, a, dt)
		end
		if #t.team > 0 then
			beat(t)
		end
	end
	local now = Workspace:GetServerTimeNow()
	local some = #rings + #bursts > 0 or Shards.busy() or next(drawn) ~= nil
	if some or paint.busy then
		paint.busy = some
		layer:open()
		play(paint.d, now)
		fly(paint.d, dt)
		Shards.draw(paint.d, dt, Pose.where)
		findings(paint.d, dt, now)
		for player, t in drawn do
			local heat = if t.mine then warm else tonumber(player:GetAttribute("Heat")) or 0
			glow(paint.d, t, now, heat)
		end
		for i = #rings, 1, -1 do
			local r = rings[i]
			r.t += dt / 0.6
			if r.t >= 1 then
				table.remove(rings, i)
			else
				paint.d:ring(CFrame.new(r.at + Vector3.new(0, 0.12, 0)), 1 + r.wide * Ease.outCubic(r.t), 0.6 * (1 - r.t) + 0.04, r.color, 1 - r.t)
			end
		end
		layer:close()
	elseif playing then
		playing = false
		YardMark.hide()
	end
end

function Yard.start()
	local controllers = script.Parent
	Rigs = Try.load(controllers, "Rigs")
	Screen, Sound, UI = Try.load(controllers, "Screen"), Try.load(controllers, "Sound"), Try.load(script.Parent.Parent, "UI")
	local effects: any = script.Parent.Parent:FindFirstChild("Fx")
	Fx, Feel = Try.load(script.Parent.Parent, "Fx"), effects and Try.load(effects:FindFirstChild("Common"), "Feel")
	if not Rigs or not Fx then
		return
	end
	local own = Painter.layer()
	layer, paint = own, { d = own:draw(), busy = false }
	Painter.each(0, step)
	State.on("training", onTraining)
	State.on("training", seeOff)
	State.on("beasts", onBeasts)
	Stands.start()
	Gains.start()
	Auras.start()
end

return Yard
