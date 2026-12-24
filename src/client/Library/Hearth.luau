--!strict
-- The open forge: what the player's hand does before the fire is lit. Pieces of loot lie on a stone ledge along the front
-- edge. One hangs under the finger, falls into a bowl, hisses and sinks into the metal there. While the gold button is held
-- all five run over into the mould and the stone begins to strain; let go, and they run back.
-- Which piece goes where, and what it brings, is decided by the screens (Library.forge in init.luau). Here it only has
-- weight, heat and sound.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Bits = require(script.Parent.Bits)
local Set = require(script.Parent.Set)

local Ease = Kit.Ease
type Draw = Kit.Draw

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, exp = math.sin, math.cos, math.pi, math.exp
local at, lerp, bump = Ease.at, Ease.lerp, Ease.bump
local WHITE, INK, PALE = Theme.Color.white, Theme.Color.ink, Theme.Color.goldPale
local SPARK, BLACK = Theme.hex("FFD98A"), Color3.new()

local Hearth = {}

Hearth.Drop = 0.12 -- seconds from the finger into a bowl: it falls hard
Hearth.Throw = 0.24 -- from the ledge into a bowl, after a tap
Hearth.Back = 0.2 -- and back to the ledge
Hearth.High = 7.4 -- how high a piece hangs under the finger
-- white steam, thrown out of the metal
Hearth.Steam = { Theme.hex("F4EFE6"), Theme.hex("C9C3BC"), Theme.hex("8D8983") }

type Slot = { thing: Bits.Loot, n: number, at: number }
type Bowl = { thing: Bits.Loot, worth: number, at: number }
type Hand = { thing: Bits.Loot, worth: number, p: Vector3, v: Vector3, want: Vector3, at: number }
type Flight = { thing: Bits.Loot, worth: number, from: Vector3, to: Vector3, at: number, time: number, high: number, bowl: number? }
export type Open = {
	shelf: { [number]: Slot },
	bowls: { [number]: Bowl },
	links: { [number]: number }, -- since when the groove after bowl i glows
	hand: Hand?,
	air: { Flight },
	near: number?, woke: number, -- the bowl under the finger
	hold: number, -- how far the gold button is held down, 0 to 1
	strain: number, -- and how far metal and stone have followed
	run: number, -- how many bowls have run over
	hits: { { at: number, bowl: number, worth: number, light: Color3 } },
	loud: boolean, -- the stone is groaning
}

function Hearth.new(): Open
	return { shelf = {}, bowls = {}, links = {}, hand = nil, air = {}, near = nil, woke = 0, hold = 0, strain = 0, run = 0, hits = {}, loud = false }
end

-- where a piece lies
local function lying(n: number): Vector3
	return Set.slot(n) + V3(0, 1.15, 0)
end
local function sunk(i: number): Vector3
	return Set.bowl(i) + V3(0, 0.95, 0)
end

-- how much of bowl i has run into the mould, 0 to 1. One after the other, from the left
function Hearth.gone(o: Open, i: number): number
	return at(o.strain, (i - 1) * 0.15, (i - 1) * 0.15 + 0.38)
end
-- how full that makes the mould
function Hearth.full(o: Open, bowls: number?): number
	local sum, n = 0, bowls or 5
	for i = 1, n do
		sum += if o.bowls[i] then Ease.smooth(at(Hearth.gone(o, i), 0.35, 1)) else 0
	end
	return sum / n
end

-- ───────────────────────── what the screens ask for ─────────────────────────
function Hearth.lift(self: any, thing: Bits.Loot, worth: number, from: Vector3)
	local o: Open = self.work.open
	o.hand = { thing = thing, worth = worth, p = from, v = Vector3.zero, want = from + V3(0, 1, 0), at = self.clock }
end

-- several that are sent in the same moment fly one behind the other
local function send(self: any, thing: Bits.Loot, worth: number, from: Vector3, to: Vector3, time: number, high: number, bowl: number?): number
	local wait = 0
	for _, f in self.work.open.air do
		if bowl and f.bowl and f.at >= self.clock then
			wait = math.max(wait, f.at - self.clock + 0.07)
		end
	end
	table.insert(self.work.open.air, { thing = thing, worth = worth, from = from, to = to, at = self.clock + wait, time = time, high = high, bowl = bowl })
	return wait + time
end
-- where the ledge has this kind of piece, or the middle of it
local function home(o: Open, thing: Bits.Loot): Vector3
	for n, slot in o.shelf do
		if slot.thing.id == thing.id then
			return lying(n)
		end
	end
	return (lying(3) + lying(4)) / 2
