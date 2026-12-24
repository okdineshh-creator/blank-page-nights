--!strict
-- Forging by hand: the first half of the show for everything that comes out of the forge, up to the moment the library tears.
--
-- lay     the empty forge. It stands behind the screen where the player drags emblems into the five bowls (Library.forge)
-- melt    the emblems hop into the mould one after another, the ink rises and is black
-- heat    every tap is one breath of the bellows: the fire jumps up, the ink goes from black to white hot
-- strike  a ring closes around the mould, and a tap lets the giant seal hammer fall. The last blow draws the ink up out of
--         the mould, and it hardens in the air: the core. From there on Show.luau goes on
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

export type Kind = { enter: number, melt: number, pumps: number, strikes: number, pace: number, rest: number }
local KINDS: { [string]: Kind } = {
	long = { enter = 1.7, melt = 1.7, pumps = 6, strikes = 5, pace = 0.95, rest = 0.55 }, -- the very first time
	usual = { enter = 0.5, melt = 0.9, pumps = 3, strikes = 3, pace = 0.82, rest = 0.45 },
	quick = { enter = 0.3, melt = 0.42, pumps = 0, strikes = 1, pace = 0.62, rest = 0.3 }, -- "Forge another", and ten at once
}
Forge.Kinds = KINDS

local HOP = 0.36 -- seconds an emblem is in the air
local FALL = 0.085 -- and the hammer
local LATE = 0.34 -- nobody lets the hammer go: it falls by itself this long after the rings have met
local EARLY = 0.35 -- a tap before this share of the ring's way is not a blow yet
local OUT = 0.72 -- how long the last blow is on screen before the light goes out
local DOWN, READY, PARK = 4.6, 13.6, 19.5 -- how high the face of the hammer hangs: on the ink, before a blow, out of the way
local FLOOR = Set.Forge.floor
-- how good a blow was, by its distance from the right moment in seconds
local GRADES = { { 0.07, 1, "Perfect" }, { 0.16, 0.8, "Great" }, { 0.3, 0.55, "Good" } }

export type Work = {
	kind: Kind,
	tone: Bits.Tone, -- the colours of the magic it leans to
	fire: Fire,
	paint: string?, -- the coat of the coals
	things: { Bits.Loot }, -- what lies in the five bowls. Nothing = torn pages
	pumped: { number }, -- clock time of every breath of the bellows
	breath: { number }, -- and how good it was, 0 to 1
	queued: number,
	struck: { number }, -- clock time of every blow
	marks: { number }, -- and how good it was
	words: { string },
	from: number, -- when the ring for the next blow begins to close
	drop: number?, -- when the hammer was let go
	mark: number, word: string, -- how good this blow is going to be
	top: number, -- how high the hammer hung when it was let go
	early: number, -- when somebody tapped too early
	slow: number, -- seconds of the slow moment that are left
	points: number?, -- 0 to 100, as soon as the last blow has fallen
	factor: number?, -- what the emblems already give
	most: number?, -- what the hand can add. nil = the server does not count it
	share: ((points: number) -> number)?,
	lay: { [number]: Bits.Loot }?, -- while the player still drags: what lies in which bowl
	laid: { [number]: number }, -- and since when
	low: number, -- how high the fire burns meanwhile, 0 to 1
}
export type Options = {
	kind: string, -- long usual quick
	lean: string?, -- an element
	things: { Bits.Loot }?,
	factor: number?, most: number?,
	share: ((points: number) -> number)?,
}

-- ───────────────────────── colours ─────────────────────────
local PLAIN: Bits.Tone = { main = Theme.hex("FF7A1C"), light = Theme.hex("FFC968"), deep = Theme.hex("8A2408"), glow = Theme.hex("FF8A34") }
local fires: { [string]: Fire } = {}
-- the fire of an element: white, its light, its colour, black
local function fireOf(id: string?): (Bits.Tone, Fire, string?)
	local tone = if id then Content.element[id] else nil
	if not id or not tone or id == "fire" then
		return PLAIN, Blaze.fireTone, nil
	end
	local old = fires[id]
	if not old then
		local c, light, deep = tone.main, tone.light, tone.deep
		local made: any = {
			edge = { c:Lerp(INK, 0.3), deep, deep:Lerp(INK, 0.6), INK },
			body = { light, c, c:Lerp(deep, 0.6), deep:Lerp(INK, 0.4) },
			heart = { WHITE, light:Lerp(WHITE, 0.5), light:Lerp(c, 0.4) },
			pour = { light:Lerp(WHITE, 0.6), light, c, deep, deep:Lerp(INK, 0.5) },
			glow = tone.glow,
			vein = { deep, c, light, light:Lerp(WHITE, 0.7) },
		}
		old = made
		fires[id] = made
	end
	return tone, old :: Fire, id
