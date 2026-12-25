--!strict
-- The summon show, moment by moment. It only plays what the server already decided and saved.
-- update(dt) moves the clock and gives out cues, draw(d) says what is on stage right now. No instances here,
-- so the game and the preview tool (tools/library) run exactly the same show.
--
-- enter  the library at night, pages gather round the vessel
-- fill   eight taps: pages fall in, ink climbs, a candle flares, the shelves spin faster, a new camera each time
-- hush   the stopper drops, everything holds its breath
-- split  the library opens: a bright wing above, a burning archive below, both pull at the vessel
-- pull   one side wins. The vessel races past one gate for every step: F to SS for a forged beast, or the rarities
-- land   it stops over an open book in that wing
-- crack  three cracks, then it bursts
-- climb  somebody climbs out of the page as a drawing and gets their colour back
-- card   name, rarity, powers, one by one
--
-- What was forged takes another way to the split (Forge.luau plays it): the emblems melt in a real forge on the desk, the
-- player heats the ink and strikes it with a giant hammer (enter, melt, heat, strike), and instead of the vessel a core of
-- hardened ink is torn away.
--
-- A grimoire has a shorter way: the candles light by themselves in the colour of its magic, pages melt into a pool
-- of ink on the desk (enter, fill), and the book rises out of it, grey at first (climb, card). No vessel, no wings.
-- Ten at once: ten shut books light up in a row, the best one comes forward, then a list of all of them.
--
-- A devil goes through all of it up to land, as if it were an SS. Then (Devil.luau draws it):
-- dread  the lights go out, the shelves open their eyes, a heart beats
-- tear   the vessel is crushed, two hands rip the air open
-- climb  it jumps out as a black shape, the ground breaks, and the library burns in its colour
-- gift   its grimoire comes down on chains, they snap, it opens

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Arrive = require(script.Parent.Arrive)
local Bits = require(script.Parent.Bits)
local Devil = require(script.Parent.Devil)
local Forge = require(script.Parent.Forge)
local Ranks = require(script.Parent.Ranks)
local Set = require(script.Parent.Set)
local Stones = require(script.Parent.Stones)

local Ease = Kit.Ease
type Draw = Kit.Draw

export type Win = {
	kind: string, -- beast ally book
	id: string,
	order: number, -- how big the show gets, 1 to 6
	steps: { Ranks.Step }, -- the gates on its way, F to SS or common to mythic
	step: number, -- the last gate it reaches
	color: Color3,
	paint: string, -- the coat of the shelves that belongs to it
	sting: string, -- the sound of its arrival
	letter: string?, -- its rank, if it has one
	devil: boolean,
	look: Ranks.Look?, -- the light and the sign of a devil
	element: string,
	isNew: boolean,
	star: number,
	tall: number, -- height and width of the model, for the camera
	wide: number,
	lift: number, -- how high its middle floats, 0 for everything with feet
	pale: number, -- how light its colours are, 0 to 1
	tone: Tone, -- the colours of its magic
}
export type Tone = { main: Color3, light: Color3, deep: Color3, glow: Color3 }
export type Mood = {
	ambient: Color3,
	sun: Color3,
	sunPower: number,
	back: Color3, -- what lies behind everything
	far: number, -- how far one can see before the haze has swallowed everything
	bloom: number,
	contrast: number,
	saturation: number,
	tint: Color3,
}
-- What a stage must be able to do. Stage.luau does it in the game, tools/library/play.luau for pictures.
export type Hand = {
	low: boolean,
	ring: (self: any, i: number, cf: CFrame, paint: string) -> (),
	piece: (self: any, name: string, cf: CFrame?, paint: string?) -> (), -- tearup teardown desk book altar bright burning forge hammer core; no cf = hidden
	vessel: (self: any, root: CFrame?, bones: { [string]: CFrame }) -> (),
	creature: (self: any, root: CFrame?, colour: number, power: number, shade: Color3?) -> (), -- shade = a dark shape instead of a drawing
	gift: (self: any, root: CFrame?, colour: number, power: number) -> (), -- the grimoire that came with a devil
	cue: (self: any, kind: string, a: any?, b: any?, c: any?) -> (), -- sound name pitch volume, loop name seconds, shake power, flash color alpha, split power, clip name, giftclip name, worked points
}

local Show = {}
Show.__index = Show

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local at, lerp, bump = Ease.at, Ease.lerp, Ease.bump
local flame, chain, pageAt, shine, ray = Bits.flame, Bits.chain, Bits.page, Bits.glow, Bits.ray
local Blaze = Kit.Blaze
type Fire = typeof(Kit.Blaze.fireTone)

local LONG = { enter = 1.6, hush = 1.1, split = 2.1, lead = 0.6, gate = 0.36, land = 1.0, crack = 1.25, climb = 2.5 }
local DEVIL: { [string]: number } = { land = 1.5, dread = 3.7, tear = 2.0, climb = 3.5, gift = 2.7 }
local QUICK = { enter = 0.4, hush = 0.34, split = 0.8, lead = 0.28, gate = 0.2, land = 0.45, crack = 0.5, climb = 1.35 }
-- grimoires: pace = seconds between two candles, settle = a breath before the book rises
local BOOK = { enter = 1.5, pace = 0.17, settle = 0.5, climb = 2.3 }
local BOOKQUICK = { enter = 0.3, pace = 0.055, settle = 0.12, climb = 1.3 }
local BOOKTEN = { enter = 0.3, pace = 0.15, settle = 0.42, climb = 1.5 }

Show.Taps = 8
Show.Stamp = 0.42 -- when the letter of its rank slams down on the card
Show.Pages = 20
Show.Rings = 13 -- how many rings of shelves exist, 9 on weak phones
Show.RingsLow = 9

-- how long after the one before each gate of the ranks comes, in gates. The way from A to SS is meant to feel far
local PACE = { 0, 0.7, 0.7, 0.75, 0.95, 1.3, 1.8, 2.4 }
local WHITE, INK = Theme.Color.white, Theme.Color.ink
local LOUDEST = 1.6 -- the burst of the forge, after a moment without any sound
local PAGE, OLD, GOLD, PALE = Theme.Color.parchment, Theme.Color.oldPage, Theme.Color.gold, Theme.Color.goldPale
local EMBER, FIRE, HOT = Theme.hex("FF5A1E"), Theme.hex("FF8A2B"), Theme.hex("FFC24D")
local DEEP = Theme.hex("241748") -- fresh ink
local INKGLOW = Theme.hex("5A3AE0") -- ink that is waking up
local LIGHT = Theme.hex("FFF3CF") -- the light of the bright wing
local GLASS, CRUST = Theme.hex("CFE9FF"), Theme.hex("1C1722")

local MOODS: { [string]: Mood } = {
	night = { ambient = Theme.hex("4C526E"), sun = Theme.hex("FFC58E"), sunPower = 0.95, back = Theme.hex("131A2B"), far = 330, bloom = 0.5, contrast = 0.08, saturation = 0, tint = WHITE },
	lit = { ambient = Theme.hex("7E706E"), sun = Theme.hex("FFCF96"), sunPower = 1.65, back = Theme.hex("2B1E17"), far = 420, bloom = 0.6, contrast = 0.1, saturation = 0.05, tint = WHITE },
	hush = { ambient = Theme.hex("2C3249"), sun = Theme.hex("8F9AC8"), sunPower = 0.45, back = Theme.hex("080B15"), far = 230, bloom = 0.5, contrast = 0.12, saturation = -0.12, tint = WHITE },
	hold = { ambient = Theme.hex("171824"), sun = Theme.hex("6A70A0"), sunPower = 0.22, back = Theme.hex("05060B"), far = 170, bloom = 0.9, contrast = 0.18, saturation = -0.15, tint = WHITE },
	split = { ambient = Theme.hex("A48C80"), sun = Theme.hex("FFE9C4"), sunPower = 1.7, back = Theme.hex("2A1A18"), far = 520, bloom = 0.75, contrast = 0.1, saturation = 0.1, tint = WHITE },
	bright = { ambient = Theme.hex("858CAA"), sun = Theme.hex("FFE2AC"), sunPower = 2, back = Theme.hex("F3E2C0"), far = 230, bloom = 0.4, contrast = 0.12, saturation = 0.1, tint = Theme.hex("FFFAF0") },
	burning = { ambient = Theme.hex("7E463E"), sun = Theme.hex("FFA468"), sunPower = 1.5, back = Theme.hex("7A2408"), far = 225, bloom = 0.8, contrast = 0.13, saturation = 0.1, tint = Theme.hex("FFF1E8") },
	-- a devil: every light is out, then the library burns in its colour
	void = { ambient = Theme.hex("1B1230"), sun = Theme.hex("7A2A44"), sunPower = 0.4, back = Theme.hex("030105"), far = 260, bloom = 0.9, contrast = 0.18, saturation = -0.05, tint = WHITE },
	hell = { ambient = Theme.hex("34182A"), sun = Theme.hex("FF9A84"), sunPower = 0.85, back = Theme.hex("0D0206"), far = 300, bloom = 0.9, contrast = 0.2, saturation = 0.08, tint = Theme.hex("FFF0EC") },
}
Show.Moods = MOODS
Show.Near = 36 -- where the haze begins

-- What a wing turns into when something rare stands in it: the light drops and the find's own colour takes over.
local DUSK: { [string]: Mood } = {
	night = { ambient = Theme.hex("4B4070"), sun = Theme.hex("C6B6FF"), sunPower = 0.85, back = Theme.hex("15102A"), far = 330, bloom = 0.75, contrast = 0.12, saturation = 0.1, tint = WHITE },
	bright = { ambient = Theme.hex("5C4F88"), sun = Theme.hex("CDBCFF"), sunPower = 0.95, back = Theme.hex("33285E"), far = 330, bloom = 0.75, contrast = 0.12, saturation = 0.12, tint = WHITE },
	burning = { ambient = Theme.hex("5E3A56"), sun = Theme.hex("FFC4A8"), sunPower = 1.1, back = Theme.hex("1E0A14"), far = 340, bloom = 0.9, contrast = 0.14, saturation = 0.1, tint = WHITE },
}
local AWE = { 0, 0, 0.35, 0.72, 0.9, 1 } -- how far it goes, by the size of the find

-- the dark before a devil and the light after it, both in its own colour
local function devilMoods(look: Ranks.Look?, low: boolean): (Mood, Mood)
	if not look then
		return MOODS.void, MOODS.hell
	end
	local c, deep = look.haze, look.deep
	local void, hell = table.clone(MOODS.void), table.clone(MOODS.hell)
	void.ambient, void.sun, void.back = Theme.hex("17111F"):Lerp(deep, 0.35), c:Lerp(INK, 0.5), Theme.hex("030204"):Lerp(deep, 0.06)
	hell.ambient, hell.sun, hell.back = Theme.hex("241E2B"):Lerp(c, 0.1), WHITE:Lerp(c, 0.36), Theme.hex("040306"):Lerp(deep, 0.2)
	hell.tint = WHITE:Lerp(c, 0.05)
	if look.ink then
		for _, mood in { void, hell } do
			mood.ambient, mood.sun, mood.back, mood.tint = Ranks.ash(mood.ambient), Ranks.ash(mood.sun), Ranks.ash(mood.back), Ranks.ash(mood.tint)
		end
		hell.bloom = 0.5 -- their edges and their fire are thin white lines, a strong glow would make clouds of them
		if low then -- a weak phone has no lamps, and black clothes swallow what is left
			hell.ambient, hell.sunPower = hell.ambient:Lerp(WHITE, 0.14), 1.7
		end
	end
	return void, hell
end

local function mixMood(a: Mood, b: Mood, x: number): Mood
	return {
		ambient = a.ambient:Lerp(b.ambient, x), sun = a.sun:Lerp(b.sun, x), sunPower = lerp(a.sunPower, b.sunPower, x), back = a.back:Lerp(b.back, x), far = lerp(a.far, b.far, x),
		bloom = lerp(a.bloom, b.bloom, x), contrast = lerp(a.contrast, b.contrast, x), saturation = lerp(a.saturation, b.saturation, x), tint = a.tint:Lerp(b.tint, x),
	}
end

export type Shot = { pos: Vector3, look: Vector3, fov: number, roll: number }
type Ring = { y: number, yaw: number, paint: string }

