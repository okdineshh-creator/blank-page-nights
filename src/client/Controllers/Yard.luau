--!strict
-- The training yard on a phone: every trainer's beasts run to their place and strike their target, for all to see.
-- What it pays is the server's business. This file draws it, and shows the golden mark to tap.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Ease = require(Shared.Kit.Ease)
local Rules = require(Shared.Rules.Yard)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Types = require(Shared.Types)
local Actions: any = require(script.Parent.Actions)
local Casting = require(script.Parent.Casting)
local Painter = require(script.Parent.Painter)
local Pose = require(script.Parent.Pose)
local State = require(script.Parent.State)
local YardMark = require(script.Parent.YardMark)

type Actor = {
	id: string, book: boolean, rig: any, at: CFrame, home: CFrame, act: any, clip: string, there: boolean,
	basic: Types.Attack, big: Types.Attack, color: Types.Element,
}
type Spot = { at: CFrame, hit: Vector3, top: number, own: Instance? } -- own = the world's war post, there while nobody trains
type Trainer = {
	player: Player, key: string, place: number, target: Rules.Target, spot: Spot, rig: any, team: { Actor },
	blow: number, due: { { at: number, big: boolean, from: Actor } }, bank: number, mine: boolean, hidden: any,
}
type Near = { player: Player, key: string, far: number }

local Yard = {}

local LEAD = 0.45 -- seconds a blow is on its way. The falling star needs exactly as long, see Looks/Targets/stars
local MOST = { full = 12, low = 5 } -- trainers drawn at once, the nearest first
local FAR = 170 -- studs. Nobody is drawn beyond
local RUN = 44 -- studs a second a beast runs to its place
local SIZE = { one = 0.8, more = 0.62, wide = 4.2 } -- how big beasts are here, alone or in a team, and their widest radius
local GOLD, PALE = Theme.Color.gold, Theme.Color.goldPale

local me = Players.LocalPlayer
local drawn: { [Player]: Trainer } = {}
local Rigs: any, Fx: any, Feel: any, Screen: any, Sound: any = nil, nil, nil, nil, nil
local paint: any, layer: any = nil, nil -- rings and light of our own
local rings: { { at: Vector3, t: number, wide: number, color: Color3 } } = {}

-- ───────────── places ─────────────

local function hub(): Instance?
	local world = Workspace:FindFirstChild("World")
	return world and world:FindFirstChild(Content.areas[1].id)
end

local function spotOf(place: number): Spot?
	local home = hub()
	local spots, named = home and home:FindFirstChild("Spots"), home and home:FindFirstChild("Named")
	local part = spots and spots:FindFirstChild(string.format("Train%02d", place))
	if not part or not part:IsA("BasePart") then
		return nil
	end
	local at = part.CFrame
	local hit = part:GetAttribute("Hit")
	return {
		at = at, hit = if typeof(hit) == "Vector3" then hit else (at * CFrame.new(0, 5, -12)).Position,
		top = tonumber(part:GetAttribute("Top")) or 0, own = named and named:FindFirstChild(string.format("Target%02d", place)),
	}
end

-- The world's own post steps aside while another target stands in its place.
local function aside(t: Trainer, away: boolean)
	local own = t.spot.own
	if own then
		for _, part in own:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = if away then 1 else 0
			end
		end
	end
end

local function ring(at: Vector3, wide: number, color: Color3)
	table.insert(rings, { at = at, t = 0, wide = wide, color = color })
end

-- ───────────── beasts ─────────────

local function sizeOf(id: string, team: number): number
	local sheet = Rigs.sheet("Beasts", id)
	return math.min(if team > 1 then SIZE.more else SIZE.one, SIZE.wide / math.max(sheet.radius, 1))
end

