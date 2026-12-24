--!strict
-- The fighting in one run, as plain numbers: no parts and no remotes, so a test can play an hour in seconds.
-- Runs.luau feeds in places and rounds; everything that happens goes out through emit(event, fields, onlyFor).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Feel = require(Shared.Kit.Feel)
local Net = require(Shared.Net)
local Combo = require(Shared.Rules.Combo)
local Shapes = require(Shared.Rules.Shapes)
local Types = require(Shared.Types)

type Attack = Types.Attack

-- What a player brings into a fight. Worked out by Stats.luau from the saved profile.
export type Stats = {
	book: number, -- damage of one second of book magic
	power: number, -- the power level: book plus beasts
	health: number,
	level: number,
	spells: Types.SpellSet,
	beast: string?, share: number, -- the beast at your side and its part of your power
	second: string?, secondShare: number,
	speed: number, -- how much shorter waits are, 0 to 0.4
	ultimate: number, -- how much sooner the ultimate is back
}

export type Fighter = {
	id: number, stats: Stats, x: number, z: number, face: number, here: boolean,
	hp: number, max: number, down: boolean, auto: boolean,
	ready: { [string]: number }, busyUntil: number, safeUntil: number, stunUntil: number, graceUntil: number,
	hurtAt: number, healAt: number, tellAt: number, beastAt: number, secondAt: number,
	step: number, stepAt: number, -- the combo of basic spells
	dodgedAt: number, edgeUntil: number, -- after a perfect dodge the next attack is stronger until then
	trail: { { number } },
}

export type Foe = {
	id: number, kind: string, content: string, x: number, z: number, face: number, hp: number, max: number, state: number,
	body: number, speed: number, reach: number, role: string, boss: boolean, captain: boolean, damage: number,
	attacks: { Attack }, ready: { [string]: number }, nextAt: number, last: string,
	phase: number, phases: { number }, busyUntil: number, strikeAt: number, stunUntil: number, slowUntil: number, slow: number,
	dash: { Shapes.Piece }?, helper: boolean, chain: number, liftAt: number,
	post: { number }, strollAt: number, strollTo: { number }?, look: number, -- what it does while nobody is there
}

-- One attack of a player: who it is from, how hard it hits, and what it does to those it touches.
type Blow = {
	fighter: Fighter, attack: Attack, amount: number, source: string, target: Foe,
	heavy: boolean, -- the third basic spell of a row: splashes and throws
	ultimate: boolean, -- knocks a boss off balance
	hitAt: number, -- the moment of its first hit
}
type Active = {
	foe: Foe?, blow: Blow?, attack: Attack, pieces: { Shapes.Piece },
	done: { boolean }, struck: { { [number]: boolean } }, ends: number,
}
type Flight = { at: number, target: number, blow: Blow, x: number, z: number }

export type Emit = (event: string, fields: { [any]: any }, onlyFor: number?) -> ()

local S = Net.State
local C, F = Config.Cast, Config.Fight
local max, min, sqrt, abs = math.max, math.min, math.sqrt, math.abs

local Fight = {}
Fight.__index = Fight

export type Fight = typeof(setmetatable({} :: {
	x: number, z: number, radius: number, now: number, rng: () -> number, emit: Emit,
	fighters: { [number]: Fighter }, foes: { [number]: Foe }, actives: { Active }, flights: { Flight },
	nextId: number, holdUntil: number, awaySince: number?, attackers: number, kind: string, foePower: number,
}, Fight))