export type Show = typeof(setmetatable(
	{} :: {
		win: Win,
		book: boolean, -- a grimoire: stays in the library, no vessel
		others: { Win }?, -- the row of ten books
		all: { Win }?, -- everything that was won, when it was more than the winner and its gift
		gift: Win?, -- the grimoire that a devil brings
		front: Win, -- who is on the card
		sure: number?, -- the step that was promised before the show
		home: Mood, -- the library lit by the book's own magic
		void: Mood, -- all lights out before a devil, and
		hell: Mood, -- the library in its light
		loot: { Bits.Loot }?, -- what goes into the ink instead of pages, one for every page
		work: Forge.Work?, -- it was forged: what the player's hands do
		forging: Mood, -- the hall in the light of the forge
		tint: Color3?, -- the very first beast shines in the colour of its magic, not of its rank
		luck: string?, -- lucky, ultra
		bright: boolean, -- which wing wins
		fallen: boolean, -- a devil has taken the wing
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
		cover: number, -- how far the covers of the vessel are open, in degrees
		fire: Fire?, -- the burning wing in the colour of the find
		gate: { number }, -- when each gate flies past, in seconds of the pull
		road: { number }, -- how far the shelves have rushed after so many steps of `beat` seconds
		beat: number,
		mood: Mood,
		moodFrom: Mood,
		shotFrom: Shot?,
		shotAt: number,
		shotBlend: number,
		shotKey: string,
		shot: Shot,
		skipped: boolean,
		sung: boolean, -- the winner's fanfare has begun
		past: number, -- seconds spent on the card before this one
		lit: number, -- clock time the open forge was closed and the fire lit
		cardFrom: number, -- added to the card's own clock, so a tap can finish it at once
		hand: Hand,
		aspect: number, -- screen width / height
	},
	Show
))

-- Plans the pull: when each gate comes and how fast the shelves rush. Between the last gates it slows down as if
-- it wanted to stop, and is torn on again. The rush ends exactly where it began, so the finely made shelves
-- stand around the winner.
local function map(self: any)
	local len, win, gates = self.len, self.win, self.gate
	local ranked = win.letter ~= nil or win.devil
	local t = len.lead
	for g = 1, win.step do
		if g > 1 then
			local pace = if ranked then PACE[g] else 1 + 0.35 * math.max(0, g - 3)
			if self.sure and g < self.sure then
				pace = 0.24 -- what was promised is smashed in one go
			end
			t += len.gate * pace
		end
		gates[g] = t
	end
	local last = t
	local whole = last + len.gate * 1.1
	local over = whole + len.land * 0.6
	local function speed(x: number): number
		if x >= whole then
			return 62 * (1 - Ease.outQuad(at(x - whole, 0, len.land * 0.6)))
		end
		local v = 250 * Ease.inQuad(at(x, 0, len.lead)) * (1 - 0.75 * Ease.smooth(at(x, last + len.gate * 0.1, whole)))
		for g = 5, #gates do
			local from, to = gates[g - 1], gates[g]
			if x > from and x < to then
				v *= 1 - math.clamp((to - from) / len.gate - 0.9, 0, 0.8) * bump(at(x, from, to))
			end
		end
		return v
	end
	local n = math.ceil(over * 60)
	local road, sum = { 0 }, 0
	for i = 1, n do
		sum += speed((i - 0.5) / n * over) * over / n
		road[i + 1] = sum
	end
	local lap = #self.rings * Set.Tall
	local k = math.max(1, math.round(sum / lap)) * lap / sum
	for i, d in road do
		road[i] = d * k
	end
	self.road, self.beat = road, over / n
end

export type Options = {
	bright: boolean, -- which wing wins
	short: boolean,
	calm: boolean,
	aspect: number?,
	all: { Win }?, -- everything that was won, for the list at the end
	gift: Win?, -- the grimoire that came with a devil
	sure: number?, -- the step that was promised, for example S
	loot: { Bits.Loot }?, -- what goes into the ink. Nothing = torn pages
	luck: string?, -- lucky, ultra
	work: Forge.Options?, -- it comes out of the forge
	start: string?, -- the phase to begin with: "lay" the open forge, "heat" its bowls have just run into the mould
	after: any?, -- the show of the open forge: this one goes on in the same picture
}
function Show.new(hand: Hand, win: Win, o: Options): Show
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
	local others = if book then o.all else nil
	if book then
		len = table.clone(if others then BOOKTEN elseif o.short and win.order < 5 then BOOKQUICK else BOOK) :: { [string]: number }
		len.enter = if o.short then BOOKQUICK.enter else BOOK.enter
	else
		len.pace, len.settle = 0.075, if o.short then 0.3 else 0.62
		len.crack += math.max(0, win.order - 3) * (if o.short then 0.2 else 0.35)
	end
	len.climb += math.max(0, win.order - 3) * 0.2
	if win.devil then
		for name, time in DEVIL do
			len[name] = time
		end
	end
	local home = table.clone(MOODS.lit)
	home.sun, home.ambient = home.sun:Lerp(win.tone.light, 0.45), home.ambient:Lerp(win.tone.main, 0.2)
	local void, hell = devilMoods(win.look, hand.low)
	local work = if o.work and not book then Forge.new(o.work) else nil
	local forging = table.clone(MOODS.lit)
	local tint: Color3? = nil
	if work and work.kind.lesson then
		-- the first beast of all is only an F, and still the greatest moment so far: it comes in the colour of its magic
		win = table.clone(win)
		win.order, tint = math.max(win.order, 3), win.tone.main
	end
	if work then
		local tone = work.tone
		len.enter = work.kind.enter
		if not win.devil then
			-- it stands there almost as soon as it has burst
			len.climb = (if o.short and win.order < 5 then 1.15 else 1.7) + math.max(0, win.order - 3) * 0.12
		end
		forging.ambient, forging.sun = Theme.hex("5E5458"):Lerp(tone.main, 0.1), Theme.hex("FFCF96"):Lerp(tone.light, 0.35)
		forging.back, forging.sunPower, forging.contrast = Theme.hex("17120F"):Lerp(tone.deep, 0.16), 1.25, 0.12
	end
	local start = if not work then "enter" elseif o.start == "heat" and work.kind.pumps == 0 then "strike" else o.start or "enter"
	local self = setmetatable({
		work = work, forging = forging, tint = tint,
		void = void, hell = hell,
		win = win, book = book, others = others, all = o.all, gift = if win.devil then o.gift else nil, front = win, sure = o.sure, loot = o.loot, luck = o.luck,
		home = home, bright = o.bright and not book, fallen = false, short = o.short, calm = o.calm, low = hand.low, len = len,
		phase = start, t = 0, before = -1, clock = 0, pours = {}, queued = 0, lastTap = 0,
		rings = rings, spin = 0, cover = 0, gate = {}, road = {}, beat = 1, mood = MOODS.night, moodFrom = MOODS.night,
		shotFrom = nil, shotAt = 0, shotBlend = 0, shotKey = "", shot = { pos = V3(0, 20, -52), look = V3(0, 8, 0), fov = 50, roll = 0 },
		skipped = false, sung = false, past = 0, lit = -9, cardFrom = 0, hand = hand, aspect = o.aspect or 2,
	}, Show) :: any
	if not book then
		map(self)
	end
	local old = o.after
	if old then
		self.rings, self.spin, self.clock, self.pours, self.mood, self.moodFrom = old.rings, old.spin, old.clock, old.pours, old.mood, old.mood
		self.shot, self.shotFrom, self.shotKey = old.shot, old.shot, old.shotKey
		self.lit = old.clock
		if work and old.work then
			work.base, work.open = Forge.heat(old), old.work.open
		end
	end
	if work and start == "strike" then
		work.from = self.clock + 0.5
	end
	return self
end

-- ───────────────────────── small helpers ─────────────────────────
-- the colour of a step, or of the find itself
function Show.color(self: Show, step: number?): Color3
	return if step then self.win.steps[step].color else self.tint or self.win.color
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
	return if self.book then "night" elseif self.fallen then self.win.paint elseif self.bright then "bright" else "burning"
end
-- the paint of a hall without any light
local function unlit(self: Show): string
	return if self.win.look and self.win.look.ink then "voidink" else "void"
end
-- seconds since the winner began to climb out
local function climbed(self: Show): number
	local more = if self.gift then self.len.gift else 0
	if self.phase == "climb" then
		return self.t
	elseif self.phase == "gift" then
		return self.len.climb + self.t
	elseif self.phase == "card" or self.phase == "list" then
		return self.len.climb + more + self.past + self.t + (if self.phase == "list" then 9 elseif self.skipped then 3 else 0)
	end
	return 0
end

-- how much the find has lit up the wing so far, 0 to 1
-- 1 for a dark body, 0 for a pale one. A monster needs a darker hall than a knight in a white coat
local function grim(self: Show): number
	return if self.book or self.fallen then 0 else 1 - at(self.win.pale, 0.42, 0.58)
end
local function awe(self: Show): number
	if self.fallen then
		return 1
	end
	local rise = self.len.climb * 0.62
	return math.max(AWE[self.win.order], 0.7 * grim(self)) * Ease.smooth(at(climbed(self), rise, rise + 0.6))
end
-- one of the ten devils of ink stands here: nothing in the hall keeps a colour
local function ashen(self: Show): boolean
	return self.fallen and self.win.look ~= nil and self.win.look.ink == true
end

local function dusk(self: Show): Mood
	if self.fallen then
		return self.hell
	end
	local m, c = table.clone(DUSK[wingName(self)]), self:color()
	m.ambient, m.sun, m.back = m.ambient:Lerp(c, 0.2), m.sun:Lerp(c, 0.3), m.back:Lerp(c, 0.1)
	m.bloom *= 1 - 0.4 * grim(self)
	return m
end

local function wingMood(self: Show): Mood
	return if self.book then self.home elseif self.fallen then self.hell else MOODS[wingName(self)]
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
	return if last then math.max(0, self.clock - last) else 9
end

function Show.gates(self: Show): number
	return self.win.step
end

