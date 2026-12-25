--!strict
-- Forging by hand: the first half of the show for everything that comes out of the forge, up to the moment the library tears.
--
-- lay     the open forge: the player carries loot into the five bowls (Hearth.luau)
-- melt    the emblems hop into the mould one after another, the ink rises and is black
-- heat    every tap is one breath of the bellows: the fire jumps up, the ink goes from black to white hot
-- strike  a ring closes around the mould, and a tap lets the giant seal hammer fall
-- press   the hammer stays down as a lid. Whatever is in there pushes: iron groans, chains tear, steam and light break out,
--         and rank by rank its colour climbs. Then everything stands still for a moment, and Show.luau lets it burst
--
-- What comes out was decided on the server before any of this. A good hand only makes it stronger (points, 0 to 100), so
-- nothing here may look as if a better blow brought a better rank: the tension grows with the rank and with the number of
-- the blow, never with the timing. Nobody has to tap: the forge works on by itself, only a little weaker.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Content = require(Shared.Content) :: any
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Bits = require(script.Parent.Bits)
local Hearth = require(script.Parent.Hearth)
local Set = require(script.Parent.Set)

local Ease, Blaze = Kit.Ease, Kit.Blaze
type Draw = Kit.Draw
type Fire = typeof(Blaze.fireTone)
type Shot = { pos: Vector3, look: Vector3, fov: number, roll: number }

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, floor, exp = math.sin, math.cos, math.pi, math.floor, math.exp
local at, lerp, bump, rand = Ease.at, Ease.lerp, Ease.bump, Ease.rand
local WHITE, INK, GOLD, PALE = Theme.Color.white, Theme.Color.ink, Theme.Color.gold, Theme.Color.goldPale
local COLD, CRUST, STONE, IRON = Theme.hex("0D0918"), Theme.hex("17131C"), Theme.hex("4A4643"), Theme.hex("5A5C66")
local SPARK = Theme.hex("FFD98A")

local Forge = {}

export type Kind = { enter: number, melt: number, pumps: number, strikes: number, pace: number, rest: number, lesson: boolean? }
local KINDS: { [string]: Kind } = {
	-- The very first beast. Every step waits for the player: the rings close again until somebody strikes, and the lid stays
	-- shut until its chains are broken by hand
	first = { enter = 1.1, melt = 1.2, pumps = 0, strikes = 3, pace = 0.95, rest = 0.55, lesson = true },
	long = { enter = 1.7, melt = 1.7, pumps = 6, strikes = 5, pace = 0.95, rest = 0.55 },
	usual = { enter = 0.5, melt = 0.9, pumps = 3, strikes = 3, pace = 0.82, rest = 0.45 },
	quick = { enter = 0.3, melt = 0.42, pumps = 0, strikes = 1, pace = 0.62, rest = 0.3 }, -- "Forge another", and ten at once
}
Forge.Kinds = KINDS
Forge.Leap = 0.42 -- seconds the beast is in the air after the burst

local HOP = 0.36 -- seconds an emblem is in the air
local FALL = 0.085 -- and the hammer
local LATE = 0.34 -- nobody lets the hammer go: it falls by itself this long after the rings have met
local EARLY = 0.35 -- a tap before this share of the ring's way is not a blow yet
local OUT = 0.5 -- how long the last blow is on screen before the lid is locked
local DOWN, READY, PARK = 4.6, 13.6, 19.5 -- how high the face of the hammer hangs: on the ink, before a blow, out of the way
local FLOOR = Set.Forge.floor
-- how long after the one before each rank comes, in steps. The way from A to SS is meant to feel far
local PACE = { 0, 0.75, 0.75, 0.8, 0.95, 1.3, 1.8, 2.3 }
-- how good a blow was, by its distance from the right moment in seconds
local GRADES = { { 0.07, 1, "Perfect" }, { 0.16, 0.8, "Great" }, { 0.3, 0.55, "Good" } }

-- when what happens while it is under pressure, in seconds of the press
export type Press = {
	ranks: { number }, -- each rank it climbs past
	climb: number, -- from here on it only goes up, until
	still: number, -- everything stops, and
	over: number, -- it bursts
	jets: { { at: number, turn: number, size: number, sound: string? } }, -- steam, bolts and groans, faster and faster
	snap: { number }, -- the two chains that hold the lid
	wait: number?, -- in the first forge: from here on the player breaks them. Until then nothing goes on
	next: number, -- and the next jet of steam meanwhile
	count: number?, -- how many there have been
}
export type Work = {
	kind: Kind,
	tone: Bits.Tone, -- the colours of the magic it leans to
	fire: Fire,
	paint: string?, -- the coat of the coals
	things: { Bits.Loot }, -- what lies in the bowls. Nothing = torn pages
	bowls: number, -- how many are open: five, and four in the first forge
	own: string?, -- the element of the first beast: the fire takes it on with the first emblem
	pumped: { number }, -- clock time of every breath of the bellows
	breath: { number }, -- and how good it was, 0 to 1
	queued: number,
	struck: { number }, -- clock time of every blow
	marks: { number }, -- and how good it was
	words: { string },
	from: number, -- when the ring for the next blow begins to close
	loop: number, -- how much later that is because nobody has struck yet
	drop: number?, -- when the hammer was let go
	mark: number, word: string, -- how good this blow is going to be
	top: number, -- how high the hammer hung when it was let go
	early: number, -- when somebody tapped too early
	slow: number, -- seconds of the slow moment that are left
	points: number?, -- 0 to 100, as soon as the last blow has fallen
	factor: number?, -- what the emblems already give
	most: number?, -- what the hand can add. nil = the server does not count it
	share: ((points: number) -> number)?,
	open: Hearth.Open, -- what the player's hand does before the fire is lit
	want: number, low: number, -- how high the fire should burn meanwhile, and how high it does, 0 to 1
	base: number, -- how hot the ink was when the fire was lit
	press: Press?,
	taps: { number }, -- the player hits the lid while it is under pressure: another jet of steam
	hummed: number, -- when the voices of the fire were last set
	burning: boolean, -- and whether they are on
}
export type Options = {
	kind: string, -- first long usual quick
	bowls: number?,
	lean: string?, -- an element
	things: { Bits.Loot }?,
	factor: number?, most: number?,
	share: ((points: number) -> number)?,
}

-- ───────────────────────── colours ─────────────────────────
local PLAIN: Bits.Tone = { main = Theme.hex("FF7A1C"), light = Theme.hex("FFC968"), deep = Theme.hex("8A2408"), glow = Theme.hex("FF8A34") }
-- the magics whose own colour is nearly white: a fire of that would only be a white hole in the picture
local BOLD: { [string]: Bits.Tone } = {
	frost = { main = Theme.hex("4FA9E0"), light = Theme.hex("A9DDF7"), deep = Theme.hex("1F4F8C"), glow = Theme.hex("6FC0F0") },
	paper = { main = Theme.hex("E3A24E"), light = Theme.hex("FFDFA6"), deep = Theme.hex("9A2F33"), glow = Theme.hex("F0BC72") },
	air = { main = Theme.hex("3FC7A0"), light = Theme.hex("A8F0D8"), deep = Theme.hex("14625A"), glow = Theme.hex("62DDBA") },
}
local fires: { [string]: Fire } = {}
local function blaze(name: string, tone: Bits.Tone): Fire
	local old = fires[name]
	if not old then
		local c, light, deep = tone.main, tone.light, tone.deep
		local made: any = {
			edge = { c:Lerp(INK, 0.3), deep, deep:Lerp(INK, 0.6), INK },
			body = { light, c, c:Lerp(deep, 0.6), deep:Lerp(INK, 0.4) },
			heart = { WHITE, light:Lerp(WHITE, 0.5), light:Lerp(c, 0.4) },
			pour = { light:Lerp(WHITE, 0.6), light, c, deep, deep:Lerp(INK, 0.5) },
			core = { WHITE, light, c, deep, deep:Lerp(INK, 0.7) },
			glow = tone.glow,
			vein = { deep, c, light, light:Lerp(WHITE, 0.7) },
		}
		old = made
		fires[name] = made
	end
	return old :: Fire
end
-- the fire of an element: white, its light, its colour, black
local function fireOf(id: string?): (Bits.Tone, Fire, string?)
	local tone = if id then BOLD[id] or Content.element[id] else nil
	if not id or not tone or id == "fire" then
		return PLAIN, Blaze.fireTone, nil
	end
	return tone, blaze(id, tone), id
end
-- and the light under the lid, in the colour of the rank it has reached
local function lightOf(color: Color3): Fire
	return blaze(color:ToHex(), { main = color, light = color:Lerp(WHITE, 0.55), deep = color:Lerp(INK, 0.6), glow = color })
end

function Forge.new(o: Options): Work
	local tone, fire, paint = fireOf(o.lean)
	return {
		kind = KINDS[o.kind] or KINDS.usual, tone = tone, fire = fire, paint = paint, things = o.things or {}, bowls = o.bowls or 5, own = nil,
		pumped = {}, breath = {}, queued = 0, struck = {}, marks = {}, words = {}, from = 0, loop = 0, drop = nil, mark = 0, word = "", top = READY, early = -9, slow = 0,
		points = nil, factor = o.factor, most = o.most, share = o.share, open = Hearth.new(), want = 0.12, low = 0, base = 0.06, press = nil, taps = {}, hummed = 0, burning = false,
	}
