--!strict
-- The summon show, moment by moment. It only plays what the server already decided and saved.
-- update(dt) moves the clock and gives out cues, draw(d) says what is on stage right now. No instances here,
-- so the game and the preview tool (tools/library) run exactly the same show.
--
-- enter  the library at night, pages gather round the vessel
-- fill   eight taps: pages fall in, ink climbs, a candle flares, the shelves spin faster, a new camera each time
-- hush   the stopper drops, everything holds its breath
-- split  the library opens: a bright wing above, a burning archive below, both pull at the vessel
-- pull   one side wins. The vessel races past one gate for every step of rarity
-- land   it stops over an open book in that wing
-- crack  three cracks, then it bursts
-- climb  somebody climbs out of the page as a drawing and gets their colour back
-- card   name, rarity, powers, one by one
--
-- A grimoire has a shorter way: the candles light by themselves in the colour of its magic, pages melt into a pool
-- of ink on the desk (enter, fill), and the book rises out of it, grey at first (climb, card). No vessel, no wings.
-- Ten at once: ten shut books light up in a row, the best one comes forward, then a list of all of them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Arrive = require(script.Parent.Arrive)
local Set = require(script.Parent.Set)

local Ease = Kit.Ease
type Draw = Kit.Draw

export type Win = {
	kind: string, -- beast ally book
	id: string,
	rarity: string,
	order: number, -- 1 common to 6 mythic
	element: string,
	isNew: boolean,
	star: number,
	tall: number, -- height and width of the model, for the camera
	wide: number,
	lift: number, -- how high its middle floats, 0 for everything with feet
	tone: Tone, -- the colours of its magic
}
export type Tone = { main: Color3, light: Color3, deep: Color3, glow: Color3 }
export type Mood = {
	ambient: Color3,
	sun: Color3,
	sunPower: number,
	back: Color3, -- what lies behind everything
	bloom: number,
	contrast: number,
	saturation: number,
	tint: Color3,
}
-- What a stage must be able to do. Stage.luau does it in the game, tools/library/play.luau for pictures.
export type Hand = {
	low: boolean,
	ring: (self: any, i: number, cf: CFrame, paint: string) -> (),
	piece: (self: any, name: string, cf: CFrame?, paint: string?) -> (), -- tearup teardown desk book altar bright burning; no cf = hidden
	vessel: (self: any, root: CFrame?, bones: { [string]: CFrame }) -> (),
	creature: (self: any, root: CFrame?, colour: number, power: number) -> (),
	cue: (self: any, kind: string, a: any?, b: any?) -> (), -- sound name pitch, shake power, flash color alpha, split power, clip name
}

local Show = {}
Show.__index = Show

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local at, lerp, bump = Ease.at, Ease.lerp, Ease.bump

local LONG = { enter = 1.6, hush = 1.1, split = 2.1, lead = 0.6, gate = 0.36, land = 1.0, crack = 1.25, climb = 2.5 }
local QUICK = { enter = 0.4, hush = 0.34, split = 0.8, lead = 0.28, gate = 0.2, land = 0.45, crack = 0.5, climb = 1.35 }
-- grimoires: pace = seconds between two candles, settle = a breath before the book rises
local BOOK = { enter = 1.5, pace = 0.17, settle = 0.5, climb = 2.3 }
local BOOKQUICK = { enter = 0.3, pace = 0.055, settle = 0.12, climb = 1.3 }
local BOOKTEN = { enter = 0.3, pace = 0.15, settle = 0.42, climb = 1.5 }

Show.Taps = 8
Show.Pages = 20
Show.Rings = 13 -- how many rings of shelves exist, 9 on weak phones
Show.RingsLow = 9

local RARITY = Theme.Rarity :: { [string]: { name: string, color: Color3, order: number } }
local ORDER = { "common", "uncommon", "rare", "epic", "legendary", "mythic" }
local WHITE, INK = Theme.Color.white, Theme.Color.ink
local PAGE, OLD, GOLD, PALE = Theme.Color.parchment, Theme.Color.oldPage, Theme.Color.gold, Theme.Color.goldPale
local EMBER, FIRE, HOT = Theme.hex("FF5A1E"), Theme.hex("FF8A2B"), Theme.hex("FFC24D")
local DEEP = Theme.hex("241748") -- fresh ink
local INKGLOW = Theme.hex("6A45F5") -- ink that is waking up
local LIGHT = Theme.hex("FFF3CF") -- the light of the bright wing

local MOODS: { [string]: Mood } = {
	night = { ambient = Theme.hex("4A4470"), sun = Theme.hex("93A4FF"), sunPower = 0.75, back = Theme.hex("0B0814"), bloom = 0.5, contrast = 0.05, saturation = 0, tint = WHITE },
	lit = { ambient = Theme.hex("8E6F72"), sun = Theme.hex("FFD29A"), sunPower = 1.5, back = Theme.hex("1C1220"), bloom = 0.6, contrast = 0.08, saturation = 0.08, tint = WHITE },
	hush = { ambient = Theme.hex("2C2748"), sun = Theme.hex("7C7CD0"), sunPower = 0.4, back = Theme.hex("060409"), bloom = 0.5, contrast = 0.12, saturation = -0.15, tint = WHITE },
	split = { ambient = Theme.hex("A48C80"), sun = Theme.hex("FFE9C4"), sunPower = 1.7, back = Theme.hex("1A0E14"), bloom = 0.75, contrast = 0.1, saturation = 0.1, tint = WHITE },
	bright = { ambient = Theme.hex("C0B4AC"), sun = Theme.hex("FFF2D2"), sunPower = 1.55, back = Theme.hex("FFF3D6"), bloom = 0.4, contrast = 0.04, saturation = 0.1, tint = Theme.hex("FFFAF0") },
	burning = { ambient = Theme.hex("8C5046"), sun = Theme.hex("FFAE74"), sunPower = 1.55, back = Theme.hex("2A0806"), bloom = 0.8, contrast = 0.12, saturation = 0.12, tint = Theme.hex("FFF1E8") },
}
Show.Moods = MOODS

-- What a wing turns into when something rare stands in it: the light drops and the find's own colour takes over.
local DUSK: { [string]: Mood } = {
	night = { ambient = Theme.hex("4B4070"), sun = Theme.hex("C6B6FF"), sunPower = 0.85, back = Theme.hex("0D0818"), bloom = 0.75, contrast = 0.12, saturation = 0.1, tint = WHITE },
	bright = { ambient = Theme.hex("5C4F88"), sun = Theme.hex("CDBCFF"), sunPower = 0.95, back = Theme.hex("2A1E52"), bloom = 0.75, contrast = 0.12, saturation = 0.12, tint = WHITE },
	burning = { ambient = Theme.hex("5E3A56"), sun = Theme.hex("FFC4A8"), sunPower = 1.1, back = Theme.hex("12060E"), bloom = 0.9, contrast = 0.14, saturation = 0.1, tint = WHITE },
}
local AWE = { 0, 0, 0.35, 0.72, 0.9, 1 } -- how far it goes for common, uncommon, rare, epic, legendary, mythic

local function mixMood(a: Mood, b: Mood, x: number): Mood
	return {
		ambient = a.ambient:Lerp(b.ambient, x), sun = a.sun:Lerp(b.sun, x), sunPower = lerp(a.sunPower, b.sunPower, x), back = a.back:Lerp(b.back, x),
		bloom = lerp(a.bloom, b.bloom, x), contrast = lerp(a.contrast, b.contrast, x), saturation = lerp(a.saturation, b.saturation, x), tint = a.tint:Lerp(b.tint, x),
	}
end

export type Shot = { pos: Vector3, look: Vector3, fov: number, roll: number }
type Ring = { y: number, yaw: number, paint: string }

export type Show = typeof(setmetatable(
	{} :: {
		win: Win,
		book: boolean, -- a grimoire: stays in the library, no vessel
		others: { Win }?, -- everything that was won, when it was more than one
		home: Mood, -- the library lit by the book's own magic
		bright: boolean, -- which wing wins
		short: boolean,
		calm: boolean, -- flashes are off
		low: boolean,
		len: { [string]: number },
		phase: string,
		t: number, -- seconds in this phase
		before: number, -- t one frame ago
		clock: number,
		pours: { number }, -- clock time of every pour
		queued: number,
		lastTap: number,
		rings: { Ring },
		spin: number,
		scroll: number,
		mood: Mood,
		moodFrom: Mood,
		shotFrom: Shot?,
		shotAt: number,
		shotBlend: number,
		shotKey: string,
		shot: Shot,
		skipped: boolean,
		cracks: number,
		cardFrom: number, -- added to the card's own clock, so a tap can finish it at once
		hand: Hand,
		aspect: number, -- screen width / height
	},
	Show
))

function Show.new(hand: Hand, win: Win, o: { bright: boolean, short: boolean, calm: boolean, aspect: number?, others: { Win }? }): Show
	local rings = {}
	local n = if hand.low then Show.RingsLow else Show.Rings
	for i = 1, n do
		rings[i] = { y = (i - (n + 1) / 2) * Set.Tall - 9, yaw = i * 11, paint = "night" }
	end
	local len = table.clone(if o.short and win.order < 5 then QUICK else LONG) :: { [string]: number }
	if o.short then
		len.enter = QUICK.enter -- a rare find starts like any other, then takes its time
	end
	local book = win.kind == "book"
	if book then
		len = table.clone(if o.others then BOOKTEN elseif o.short and win.order < 5 then BOOKQUICK else BOOK) :: { [string]: number }
		len.enter = if o.short then BOOKQUICK.enter else BOOK.enter
	else
		len.pace, len.settle = 0.075, if o.short then 0.3 else 0.62
		len.crack += math.max(0, win.order - 3) * (if o.short then 0.2 else 0.35)
	end
	len.climb += math.max(0, win.order - 3) * 0.2
	local home = table.clone(MOODS.lit)
	home.sun, home.ambient = home.sun:Lerp(win.tone.light, 0.45), home.ambient:Lerp(win.tone.main, 0.2)
	return setmetatable({
		win = win, book = book, others = o.others, home = home, bright = o.bright and not book, short = o.short, calm = o.calm, low = hand.low, len = len,
		phase = "enter", t = 0, before = -1, clock = 0, pours = {}, queued = 0, lastTap = 0,
		rings = rings, spin = 0, scroll = 0, mood = MOODS.night, moodFrom = MOODS.night,
		shotFrom = nil, shotAt = 0, shotBlend = 0, shotKey = "", shot = { pos = V3(0, 20, -52), look = V3(0, 8, 0), fov = 50, roll = 0 },
		skipped = false, cracks = 0, cardFrom = 0, hand = hand, aspect = o.aspect or 2,
	}, Show) :: any
end

-- ───────────────────────── small helpers ─────────────────────────
function Show.color(self: Show, order: number?): Color3
	return RARITY[ORDER[order or self.win.order]].color
end

-- When a great find arrives the picture is only ink and paper for a blink, then the colour hits.
local function blink(self: Show): number
	return if self.win.order >= 4 and not self.calm then 0.085 else 0 -- seconds