end

function Forge.new(o: Options): Work
	local tone, fire, paint = fireOf(o.lean)
	return {
		kind = KINDS[o.kind] or KINDS.usual, tone = tone, fire = fire, paint = paint, things = o.things or {},
		pumped = {}, breath = {}, queued = 0, struck = {}, marks = {}, words = {}, from = 0, drop = nil, mark = 0, word = "", top = READY, early = -9, slow = 0,
		points = nil, factor = o.factor, most = o.most, share = o.share, lay = nil, laid = {}, low = 0,
	}
end
-- another element while the player still drags
function Forge.lean(w: Work, id: string?)
	w.tone, w.fire, w.paint = fireOf(id)
end

local OWN = { lay = true, melt = true, heat = true, strike = true }
-- true for the phases that are played here
function Forge.runs(phase: string): boolean
	return OWN[phase] == true
end

-- ───────────────────────── numbers ─────────────────────────
-- when emblem i jumps, in seconds of the melt
local function hop(w: Work, i: number): number
	return 0.06 + (i - 1) * w.kind.melt / 5
end
local function total(w: Work): number
	return 2.5 + w.kind.pumps + w.kind.strikes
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
	if self.phase == "lay" or self.phase == "enter" then
		return 0
	elseif self.phase ~= "melt" then
		return 1
	end
	local sum = 0
	for i = 1, 5 do
		local time = hop(w, i) + HOP
		sum += Ease.back(at(self.t, time - 0.04, time + 0.22))
	end
	return sum / 5
end

-- how hot the ink is, 0 black to 1 white
function Forge.heat(self: any): number
	local w: Work, phase = self.work, self.phase
	if phase == "lay" or phase == "enter" then
		return w.low * 0.5
	elseif phase == "melt" then
		return if w.kind.pumps > 0 then math.max(0.06, w.low * 0.5 * (1 - at(self.t, 0, 0.4))) else Ease.smooth(at(self.t, 0.1, w.kind.melt + 0.3))
	elseif phase == "heat" then
		local sum = 0
		for _, time in w.pumped do
			sum += Ease.back(at(self.clock, time, time + 0.34))
		end
		return 0.06 + 0.94 * sum / w.kind.pumps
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
			-- the last blow throws it back up into the beam
			return lerp(DOWN, PARK, Ease.outCubic(at(clock, last + 0.1, last + 0.55)))
		end
		local high = READY - 0.6 + (n + 1) / w.kind.strikes * 2.6 -- a little higher every time
		local begin = if n == 0 then w.from - 0.2 else last + 0.13
		local x = Ease.smooth(at(clock, begin, w.from + w.kind.pace * 0.8))
		local shiver = at(clock, w.from + w.kind.pace * 0.7, w.from + w.kind.pace) * sin(clock * 67) * 0.09
		return lerp(if n == 0 then READY else DOWN, high, x) + shiver
	end
	return PARK + 0.14 * sin(clock * 0.8)
end

-- where the core hangs once the last blow has made it: the foot of it, like the foot of the vessel
function Forge.born(self: any): number?
	local w: Work = self.work
	local since = Forge.since(self)
	if self.phase == "strike" and #w.struck >= w.kind.strikes and since > 0.36 then
		return 4.3
	end
	return nil
end

-- ───────────────────────── the clock ─────────────────────────
local function passed(self: any, time: number): boolean
	return self.before < time and self.t >= time
end

