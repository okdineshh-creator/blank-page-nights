--!strict
-- The giant grimoire behind a player whose rebirth opens a Lost Chapter, and the golden quills. The quills of the last five
-- rebirths fly together into one great quill, and it writes the number of the new chapter. Drawn by reborn.luau.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local Rules = require(ReplicatedStorage.Shared.Rules.Chapters)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
type Draw = DrawModule.Draw

local BOOK, WRITE, SEAL, OVER = Rules.reborn.book, Rules.reborn.write, Rules.reborn.seal, Rules.reborn.chapter
local GOLD, PALE, DEEP = S.gold, Color3.fromHex("FFE3A0"), Color3.fromHex("9A6A1E")
local LEATHER, INK = Color3.fromHex("2B2436"), Color3.fromHex("3A2A12")
local PAGE = Color3.fromHex("E8DAB6")
local WIDE, TALL = 5.9, 9.4 -- one half of the open book
local PLACE, EYE = Vector3.new(-0.9, 6.5, 4.6), Vector3.new(4.2, 6.5, -12) -- seen from the camera it stands right behind the player

local Tome = {}

-- A quill of gold: the nib at cf, the feather away from it along +Y.
function Tome.quill(d: Draw, cf: CFrame, long: number, color: Color3, t: number, seed: number)
	d:cone(cf * CFrame.new(0, 0.16 * long, 0) * CFrame.Angles(math.pi, 0, 0), 0.055 * long, 0.18 * long, PALE, 1)
	d:post(cf * CFrame.new(0, 0.2 * long, 0), 0.1 * long, 0.07 * long, DEEP, 1, "metal")
	local rows = if d.low then 4 else 7
	for i = 1, rows do
		local f = (i - 0.5) / rows
		local bend = CFrame.Angles(0, 0, 0.1 * f * math.sin(t * 2.4 + seed - f * 2))
		local part = cf * CFrame.new(0, (0.22 + 0.76 * f) * long, 0) * bend
		local wide = 0.25 * long * math.sin(math.pi * (0.2 + 0.74 * f)) ^ 0.7
		d:box(part, Vector3.new(0.035 * long * (1.3 - f), 0.8 / rows * long, 0.035 * long), PALE, 1, "smooth")
		for side = -1, 1, 2 do
			local vane = part * CFrame.Angles(0, 0, side * -0.62) * CFrame.new(side * wide * 0.5, 0, 0)
			d:box(vane, Vector3.new(wide, 0.62 / rows * long, 0.05), if i % 3 == 0 then color else GOLD, 1, "smooth")
		end
	end
end

-- The strokes of a Roman number, each { x, y, width, height, lean in degrees }, for a letter one unit wide and two high.
local STROKES: { [string]: { { number } } } = {
	I = { { 0, 0, 0.3, 2, 0 }, { 0, 1, 0.8, 0.16, 0 }, { 0, -1, 0.8, 0.16, 0 } },
	V = { { -0.32, 0, 0.3, 2.05, 17 }, { 0.32, 0, 0.18, 2.05, -17 }, { 0, 1, 1.5, 0.16, 0 } },
	X = { { 0, 0, 0.32, 2.2, 32 }, { 0, 0, 0.18, 2.2, -32 }, { 0, 1, 1.5, 0.16, 0 }, { 0, -1, 1.5, 0.16, 0 } },
	L = { { -0.3, 0, 0.3, 2, 0 }, { -0.3, 1, 0.8, 0.16, 0 }, { 0.1, -1, 1.2, 0.16, 0 } },
}