end
-- contrast and saturation of the picture right now
function Show.picture(self: Show): (number, number)
	local from = self.len.climb * 0.62
	if self.phase == "climb" and self.t >= from and self.t < from + blink(self) then
		return if self.bright then -6 else 5, -1 -- white lines on black, in every wing
	end
	return self.mood.contrast, self.mood.saturation
end

-- true in the one frame where the phase clock passes `time`
local function passed(self: Show, time: number): boolean
	return self.before < time and self.t >= time
end

local function goTo(self: Show, phase: string)
	self.phase = phase
	self.t = 0
	self.before = -1
	self.moodFrom = self.mood
end

local function wingName(self: Show): string
	return if self.book then "night" elseif self.bright then "bright" else "burning"
end
-- seconds since the winner began to climb out
local function climbed(self: Show): number
	if self.phase == "climb" then
		return self.t
	elseif self.phase == "card" or self.phase == "list" then
		return self.len.climb + self.t + (if self.phase == "list" then 9 elseif self.skipped then 3 else 0)
	end
	return 0
end

-- how much the find has lit up the wing so far, 0 to 1
local function awe(self: Show): number
	local rise = self.len.climb * 0.62
	return AWE[self.win.order] * Ease.smooth(at(climbed(self), rise, rise + 0.6))
end

local function dusk(self: Show): Mood
	local m, c = table.clone(DUSK[wingName(self)]), self:color()
	m.ambient, m.sun, m.back = m.ambient:Lerp(c, 0.2), m.sun:Lerp(c, 0.3), m.back:Lerp(c, 0.1)
	return m
end

local function wingMood(self: Show): Mood
	return if self.book then self.home else MOODS[wingName(self)]
end

-- how full the vessel is, 0 to 1, with a small bounce after every pour
function Show.level(self: Show): number
	local sum = 0
	for _, time in self.pours do
		local x = at(self.clock, time + 0.14, time + 0.5)
		sum += if x > 0 then Ease.back(x) else 0
	end
	return sum / Show.Taps
end