-- Everything the player does lights the hall up a little more: the candles, the seal and the eyes of the Wardens
local function light(self: any)
	local w: Work = self.work
	local melted = 0
	if self.phase == "melt" then
		for i = 1, 5 do
			melted += if self.t >= hop(w, i) + HOP then 0.5 else 0
		end
	else
		melted = 2.5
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
		w.from = self.clock + w.kind.rest + breath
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
	end
end

-- The player does not want to watch: half of what the hand can give.
function Forge.leave(self: any)
	local w: Work = self.work
	self.hand:cue("quiet", "forge.heat")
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
	if phase == "melt" then
		if passed(self, 0) then
			hand:cue("music", "library")
			hand:cue("loop", "forge.heat", kind.melt + kind.pumps * 0.8 + kind.strikes * (kind.pace + kind.rest) + 1.6)
		end
		for i = 1, 5 do
			if passed(self, hop(w, i)) then
				hand:cue("sound", "library.page", 0.95 + i * 0.05)
			end
			if passed(self, hop(w, i) + HOP) then
				hand:cue("sound", "library.pour", 0.85 + i * 0.07)
				hand:cue("sound", "library.chime", SCALE[i])
				hand:cue("shake", 0.06 + i * 0.02)
				light(self)
			end
		end
		if t >= hop(w, 5) + HOP + (if kind.pumps > 0 then 0.32 else 0.1) then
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
				return "hush"
			end
		elseif w.drop then
			if clock >= w.drop + FALL then
				blow(self)
			end
		else
			local meet = w.from + kind.pace
			if clock > meet + LATE then
				let(self, 0.25, "Late")
			end
			-- the chains rattle as it is pulled up
			local was = clock - (self.t - math.max(0, self.before))
			if was < w.from and clock >= w.from then
				hand:cue("sound", "forge.raise", 0.94 + 0.05 * #w.struck)
				if self.win.order >= 4 and #w.struck == kind.strikes - 1 then
					hand:cue("sound", "library.heart", 1)
				end
			end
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

function Forge.view(self: any): (Shot, string, number)
	local w: Work, phase, t, clock = self.work, self.phase, self.t, self.clock
	local narrow = math.clamp(1.9 / self.aspect, 1, 1.45)
	local soft = if self.calm then 0.4 else 0
	if phase == "lay" then
		return { pos = V3(sin(clock * 0.3) * 0.25, 21.5, -25.5 * narrow), look = V3(0, 4.6, -1.4), fov = 44, roll = 0 }, "lay", 0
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
	if last then
		shot.look += V3(0, 1.4 * Ease.smooth(at(s, 0.05, 0.5)), 0)
	end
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

-- ───────────────────────── drawing ─────────────────────────
type On = (d: Draw, layer: string) -> ()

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
	for i = 1, 5 do
		local thing: Bits.Loot? = nil
		if w.lay then
			thing = w.lay[i]
			if not thing then
				continue
			end
		elseif #w.things > 0 then
			thing = w.things[(i - 1) % #w.things + 1]
		end
		local start = hop(w, i)
		local x = if phase == "melt" then at(t, start, start + HOP) else 0
		if x >= 1 then
			continue
		end
		local shine = if thing then thing.light else PALE
		local from = Set.bowl(i) + V3(0, 1.55 + 0.16 * sin(clock * 1.9 + i * 1.4), 0)
		if x <= 0 then
			-- it lands with a small bounce when it is laid in
			local since = if w.laid[i] then clock - w.laid[i] else 9
			local size = 0.86 * Ease.back(at(since, 0, 0.26))
			emblem(d, thing, CF(from + V3(0, 2.6 * (1 - Ease.outCubic(at(since, 0, 0.2))), 0)) * ANG(0, clock * 0.7 + i * 1.3, 0), size, clock + i, 0.12)
			Bits.glow(d, from, 2.4, shine, 0.22 + 0.5 * exp(-since * 5))
			if since < 0.6 then
				d:ring(CF(Set.bowl(i) + V3(0, 0.6, 0)), 1.3 + 2.6 * Ease.outCubic(at(since, 0, 0.5)), 0.3 * (1 - at(since, 0, 0.5)) + 0.03, shine, 1 - at(since, 0, 0.5))
			end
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
	local duck = if self.phase == "strike" or self.phase == "hush" then 0.62 else 0.45 * Ease.smooth(at(heat, 0.55, 1)) * (1 - wind)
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
	local done = n >= w.kind.strikes
	local top = FLOOR + 1.12 * math.min(1.06, full) - (if done then 0.8 * at(since, 0.05, 0.3) else 0)
	local hot = inkAt(w, if done then heat * (1 - 0.8 * at(since, 0.3, 0.8)) else heat)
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
		local cool = Ease.smooth(at(since, 0.12, 0.55)) * (if done then 0 else 1)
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

-- The last blow pulls the ink up after the hammer: a column of light that hardens into the core.
local function column(self: any, d: Draw)
	local w: Work = self.work
	if #w.struck < w.kind.strikes then
		return
	end
	local since = Forge.since(self)
	local tone = w.tone
	local up = Ease.back(at(since, 0.06, 0.36))
	local gone = at(since, 0.4, 0.62)
	if up > 0 and gone < 1 then
		local h = 10.4 * up
		d:ball(CF(0, FLOOR + 0.6 + h / 2, 0), V3(4.6 - 0.8 * bump(at(since, 0.06, 0.4)), h, 4.6), tone.light:Lerp(WHITE, 0.45), 1 - gone)
		for k = 0, 3 do
			local a = k * pi / 2 + since * 9
			d:ring(CF(0, FLOOR + 2 + h * (k + 0.5) / 4.6, 0) * ANG(0.2 * sin(a), 0, 0.2 * cos(a)), 3 + 1.4 * bump(at(since, 0.06 + k * 0.04, 0.5 + k * 0.03)), 0.2, tone.light, 1 - gone)
		end
	end
	if since > 0.34 and since < 0.46 then
		d:emit("roll", CF(0, 9, 0), V3(5, 7, 5), 0.9, 1.1)
		d:emit("burst", CF(0, 9.4, 0), V3(5, 8, 5), 1.5, 0.8, w.fire.pour)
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

-- the forge while it stands on the desk. ebb = how much of its light is left, desk = where the desk is
function Forge.draw(self: any, d: Draw, on: On)
	local w: Work, phase, t = self.work, self.phase, self.t
	local ebb = 1
	if phase == "hush" then
		ebb = 1 - 0.9 * Ease.smooth(at(t, 0, self.len.hush * 0.55))
	end
	local heat = Forge.heat(self)
	on(d, "forge")
	billet(self, d, heat, filled(self), ebb)
	pillars(self, d)
	on(d, "bowls")
	if phase == "lay" or phase == "enter" or phase == "melt" then
		bowls(self, d)
	end
	on(d, "flames")
	fire(self, d, if phase == "lay" or phase == "enter" then 0.12 + 0.6 * w.low else 0.15 + 0.85 * heat, ebb)
	-- the chains it hangs on
	on(d, "chains")
	local lift, lug = Forge.lift(self), Set.Forge.lug
	for side = -1, 1, 2 do
		Bits.chain(d, V3(side * lug.X, lift + lug.Y, 0), V3(side * Set.Forge.pulley, Set.Forge.beam - 0.4, 0), 0, IRON, 1.5)
	end
	on(d, "loose")
	if phase == "melt" then
		-- a splash for every emblem
		for i = 1, 5 do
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
		column(self, d)
		-- the ring that closes, on the stones of the hearth
		local x = Forge.ring(self)
		if x then
			local r = lerp(12.4, 4.9, math.min(1, x))
			local alpha = math.clamp(x * 5, 0, 1) * (1 - math.max(0, x - 1) * 2)
			d:ring(CF(0, 5.05, 0), r, 0.3 + 0.25 * math.clamp(x, 0, 1), w.tone.light:Lerp(WHITE, 0.3), alpha * 0.9)
			d:ring(CF(0, 5.05, 0), 4.9, 0.16, PALE, 0.5 + 0.5 * math.clamp(x, 0, 1))
		end
	end
	on(d, "omen")
	if phase == "strike" or phase == "hush" then
		omen(self, d, ebb)
	end
	on(d, "main")
end

return Forge