-- Side by side, the first one in the middle.
local function standOf(spot: Spot, i: number, team: number): CFrame
	local x, z = 0, 0
	if team == 2 then
		x = if i == 1 then -2.4 else 2.6
	elseif i > 1 then
		x, z = if i == 2 then -4 else 4, 1.6
	end
	local at = (spot.at * CFrame.new(x, 0, z)).Position
	return CFrame.lookAt(at, Vector3.new(spot.hit.X, at.Y, spot.hit.Z))
end

-- star = the stage of the bond between player and beast
local function actorOf(t: Trainer, id: string, star: number, i: number, team: number): Actor
	local home = standOf(t.spot, i, team)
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
		return { id = id, book = false, rig = rig, at = at, home = home, act = nil, clip = "idle", there = false, basic = beast.basic, big = beast.special, color = Content.element[beast.element] }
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
	local attack, hit = if big then a.big else a.basic, t.spot.hit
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
	if t.target.id == "stars" then
		t.rig:play("call")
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

-- Shows what so many seconds of training are worth. Less than one is kept for the next time.
local function gain(t: Trainer, seconds: number, big: boolean)
	local training = State.view and State.view.training
	if training and Screen then
		t.bank += training.rate / 60 * seconds
		if t.bank >= 1 then
			Screen.number(t, t.spot.hit + Vector3.new(0, 2.5, 0), math.floor(t.bank), { sign = "+", color = if big then PALE else GOLD, big = big })
			t.bank %= 1
		end
	end
end

-- The blow lands: the target answers, and our own gain flies up.
local function land(t: Trainer, big: boolean, a: Actor)
	local hit = t.spot.hit
	t.rig:play(if big then "big" else "hit")
	if big then
		t.rig:flash(a.color.light)
		ring(Vector3.new(hit.X, t.spot.top, hit.Z), 9, a.color.glow)
	end
	if Sound then
		Sound.play("train.hit", { at = hit, heavy = big, volume = if t.mine then 1 else 0.5 })
	end
	if t.mine then
		-- every blow is worth the same share of what the server pays, a big one as much as `big` of them
		local target = t.target
		local one = target.beat * target.every / (target.every - 1 + target.big)
		gain(t, one * (if big then target.big else 1), big)
	end
end

-- Blows come on the server's clock, so everybody sees the same one at the same time.
local function beat(t: Trainer)
	local target = t.target
	local n = math.floor((Workspace:GetServerTimeNow() + LEAD) / target.beat + t.place * 0.37)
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

-- ───────────── our own training ─────────────