local function sinceLast(self: Show): number
	local last = self.pours[#self.pours]
	return if last then self.clock - last else 9
end

function Show.gates(self: Show): number
	return self.win.order
end

-- when gate g flies past, in seconds of the pull
local function gateTime(self: Show, g: number): number
	-- the last steps take longer, so a climb feels like a climb
	local extra = 0
	for k = 4, g do
		extra += self.len.gate * 0.35 * (k - 3)
	end
	return self.len.lead + (g - 1) * self.len.gate + extra
end
local function pullLength(self: Show): number
	return gateTime(self, self:gates()) + self.len.gate * 1.1
end

-- which rarity step the pull has reached and how long ago, for the words on screen
function Show.step(self: Show): (number, number)
	local n, since = 0, 0
	for g = 1, self:gates() do
		local time = gateTime(self, g)
		if self.t >= time then
			n, since = g, self.t - time
		end
	end
	return n, since
end

-- the vessel's glow: plain ink first, then the colour of every gate it passed
local function glowOrder(self: Show): number
	if self.phase ~= "pull" then
		return if self.phase == "land" or self.phase == "crack" or self.phase == "climb" or self.phase == "card" then self:gates() else 0
	end
	local n = 0
	for g = 1, self:gates() do
		if self.t >= gateTime(self, g) then
			n = g
		end
	end
	return n
end

-- ───────────────────────── the clock ─────────────────────────
function Show.tap(self: Show)
	self.lastTap = self.clock
	if self.phase == "enter" and self.t > 0.5 and not self.short then
		goTo(self, "fill")
	end
	if self.phase == "fill" and (not self.short or self.book) then
		self.queued = math.min(self.queued + 1, 2)
	elseif self.phase == "crack" then
		-- a tap brings the next crack at once
		for k = 1, 3 do
			local time = self:crackTime(k)
			if self.t < time then
				self.t = time - 1e-3
				break
			end
		end
	elseif self.phase == "card" and self.t < 9 then
		self.cardFrom = 9
	end
end

function Show.crackTime(self: Show, k: number): number
	local l = self.len.crack
	return ({ 0.12, 0.42, 0.7 })[k] * l
end

-- straight to the end of the show: the creature stands there, the card opens
function Show.skip(self: Show)
	if self.phase == "card" then
		self.cardFrom = 9
		return
	end
	self.skipped = true
	for _, ring in self.rings do
		ring.paint = wingName(self)
	end
	self.pours = {}
	for i = 1, Show.Taps do
		self.pours[i] = self.clock - 9
	end
	if self.phase ~= "climb" then
		self.hand:cue("clip", "arrive", 9)
	end
	goTo(self, "card")
	self.shotFrom = nil
	self.moodFrom = wingMood(self)
	self.hand:cue("sound", "library." .. self.win.rarity, 1)
	if not self.book then
		self.hand:cue("music", if self.bright then "libraryBright" else "libraryBurning")
	end
end

-- the list of everything won at once
function Show.list(self: Show)
	goTo(self, "list")
	self.hand:cue("sound", "library.page", 1)
end

function Show.done(self: Show): boolean
	-- the moment Card shows its buttons
	return (self.phase == "card" and self.t + self.cardFrom > 2.34) or (self.phase == "list" and self.t > 0.55)
end

local SCALE = { 1, 1.125, 1.25, 1.333, 1.5, 1.667, 1.875, 2 } -- one step of a major scale per pour

function Show.update(self: Show, dt: number)
	local hand, len = self.hand, self.len
	self.before = self.t
	self.t += dt
	self.clock += dt
	if self.before <= 0 and self.t > 0 and self.before == 0 then
		self.before = -1
	end
	local phase = self.phase

	if phase == "enter" then
		if passed(self, 0) then
			hand:cue("sound", "library.enter", 1)
			hand:cue("music", "library")
		end
		if self.t >= len.enter then
			goTo(self, "fill")
		end
	elseif phase == "fill" then
		local count = #self.pours
		local gap = self.clock - (self.pours[count] or -9)
		local go = false
		if count < Show.Taps then
			if self.short or self.book then
				go = gap > len.pace or (self.queued > 0 and gap > 0.05)
				if go and self.queued > 0 then
					self.queued -= 1
				end
			elseif self.queued > 0 and gap > 0.17 then
				self.queued -= 1
				go = true
			else
				go = gap > 2.8 and self.t > 2.8 and self.clock - self.lastTap > 2.8 -- nobody is tapping: carry on slowly
			end
		end
		if go then
			table.insert(self.pours, self.clock)
			count += 1
			hand:cue("sound", "library.page", 1 + count * 0.03)
			if not self.book then
				hand:cue("sound", "library.pour", 0.9 + count * 0.05)
			end
			hand:cue("sound", "library.flare", 1)
			hand:cue("sound", "library.chime", SCALE[count])
			hand:cue("shake", 0.05 + count * 0.02)
		elseif count == Show.Taps and gap > len.settle then
			goTo(self, if self.book then "climb" else "hush")
		end
		if self.others then
			for i, other in self.others do
				local time = self:tomeTime(i)
				if self.before < time and self.t >= time then
					hand:cue("sound", "library.gate", 0.75 + other.order * 0.14)
					hand:cue("shake", 0.05 + other.order * 0.05)
				end
			end
		end
	elseif phase == "hush" then
		if passed(self, 0) then
			hand:cue("sound", "library.hush", 1)
			hand:cue("duck", len.hush + 0.2)
		end
		if passed(self, len.hush * 0.3) then
			hand:cue("sound", "library.stopper", 1)
			hand:cue("shake", 0.25)
		end
		if self.t >= len.hush then
			goTo(self, "split")
		end
	elseif phase == "split" then
		if passed(self, 0) then
			hand:cue("sound", "library.snap", 1)
			hand:cue("sound", "library.split", 1)
			hand:cue("flash", LIGHT, 0.5)
			hand:cue("shake", 0.6)
			hand:cue("split", 0.5)
		end
		for k = 1, 3 do
			if passed(self, len.split * (0.46 + k * 0.13)) then
				hand:cue("sound", "library.tug", 0.9 + k * 0.1)
				hand:cue("shake", 0.2 + k * 0.08)
			end
		end
		if self.t >= len.split then
			goTo(self, "pull")
		end
	elseif phase == "pull" then
		if passed(self, 0) then
			hand:cue("sound", if self.bright then "library.up" else "library.down", 1)
			hand:cue("music", if self.bright then "libraryBright" else "libraryBurning")
			hand:cue("shake", 0.4)
		end
		for g = 1, self:gates() do
			if passed(self, gateTime(self, g)) then
				hand:cue("sound", "library.gate", 0.85 + g * 0.11)
				hand:cue("shake", 0.18 + g * 0.09)
				if g == self:gates() or not self.short then -- a quick pull passes them too fast to flash for each
					hand:cue("flash", self:color(g), 0.12 + g * 0.05)
				end
				if g >= 4 then
					hand:cue("split", 0.2 + g * 0.08)
				end
			end
		end
		if self.t >= pullLength(self) then
			goTo(self, "land")
		end
	elseif phase == "land" then
		if passed(self, len.land * 0.55) then
			hand:cue("sound", "library.land", 1)
			hand:cue("shake", 0.3)
		end
		if self.t >= len.land then
			goTo(self, "crack")
		end
	elseif phase == "crack" then
		for k = 1, 3 do
			if passed(self, self:crackTime(k)) then
				hand:cue("sound", "library.crack", 0.8 + k * 0.2)
				hand:cue("shake", 0.1 + k * 0.12)
			end
		end
		if self.t >= len.crack then
			goTo(self, "climb")
		end
	elseif phase == "climb" then
		if passed(self, 0) then
			if self.book then
				hand:cue("sound", "library.rise", if self.short then 1.3 else 1)
				hand:cue("shake", 0.2 + self.win.order * 0.05)
			else
				hand:cue("sound", "library.burst", 1)
				hand:cue("sound", "library.rise", if self.short then 1.3 else 1)
				hand:cue("flash", self:color():Lerp(WHITE, 0.6), 0.7)
				hand:cue("shake", 0.5 + self.win.order * 0.08)
				hand:cue("split", 0.3 + self.win.order * 0.1)
			end
			hand:cue("clip", "climb", len.climb * 0.62)
		end
		if passed(self, len.climb * 0.62 + blink(self)) then
			hand:cue("flash", self:color(), 0.2 + self.win.order * 0.06)
		end
		if passed(self, len.climb * 0.62) then
			hand:cue("clip", "arrive", 0)
			hand:cue("sound", "library.colour", 1)
			hand:cue("sound", "library." .. self.win.rarity, 1)
			hand:cue("shake", 0.2 + self.win.order * 0.06)
		end
		if self.t >= len.climb then
			goTo(self, "card")
		end
	end
	self:run(dt)
end

-- when book i of ten lights up, in seconds of the fill
function Show.tomeTime(self: Show, i: number): number
	local all = self.others or {}
	return 0.1 + (i - 1) / math.max(1, #all) * Show.Taps * self.len.pace
end

-- how fast the shelves rush past, in studs a second, t seconds after the pull began
local function rushAt(self: Show, t: number): number
	local len, whole = self.len, pullLength(self)
	if t < whole then
		return 250 * Ease.inQuad(at(t, 0, len.lead)) * (1 - 0.75 * Ease.smooth(at(t, whole - len.gate, whole)))
	end
	return 62 * (1 - Ease.outQuad(at(t - whole, 0, len.land * 0.6)))
end
-- the rush ends exactly where it began, so the finely made shelves stand around the winner
local function rushScale(self: Show): number
	local over = pullLength(self) + self.len.land * 0.6
	local sum, n = 0, 240
	for i = 1, n do
		sum += rushAt(self, (i - 0.5) / n * over) * over / n
	end
	local lap = #self.rings * Set.Tall
	return math.max(1, math.round(sum / lap)) * lap / sum
end

-- shelves, light and camera
function Show.run(self: Show, dt: number)
	local phase, t, len = self.phase, self.t, self.len
	-- how fast the shelves turn (degrees a second) and rush past (studs a second)
	local turn, rush = 3, 0
	if phase == "fill" then
		turn = 4 + #self.pours * 5 + 90 * math.exp(-sinceLast(self) * 7)
	elseif phase == "hush" then
		turn = 60 * (1 - at(t, 0, len.hush * 0.5))
	elseif phase == "split" then
		turn = 14 + 60 * (1 - at(t, 0, 0.5))
	elseif phase == "pull" then
		turn = 30
		rush = rushAt(self, t) * rushScale(self)
	elseif phase == "land" then
		turn = lerp(30, 3, at(t, 0, len.land))
		rush = rushAt(self, pullLength(self) + t) * rushScale(self)
	end
	self.spin += turn * dt
	if phase == "crack" and self.before <= 0 then
		-- settle on whole steps
		for _, ring in self.rings do
			ring.y = math.round((ring.y + 9) / Set.Tall) * Set.Tall - 9
		end
	end
	if rush > 0 then
		local n = #self.rings
		local whole = n * Set.Tall
		local step = rush * dt * (if self.bright then -1 else 1)
		for _, ring in self.rings do
			ring.y += step
			if ring.y < -whole / 2 - 9 then
				ring.y += whole
				ring.paint = wingName(self)
			elseif ring.y > whole / 2 - 9 then
				ring.y -= whole
				ring.paint = wingName(self)
			end
		end
	end
	if phase == "split" then
		for _, ring in self.rings do
			local far = math.abs(ring.y + 9) / Set.Tall
			if t > len.split * (0.1 + far * 0.055) then
				ring.paint = if ring.y > -10 then "bright" else "burning"
			end
		end
	elseif phase == "land" or phase == "crack" then
		for _, ring in self.rings do
			ring.paint = wingName(self)
		end
	elseif self.win.order >= 4 and (phase == "climb" or phase == "card" or phase == "list") then
		-- a rare find: its colour runs along the shelves, up and down from the middle
		local s = climbed(self) - self.len.climb * 0.62
		for _, ring in self.rings do
			ring.paint = wingName(self) .. (if s > 0.06 + math.abs(ring.y + 9) / Set.Tall * 0.11 then self.win.rarity else "")
		end
	end

	-- light
	local to, over = MOODS.night, 0.5
	if phase == "fill" then
		to, over = mixMood(MOODS.night, if self.book then self.home else MOODS.lit, #self.pours / Show.Taps), 0.2
	elseif phase == "hush" then
		to, over = MOODS.hush, len.hush * 0.6
	elseif phase == "split" then
		to, over = MOODS.split, 0.25
	elseif phase == "pull" then
		to, over = wingMood(self), pullLength(self) * 0.7
	elseif phase ~= "enter" then
		to, over = wingMood(self), 0.3
		local k = awe(self)
		if k > 0 then
			to = mixMood(to, dusk(self), k)
		end
	end
	if phase == "fill" then
		self.mood = mixMood(self.mood, to, math.min(1, dt * 9))
	else
		self.mood = mixMood(self.moodFrom, to, Ease.smooth(at(t, 0, over)))
	end
	self:aim(dt)
end

-- ───────────────────────── camera ─────────────────────────
-- One view for every pour. Each starts a little too close and settles, then keeps drifting.
local VIEWS: { { from: Vector3, look: Vector3, fov: number, drift: Vector3, roll: number? } } = {
	{ from = V3(-9, 4.6, -22), look = V3(0, 8.6, 0), fov = 50, drift = V3(0.8, 0.2, 0.9) },
	{ from = V3(4.6, 20.5, -12.5), look = V3(0, 12.4, 0), fov = 46, drift = V3(-0.7, 0.2, 0) },
	{ from = V3(-2, 44, -13), look = V3(0, 2, 0), fov = 60, drift = V3(0.3, -1.6, 0), roll = -10 },
	{ from = V3(22.2, 10.2, -27.4), look = V3(4, 8.8, -1), fov = 38, drift = V3(-0.6, 0, -0.6) },
	{ from = V3(-14, 17.5, -22), look = V3(0, 7.8, 0), fov = 44, drift = V3(1.2, -0.3, 0) },
	{ from = V3(6, 1.9, -13), look = V3(0, 16.5, 3), fov = 70, drift = V3(-0.5, 0, -0.4), roll = 6 },
	{ from = V3(-2.6, 7.6, -14.5), look = V3(0, 6.7, 0), fov = 38, drift = V3(0.4, 0, 0.5) },
	{ from = V3(0, 12, -46), look = V3(0, 11.5, 0), fov = 54, drift = V3(0, 0, 1.6) },
}

-- how far back a shot must stand so the creature fits
local function room(self: Show): number
	return math.max(self.win.tall * 1.05, self.win.wide * 1.7, 5)
end

-- the lowest point of the winner once it stands or floats
local function foot(self: Show): number
	return Set.BookTop + math.max(0, self.win.lift - self.win.tall / 2)
end

function Show.view(self: Show): (Shot, string, number)
	local phase, t, len, clock = self.phase, self.t, self.len, self.clock
	local narrow = math.clamp(1.9 / self.aspect, 1, 1.45) -- stand further back on tablets
	local side = if self.bright then 1 else -1
	if phase == "enter" then
		local x = Ease.outCubic(at(t, 0, len.enter))
		return { pos = V3(lerp(-14, 0, x), lerp(30, 12.5, x), lerp(-60, -37, x)), look = V3(0, lerp(4, 9.5, x), 0), fov = 52, roll = lerp(-5, 0, x) }, "enter", 0
	elseif phase == "fill" and self.book then
		-- one slow sweep down to the page
		local x = Ease.smooth(at(t, 0, Show.Taps * len.pace + len.settle))
		if self.others then
			return { pos = V3(lerp(-3, 2, x), lerp(12, 10.5, x), lerp(-38, -33, x) * narrow), look = V3(0, 9, 0), fov = 52, roll = 0 }, "sweep", 0.3
		end
		return { pos = V3(lerp(2, -6, x), lerp(13, 9, x), lerp(-34, -19, x) * narrow), look = V3(0, lerp(8, 4.4, x), 0), fov = 52, roll = lerp(0, -3, x) }, "sweep", 0.3
	elseif phase == "fill" then
		local n = #self.pours
		if n == 0 then
			return { pos = V3(sin(clock * 0.4) * 1.5, 12.5, -37 + t * 0.4), look = V3(0, 9.5, 0), fov = 52, roll = 0 }, "enter", 0
		end
		if self.short then
			local x = Ease.smooth(at(clock, self.pours[1], self.pours[1] + 1))
			return { pos = V3(lerp(-10, 3, x), lerp(6, 9, x), lerp(-26, -22, x)), look = V3(0, 9, 0), fov = 54, roll = 0 }, "fast", 0.2
		end
		local v = VIEWS[n]
		local s = sinceLast(self)
		local punch = 1 - 0.13 * math.exp(-s * 11)
		return { pos = v.look + (v.from - v.look) * punch * narrow + v.drift * s, look = v.look, fov = v.fov * (1 + 0.05 * math.exp(-s * 9)), roll = v.roll or 0 }, "pour" .. n, if self.calm then 0.4 else 0
	elseif phase == "hush" then
		local x = Ease.smooth(at(t, 0, len.hush))
		return { pos = V3(0, lerp(9.5, 8.4, x), lerp(-25, -17, x)), look = V3(0, lerp(9.5, 8, x), 0), fov = lerp(48, 42, x), roll = 0 }, "hush", if self.calm then 0.3 else 0
	elseif phase == "split" then
		local x = Ease.outCubic(at(t, 0, len.split))
		return { pos = V3(lerp(-7, 5, x), lerp(10.5, 7.5, x), lerp(-31, -43, x) * narrow), look = V3(0, lerp(10.5, 7.5, x), 0), fov = lerp(56, 72, x), roll = lerp(-3, 3, x) }, "split", if self.calm then 0.35 else 0
	elseif phase == "pull" then
		local whole = pullLength(self)
		local x = at(t, 0, whole)
		local a = t * 1.1
		local pos = V3(sin(a) * 7, 10 - side * (17 + 3 * sin(t * 2)), -cos(a) * 9)
		return { pos = pos, look = V3(0, 10 + side * 14, 0), fov = 66 + 14 * Ease.inQuad(at(t, 0, len.lead)) - 8 * x, roll = sin(t * 1.7) * (if self.calm then 2 else 9) }, "pull", 0.25
	elseif phase == "land" then
		local x = Ease.outCubic(at(t, 0, len.land))
		return { pos = V3(lerp(-16, -5, x), lerp(6, 8.5, x), lerp(-34, -27, x) * narrow), look = V3(0, 9.5, 0), fov = 54, roll = 0 }, "land", 0.35
	elseif phase == "crack" then
		local n = 0
		for k = 1, 3 do
			if t >= self:crackTime(k) then
				n = k
			end
		end
		local s = if n > 0 then t - self:crackTime(n) else t
		local spots = { [0] = V3(-5, 8.5, -26), V3(7, 10, -18), V3(-7, 14, -15.5), V3(0, 9.5, -14) }
		local looks = { [0] = V3(0, 9.5, 0), V3(0, 12, 0), V3(0, 12.4, 0), V3(0, 12.6, 0) }
		local pos, look = spots[n], looks[n]
		return { pos = look + (pos - look) * (1 - 0.1 * math.exp(-s * 10) - 0.03 * s), look = look, fov = 48, roll = ({ [0] = 0, 4, -5, 0 })[n] }, "crack" .. n, if self.calm or n == 0 then 0.3 else 0
	end
	-- climb and card look at the creature: low and close first, then the whole body with room for the card
	local size = room(self)
	local top = foot(self)
	if phase == "climb" then
		local rise = len.climb * 0.62
		if t < rise then
			local x = Ease.smooth(at(t, 0, rise))
			return { pos = V3(lerp(-5, -3.2, x), lerp(7.5, top + 1.1, x), lerp(-21, -8 - size * 0.75, x) * narrow), look = V3(0, lerp(5.5, top + self.win.tall * 0.42, x), 0), fov = lerp(62, 50, x), roll = lerp(4, 0, x) }, "climb", 0.12
		end
		local x = Ease.outCubic(at(t, rise, len.climb))
		return { pos = V3(lerp(2.4, 0.6, x), top + lerp(0.6, self.win.tall * 0.5, x), (-5.5 - size * lerp(0.95, 1.35, x)) * narrow), look = V3(0, top + self.win.tall * lerp(0.55, 0.5, x), 0), fov = 50, roll = lerp(-5, 0, x) }, "stand", if self.calm then 0.3 else 0
	end
	if phase == "list" then
		return { pos = V3(sin(clock * 0.4) * 0.8, 15, -34 * narrow), look = V3(0, 9, 0), fov = 52, roll = 0 }, "list", 0.5
	end
	-- the creature stands left of the middle, the card on the right
	local shift = math.min(size * 0.74, 6) * math.clamp(self.aspect / 2, 0.55, 1)
	local sway = sin(clock * 0.45) * 0.5
	return { pos = V3(sway - shift * 0.35, top + self.win.tall * 0.52, (-6 - size * 1.35) * narrow), look = V3(-shift, top + self.win.tall * 0.47, 0), fov = 50, roll = 0 }, "card", if self.skipped then 0 else 0.7
end

local function mixShot(a: Shot, b: Shot, x: number): Shot
	return { pos = a.pos:Lerp(b.pos, x), look = a.look:Lerp(b.look, x), fov = lerp(a.fov, b.fov, x), roll = lerp(a.roll, b.roll, x) }
end

function Show.aim(self: Show, _dt: number)
	local shot, key, blend = self:view()
	if key ~= self.shotKey then
		self.shotFrom = if self.shotKey == "" then nil else self.shot
		self.shotKey = key
		self.shotAt = self.clock
		self.shotBlend = blend
	end
	if self.calm then
		shot.roll = 0
	end
	local x = if self.shotBlend > 0 then at(self.clock, self.shotAt, self.shotAt + self.shotBlend) else 1
	self.shot = if self.shotFrom and x < 1 then mixShot(self.shotFrom, shot, Ease.smooth(x)) else shot
end

-- ───────────────────────── drawing ─────────────────────────
-- one tongue of fire: a drop with a real point
local function drop(d: Draw, foot: Vector3, tip: Vector3, width: number, color: Color3)
	local up = tip - foot
	local dir = up.Unit
	d:ball(Kit.Draw.along(foot + dir * width * 0.55, up), V3(width, width * 1.3, width), color)
	d:cone(Kit.Draw.along(foot + dir * width * 0.72, up), width * 0.47, up.Magnitude - width * 0.72, color)
end

local function flame(d: Draw, p: Vector3, size: number, t: number, seed: number, bend: Vector3, bright: number, tone: Tone?)
	if size <= 0.03 then
		return
	end
	local f = 1 + 0.12 * sin(t * 11 + seed * 3) + 0.08 * sin(t * 17 + seed)
	local tip = V3(sin(t * 5 + seed) * 0.18, 0, cos(t * 4 + seed * 2) * 0.18) * size + bend
	local h = 3.7 * size * f
	local outer, inner = if tone then tone.main else FIRE, if tone then tone.light else HOT
	drop(d, p, p + V3(0, h, 0) + tip, 1.7 * size, outer)
	drop(d, p + V3(0, 0.1 * size, -0.35 * size), p + V3(0, h * 0.72, -0.35 * size) + tip * 0.7, 1.1 * size, inner)
	d:ball(p + V3(0, h * 0.2, -0.62 * size), V3(0.6 * size, h * 0.3, 0.6 * size), WHITE, 1)
	d:ball(p + V3(0, h * 0.35, 0), 4.6 * size, inner, 0.09 * bright)
	if not d.low then
		d:ball(p + V3(0, h * 0.35, 0), 6.6 * size, outer, 0.05 * bright)
	end
end

-- a big tongue of fire that bends as it rises: soft lumps that shrink, then a point
local function tongue(d: Draw, foot: Vector3, side: Vector3, h: number, w: number, q: number, color: Color3, lumps: number)
	if h < 1 then
		return
	end
	local tall = h * (1 + 0.08 * sin(q * 2.7))
	local function spot(f: number): Vector3
		return foot + V3(0, tall * f, 0) + side * (sin(q - f * 3.6) * w * 0.6 * f)
	end
	local last, top = foot, 0.62
	for k = 1, lumps do
		local f = top * k / lumps
		local p = spot(f)
		local wide = w * (1 - f * 0.72)
		d:ball(Kit.Draw.along((last + p) / 2, p - last), V3(wide, (p - last).Magnitude * 1.5, wide), color)
		last = p
	end
	local from = spot(top - 0.14)
	d:cone(Kit.Draw.along(from, spot(1) - from), w * 0.3, (spot(1) - from).Magnitude, color)
end

local function candles(self: Show, d: Draw, desk: CFrame)
	local phase, t = self.phase, self.t
	for i = 1, #Set.Candles do
		local lit = self.pours[i]
		if lit then
			local s = self.clock - lit
			local size = Ease.back(at(s, 0, 0.22)) * (1 + 1.1 * math.exp(-s * 6))
			local bend = V3()
			local p = desk * Set.wick(i)
			if phase == "hush" then
				local x = Ease.smooth(at(t, 0, self.len.hush * 0.7))
				size *= lerp(1, 0.42, x)
				bend = (V3(0, p.Y, 0) - p) * V3(1, 0, 1) * 0.11 * x
			elseif phase == "split" then
				size *= 1 + 0.9 * math.exp(-t * 5)
			end
			flame(d, p, size * 0.92, self.clock, i, bend, if self.calm then 0.7 else 1, if self.book then self.win.tone else nil)
			if i % 2 == 0 or s < 0.4 then
				d:light(p + V3(0, 2, 0), if self.book then self.win.tone.glow else HOT, 34, 1.5 * size)
			end
		end
	end
end

local function pageAt(d: Draw, cf: CFrame, size: number, glow: number, alpha: number, edge: Color3?)
	d:box(cf, V3(2.3, 3.1, 0.06) * size, PAGE:Lerp(LIGHT, glow), alpha, if glow > 0.5 then "neon" else "smooth")
	if d.low then
		return
	end
	-- a torn corner and three lines of writing
	d:box(cf * CF(1.0 * size, -1.3 * size, 0) * ANG(0, 0, 0.7), V3(0.9, 0.7, 0.05) * size, OLD, alpha, "smooth")
	for k = 1, 3 do
		d:box(cf * CF(-0.1 * size, (1.2 - k * 0.62) * size, 0), V3(1.6 - k * 0.16, 0.13, 0.1) * size, edge or INK, alpha * 0.8, "smooth")
	end
end

-- where page i floats while it waits its turn
local function orbit(self: Show, i: number): CFrame
	local clock = self.clock
	local a = i / Show.Pages * 2 * pi + clock * 0.42 + Ease.rand(i * 1.7) * 0.5
	local r = 9.4 + 3.4 * Ease.rand(i * 3.1)
	local y = 5.5 + 9 * Ease.rand(i * 4.7) + sin(clock * 1.3 + i) * 0.5
	-- they fly in from the dark at the start
	local x = if self.phase == "enter" then Ease.outCubic(at(self.t, i * 0.02, 0.7 + i * 0.03)) else 1
	r += (1 - x) * 46
	y += (1 - x) * 22
	return CF(sin(a) * r, y, -cos(a) * r) * ANG(0, -a + pi / 2 + (1 - x) * 6, 0) * ANG(sin(clock * 1.7 + i * 2) * 0.3, 0.5, 0.25 * sin(clock * 1.1 + i))
end

local function waitingPages(self: Show, d: Draw, neck: Vector3)
	local step = Show.Pages / Show.Taps
	for i = 1, Show.Pages do
		local tap = math.ceil(i / step - 1e-6)
		local time = self.pours[math.min(tap, Show.Taps)]
		if not time then
			if not (d.low and i % 2 == 0) then
				pageAt(d, orbit(self, i), 1, 0, 1)
			end
		else
			local first = math.floor((tap - 1) * step) + 1
			local x = at(self.clock, time + (i - first) * 0.05, time + (i - first) * 0.05 + 0.36)
			if x < 1 then
				local from = orbit(self, i)
				local a, b, c = from.Position, neck + V3(from.X * 0.25, 7.5, from.Z * 0.25), neck
				local e = Ease.inQuad(x) * 0.6 + x * 0.4
				local p = a:Lerp(b, e):Lerp(b:Lerp(c, e), e)
				pageAt(d, CF(p) * (from - a) * ANG(x * 7, x * 9, x * 3), lerp(1.15, 0.42, x), x, 1)
				d:path({ a:Lerp(p, 0.55), a:Lerp(p, 0.8), p }, 0.05, 0.7 * (1 - x * 0.4), PALE, 0, 0.55)
			end
		end
	end
end

-- the ink inside the glass, its surface and what moves in it
local function ink(self: Show, d: Draw, root: CFrame, glow: number, color: Color3)
	local level = self:level()
	local low, high = Set.Ink.low, Set.Ink.high
	local h = math.max(0.25, level * (high - low))
	local s = sinceLast(self)
	local slosh = 0.16 * math.exp(-s * 3.2) * sin(s * 17)
	local body = Theme.hex("3B2399"):Lerp(color, glow)
	d:post(root * CF(0, low + h / 2, 0), Set.Ink.width, h, body, 1, "neon")
	if glow < 0.5 then
		local band = math.min(1.5, h * 0.4)
		d:post(root * CF(0, low + h - band / 2, 0), Set.Ink.width + 0.03, band, INKGLOW, 1 - glow * 2, "neon")
	end
	local top = root * CF(0, low + h, 0) * ANG(slosh, 0, slosh * 0.7)
	d:post(top, Set.Ink.width + 0.04, 0.2, DEEP:Lerp(PALE, 0.35):Lerp(color, glow), 1, "neon")
	d:ring(top * CF(0, 0.14, 0), Set.Ink.width / 2 * (0.35 + 0.6 * ((self.clock * 0.7) % 1)), 0.12, PALE, 0.7 * (1 - (self.clock * 0.7) % 1))
	-- light trapped in the ink climbs in a slow spiral
	local n = if d.low then 4 else 9
	for i = 1, n do
		local x = (self.clock * 0.22 + i / n) % 1
		local a = x * 5 + i * 2.4
		local y = low + x * h
		local r = Set.Ink.width / 2 + 0.06
		d:ball((root * CF(sin(a) * r, y, -cos(a) * r)).Position, 0.2 + 0.3 * bump(x), PALE:Lerp(color, glow), bump(x) * 0.95)
	end
	-- somebody looks back
	local tap = #self.pours
	if (tap >= 6 or self.phase ~= "fill") and self.phase ~= "enter" and glow < 0.9 and not self.short then
		local since = if tap >= 6 then self.clock - self.pours[6] else 9
		local open = Ease.back(at(since, 0.25, 0.5)) * (if (self.clock % 2.3) < 0.12 then 0.1 else 1)
		local eye = if self.win.order >= 4 then self:color() else PALE
		local y = low + math.min(h - 0.8, 5)
		for _, side in { -1, 1 } do
			local a = rad(17 * side + sin(self.clock * 0.9) * 6)
			local r = Set.Ink.width / 2 + 0.04
			d:ball(root * CF(sin(a) * r, y, -cos(a) * r) * ANG(0, -a, rad(-14 * side)), V3(0.95, 0.62 * open, 0.16), eye, 1)
			d:ball(root * CF(sin(a) * (r + 0.06), y, -cos(a) * (r + 0.06)) * ANG(0, -a, 0), V3(0.2, 0.52 * open, 0.12), INK, 1, "smooth")
		end
	end
	if glow > 0.05 then
		d:ball((root * CF(0, 5.2, 0)).Position, V3(11, 14, 11), color, 0.07 * glow)
		d:light((root * CF(0, 6.5, -9)).Position, color, 34, 1.5 * glow)
	end
end

-- broken lines on the glass. x = 0 to 1 how far they have run
local function crackLines(d: Draw, root: CFrame, seed: number, x: number, color: Color3)
	local a, y = (Ease.rand(seed) - 0.5) * 60, 4.2 + Ease.rand(seed + 1) * 3.2
	local r = 3.16
	local function point(deg: number, high: number): Vector3
		local q = rad(deg)
		return (root * CF(sin(q) * r, high, -cos(q) * r)).Position
	end
	for branch = 0, 2 do
		local pa, py = a, y
		local dir = branch * 2.2 + seed
		for k = 1, 5 do
			if x * 5 > k - 1 then
				local grow = math.min(1, x * 5 - (k - 1))
				local na = pa + cos(dir + Ease.rand(seed + branch * 7 + k) * 1.6) * 15 * grow
				local ny = math.clamp(py + sin(dir + Ease.rand(seed + branch * 9 + k) * 1.6) * 1.1 * grow, 1.7, 9)
				d:beam(point(pa, py), point(na, ny), 0.24 - k * 0.03, WHITE:Lerp(color, 0.35), 1)
				pa, py = na, ny
			end
		end
	end
	-- light pours out of the crack: wide far away, narrow at the glass
	local out = point(a, y)
	local dir = (out - (root * CF(0, y, 0)).Position).Unit
	local long = 15 * x
	d:cone(Kit.Draw.along(out + dir * long, -dir), 3.4 * x, long, color, 0.2)
	d:cone(Kit.Draw.along(out + dir * long * 0.8, -dir), 1.5 * x, long * 0.8, WHITE, 0.28)
end

-- glow at both ends of the endless tower
local function ends(self: Show, d: Draw, up: number, down: number)
	local reach = #self.rings * Set.Tall / 2 - 6
	if up > 0 then
		for k = 1, 4 do
			d:disc(CF(0, reach - k * 0.8, 0), 84 - k * 17, (LIGHT:Lerp(self:color(), awe(self) * 0.6)):Lerp(WHITE, k / 4), up * (0.35 + k * 0.16))
		end
	end
	if down > 0 then
		for k = 1, 4 do
			d:disc(CF(0, -reach + k * 0.8, 0), 84 - k * 17, (EMBER:Lerp(HOT, k / 4)):Lerp(self:color(), awe(self) * 0.7), down * (0.35 + k * 0.16))
		end
	end
end

local function shafts(d: Draw, t: number, color: Color3, alpha: number, n: number, low: number)
	for i = 1, n do
		local a = lerp(-1.7, 1.7, (i - 0.5) / n) + 0.1 * sin(t * 0.3 + i)
		local r = 14 + 14 * Ease.rand(i * 2.7)
		local top = V3(sin(a) * r * 0.5, 96, cos(a) * r * 0.5)
		local foot = V3(sin(a) * r * 1.7, low, cos(a) * r * 1.7)
		local w = 3 + 5 * Ease.rand(i * 5.1)
		d:beam(top, foot, w, color, alpha * (0.6 + 0.4 * sin(t * 0.8 + i * 2)))
	end
end

-- a chain from a to b with a little slack, drawn as links that face each other in turn
local function chain(d: Draw, a: Vector3, b: Vector3, sag: number, color: Color3, size: number)
	local gap = (b - a).Magnitude
	local n = math.clamp(math.floor(gap / (size * 1.35)), 3, if d.low then 10 else 26)
	local last = a
	for i = 1, n do
		local x = i / n
		local p = a:Lerp(b, x) + V3(0, -sag * bump(x), 0)
		local cf = Kit.Draw.along((last + p) / 2, p - last)
		d:ring(cf * ANG(pi / 2, 0, 0) * ANG(0, 0, if i % 2 == 0 then pi / 2 else 0), size, size * 0.34, color, 1)
		last = p
	end
end

local function speedLines(self: Show, d: Draw, rush: number)
	local n = if d.low then 14 else 34
	local side = if self.bright then -1 else 1
	for i = 1, n do
		local a = Ease.rand(i * 3.3) * 2 * pi
		local r = 11 + 34 * Ease.rand(i * 5.9)
		local x = (self.clock * (1.6 + Ease.rand(i * 7.1)) + Ease.rand(i)) % 1
		local y = 10 + side * (x * 150 - 75)
		local long = (6 + 16 * Ease.rand(i * 2.2)) * rush
		local p = V3(sin(a) * r, y, cos(a) * r)
		if self.bright and i % 4 == 0 then
			pageAt(d, CF(p) * ANG(x * 9 + i, x * 6, i), 1.2, 0, 1)
		else
			d:beam(p, p + V3(0, long, 0), 0.12 + 0.2 * Ease.rand(i * 9.1), if self.bright then WHITE else (if i % 2 == 0 then EMBER else HOT), 0.75 * rush)
		end
	end
end

local function gate(self: Show, d: Draw, y: number, order: number, open: number)
	local color = self:color(order)
	local cf = CF(0, y, 0) * ANG(0, self.clock * 0.7, 0)
	local r = 15 + order * 0.6
	d:ring(cf, r, 1.5 + order * 0.12, color, 0.95 * open)
	d:ring(cf * CF(0, 0.4, 0), r + 2.6, 0.4, color:Lerp(WHITE, 0.5), 0.9 * open)
	d:ring(cf * CF(0, -0.4, 0), r - 2.4, 0.3, color:Lerp(WHITE, 0.6), 0.9 * open)
	local n = 4 + order * 2
	for i = 1, n do
		local a = i / n * 2 * pi
		d:box(cf * ANG(0, a, 0) * CF(0, 0, -r) * ANG(0, pi / 4, 0), V3(1.9, 0.9, 1.9), color:Lerp(WHITE, 0.4), open)
	end
	if order >= 4 then
		d:glyph(cf, r - 3, color, 0.8 * open, self.clock * 2, 1, order)
	end
end

local function clouds(self: Show, d: Draw, alpha: number)
	if self.bright then
		shafts(d, self.clock, LIGHT, 0.07 * alpha, if d.low then 3 else 7, -12)
		d:motes(CF(0, -4, 0), self.clock, { n = 26, radius = 24, height = 34, color = PALE, size = 0.34, period = 7, spin = 0.05, alpha = alpha })
		-- paper birds circle the pillars
		for i = 1, if d.low then 3 else 7 do
			local a = self.clock * (0.22 + 0.05 * (i % 3)) + i * 1.9
			local r = 24 + 3 * i
			local y = 13 + i * 3.4 + sin(self.clock + i) * 1.4
			local cf = CF(sin(a) * r, y, cos(a) * r) * ANG(0, a + pi / 2, 0)
			local flap = sin(self.clock * 7 + i * 2) * 0.6
			for _, s in { -1, 1 } do
				d:box(cf * ANG(0, 0, s * (0.35 + flap)) * CF(s * 1.2, 0, 0) * ANG(0, s * 0.5, 0), V3(2.4, 0.07, 1.4), WHITE, alpha, "smooth")
			end
			d:box(cf * CF(0, 0, -0.5), V3(0.34, 0.3, 2.3), OLD, alpha, "smooth")
		end
	else
		-- from epic on the fire burns in the colour of the find. A little of it would only turn the flames to mud
		local k0, own = if self.win.order >= 4 then awe(self) else 0, self:color()
		local deep, mid, hot = EMBER:Lerp(own:Lerp(INK, 0.25), k0), FIRE:Lerp(own, k0), HOT:Lerp(own:Lerp(WHITE, 0.6), k0)
		d:sparks(CF(0, -18, 0), (self.clock * 0.5) % 1 * 2.6, { n = 16, seed = math.floor(self.clock * 0.5), color = hot, color2 = deep, speed = 17, spread = 0.35, gravity = -3, size = 0.4, life = 2.6, from = 0 })
		d:motes(CF(0, -14, 0), self.clock, { n = 46, radius = 30, height = 48, color = mid, size = 0.42, period = 4.4, spin = 0.12, alpha = alpha })
		-- fires around the back, highest at the sides so they frame whoever stands on the book
		for i = 1, 6 do
			local a = ({ -2, -1.3, -0.62, 0.5, 1.2, 1.95 })[i]
			local r = 46 + 7 * Ease.rand(i)
			local w = 8.5 + 3 * Ease.rand(i * 5.7)
			local h = (15 + 17 * math.abs(sin(a)) + 5 * Ease.rand(i * 3)) * alpha
			local q = self.clock * (3 + Ease.rand(i * 4.3)) + i * 2.3
			local side, near = V3(cos(a), 0, -sin(a)), V3(-sin(a), 0, -cos(a))
			local foot = V3(sin(a) * r, -9, cos(a) * r)
			d:ball(foot - V3(0, 4, 0), V3(w * 2.3, 22, w * 1.4), deep)
			tongue(d, foot, side, h + 9, w, q, deep, if d.low then 2 else 3)
			if not d.low then
				tongue(d, foot + side * w * 0.8, side, (h + 9) * 0.66, w * 0.72, q * 1.13 + 2, deep, 2)
				tongue(d, foot - side * w * 0.85, side, (h + 9) * 0.56, w * 0.66, q * 1.21 + 4, deep, 2)
				tongue(d, foot + near * w * 0.6 + side * w * 0.36, side, (h + 9) * 0.42, w * 0.44, q * 1.3 + 1, mid, 2)
			end
			tongue(d, foot + near * w * 0.6 - side * w * 0.16, side, (h + 9) * 0.6, w * 0.6, q + 0.4, mid, 2)
			tongue(d, foot + near * w * 0.95, side, (h + 9) * 0.42, w * 0.34, q + 0.9, hot, 1)
		end
		for i = 1, 5 do
			local a = i * 1.26 + 0.5
			local top = V3(sin(a) * 33, 62, cos(a) * 33)
			chain(d, top, V3(sin(a) * 24, 2 + i * 3, cos(a) * 24), -3 * sin(self.clock * 0.7 + i), Theme.hex("1A0D12"), 1.7)
		end
	end
end

-- the great ring behind the winner: a sun dial of light above, a black sun below
local function halo(self: Show, d: Draw, x: number, color: Color3)
	if x <= 0 then
		return
	end
	local size = room(self)
	local mid = CF(0, foot(self) + self.win.tall * 0.55, 9 + size * 0.5) * ANG(pi / 2, 0, 0)
	local t = self.clock
	local r = (size * 1.05 + 1.5) * Ease.back(x)
	local base = if self.bright then WHITE elseif self.book then self.win.tone.deep:Lerp(INK, 0.5) else INK
	d:disc(mid * CF(0, -0.8, 0), r * 0.94, base, if self.bright then 0.5 * x elseif self.book then 0.8 * x else 0.92 * x)
	d:disc(mid * CF(0, -0.6, 0), r * 0.8, if self.book then self.win.tone.main else color, 0.22 * x)
	d:ring(mid, r, 0.5, color, x)
	d:ring(mid * ANG(0, t * 0.3, 0), r * 1.16, 0.2, if self.bright then GOLD elseif self.book then self.win.tone.main else EMBER, x, 300)
	d:ring(mid * ANG(0, -t * 0.4, 0), r * 0.86, 0.14, color:Lerp(WHITE, 0.4), x, 330)
	-- the rare ones stand in front of a slow wheel of light
	if self.win.order >= 4 then
		local spokes = if d.low then 6 else 4 + self.win.order * 2
		for i = 1, spokes do
			local a = i / spokes * 2 * pi + t * 0.1 * (if i % 2 == 0 then 1 else -0.7)
			local long = (30 + 14 * Ease.rand(i * 5.9)) * x
			local far = mid * CF(0, 2.5, 0) * ANG(0, a, 0) * CF(0, 0, -long)
			d:cone(far * ANG(pi / 2, 0, 0), long * (0.09 + 0.05 * Ease.rand(i * 2.3)), long, if i % 3 == 0 then color:Lerp(WHITE, 0.6) else color, (0.1 + 0.05 * sin(t * 1.6 + i * 2.1)) * x)
		end
	end
	-- strokes: more and longer the rarer it is
	local n = (if d.low then 6 else 12) + self.win.order * (if d.low then 2 else 6)
	for i = 1, n do
		local a = i / n * 2 * pi + t * 0.06
		local long = (1.6 + 4.2 * Ease.rand(i * 3.7) + self.win.order * 0.7) * (0.85 + 0.15 * sin(t * 3 + i * 2)) * x
		local cf = mid * ANG(0, a, 0) * CF(0, -0.3, -r * 1.22) * ANG(-pi / 2, 0, 0)
		d:cone(cf, 0.2 + 0.24 * Ease.rand(i * 1.9), long, if i % 3 == 0 then color:Lerp(WHITE, 0.55) else color, 0.85 * x)
	end
	local dots = 12
	for i = 1, dots do
		local a = i / dots * 2 * pi - t * 0.3
		d:box(mid * ANG(0, a, 0) * CF(0, 0, -r * 1.08) * ANG(0, pi / 4, 0), V3(0.5, 0.2, 0.5), if self.bright then GOLD elseif self.book then self.win.tone.light else HOT, x)
	end
end

-- pages torn loose and flung outward, then circling whoever climbs out
local function storm(self: Show, d: Draw, x: number, rise: number)
	local n = if d.low then 10 else 26
	for i = 1, n do
		local s = i * 2.1
		local a = i / n * 2 * pi + self.clock * (2.6 - 1.4 * rise) + Ease.rand(s)
		local r = lerp(3.2, 7 + 7 * Ease.rand(s + 1), Ease.outCubic(x))
		local y = Set.BookTop + ((Ease.rand(s + 2) + x * (0.7 + Ease.rand(s + 3))) % 1.25) * 11
		local alpha = 1 - at(x, 0.8, 1)
		local p = V3(sin(a) * r, y, cos(a) * r)
		alpha *= at((p - self.shot.pos).Magnitude, 6, 12)
		if alpha > 0.02 then
			pageAt(d, CF(p) * ANG(self.clock * 2 + i, a, i * 0.7), 0.62, 0, alpha, if i % 3 == 0 then self:color() else INK)
		end
	end
end

-- ink comes down on the page and splashes up as a crown
local function crown(d: Draw, c: number, color: Color3)
	if c <= 0 or c >= 0.7 then
		return
	end
	local h = bump(c / 0.7)
	local n = if d.low then 8 else 16
	for i = 1, n do
		local a = i / n * 2 * pi
		local r = 2.6 + 5.4 * c / 0.7
		local tall = (3 + 3.4 * Ease.rand(i * 3.1)) * h
		d:ball(CF(sin(a) * r, Set.BookTop + tall * 0.4, cos(a) * r) * ANG(cos(a) * 0.5, 0, -sin(a) * 0.5), V3(0.9, tall, 0.9), color, 1, "smooth")
		d:ball(V3(sin(a) * r * 1.2, Set.BookTop + tall * 1.05, cos(a) * r * 1.2), 0.7 * h, color, 1, "smooth")
	end
end

local function burst(self: Show, d: Draw, t: number, place: CFrame, color: Color3)
	if t > 1.6 then
		return
	end
	local big = 0.8 + self.win.order * 0.12
	local mid = (place * CF(0, 5, 0)).Position
	d:sparks(mid, t, { n = 44, seed = 3, color = Theme.hex("CFE9FF"), color2 = WHITE, speed = 34 * big, gravity = 46, size = 0.85, life = 1.2, kind = "box", mat = "smooth", alpha = 0.85 })
	d:sparks(mid, t, { n = 22, seed = 5, color = GOLD, color2 = PALE, speed = 28 * big, gravity = 52, size = 0.8, life = 1.3, kind = "box", mat = "metal" })
	d:sparks(mid, t, { n = 40, seed = 7, color = color, color2 = WHITE, speed = 46 * big, gravity = 16, drag = 2, size = 0.7, long = 4, life = 0.9 })
	d:sparks(mid, t, { n = 30, seed = 9, color = DEEP, color2 = INK, speed = 24, gravity = 60, size = 1.3, life = 1.1, mat = "smooth" })
	-- both covers spin away
	for _, s in { -1, 1 } do
		local cf = CF(mid + V3(s * (3 + 38 * t), 6 * t - 26 * t * t, 4 * t)) * ANG(t * 7, s * t * 9, s * t * 5)
		d:box(cf, V3(0.6, 9.8, 7.8), Theme.hex("5B2350"), 1, "cloth")
		d:box(cf * CF(s * 0.4, 0, 0), V3(0.2, 8.6, 6.6), GOLD, 1, "metal")
	end
	local x = at(t, 0, 0.5)
	d:ring(CF(mid), 30 * Ease.outCubic(x) * big, 1.6 * (1 - x) + 0.1, color:Lerp(WHITE, 0.4), 1 - x)
	d:ring(CF(mid) * ANG(0.5, 0, 0.3), 24 * Ease.outCubic(x) * big, 0.9 * (1 - x) + 0.06, WHITE, 1 - x)
	d:ball(mid, 15 * big * Ease.outCubic(at(t, 0, 0.18)), color:Lerp(WHITE, 0.7), (1 - at(t, 0.04, 0.3)) * (if self.calm then 0.35 else 0.9))
	d:light(mid, color, 60, 5 * (1 - at(t, 0, 0.7)))
	crown(d, t - 0.22, DEEP)
end

-- pages, sparks and ink jump up where a grimoire is about to rise
local function wake(self: Show, d: Draw, t: number, color: Color3)
	if t > 1.6 then
		return
	end
	local tone = self.win.tone
	local big = 0.85 + self.win.order * 0.12
	local mid = V3(0, Set.BookTop + 0.6, 0)
	d:sparks(mid, t, { n = 36, seed = 3, color = tone.main, color2 = tone.light, speed = 30 * big, spread = 0.75, gravity = 34, size = 0.5, long = 3, life = 1.1 })
	d:sparks(mid, t, { n = 20, seed = 5, color = PAGE, color2 = WHITE, speed = 24 * big, spread = 0.9, gravity = 20, size = 1.1, life = 1.5, kind = "box", mat = "smooth" })
	for k = 0, 1 do
		local x = at(t, k * 0.12, 0.55 + k * 0.12)
		d:ring(CF(0, Set.BookTop + 0.35, 0), 3 + 22 * Ease.outCubic(x) * big, 1.3 * (1 - x) + 0.05, if k == 0 then color:Lerp(WHITE, 0.4) else tone.glow, 1 - x)
	end
	d:post(CF(0, Set.BookTop + 18, 0), 7 * (1 - at(t, 0.1, 0.9)), 36, tone.glow, 0.32 * (1 - at(t, 0.1, 0.9)) * (if self.calm then 0.5 else 1))
	d:light(mid + V3(0, 4, -4), tone.glow, 50, 4 * (1 - at(t, 0, 0.9)))
	crown(d, t - 0.02, tone.deep:Lerp(INK, 0.3))
end

-- the pool of ink on the page
local function blot(d: Draw, x: number, clock: number, color: Color3, glow: number, wide: number, wet: Color3)
	if x <= 0 then
		return
	end
	local r = wide * Ease.back(x)
	local y = Set.BookTop + 0.08
	d:post(CF(0, y, 0), r * 2, 0.12, wet, 1, "smooth")
	for i = 1, if d.low then 6 else 11 do
		local a = i * 2.4
		local far = r * (0.86 + 0.3 * Ease.rand(i * 2.2)) + 0.12 * sin(clock * 2 + i)
		local w = r * (0.22 + 0.4 * Ease.rand(i * 4.1))
		d:post(CF(sin(a) * far, y - 0.01, cos(a) * far), w, 0.12, wet, 1, "smooth")
	end
	d:ring(CF(0, y + 0.12, 0), r * (0.3 + 0.65 * ((clock * 0.8) % 1)), 0.16, color, glow * (1 - (clock * 0.8) % 1))
	d:ring(CF(0, y + 0.14, 0) * ANG(0, clock * 1.5, 0), r * 0.96, 0.2, color, glow, 250)
end

-- a shut book. lit = 0 grey, 1 in its own colours
local function tome(d: Draw, cf: CFrame, size: number, tone: Tone, lit: number, gem: Color3)
	local grey, dark = Theme.hex("8D8795"), Theme.hex("5A5466")
	local cover, spine = grey:Lerp(tone.main, lit), dark:Lerp(tone.deep, lit)
	for _, side in { -1, 1 } do
		d:box(cf * CF(0, 0, side * 0.44 * size), V3(2.7, 3.6, 0.18) * size, cover, 1, "smooth")
	end
	d:box(cf * CF(1.3 * size, 0, 0), V3(0.24, 3.6, 1.06) * size, spine, 1, "smooth")
	d:box(cf * CF(-0.08 * size, 0, 0), V3(2.4, 3.3, 0.7) * size, PAGE:Lerp(dark, 0.4 * (1 - lit)), 1, "smooth")
	d:box(cf * CF(0, 0, -0.55 * size) * ANG(0, 0, pi / 4), V3(1.15, 1.15, 0.08) * size, spine, 1, "smooth")
	d:box(cf * CF(0, 0, -0.6 * size) * ANG(0, 0, pi / 4), V3(0.74, 0.74, 0.08) * size, dark:Lerp(gem, lit), 1, if lit > 0.5 then "neon" else "smooth")
	if not d.low then
		for _, y in { -1.45, 1.45 } do
			d:box(cf * CF(0, y * size, -0.55 * size), V3(2.3, 0.14, 0.06) * size, dark:Lerp(tone.light, lit), 1, "smooth")
		end
	end
end

-- ten at once: a row of grey books, each lights up in turn, then the best one dives into the ink
local function tomes(self: Show, d: Draw)
	local all = self.others
	if not all or self.phase == "list" then
		return
	end
	local phase, t, clock, len = self.phase, self.t, self.clock, self.len
	local n = #all
	local last = Show.Taps * len.pace
	for i, win in all do
		local mid = i - (n + 1) / 2
		local place = V3(-mid * 45 / n, 12.4 - mid * mid * 0.17 + sin(clock * 1.7 + i) * 0.22, -3 + math.abs(mid) * 0.3)
		local color = RARITY[win.rarity].color
		local size, lit, since = 1.5, 0, -1
		local turn = sin(clock * 0.9 + i) * 0.12 + mid * 0.05
		if phase == "enter" then
			local x = Ease.back(at(t, (i - 1) / n * len.enter * 0.5, len.enter))
			place -= V3(0, 16 * (1 - x), 0)
		elseif phase == "fill" then
			since = t - self:tomeTime(i)
			lit = at(since, 0, 0.08)
			if since > 0 then
				size *= 1 + 0.45 * math.exp(-since * 9)
				turn += 2 * pi * (1 - Ease.outCubic(at(since, 0, 0.4)))
			end
		else
			lit = 1
		end
		-- the best one goes, the others make room behind it
		local go = if phase == "fill" then at(t, last + 0.02, last + len.settle) elseif phase == "enter" then 0 else 1
		if win == self.win then
			if go >= 1 then
				continue
			end
			local x = Ease.inCubic(go)
			place = place:Lerp(V3(0, Set.BookTop - 3, 0), x) + V3(0, 7 * bump(go), 0)
			turn += x * 7
		else
			local x = Ease.smooth(go)
			place = place:Lerp(V3(place.X * 0.95, 15 + 1.1 * (i % 3), 13 + (i % 2) * 2), x)
			size *= lerp(1, 0.8, x)
		end
		local cf = CF(place) * ANG(0, turn, 0)
		tome(d, cf, size, win.tone, lit, color)
		if since > 0 and since < 0.6 then
			local x = since / 0.6
			d:ring(CF(place) * ANG(pi / 2, 0, 0), 1.5 + (2.4 + win.order * 0.7) * Ease.outCubic(x), 0.6 * (1 - x) + 0.05, color, 1 - x)
			d:sparks(place, since, { n = 5 + win.order * 5, seed = i, color = color, color2 = WHITE, speed = 9 + win.order * 3, gravity = 14, drag = 2, size = 0.34, long = 3, life = 0.55 })
		end
		if lit > 0 and win.order >= 3 then
			-- rare ones keep a light behind them
			d:disc(CF(place + V3(0, 0, 1)) * ANG(pi / 2, 0, 0), 2.9 * size, color, 0.28 * lit)
			d:ring(CF(place + V3(0, 0, 0.9)) * ANG(pi / 2, 0, 0), 2.9 * size, 0.12, color, 0.9 * lit)
		end
	end
end

function Show.draw(self: Show, d: Draw)
	local hand, phase, t, len, clock = self.hand, self.phase, self.t, self.len, self.clock
	local color = self:color()

	-- the split pulls the rings above and below the middle apart
	local gap = 0
	if phase == "split" then
		gap = 11 * Ease.back(at(t, 0.05, len.split * 0.4))
	elseif phase == "pull" then
		gap = 11 * (1 - Ease.smooth(at(t, 0, 0.4)))
	end
	for i, ring in self.rings do
		local y = ring.y + (if ring.y > -10 then gap else -gap)
		hand:ring(i, CF(0, y, 0) * ANG(0, rad(ring.yaw + self.spin * (if i % 2 == 0 then 1 else -0.8)), 0), ring.paint)
	end
	-- the torn edges, and a line of light between them
	hand:piece("tearup", if gap > 0.2 then CF(0, -9 + gap, 0) * ANG(0, rad(self.spin), 0) else nil)
	hand:piece("teardown", if gap > 0.2 then CF(0, -9 - gap, 0) * ANG(0, rad(-self.spin * 0.8), 0) else nil)
	if gap > 0.2 then
		local thin = 0.5 + 2.4 * math.exp(-t * 6)
		d:wall(CF(0, -9 - thin / 2, 0), Set.Radius + 8, thin, LIGHT, 0.9, 360, 1)
	end

	-- desk
	local drop = 0
	if phase == "split" then
		drop = 95 * Ease.inCubic(at(t, len.split * 0.12, len.split * 0.55))
	end
	local onDesk = self.book or phase == "enter" or phase == "fill" or phase == "hush" or (phase == "split" and drop < 94)
	local desk = CF(0, -drop, 0) * ANG(drop * 0.004, 0, drop * 0.003)
	hand:piece("desk", if onDesk then desk else nil)
	hand:piece("book", if onDesk then desk else nil)
	if onDesk then
		candles(self, d, desk)
		d:motes(CF(0, 1, 0), clock, { n = 30, radius = 26, height = 24, color = PALE, size = 0.22, period = 6, spin = 0.08, alpha = 0.25 + 0.6 * #self.pours / Show.Taps })
	end

	-- vessel
	local root: CFrame? = nil
	local bones: { [string]: CFrame } = {}
	local glow = 0
	local inkColor: Color3 = DEEP
	local stopper, cover = 5.2, 0
	local strap: CFrame? = CF()
	if self.book then
		root = nil
	elseif phase == "enter" then
		local x = at(t, 0.3 * len.enter, 0.75 * len.enter)
		stopper = 5.2 * Ease.back(x)
		root = CF(0, Set.BookTop, 0)
	elseif phase == "fill" then
		local s = sinceLast(self)
		local squash = 0.5 * math.exp(-s * 9) * sin(s * 30)
		root = CF(0, Set.BookTop + math.abs(squash) * 0.5, 0) * ANG(squash * 0.05, 0, squash * 0.07)
	elseif phase == "hush" then
		local shut = len.hush * 0.3
		stopper = 5.2 * (1 - Ease.inCubic(at(t, shut * 0.55, shut)))
		local shake = Ease.inQuad(at(t, shut, len.hush))
		root = CF(sin(clock * 61) * 0.12 * shake, Set.BookTop + shake * 1.2, 0) * ANG(0, 0, sin(clock * 53) * 0.02 * shake)
		glow = shake * 0.8
		inkColor = LIGHT
	elseif phase == "split" then
		stopper = 0
		cover = 96 * Ease.back(at(t, 0.02, len.split * 0.3))
		-- up, down, up: the two sides fight over it
		local a = at(t, len.split * 0.45, len.split)
		local tug = 0
		for k = 1, 3 do
			local kt = 0.46 + k * 0.13
			local s = t / len.split - kt
			if s > 0 then
				tug = (if (k % 2 == 1) == self.bright then -1 else 1) * (1.2 + k * 0.7) * math.exp(-s * 5) * (1 - math.exp(-s * 60))
			end
		end
		root = CF(0, lerp(Set.BookTop + 1.2, 5.2, Ease.outCubic(at(t, 0, 0.6))) + tug, 0) * ANG(0, 0, sin(clock * 9) * 0.05 * a)
		glow = 0.8
		inkColor = LIGHT
	elseif phase == "pull" then
		stopper, cover = 0, 96 + sin(clock * 13) * 7
		local s = Ease.outCubic(at(t, 0, 0.4))
		root = CF(sin(clock * 2.3) * 0.8, 5.2, cos(clock * 1.9) * 0.6) * ANG(sin(clock * 3) * 0.14, clock * 1.6 * s, sin(clock * 2.1) * 0.16)
		local n = glowOrder(self)
		glow = 0.85
		inkColor = if n > 0 then self:color(n) else LIGHT
	elseif phase == "land" then
		stopper = 0
		cover = lerp(96, 24, Ease.smooth(at(t, len.land * 0.3, len.land)))
		root = CF(0, lerp(5.2, 7.6, Ease.smooth(at(t, 0, len.land))), 0)
		glow = 0.9
		inkColor = color
	elseif phase == "crack" then
		stopper, cover = 0, 24
		local shake = 0
		for k = 1, 3 do
			local s = t - self:crackTime(k)
			if s > 0 then
				shake = math.max(shake, math.exp(-s * 7) * (0.4 + k * 0.3))
			end
		end
		shake += 0.7 * Ease.inQuad(at(t, self:crackTime(3), len.crack))
		root = CF(sin(clock * 71) * 0.3 * shake, 7.6, sin(clock * 63) * 0.2 * shake) * ANG(sin(clock * 57) * 0.05 * shake, 0, sin(clock * 67) * 0.06 * shake)
		glow = 1
		inkColor = color:Lerp(WHITE, 0.5 * Ease.inQuad(at(t, self:crackTime(3), len.crack)))
	end
	if phase ~= "enter" and phase ~= "fill" and phase ~= "hush" then
		strap = nil
	end
	if root then
		bones.Stopper = CF(0, stopper, 0) * ANG(0, clock * (if stopper > 0.1 then 0.9 else 0), if stopper > 0.1 then sin(clock * 1.4) * 0.12 else 0)
		bones.CoverL = ANG(0, rad(cover), 0)
		bones.CoverR = ANG(0, rad(-cover), 0)
		bones.Strap = strap or CF(0, -900, 0)
		bones.Tag = ANG(sin(clock * 1.9) * 0.16, 0, sin(clock * 1.5) * 0.12)
		if phase == "split" and t < 0.7 then
			-- the seal snaps in two
			for _, s in { -1, 1 } do
				local p = root * CF(s * (0.8 + 17 * t), 5.3 + 7 * t - 22 * t * t, -4.4 - 9 * t) * ANG(t * 9, t * 5, s * t * 14)
				d:box(p * CF(s * 1.8, 0, 0), V3(3.4, 1.05, 0.3), Theme.hex("2B1526"), 1, "cloth")
				d:post(p * ANG(pi / 2, 0, 0), 2.4, 0.5, Theme.Color.danger:Lerp(Theme.hex("C8324B"), 0.8), 1, "smooth")
			end
			d:sparks((root * CF(0, 5.3, -4.4)).Position, t, { n = 26, color = PALE, color2 = WHITE, speed = 30, gravity = 20, drag = 2, size = 0.4, long = 3, life = 0.6 })
		end
		ink(self, d, root, glow, inkColor)
		if phase == "crack" then
			for k = 1, 3 do
				local s = t - self:crackTime(k)
				if s > 0 then
					crackLines(d, root, k * 5.3, Ease.outCubic(at(s, 0, 0.16)), color)
				end
			end
		end
	end
	hand:vessel(root, bones)

	tomes(self, d)
	if phase == "enter" or phase == "fill" then
		-- pages fly into the neck of the vessel, or melt into the desk's own page for a grimoire
		local neck = if self.book then V3(0, Set.BookTop + 0.3, 0) else (root :: CFrame) * V3(0, 12.4, 0)
		local tone = self.win.tone
		if not self.others then
			waitingPages(self, d, neck)
		end
		if self.book then
			local x = self:level()
			blot(d, math.min(1, x * 1.6), clock, tone.glow, 0.4 + 0.6 * x, lerp(1.6, math.clamp(self.win.wide * 1.05, 3.4, 7), x), tone.deep:Lerp(INK, 0.35))
			d:light(V3(0, Set.BookTop + 5, -5), tone.glow, 30, 1.6 * x)
		end
		-- a splash of ink at the neck for every pour
		local n = #self.pours
		if n > 0 then
			local s = clock - self.pours[n] - 0.3
			d:sparks(neck, s, { n = 14, seed = n, color = if self.book then tone.light else PALE, color2 = if self.book then tone.main else Theme.hex("8E75FF"), speed = 13, spread = 0.4, gravity = 34, size = 0.42, life = 0.5 })
			local x = at(clock, self.pours[n], self.pours[n] + 0.45)
			if x < 1 then
				d:ring(CF(0, Set.BookTop + 0.4, 0), 6 + 24 * Ease.outCubic(x), 1.1 * (1 - x) + 0.05, if self.book then tone.light else PALE, 0.8 * (1 - x))
			end
		end
	elseif phase == "hush" then
		-- everything is drawn inward
		local x = at(t, 0, len.hush)
		local c = (root :: CFrame) * V3(0, 5.2, 0)
		local n = if d.low then 10 else 26
		for i = 1, n do
			local s = (clock * 1.3 + Ease.rand(i * 2.7)) % 1
			local a, b = Ease.rand(i * 3.9) * 2 * pi, (Ease.rand(i * 6.1) - 0.3) * 2
			local dir = V3(sin(a) * cos(b), sin(b), cos(a) * cos(b))
			local far = 26 * (1 - s) ^ 2 + 4
			d:beam(c + dir * far, c + dir * (far + 4 * (1 - s) + 0.4), 0.1 + 0.1 * s, PALE, bump(s) * 0.9 * x)
		end
	end

	-- the split
	if phase == "split" then
		local x = Ease.outCubic(at(t, 0.05, len.split * 0.4))
		ends(self, d, x, x)
		shafts(d, clock, LIGHT, 0.05 * x, if d.low then 4 else 8, 4)
		d:post(CF(0, 74, 0), 12 * x, 112, PALE, 0.07 * x)
		d:post(CF(0, 74, 0), 5 * x, 112, LIGHT, 0.12 * x)
		d:post(CF(0, -58, 0), 14 * x, 110, EMBER, 0.1 * x)
		d:post(CF(0, -58, 0), 6 * x, 110, FIRE, 0.14 * x)
		local wave = at(t, 0, 0.7)
		if wave < 1 then
			d:ring(CF(0, 10, 0), 8 + 62 * Ease.outCubic(wave), 3 * (1 - wave) + 0.2, WHITE, 1 - wave)
		end
		d:motes(CF(0, -52, 0), clock, { n = 44, radius = 28, height = 60, color = FIRE, size = 0.6, period = 2.2, spin = 0.3, alpha = x })
		local n = if d.low then 8 else 20
		for i = 1, n do
			local f = (clock * (0.16 + 0.1 * Ease.rand(i)) + Ease.rand(i * 3)) % 1
			local a = i * 2.4 + clock * 0.3
			local r = 10 + 26 * Ease.rand(i * 5.3)
			pageAt(d, CF(sin(a) * r, 70 - f * 58, cos(a) * r) * ANG(clock + i, i, clock * 0.7), 1.3, 0, bump(f) * x)
			-- burning pages rise from below
			local g = (clock * (0.3 + 0.15 * Ease.rand(i * 2)) + Ease.rand(i * 7)) % 1
			local p = CF(sin(-a) * r, -62 + g * 66, cos(-a) * r) * ANG(clock * 2 + i, i, clock)
			d:box(p, V3(2, 2.7, 0.07) * 1.2, Theme.hex("3A1412"), bump(g) * x, "smooth")
			d:ball(p.Position + V3(0, 1, 0), V3(1.3, 2.6, 1.3), if i % 2 == 0 then FIRE else HOT, bump(g) * x)
		end
		-- ribbons of light from above, chains from below
		local hold = Ease.outCubic(at(t, len.split * 0.32, len.split * 0.55))
		if hold > 0 then
			local r0 = root :: CFrame
			for i = 1, 4 do
				local a = i / 4 * 2 * pi + 0.6
				local top = V3(sin(a) * 20, 60, cos(a) * 20)
				local tie = r0 * V3(sin(a) * 2.6, 10.2, cos(a) * 2.6)
				local points = {}
				for k = 0, 9 do
					local f = k / 9
					if f <= hold then
						local wind = sin(clock * 5 + f * 9 + i) * 2.2 * (1 - f)
						table.insert(points, top:Lerp(tie, f) + V3(cos(a) * wind, 0, -sin(a) * wind))
					end
				end
				d:path(points, 0.2, 0.8, if i % 2 == 0 then PALE else LIGHT, 0.4, 0.95)
				local foot = V3(sin(a + 0.8) * 22, -58, cos(a + 0.8) * 22)
				local base = r0 * V3(sin(a + 0.8) * 3, 1, cos(a + 0.8) * 3)
				chain(d, foot, foot:Lerp(base, hold), 2 * sin(clock * 7 + i), Theme.hex("6B2A1C"), 1.5)
			end
		end
	end

	-- the pull
	if phase == "pull" or phase == "land" then
		local rush = if phase == "pull" then Ease.smooth(at(t, 0, len.lead)) else 1 - at(t, 0, len.land * 0.5)
		if rush > 0 then
			speedLines(self, d, rush)
		end
		ends(self, d, if self.bright then 1 else 0, if self.bright then 0 else 1)
		if phase == "pull" then
			local side = if self.bright then 1 else -1
			for g = 1, self:gates() do
				local s = gateTime(self, g) - t
				if s > -0.4 and s < 1.1 then
					gate(self, d, 10 + side * s * 120, g, at(s, 1.1, 0.7) * (1 - at(s, -0.12, -0.4)))
				end
				if s <= 0 and s > -0.5 then
					local x = -s / 0.5
					d:sparks((root :: CFrame) * V3(0, 5, 0), -s, { n = 18 + g * 5, seed = g, color = self:color(g), color2 = WHITE, speed = 30 + g * 4, gravity = 0, drag = 2.4, size = 0.5, long = 5, life = 0.5 })
					d:ring(CF((root :: CFrame) * V3(0, 5, 0)), 5 + 24 * Ease.outCubic(x), 1.4 * (1 - x) + 0.05, self:color(g):Lerp(WHITE, 0.4), 1 - x)
				end
			end
			-- its tail
			local r0 = root :: CFrame
			for i = 1, 5 do
				local a = i * 1.26 + clock * 3
				local points = {}
				for k = 0, 7 do
					local f = k / 7
					local q = a - f * 2.4
					points[8 - k] = r0.Position + V3(sin(q) * (2.4 + f * 4), 5 - side * f * 26, cos(q) * (2.4 + f * 4))
				end
				d:path(points, 0.05, 0.55, if i % 2 == 0 then PALE else inkColor, 0, 0.7)
			end
		end
	end

	-- the wing
	local arrived = 0
	if phase == "land" then
		arrived = Ease.outCubic(at(t, 0, len.land * 0.62))
	elseif not self.book and (phase == "crack" or phase == "climb" or phase == "card") then
		arrived = 1
	end
	local from = (if self.bright then 120 else -120) * (1 - arrived)
	local wing = if arrived > 0 then CF(0, from, 0) else nil
	hand:piece("bright", if self.bright then wing else nil)
	hand:piece("burning", if self.bright then nil else wing)
	hand:piece("altar", if arrived > 0 then CF(0, -70 * (1 - Ease.back(arrived)) , 0) else nil, wingName(self))
	if arrived > 0 then
		clouds(self, d, arrived)
		if phase ~= "land" then
			ends(self, d, if self.bright then 1 else 0, if self.bright then 0 else 1)
		end
	end

	-- the climb
	if phase == "climb" or phase == "card" or phase == "list" then
		local s = climbed(self)
		local rise = len.climb * 0.62
		local up = Ease.outCubic(at(s, len.climb * 0.16, rise))
		local hidden = self.win.tall * 1.12 + 0.6 + foot(self) - Set.BookTop
		local body = CF(0, Set.BookTop + 0.02 - hidden * (1 - up), 0) * ANG(0, (1 - up) * 1.4, 0)
		if self.book then
			-- a grimoire has no feet: it spins up out of the ink and keeps floating
			body = CF(0, Set.BookTop + self.win.lift + sin(clock * 1.7) * 0.22 * up - hidden * (1 - up), 0) * ANG(0, (1 - up) ^ 2 * 9 + sin(clock * 0.8) * 0.1 * up, 0)
		end
		local colour = Ease.smooth(at(s, rise, rise + 0.55))
		local wide = math.clamp(self.win.wide * 1.05, 3.4, 7)
		if self.book then
			blot(d, 1, clock, self.win.tone.glow, 1, wide, self.win.tone.deep:Lerp(INK, 0.35))
			wake(self, d, s, color)
		else
			blot(d, at(s, 0.2, 0.55), clock, color, 0.25 + 0.75 * up, wide, DEEP)
			burst(self, d, s, CF(0, 7.6, 0), color)
		end
		if s < len.climb + 1.2 then
			storm(self, d, at(s, 0.06, len.climb + 1.2), up)
		end
		halo(self, d, at(s, rise, rise + 0.5), color)
		if colour > 0 and colour < 1 then
			local y = foot(self) + self.win.tall * 1.15 * colour
			d:ring(CF(0, y, 0), wide * 0.95, 0.5, color, 1)
			d:ring(CF(0, y + 0.2, 0), wide * 1.1, 0.14, WHITE, 1)
		end
		if s > rise and s < rise + 1 then
			d:sparks(CF(0, foot(self) + self.win.tall * 0.5, 0), s - rise, { n = 20 + self.win.order * 9, seed = 21, color = color, color2 = WHITE, speed = 20 + self.win.order * 3, gravity = 9, drag = 1.6, size = 0.42, long = 3, life = 0.9 })
			local x = at(s, rise, rise + 0.45)
			d:ring(CF(0, Set.BookTop + 0.3, 0), 3 + 18 * Ease.outCubic(x), 1.4 * (1 - x) + 0.05, color:Lerp(WHITE, 0.3), 1 - x)
		end
		-- its own magic, for as long as it stands there
		if s > rise and phase ~= "list" then
			local tone = self.win.tone
			Arrive.draw(self.win.element, d, {
				s = s - rise, clock = clock, y = Set.BookTop + 0.1, r = wide, top = foot(self) - Set.BookTop + self.win.tall,
				main = tone.main, light = tone.light, deep = tone.deep, glow = tone.glow, calm = self.calm,
			})
		end
		-- a slow rain of lights for the rare ones
		if s > rise and self.win.order >= 4 then
			d:motes(CF(0, Set.BookTop, 0), clock, { n = 10 + self.win.order * 5, radius = wide * 1.5, height = self.win.tall * 1.7, color = color, size = 0.24, period = 3, spin = 0.5, alpha = at(s, rise, rise + 0.8), seed = 4 })
		end
		d:light(V3(-9, Set.BookTop + self.win.tall + 5, -13), WHITE:Lerp(color, 0.25), 34, (if self.bright then 1.6 else 2.3) * at(s, 0.3, rise))
		hand:creature(body, colour, colour)
	else
		hand:creature(nil, 0, 0)
	end
end

return Show
