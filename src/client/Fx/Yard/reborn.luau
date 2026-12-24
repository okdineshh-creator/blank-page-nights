--!strict
-- A rebirth: the ink runs out of the robe, blank pages drink it and close around the player like a bud. It bursts, and
-- golden quills open behind the back, one for every rebirth since the last chapter. The fifth opens a new chapter: a giant
-- grimoire rises behind the player and the quills write into it, see Tome. Controllers/Reborn moves the camera.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local Rules = require(ReplicatedStorage.Shared.Rules.Chapters)
local S = require(script.Parent.Parent.Common.Shapes)
local Tome = require(script.Parent.Tome)

local Ease = Kit.Ease
local rand, along = Ease.rand, DrawModule.along
local UP = S.UP
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

local BURST, QUILL, WRITE = Rules.reborn.burst, Rules.reborn.quill, Rules.reborn.write
local GOLD, PALE, DEEP = S.gold, Color3.fromHex("FFE3A0"), Color3.fromHex("9A6A1E")
local PAPER, SHADE = Color3.fromHex("FBF4E2"), Color3.fromHex("E6DABC")

-- the bud: rows of pages, each { how many, height of their middle, distance, lean inward in degrees, how tall }
local ROWS = { { 6, 1.2, 2.1, -16, 2.8 }, { 7, 3.3, 2.5, 4, 2.8 }, { 5, 5.3, 1.65, 40, 2.8 } }
-- where the quills stand, in degrees from straight up. The first rebirth gets the one in the middle
local FAN = { 0, -42, 42, -82, 82 }

local function around(a: number, r: number, y: number?): Vector3
	return Vector3.new(math.cos(a) * r, y or 0, math.sin(a) * r)
end

local function flat(at: Vector3, lift: number?): CFrame
	return CFrame.new(at + Vector3.new(0, lift or 0.12, 0))
end

-- What the old power leaves behind: a pool under the feet, and drops that run down into it.
local function drain(d: Draw, c: S.Cast, ground: Vector3, floor: Vector3, t: number)
	local pool = Ease.outQuint(Ease.at(t, 0, 0.7)) * (1 - Ease.smooth(Ease.at(t, 1, 1.75)))
	S.blot(d, ground, 4.2 * pool, S.ink, 1, c.seed, 9)
	S.blot(d, ground + UP * 0.05, 2.4 * pool, c.color.deep, 1, c.seed + 4, 7)
	for i = 1, if d.low then 6 else 12 do
		local x = Ease.at(t, 0.04 * i, 0.4 + 0.045 * i)
		if x > 0 and x < 1 then
			local p = floor + around(i * 2.4, 1.1 + 0.9 * x, 4.6 * (1 - x * x))
			S.drop(d, c, along(p, UP), 0.5, 1.5, S.ink, c.color.deep, c.color.main, 1)
		end
	end
end

-- One blank page with a gold edge, the same from both sides. shine: how much of the light inside comes through the paper.
local function page(d: Draw, cf: CFrame, wide: number, tall: number, shine: number)
	d:box(cf, Vector3.new(wide, tall, 0.14), PAPER, 1, "smooth")
	d:box(cf, Vector3.new(wide + 0.2, tall + 0.2, 0.08), GOLD, 1, "smooth")
	if shine > 0 then
		d:box(cf, Vector3.new(wide * 0.8, tall * 0.86, 0.17), PALE, shine * 0.7)
	else
		d:box(cf, Vector3.new(wide * 0.82, tall * 0.88, 0.16), SHADE, 0.4, "smooth")
	end
end

-- The pages rise out of the pool, circle the player faster and faster, close, hold their breath and burst.
local function bud(d: Draw, floor: Vector3, t: number)
	local late = t - BURST
	local breath = Ease.inQuad(Ease.at(t, 1.75, BURST))
	local shine = if late > 0 then 0 else 0.3 * Ease.at(t, 0.8, 1.7) + 0.7 * breath
	local turn = 2.6 * Ease.outQuad(Ease.at(t, 0.3, BURST))
	local k = 0
	for row, r in ROWS do
		local n = if d.low then math.ceil(r[1] * 0.7) else r[1]
		local wide = TAU * r[3] / n * 1.16
		for i = 1, n do
			k += 1
			local x = Ease.smooth(Ease.at(t, 0.25 + 0.035 * k, 1.05 + 0.035 * k))
			local a = (i + row * 0.5) / n * TAU + turn - (1 - x) * 4.6
			local far, high = r[3] * (1 - 0.12 * breath) + 2.6 * (1 - x), r[2] * x + 1.2 * Ease.bump(x)
			local size, tip = math.min(1, x * 4), math.rad(r[4])
			local spin = CFrame.new()
			if late > 0 then
				local s = k * 1.7
				far += (5 + 5 * rand(s)) * (1 - math.exp(-3.6 * late))
				high += (6 + 6 * rand(s + 1)) * late - 7 * late * late
				size = 1 - Ease.inQuad(Ease.at(late, 0.15, 0.7 + 0.35 * rand(s + 2)))
				spin = CFrame.Angles(late * 5 * (rand(s + 3) - 0.5), late * 7 * (rand(s + 4) - 0.5), late * 4)
			end
			if size > 0.03 and x > 0 then
				local p = floor + around(a, far, high)
				local out = around(a, 1)
				page(d, CFrame.lookAt(p, p + out) * CFrame.Angles(tip * x + (1 - x) * 1.3, 0, 0) * spin, wide * size, r[5] * size, shine)
			end
		end
	end
	local heart = Ease.at(t, 1.3, BURST) * (1 - Ease.at(late, 0, 0.12))
	if heart > 0 then -- the light inside shows through the seams
		d:ball(floor + UP * 3.1, Vector3.new(3.3, 5.8, 3.3) * (0.6 + 0.4 * heart), PALE, 0.75 * heart)
		d:light(floor + UP * 3.1, PALE, 18, 1.2 * heart)
	end