-- A tap on the golden mark: all of the team leaps at the target at once.
local function tapped(t: Trainer, id: number, at: Vector3, streak: number)
	Actions.ask("Mark", id)
	local worth = Rules.mark.worth
	gain(t, worth[math.min(streak + 1, #worth)], true)
	if Sound then
		Sound.play("train.gain", { at = at })
	end
	if Feel then
		Feel.at("hit", at, PALE)
	end
	for _, a in t.team do
		if a.there and not a.act then
			strike(t, a, true)
		end
	end
end

-- The server says when a mark is up. Where it sits on the target is up to its number.
local function onTraining(view: any)
	local t, training = drawn[me], view.training
	local mark = training and training.mark
	if not mark or not t then
		YardMark.hide()
	elseif YardMark.id() ~= mark.id then
		local left = mark.til - Workspace:GetServerTimeNow()
		if left > 0.3 then
			local x, y = Ease.rand(mark.id * 3.7) - 0.5, Ease.rand(mark.id * 5.1) - 0.35
			local at = t.spot.hit + t.spot.at:VectorToWorldSpace(Vector3.new(x * 5, y * 4.5, 1.6))
			YardMark.show(mark.id, left, at, training.streak, function()
				tapped(t, mark.id, at, training.streak)
			end)
		end
	end
end

-- The very first training: the book closes, so that the player sees the beast run off to its target.
local function seeOff(view: any, old: any)
	local training = view.training
	local owned = if training and not old then view.beasts[training.beast] else nil
	if owned and (owned.train or 0) == 0 and view.yard.marks == 0 then
		local UI = Try.load(script.Parent.Parent, "UI")
		if UI then
			UI.close()
		end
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

local function make(player: Player, key: string): Trainer?
	local parts = string.split(key, "|")
	local place, target = tonumber(parts[1]), Rules.get(parts[2] or "")
	local spot = place and spotOf(place)
	if not place or not target or not spot then
		return nil
	end
	local mine = player == me
	local at = CFrame.lookAt(Vector3.new(spot.hit.X, spot.top, spot.hit.Z), Vector3.new(spot.at.X, spot.top, spot.at.Z))
	local rig = Rigs.spawn("Targets", target.id, { at = at, detail = if mine then 3 else 2, colour = 1, scale = 1 })
	rig:play("appear")
	local t: Trainer = { player = player, key = key, place = place, target = target, spot = spot, rig = rig, team = {}, blow = 0, due = {}, bank = 0, mine = mine, hidden = nil }
	local ids = string.split(parts[3] or "", ",")
	if ids[1] == "" then
		ids = { player:GetAttribute("Book") :: any }
	end
	for i, word in ids do
		local id, star = string.match(word, "^(%w+):?(%d*)$")
		if id and (Content.beast[id] or Content.book[id]) then
			table.insert(t.team, actorOf(t, id, tonumber(star) or 0, i, #ids))
		end
	end
	aside(t, true)
	ring(at.Position, 7, GOLD)
	return t
end

local function drop(t: Trainer)
	for _, a in t.team do
		a.rig:Destroy()
	end
	t.rig:Destroy()
	aside(t, false)
	if t.hidden then
		t.hidden:show(true)
	end
	drawn[t.player] = nil
end

-- The beast cannot be in two places: while it trains, its player walks alone. The same goes for the book.
local function hideUsual(t: Trainer)
	local info = Pose.info(t.player)
	local usual = nil
	for _, a in t.team do
		if a.book then
			usual = info.bookRig
		elseif a.id == info.beast then
			usual = info.rig
		end
	end
	if t.hidden and t.hidden ~= usual then
		t.hidden:show(true)
	end
	t.hidden = usual
	if usual and usual.show then
		usual:show(false)
	end
end

-- Twice a second: who trains, and which of them are near enough.
local function look(eye: Vector3)
	local list: { Near } = {}
	for _, player in Players:GetPlayers() do
		local key = player:GetAttribute("Train")
		local spot = if type(key) == "string" then spotOf(tonumber(string.match(key, "^%d+")) or 0) else nil
		if spot then
			local far = (spot.at.Position - eye).Magnitude - (if drawn[player] then 12 else 0)
			if player == me or far < FAR then
				table.insert(list, { player = player, key = key :: string, far = if player == me then 0 else far })
			end
		end
	end
	table.sort(list, function(a: Near, b: Near)
		return a.far < b.far
	end)
	local keep = {}
	for i = 1, math.min(#list, if Painter.low then MOST.low else MOST.full) do
		keep[list[i].player] = list[i].key
	end
	for player, t in table.clone(drawn) do
		if keep[player] ~= t.key then
			drop(t)
		end
	end
	for player, key in keep do
		local t = drawn[player]
		if not t then
			t = make(player, key) :: any
			drawn[player] = t :: any
		end
		if t then
			hideUsual(t)
		end
	end
end

local wait = 0
local function step(dt: number, eye: CFrame)
	wait -= dt
	if wait <= 0 then
		wait = 0.5
		look(eye.Position)
	end
	for _, t in drawn do
		for _, a in t.team do
			carry(t, a, dt)
		end
		if #t.team > 0 then
			beat(t)
		end
	end
	if #rings > 0 or paint.busy then
		paint.busy = #rings > 0
		layer:open()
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
	end
end

function Yard.start()
	local controllers = script.Parent
	Rigs = Try.load(controllers, "Rigs")
	Screen, Sound = Try.load(controllers, "Screen"), Try.load(controllers, "Sound")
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
end

return Yard