end

-- puts a piece into a bowl or takes it out again (thing = nil). Returns the seconds until it hits
function Hearth.lay(self: any, i: number, thing: Bits.Loot?, worth: number): number
	local o: Open = self.work.open
	for k = #o.air, 1, -1 do
		if o.air[k].bowl == i then
			table.remove(o.air, k)
		end
	end
	local old = o.bowls[i]
	if old and (not thing or old.thing.id ~= thing.id) then
		o.bowls[i] = nil
		send(self, old.thing, 0, sunk(i), home(o, old.thing), Hearth.Back, 4, nil)
	end
	if thing and not o.bowls[i] then
		return send(self, thing, worth, home(o, thing), sunk(i), Hearth.Throw, 5, i)
	end
	return 0
end

-- lets go of what is under the finger: into a bowl, or back to the ledge
function Hearth.drop(self: any, i: number?): number
	local o: Open = self.work.open
	local held = o.hand
	o.hand, o.near = nil, nil
	if not held then
		return 0
	elseif i then
		o.bowls[i] = nil
		return send(self, held.thing, held.worth, held.p, sunk(i), Hearth.Drop, 0, i)
	end
	return send(self, held.thing, 0, held.p, home(o, held.thing), Hearth.Back, 1.5, nil)
end

function Hearth.near(self: any, i: number?)
	local o: Open = self.work.open
	if o.near ~= i then
		o.near, o.woke = i, self.clock
	end
end

-- ───────────────────────── the clock ─────────────────────────
local function land(self: any, f: Flight)
	local o: Open, hand, i = self.work.open, self.hand, f.bowl :: number
	o.bowls[i] = { thing = f.thing, worth = f.worth, at = self.clock }
	table.insert(o.hits, { at = self.clock, bowl = i, worth = f.worth, light = f.thing.light })
	if #o.hits > 3 then
		table.remove(o.hits, 1)
	end
	hand:cue("sound", "forge.sizzle", 1.1 - 0.25 * f.worth)
	hand:cue("sound", "any.thud", 0.9 - 0.2 * f.worth)
	hand:cue("shake", 0.2 + 0.4 * f.worth)
end

function Hearth.update(self: any, dt: number)
	local o: Open, hand, clock = self.work.open, self.hand, self.clock
	self.work.low += (self.work.want - self.work.low) * math.min(1, dt * 7)
	-- pulled hard and stopped hard, so that it only lags a little behind the finger. An open bowl pulls it, too
	local held = o.hand
	if held then
		local want = if o.near then held.want:Lerp(Set.bowl(o.near) + V3(0, 3, 0), 0.65) else held.want
		local n = math.max(1, math.ceil(dt * 120))
		for _ = 1, n do
			held.v += ((want - held.p) * 700 - held.v * 45) * (dt / n)
			held.p += held.v * (dt / n)
		end
	end
	for k = #o.air, 1, -1 do
		local f = o.air[k]
		if clock >= f.at + f.time then
			table.remove(o.air, k)
			if f.bowl then
				land(self, f)
			end
		end
	end
	-- the gold button
	o.strain = if o.hold > o.strain then math.min(o.hold, o.strain + dt * 7) else math.max(o.hold, o.strain - dt * 3.4)
	local run = 0
	for i = 1, 5 do
		run += if o.bowls[i] and Hearth.gone(o, i) > 0.3 then 1 else 0
	end
	if run > o.run then
		hand:cue("sound", "forge.sizzle", 0.9 + 0.07 * run)
		hand:cue("sound", "library.pour", 0.75 + 0.07 * run)
		hand:cue("shake", 0.1 + 0.06 * run)
	end
	o.run = run
	local loud = o.strain > 0.02
	if loud ~= o.loud then
		o.loud = loud
		if loud then
			hand:cue("loop", "forge.strain", 20)
		else
			hand:cue("quiet", "forge.strain")
		end
	end
end

-- ───────────────────────── drawing ─────────────────────────
-- metal that leaps from one place to another: head and tail run along the arc
local function pour(d: Draw, from: Vector3, to: Vector3, high: number, x: number, wide: number, color: Color3)
	local head, tail = Ease.outQuad(at(x, 0, 0.45)), Ease.inQuad(at(x, 0.5, 1))
	if head - tail < 0.02 then
		return
	end
	local n = if d.low then 4 else 7
	local points = {}
	for k = 0, n do
		local f = lerp(tail, head, k / n)
		points[k + 1] = from:Lerp(to, f) + V3(0, high * bump(f), 0)
	end
	d:path(points, wide * 0.6, wide, color, 1, 1)
	d:ball(points[n + 1], wide * 1.3, color:Lerp(WHITE, 0.5), 1)