local function pullLength(self: Show): number
	return self.gate[#self.gate] + self.len.gate * 1.1
end

-- how far the shelves have rushed past, in studs, t seconds after the pull began
local function rushed(self: Show, t: number): number
	local road = self.road
	local x = math.clamp(t / self.beat, 0, #road - 1)
	local i = math.floor(x)
	return lerp(road[i + 1], road[math.min(i + 2, #road)], x - i)
end

-- which step the pull has reached and how long ago, for the words on screen
function Show.step(self: Show): (number, number)
	local n, since = 0, 0
	for g, time in self.gate do
		if self.t >= time then
			n, since = g, self.t - time
		end
	end
	return n, since
end

-- the vessel's glow: plain ink first, then the colour of every gate it passed
local function glowOrder(self: Show): number
	return if self.phase == "pull" then (self:step()) else self:gates()
end

-- ───────────────────────── the clock ─────────────────────────
function Show.tap(self: Show)
	self.lastTap = self.clock
	if self.work and Forge.runs(self.phase) then
		Forge.tap(self)
		return
	end
	if self.phase == "enter" and self.t > 0.5 and not self.short then
		goTo(self, if self.work then "melt" else "fill")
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

-- the winner's fanfare, once
local function sing(self: Show)
	if not self.sung then
		self.sung = true
		self.hand:cue("sound", self.win.sting, 1)
	end
end

-- straight to the end of the show: the creature stands there, the card opens
function Show.skip(self: Show)
	if self.phase == "card" then
		self.cardFrom = 9
		return
	end
	self.skipped = true
	if self.work then
		Forge.leave(self)
	end
	if self.win.devil then
		self.fallen, self.bright = true, false
	end
	for _, ring in self.rings do
		ring.paint = wingName(self)
	end
	self.pours = {}
	for i = 1, Show.Taps do
		self.pours[i] = self.clock - 9
	end
	if self.phase ~= "climb" and self.phase ~= "gift" then
		self.hand:cue("clip", "arrive", 9)
	end
	if self.gift then
		self.hand:cue("giftclip", "arrive")
	end
	goTo(self, "card")
	self.shotFrom = nil
	self.moodFrom = wingMood(self)
	sing(self)
	if not self.book then
		self.hand:cue("music", if self.bright then "libraryBright" else "libraryBurning")
	end
end

-- everything that was won at once
function Show.list(self: Show)
	self.past += self.t
	goTo(self, "list")
	self.hand:cue("sound", "library.page", 1)
end

-- What comes after this card: "gift" a devil's grimoire, "list" everything else, or nothing.
function Show.more(self: Show): string?
	return if self.phase ~= "card" then nil elseif self.gift and self.front ~= self.gift then "gift" elseif self.all then "list" else nil
end
-- turns the page. false if this was the last one
function Show.next(self: Show): boolean
	local more = self:more()
	if more == "list" then
		self:list()
	elseif more == "gift" then
		self.past += self.t
		goTo(self, "card")
		self.front, self.cardFrom = self.gift :: Win, 0
		self.hand:cue("sound", "library.page", 1)
		self.hand:cue("sound", (self.gift :: Win).sting, 1)
	end
	return more ~= nil
end

function Show.done(self: Show): boolean
	-- the moment Card shows its buttons
	return (self.phase == "card" and self.t + self.cardFrom > 2.34) or (self.phase == "list" and self.t > 0.55)
end

local SCALE = { 1, 1.125, 1.25, 1.333, 1.5, 1.667, 1.875, 2 } -- one step of a major scale per pour

function Show.update(self: Show, dt: number)
	local hand, len = self.hand, self.len
	local work = self.work
	if work and work.slow > 0 then
		-- a blow stands still for a blink
		local cut = math.min(dt, work.slow)
		work.slow -= cut
		dt -= cut * 0.88
	end
	self.before = self.t
	self.t += dt
	self.clock += dt * (if work and Forge.still(self) then 0.05 else 1) -- before the burst even the fire stands still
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
			goTo(self, if work then "melt" else "fill")
		end
	elseif work and Forge.runs(phase) then
		local after = Forge.update(self)
		if after then
			goTo(self, after)
			if after == "dread" then
				-- no burst this time: the last line of light goes out as well, and something wakes up in the dark
				self.t, self.before = Devil.Dark, Devil.Dark
				self.fallen, self.bright = true, false
				self.mood, self.moodFrom = self.void, self.void
				for _, ring in self.rings do
					ring.y = math.round((ring.y + 9) / Set.Tall) * Set.Tall - 9
					ring.paint = unlit(self)
				end
				hand:cue("sound", "library.out", 0.8)
			end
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
			if passed(self, self.gate[g]) then
				local size = self.win.steps[g].order
				hand:cue("sound", "library.gate", 0.85 + g * (if #self.win.steps > 6 then 0.09 else 0.11))
				hand:cue("shake", 0.18 + size * 0.09)
				if g == self:gates() or not self.short and not (self.sure and g < self.sure) then -- a quick pull passes them too fast to flash for each
					hand:cue("flash", self:color(g), 0.12 + size * 0.05)
				end
				if size >= 4 then
					hand:cue("split", 0.2 + size * 0.08)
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
			goTo(self, if self.win.devil then "dread" else "crack")
		end
	elseif phase == "dread" then
		if passed(self, 0.35) then
			hand:cue("sound", "library.dark", 1)
			hand:cue("duck", len.dread + Devil.Crack)
		end
		for k = 1, 3 do
			if passed(self, 0.45 + k * 0.26) then
				hand:cue("sound", "library.out", 1.1 - k * 0.13) -- the shelves go out from the ends to the middle
				hand:cue("shake", 0.1 + k * 0.08)
			end
		end
		if passed(self, Devil.Dark) then
			self.fallen, self.bright = true, false
		end
		for k, time in Devil.Beats do
			if passed(self, time) then
				hand:cue("sound", "library.heart", 0.9 + k * 0.05)
				hand:cue("shake", 0.22 + k * 0.1)
			end
		end
		if passed(self, 2) then
			hand:cue("sound", "library.eyes", 1)
		end
		for _, own in Devil.heard(self.win.look) do
			if passed(self, own.at) then
				hand:cue("sound", `{self.win.id}.{own.word}`, 1)
			end
		end
		if self.t >= len.dread then
			goTo(self, "tear")
		end
	elseif phase == "tear" then
		if passed(self, 0) then
			hand:cue("sound", "library.crush", 1)
			hand:cue("shake", 0.5)
		end
		if passed(self, Devil.Crack) then
			hand:cue("sound", "library.tear", 1)
			hand:cue("flash", self:color(), 0.45)
			hand:cue("shake", 0.7)
			hand:cue("split", 0.8)
		end
		if passed(self, Devil.Grip) then
			hand:cue("sound", "library.grip", 1)
			hand:cue("shake", 0.45)
		end
		if passed(self, Devil.Rip) then
			hand:cue("sound", "library.rip", 1)
			hand:cue("shake", 0.8)
			hand:cue("split", 0.6)
		end
		if self.t >= len.tear then
			goTo(self, "climb")
		end
	elseif phase == "gift" then
		if passed(self, 0) then
			hand:cue("giftclip", "climb")
			hand:cue("sound", "library.drop", 1)
		end
		for k, time in Devil.Snaps do
			if passed(self, time) then
				hand:cue("sound", "library.chain", 0.9 + k * 0.08)
				hand:cue("shake", 0.2 + k * 0.06)
			end
		end
		if passed(self, Devil.Open) then
			local gift = self.gift :: Win
			hand:cue("giftclip", "arrive")
			hand:cue("sound", "library.colour", 1)
			hand:cue("sound", gift.sting, 1)
			hand:cue("flash", if self.win.look and self.win.look.ink then WHITE else self:color(), if self.win.look and self.win.look.ink then 0.2 else 0.3) -- the book is the devil's: its own light, not that of the rarity
			hand:cue("shake", 0.4)
		end
		if self.t >= len.gift then
			goTo(self, "card")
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
		if self.win.devil then
			if passed(self, 0) then
				hand:cue("clip", "climb", len.climb * 0.62)
			end
			if passed(self, math.max(0, len.climb * 0.62 - Devil.Chord)) then
				sing(self) -- three steps down, the second one under its feet as it lands
			end
			if passed(self, Devil.Jump) then
				hand:cue("sound", "library.leap", 1)
			end
			if passed(self, Devil.Slam) then
				hand:cue("sound", if work then "burst.devil" else "library.slam", 1, if work then LOUDEST else nil)
				hand:cue("shake", 1.3)
				hand:cue("split", 1)
				hand:cue("flash", self:color(), 0.3)
				hand:cue("music", "libraryBurning")
			end
		elseif passed(self, 0) then
			if self.book then
				hand:cue("sound", "library.rise", if self.short then 1.3 else 1)
				hand:cue("shake", 0.2 + self.win.order * 0.05)
			elseif work then
				hand:cue("sound", "burst." .. (if self.tint then "C" else self.win.letter or "F"), 1, LOUDEST)
				hand:cue("music", if self.bright then "libraryBright" else "libraryBurning")
				hand:cue("flash", self:color():Lerp(WHITE, 0.75), 0.75)
				hand:cue("shake", 0.9 + self.win.order * 0.08)
				hand:cue("split", 0.4 + self.win.order * 0.12)
			else
				hand:cue("sound", "library.burst", 1)
				hand:cue("sound", "library.rise", if self.short then 1.3 else 1)
				hand:cue("flash", self:color():Lerp(WHITE, 0.6), 0.7)
				hand:cue("shake", 0.5 + self.win.order * 0.08)
				hand:cue("split", 0.3 + self.win.order * 0.1)
			end
			hand:cue("clip", "climb", len.climb * 0.62)
		end
		if work and not self.win.devil and passed(self, Forge.Leap) then
			hand:cue("sound", "any.thud", 0.95 - 0.06 * self.win.order)
			hand:cue("shake", 0.3 + 0.08 * self.win.order)
		end
		if passed(self, len.climb * 0.62 + blink(self)) then
			if self.win.look and self.win.look.ink then -- its light has no colour: strong, it would be a grey fog in front of a black shape
				hand:cue("flash", WHITE, 0.3)
			else
				hand:cue("flash", self:color(), 0.2 + self.win.order * 0.06)
			end
		end
		if passed(self, len.climb * 0.62 - (if self.win.devil then Devil.Rear else 0)) then
			hand:cue("clip", "arrive", 0)
		end
		if passed(self, len.climb * 0.62) then
			hand:cue("sound", "library.colour", 1)
			sing(self)
			if self.win.kind == "beast" then
				-- its own voice: small ones call, big ones roar
				hand:cue("sound", self.win.id .. (if self.win.devil or self.win.order >= 4 then ".roar" else ".cry"), 1)
			end
			hand:cue("shake", if self.win.devil then 1.1 else 0.2 + self.win.order * 0.06)
			if self.win.devil then
				hand:cue("split", 1.2)
			end
		end
		if self.t >= len.climb then
			goTo(self, if self.gift then "gift" else "card")
		end
	elseif phase == "card" then
		if work and passed(self, 0) and self.front == self.win then
			hand:cue("sound", "forge.cool", 1)
		end
		-- every line lands with its own small sound
		local t, last = self.t + self.cardFrom, self.before + self.cardFrom
		if self.cardFrom < 9 then
			if last < 0.1 and t >= 0.1 then
				hand:cue("sound", "library.name", 1)
			end
			for i = 1, #(self.front :: any).powers do
				local time = 0.64 + i * 0.26
				if last < time and t >= time then
					hand:cue("sound", "library.line", 1 + i * 0.04)
				end
			end
			if last < Show.Stamp and t >= Show.Stamp then
				hand:cue("sound", if self.front.letter then "library.stamp" else "library.star", 1)
				hand:cue("shake", if self.front.letter then 0.12 + self.front.order * 0.05 else 0)
			end
		end
		-- the winner is glad when its rank is stamped, and again from time to time
		local first = if self.skipped then 0.8 else Show.Stamp + 0.1
		local now, was = self.t - first, self.before - first
		if now >= 0 then
			if was < 0 or now % 8 < was % 8 then
				hand:cue("clip", "joy")
			elseif was % 8 < 2.5 and now % 8 >= 2.5 then
				hand:cue("clip", "calm")
			end
		end
	end
	self:run(dt)
end

-- when book i of ten lights up, in seconds of the fill
function Show.tomeTime(self: Show, i: number): number
	local all = self.others or {}
	return 0.1 + (i - 1) / math.max(1, #all) * Show.Taps * self.len.pace
end

-- shelves, light and camera
function Show.run(self: Show, dt: number)
	local phase, t, len = self.phase, self.t, self.len
	-- how fast the shelves turn (degrees a second) and how far they rush in this frame
	local turn, step = 3, 0
	local forge = self.work ~= nil and Forge.runs(phase)
	local work = self.work
	local still = work ~= nil and Forge.still(self)
	if phase == "fill" or forge then
		turn = if still then 0 else 4 + #self.pours * 5 + 90 * math.exp(-sinceLast(self) * 7)
	elseif phase == "hush" then
		turn = 60 * (1 - at(t, 0, len.hush * 0.5))
	elseif phase == "split" then
		turn = 14 + 60 * (1 - at(t, 0, 0.5))
	elseif phase == "pull" then
		turn = 30
		step = rushed(self, t) - rushed(self, t - dt)
	elseif phase == "land" then
		turn = lerp(30, 3, at(t, 0, len.land))
		local whole = pullLength(self)
		step = rushed(self, whole + t) - rushed(self, whole + t - dt)
	elseif phase == "dread" or phase == "tear" then
		turn = 0 -- it holds its breath
	elseif self.fallen then
		turn = 7
	end
	self.spin += turn * dt
	if (phase == "crack" or phase == "dread") and self.before <= 0 then
		-- settle on whole steps
		for _, ring in self.rings do
			ring.y = math.round((ring.y + 9) / Set.Tall) * Set.Tall - 9
		end
	end
	if step > 0 then
		local n = #self.rings
		local whole = n * Set.Tall
		step *= if self.bright then -1 else 1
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
	elseif phase == "land" or phase == "crack" or work and phase == "climb" and not self.win.devil and self.win.order < 4 then
		for _, ring in self.rings do
			ring.paint = wingName(self)
		end
	elseif phase == "dread" then
		-- the light goes out from both ends to the middle
		for _, ring in self.rings do
			local far = math.abs(ring.y + 9) / Set.Tall
			if t > 0.4 + math.max(0, 5 - far) * 0.15 then
				ring.paint = unlit(self)
			end
		end
	elseif phase == "tear" then
		for _, ring in self.rings do
			ring.paint = unlit(self)
		end
	elseif self.win.devil and climbed(self) > 0 then
		-- and comes back in its colour, from the middle to both ends
		local s = climbed(self) - self.len.climb * 0.62
		for _, ring in self.rings do
			ring.paint = if s > 0.04 + math.abs(ring.y + 9) / Set.Tall * 0.1 then self.win.paint else unlit(self)
		end
	elseif self.win.order >= 4 and (phase == "climb" or phase == "card" or phase == "list") then
		-- a rare find: its colour runs along the shelves, up and down from the middle
		local s = climbed(self) - self.len.climb * 0.62
		for _, ring in self.rings do
			ring.paint = wingName(self) .. (if s > 0.06 + math.abs(ring.y + 9) / Set.Tall * 0.11 then self.win.paint else "")
		end
	end

	-- light
	local to, over = MOODS.night, 0.5
	if phase == "fill" then
		to, over = mixMood(MOODS.night, if self.book then self.home else MOODS.lit, #self.pours / Show.Taps), 0.2
	elseif forge then
		to = mixMood(MOODS.night, self.forging, 0.3 + 0.7 * math.clamp(Forge.heat(self), 0, 1))
		if still then
			to = MOODS.hold
		elseif phase == "lay" then
			-- the light stays on the stone in the middle: numbers stand on both sides
			to.sunPower *= 0.6
			to.ambient, to.back = to.ambient:Lerp(INK, 0.42), to.back:Lerp(INK, 0.5)
		elseif phase == "press" then
			-- the hall gets darker, so that the light under the lid seems to get brighter
			local push = 0.35 + 0.65 * Forge.strain(self)
			to.sunPower *= 1 - 0.75 * push
			to.ambient, to.back = to.ambient:Lerp(INK, 0.7 * push), to.back:Lerp(INK, 0.75 * push)
			to.contrast += 0.1 * push
		end
	elseif phase == "hush" then
		to, over = MOODS.hush, len.hush * 0.6
	elseif phase == "split" then
		to, over = MOODS.split, 0.25
	elseif phase == "pull" then
		to, over = wingMood(self), pullLength(self) * 0.7
	elseif phase == "dread" then
		to, over = self.void, 1.2
		if t > 1.3 then
			self.moodFrom = self.void
			to = mixMood(self.void, self.hell, 0.35 * Devil.beat(t))
		end
	elseif phase == "tear" then
		to, over = mixMood(self.void, self.hell, if t < Devil.Crack then 0 else 0.25 + 0.5 * math.exp(-(t - Devil.Crack) * 3)), 0
	elseif self.win.devil and climbed(self) > 0 then
		-- dim while it is only a shape, a flare when it lands, all of it when its colour comes
		local s, rise = climbed(self), len.climb * 0.62
		local flare = if s > Devil.Slam then 0.5 * math.exp(-(s - Devil.Slam) * 3) else 0
		to, over = mixMood(self.void, self.hell, math.max(0.3 + flare, at(s, rise, rise + 0.15))), 0
	elseif phase ~= "enter" then
		to, over = wingMood(self), 0.3
		local k = awe(self)
		if k > 0 then
			to = mixMood(to, dusk(self), k)
		end
	end
	if phase == "fill" or forge then
		self.mood = mixMood(self.mood, to, math.min(1, dt * (if still then 40 else 9)))
	else
		self.mood = if over > 0 then mixMood(self.moodFrom, to, Ease.smooth(at(t, 0, over))) else to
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

-- where a devil's grimoire hangs: beside its shoulder, on the left of the screen
local function giftHome(self: Show): Vector3
	local gift = self.gift :: Win
	return V3(math.max(room(self) * 0.42 + 0.4, (self.win.wide + gift.wide) * 0.42 + 0.4), math.max(foot(self) + self.win.tall * 0.62, Set.BookTop + gift.tall * 0.5 + 0.8), -2.5)
end
-- and where it is right now
local function giftNow(self: Show): CFrame
	local clock, home = self.clock, giftHome(self)
	local float = V3(0, sin(clock * 1.7) * 0.22, 0)
	if self.phase == "gift" then
		local t = self.t
		-- it falls into its chains and swings
		local fall = Ease.back(at(t, 0, 0.42))
		local shake = 0
		for _, time in Devil.Snaps do
			if t >= time then
				shake = math.max(shake, math.exp(-(t - time) * 9))
			end
		end
		local free = at(t, Devil.Snaps[4], Devil.Open + 0.3)
		return CF(home + V3(0, 26 * (1 - fall), 0) + float * free) * ANG(0, 0.12 * free, sin(clock * 47) * 0.12 * shake + 0.16 * sin(clock * 2.2) * (1 - free))
	end
	local x = if self.front == self.gift then Ease.smooth(at(self.t, 0, 0.55)) else 0
	local front = V3(1.5, math.max(home.Y, Set.BookTop + 6), -room(self) * 0.6 - 5)
	return CF(home:Lerp(front, x) + float) * ANG(0, 0.12 + sin(clock * 0.8) * 0.1, 0)
end

-- how far to look past whoever stands this far away, so that they are in the middle of what the card leaves free
local function aside(self: Show, far: number): number
	return 0.23 * far * math.clamp(self.aspect, 1.2, 2.4)
end

function Show.view(self: Show): (Shot, string, number)
	local phase, t, len, clock = self.phase, self.t, self.len, self.clock
	local narrow = math.clamp(1.9 / self.aspect, 1, 1.45) -- stand further back on tablets
	local side = if self.bright then 1 else -1
	if self.work and (phase == "enter" or Forge.runs(phase)) then
		return Forge.view(self)
	elseif phase == "enter" then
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
	if phase == "dread" then
		local x = Ease.smooth(at(t, 0, 1.4))
		if t < 1.4 then
			return { pos = V3(lerp(-5, -2.4, x), lerp(8.5, 10.5, x), lerp(-27, -20, x) * narrow), look = V3(0, lerp(9.5, 12, x), 0), fov = lerp(54, 46, x), roll = lerp(0, -3, x) }, "dread", 0.4
		elseif t < 2.3 then
			-- from the foot of the vessel up at the wall of eyes
			local y = Ease.smooth(at(t, 1.4, 2.3))
			return { pos = V3(lerp(9, 7.4, y), lerp(5.2, 4.4, y), -15 * narrow), look = V3(lerp(-6, -5, y), lerp(19, 22, y), 30), fov = 66 - 4 * Devil.beat(t), roll = lerp(5, 8, y) }, "eyes", if self.calm then 0.35 else 0
		end
		local y = Ease.smooth(at(t, 2.3, len.dread))
		return { pos = V3(0, lerp(12, 12.7, y), (-17 + 3.6 * y + 1.6 * Devil.beat(t)) * narrow), look = V3(0, 12.9, 0), fov = 46, roll = lerp(-2, 2, y) }, "stare", if self.calm then 0.35 else 0
	elseif phase == "tear" then
		if t < Devil.Crack then
			return { pos = V3(0, 12.7, -15 * narrow), look = V3(0, 12.9, 0), fov = 46 - 10 * Ease.inQuad(at(t, 0, Devil.Crush)), roll = 0 }, "crush", 0
		end
		local x = Ease.outCubic(at(t, Devil.Crack, len.tear))
		return { pos = V3(lerp(-7, -4.5, x), lerp(6.5, 5, x), lerp(-30, -34, x) * narrow), look = V3(0, lerp(15, 16, x), 6), fov = lerp(60, 72, x), roll = lerp(-6, -3, x) }, "tear", if self.calm then 0.3 else 0
	end
	-- climb and card look at the creature: low and close first, then the whole body with room for the card
	local size = room(self)
	local top = foot(self)
	if phase == "climb" and self.win.devil then
		local tall, rise = self.win.tall, len.climb * 0.62
		if t < Devil.Slam + 0.12 then
			local x = at(t, 0, Devil.Slam)
			return { pos = V3(lerp(-4.5, -2.6, x), lerp(5, 4, x), lerp(-34, -27, x) * narrow), look = V3(0, lerp(16, top + tall * 0.7, Ease.inQuad(x)), 4 * (1 - x)), fov = 70, roll = lerp(-3, 2, x) }, "leap", if self.calm then 0.3 else 0
		elseif t < rise then
			-- nose to nose with a black shape
			local x = at(t, Devil.Slam + 0.12, rise)
			return { pos = V3(lerp(3.4, 2.2, x), top + tall * 0.26, (-6.5 - size * lerp(0.62, 0.5, x)) * narrow), look = V3(0, top + tall * lerp(0.66, 0.74, x), 0), fov = 52, roll = lerp(7, 4, x) }, "shape", if self.calm then 0.3 else 0
		end
		local x = Ease.outCubic(at(t, rise, len.climb))
		return { pos = V3(lerp(-2.2, -0.6, x), top + tall * lerp(0.06, 0.2, x), (-5 - size * lerp(0.45, 0.95, x)) * narrow), look = V3(0, top + tall * lerp(0.56, 0.48, x), 0), fov = lerp(68, 56, x), roll = lerp(-7, 0, x) }, "roar", if self.calm then 0.3 else 0
	elseif phase == "gift" then
		local home = giftHome(self)
		if t < Devil.Open + 0.1 then
			local x = Ease.smooth(at(t, 0, Devil.Open))
			return { pos = home + V3(lerp(-5, -3, x), lerp(-3.4, -1.2, x), lerp(-15, -11.5, x) * narrow), look = home + V3(0, lerp(1.6, 0, x), 0), fov = 54, roll = lerp(-6, -2, x) }, "gift", if self.calm then 0.4 else 0.18
		end
		local x = Ease.outCubic(at(t, Devil.Open + 0.1, len.gift))
		local both = (home + V3(0, top + self.win.tall * 0.5, 0)) / 2
		return { pos = V3(both.X - 1.5, both.Y - 2, (-6 - size * lerp(1, 1.3, x)) * narrow), look = both, fov = 54, roll = lerp(3, 0, x) }, "both", if self.calm then 0.4 else 0.25
	end
	if phase == "climb" then
		local rise = len.climb * 0.62
		if self.work and t < rise then
			-- the burst throws the camera back
			local x, y = Ease.outQuint(at(t, 0, 0.5)), at(t, 0, rise)
			return { pos = V3(lerp(1, -4, x), lerp(6.5, top + 1.9, x), (lerp(-10, -7 - size * 1.05, x) + 1.2 * y) * narrow), look = V3(0, lerp(6, top + self.win.tall * 0.6, x), 0), fov = lerp(84, 58, x), roll = lerp(7, -3, x) }, "burst", if self.calm then 0.2 else 0
		elseif t < rise then
			local x = Ease.smooth(at(t, 0, rise))
			return { pos = V3(lerp(-5, -3.2, x), lerp(7.5, top + 1.1, x), lerp(-21, -8 - size * 0.75, x) * narrow), look = V3(0, lerp(5.5, top + self.win.tall * 0.42, x), 0), fov = lerp(62, 50, x), roll = lerp(4, 0, x) }, "climb", 0.12
		end
		local x = Ease.outCubic(at(t, rise, len.climb))
		return { pos = V3(lerp(2.4, 0.6, x), top + lerp(0.6, self.win.tall * 0.5, x), (-5.5 - size * lerp(0.95, 1.35, x)) * narrow), look = V3(0, top + self.win.tall * lerp(0.55, 0.5, x), 0), fov = 50, roll = lerp(-5, 0, x) }, "stand", if self.calm then 0.3 else 0
	end
	if phase == "list" then
		return { pos = V3(sin(clock * 0.4) * 0.8, 15, -34 * narrow), look = V3(0, 9, 0), fov = 52, roll = 0 }, "list", 0.5
	end
	if self.front == self.gift then
		-- the grimoire comes forward, its beast waits behind it
		local home = giftNow(self).Position
		local shift = aside(self, 14.5 * narrow)
		return { pos = home + V3(sin(clock * 0.45) * 0.4 - shift * 0.35, 0.4, -14.5 * narrow), look = home + V3(-shift, -0.2, 0), fov = 50, roll = 0 }, "book", if self.calm then 0.3 else 0.55
	elseif self.gift then
		-- room for two, both of them in what the card leaves free
		local gift, home = self.gift, giftHome(self)
		local half, mid = (home.X + gift.wide + self.win.wide) / 2 + 0.8, (home.X + gift.wide - self.win.wide) / 2
		local far = math.max((7 + size * 1.4) * narrow, half / (0.24 * self.aspect))
		local shift = aside(self, far) * 0.87 -- the grimoire hangs nearer and would reach out of the picture
		return { pos = V3(mid + sin(clock * 0.45) * 0.5 - shift * 0.35, top + self.win.tall * 0.42, -far), look = V3(mid - shift, top + self.win.tall * 0.5, 0), fov = 52, roll = 0 }, "card", if self.skipped then 0 else 0.7
	end
	-- the creature stands in the middle of what the card leaves free
	local far = (6.5 + size * 1.4) * narrow
	local shift = aside(self, far)
	local sway = sin(clock * 0.45) * 0.5
	return { pos = V3(sway - shift * 0.35, top + self.win.tall * 0.52, -far), look = V3(-shift, top + self.win.tall * 0.47, 0), fov = 50, roll = 0 }, "card", if self.skipped then 0 else 0.7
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
local SHAPE = Theme.hex("17131C") -- a beast before its colours come
local GATES = { "gate1", "gate2", "gate3", "gate4" } -- a layer for each gate that flies past
-- The game keeps the parts of each layer apart (Canvas.on). What comes and goes is drawn on "loose", so that it does
-- not push everything after it into other parts.
local function on(d: Draw, layer: string)
	local switch = (d.to :: any).on :: ((any, string) -> ())?
	if switch then
		switch(d.to, layer)
	end
end

-- the same for things that are far away or hardly move: a weak phone draws them in every second frame
-- (turn 0 or 1: in which one). False when it is not their turn, then nothing may be drawn on this layer.
local function due(d: Draw, layer: string, turn: number): boolean
	local rests = (d.to :: any).rests :: ((any, string, number) -> boolean)?
	if rests then
		return not rests(d.to, layer, turn)
	end
	on(d, layer)
	return true
end

local function candles(self: Show, d: Draw, desk: CFrame)
	local phase, t = self.phase, self.t
	local tone = if self.book then self.win.tone else nil
	local calm = 1 -- how far the flames duck
	if phase == "hush" then
		calm = lerp(1, 0.42, Ease.smooth(at(t, 0, self.len.hush * 0.7)))
	elseif phase == "split" then
		calm = 1 + 0.9 * math.exp(-t * 5)
	elseif phase == "lay" then
		calm = 0.55
	elseif self.work and phase == "press" then
		-- the thing under the lid takes the air from them
		calm = if Forge.still(self) then 0.22 else 1 - 0.5 * Forge.strain(self)
	end
	local pull = if phase == "hush" then Ease.smooth(at(t, 0, self.len.hush * 0.7)) else 0
	for i = 1, #Set.Candles do
		local lit = self.pours[i]
		if lit then
			local s = self.clock - lit
			local size = Ease.back(at(s, 0, 0.22)) * (1 + 1.3 * math.exp(-s * 6)) * calm
			local p = desk * Set.wick(i)
			local bend = (V3(0, p.Y, 0) - p) * V3(1, 0, 1) * 0.11 * pull
			flame(d, p, size * 0.78, self.clock, i, bend, if self.calm then 0.6 else 1, tone)
			if i % 2 == 0 or s < 0.4 then
				d:light(p + V3(0, 2, 0), if tone then tone.glow else HOT, 34, 1.5 * size)
			end
		end
	end
	if not d.low then
		for i, c in Set.Small do
			local lit = self.pours[c.with]
			local s = if lit then self.clock - lit - 0.08 - 0.07 * (i % 3) else -1
			if s > 0 then
				local size = Ease.back(at(s, 0, 0.2)) * calm * (1 + 0.14 * sin(self.clock * 12 + i * 2.3))
				local p = desk * Set.littleWick(i)
				d:ball(p + V3(0, 0.55 * size, 0), V3(0.5, 1.7, 0.5) * size, (if tone then tone.light else HOT):Lerp(WHITE, 0.25), 1)
				shine(d, p + V3(0, 0.6 * size, 0), 1.7 * size, if tone then tone.main else FIRE, 0.6)
			end
		end
	end
end

-- The great seal behind the desk, and the four Wardens. Every tap lights one eighth of the seal, every second one opens the
-- eyes of a Warden. When the library tears, the seal breaks and they take sides: gold eyes for the wing above, red for the one below.
local OLDLIGHT = Theme.hex("FFD084")
local function wards(self: Show, d: Draw, hall: CFrame)
	local phase, t, clock = self.phase, self.t, self.clock
	local tone = if self.book then self.win.tone.light elseif self.luck == "ultra" then GOLD:Lerp(LIGHT, 0.3) else OLDLIGHT
	local r = Set.Seal.r
	local face = hall * CF(0, Set.Seal.y, Set.Seal.z - 0.7)
	local spin, tight, gone = 0, 1, 0
	if phase == "hush" then
		local x = Ease.inQuad(at(t, 0, self.len.hush))
		spin, tight = x * 4, 1 - 0.34 * x
	elseif phase == "split" or phase == "pull" then
		spin, tight, gone = 4, 0.66, if phase == "split" then at(t, 0, 0.6) else 1
	elseif self.book and phase ~= "enter" and phase ~= "fill" then
		spin = clock * 0.05
	end
	if gone < 1 then
		local lit, last = 0, 9
		local fly = 34 * Ease.outCubic(gone)
		local calm = if self.calm then 0.5 else 1
		for i, time in self.pours do
			local s = clock - time - 0.42
			local turn = face * ANG(0, 0, rad((i - 1) * 45) + spin)
			if s > -0.24 and s < 0.1 and not self.short then
				-- a thread of light runs from the neck of the vessel to its place in the seal
				local a, c = V3(0, if self.work then 6 else 14, 0), turn * V3(0, 5, 0)
				local b = V3(c.X * 2.2, 33, 24)
				local points = {}
				for k = 0, 4 do
					local x = math.clamp((s + 0.24) / 0.24 - (4 - k) * 0.09, 0, 1)
					points[k + 1] = a:Lerp(b, x):Lerp(b:Lerp(c, x), x)
				end
				d:path(points, 0.06, 0.5, tone, 0.1, 0.95)
			end
			if s > 0 then
				lit += 1
				last = math.min(last, s)
				local x = Ease.back(at(s, 0, 0.24))
				local flash = math.exp(-s * 5)
				local alpha = (0.82 + 0.1 * sin(clock * 2.1 + i)) * (1 - gone)
				local c = tone:Lerp(WHITE, 0.7 * flash * calm)
				-- a ray of the star, a piece of the rim and a letter
				d:cone(turn * CF(0, (2.1 + fly) * tight, 0), (if i % 2 == 1 then 1.25 else 0.95) * (1 + flash * calm), (if i % 2 == 1 then 5.6 else 4.2) * x * tight, c, alpha)
				d:ring(turn * CF(0, fly * tight, 0) * ANG(pi / 2, 0, 0), 10.6 * tight, 0.34 + 0.7 * flash, c, alpha, 38 * math.min(1, x))
				if not d.low then
					Bits.letter(d, turn * CF(0, (8.7 + fly * 1.2) * tight, 0), i * 5, 1.15 * x, c, alpha)
				end
			end
		end
		if lit > 0 then
			local whole = if lit == Show.Taps then math.exp(-last * 1.6) else 0
			local flat = face * ANG(pi / 2, 0, 0)
			local alpha = (1 - gone) * (0.55 + 0.45 * lit / Show.Taps)
			d:disc(flat, (1.1 + 0.1 * lit) * tight, LIGHT, alpha)
			d:ring(flat, (2.2 + 0.05 * lit) * tight, 0.22, tone, alpha)
			shine(d, face.Position, r * 2 * tight, tone, (0.05 * lit + 0.45 * whole * calm) * (1 - gone))
			d:light((face * CF(0, -3, -9)).Position, tone, 52, (0.18 * lit + 1.2 * math.exp(-last * 5) * calm) * (1 - gone))
			if lit == Show.Taps or phase == "hush" then
				-- it is whole: its light falls on the desk
				for i = 1, if d.low then 3 else 6 do
					local a = i / 6 * 2 * pi + spin * 0.5 + clock * 0.1
					ray(d, face * V3(cos(a) * r * 0.62 * tight, sin(a) * r * 0.62 * tight, 0), V3(cos(a) * -5, 1, sin(a) * 4), 5, 11, tone, (0.2 + 0.4 * whole * calm) * (1 - gone))
				end
				d:ring(flat, 13.4 * tight + 20 * (1 - whole) * (if whole > 0.2 then 1 else 0), 0.3 + whole, tone, if whole > 0.2 then whole * (1 - gone) else 0)
			end
		end
		if gone > 0 then
			d:sparks(face.Position, t, { n = 34, seed = 5, color = tone, color2 = WHITE, speed = 46, gravity = 16, drag = 1.8, size = 0.7, long = 5, life = 0.9 })
			d:ring(face * ANG(pi / 2, 0, 0), 9 + 50 * Ease.outCubic(gone), 2.6 * (1 - gone) + 0.05, tone, 1 - gone)
		end
	end

	-- the Wardens
	local h = Set.WardenTall
	for i = 1, #Set.Wardens do
		local time = self.pours[i * 2]
		local s = if time then clock - time - 0.55 else -1
		if s > 0 then
			local body = hall * Set.warden(i)
			local open = Ease.back(at(s, 0, 0.35)) * (if (clock + i * 1.3) % 4.1 < 0.12 then 0.15 else 1)
			local c = tone
			if phase == "split" or phase == "pull" then
				local side = if phase == "pull" then self.bright else i % 2 == 1
				c = tone:Lerp(if side then LIGHT else EMBER, if phase == "pull" then 1 else at(t, 0.1, 0.35))
				open *= 1 + 0.5 * math.exp(-t * 4)
			elseif phase == "hush" then
				open *= 0.55
			end
			local eyes = body * CF(0, Stones.Eyes.y * h, Stones.Eyes.z * h - 0.3)
			for side = -1, 1, 2 do
				d:ball(eyes * CF(side * 1.15, 0, 0) * ANG(0, 0, side * 0.3), V3(1.5, 0.62 * open, 0.5), c:Lerp(WHITE, 0.35), 1)
			end
			shine(d, eyes.Position, 4.4, c, 0.55 * open)
			-- its book begins to shine
			local page = body * CF(0, 0.61 * h, -0.13 * h)
			ray(d, page * V3(0, -2, 0), page * V3(0, 13, 1), 9, 6, c, 0.4 * math.min(1, open))
			if not d.low then
				d:motes(page * CF(0, 1, 0), clock, { n = 7, seed = i * 3, radius = 4, height = 11, color = c, size = 0.36, period = 2.6, spin = 0.3, alpha = 0.9 * math.min(1, open) })
			end
		end
	end
end

-- evening light through the tall windows of ring i. It wanders over the desk as the shelves turn
local function evening(self: Show, d: Draw, i: number, ring: CFrame, power: number)
	for bay = 1, Set.Bays do
		if Set.isWindow(i, bay) then
			local a = rad(bay / Set.Bays * 360)
			local pane = ring * CF(sin(a) * Set.Radius, 8.4, -cos(a) * Set.Radius) * ANG(0, -a, 0)
			local from = pane * V3(0, 0, 1)
			local to = V3(from.X * 0.16, from.Y - 34, from.Z * 0.16)
			ray(d, from, to, 7, 17, self.mood.sun, 0.22 * power)
		end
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

-- piece i of what goes into the ink
local function thing(self: Show, d: Draw, i: number, cf: CFrame, size: number, glow: number)
	local loot = self.loot
	if loot then
		Bits.loot(d, cf, size, loot[(i - 1) % #loot + 1], self.clock + i, glow)
	else
		pageAt(d, cf, size, glow, 1)
	end
end

local function waitingPages(self: Show, d: Draw, neck: Vector3)
	local step = Show.Pages / Show.Taps
	for i = 1, Show.Pages do
		local tap = math.ceil(i / step - 1e-6)
		local time = self.pours[math.min(tap, Show.Taps)]
		if not time then
			if not (d.low and i % 2 == 0) then
				thing(self, d, i, orbit(self, i), 1, 0)
			end
		else
			local first = math.floor((tap - 1) * step) + 1
			local x = at(self.clock, time + (i - first) * 0.05, time + (i - first) * 0.05 + 0.36)
			if x < 1 then
				local from = orbit(self, i)
				local a, b, c = from.Position, neck + V3(from.X * 0.25, 7.5, from.Z * 0.25), neck
				local e = Ease.inQuad(x) * 0.6 + x * 0.4
				local p = a:Lerp(b, e):Lerp(b:Lerp(c, e), e)
				thing(self, d, i, CF(p) * (from - a) * ANG(x * 7, x * 9, x * 3), lerp(1.15, 0.42, x), x)
				d:path({ a:Lerp(p, 0.55), a:Lerp(p, 0.8), p }, 0.05, 0.7 * (1 - x * 0.4), if self.loot then self.loot[(i - 1) % #self.loot + 1].light else PALE, 0, 0.55)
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
	-- bought luck shines in the ink from the first drop
	local rich = if self.luck == "ultra" then 1 elseif self.luck == "lucky" then 0.45 else 0
	local body = Theme.hex("2A1B73"):Lerp(Theme.hex("E08A12"), rich):Lerp(color, glow)
	d:post(root * CF(0, low + h / 2, 0), Set.Ink.width, h, body, 1, "neon")
	if glow < 0.5 then
		local band = math.min(1.5, h * 0.4)
		d:post(root * CF(0, low + h - band / 2, 0), Set.Ink.width + 0.03, band, INKGLOW:Lerp(GOLD, rich), 1 - glow * 2, "neon")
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
		d:ball((root * CF(sin(a) * r, y, -cos(a) * r)).Position, 0.2 + 0.3 * bump(x), (if rich > 0 then LIGHT else PALE):Lerp(color, glow), bump(x) * 0.95)
	end
	if rich > 0 and (self.phase == "enter" or self.phase == "fill" or self.phase == "hush" or self.phase == "split") then
		-- and it draws gold out of the air
		d:motes(root * CF(0, -1, 0), self.clock, { n = if d.low then 8 else math.floor(12 + 24 * rich), radius = 8.5, height = 15, color = GOLD:Lerp(LIGHT, 0.35), size = 0.34, period = 2.4, spin = 0.7, alpha = 0.95 })
		if rich == 1 then
			d:ring(root * CF(0, 13.4, 0) * ANG(0.12, self.clock * 1.3, 0), 3.7, 0.22, GOLD:Lerp(LIGHT, 0.4), 1, 290)
			d:ring(root * CF(0, 13.4, 0) * ANG(-0.16, -self.clock * 0.9, 0.1), 4.6, 0.12, LIGHT, 0.9, 200)
			d:light((root * CF(0, 7, -8)).Position, GOLD, 26, 1.1)
		end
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
			d:ball(root * CF(sin(a) * r, y, -cos(a) * r) * ANG(0, -a, rad(-24 * side)), V3(1.3, 0.5 * open, 0.16), eye, 1)
			d:ball(root * CF(sin(a) * (r + 0.06), y, -cos(a) * (r + 0.06)) * ANG(0, -a, 0), V3(0.17, 0.44 * open, 0.12), INK, 1, "smooth")
		end
	end
	if glow > 0.05 then
		shine(d, (root * CF(0, 5.2, 0)).Position, 11, color, 0.5 * glow)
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
		up *= 1 - 0.75 * grim(self) * awe(self)
		for k = 1, 4 do
			d:disc(CF(0, reach - k * 0.8, 0), 84 - k * 17, (LIGHT:Lerp(self:color(), awe(self) * 0.6)):Lerp(WHITE, k / 4), up * (0.35 + k * 0.16))
		end
	end
	if down > 0 then
		down *= if self.fallen then 0.4 else 1
		for k = 1, 4 do
			d:disc(CF(0, -reach + k * 0.8, 0), 84 - k * 17, (EMBER:Lerp(HOT, k / 4)):Lerp(self:color(), if ashen(self) then 1 else awe(self) * 0.7), down * (0.35 + k * 0.16))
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
		ray(d, top, foot, w * 1.4, w * 3.6, color, alpha * (0.6 + 0.4 * sin(t * 0.8 + i * 2)))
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

local function gate(self: Show, d: Draw, y: number, step: number, open: number)
	local color, order = self:color(step), self.win.steps[step].order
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
	elseif order >= 2 and not d.low then
		for i = 1, 8 do
			Bits.letter(d, cf * ANG(0, i / 4 * pi, 0) * CF(0, 0, 5 - r) * ANG(-pi / 2, 0, 0), i + order, 2.2, color:Lerp(WHITE, 0.5), 0.9 * open)
		end
	end
	if order >= 6 then
		-- the last ones carry a crown of blades
		for i = 1, if d.low then 8 else 16 do
			local a = i / (if d.low then 8 else 16) * 2 * pi
			d:cone(cf * ANG(0, a, 0) * CF(0, 0, -r - 1) * ANG(-pi / 2, 0, 0), 0.7, 5 + 3 * (i % 2), color:Lerp(WHITE, 0.35), open)
		end
	end
end

-- Fire in the colour of a find, from white over the colour to black. Made once for every win.
local function fireOf(self: Show): Fire
	local tone = self.fire
	if not tone and self.win.look then
		tone = Devil.tone(self.win.look)
		self.fire = tone
	end
	if not tone then
		local c = FIRE:Lerp(self:color(), if self.win.order >= 5 then 1 else 0.4)
		local made: Fire = {
			edge = { c:Lerp(INK, 0.35), c:Lerp(INK, 0.62), c:Lerp(INK, 0.86), INK },
			body = { c:Lerp(WHITE, 0.5), c, c:Lerp(INK, 0.4), c:Lerp(INK, 0.8) },
			heart = { WHITE, c:Lerp(WHITE, 0.7), c:Lerp(WHITE, 0.25) },
			pour = { c:Lerp(WHITE, 0.8), c:Lerp(WHITE, 0.4), c, c:Lerp(INK, 0.45), c:Lerp(INK, 0.85) },
			glow = c,
			vein = { c:Lerp(INK, 0.7), c, c:Lerp(WHITE, 0.4), c:Lerp(WHITE, 0.85) },
		}
		self.fire = made
		return made
	end
	return tone
end
local FIRES = { { -1.86, 52, 0.72 }, { -1.3, 46, 1.15 }, { -0.7, 52, 0.95 }, { 0.62, 52, 0.9 }, { 1.24, 46, 1.15 }, { 1.8, 52, 0.72 } } -- angle from the back, distance, size
local MIST = { Theme.hex("FFF1D2"), Theme.hex("F3DDB4") }
local HAZE = { Theme.hex("5A2416"), Theme.hex("2C1012") }
local ASH = { Theme.hex("54545C"), Theme.hex("1C1C21") }

local function clouds(self: Show, d: Draw, alpha: number)
	local clock = self.clock
	if self.bright then
		shafts(d, clock, LIGHT, 0.26 * alpha * (1 - 0.6 * grim(self) * awe(self)), if d.low then 3 else 7, -12)
		-- it stands on clouds
		d:emit("mist", CF(0, -20, 0), V3(110, 8, 110), 8, 3 * alpha, MIST)
		d:emit("mist", CF(0, -5, 34), V3(80, 6, 22), 5, 1.4 * alpha, MIST)
		d:motes(CF(0, -4, 0), clock, { n = 26, radius = 24, height = 34, color = PALE, size = 0.34, period = 7, spin = 0.05, alpha = alpha })
		-- paper birds circle the pillars
		for i = 1, if d.low then 3 else 7 do
			local a = clock * (0.22 + 0.05 * (i % 3)) + i * 1.9
			local r = 24 + 3 * i
			local y = 13 + i * 3.4 + sin(clock + i) * 1.4
			local cf = CF(sin(a) * r, y, cos(a) * r) * ANG(0, a + pi / 2, 0)
			local flap = sin(clock * 7 + i * 2) * 0.6
			for _, s in { -1, 1 } do
				d:box(cf * ANG(0, 0, s * (0.35 + flap)) * CF(s * 1.2, 0, 0) * ANG(0, s * 0.5, 0), V3(2.4, 0.07, 1.4), WHITE, alpha, "smooth")
			end
			d:box(cf * CF(0, 0, -0.5), V3(0.34, 0.3, 2.3), OLD, alpha, "smooth")
		end
	else
		-- from epic on the fire burns in the colour of the find
		-- where a devil stands it burns low: the dark belongs to it
		local tone = if self.win.order >= 4 then fireOf(self) else Blaze.fireTone
		local far = if self.fallen then 0.45 else 1
		local pale = ashen(self)
		for i, f in FIRES do
			if not d.low or i % 3 ~= 0 then
				local at3 = V3(sin(f[1]) * f[2], -23, cos(f[1]) * f[2])
				local wide, high = 15 * f[3], 36 * f[3] * (0.4 + 0.6 * far)
				Blaze.fire(d, at3, clock, { wide = wide, high = high, seed = i * 2.3, on = alpha, tongues = if d.low then 4 else 3, body = 0.85 * far, smoke = if pale then 0 else 0.9, embers = if pale then 0 else 0.9, tone = tone, light = 0 })
				if pale then -- its smoke and its sparks are brown and golden by nature
					d:emit("soot", CF(at3 + V3(0, high * 0.85, 0)), V3(wide * 0.7, high * 0.2, wide * 0.7), high / 3.4 * 0.72, 0.9 * alpha, ASH)
					d:emit("embers", CF(at3 + V3(0, high * 0.3, 0)), V3(wide, high * 0.4, wide), math.max(0.8, high / 3.4 * 0.6), 0.9 * alpha, ASH)
				end
				shine(d, at3 + V3(0, 14, 0), 30 * f[3], tone.glow, 0.13 * alpha * far)
			end
		end
		-- a glow behind the two black Wardens, so that they stand out
		shine(d, V3(-42, 16, 51), 38, tone.glow, 0.5 * alpha * (0.2 + 0.8 * far))
		shine(d, V3(49, 2, 49), 34, tone.glow, 0.45 * alpha * (0.2 + 0.8 * far))
		-- smoke lies on the lake of fire and climbs behind everything
		d:emit("mist", CF(0, -17, 6), V3(100, 6, 90), 7, 2 * alpha, if pale then ASH else HAZE)
		d:emit("embers", CF(0, -16, 0), V3(64, 8, 64), 2.2, 2.4 * alpha, if pale then ASH else nil)
		for i = if d.low then 3 else 1, if d.low then 4 else 5 do
			local a = (i - 3) * 0.62 + 0.2 -- only behind the altar: in front one would hang before the camera
			local top = V3(sin(a) * 33, 62, cos(a) * 33)
			chain(d, top, V3(sin(a) * 24, 2 + i * 3, cos(a) * 24), -3 * sin(clock * 0.7 + i), if pale then ASH[2] else Theme.hex("1A0D12"), 1.7)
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
	-- light behind a dark body, colour behind a pale one, so that whoever stands there stands out.
	-- Behind a monster it is the colour of its rank, deep enough for burning eyes and horns to shine in front of it
	local pale = self.win.pale
	local own = if self.book then self.win.tone.main else color
	local base, much
	if self.bright then
		local k, g = at(pale, 0.46, 0.6), grim(self)
		base, much = WHITE:Lerp(own:Lerp(INK, 0.3), k):Lerp(own:Lerp(INK, 0.38), g), 0.5 + 0.3 * k + 0.4 * g
	else
		local k = 1 - at(pale, 0.28, 0.42)
		base, much = (if self.book then self.win.tone.deep:Lerp(INK, 0.5) else INK):Lerp(own, 0.8 * k), if self.book then 0.8 else 0.92
	end
	d:disc(mid * CF(0, -0.8, 0), r * 0.94, base, much * x)
	d:disc(mid * CF(0, -0.6, 0), r * 0.8, own, 0.22 * x)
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
	local rim = if self.bright then GOLD elseif self.book then self.win.tone.light else HOT
	if d.low then
		for i = 1, 12 do
			d:box(mid * ANG(0, i / 6 * pi - t * 0.3, 0) * CF(0, 0, -r * 1.08) * ANG(0, pi / 4, 0), V3(0.5, 0.2, 0.5), rim, x)
		end
	else
		-- its name, in the writing of the library, goes around it
		for i = 1, 10 do
			Bits.letter(d, mid * ANG(0, i / 5 * pi - t * 0.2, 0) * CF(0, -0.2, -r * 1.09) * ANG(-pi / 2, 0, 0), i, 0.95 + self.win.order * 0.06, rim, x)
		end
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
	local core = self.work ~= nil
	d:sparks(mid, t, { n = 44, seed = 3, color = if core then CRUST else GLASS, color2 = if core then DEEP else WHITE, speed = 34 * big, gravity = 46, size = if core then 1.15 else 0.85, life = 1.2, kind = "box", mat = "smooth", alpha = if core then 1 else 0.85 })
	d:sparks(mid, t, { n = 22, seed = 5, color = GOLD, color2 = PALE, speed = 28 * big, gravity = 52, size = 0.8, life = 1.3, kind = "box", mat = "metal" })
	d:sparks(mid, t, { n = 40, seed = 7, color = color, color2 = WHITE, speed = 46 * big, gravity = 16, drag = 2, size = 0.7, long = 4, life = 0.9 })
	d:sparks(mid, t, { n = 30, seed = 9, color = DEEP, color2 = INK, speed = 24, gravity = 60, size = 1.3, life = 1.1, mat = "smooth" })
	if core then
		-- its plates fly apart
		for k = 1, if d.low then 5 else 9 do
			local a, y = k * 2.4, (Ease.rand(k * 3.1) - 0.35) * 2
			local go = V3(sin(a), y * 0.7, -cos(a) * 0.8) * (3 + (26 + 12 * Ease.rand(k)) * t) - V3(0, 24 * t * t, 0)
			local cf = CF(mid + go) * ANG(t * 8 + k, a + t * 6, t * 5)
			d:box(cf, V3(2.7, 2.4, 0.8), CRUST, 1, "smooth")
			d:box(cf * CF(0, 0, 0.36), V3(2.4, 2.1, 0.2), color, 1 - at(t, 0.3, 1.2))
		end
	else
		-- both covers spin away
		for _, s in { -1, 1 } do
			local cf = CF(mid + V3(s * (3 + 38 * t), 6 * t - 26 * t * t, 4 * t)) * ANG(t * 7, s * t * 9, s * t * 5)
			d:box(cf, V3(0.6, 9.8, 7.8), Theme.hex("5B2350"), 1, "cloth")
			d:box(cf * CF(s * 0.4, 0, 0), V3(0.2, 8.6, 6.6), GOLD, 1, "metal")
		end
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
		local color = win.color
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

-- a band of writing around the vessel. Every pour adds two letters to it. In the hush it turns faster and closes in on the ink
local SCRIPT = Theme.hex("9C78FF")
local function writing(self: Show, d: Draw)
	local phase, t, clock = self.phase, self.t, self.clock
	local n = #self.pours
	if d.low or self.book or self.short or n == 0 or (phase ~= "fill" and phase ~= "hush") then
		return
	end
	local close = if phase == "hush" then Ease.inCubic(at(t, 0.1, self.len.hush * 0.8)) else 0
	if close >= 1 then
		return
	end
	local r = lerp(8.6, 3.4, close)
	local y = Set.BookTop + lerp(1.7, 6.4, close)
	local turn = clock * 0.16 + close * close * 3.4
	local since = clock - self.pours[n]
	local flare = math.exp(-since * 5)
	local warm = n / Show.Taps
	local band = SCRIPT:Lerp(WHITE, 0.5 * flare + 0.4 * close)
	d:ring(CF(0, y - 0.95, 0), r - 0.95, 0.12, band, (0.3 + 0.5 * warm) * at(clock - self.pours[1], 0, 0.3))
	d:ring(CF(0, y + 0.95, 0), r + 0.95, 0.12 + 0.2 * flare, band, (0.3 + 0.5 * warm) * at(clock - self.pours[1], 0.1, 0.4))
	for i, when in self.pours do
		for k = 0, 1 do
			local s = clock - when - k * 0.1
			local x = at(s, 0.06, 0.34)
			if x > 0 then
				local a = (i * 2 + k) / (Show.Taps * 2) * 2 * pi + turn
				local hot = math.exp(-math.max(0, s - 0.2) * 4) -- the ink is still wet
				local cf = CF(sin(a) * r, y, cos(a) * r) * ANG(0, a, 0) * ANG(pi / 4, 0, 0)
				Bits.letter(d, cf, i * 2 + k, 1.2 * math.max(0.1, Ease.back(x)) * (1 + 0.6 * hot), SCRIPT:Lerp(WHITE, 0.08 + 0.8 * hot), 0.95)
			end
		end
	end
end

function Show.draw(self: Show, d: Draw)
	local hand, phase, t, len, clock = self.hand, self.phase, self.t, self.len, self.clock
	local color = self:color()
	local work = self.work
	local forge = work ~= nil and (phase == "enter" or Forge.runs(phase)) -- the player is still at work

	-- the split pulls the rings above and below the middle apart
	local gap = 0
	if phase == "split" then
		gap = 11 * Ease.back(at(t, 0.05, len.split * 0.4))
	elseif phase == "pull" then
		gap = 11 * (1 - Ease.smooth(at(t, 0, 0.4)))
	end
	local dusty = if self.book or forge or phase == "enter" or phase == "fill" then 1 elseif phase == "hush" then 0.35 else 0
	for i, ring in self.rings do
		local y = ring.y + (if ring.y > -10 then gap else -gap)
		local cf = CF(0, y, 0) * ANG(0, rad(ring.yaw + self.spin * (if i % 2 == 0 then 1 else -0.8)), 0)
		hand:ring(i, cf, ring.paint)
		if dusty > 0 and y > 4 and y < (if d.low then 24 else 60) then
			evening(self, d, i, cf, dusty)
		end
	end
	-- the torn edges, and a line of light between them
	hand:piece("tearup", if gap > 0.2 then CF(0, -9 + gap, 0) * ANG(0, rad(self.spin), 0) else nil)
	hand:piece("teardown", if gap > 0.2 then CF(0, -9 - gap, 0) * ANG(0, rad(-self.spin * 0.8), 0) else nil)
	if gap > 0.2 then
		local thin = 0.5 + 2.4 * math.exp(-t * 6)
		d:wall(CF(0, -9 - thin / 2, 0), Set.Radius + 8, thin, LIGHT, 0.9, 360, 1)
	end

	-- the Wardens and the great seal. They hold out while the library tears, then the shelves carry them off
	local hall: CFrame? = nil
	if self.book or forge or phase == "enter" or phase == "fill" or phase == "hush" or phase == "split" then
		hall = CF()
	elseif phase == "pull" and rushed(self, t) < 150 then
		hall = CF(0, rushed(self, t) * (if self.bright then -1 else 1), 0)
	end
	hand:piece("hall", hall)
	if hall then
		if due(d, "hall", 0) then
			wards(self, d, hall)
		end
		on(d, "main")
	end

	-- desk
	local drop = 0
	if phase == "split" then
		drop = 95 * Ease.inCubic(at(t, len.split * 0.12, len.split * 0.55))
	end
	local onDesk = self.book or forge or phase == "enter" or phase == "fill" or phase == "hush" or (phase == "split" and drop < 94)
	local desk = CF(0, -drop, 0) * ANG(drop * 0.004, 0, drop * 0.003)
	hand:piece("desk", if onDesk then desk else nil)
	hand:piece("book", if onDesk and not work then desk else nil)
	if work then
		local shake = Forge.tremble(self)
		hand:piece("forge", if onDesk then shake else nil, work.paint)
		hand:piece("hammer", if onDesk then shake * CF(0, Forge.lift(self), 0) elseif phase == "climb" and not self.win.devil then Forge.thrown(t) else nil)
		hand:piece("ledge", Forge.ledge(self))
	end
	if onDesk then
		if due(d, "candles", 1) then
			candles(self, d, desk)
		end
		on(d, "main")
		if not work then
			writing(self, d)
		else
			Forge.draw(self, d, on, due)
		end
		d:motes(CF(0, 1, 0), clock, { n = 30, radius = 26, height = 24, color = PALE, size = 0.22, period = 6, spin = 0.08, alpha = 0.25 + 0.6 * #self.pours / Show.Taps })
	end

	-- vessel, or the black core that a devil leaves in the mould
	local root: CFrame? = nil
	local bones: { [string]: CFrame } = {}
	local glow = 0
	local inkColor: Color3 = DEEP
	local stopper, cover = 5.2, 0
	local strap: CFrame? = CF()
	if self.book then
		root = nil
	elseif forge then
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
		inkColor = self:color(self.win.step)
	elseif phase == "dread" then
		-- the ink turns black, and something in it wakes up
		local beat = Devil.beat(t)
		stopper, cover = 0, 24 + 40 * Ease.smooth(at(t, 1.6, 2)) + 9 * beat
		root = CF(sin(clock * 71) * 0.24 * beat, 7.6 + sin(clock * 2) * 0.2, 0) * ANG(sin(clock * 57) * 0.05 * beat, 0, sin(clock * 67) * 0.06 * beat)
		glow = 1
		inkColor = self:color(self.win.step):Lerp(Devil.Black, Ease.smooth(at(t, 0.3, 1)))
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
	if work then
		hand:piece("core", root)
		if root then
			Forge.core(d, root, glow, inkColor, clock, 0)
		end
	elseif root then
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
	end
	if root and phase == "crack" then
		for k = 1, 3 do
			local s = t - self:crackTime(k)
			if s > 0 then
				crackLines(d, root, k * 5.3, Ease.outCubic(at(s, 0, 0.16)), color)
			end
		end
	end
	hand:vessel(if work then nil else root, bones)
	self.cover = cover

	tomes(self, d)
	if not forge and (phase == "enter" or phase == "fill") then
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
		shafts(d, clock, LIGHT, 0.2 * x, if d.low then 4 else 8, 4)
		ray(d, V3(0, 140, 0), V3(0, 2, 0), 60 * x, 30 * x, PALE, 0.4 * x)
		ray(d, V3(0, 140, 0), V3(0, 8, 0), 26 * x, 11 * x, LIGHT, 0.6 * x)
		ray(d, V3(0, -120, 0), V3(0, 12, 0), 66 * x, 32 * x, EMBER, 0.5 * x)
		ray(d, V3(0, -120, 0), V3(0, 6, 0), 28 * x, 12 * x, FIRE, 0.6 * x)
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
		local r0 = root :: CFrame
		for i = 1, 4 do
			-- one shoots out right after the other
			local from = len.split * 0.3 + i * 0.05
			local hold = Ease.outCubic(at(t, from, from + len.split * 0.22))
			if hold > 0 then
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
			for g, time in self.gate do
				on(d, GATES[(g - 1) % #GATES + 1])
				local s = time - t
				if s > -0.4 and s < 1.1 then
					gate(self, d, 10 + side * (rushed(self, time) - rushed(self, t)) * 0.48, g, at(s, 1.1, 0.7) * (1 - at(s, -0.12, -0.4)))
				end
				if s <= 0 and s > -0.5 then
					local x = -s / 0.5
					d:sparks((root :: CFrame) * V3(0, 5, 0), -s, { n = 18 + g * 5, seed = g, color = self:color(g), color2 = WHITE, speed = 30 + g * 4, gravity = 0, drag = 2.4, size = 0.5, long = 5, life = 0.5 })
					d:ring(CF((root :: CFrame) * V3(0, 5, 0)), 5 + 24 * Ease.outCubic(x), 1.4 * (1 - x) + 0.05, self:color(g):Lerp(WHITE, 0.4), 1 - x)
				end
			end
			-- its tail
			on(d, "main")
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
	elseif not self.book and (phase == "crack" or phase == "dread" or phase == "tear" or phase == "climb" or phase == "gift" or phase == "card") then
		arrived = 1
	end
	local from = (if self.bright then 120 else -120) * (1 - arrived)
	local wing = if arrived > 0 then CF(0, from, 0) else nil
	-- while a devil comes there is no light in it, and from its roar on there is only the devil's
	local dark = self.fallen and climbed(self) < len.climb * 0.62
	hand:piece("bright", if self.bright then wing else nil)
	hand:piece("burning", if self.bright then nil else wing, if dark then unlit(self) elseif self.fallen then self.win.paint else nil)
	hand:piece("altar", if arrived > 0 then CF(0, -70 * (1 - Ease.back(arrived)) , 0) else nil, if dark then unlit(self) else wingName(self))
	if arrived > 0 then
		local lit = arrived
		if phase == "dread" then
			lit = if self.fallen then 0 else 1 - at(t, 0.4, 1.1)
		elseif phase == "tear" then
			lit = 0
		elseif self.fallen then
			-- a moment after everything else, so that not all of it appears in the same frame
			lit = at(climbed(self), len.climb * 0.62 + 0.08, len.climb * 0.62 + 0.58)
		end
		if lit > 0.02 then
			if due(d, "air", 1) then
				clouds(self, d, lit)
				if phase ~= "land" then
					local far = if self.fallen then at(lit, 0.25, 1) else lit
					ends(self, d, if self.bright then far else 0, if self.bright then 0 else far)
				end
			end
			on(d, "main")
		end
	end
	if self.win.devil then
		self:devil(d, root)
	end

	-- the climb
	if self.win.devil then
		return
	end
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
		if work and not self.book then
			-- thrown out of the burst as a black shape: it leaps up, comes down hard and stands
			local x = at(s, 0, Forge.Leap)
			up = 1
			colour = Ease.outCubic(at(s, rise, rise + 0.22))
			body = CF(0, Set.BookTop + 0.02 - self.win.tall * 0.45 * (1 - x) ^ 2 + 5.4 * bump(x) * (1 - 0.35 * x), 1.4 * (1 - x)) * ANG(0.3 * bump(x), (1 - Ease.outCubic(x)) * -2.6, 0)
		end
		if work and not self.book then
			on(d, "loose")
			blot(d, at(s, 0.06, 0.2), clock, color, 1, wide, DEEP)
			Forge.wreck(self, d, s, color)
			local land = s - Forge.Leap
			if land > 0 and land < 0.6 then
				local y = at(land, 0, 0.4)
				d:ring(CF(0, Set.BookTop + 0.35, 0), wide * 0.7 + 15 * Ease.outQuint(y), 1.8 * (1 - y) + 0.05, color:Lerp(WHITE, 0.5), 1 - y)
				d:sparks(CF(0, Set.BookTop + 0.4, 0), land, { n = 20, seed = 15, color = PAGE, color2 = OLD, speed = 22, spread = 1.1, gravity = 26, size = 0.9, life = 0.7, kind = "box", mat = "smooth" })
				if land < 0.1 then
					d:emit("dust", CF(0, Set.BookTop + 0.4, 0), V3(wide, 0.3, wide), 1.1, 1)
				end
			end
		elseif self.book then
			blot(d, 1, clock, self.win.tone.glow, 1, wide, self.win.tone.deep:Lerp(INK, 0.35))
			on(d, "loose")
			wake(self, d, s, color)
		else
			blot(d, at(s, 0.2, 0.55), clock, color, 0.25 + 0.75 * up, wide, DEEP)
			on(d, "loose")
			burst(self, d, s, CF(0, 7.6, 0), color)
		end
		if s < len.climb + 1.2 then
			storm(self, d, at(s, 0.06, len.climb + 1.2), up)
		end
		on(d, "main")
		halo(self, d, at(s, rise, rise + 0.5), color)
		on(d, "loose")
		if colour > 0 and colour < 1 and not work then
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
		on(d, "arrive")
		if s > rise and phase ~= "list" then
			local tone = self.win.tone
			Arrive.draw(self.win.element, d, {
				s = s - rise, clock = clock, y = Set.BookTop + 0.1, r = wide, top = foot(self) - Set.BookTop + self.win.tall,
				main = tone.main, light = tone.light, deep = tone.deep, glow = tone.glow, calm = self.calm,
			})
		end
		-- a slow rain of lights for the rare ones
		on(d, "main")
		if s > rise and self.win.order >= 4 then
			d:motes(CF(0, Set.BookTop, 0), clock, { n = 10 + self.win.order * 5, radius = wide * 1.5, height = self.win.tall * 1.7, color = color, size = 0.24, period = 3, spin = 0.5, alpha = at(s, rise, rise + 0.8), seed = 4 })
		end
		local g = grim(self)
		d:light(V3(-9, Set.BookTop + self.win.tall * (1 - 0.3 * g) + 5 * (1 - 0.7 * g), -13), WHITE:Lerp(color, 0.25), 34, ((if self.bright then 1.6 else 2.3) + 1.6 * g) * at(s, 0.3, rise))
		hand:creature(body, colour, colour, if work and colour < 1 then SHAPE else nil)
	else
		hand:creature(nil, 0, 0)
	end
end

-- everything that only a devil does
function Show.devil(self: Show, d: Draw, vessel: CFrame?)
	local hand, phase, t, len, clock, color = self.hand, self.phase, self.t, self.len, self.clock, self:color()
	local look = self.win.look :: Ranks.Look
	if phase == "dread" and vessel then
		Devil.eyes(d, t, clock, look, 1)
		Devil.stare(d, if self.work then vessel * CF(0, 0, -0.35) else vessel, t, clock, look)
		if not self.work then
			-- the flame painted inside the cover goes out, and comes back in its colour
			local lid = vessel * CF(1.8, 5.4, 4.1) * ANG(0, rad(-13 - self.cover), 0)
			local own = Devil.Black:Lerp(color, 0.25 + 0.75 * at(t, 1.6, 1.9))
			for i, f in { { 0, 0, 5.5, 2.7 }, { -1.1, -0.8, 3.7, 1.8 }, { 1.2, -0.6, 4.1, 1.8 } } do
				d:ball(lid * CF(0.76, f[2], f[1] - 3.9), V3(0.3, f[3], f[4]), own, at(t, 0.5, 1))
			end
		end
		Devil.pulse(d, (vessel * CF(0, 5.3, 0)).Position, t, look)
	end
	local z = 9 + math.min(self.win.wide, 4) * 0.5
	on(d, "loose")
	if phase == "tear" then
		Devil.eyes(d, 9, clock, look, 1 - at(t, 0, 0.3))
		Devil.crush(d, V3(0, 12.9, 0), t, look)
		if t > Devil.Crack then
			local open = Ease.outCubic(at(t, Devil.Crack, Devil.Crack + 0.24))
			local pull = at(t, Devil.Rip, len.tear - 0.2)
			local strain = 0.6 * at(t, Devil.Grip, Devil.Rip)
			local wide = 0.12 + strain + 8.2 * Ease.back(Ease.smooth(pull))
			local edge = Devil.edge(d.low, open, wide, z, clock)
			Devil.tear(d, edge, wide, clock, look, 0)
			Devil.hands(d, edge, at(t, Devil.Grip - 0.1, Devil.Grip + 0.24), clock, look)
			Devil.lurk(d, V3(0, 23, z - 0.7), Ease.back(at(t, 1.42, 1.56)), 1.5, look)
			d:sparks(V3(0, 16, z - 1), t - Devil.Crack, { n = 26, seed = 41, color = color, color2 = look.hot, speed = 44, gravity = 10, drag = 2, size = 0.3, long = 5, life = 0.8 })
			if t < Devil.Crack + 0.12 then
				d:emit("burst", CF(0, 16, z - 1), V3(2, 20, 1), 1.8, 1, Devil.tone(look).pour)
			end
			d:sparks(V3(0, 16, z - 1), t - Devil.Rip, { n = 24, seed = 43, color = look.page, color2 = look.old, speed = 34, gravity = 14, drag = 1, size = 1.4, life = 1.4, kind = "box", mat = "smooth" })
			d:light(V3(0, 14, z - 7), look.haze, 44, 2.6 * open)
		end
	end
	if phase ~= "climb" and phase ~= "gift" and phase ~= "card" and phase ~= "list" then
		hand:creature(nil, 0, 0)
		hand:gift(nil, 0, 0)
		return
	end

	-- out of the hole, over the vessel's place, down on the page
	local s, rise = climbed(self), len.climb * 0.62
	local fly = at(s, Devil.Jump, Devil.Slam)
	local ground = Set.BookTop + 0.02
	local body = CF(0, ground, 0)
	if fly < 1 then
		body = CF(0, lerp(6, ground, fly * fly) + 7 * bump(fly) * (1 - fly * 0.4), lerp(z + self.win.wide + 3, 0, fly)) * ANG(lerp(-0.5, 0.25, fly), 0, 0)
	elseif s < rise then
		-- it lands low and slowly straightens
		body *= ANG(0.16 * (1 - Ease.smooth(at(s, Devil.Slam, rise))), 0, 0)
	end
	local colour = Ease.smooth(at(s, rise, rise + 0.3))
	-- on a weak phone, what floats around the devil comes after the roar, and rests while its grimoire has the picture
	local power = if not d.low then colour elseif phase == "gift" then 0 else Ease.smooth(at(s, rise + 0.55, rise + 0.85))
	hand:creature(if s > Devil.Jump * 0.5 then body else nil, colour, power, Devil.Black)

	-- the hole closes behind it and becomes the black sun
	local shut = Ease.inCubic(at(s, rise - 0.22, rise + 0.05))
	if shut < 1 then
		local wide = (8.5 + 0.4 * sin(clock * 3)) * (1 - shut)
		local edge = Devil.edge(d.low, 1, wide, z, clock)
		Devil.tear(d, edge, wide, clock, look, Ease.smooth(at(s, 0.5, Devil.Slam + 0.15)))
		if s < Devil.Slam then
			Devil.hands(d, edge, 1 - at(s, Devil.Jump, Devil.Jump + 0.3), clock, look)
			Devil.lurk(d, V3(0, 23, z - 0.7), 1 - at(s, 0, Devil.Jump), 1.5, look)
		end
		d:light(V3(0, 14, z - 5), look.haze, 44, 2.2 * (1 - shut))
	end
	if s < Devil.Slam + 1.6 then
		on(d, "ground")
		Devil.ground(d, s - Devil.Slam, clock, look, self.calm)
	elseif due(d, "ground", 0) then
		Devil.ground(d, s - Devil.Slam, clock, look, self.calm)
	end
	local size = room(self)
	local top = foot(self)
	-- it is there a moment before the roar, inside the closing hole
	if due(d, "sun", 1) then
		Devil.sun(d, V3(0, top + self.win.tall * 0.62, 9 + size * 0.5), size * 0.98 + 1.5, clock, at(s, rise - 0.12, rise + 0.36), look)
	end
	on(d, "main")
	if s > rise then
		local q = s - rise
		if q < 1.2 then
			-- the roar
			on(d, "loose")
			local mid = V3(0, top + self.win.tall * 0.6, -1)
			for k = 0, 3 do
				local x = at(q, k * 0.11, 0.5 + k * 0.14)
				if x > 0 then
					d:ring(CF(mid) * ANG(pi / 2, 0, 0), 7 + 35 * Ease.outCubic(x), 1.7 * (1 - x) + 0.05, if k % 2 == 0 then color else self.win.tone.light, 1 - x)
				end
			end
			-- the light of one of ink is white: behind its back it makes a black shape of it, in front it would hide it
			local far = if look.ink then V3(0, 0, 6 + self.win.wide * 0.5) else V3(0, 0, 0)
			shine(d, mid + far, 12 + 30 * q, look.hot, 0.8 * (1 - at(q, 0, 0.45)))
			if q < 0.14 then
				d:emit("burst", CF(mid + far), V3(8, 8, 4), 2.6, 1.6, Devil.tone(look).pour)
				d:emit("fireball", CF(V3(0, top + 0.5, 2) + far), V3(12, 0.6, 6), 1.5, 0.8, Devil.tone(look).core)
			end
			-- and what flies away from there flies to the sides and back, never through its legs at the camera
			d:sparks(mid + far, q, {
				n = 34, seed = 47, color = color, color2 = look.hot, speed = 52, gravity = 8, drag = 1.6, size = 0.34, long = 6, life = 1,
				up = if look.ink then V3(0, 0.3, 1) else nil, spread = if look.ink then 0.5 else nil,
			})
		end
		on(d, "arrive")
		local after = if d.low then 0.45 else 0 -- a weak phone gets it when the sun has stopped growing
		if phase ~= "list" and q > after then
			Devil.air(d, { s = q - after, clock = clock, y = Set.BookTop + 0.1, r = math.clamp(self.win.wide * 1.05, 3.4, 8), top = top - Set.BookTop + self.win.tall, calm = self.calm }, look)
		end
		on(d, "main")
		d:motes(CF(0, Set.BookTop, 0), clock, { n = 22, radius = size * 1.4, height = self.win.tall * 1.9, color = color, size = 0.3, period = 2.6, spin = 0.5, alpha = at(q, 0, 0.8), seed = 4 })
		local more = if look.ink then 1.8 else 1 -- black clothes on a black body need more light
		d:light(V3(-9, top + self.win.tall + 5, -13), WHITE:Lerp(color, 0.25), 34, 2.5 * more)
		d:light(V3(8, top + 3, -10), look.haze, 30, 1.6 * more)
	else
		-- only a rim of light while it is a shape
		d:light(V3(0, top + self.win.tall * 0.8, 6), look.haze, 24, 1.8)
	end

	-- its grimoire
	local gift = self.gift
	if gift and phase ~= "climb" and not (phase == "list") then
		local g = if phase == "gift" then t else 9
		local now = giftNow(self)
		local shade = self.win.tone -- the light around it is the one of the devil it belongs to
		local full = Ease.smooth(at(g, Devil.Open, Devil.Open + 0.3))
		on(d, "loose")
		Devil.chains(d, now.Position, g, clock, gift.tall * 0.42, look)
		on(d, "main")
		local q = g - Devil.Open
		if q > 0 then
			-- its own light behind it
			local back = now * CF(0, 0, 1.6) * ANG(pi / 2, 0, 0)
			local r = gift.tall * 0.62 * Ease.back(at(q, 0, 0.4))
			d:disc(back, r, shade.main, 0.3)
			d:ring(back, r, 0.26, shade.light, 1)
			d:ring(back * ANG(0, clock * 0.8, 0), r * 1.16, 0.14, shade.main, 1, 280)
			if q < 1 then
				local x = at(q, 0, 0.5)
				d:ring(back, r + 12 * Ease.outCubic(x), 1.2 * (1 - x) + 0.04, shade.light, 1 - x)
				d:sparks(now, q, { n = 36, seed = 51, color = shade.main, color2 = shade.light, speed = 26, gravity = 8, drag = 1.8, size = 0.4, long = 3, life = 0.9 })
			end
		end
		-- it can be seen in its chains already
		d:light(now.Position + V3(0, 1, -5), shade.light, 20, (0.6 + 0.6 * full) * at(g, 0, 0.4))
		hand:gift(now, full, full)
	else
		hand:gift(nil, 0, 0)
	end
end

return Show