-- Written on a page stroke by stroke while x goes from 0 to 1. cf is the middle of the number. Returns where the nib is.
local function numeral(d: Draw, cf: CFrame, word: string, size: number, x: number, color: Color3): Vector3
	local all = 0
	for i = 1, #word do
		all += #(STROKES[string.sub(word, i, i)] or {})
	end
	local nib, k = cf.Position, 0
	for i = 1, #word do
		local letter = cf * CFrame.new((i - (#word + 1) / 2) * size * 1.25, 0, 0)
		for _, s in STROKES[string.sub(word, i, i)] or {} do
			local done = math.clamp(x * all - k, 0, 1)
			k += 1
			if done > 0 then
				local at = letter * CFrame.new(s[1] * size, s[2] * size, 0) * CFrame.Angles(0, 0, math.rad(s[5]))
				local wide, high = s[3] * size, s[4] * size
				if high > wide then -- from the top down
					d:box(at * CFrame.new(0, high / 2 * (1 - done), 0), Vector3.new(wide, high * done, 0.14), color, 1, "smooth")
					nib = at * Vector3.new(0, high * (0.5 - done), 0.1)
				else -- from left to right
					d:box(at * CFrame.new(-wide / 2 * (1 - done), 0, 0), Vector3.new(wide * done, high, 0.14), color, 1, "smooth")
					nib = at * Vector3.new(wide * (done - 0.5), 0, 0.1)
				end
			end
		end
	end
	return nib
end

-- Two lines of our own script on a page, written letter by letter.
local function lines(d: Draw, page: CFrame, y: number, x: number, seed: number)
	local n = if d.low then 4 else 7
	for row = 0, 1 do
		for i = 1, n do
			local on = math.clamp(x * (2 * n + 2) - row * n - i, 0, 1)
			if on > 0 then
				local at = page * CFrame.new((i - (n + 1) / 2) * WIDE * 0.8 / n, y - row * 1.25, 0) * CFrame.Angles(math.rad(90), 0, 0)
				S.letter(d, at, 0.95, INK, on, seed + row * n + i * 5)
			end
		end
	end
end

-- Where the great quill starts, and where the five fly to. base = the light the player hangs in, seen like the player.
local function spine(base: CFrame, y: number): CFrame
	local at, eye = base * Vector3.new(PLACE.X, y, PLACE.Z), base * Vector3.new(EYE.X, y, EYE.Z)
	return CFrame.lookAt(at, at * 2 - eye) * CFrame.Angles(math.rad(4), 0, 0)
end
local function rightPage(middle: CFrame, swing: number): CFrame
	return middle * CFrame.Angles(0, math.rad(88 - 94 * swing), 0) * CFrame.new(WIDE / 2, 0, 0)
end
local function held(nib: Vector3, page: CFrame): CFrame -- the feather leans out of the page and to the right
	return CFrame.new(nib) * page.Rotation * CFrame.Angles(math.rad(38), 0, math.rad(-24))
end
function Tome.meet(base: CFrame): CFrame
	local page = rightPage(spine(base, PLACE.Y), 1)
	return held(page * Vector3.new(0, TALL * 0.32, 1), page)
end

-- word = the number of the chapter
function Tome.draw(d: Draw, c: S.Cast, base: CFrame, t: number, word: string)
	local rise, gone = Ease.outQuint(Ease.at(t, BOOK - 0.75, BOOK + 0.1)), Ease.at(t, OVER - 0.5, OVER - 0.05)
	if rise <= 0 or gone >= 1 then
		return
	end
	local swing, size = Ease.back(Ease.at(t, BOOK, BOOK + 0.6)), 1 - Ease.inCubic(gone)
	local middle = spine(base, PLACE.Y - 17 * (1 - rise) + 0.18 * math.sin(t * 1.8))
	local wide, tall = WIDE * size, TALL * size
	local shine = Ease.at(t, BOOK, BOOK + 0.3) * (1 - gone)
	if shine > 0 then
		local heart = (middle * CFrame.new(0, 0, -2)).Position
		S.star(d, c, heart, 15 * Ease.outQuint(Ease.at(t, BOOK, BOOK + 0.5)) * size, PALE, 0.5 * shine, t * 0.22, 16, 0.045)
		d:light((middle * CFrame.new(0, 0, 4)).Position, PALE, 34, 0.7 * shine)
	end
	for side = -1, 1, 2 do
		local half = middle * CFrame.Angles(0, side * math.rad(88 - 94 * swing), 0) * CFrame.new(side * wide / 2, 0, 0)
		d:box(half * CFrame.new(0, 0, -0.5), Vector3.new(wide * 1.08, tall * 1.07, 0.7), LEATHER, 1, "smooth")
		d:box(half * CFrame.new(0, 0, 0.1), Vector3.new(wide * 0.97, tall * 0.96, 0.7), DEEP, 1, "smooth")
		d:box(half * CFrame.new(-side * wide * 0.02, 0, 0.3), Vector3.new(wide * 0.93, tall * 0.92, 0.6), PAGE, 1)
		for up = -1, 1, 2 do -- metal corners
			d:box(half * CFrame.new(side * wide * 0.5, up * tall * 0.49, -0.2), Vector3.new(wide * 0.18, wide * 0.18, 1), GOLD, 1, "metal")
		end
	end
	if t < BOOK + 0.5 or gone > 0 then
		return
	end
	local right = rightPage(middle, swing) * CFrame.new(0, 0, 0.66)
	local left = middle * CFrame.Angles(0, math.rad(94 * swing - 88), 0) * CFrame.new(-WIDE / 2, 0, 0.66)
	local x, sealed = Ease.at(t, WRITE, SEAL), Ease.at(t, SEAL, SEAL + 0.6)
	S.glyph(d, left * CFrame.new(-WIDE * 0.08, TALL * 0.17, 0) * CFrame.Angles(math.rad(90), 0, 0), WIDE * 0.33, DEEP, 1, t * 0.7, Ease.at(t, BOOK + 0.5, WRITE + 0.3), 5)
	lines(d, left, -TALL * 0.2, x, c.seed)
	lines(d, right, -TALL * 0.2, x, c.seed + 40)
	local letter = math.min(1.75, 5 / #word)
	local number = right * CFrame.new(WIDE * 0.06, TALL * 0.24, 0)
	local nib = numeral(d, number, word, letter, x, if sealed > 0 then PALE:Lerp(INK, Ease.outQuad(sealed)) else INK)
	local lift = Ease.inCubic(Ease.at(t, SEAL, SEAL + 0.4)) -- with the last stroke it flies up and falls to dust
	local grown = Ease.back(Ease.at(t, WRITE - 0.18, WRITE + 0.05)) * (1 - lift)
	if grown > 0.03 then
		local start = Tome.meet(base)
		local pen = start:Lerp(held(nib, right), Ease.at(t, WRITE - 0.1, WRITE + 0.08))
		Tome.quill(d, pen * CFrame.new(0, 7 * lift, 0), 7.5 * grown, c.color.main, t, 3)
	end
	if sealed > 0 and sealed < 1 then
		S.star(d, c, (number * CFrame.new(0, 0, 0.5)).Position, 7 * Ease.outQuint(sealed), PALE, 1 - sealed, 0.3, 8, 0.07, GOLD)
		S.wave(d, number * CFrame.new(0, 0, 0.4) * CFrame.Angles(math.rad(90), 0, 0), sealed, 1, 5, 0.8, GOLD, 1, DEEP)
	end
	S.scraps(d, nib + Vector3.new(0, 1.5, 0), t - SEAL, { n = 18, seed = c.seed + 9, speed = 9, up = 5, size = 0.5, life = 1.8, color = PALE, color2 = GOLD, fall = 1 })
end

return Tome