end

-- how low the ground is under a place, for the shadow
local function ground(p: Vector3): number
	return if V3(p.X, 0, p.Z).Magnitude < 9.6 then 2.7 elseif math.abs(p.Z - Set.slot(1).Z) < 1.9 and math.abs(p.X) < 10.4 then 2.6 else 0.16
end

function Hearth.draw(self: any, d: Draw)
	local w, clock = self.work, self.clock
	local o: Open, tone = w.open, w.tone
	local dim = 1 - 0.75 * o.strain
	-- what lies on the ledge
	for n, slot in o.shelf do
		local p = lying(n)
		local many = slot.n > 0
		local size = 0.92 * Ease.back(at(clock - slot.at, 0, 0.22))
		if size > 0.05 then
			local cf = CF(p + V3(0, if many then 0.07 * sin(clock * 1.7 + n) else -0.25, 0)) * ANG(0, if many then clock * 0.55 + n else 0.4, 0)
			if many then
				Bits.loot(d, cf, size, slot.thing, clock + n, 0.05)
				Bits.glow(d, p, 2, slot.thing.light, 0.2 * dim)
			else
				Bits.shade(d, cf, size, slot.thing, clock + n)
			end
		end
	end
	-- the grooves between two bowls that belong together
	for i, since in o.links do
		local x = Ease.outCubic(at(clock - since, 0, 0.3))
		local points = Set.groove(i)
		local n = #points
		local shown = {}
		for k, p in points do
			if (k - 1) / (n - 1) <= x + 0.001 then
				table.insert(shown, p)
			end
		end
		if #shown > 1 then
			-- it runs dry when everything pours into the mould
			local beat, wet = 0.8 + 0.2 * sin(clock * 4 + i), 1 - Ease.smooth(at(o.strain, 0.45, 0.95))
			if wet > 0.02 then
				d:path(shown, 0.5 * wet, 0.5 * wet, tone.light:Lerp(WHITE, 0.2), 1, 1)
				Bits.glow(d, points[math.ceil(n / 2)], if i < 5 then 1.9 else 1.2, tone.glow, 0.4 * beat * wet)
				-- a bead that runs along it
				if x >= 1 then
					local f = (clock * 7 + i * 3) % (n - 1)
					local k = math.floor(f)
					d:ball(points[k + 1]:Lerp(points[k + 2], f - k), 0.7 * wet, WHITE, 0.95)
				end
			end
		end
	end
	for i = 1, 5 do
		local b, bowl = o.bowls[i], Set.bowl(i)
		local awake = if o.near == i then Ease.back(at(clock, o.woke, o.woke + 0.13)) else 0
		if awake > 0 then
			d:ring(CF(bowl + V3(0, 0.8, 0)), 1.72 + 0.12 * sin(clock * 12), 0.24, PALE, awake)
			Bits.glow(d, bowl + V3(0, 1, 0), 3.4, PALE, 0.55 * awake)
		end
		if b then
			local since, gone = clock - b.at, Hearth.gone(o, i)
			local hot = exp(-since * 4)
			local metal = b.thing.light:Lerp(tone.main, 0.4):Lerp(WHITE, 0.4 * hot)
			local left = 1 - Ease.smooth(at(gone, 0.1, 0.75))
			if left > 0.03 then
				-- the metal it lies in, and the piece itself, sunk to its waist and glowing
				d:post(CF(bowl + V3(0, 0.22, 0)), 2.25 * math.sqrt(left), 0.24, metal, 1, "neon")
				local hop = 0.7 * bump(at(since, 0, 0.2)) + 0.05 * sin(clock * 2.1 + i)
				Bits.loot(d, CF(bowl + V3(0, 0.9 + hop - 1.1 * (1 - left), 0)) * ANG(0.16 * sin(clock * 1.3 + i), clock * 0.5 + i * 1.3, 0.12), 0.8 * (0.35 + 0.65 * left), b.thing, clock + i, math.min(1, 0.16 + 0.7 * hot + (1 - left)))
				Bits.glow(d, bowl + V3(0, 0.8, 0), 2.2, b.thing.light, (0.26 + 0.3 * hot) * left)
			end
			-- bubbles, and steam that never quite stops
			if left > 0.3 and not d.low then
				for k = 1, 2 do
					local x = (clock * 1.7 + i * 0.37 + k * 0.5) % 1
					local a = i * 2.1 + k * 2.6 + math.floor(clock * 1.7 + i * 0.37 + k * 0.5) * 1.9
					d:ball(bowl + V3(sin(a) * 0.8, 0.36, cos(a) * 0.8), 0.42 * x, metal:Lerp(WHITE, 0.3), 1)
				end
			end
			if gone > 0 and gone < 1 then
				pour(d, bowl + V3(0, 0.4, 0), V3(0, 4.6, 0), 3, gone, 0.75, metal:Lerp(WHITE, 0.35))
			end
			if since < 0.5 then
				d:emit("soot", CF(bowl + V3(0, 0.7, 0)), V3(1.2, 0.2, 1.2), 0.55, 9 * (1 - at(since, 0.1, 0.5)), Hearth.Steam)
			elseif gone < 0.9 then
				d:emit("soot", CF(bowl + V3(0, 0.7, 0)), V3(1.2, 0.2, 1.2), 0.32, 0.55, Hearth.Steam)
			end
		end
	end
	-- a piece has just hit its bowl
	for _, hit in o.hits do
		local since, bowl = clock - hit.at, Set.bowl(hit.bowl)
		if since < 0.7 then
			d:sparks(bowl + V3(0, 0.5, 0), since, { n = 12 + math.floor(16 * hit.worth), seed = hit.bowl * 7, color = SPARK, color2 = hit.light, speed = 13 + 14 * hit.worth, spread = 0.5, gravity = 34, size = 0.26, long = 5, life = 0.65, from = 0.8 })
			local x = at(since, 0, 0.3)
			d:ring(CF(bowl + V3(0, 0.55, 0)), 1.2 + (2.6 + 3 * hit.worth) * Ease.outCubic(x), 0.55 * (1 - x) + 0.04, hit.light:Lerp(WHITE, 0.4), 1 - x)
			d:light(bowl + V3(0, 2.4, -1), hit.light, 20, 1.3 * exp(-since * 7))
		end
	end
	-- what is on its way
	for _, f in o.air do
		if clock < f.at then
			continue
		end
		local x = at(clock, f.at, f.at + f.time)
		local y = if f.high == 0 then Ease.inQuad(x) else x
		local p = f.from:Lerp(f.to, y) + V3(0, f.high * bump(x), 0)
		local e = math.max(0, x - 0.35)
		local back = f.from:Lerp(f.to, if f.high == 0 then e * e else e) + V3(0, f.high * bump(e), 0)
		Bits.loot(d, CF(p) * ANG(x * 5, clock * 2, x * 2), 0.95, f.thing, clock, 0.15)
		if (p - back).Magnitude > 0.2 then
			d:path({ back, back:Lerp(p, 0.5), p }, 0.05, 0.5, f.thing.light, 0, 0.6)
		end
	end
	-- and what hangs under the finger, with its shadow on the stone
	local held = o.hand
	if held then
		local up = Ease.back(at(clock - held.at, 0, 0.14))
		local v = held.v
		local swing = ANG(math.clamp(v.Z * 0.014, -0.6, 0.6), 0, math.clamp(-v.X * 0.014, -0.6, 0.6))
		local under = ground(held.p)
		d:disc(CF(held.p.X * 0.97, under + 0.06, held.p.Z + 0.5), 1.35, BLACK, 0.45 * up)
		Bits.loot(d, CF(held.p) * swing * ANG(0, clock * 0.9, 0), 0.92 + 0.34 * up, held.thing, clock, if o.near then 0.3 else 0.1)
		Bits.glow(d, held.p, 3, held.thing.light, 0.34)
		d:light(held.p + V3(0, 0.6, -1.4), held.thing.light, 14, 0.9)
	end
	if o.strain > 0.05 then
		-- the mould drinks the light of everything around it
		local x = o.strain
		local n = if d.low then 6 else 14
		for i = 1, n do
			local s = (clock * 1.7 + Ease.rand(i * 2.7)) % 1
			local a = Ease.rand(i * 3.9) * 2 * pi
			local far = 13 * (1 - s) ^ 2 + 2.6
			local y = 5 + 5 * Ease.rand(i * 6.1) * (1 - s)
			d:beam(V3(sin(a) * far, y, cos(a) * far), V3(sin(a) * (far + 2.4 * (1 - s) + 0.3), y + (1 - s), cos(a) * (far + 2.4 * (1 - s) + 0.3)), 0.12, tone.light:Lerp(INK, 0.1), bump(s) * x)
		end
	end
end

return Hearth