end
-- another element while the player still drags
function Forge.lean(w: Work, id: string?)
	w.tone, w.fire, w.paint = fireOf(id)
end

local OWN = { lay = true, melt = true, heat = true, strike = true, press = true }
-- true for the phases that are played here
function Forge.runs(phase: string): boolean
	return OWN[phase] == true
end

-- ───────────────────────── numbers ─────────────────────────
-- when emblem i jumps, in seconds of the melt
local function hop(w: Work, i: number): number
	return 0.06 + (i - 1) * w.kind.melt / w.bowls
end
local function total(w: Work): number
	return w.bowls / 2 + w.kind.pumps + w.kind.strikes
end

-- How well it was worked so far, 0 to 100. What is still to come counts as nothing, so the number only goes up.
function Forge.count(w: Work): number
	local function mean(list: { number }, n: number): number
		local sum = 0
		for _, x in list do
			sum += x
		end
		return if n > 0 then sum / n else 0
	end
	local blows = mean(w.marks, w.kind.strikes)
	local k = w.kind.pumps
	return math.round(100 * (if k > 0 then 0.3 * mean(w.breath, k) + 0.7 * blows else blows))
end
-- The forge factor as it stands: what the emblems give, plus the part of the hand. nil if the server does not count it
function Forge.factor(w: Work): number?
	if not w.most then
		return w.factor
	end
	local points = w.points or Forge.count(w)
	return (w.factor or 1) + (if w.share then w.share(points) else w.most * points / 100)
end

-- how full the mould is, 0 to 1
local function filled(self: any): number
	local w: Work = self.work
	if self.phase == "lay" then
		return Hearth.full(w.open, w.bowls)
	elseif self.phase == "enter" then
		return 0
	elseif self.phase ~= "melt" then
		return 1
	end
	local sum = 0
	for i = 1, w.bowls do
		local time = hop(w, i) + HOP
		sum += Ease.back(at(self.t, time - 0.04, time + 0.22))
	end
	return sum / w.bowls
end

-- how hot the ink is, 0 black to 1 white
function Forge.heat(self: any): number
	local w: Work, phase = self.work, self.phase
	if phase == "lay" or phase == "enter" then
		return w.low * 0.4 + 0.1 * w.open.strain
	elseif phase == "melt" then
		return if w.kind.pumps > 0 then 0.06 else Ease.smooth(at(self.t, 0.1, w.kind.melt + 0.3))
	elseif phase == "heat" then
		local sum = 0
		for _, time in w.pumped do
			sum += Ease.back(at(self.clock, time, time + 0.34))
		end
		local base = lerp(w.base, 0.06, Ease.smooth(at(self.clock - self.lit, 0, 1.2)))
		return base + (1 - base) * sum / w.kind.pumps
	end
	return 1