end

-- What the word of a cast says: how many quills open, and the number of the new chapter if there is one.
local function read(word: string?): (number, string?)
	local quills, chapter = string.match(word or "", "^(%d+) ?(%a*)")
	return tonumber(quills) or 1, if chapter and chapter ~= "" then chapter else nil
end
local function length(c: S.Cast): number
	local _, chapter = read(c.word)
	return if chapter then Rules.reborn.chapter else Rules.reborn.length
end

-- The wheel behind the back: a ring of our own script and a place for five quills. Dark pegs are the ones still missing.
-- When a chapter opens, the quills leave the wheel and become the one that writes.
local function wheel(d: Draw, c: S.Cast, floor: Vector3, base: CFrame, t: number, over: number)
	local count, chapter = read(c.word)
	local late = t - BURST
	local close = if chapter then WRITE else over - 0.05
	local open = Ease.outQuint(Ease.at(late, 0.05, 0.7)) * (1 - Ease.inCubic(Ease.at(t, close - 0.45, close)))
	if open <= 0.02 then
		return
	end
	local middle = CFrame.new(floor) * c.root.Rotation * CFrame.new(0, 2.9, 1.9)
	S.glyph(d, middle * CFrame.Angles(-math.pi / 2, 0, 0), 3.2 * open, GOLD, 1, t * 0.8, open, 5)
	for i, degrees in FAN do
		local spot = middle * CFrame.Angles(0, 0, -math.rad(degrees)) * CFrame.new(0, 3.3 * open, 0)
		if i <= count then
			local x = Ease.back(Ease.at(late, 0.1 + QUILL * i, 0.42 + QUILL * i)) * (if chapter then 1 else open)
			if chapter then
				local fly = Ease.smooth(Ease.at(t, WRITE - 0.62 + 0.05 * i, WRITE - 0.2 + 0.05 * i))
				local way = middle * CFrame.Angles(0, 0, -math.rad(degrees)) * CFrame.new(0, 3.3, 0)
				spot = way:Lerp(Tome.meet(base), fly) + UP * 3 * Ease.bump(fly)
				x *= 1 - Ease.inQuad(Ease.at(t, WRITE - 0.2, WRITE))
			end
			if x > 0.03 then
				Tome.quill(d, spot, 3.5 * x, c.color.main, t, i * 1.9)
			end
		else
			d:box(spot * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(0.5, 0.5, 0.2) * open, DEEP, 1, "metal")
		end
	end
end

local function reborn(d: Draw, t: number, c: S.Cast)
	local floor = c.target() :: Vector3 -- under the feet. My own player hangs above the ground, see Controllers/Reborn
	local ground = if c.mine then c.to else floor
	local chest = floor + UP * 3.1
	local over, _, chapter = length(c), read(c.word)
	drain(d, c, ground, floor, t)
	bud(d, floor, t)
	local late = t - BURST
	if late <= 0 then
		d:motes(ground, t, { n = 8, radius = 5, height = 8, color = PALE, size = 0.22, period = 1.1, seed = c.seed, alpha = Ease.at(t, 0.5, 1.2), spin = 2.4 })
		return
	end
	local base = CFrame.new(ground) * c.root.Rotation
	local flash, fade = Ease.at(late, 0, 0.3), 1 - Ease.at(t, over - 0.6, over)
	S.star(d, c, chest, 13 * Ease.outQuint(flash), S.white, 1 - flash, 0.2, 8, 0.08, GOLD)
	S.wave(d, flat(ground), Ease.at(late, 0, 0.6), 2, 17, 2, GOLD, 1, S.ink)
	S.wave(d, flat(ground, 0.18), Ease.at(late, 0.12, 0.8), 1, 12, 1.2, PAPER, 1, DEEP)
	S.scraps(d, chest, late, { n = 22, seed = c.seed, speed = 26, up = 9, size = 0.7, life = 2.2, color = PAPER, color2 = GOLD, fall = 1.6 })
	local beam = Ease.outQuint(Ease.at(late, 0, 0.2)) * (1 - Ease.smooth(Ease.at(late, 0.35, 1.2)))
	if beam > 0.02 then -- seen from the whole town
		d:post(ground + UP * 45, 3.2 * beam, 90, GOLD, 0.3 * beam)
		d:post(ground + UP * 45, 1.1 * beam, 90, PALE, 0.7 * beam)
	end
	S.glyph(d, flat(ground, 0.16), 4.4 * Ease.outQuint(Ease.at(late, 0, 0.7)), GOLD, fade, t, Ease.at(late, 0, 0.8), 5)
	wheel(d, c, floor, base, t, over)
	if chapter then
		Tome.draw(d, c, base, t, chapter)
	end
	d:motes(ground, t * 0.6, { n = if d.low then 6 else 16, radius = 6, height = 9, color = PALE, size = 0.24, period = 2, seed = c.seed, alpha = fade, spin = 0.5 })
	d:light(chest + c.root.LookVector * 3, PALE, 20, 0.7 * fade)
end

return {
	["chapter.reborn"] = { length = length, draw = reborn, cues = { { BURST, "shake", 0.6 } } },
}