local function gap(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = ax - bx, az - bz
	return sqrt(dx * dx + dz * dz)
end

-- attackers: how many knights may wind up at the same moment
function Fight.new(o: { x: number, z: number, radius: number, emit: Emit, rng: () -> number, now: number, attackers: number? }): Fight
	return setmetatable({
		x = o.x, z = o.z, radius = o.radius, now = o.now, rng = o.rng, emit = o.emit,
		fighters = {}, foes = {}, actives = {}, flights = {}, nextId = 0, holdUntil = 0, awaySince = nil :: number?,
		attackers = o.attackers or F.attackers, kind = "none", foePower = 0,
	}, Fight)
end

-- ───────────────────────── players ─────────────────────────

function Fight.join(self: Fight, id: number, stats: Stats): Fighter
	local f: Fighter = {
		id = id, stats = stats, x = self.x, z = self.z + self.radius, face = 0, here = false,
		hp = stats.health, max = stats.health, down = false, auto = false,
		ready = {}, busyUntil = 0, safeUntil = 0, stunUntil = 0, graceUntil = 0,
		hurtAt = 0, healAt = 0, tellAt = 0, beastAt = 0, secondAt = 0,
		step = 0, stepAt = 0, dodgedAt = 0, edgeUntil = 0, trail = {},
	}
	self.fighters[id] = f
	return f
end

function Fight.quit(self: Fight, id: number)
	self.fighters[id] = nil
	for i = #self.actives, 1, -1 do
		local blow = self.actives[i].blow
		if blow and blow.fighter.id == id then
			table.remove(self.actives, i)
		end
	end
end

-- New numbers in the middle of a fight, for example after a level up. Health keeps its share, or fills up.
function Fight.stats(self: Fight, id: number, stats: Stats, fill: boolean?)
	local f = self.fighters[id]
	if not f then
		return
	end
	local share = if fill then 1 else f.hp / f.max
	f.stats, f.max = stats, stats.health
	if not f.down then
		f.hp = max(1, stats.health * share)
		self.emit("heal", { hp = f.hp, max = f.max }, id)
	end
end

-- The place the server sees the player at, every step.
function Fight.place(self: Fight, id: number, x: number, z: number, face: number)
	local f = self.fighters[id]
	if f then
		f.x, f.z, f.face = x, z, face
		f.here = if self.kind == "barrier" then true else gap(x, z, self.x, self.z) <= self.radius + F.edge
	end
end

local function placeAt(f: Fighter, at: number): (number, number)
	for i = #f.trail, 1, -1 do
		if f.trail[i][1] <= at then
			return f.trail[i][2], f.trail[i][3]
		end
	end
	return f.x, f.z
end

function Fight.up(self: Fight, id: number)
	local f = self.fighters[id]
	if f then
		f.down, f.hp, f.stunUntil = false, f.max, 0
		f.safeUntil = max(f.safeUntil, self.now + 1.5)
		self.emit("up", { hp = f.hp }, id)
	end
end

function Fight.allDown(self: Fight): boolean
	for _, f in self.fighters do
		if not f.down then
			return false
		end
	end
	return next(self.fighters) ~= nil
end

-- ───────────────────────── casting ─────────────────────────

-- The attack behind a button, how hard it hits for 1 damage, and where it comes from.
function Fight.attackOf(f: Fighter, slot: string): (Attack?, number, string)
	local s = f.stats
	if slot == "special" then
		local beast = s.beast and Content.beast[s.beast]
		if beast then
			return beast.special, s.book * s.share, "beast"
		end
		return nil, 0, ""
	elseif slot == "ultimate" then
		local beast = s.beast and Content.beast[s.beast]
		if beast then
			return beast.ultimate, s.power, "beast"
		end
		return s.spells.burst, s.book, "book"
	elseif slot == "basic" or (slot == "skill1" or slot == "skill2") and s.level >= (Config.Skill :: any)[slot] then
		return (s.spells :: any)[slot], s.book, "book"
	end
	return nil, 0, ""
end

function Fight.wait(f: Fighter, slot: string, attack: Attack): number
	local s = f.stats
	return attack.cooldown * (1 - (if slot == "ultimate" then s.ultimate else s.speed))
end

local function touchable(foe: Foe, x: number, z: number): number
	return if foe.kind == "barrier" then abs(z - foe.z) else max(0, gap(foe.x, foe.z, x, z) - foe.body)
end

-- The tapped enemy if it is close enough, else bosses first, else the nearest.
function Fight.target(self: Fight, f: Fighter, wanted: number?): Foe?
	local pick = wanted and self.foes[wanted]
	if pick and touchable(pick, f.x, f.z) <= C.reach then
		return pick
	end
	local best: Foe?, bestScore = nil, math.huge
	for _, foe in self.foes do
		local d = touchable(foe, f.x, f.z)
		if d <= C.reach then
			local score = d - (if foe.boss then 1000 else 0)
			if score < bestScore then
				best, bestScore = foe, score
			end
		end
	end
	return best
end

local function nearest(self: Fight, x: number, z: number, reach: number, skip: { [number]: boolean }?): Foe?
	local best: Foe?, bestD = nil, reach
	for id, foe in self.foes do
		if not (skip and skip[id]) then
			local d = touchable(foe, x, z)
			if d <= bestD then
				best, bestD = foe, d
			end
		end
	end
	return best
end

local function send(self: Fight, blow: Blow, target: Foe, at: number)
	table.insert(self.flights, { at = at, target = target.id, blow = blow, x = target.x, z = target.z })
end

-- The same number of empty lists as there are pieces, to remember who each piece has hit.
local function nobody(count: number): { { [number]: boolean } }
	local out: { { [number]: boolean } } = {}
	for i = 1, count do
		out[i] = {}
	end
	return out
end

local function launch(self: Fight, blow: Blow, lead: number, step: number?, short: boolean?)
	local now, f, attack, target = self.now, blow.fighter, blow.attack, blow.target
	local x, z = f.x, f.z
	local tx, tz = target.x, target.z
	if target.kind == "barrier" then
		tx = max(target.x - target.body, min(target.x + target.body, x))
	end
	local face = Shapes.faceTo(x, z, tx, tz)
	local hitAt = now + lead
	local spots: { { number } }? = nil
	if attack.shape == "bolt" then
		-- a spell flies, a beast's attack always takes the same time so its move can be read
		local function flight(toX: number, toZ: number): number
			return if blow.source == "book" then C.lead + gap(x, z, toX, toZ) / (attack.speed or 80) else lead
		end
		hitAt = now + flight(tx, tz)
		blow.hitAt = hitAt
		send(self, blow, target, hitAt)
		local count = attack.count or 1
		if count > 1 then
			-- a flock spreads over everyone in reach and comes back to the first target
			local order, skip = { target }, { [target.id] = true }
			while #order < count do
				local other = nearest(self, tx, tz, 40, skip)
				if not other then
					break
				end
				skip[other.id] = true
				table.insert(order, other)
			end
			spots = { { tx, tz } }
			for i = 2, count do
				local to = order[(i - 1) % #order + 1]
				spots[i] = { to.x, to.z }
				send(self, blow, to, now + flight(to.x, to.z) + (i - 1) * (attack.gap or 0.08))
			end
		end
	elseif attack.shape == "chain" then
		local at: Foe?, skip = target, {}
		local line = {}
		for i = 1, attack.count or 3 do
			if not at then
				break
			end
			skip[at.id] = true
			line[i] = { at.x, at.z }
			send(self, blow, at, hitAt + (i - 1) * 0.07)
			at = nearest(self, at.x, at.z, attack.range or 16, skip)
		end
		spots = line
	else
		spots = Shapes.spots(attack, tx, tz, self.x, self.z, self.radius, self.rng)
		local aim: Shapes.Aim = { x = x, z = z, face = face, tx = tx, tz = tz, hitAt = hitAt, spots = spots, arena = self.radius }
		local pieces = Shapes.pieces(attack, aim)
		table.insert(self.actives, {
			foe = nil, blow = blow, attack = attack, pieces = pieces, done = {}, struck = nobody(#pieces), ends = hitAt + Shapes.length(attack),
		})
	end
	self.emit("cast", {
		by = f.id, attack = attack.id, x = x, z = z, face = face, tx = tx, tz = tz, target = target.id, hitAt = hitAt,
		spots = spots, short = short or nil, step = step, source = blow.source,
	})
end

-- The boost of a perfect dodge, used up by the attack it goes into.
local function edge(f: Fighter, now: number): number
	if now < f.edgeUntil then
		f.edgeUntil = 0
		return C.perfectBoost
	end
	return 1
end

-- One press of a button. Returns true if something was cast.
function Fight.cast(self: Fight, id: number, slot: string, wanted: number?): boolean
	local f = self.fighters[id]
	local now = self.now
	if not f or f.down or not f.here or now < f.stunUntil or (slot ~= "basic" and now < f.busyUntil) then
		return false
	end
	local attack, power, source = Fight.attackOf(f, slot)
	if not attack then
		return false
	end
	local step = if slot == "basic" then Combo.step(f.step, now - f.stepAt) else nil
	local wait = if step then Combo.wait(step, f.stats.speed) else Fight.wait(f, slot, attack)
	local ready = f.ready[slot] or 0
	if now < ready - max(wait * C.early, C.earlyLeast) then
		return false
	end
	local target = self:target(f, wanted)
	if not target then
		return false
	end
	f.ready[slot] = max(now, ready) + wait
	local short = false
	local lead = attack.warn or C.windup
	if slot == "ultimate" then
		short = f.auto and not target.captain
		local beast = source == "beast"
		lead = if short then C.shortHit elseif beast then C.ultimateHit else C.burstHit
		local hold = if short then C.shortHold elseif beast then C.ultimateHold else C.burstHold
		self.holdUntil = max(self.holdUntil, now + hold)
		f.safeUntil = max(f.safeUntil, now + (if beast and not short then C.safeAfterUltimate else hold + 0.5))
		f.busyUntil = now + lead
	elseif step then
		f.step, f.stepAt = step, now
	else
		f.busyUntil = now + C.between
	end
	launch(self, {
		fighter = f, attack = attack, source = source, target = target, heavy = step == 3, ultimate = slot == "ultimate", hitAt = now + lead,
		amount = attack.damage * power * edge(f, now) * (if step then C.combo[step] else 1),
	}, lead, step, short)
	if slot ~= "basic" then
		self.emit("cool", { slot = slot, left = f.ready[slot] - now, length = wait }, id)
	end
	return true
end

function Fight.dodge(self: Fight, id: number): boolean
	local f = self.fighters[id]
	local now = self.now
	if not f or f.down or now < (f.ready.dodge or 0) - 0.2 then
		return false
	end
	f.ready.dodge, f.dodgedAt = now + C.dodge, now
	f.safeUntil = max(f.safeUntil, now + C.dodgeSafe + C.mercy)
	self.emit("cool", { slot = "dodge", left = C.dodge, length = C.dodge }, id)
	return true
end

-- ───────────────────────── enemies ─────────────────────────

local function spawnFoe(self: Fight, o: { [string]: any }): Foe
	self.nextId = self.nextId % 60000 + 1
	local now = self.now
	local foe: Foe = {
		id = self.nextId, kind = o.kind, content = o.content, x = o.x, z = o.z, face = Shapes.faceTo(o.x, o.z, self.x, self.z),
		hp = o.hp, max = o.hp, state = S.spawn, body = o.body or 1.5, speed = o.speed or 10, reach = o.reach or 8, role = o.role or "light",
		boss = o.boss == true, captain = o.captain == true, damage = self.foePower, attacks = o.attacks or {}, ready = {},
		nextAt = now + (o.wait or 1), last = "", phase = o.phase or 1, phases = o.phases or {},
		busyUntil = now + (o.enter or 0.5), strikeAt = 0, stunUntil = 0, slowUntil = 0, slow = 1, dash = nil, helper = o.helper == true,
		chain = 0, liftAt = 0, post = { o.x, o.z }, strollAt = 0, strollTo = nil, look = 0,
	}
	self.foes[foe.id] = foe
	return foe
end

local function card(foe: Foe)
	return { id = foe.id, kind = foe.kind, content = foe.content, x = foe.x, z = foe.z, face = foe.face, hp = foe.hp, max = foe.max }
end

-- A place inside the circle, `far` studs from its middle.
local function around(self: Fight, turn: number, far: number): (number, number)
	return self.x + math.cos(turn) * far, self.z + math.sin(turn) * far
end

-- The side of the circle away from the players, as an angle.
local function farSide(self: Fight): number
	for _, f in self.fighters do
		local dx, dz = self.x - f.x, self.z - f.z
		if dx * dx + dz * dz > 16 then
			return math.atan2(dz, dx)
		end
	end
	return -math.pi / 2
end

-- Puts the enemies of a round into the circle. health and recommended come from Runs.
function Fight.begin(self: Fight, info: { kind: string, knights: { [string]: number }?, boss: string?, beast: string?, enraged: boolean? }, recommended: number, health: number)
	self:clear()
	self.kind = info.kind
	self.foePower = recommended * Config.Power.healthPerPower * F.enemyDamage
	local list = {}
	local side = farSide(self)
	if info.kind == "wave" and info.knights then
		local line, weight = {}, 0
		for id, count in info.knights do
			for _ = 1, count do
				table.insert(line, id)
				weight += Content.knight[id].health
			end
		end
		table.sort(line)
		for i, id in line do
			local k = Content.knight[id]
			-- a loose crowd: every one somewhere else, casters at the back
			local spread = (i - (#line + 1) / 2) * 0.42 + (self.rng() - 0.5) * 0.3
			local x, z = around(self, side + spread, self.radius * (if k.role == "caster" then 0.7 else 0.38) + self.rng() * 12)
			table.insert(list, card(spawnFoe(self, {
				kind = "knight", content = id, x = x, z = z, hp = max(1, math.floor(health * k.health / weight + 0.5)),
				body = if k.role == "heavy" then 2.6 else 1.6, speed = k.speed, reach = k.reach, role = k.role, attacks = { k.attack },
				wait = 0.9 + i * 0.35 + self.rng() * 0.8, enter = 0.5 + i * 0.07,
			})))
		end
	elseif info.boss then
		local b = Content.boss[info.boss]
		local x, z = around(self, side, self.radius * 0.45)
		table.insert(list, card(spawnFoe(self, {
			kind = "boss", content = b.id, x = x, z = z, hp = math.floor(health + 0.5), body = if b.kind == "captain" then 4.2 else 3.4,
			speed = b.speed, reach = b.reach, role = "boss", boss = true, captain = b.kind == "captain", attacks = b.attacks,
			phases = b.phases, phase = if info.enraged then #b.phases + 1 else 1, wait = 2.2, enter = 1.6,
		})))
	elseif info.beast then
		local b = Content.beast[info.beast]
		local x, z = around(self, side, self.radius * 0.5)
		table.insert(list, card(spawnFoe(self, {
			kind = "beast", content = b.id, x = x, z = z, hp = math.floor(health + 0.5), body = 3.4, speed = b.wild.speed, reach = b.wild.reach,
			role = "boss", boss = true, captain = true, attacks = b.wild.attacks, wait = 2.2, enter = 1.6,
		})))
	end
	self.emit("spawn", list)
end

-- The wall in front of an area. It stands still and every spell reaches it.
function Fight.wall(self: Fight, content: string, x: number, z: number, width: number, health: number): Foe
	self:clear()
	self.kind = "barrier"
	local foe = spawnFoe(self, { kind = "barrier", content = content, x = x, z = z, hp = math.floor(health + 0.5), body = width / 2, enter = 0 })
	foe.state = S.idle
	self.emit("barrier", { id = foe.id, x = x, z = z, hp = foe.hp, max = foe.max, crack = 0 })
	return foe
end

function Fight.clear(self: Fight)
	table.clear(self.foes)
	table.clear(self.actives)
	table.clear(self.flights)
	self.holdUntil = 0
	self.awaySince = nil
	self.kind = "none"
end

function Fight.left(self: Fight): number
	local n = 0
	for _, foe in self.foes do
		if not foe.helper then
			n += 1
		end
	end
	return n
end

function Fight.crack(foe: Foe): number
	local share = foe.hp / foe.max
	return if share <= 0 then 3 elseif share <= 0.34 then 2 elseif share <= 0.67 then 1 else 0
end

local function drop(self: Fight, foe: Foe)
	self.foes[foe.id] = nil
	for i = #self.actives, 1, -1 do
		if self.actives[i].foe == foe then
			table.remove(self.actives, i)
		end
	end
end

-- What a hit does besides damage: a stun, a knight thrown into the air, or a boss knocked off balance.
-- Whoever is already swinging finishes the swing. Kit.Feel says which hits throw and how long that takes.
local function shake(self: Fight, blow: Blow, foe: Foe): (number?, number?, boolean?)
	local now, stun = self.now, blow.attack.stun
	local swinging = now < foe.busyUntil
	if foe.boss and swinging then
		return nil, nil, nil
	end
	if stun then
		stun = stun * (if foe.boss then F.bossStun else 1)
		foe.stunUntil = max(foe.stunUntil, now + stun)
	end
	if foe.boss then
		if blow.ultimate then
			foe.stunUntil = max(foe.stunUntil, now + F.stagger)
		end
		return stun, nil, blow.ultimate or nil
	end
	local power = Feel.power(blow.attack, blow.heavy, now - blow.hitAt)
	if power < 3 or swinging or now < foe.liftAt then
		return stun, nil, nil
	end
	local b = Feel.Blows[power]
	foe.liftAt = now + F.liftEvery
	foe.stunUntil = max(foe.stunUntil, now + b.time + b.rest + 0.2)
	return stun, power, nil
end

local function shove(foe: Foe, push: number, x: number, z: number)
	local far = gap(foe.x, foe.z, x, z)
	if far > 0.5 then
		local go = max(-0.9, push / far * (if foe.role == "heavy" then 0.4 else 1))
		foe.x += (foe.x - x) * go
		foe.z += (foe.z - z) * go
	end
end

-- share: less than the whole for those only touched by the splash
local function hitFoe(self: Fight, blow: Blow, foe: Foe, x: number, z: number, share: number?)
	if foe.hp <= 0 or self.foes[foe.id] ~= foe then
		return
	end
	local now, f, attack = self.now, blow.fighter, blow.attack
	local n = max(1, math.floor(blow.amount * (share or 1) * (0.94 + 0.12 * self.rng()) + 0.5))
	foe.hp = max(0, foe.hp - n)
	local stun, lift, stagger = nil, nil, nil
	if foe.kind ~= "barrier" then
		stun, lift, stagger = shake(self, blow, foe)
	end
	self.emit("hit", {
		id = foe.id, n = n, hp = foe.hp, big = (blow.heavy or attack.damage >= 1) and not share, attack = attack.id, by = f.id, source = blow.source,
		stun = stun, lift = lift, stagger = stagger,
	})
	if foe.kind == "barrier" then
		self.emit("barrier", { id = foe.id, x = foe.x, z = foe.z, hp = foe.hp, max = foe.max, crack = Fight.crack(foe) })
	else
		if attack.slow then
			foe.slow, foe.slowUntil = attack.slow, now + 2
		end
		if attack.push and not foe.boss and now >= foe.busyUntil then
			shove(foe, attack.push, x, z)
		end
	end
	if attack.heal and not f.down and f.hp < f.max then
		f.hp = min(f.max, f.hp + n * attack.heal)
		self.emit("heal", { hp = f.hp, max = f.max }, f.id)
	end
	if attack.id == f.stats.spells.basic.id and not share then
		local ready = f.ready.ultimate
		if ready and ready > now then
			f.ready.ultimate = max(now, ready - C.ultimateHitBack)
			if now >= f.tellAt then
				f.tellAt = now + 1
				self.emit("cool", { slot = "ultimate", left = f.ready.ultimate - now, length = Fight.wait(f, "ultimate", Fight.attackOf(f, "ultimate") :: Attack) }, f.id)
			end
		end
	end
	if foe.hp <= 0 then
		drop(self, foe)
		if foe.kind ~= "barrier" then
			local last = self:left() == 0
			self.emit("die", { id = foe.id, by = f.id, last = last, x = foe.x, z = foe.z })
			if last then
				for id, helper in self.foes do
					self.foes[id] = nil
					self.emit("die", { id = id, by = f.id, last = false, x = helper.x, z = helper.z })
				end
				table.clear(self.actives)
			end
		end
	elseif foe.phases[foe.phase] and foe.hp / foe.max <= foe.phases[foe.phase] then
		foe.phase += 1
		foe.chain = 0
		foe.busyUntil = now + F.roar
		foe.dash, foe.state = nil, S.roar
		foe.nextAt = foe.busyUntil + 0.4
		for i = #self.actives, 1, -1 do
			if self.actives[i].foe == foe then
				table.remove(self.actives, i)
			end
		end
		self.emit("phase", { id = foe.id, n = foe.phase })
	end
end

local function hurt(self: Fight, f: Fighter, foe: Foe, attack: Attack, x: number, z: number)
	local now = self.now
	if f.down or now < f.graceUntil then
		return
	elseif now < f.safeUntil then
		local perfect = now - f.dodgedAt <= C.perfect + C.mercy
		if perfect then
			f.edgeUntil = now + C.perfectTime
		end
		self.emit("miss", { attack = attack.id, perfect = perfect or nil }, f.id)
		return
	end
	local n = attack.damage * foe.damage
	f.graceUntil = now + F.grace
	f.hurtAt = now
	f.hp = max(0, f.hp - n)
	if attack.stun then
		f.stunUntil = max(f.stunUntil, now + attack.stun)
	end
	self.emit("hurt", { n = math.floor(n + 0.5), hp = f.hp, max = f.max, attack = attack.id, x = x, z = z, by = foe.id }, f.id)
	if f.hp <= 0 then
		f.down = true
		self.emit("down", { seconds = F.getUp, attack = attack.id }, f.id)
	end
end

local function prey(self: Fight, foe: Foe): (Fighter?, number)
	local best: Fighter?, bestD = nil, math.huge
	for _, f in self.fighters do
		if f.here and not f.down then
			local d = gap(f.x, f.z, foe.x, foe.z)
			if d < bestD then
				best, bestD = f, d
			end
		end
	end
	return best, bestD
end

-- How many attacks in a row a boss makes before it rests.
local function inRow(foe: Foe): number
	return if foe.boss then min(F.chain, foe.phase) else 1
end

local function choose(self: Fight, foe: Foe, far: number): Attack?
	local now = self.now
	local total = 0
	local list = {}
	local ending = inRow(foe) > 1 and foe.chain == inRow(foe) - 1
	for i, attack in foe.attacks do
		if (attack.phase or 1) <= foe.phase and now >= (foe.ready[attack.id] or 0) and far <= Shapes.reach(attack) + foe.body then
			local w = (attack.weight or 1) * (if attack.id == foe.last then 0.25 else 1)
			if ending and i == #foe.attacks then
				w *= 3 -- the biggest one is last in the list and ends a row best
			end
			total += w
			table.insert(list, { attack = attack, w = w })
		end
	end
	local at = self.rng() * total
	for _, item in list do
		at -= item.w
		if at <= 0 then
			return item.attack
		end
	end
	return nil
end

local function strike(self: Fight, foe: Foe, attack: Attack, f: Fighter)
	local now = self.now
	foe.face = Shapes.faceTo(foe.x, foe.z, f.x, f.z)
	local hitAt = now + (attack.warn or 1)
	local tx, tz = f.x, f.z
	local spots = Shapes.spots(attack, tx, tz, self.x, self.z, self.radius, self.rng)
	if attack.shape == "flood" then
		tx, tz = self.x, self.z
	end
	local aim: Shapes.Aim = { x = foe.x, z = foe.z, face = foe.face, tx = tx, tz = tz, hitAt = hitAt, spots = spots, arena = self.radius + F.edge }
	local pieces = Shapes.pieces(attack, aim)
	local ends = hitAt + Shapes.length(attack)
	table.insert(self.actives, {
		foe = foe, blow = nil, attack = attack, pieces = pieces, done = {}, struck = nobody(#pieces), ends = ends,
	})
	foe.state, foe.strikeAt = S.windup, hitAt
	foe.ready[attack.id] = now + attack.cooldown
	foe.chain += 1
	if foe.chain < inRow(foe) then
		foe.busyUntil = ends + F.chainGap
		foe.nextAt = foe.busyUntil
	else
		foe.busyUntil = ends + (if foe.boss then F.settle else 0.45)
		foe.nextAt = foe.busyUntil + (if foe.boss then F.bossRest + F.chainRest * (foe.chain - 1) else 0.3)
		foe.chain = 0
	end
	foe.last = attack.id
	foe.dash = if attack.shape == "charge" then pieces else nil
	self.emit("warn", { id = foe.id, attack = attack.id, x = foe.x, z = foe.z, face = foe.face, tx = tx, tz = tz, hitAt = hitAt, spots = spots })
end

local function windups(self: Fight): number
	local n = 0
	for _, foe in self.foes do
		if foe.state == S.windup then
			n += 1
		end
	end
	return n
end

local function keepInside(self: Fight, foe: Foe)
	local dx, dz = foe.x - self.x, foe.z - self.z
	local far = sqrt(dx * dx + dz * dz)
	local edge = self.radius - 2
	if far > edge then
		foe.x, foe.z = self.x + dx / far * edge, self.z + dz / far * edge
	end
end

local function face(foe: Foe, to: number, most: number)
	foe.face = (foe.face + max(-most, min(most, Shapes.turn(foe.face, to)))) % 360
end

-- Nobody has come yet: it strolls around its post, stops, looks about, and strolls on.
local function stroll(self: Fight, foe: Foe, dt: number)
	local now, to = self.now, foe.strollTo
	if now >= foe.strollAt then
		if to then
			to, foe.strollAt = nil, now + 0.6 + self.rng() * 1.8
			foe.look = foe.face + (self.rng() - 0.5) * 220
		else
			local turn, far = self.rng() * 2 * math.pi, 3 + self.rng() * F.strollFar
			to, foe.strollAt = { foe.post[1] + math.cos(turn) * far, foe.post[2] + math.sin(turn) * far }, now + 3.5
		end
		foe.strollTo = to
	end
	if not to then
		foe.state = S.idle
		face(foe, foe.look, 130 * dt)
		return
	end
	local dx, dz = to[1] - foe.x, to[2] - foe.z
	local far = sqrt(dx * dx + dz * dz)
	if far < 0.6 then
		foe.strollAt = now
		return
	end
	local pace = min(foe.speed * F.strollPace * dt, far)
	foe.x += dx / far * pace
	foe.z += dz / far * pace
	foe.state = S.walk
	face(foe, Shapes.faceTo(foe.x, foe.z, to[1], to[2]), 260 * dt)
	keepInside(self, foe)
end

-- It sees a player after a stroll: a moment of surprise, then the fight.
local function notice(self: Fight, foe: Foe, f: Fighter): boolean
	if foe.strollAt == 0 then
		return false
	end
	foe.strollAt, foe.strollTo = 0, nil
	foe.state = S.idle
	foe.face = Shapes.faceTo(foe.x, foe.z, f.x, f.z)
	foe.busyUntil = self.now + 0.35 + self.rng() * 0.45
	foe.nextAt = max(foe.nextAt, foe.busyUntil + 0.3)
	self.emit("notice", { id = foe.id })
	return true
end

local function think(self: Fight, foe: Foe, dt: number)
	local now = self.now
	if foe.kind == "barrier" then
		return
	end
	if foe.dash then
		for _, p in foe.dash do
			if now >= p.at and now <= p.till + dt then
				foe.x, foe.z = Shapes.dashAt(p, now)
				foe.face = p.face
				keepInside(self, foe)
			end
		end
	end
	if now < foe.busyUntil then
		if foe.state == S.windup and now >= foe.strikeAt then
			foe.state = S.strike
		end
		return
	elseif now < foe.stunUntil then
		foe.state = S.stun
		return
	end
	foe.dash = nil
	if now < self.holdUntil then
		foe.state = S.idle
		return
	end
	local f, far = prey(self, foe)
	if not f then
		stroll(self, foe, dt)
		return
	elseif notice(self, foe, f) then
		return
	end
	if now >= foe.nextAt and (foe.boss or windups(self) < self.attackers) then
		if foe.boss or far <= foe.reach + 1 then
			local attack = choose(self, foe, far)
			if attack then
				strike(self, foe, attack, f)
				return
			end
		end
	end
	-- walk: into reach, a caster also backs away when crowded, and nobody stands inside anybody
	local toX, toZ = (f.x - foe.x) / max(far, 0.01), (f.z - foe.z) / max(far, 0.01)
	local want = 0
	if far > foe.reach * 0.8 then
		want = 1
	elseif foe.role == "caster" and far < foe.reach * 0.45 then
		want = -0.7
	end
	local mx, mz = toX * want, toZ * want
	for _, other in self.foes do
		if other ~= foe and other.kind ~= "barrier" then
			local dx, dz = foe.x - other.x, foe.z - other.z
			local d = sqrt(dx * dx + dz * dz)
			local room = foe.body + other.body + 1.6
			if d < room then
				if d < 0.05 then
					dx, dz, d = self.rng() - 0.5, self.rng() - 0.5, 0.5
				end
				local push = (room - d) / room * 1.6
				mx += dx / d * push
				mz += dz / d * push
			end
		end
	end
	local len = sqrt(mx * mx + mz * mz)
	if len > 0.12 then
		local pace = foe.speed * (if now < foe.slowUntil then foe.slow else 1) * min(1, len)
		foe.x += mx / len * pace * dt
		foe.z += mz / len * pace * dt
		keepInside(self, foe)
		foe.state = S.walk
	else
		foe.state = S.idle
	end
	face(foe, Shapes.faceTo(foe.x, foe.z, f.x, f.z), 420 * dt)
end

-- ───────────────────────── every step ─────────────────────────

-- A flying spell arrives. The heavy one also touches everybody close to its target.
local function land(self: Fight, blow: Blow, foe: Foe)
	local f = blow.fighter
	hitFoe(self, blow, foe, f.x, f.z)
	if blow.heavy and foe.kind ~= "barrier" then
		-- a copy, because a hit can remove enemies
		for _, other in table.clone(self.foes) do
			if other ~= foe and gap(other.x, other.z, foe.x, foe.z) <= C.splash + other.body then
				hitFoe(self, blow, other, foe.x, foe.z, C.splashShare)
			end
		end
	end
end

local function landPlayer(self: Fight, a: Active, blow: Blow)
	local now, f = self.now, blow.fighter
	for i, p in a.pieces do
		if not a.done[i] and now >= p.at then
			if a.attack.shape == "orbit" then
				p.x, p.z = f.x, f.z
			end
			local struck = a.struck[i]
			-- a copy, because a hit can remove enemies
			for id, foe in table.clone(self.foes) do
				if not struck[id] and (foe.kind == "barrier" or Shapes.touches(p, now, foe.x, foe.z, foe.body)) then
					struck[id] = true
					hitFoe(self, blow, foe, p.x, p.z)
				end
			end
			if now >= p.till then
				a.done[i] = true
			end
		end
	end
end

local function landFoe(self: Fight, a: Active, foe: Foe)
	local now = self.now
	local seen = now - C.mercy -- the moment players see on their screens
	for i, p in a.pieces do
		if not a.done[i] and seen >= p.at then
			local still = p.till <= p.at
			local struck = a.struck[i]
			for id, f in self.fighters do
				if not struck[id] and Shapes.touches(p, seen, f.x, f.z, F.playerBody) then
					local clear = false
					if still then
						local ox, oz = placeAt(f, p.at)
						clear = not Shapes.touches(p, seen, ox, oz, F.playerBody)
					end
					if not clear then
						struck[id] = true
						hurt(self, f, foe, a.attack, p.x, p.z)
					end
				end
			end
			if still or seen >= p.till then
				a.done[i] = true
			end
		end
	end
end

local function beastTurn(self: Fight, f: Fighter)
	local s, now = f.stats, self.now
	for n = 1, 2 do
		local id = if n == 1 then s.beast else s.second
		local at = if n == 1 then f.beastAt else f.secondAt
		if id and now >= at then
			local beast = Content.beast[id]
			local target = self:target(f, nil)
			if beast and target then
				local nextAt = now + beast.basic.cooldown * (1 - s.speed)
				if n == 1 then
					f.beastAt = nextAt
				else
					f.secondAt = nextAt
				end
				launch(self, {
					fighter = f, attack = beast.basic, target = target, source = if n == 1 then "beast" else "second",
					amount = beast.basic.damage * s.book * (if n == 1 then s.share else s.secondShare),
					heavy = false, ultimate = false, hitAt = now + C.beast,
				}, C.beast)
			end
		end
	end
end

-- Auto-farm presses the buttons. It keeps the ultimate for bosses and never dodges.
local function autoTurn(self: Fight, f: Fighter)
	local boss = false
	for _, foe in self.foes do
		boss = boss or (foe.boss and self.now > foe.busyUntil - 1 and foe.hp > foe.max * 0.15)
	end
	if boss then
		self:cast(f.id, "ultimate")
	end
	self:cast(f.id, "special")
	self:cast(f.id, "skill2")
	self:cast(f.id, "skill1")
	self:cast(f.id, "basic")
end

function Fight.step(self: Fight, now: number, dt: number)
	self.now = now
	local anyone = false
	for _, f in self.fighters do
		table.insert(f.trail, { now, f.x, f.z })
		if #f.trail > 10 then
			table.remove(f.trail, 1)
		end
		if not f.down then
			anyone = anyone or f.here
			if f.hp < f.max and now - f.hurtAt > 4 then
				f.hp = min(f.max, f.hp + f.max * F.regen * dt)
				if now >= f.healAt or f.hp >= f.max then
					f.healAt = now + 0.5
					self.emit("heal", { hp = f.hp, max = f.max }, f.id)
				end
			end
			if f.here and next(self.foes) and now >= f.stunUntil and now >= f.busyUntil then
				if self.kind ~= "barrier" or now > f.beastAt then
					beastTurn(self, f)
				end
				if f.auto then
					autoTurn(self, f)
				end
			end
		end
	end

	-- nobody in the circle: enemies wait and recover, so a fight cannot be won from outside
	if anyone or not next(self.foes) or self.kind == "barrier" then
		self.awaySince = nil
	else
		self.awaySince = self.awaySince or now
		if now - (self.awaySince :: number) > 4 then
			for _, foe in self.foes do
				foe.hp = min(foe.max, foe.hp + foe.max * 0.2 * dt)
			end
		end
	end

	for _, foe in self.foes do
		think(self, foe, dt)
	end

	for i = #self.flights, 1, -1 do
		local b = self.flights[i]
		if now >= b.at then
			table.remove(self.flights, i)
			local foe = self.foes[b.target] or nearest(self, b.x, b.z, 16)
			if foe then
				land(self, b.blow, foe)
			end
		else
			local foe = self.foes[b.target]
			if foe then
				b.x, b.z = foe.x, foe.z
			end
		end
	end

	for _, a in table.clone(self.actives) do
		if a.blow then
			landPlayer(self, a, a.blow)
		elseif a.foe and self.foes[a.foe.id] == a.foe then
			landFoe(self, a, a.foe)
		end
	end
	for i = #self.actives, 1, -1 do
		if now > self.actives[i].ends + C.mercy + 0.1 then
			table.remove(self.actives, i)
		end
	end
end

return Fight