end
-- 1 at a breath of the bellows, gone a moment later
local function gust(self: any): number
	local w: Work = self.work
	local last = w.pumped[#w.pumped]
	return if last then exp(-math.max(0, self.clock - last) * 3.6) else 0
end
-- seconds since the last blow
function Forge.since(self: any): number
	local w: Work = self.work
	local last = w.struck[#w.struck]
	return if last then self.clock - last else 99
end

-- Something great is about to come out: how much of it one feels, 0 to 1. By rank and by how far the work has come
local function might(self: any): number
	local w: Work = self.work
	local order = self.win.order
	if self.phase == "press" then
		return (0.3 + 0.7 * math.clamp((order - 1) / 4, 0, 1)) * Forge.strain(self)
	end
	return math.clamp((order - 2) / 4, 0, 1) * math.clamp(#w.struck / w.kind.strikes, 0, 1)
end

-- The ring that closes: nil while there is none, 0 far away, 1 they meet, above 1 it is too late
function Forge.ring(self: any): number?
	local w: Work = self.work
	if self.phase ~= "strike" or w.drop or #w.struck >= w.kind.strikes or self.clock < w.from then
		return nil
	end
	return (self.clock - w.from) / w.kind.pace
end

-- how high the face of the hammer hangs
function Forge.lift(self: any): number
	local w: Work, clock, phase = self.work, self.clock, self.phase
	if phase == "heat" then
		local n = #w.pumped
		if n == 0 then
			return PARK
		end
		local x = (n - 1 + Ease.back(at(clock, w.pumped[n], w.pumped[n] + 0.4))) / w.kind.pumps
		return lerp(PARK, READY, x)
	elseif phase == "strike" then
		local n, last = #w.struck, w.struck[#w.struck]
		if w.drop then
			return lerp(w.top, DOWN, Ease.inQuad(at(clock, w.drop, w.drop + FALL)))
		elseif n >= w.kind.strikes then
			return DOWN + 0.6 * bump(at(clock, last + 0.05, last + 0.2)) -- from now on it is the lid
		end
		local high = READY - 0.6 + (n + 1) / w.kind.strikes * 2.6 -- a little higher every time
		local from = w.from - w.loop -- once up, it stays up
		local begin = if n == 0 then from - 0.2 else last + 0.13
		local x = Ease.smooth(at(clock, begin, from + w.kind.pace * 0.8))
		local shiver = at(clock, w.from + w.kind.pace * 0.7, w.from + w.kind.pace) * sin(clock * 67) * 0.09
		return lerp(if n == 0 then READY else DOWN, high, x) + shiver
	elseif phase == "press" then
		local p, t = w.press :: Press, self.t
		if t >= p.still then
			return DOWN + 0.34
		end
		local push = Forge.strain(self)
		local y = DOWN + 0.2 + 0.8 * push * push + 0.34 * push * math.abs(sin(clock * 37))
		for _, time in if p.wait then p.snap else p.ranks do
			y += 1.1 * bump(at(t, time, time + 0.17))
		end
		for _, time in w.taps do
			y += 0.4 * bump(at(clock, time, time + 0.13))
		end
		return y
	end
	return PARK + 0.14 * sin(clock * 0.8)
end

-- ───────────────────────── under pressure ─────────────────────────
local NEVER = 1e6
-- steam, bolts and groans on the way up, faster and faster
local function rush(jets: any, climb: number, still: number, gap: number)
	local time, k = climb + 0.12, 0
	while time < still - 0.05 do
		k += 1
		table.insert(jets, { at = time, turn = #jets * 2.4 + 0.6, size = 0.9 + 0.5 * at(time, climb, still), sound = if k % 3 == 0 then "forge.groan" elseif k % 3 == 1 then "forge.rivet" else "forge.steam" })
		time += gap
		gap = math.max(0.09, gap * 0.84)
	end
end
local function plan(self: any): Press
	local win = self.win
	if self.work.kind.lesson then
		return { ranks = {}, climb = NEVER, still = NEVER + 1, over = NEVER + 2, jets = {}, snap = {}, wait = 0.5, next = 0.25 }
	end
	local great = win.order >= 5 or win.devil or not self.short
	local step, t = if great then 0.36 else 0.2, if great then 0.5 else 0.26
	local ranks, jets = {}, {}
	local function jet(time: number, size: number, sound: string)
		table.insert(jets, { at = time, turn = #jets * 2.4 + 0.6, size = size, sound = sound })
	end
	for g = 1, win.step do
		if g > 1 then
			-- what was promised is broken through in one go
			t += step * (if self.sure and g < self.sure then 0.3 else PACE[g] or 1)
		end
		ranks[g] = t
		jet(t, 0.7 + 0.08 * g, if g % 2 == 1 then "forge.groan" else "forge.steam")
	end
	local climb = t + (if great then 0.35 else 0.14)
	local still = climb + (if great then 2 else 1) -- as long as its sound
	rush(jets, climb, still, if great then 0.36 else 0.26)
	return {
		ranks = ranks, climb = climb, still = still, over = still + (if great and win.order >= 5 or win.devil then 0.6 else 0.35), jets = jets,
		snap = { lerp(climb, still, 0.5), lerp(climb, still, 0.8) }, wait = nil, next = 0,
	}
end
-- the player breaks a chain. The second one was the last thing that held the lid
local function snap(self: any, p: Press)
	local t, w = self.t, self.work
	local last = p.snap[#p.snap]
	if t < (p.wait or 0) or last and t < last + 0.32 then
		return
	end
	table.insert(p.snap, t + 1e-3)
	self.hand:cue("flash", w.tone.light, 0.16)
	self.hand:cue("split", 0.35)
	if #p.snap == 2 then
		p.climb = t + 0.14
		p.still = p.climb + 1
		p.over = p.still + 0.45
		rush(p.jets, p.climb, p.still, 0.26)
	end
end

-- How hard it pushes, 0 to 1: the gold button in the open forge, later the thing in the mould
function Forge.strain(self: any): number
	local w: Work, p, t = self.work, self.work.press, self.t
	if self.phase == "lay" then
		return w.open.strain
	elseif self.phase ~= "press" or not p then
		return 0
	end
	local sum = 0
	if p.wait then
		for _, time in p.snap do
			sum += Ease.outCubic(at(t, time, time + 0.12))
		end
		return 0.18 * at(t, 0, 0.2) + 0.16 * Ease.smooth(at(t, 0.2, 0.8)) + 0.03 * sin(t * 4) * at(t, 0.6, 1.2) + 0.15 * sum + 0.33 * Ease.inQuad(at(t, p.climb, p.still))
	end
	for _, time in p.ranks do
		sum += Ease.outCubic(at(t, time, time + 0.15))
	end
	return 0.2 * at(t, 0, 0.2) + 0.35 * sum / #p.ranks + 0.45 * Ease.inQuad(at(t, p.climb, p.still))
end
-- true while everything holds its breath before the burst
function Forge.still(self: any): boolean
	local p = self.work.press
	return self.phase == "press" and p ~= nil and self.t >= p.still
end
-- which rank it has reached and how long ago, for the words on screen
function Forge.step(self: any): (number, number)
	local n, since, p = 0, 0, self.work.press
	if p then
		for g, time in p.ranks do
			if self.t >= time then
				n, since = g, self.t - time
			end
		end
	end
	return n, since
end
-- the colour of the light in there
local function tint(self: any): Color3
	local n, since = Forge.step(self)
	local win, p = self.win, self.work.press :: Press
	local before = if n > 1 then win.steps[n - 1].color else self.work.tone.light
	local c = if n > 0 then before:Lerp(win.steps[n].color, at(since, 0, 0.08)) else before
	if win.devil then
		c = c:Lerp(win.color, Ease.smooth(at(self.t, p.still - 0.7, p.still - 0.2))) -- this one is not on the list
	end
	return c
end
-- the ledge with the loot. It sinks into the table as soon as the fire is lit
function Forge.ledge(self: any): CFrame?
	if self.phase == "lay" then
		return CF()
	end
	local since = self.clock - self.lit
	return if since < 0.25 and Forge.runs(self.phase) then CF(0, -3.4 * Ease.inQuad(since / 0.25), 0) else nil
end
-- how the stone and the hammer tremble
function Forge.tremble(self: any): CFrame
	local w: Work, phase, c = self.work, self.phase, self.clock
	local a = 0
	if phase == "lay" then
		a = 0.07 * w.open.strain
	elseif phase == "press" and not Forge.still(self) then
		a = 0.03 + 0.16 * Forge.strain(self) ^ 1.5
		local p = w.press :: Press
		for _, time in if p.wait then p.snap else p.ranks do
			a += 0.22 * exp(-math.max(0, self.t - time) * 9) * (if self.t >= time then 1 else 0)
		end
	end
	if a <= 0 then
		return CF()
	end
	a *= if self.calm then 0.5 else 1
	return CF(sin(c * 71) * a, math.abs(sin(c * 53)) * a * 0.7, sin(c * 63) * a * 0.8) * ANG(sin(c * 47) * a * 0.02, sin(c * 41) * a * 0.03, sin(c * 59) * a * 0.02)
end

-- ───────────────────────── the clock ─────────────────────────
local function passed(self: any, time: number): boolean
	return self.before < time and self.t >= time
end

-- The fire simmers while it is small, boils once it is hot, and the stone groans with the strain
local function hum(self: any)
	local w: Work, hand = self.work, self.hand
	if not w.burning then
		w.burning = true
		hand:cue("loop", "forge.simmer", 900)
		hand:cue("loop", "forge.boil", 900)
	end
	if self.clock - w.hummed > 0.09 then
		w.hummed = self.clock
		local hot = if self.phase == "lay" then 0.12 + 0.7 * w.low else 0.2 + 0.8 * Forge.heat(self)
		hand:cue("level", "forge.simmer", 1 - 0.6 * hot)
		hand:cue("level", "forge.boil", hot)
		local strain = Forge.strain(self)
		if strain > 0 then
			hand:cue("level", "forge.strain", strain)
		end
	end
end
local function silent(self: any)
	local w: Work = self.work
	if w.burning then
		w.burning = false
		for _, name in { "forge.simmer", "forge.boil", "forge.strain" } do
			self.hand:cue("quiet", name)
		end
	end
end

-- Everything the player does lights the hall up a little more: the candles, the seal and the eyes of the Wardens
local function light(self: any)
	local w: Work = self.work
	local melted = 0
	if self.phase == "melt" then
		for i = 1, w.bowls do
			melted += if self.t >= hop(w, i) + HOP then 0.5 else 0
		end
	else
		melted = w.bowls / 2
	end
	local want = floor((melted + #w.pumped + #w.struck) / total(w) * 8 + 1e-6)
	local have = #self.pours
	for k = have + 1, want do
		table.insert(self.pours, self.clock + (k - have - 1) * 0.07)
	end
end

local SCALE = { 1, 1.125, 1.25, 1.333, 1.5, 1.667, 1.875, 2 }

local function pump(self: any, good: number)
	local w: Work, hand = self.work, self.hand
	table.insert(w.pumped, self.clock)
	table.insert(w.breath, good)
	local n = #w.pumped
	hand:cue("sound", "forge.bellows", 0.88 + n * 0.04)
	hand:cue("sound", "library.flare", 0.8 + n * 0.06)
	hand:cue("sound", "library.chime", SCALE[math.min(8, n + 1)])
	hand:cue("shake", 0.08 + 0.2 * n / w.kind.pumps)
	if n == w.kind.pumps then
		hand:cue("sound", "forge.hot", 1)
		hand:cue("sound", "library.chain", 0.8)
		hand:cue("flash", w.tone.light, 0.16)
	end
	light(self)
end

local function let(self: any, mark: number, word: string)
	local w: Work = self.work
	w.top = Forge.lift(self)
	w.drop, w.mark, w.word = self.clock, mark, word
end

local function blow(self: any)
	local w: Work, hand = self.work, self.hand
	local n = #w.struck + 1
	local last = n == w.kind.strikes
	local p, q = n / w.kind.strikes, w.mark
	table.insert(w.struck, self.clock)
	table.insert(w.marks, q)
	table.insert(w.words, w.word)
	w.drop = nil
	hand:cue("sound", if q >= 1 then "forge.perfect" elseif q >= 0.55 then "forge.good" else "forge.weak", 0.9 + 0.14 * p)
	hand:cue("sound", if last then "any.boom.big" else "any.boom", 0.8 + 0.2 * p)
	if w.most and q >= 0.55 then
		hand:cue("sound", "forge.glow", 0.9 + 0.2 * p) -- the forge factor counts up
	end
	if q >= 0.8 then
		hand:cue("sound", "library.chime", SCALE[math.min(8, floor(p * 5 + 0.5) + (if q >= 1 then 3 else 1))])
	end
	hand:cue("shake", 0.4 + 0.3 * p + 0.2 * q + (if last then 0.3 else 0))
	hand:cue("flash", w.tone.light:Lerp(WHITE, 0.4), 0.14 + 0.22 * q * p + (if last then 0.2 else 0))
	if q >= 0.8 or last then
		hand:cue("split", 0.2 + 0.3 * p)
	end
	w.slow = if self.calm then 0 elseif last then 0.13 else 0.05 + 0.03 * q
	light(self)
	if last then
		w.points = Forge.count(w)
		hand:cue("worked", w.points)
		hand:cue("sound", "library.rise", 0.8)
	else
		-- the last blow of a great find makes you wait for it
		local breath = if n == w.kind.strikes - 1 then math.max(0, self.win.order - 3) * (if self.short then 0.1 else 0.22) else 0
		w.from, w.loop = self.clock + w.kind.rest + breath, 0
		if breath > 0.15 then
			hand:cue("duck", w.kind.rest + breath)
		end
	end
end

function Forge.tap(self: any)
	local w: Work, clock = self.work, self.clock
	if self.phase == "heat" then
		w.queued = math.min(w.queued + 1, 2)
	elseif self.phase == "strike" then
		local x = Forge.ring(self)
		if not x then
			return
		elseif x < EARLY then
			w.early = clock
			self.hand:cue("sound", "any.tap", 0.8)
			return
		end
		local off = clock - (w.from + w.kind.pace)
		local mark, word = 0.3, if off < 0 then "Early" else "Late"
		for _, grade in GRADES do
			local most = grade[1] :: number
			if off >= -most and off <= most + 0.04 then
				mark, word = grade[2] :: number, grade[3] :: string
				break
			end
		end
		let(self, mark, word)
	elseif self.phase == "press" and not Forge.still(self) then
		local p = w.press :: Press
		if p.wait and #p.snap < 2 then
			return snap(self, p)
		end
		-- there is nothing left to do but to hit the lid: it answers with more steam, and with nothing else
		local last = w.taps[#w.taps]
		if not last or clock - last > 0.13 then
			table.insert(w.taps, clock)
			self.hand:cue("sound", "forge.steam", 1.1)
			self.hand:cue("shake", 0.22)
		end
	end
end

-- The player does not want to watch: half of what the hand can give.
function Forge.leave(self: any)
	local w: Work = self.work
	silent(self)
	if not w.points then
		w.points = 50
		self.hand:cue("worked", 50)
	end
end

-- moves the forge on. Returns the next phase when this one is over
function Forge.update(self: any): string?
	local w: Work, hand, clock, t = self.work, self.hand, self.clock, self.t
	local kind = w.kind
	local phase = self.phase
	if not Forge.still(self) then
		hum(self)
	end
	if phase == "lay" then
		if passed(self, 0) then
			hand:cue("music", "library")
		end
		Hearth.update(self, t - math.max(0, self.before))
		if w.own then
			Forge.lean(w, if next(w.open.bowls) then w.own else nil)
		end
	elseif phase == "melt" then
		if passed(self, 0) then
			hand:cue("music", "library")
		end
		for i = 1, w.bowls do
			if passed(self, hop(w, i)) then
				hand:cue("sound", "library.page", 0.95 + i * 0.05)
			end
			if passed(self, hop(w, i) + HOP) then
				hand:cue("sound", "forge.sizzle", 0.92 + i * 0.05)
				hand:cue("sound", "library.pour", 0.85 + i * 0.07)
				hand:cue("sound", "library.chime", SCALE[i])
				hand:cue("shake", 0.06 + i * 0.02)
				light(self)
			end
		end
		if t >= hop(w, w.bowls) + HOP + (if kind.pumps > 0 then 0.32 else 0.1) then
			w.from = clock + 0.3
			return if kind.pumps > 0 then "heat" else "strike"
		end
	elseif phase == "heat" then
		local n = #w.pumped
		local last = w.pumped[n]
		local gap = if last then clock - last else t
		if n >= kind.pumps then
			if gap > 0.5 then
				w.from = clock + (if self.short then 0.3 else 0.55)
				return "strike"
			end
		elseif w.queued > 0 and (n == 0 or gap > 0.16) then
			w.queued -= 1
			pump(self, 1 - 0.65 * at(gap, 0.75, 1.7))
		elseif gap > (if n == 0 then 1.9 elseif self.short then 0.85 else 1.25) then
			pump(self, 0.35) -- nobody is tapping
		end
	elseif phase == "strike" then
		if #w.struck >= kind.strikes then
			if Forge.since(self) > OUT then
				w.press = plan(self)
				return "press"
			end
		elseif w.drop then
			if clock >= w.drop + FALL then
				blow(self)
			end
		else
			local meet = w.from + kind.pace
			if clock > meet + LATE then
				if kind.lesson then
					w.loop += clock + 0.22 - w.from
					w.from = clock + 0.22
				else
					let(self, 0.25, "Late")
				end
			end
			-- the chains rattle as it is pulled up
			local was = clock - (self.t - math.max(0, self.before))
			if was < w.from and clock >= w.from and w.loop == 0 then
				hand:cue("sound", "forge.raise", 0.94 + 0.05 * #w.struck)
				if self.win.order >= 4 and #w.struck == kind.strikes - 1 then
					hand:cue("sound", "library.heart", 1)
				end
			end
		end
	elseif phase == "press" then
		local p = w.press :: Press
		if passed(self, 0) then
			hand:cue("loop", "forge.strain", if p.wait then 900 else 20)
			hand:cue("sound", "library.chain", 0.7)
			hand:cue("shake", 0.3)
		end
		if p.wait and t >= p.next and t < p.climb then
			-- it pushes and hisses until somebody opens it
			if #p.jets > 6 then
				table.remove(p.jets, 1)
			end
			-- after a while only one in six is heard: perhaps nobody is there
			local n = (p.count or 0) + 1
			p.count = n
			local alone = t - (p.snap[#p.snap] or 0) > 6 and n % 6 ~= 0
			table.insert(p.jets, { at = t, turn = t * 3.1, size = 0.7 + 0.3 * #p.snap, sound = if alone then nil elseif floor(t * 3) % 2 == 0 then "forge.groan" else "forge.steam" })
			p.next = t + (if #p.snap > 0 then 0.4 else 0.75)
		end
		for g, time in p.ranks do
			if passed(self, time) then
				local size = self.win.steps[g].order
				hand:cue("shake", 0.3 + size * 0.09)
				hand:cue("flash", self.win.steps[g].color, 0.08 + size * 0.04)
				if size >= 4 then
					hand:cue("split", 0.15 + size * 0.07)
				end
			end
		end
		for _, jet in p.jets do
			if jet.sound and passed(self, jet.at) then
				hand:cue("sound", jet.sound, 0.94 + 0.06 * jet.size)
			end
		end
		for k, time in p.snap do
			if passed(self, time) then
				hand:cue("sound", "forge.crack", 0.8 + 0.15 * k)
				hand:cue("shake", 0.5 + 0.2 * k)
			end
		end
		if passed(self, p.climb) then
			hand:cue("sound", if p.still - p.climb > 1.5 then "forge.climb" else "forge.climbShort", 1)
		end
		if t >= p.climb and t < p.still then
			hand:cue("shake", 0.2 + 0.5 * at(t, p.climb, p.still))
			if self.win.order >= 4 and passed(self, p.still - 0.75) then
				hand:cue("sound", "library.heart", 1.1)
			end
		end
		if passed(self, p.still) then
			-- not a sound. For a devil the music stays away until it tears itself free
			hand:cue("hush", (p.over - p.still) + (if self.win.devil then 3 else 0))
			w.burning = false
		end
		if t >= p.over then
			return if self.win.devil then "dread" else "climb"
		end
	end
	return nil
end

-- ───────────────────────── camera ─────────────────────────
local PUMPS: { Shot } = {
	{ pos = V3(-10.5, 6.6, -16), look = V3(0, 5.6, 0), fov = 50, roll = -4 },
	{ pos = V3(5, 19.5, -13), look = V3(0, 3.2, -0.6), fov = 46, roll = 7 },
	{ pos = V3(13.5, 7.6, -11.5), look = V3(0, 5.4, 0), fov = 46, roll = 3 },
	{ pos = V3(-1.5, 5.3, -16.5), look = V3(0, 6.6, 0), fov = 54, roll = -3 },
	{ pos = V3(-13, 13.5, -13), look = V3(0, 4.8, 0), fov = 46, roll = 0 },
	{ pos = V3(0, 9, -27), look = V3(0, 9.4, 0), fov = 54, roll = 0 },
}
local BLOWS: { Shot } = {
	{ pos = V3(0, 11.5, -23), look = V3(0, 8.2, 0), fov = 52, roll = 0 },
	{ pos = V3(-13.5, 7.2, -14.5), look = V3(0, 7.4, 0), fov = 54, roll = -4 },
	{ pos = V3(10, 15.5, -15), look = V3(0, 6, 0), fov = 50, roll = 4 },
	{ pos = V3(15.5, 5.6, -11), look = V3(0, 8, 0), fov = 56, roll = 3 },
	{ pos = V3(0, 5.4, -25), look = V3(0, 9.6, 0), fov = 60, roll = 0 }, -- the last one, always
}
local function away(s: Shot, k: number): Shot
	return { pos = s.look + (s.pos - s.look) * k, look = s.look, fov = s.fov, roll = s.roll }
end

-- closer and closer to the lid, from another side for every rank
local STRAINS: { Shot } = {
	{ pos = V3(-4.6, 5.8, -19), look = V3(0, 6.8, 0), fov = 46, roll = -3 },
	{ pos = V3(6, 4.5, -17), look = V3(0, 7, 0), fov = 48, roll = 4 },
	{ pos = V3(-4.2, 12.6, -17), look = V3(0, 5.8, 0), fov = 46, roll = -5 },
	{ pos = V3(7.4, 3.6, -14), look = V3(0, 8, 0), fov = 58, roll = 6 },
}
-- The open forge: from above, so that the five bowls do not hide each other, with the ledge along the lower edge. It
-- stands still, because the numbers of the screens stand over it.
function Forge.open(aspect: number): Shot
	local back = math.clamp(2.1 / aspect, 1, 1.65)
	local look = V3(0, 3.4, -5.6)
	return { pos = look + V3(0, 21.8, -22.3) * back, look = look, fov = 38, roll = 0 }
end

function Forge.view(self: any): (Shot, string, number)
	local w: Work, phase, t, clock = self.work, self.phase, self.t, self.clock
	local narrow = math.clamp(1.9 / self.aspect, 1, 1.45)
	local soft = if self.calm then 0.4 else 0
	if phase == "lay" then
		return Forge.open(self.aspect), "lay", 0
	elseif phase == "enter" then
		local x = Ease.outCubic(at(t, 0, self.len.enter))
		return { pos = V3(lerp(-15, -1, x), lerp(30, 13, x), lerp(-52, -24, x) * narrow), look = V3(0, lerp(9, 5, x), 0), fov = 52, roll = lerp(-6, 0, x) }, "enter", 0
	elseif phase == "melt" then
		local x = Ease.smooth(at(t, 0, w.kind.melt + 0.6))
		return { pos = V3(lerp(-1, 0.6, x), lerp(13, 11.2, x), lerp(-24, -18.8, x) * narrow), look = V3(0, lerp(5, 4.1, x), lerp(0, -1.8, x)), fov = lerp(52, 48, x), roll = 0 }, "melt", 0.5
	elseif phase == "heat" then
		local n = #w.pumped
		if n == 0 then
			return { pos = V3(0.6 + 0.4 * sin(t), 11.2, (-18.8 + t * 0.4) * narrow), look = V3(0, 4.1, -1.8), fov = 48, roll = 0 }, "melt", 0
		end
		local s = clock - w.pumped[n]
		local v = PUMPS[if n == w.kind.pumps then #PUMPS else (n - 1) % (#PUMPS - 1) + 1]
		local shot = away(v, (1 - 0.13 * exp(-s * 10) + 0.012 * s) * narrow)
		shot.fov = v.fov * (1 + 0.05 * exp(-s * 9))
		return shot, "pump" .. n, soft
	elseif phase == "press" then
		local p = w.press :: Press
		if t >= p.still then
			-- far away and dark: one line of light, and not a sound
			return { pos = V3(0, 9.5, -39 * narrow), look = V3(0, 9.6, 0), fov = 46, roll = 0 }, "still", 0
		elseif t >= p.climb then
			local x = at(t, p.climb, p.still)
			local y = Ease.inQuad(x)
			return { pos = V3(lerp(-4, 0.4, x), lerp(5.4, 6, x), lerp(-21, -11.4, y) * narrow), look = V3(0, lerp(7.4, 6, x), 0), fov = lerp(54, 40, y), roll = lerp(-4, 3, x) }, "climb", if self.calm then 0.4 else 0.1
		end
		if p.wait then
			local s = t - (p.snap[#p.snap] or -9)
			return away(STRAINS[1 + #p.snap], (1 - 0.1 * exp(-math.max(0, s) * 11) - 0.02 * math.min(t, 5)) * narrow), "chains" .. #p.snap, if #p.snap == 0 then 0.12 else soft
		end
		local step, since = Forge.step(self)
		local quick = p.still - p.climb < 1.5
		local v = STRAINS[if quick then 1 else math.max(0, step - 1) % #STRAINS + 1]
		return away(v, (1 - 0.1 * exp(-since * 11) - 0.03 * since - 0.022 * step) * narrow), if quick then "squeeze" else "squeeze" .. math.max(1, step), if step <= 1 then 0.12 else soft
	end
	-- a new place to stand for every blow. The cut comes while the hammer goes up again
	local n = #w.struck
	local last = n >= w.kind.strikes
	local now = if n == 0 or last then math.max(1, n) elseif Forge.since(self) > w.kind.rest * 0.62 then n + 1 else n
	local v = BLOWS[if now == w.kind.strikes then #BLOWS else (now - 1) % (#BLOWS - 1) + 1]
	local s = Forge.since(self)
	local x = math.clamp(Forge.ring(self) or 0, 0, 1)
	-- it leans in while the ring closes, and is thrown back by the blow
	local k = 1 - 0.07 * x + (if now == n then 0.06 * exp(-s * 7) - 0.07 else 0)
	local shot = away(v, k * narrow)
	return shot, "blow" .. now, if n == 0 then 0.45 else soft
end

-- where a place of the world is on a paper of w by h: x, y, and how many units one stud is there
function Forge.spot(shot: Shot, w: number, h: number, p: Vector3): (number, number, number)
	local f = (shot.look - shot.pos).Unit
	local r = f:Cross(V3(0, 1, 0)).Unit
	local u = r:Cross(f)
	local a = math.rad(shot.roll)
	local r2, u2 = r * cos(a) + u * sin(a), u * cos(a) - r * sin(a)
	local v = p - shot.pos
	local k = h / 2 / math.tan(math.rad(shot.fov) / 2) / math.max(1, v:Dot(f))
	return w / 2 + v:Dot(r2) * k, h / 2 - v:Dot(u2) * k, k
end

-- the other way round: the place at height y that lies behind a point of the paper
function Forge.reach(shot: Shot, w: number, h: number, px: number, py: number, y: number): Vector3
	local f = (shot.look - shot.pos).Unit
	local r = f:Cross(V3(0, 1, 0)).Unit
	local u = r:Cross(f)
	local k = math.tan(math.rad(shot.fov) / 2) / (h / 2)
	local dir = f + r * (px - w / 2) * k - u * (py - h / 2) * k
	local far = if dir.Y < -0.05 then (y - shot.pos.Y) / dir.Y else 60
	return shot.pos + dir * math.min(far, 60)
end

-- ───────────────────────── drawing ─────────────────────────
type On = (d: Draw, layer: string) -> ()
type Due = (d: Draw, layer: string, turn: number) -> boolean

-- black, then the colour it leans to, then white hot. Rounded, so that the same colours come back
local function inkAt(w: Work, x: number): Color3
	local tone = w.tone
	local ramp = { COLD, tone.deep:Lerp(INK, 0.35), tone.main:Lerp(tone.deep, 0.25), tone.main:Lerp(tone.light, 0.5), tone.light:Lerp(WHITE, 0.3) }
	local y = math.clamp(x, 0, 1) * (#ramp - 1)
	local i = math.min(floor(y), #ramp - 2)
	return ramp[i + 1]:Lerp(ramp[i + 2], y - i)
end

-- one emblem, or a torn page if there is nothing else
local function emblem(d: Draw, thing: Bits.Loot?, cf: CFrame, size: number, clock: number, glow: number)
	if thing then
		Bits.loot(d, cf, size, thing, clock, glow)
	else
		Bits.page(d, cf * ANG(0.5, 0, 0), size * 0.8, glow, 1)
	end
end

local function bowls(self: any, d: Draw)
	local w: Work, clock, phase, t = self.work, self.clock, self.phase, self.t
	for i = 1, w.bowls do
		local thing: Bits.Loot? = if #w.things > 0 then w.things[(i - 1) % #w.things + 1] else nil
		local start = hop(w, i)
		local x = if phase == "melt" then at(t, start, start + HOP) else 0
		if x >= 1 then
			continue
		end
		local shine = if thing then thing.light else PALE
		local from = Set.bowl(i) + V3(0, 1.55 + 0.16 * sin(clock * 1.9 + i * 1.4), 0)
		if x <= 0 then
			emblem(d, thing, CF(from) * ANG(0, clock * 0.7 + i * 1.3, 0), 0.86, clock + i, 0.12)
			Bits.glow(d, from, 2.4, shine, 0.22)
		else
			local to = V3(0, 4.4, 0)
			local p = from:Lerp(to, x) + V3(0, 5.2 * bump(x), 0)
			local e = math.max(0, x - 0.3)
			local back = from:Lerp(to, e) + V3(0, 5.2 * bump(e), 0)
			emblem(d, thing, CF(p) * ANG(x * 7, clock + x * 9, x * 3), lerp(0.92, 0.45, x), clock + i, x)
			d:path({ back, back:Lerp(p, 0.55), p }, 0.05, 0.7, shine, 0, 0.75)
		end
	end
end

local function fire(self: any, d: Draw, heat: number, ebb: number)
	local w: Work, clock = self.work, self.clock
	local wind = gust(self)
	local hit = exp(-Forge.since(self) * 5)
	-- once it is hot, the fire in front ducks, so that one can see the ink
	local duck = if self.phase == "strike" or self.phase == "press" then 0.62 else 0.45 * Ease.smooth(at(heat, 0.55, 1)) * (1 - wind)
	local tall = (1.5 + 2.2 * heat + 2.9 * wind + 1.4 * hit) * ebb
	if tall < 0.25 then
		return
	end
	local n = if d.low then 6 else 11
	for i = 1, n do
		local a = i / n * 2 * pi + 0.24
		local s, c = sin(a), cos(a)
		local r = math.min(5.9, 4.7 / math.max(math.abs(s), math.abs(c)))
		for k = 0, if d.low then 0 else 1 do
			local own = clock * (1.15 + 0.5 * rand(i * 3.1 + k)) + rand(i * 1.7) + k * 0.5
			local turn = floor(own)
			local foot = V3(s * r + (rand(i + turn * 2.7) - 0.5) * 0.9, 3, -c * r + (rand(i * 2 + turn * 1.9) - 0.5) * 0.9)
			Blaze.tongue(d, foot, V3(s * 0.13, 1, -c * 0.13), tall * (1 - duck * math.clamp(c * 1.6 + 0.5, 0, 1)) * (0.7 + 0.6 * rand(i * 2.3 + turn)), own % 1, clock, i * 1.9 + k, w.fire, k == 1 or d.low)
		end
	end
	local scale = if heat > 0.7 then 1.5 elseif heat > 0.35 then 1.2 else 0.9
	for k = 0, 3 do
		d:emit("blaze", ANG(0, k * pi / 2, 0) * CF(0, 3.1, -5.1), V3(8.6, 0.3, 1.1), scale, (0.35 + 0.95 * heat + 1.6 * wind) * ebb * (if k == 0 then 1 - duck * 1.1 elseif k == 2 then 1 else 1 - duck * 0.4), w.fire.pour)
	end
	d:emit("embers", CF(0, 4, 0), V3(10.5, 1, 10.5), 1.2, (0.5 + 1.8 * heat + 5 * wind) * ebb, if w.paint then w.fire.heart else nil)
	d:light(V3(0, 7.5, -8.5), w.tone.glow, 44, (0.6 + 1.7 * heat + 1.3 * wind) * ebb * (0.92 + 0.08 * sin(clock * 17)))
	d:light(V3(0, 9, 8), w.tone.glow, 40, (0.3 + 1.1 * heat) * ebb)
end

-- the ink in the mould: black and lazy, then boiling, then beaten into a crust with light in its cracks
local function billet(self: any, d: Draw, heat: number, full: number, ebb: number)
	if full <= 0.01 then
		return
	end
	local w: Work, clock = self.work, self.clock
	local n, since = #w.struck, Forge.since(self)
	local top = FLOOR + 1.12 * math.min(1.06, full)
	local hot = inkAt(w, heat)
	d:box(CF(0, (FLOOR + top) / 2, 0), V3(5.52, top - FLOOR, 5.52), hot, 1, "neon")
	local tone = w.tone
	Bits.glow(d, V3(0, top + 0.7, 0), 5 + 2.4 * heat, tone.glow, (0.12 + 0.36 * heat + 0.3 * gust(self)) * ebb)
	if n == 0 then
		-- rings run over it, bubbles burst on it
		for k = 0, 1 do
			local x = (clock * (0.5 + 0.6 * heat) + k * 0.5) % 1
			d:ring(CF(0, top + 0.04, 0), 0.3 + 2.3 * x, 0.12, inkAt(w, math.min(1, heat + 0.35)), 0.85 * (1 - x))
		end
		for k = 1, if d.low then 3 else 7 do
			local own = clock * (0.8 + heat) + k * 0.37
			local x, turn = own % 1, floor(own)
			local px, pz = (rand(k * 3.1 + turn) - 0.5) * 4.6, (rand(k * 5.3 + turn) - 0.5) * 4.6
			d:ball(V3(px, top, pz), V3(1, 0.7, 1) * (0.25 + 0.75 * x) * (0.5 + 0.6 * heat) * (if x > 0.9 then 1.4 else 1), inkAt(w, math.min(1, heat + 0.18)), 1)
		end
	else
		-- every blow leaves its letter in it
		local cool = Ease.smooth(at(since, 0.12, 0.55))
		local again = math.clamp(Forge.ring(self) or 0, 0, 1)
		d:box(CF(0, top + 0.03, 0), V3(5.3, 0.1, 5.3), CRUST, cool * (0.9 - 0.45 * again), "smooth")
		if cool > 0.05 then
			Blaze.veins(d, V3(0, top + 0.1, 0), 2.7, 0.5 + 0.9 * n / w.kind.strikes, { arms = if d.low then 5 else 7, steps = 3, seed = 5, wide = 0.055, heat = 0.75 + 0.25 * again, alpha = cool, t = clock, tone = w.fire, bare = true })
			Bits.letter(d, CF(0, top + 0.24, 0) * ANG(pi / 2, 0, 0), 6 + n * 3, 1.5 * Ease.outCubic(at(since, 0.12, 0.3)), tone.light:Lerp(WHITE, 0.4 + 0.4 * again), cool)
		end
	end
end

-- what a blow does to everything around it
local function answer(self: any, d: Draw)
	local w: Work = self.work
	local n, since = #w.struck, Forge.since(self)
	if n == 0 or since > 1.4 then
		return
	end
	local q, p = w.marks[n], n / w.kind.strikes
	local last = n >= w.kind.strikes
	local big = 0.75 + 0.35 * q + 0.35 * p
	local tone = w.tone
	local bright = tone.light:Lerp(WHITE, 0.25)
	local mid = V3(0, 4.9, 0)
	d:sparks(mid, since, { n = floor(14 + 18 * q + 8 * p), seed = n * 7, color = SPARK, color2 = tone.light, speed = 34 * big, spread = 0.56, gravity = 36, drag = 0.7, size = 0.24, long = 7, life = 1, from = 3.2 })
	d:sparks(mid, since, { n = 14, seed = n * 11, color = tone.main, color2 = tone.light, speed = 18 * big, spread = 0.7, gravity = 30, size = 0.42, life = 0.8, from = 3 })
	if since < 0.1 then
		d:emit("burst", CF(0, 4.9, 0), V3(6, 0.4, 6), if last then 1.7 else 1.2, 0.35 + 0.4 * q, w.fire.pour)
	end
	if since < 0.13 then
		d:emit("roll", CF(0, 0.6, 0), V3(20, 0.3, 20), 1.4, 0.5 + 0.4 * p)
	end
	-- waves: over the mould, then down on the desk
	for k = 0, 2 do
		local x = at(since, k * 0.06, 0.42 + k * 0.1)
		if x > 0 and x < 1 then
			d:ring(CF(0, if k == 2 then 0.3 else 5 + k * 0.5, 0), (if k == 2 then 10 else 3.6) + (13 + 6 * k) * big * Ease.outCubic(x), 1.5 * (1 - x) + 0.05, if k == 1 then WHITE else bright, 1 - x)
		end
	end
	local flash = at(since, 0, 0.09)
	d:ball(CF(0, 4.9, 0), V3(8, 2, 8) * (0.4 + 0.6 * Ease.outCubic(flash)) * big, bright, (1 - at(since, 0.02, 0.14)) * (if self.calm then 0.25 else 0.65))
	d:light(V3(0, 8, -7), tone.light, 48, 3.4 * big * exp(-since * 6))
	-- the letter of the seal jumps off the ink and stands in the air
	if not last then
		local size = 2.3 * Ease.back(at(since, 0.03, 0.2)) * (1 + 0.35 * at(since, 0.5, 1))
		local cf = CF(0, 6 + 6.5 * Ease.outCubic(at(since, 0.03, 0.9)), -4.6)
		Bits.letter(d, cf, 6 + n * 3, size, if q >= 1 then PALE:Lerp(WHITE, 0.4) else bright, (1 - at(since, 0.5, 0.95)) * 0.95)
		Bits.glow(d, cf.Position, 5, tone.glow, 0.5 * (1 - at(since, 0.3, 0.9)))
	end
end

-- The hammer lies on the mould like a lid, and something pushes from below.
local STEAM = { 0.75, 0.6, 0.35, 0 }
local MIST = { Theme.hex("F4EFE6") }
local function jet(d: Draw, turn: number, s: number, size: number, hot: Color3)
	if s < 0 or s > 0.5 then
		return
	end
	-- it shoots out at once and hangs in the air a little longer
	local x = at(s, 0, 0.5)
	local dir = V3(sin(turn), 0.26 + 0.3 * rand(turn * 3), -cos(turn)).Unit
	local foot = V3(sin(turn) * 3.7, 5, -cos(turn) * 3.7)
	local long = (8 + 7 * size) * Ease.outQuint(at(s, 0, 0.2))
	for k = 0, if d.low then 0 else 1 do
		local lean = V3(0, 1.2 + 1.6 * k, 0) * x
		d:lick(foot, foot + dir * long * 0.33, foot + dir * long * 0.68 + lean * 0.5, foot + dir * long * (1 - 0.2 * k) + lean, 0.7, (3.2 + 1.8 * k) * size * (0.6 + 0.6 * x), MIST, STEAM, (0.85 - 0.3 * k) * (1 - x * x), "soft")
	end
	if s < 0.12 then
		d:emit("soot", Kit.Draw.along(foot + dir * 2, dir), V3(0.6, 1, 0.6), 0.6 * size, 16, Hearth.Steam)
	end
	-- a bolt or two come with it
	d:sparks(foot, s, { n = if d.low then 3 else 6, seed = turn * 5, color = IRON, color2 = GOLD, speed = 22 * size, spread = 0.7, gravity = 40, size = 0.46, life = 0.5, kind = "box", mat = "metal" })
	d:sparks(foot, s, { n = if d.low then 5 else 10, seed = turn * 9, color = SPARK, color2 = hot, speed = 30 * size, spread = 0.5, gravity = 26, size = 0.22, long = 7, life = 0.42 })
end

-- the stone gives way: light in its cracks, first in the hearth, then all over the desk
local function cracks(self: any, d: Draw)
	local push, clock = Forge.strain(self), self.clock
	local step = Forge.step(self)
	local tone = lightOf(if step > 0 then self.win.steps[step].color else self.work.tone.light)
	Blaze.veins(d, V3(0, 2.73, 0), 9.3, 0.2 + 1.2 * push, { arms = if d.low then 5 else 8, steps = 4, seed = 8, wide = 0.06, heat = 0.55 + 0.45 * push, alpha = 1, t = clock, tone = tone, bare = true })
	if push > 0.3 then
		Blaze.veins(d, V3(0, 0.14, 0), 25, 1.25 * at(push, 0.3, 1), { arms = if d.low then 4 else 9, steps = if d.low then 4 else 5, seed = 13, wide = 0.05, heat = 0.8, alpha = 1, t = clock, tone = tone, bare = true })
	end
end

-- where a chain is fixed, below and at the lid. side = -1 on the right of the screen, 1 on the left
local function chain(side: number, lift: number): (Vector3, Vector3)
	return V3(side * 8.8, 1.2, -4.4), V3(side * 3.5, lift + 2.6, -3.4)
end
-- the middle of it, for the hand that points there
function Forge.link(self: any, side: number): Vector3
	local foot, eye = chain(side, Forge.lift(self))
	return foot:Lerp(eye, 0.55)
end

local function pressure(self: any, d: Draw)
	local w: Work, clock, t = self.work, self.clock, self.t
	local p = w.press :: Press
	local still, push = Forge.still(self), Forge.strain(self)
	local color = tint(self)
	local step, since = Forge.step(self)
	if p.wait and p.snap[1] then
		step = 1
		since = math.max(0, t - p.snap[#p.snap])
	end
	local lift = Forge.lift(self)
	local rim = Set.Forge.rim
	local gap = math.max(0.16, lift - rim)
	local bright = color:Lerp(WHITE, if still then 0.85 else 0.25 + 0.4 * push)
	d:box(CF(0, rim + gap / 2, 0), V3(7, gap, 7), bright, 1)
	if still then
		-- all that is left of the light is one line
		Bits.glow(d, V3(0, rim + 0.3, -3.6), 5, color, 0.5)
		d:light(V3(0, 5.4, -7), color, 26, 0.7)
		return
	end
	local kick = exp(-since * 7) * (if step > 0 then 1 else 0)
	local mid = V3(0, rim + 0.35, 0)
	Bits.glow(d, mid + V3(0, 0, -3.8), 5 + 4 * push + 3 * kick, color, 0.22 + 0.16 * push + 0.2 * kick)
	d:light(V3(0, 5.6, -7.5), color, 40, 0.7 + 0.9 * push + 0.9 * kick)
	-- light breaks out all around, never the same for long
	local n = if d.low then 6 else 13
	local flick = floor(clock * 16)
	for i = 1, n do
		local a = i / n * 2 * pi + 0.12 * sin(clock * 0.9 + i)
		local dir = V3(sin(a), 0.1 + 0.2 * sin(i * 3.1 + clock * 2.3), -cos(a)).Unit
		local long = (6 + 20 * push + 8 * kick) * (0.45 + 0.55 * rand(i * 3.3 + flick))
		Bits.ray(d, mid + dir * 3.4, mid + dir * (3.4 + long), 0.3 + 0.2 * push, 1.2 + 1.3 * push, color:Lerp(WHITE, 0.35), 0.35 + 0.3 * push)
	end
	-- two chains hold the lid down, until they do not
	for k, side in { -1, 1 } do
		local foot, eye = chain(side, lift)
		local torn = if p.snap[k] then t - p.snap[k] else -1
		if torn < 0 then
			local x = Ease.outCubic(at(t, 0, 0.12))
			Bits.chain(d, foot, foot:Lerp(eye, x), 0.25 * sin(clock * 61 + k) * push, IRON, 1.05)
		elseif torn < 0.9 then
			d:sparks(foot:Lerp(eye, 0.6), torn, { n = 14, seed = k * 7, color = IRON, color2 = GOLD, speed = 26, spread = 1, gravity = 46, size = 0.7, life = 0.9, kind = "box", mat = "metal" })
			d:sparks(foot:Lerp(eye, 0.6), torn, { n = 16, seed = k * 11, color = SPARK, color2 = WHITE, speed = 34, spread = 1, gravity = 20, size = 0.24, long = 6, life = 0.5 })
		end
	end
	for _, one in p.jets do
		jet(d, one.turn, t - one.at, one.size, color)
	end
	for _, time in w.taps do
		jet(d, time * 7.3, clock - time, 0.8, color)
	end
	-- every rank it climbs past goes through the hall as a wave
	if step > 0 and since < 0.5 then
		local x = at(since, 0, 0.36)
		for k = 0, 1 do
			d:ring(CF(0, if k == 0 then 0.34 else rim + 0.4, 0), 6 + (if k == 0 then 26 else 13) * Ease.outCubic(x), 1.5 * (1 - x) + 0.05, if k == 0 then color else color:Lerp(WHITE, 0.6), 1 - x)
		end
		d:sparks(mid, since, { n = if d.low then 12 else 18 + step * 3, seed = step * 5, color = color, color2 = WHITE, speed = 30 + 3 * step, spread = 0.75, gravity = 24, size = 0.3, long = 6, life = 0.5, from = 3.6 })
		if since < 0.12 then
			d:emit("roll", CF(0, 0.6, 0), V3(20, 0.3, 20), 1.2, 0.5)
		end
	end
end

-- Something great is in there: light breaks out, stones rise, sparks jump between the hammer and the iron.
local function omen(self: any, d: Draw, ebb: number)
	local m = might(self) * ebb
	if m < 0.08 then
		return
	end
	local w: Work, clock = self.work, self.clock
	local tone = w.tone
	local light = tone.light:Lerp(GOLD, 0.3)
	for i = 1, floor((if d.low then 2 else 4) + 5 * m) do
		local a = i * 2.4 + clock * 0.22
		local dir = V3(sin(a) * 0.75, 0.8 + 0.3 * sin(i * 3.1 + clock * 0.4), cos(a) * 0.75).Unit
		Bits.ray(d, V3(0, 4.6, 0) + dir, V3(0, 4.6, 0) + dir * (13 + 20 * m), 0.6, 4.6, light, (0.2 + 0.3 * m) * (0.75 + 0.25 * sin(clock * 5 + i)))
	end
	for i = 1, floor((if d.low then 4 else 8) + 12 * m) do
		local a, r = i * 2.4 + clock * 0.25, 9.6 + 6.5 * rand(i * 3.7)
		local up = Ease.smooth(math.clamp(m * 2 - rand(i * 1.3) * 0.7, 0, 1))
		local y = 0.4 + up * (2 + 11 * rand(i * 5.9)) + 0.5 * sin(clock * 1.7 + i)
		local size = 0.5 + 1.1 * rand(i * 7.3)
		d:box(CF(sin(a) * r, y, cos(a) * r) * ANG(clock * 0.5 + i, i * 2, clock * 0.3), V3(size, size * 0.8, size * 1.1), STONE, up, "rock")
	end
	d:motes(CF(0, 2, 0), clock, { n = floor(10 + 22 * m), radius = 11, height = 20, color = light, size = 0.3, period = 2, spin = 0.7, alpha = m, seed = 9 })
	if m > 0.5 then
		local step = floor(clock * 9)
		local lift = Forge.lift(self)
		for i = 1, if d.low then 1 else 3 do
			if rand(step * 1.7 + i * 3.3) < m - 0.2 then
				local a = rand(step + i * 2.1) * 2 * pi
				d:zap(V3(sin(a) * 4.4, 4.9, cos(a) * 4.4), V3(sin(a + 0.4) * 3.3, lift + 0.6, cos(a + 0.4) * 3.3), 0.16, light:Lerp(WHITE, 0.4), 0.95, step + i * 5, 0.2)
			end
		end
	end
end

-- a bowl that is not used yet: a slab of stone with an iron cross on it
local function lids(w: Work, d: Draw)
	for i = w.bowls + 1, 5 do
		local cf = CF(Set.bowl(i) + V3(0, 0.62, 0)) * ANG(0, math.rad(Set.Forge.turns[i]), 0)
		d:post(cf, 3.5, 0.6, STONE:Lerp(WHITE, 0.12), 1, "slate")
		for k = 0, 1 do
			d:box(cf * CF(0, 0.36, 0) * ANG(0, pi / 4 + k * pi / 2, 0), V3(3.5, 0.24, 0.62), IRON:Lerp(INK, 0.35), 1, "metal")
		end
		d:post(cf * CF(0, 0.5, 0), 1.1, 0.3, GOLD, 1, "metal")
	end
end

-- one letter on each pillar for every blow
local function pillars(self: any, d: Draw)
	local w: Work = self.work
	local n = w.kind.strikes
	for k, time in w.struck do
		local s = self.clock - time
		local y = lerp(6.4, 16.4, if n > 1 then (k - 1) / (n - 1) else 0.5)
		local hot = exp(-math.max(0, s) * 4)
		for side = -1, 1, 2 do
			local cf = CF(side * Set.Forge.pillar, y, -2.4)
			Bits.letter(d, cf, 6 + k * 3, (if n > 3 then 0.8 else 1.05) * Ease.back(at(s, 0.05, 0.3)), w.tone.light:Lerp(WHITE, 0.2 + 0.7 * hot), 1)
			Bits.glow(d, cf.Position, 1.9 + 2 * hot, w.tone.glow, 0.35 + 0.5 * hot)
		end
	end
end

-- everything around the core while it hangs there: light in its seams, and two eyes that open in the dark
function Forge.core(d: Draw, root: CFrame, glow: number, color: Color3, clock: number, eyes: number)
	local mid = (root * CF(0, 5.2, 0)).Position
	local beat = 0.85 + 0.15 * sin(clock * 6)
	d:ball(root * CF(0, 5.2, 0), V3(5.2, 9.2, 5.2), color, 1)
	Bits.glow(d, mid, 9 + 3 * glow, color, (0.2 + 0.4 * glow) * beat)
	d:light((root * CF(0, 6.5, -9)).Position, color, 34, 0.4 + 1.3 * glow)
	for k = 1, if d.low then 3 else 6 do
		local a = k * 1.047 + clock * 0.35
		local dir = V3(sin(a), 0.35 * sin(k * 2.3 + clock * 0.6), -cos(a)).Unit
		Bits.ray(d, mid + dir * 2.8, mid + dir * (9 + 3 * glow), 0.7, 4.2, color, 0.3 * glow * beat)
	end
	if eyes > 0.02 then
		for side = -1, 1, 2 do
			local cf = root * CF(side * 1.12, 6.35, -3.12) * ANG(0.12, side * -0.34, side * 0.42)
			d:ball(cf, V3(1.5, 0.36 * eyes, 0.36), color:Lerp(WHITE, 0.6), 1)
			Bits.glow(d, cf.Position, 1.7, color, 0.35 * math.min(1, eyes))
		end
	end
end

-- It bursts: a white heart, a pillar of light up to the roof, the stones of the forge in every direction. s = seconds since
local WRECK = 1.7
local STONE = Theme.hex("3B3634")
local BEAM = { 1, 0.95, 0.8, 0.35 }
function Forge.wreck(self: any, d: Draw, s: number, color: Color3)
	if s > WRECK then
		return
	end
	local order = self.win.order
	local big = 0.85 + order * 0.09
	local hot, soft = color:Lerp(WHITE, 0.6), if self.calm then 0.4 else 1
	local mid = V3(0, 6.2, 0)
	Blaze.blast(d, V3(0, 4.4, 0), s, 22 * big, lightOf(color))
	-- the pillar: there at once, thin again half a second later
	local x = at(s, 0, 0.62 + 0.05 * order)
	if x < 1 then
		local wide = (12 * big) * (1 - Ease.outQuad(x)) + 0.5
		d:lick(V3(0, 0, 1.5), V3(0, 34, 1.5), V3(0, 68, 1.5), V3(0, 104, 1.5), wide * 2.2, wide * 2.8, Bits.run(hot, color), BEAM, 0.85 * soft * (1 - x * x), "soft")
		d:post(CF(0, 52, 2), wide * 0.5, 104, hot:Lerp(WHITE, 0.6), (1 - x) * soft)
	end
	d:ball(mid, 13 * big * Ease.outQuint(at(s, 0, 0.1)), hot:Lerp(WHITE, 0.5), (1 - at(s, 0.03, 0.12)) * 0.9 * soft)
	-- waves: two over the ground, one standing
	for k = 0, 1 do
		local y = at(s, k * 0.07, 0.42 + k * 0.12)
		d:ring(CF(0, Set.BookTop + 0.3 + k * 0.5, 0), 4 + (46 - 14 * k) * Ease.outQuint(y) * big, 3.2 * (1 - y) + 0.05, if k == 0 then hot else WHITE, 1 - y)
	end
	local y = at(s, 0, 0.32)
	d:ring(CF(mid) * ANG(pi / 2 - 0.2, 0, 0.3), 3 + 27 * Ease.outQuint(y) * big, 1.7 * (1 - y) + 0.05, WHITE, 1 - y)
	-- blocks of the forge, their broken sides still glowing. They fly fast and fall heavy
	local n = if d.low then 8 else 18
	for i = 1, n do
		-- none straight at the camera: there it would cover the beast
		local a = 0.55 + (2 * pi - 1.1) * (i - rand(i * 3.1)) / n
		local out = (26 + 22 * rand(i * 5.7)) * big
		local up = 16 + 26 * rand(i * 7.3)
		local p = V3(sin(a) * (3.4 + out * s), 4 + up * s - 38 * s * s, -cos(a) * (3.4 + out * s))
		if p.Y > -14 then
			local size = 1.1 + 1.9 * rand(i * 2.3)
			local cf = CF(p) * ANG(s * (6 + 7 * rand(i)), i + s * 8, s * 4)
			d:box(cf, V3(size * 1.3, size, size), STONE, 1, "stone")
			if i % 2 == 0 and s < 1 then
				d:box(cf * CF(0, -size * 0.42, 0), V3(size * 1.1, size * 0.24, size * 0.84), color, 1 - s)
			end
			if s < 0.4 and not d.low then
				d:beam(p, p - V3(sin(a) * out, up - 76 * s, -cos(a) * out).Unit * 6 * (1 - s / 0.4), 0.7, hot, 0.5 * (1 - s / 0.4))
			end
		end
	end
	d:sparks(mid, s, { n = 34 + order * 6, seed = 7, color = color, color2 = WHITE, speed = 58 * big, gravity = 18, drag = 2.4, size = 0.5, long = 8, life = 0.8 })
	d:sparks(mid, s, { n = 20, seed = 12, color = IRON, color2 = GOLD, speed = 40, gravity = 58, size = 0.9, life = 1.1, kind = "box", mat = "metal" })
	d:sparks(mid, s, { n = 26, seed = 9, color = SPARK, color2 = hot, speed = 24, spread = 0.8, gravity = 30, size = 0.3, long = 4, life = 1.5 })
	if s < 0.16 then
		d:emit("embers", CF(mid), V3(5, 3, 5), 1.5, 2)
		d:emit("dust", CF(0, Set.BookTop + 0.4, 0), V3(16, 0.3, 16), 1.6, 1)
	end
	d:light(V3(0, 7, -6), hot, 70, 6 * (1 - at(s, 0, 0.8)) * soft)
end
-- and where the hammer is then
function Forge.thrown(s: number): CFrame?
	return if s > 0.75 then nil else CF(3 * s, DOWN + 96 * s, 9 * s) * ANG(s * 3.1, s * 2, -s * 5)
end

-- The forge while it stands on the desk. on and due pick the layer (Show.luau): fire, cracks and stones in the air change
-- in every second frame only on a weak phone
function Forge.draw(self: any, d: Draw, on: On, due: Due)
	local w: Work, phase, t = self.work, self.phase, self.t
	local ebb = if Forge.still(self) then 0.06 else 1
	local heat = Forge.heat(self)
	on(d, "forge")
	if phase ~= "press" then
		billet(self, d, heat, filled(self), ebb)
	end
	pillars(self, d)
	if w.bowls < 5 then
		on(d, "lids")
		lids(w, d)
	end
	on(d, "bowls")
	if phase == "lay" then
		Hearth.draw(self, d)
	elseif phase == "enter" or phase == "melt" then
		bowls(self, d)
	end
	if due(d, "flames", 1) then
		fire(self, d, if phase == "lay" or phase == "enter" then 0.12 + 0.6 * w.low else 0.15 + 0.85 * heat, ebb)
	end
	if phase == "press" and ebb == 1 and due(d, "cracks", 0) then
		cracks(self, d)
	end
	-- the chains it hangs on
	on(d, "chains")
	local lift, lug = Forge.lift(self), Set.Forge.lug
	for side = -1, 1, 2 do
		Bits.chain(d, V3(side * lug.X, lift + lug.Y, 0), V3(side * Set.Forge.pulley, Set.Forge.beam - 0.4, 0), 0, IRON, 1.5)
	end
	on(d, "loose")
	if phase == "melt" then
		-- a splash for every emblem
		for i = 1, w.bowls do
			local s = t - hop(w, i) - HOP
			if s > 0 and s < 0.7 then
				local thing = w.things[(i - 1) % math.max(1, #w.things) + 1]
				d:sparks(V3(0, FLOOR + 1.1, 0), s, { n = 13, seed = i * 5, color = if thing then thing.light else PALE, color2 = w.tone.main, speed = 14, spread = 0.36, gravity = 38, size = 0.44, life = 0.55 })
			end
		end
	elseif phase == "heat" then
		-- air races out of the hearth
		local last = w.pumped[#w.pumped]
		local s = if last then self.clock - last else 9
		if s < 0.5 then
			local x = at(s, 0, 0.45)
			d:ring(CF(0, 3.4, 0), 5 + 9 * Ease.outCubic(x), 1.3 * (1 - x) + 0.05, w.tone.light, 0.9 * (1 - x))
			d:sparks(V3(0, 3.6, 0), s, { n = 16, seed = #w.pumped * 3, color = w.tone.light, color2 = w.tone.main, speed = 24, spread = 0.4, gravity = 12, drag = 1.6, size = 0.3, long = 4, life = 0.6, from = 4.6 })
		end
	elseif phase == "strike" then
		answer(self, d)
		-- the ring that closes, on the stones of the hearth
		local x = Forge.ring(self)
		if x then
			local r = lerp(12.4, 4.9, math.min(1, x))
			local alpha = math.clamp(x * 5, 0, 1) * (1 - math.max(0, x - 1) * 2)
			d:ring(CF(0, 5.05, 0), r, 0.3 + 0.25 * math.clamp(x, 0, 1), w.tone.light:Lerp(WHITE, 0.3), alpha * 0.9)
			d:ring(CF(0, 5.05, 0), 4.9, 0.16, PALE, 0.5 + 0.5 * math.clamp(x, 0, 1))
		end
	elseif phase == "press" then
		pressure(self, d)
	end
	if (phase == "strike" or phase == "press" and ebb == 1) and due(d, "omen", 0) then
		omen(self, d, ebb)
	end
	on(d, "main")
end

return Forge
