--!strict
-- The small pieces every screen of the show is built from: buttons, tags, seals and signs. They follow the parts of the
-- game's own pages (UI/Parts), but are drawn with a pen, fresh every frame, so the game (Overlay.luau) and the preview
-- tool show the same thing. Sizes are in units: the paper is at least 375 high and 667 wide, whatever the screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)

local Ease = Kit.Ease
local C = Theme.Color
local at, lerp = Ease.at, Ease.lerp

export type TextStyle = {
	size: number,
	color: Color3,
	font: string?, -- title label number body
	alpha: number?,
	align: number?, -- -1 starts at x, 0 centred on x, 1 ends at x
	line: Color3?, -- outline
	width: number?,
	rot: number?,
	wrap: number?, -- widest line before it breaks
}
export type BoxStyle = {
	rot: number?,
	round: number?, -- corners. Half the height makes a pill, half of a square a circle
	line: Color3?, width: number?, lineAlpha: number?,
	fade: string?, -- left right both up down
}
export type Pen = {
	w: number,
	h: number,
	edge: number?, -- how far to stay from the left and right because of a notch
	held: string?, -- the place a finger rests on
	text: (self: any, x: number, y: number, str: string, o: TextStyle) -> (),
	box: (self: any, x: number, y: number, w: number, h: number, color: Color3, alpha: number, o: BoxStyle?) -> (), -- x, y = middle
	zone: (self: any, name: string, x: number, y: number, w: number, h: number) -> (), -- a place that can be pressed
}
-- main = the face, deep = the lip under it, sign = what is drawn on it
export type Paint = { main: Color3, deep: Color3, sign: Color3 }

-- what stands in a stamp: the letter of a rank, or a sign
export type Mark = { letter: string?, sign: string?, devil: boolean? }

local Pieces = {}

-- The ink drawings of the game's pages (UI/Parts/Icon.luau), handed over by whoever opens the show. A sign that is
-- missing becomes a small diamond.
Pieces.signs = {} :: { [string]: { any } }

-- ───────────────────────── words ─────────────────────────

local WIDTH: { [string]: number } = {}
for letters, width in { ["ijlI'.,:!|- "] = 0.25, ["frt1"] = 0.35, ["mwMW%"] = 0.72, ["ABCDEFGHJKLNOPQRSTUVXYZ"] = 0.54 } :: { [string]: number } do
	for i = 1, #letters do
		WIDTH[string.sub(letters, i, i)] = width
	end
end
-- about how wide a line of labels or titles gets
function Pieces.wide(words: string, size: number): number
	local sum = 0
	for i = 1, #words do
		sum += WIDTH[string.sub(words, i, i)] or 0.46
	end
	return sum * size
end
-- this size, or smaller if the words would not fit
function Pieces.fit(words: string, size: number, room: number): number
	return math.min(size, room / math.max(0.1, Pieces.wide(words, 1)))
end

-- ink or white, whichever is easier to read on this colour
function Pieces.over(color: Color3): Color3
	return if 0.3 * color.R + 0.59 * color.G + 0.11 * color.B > 0.48 then C.ink else C.white
end
function Pieces.paint(color: Color3): Paint
	return { main = color, deep = color:Lerp(C.ink, 0.45), sign = Pieces.over(color) }
end

-- ───────────────────────── shapes ─────────────────────────

function Pieces.diamond(pen: Pen, x: number, y: number, size: number, color: Color3, alpha: number, line: Color3?, width: number?)
	pen:box(x, y, size, size, color, alpha, { rot = 45, line = line, width = width or 1, lineAlpha = alpha })
end
local diamond = Pieces.diamond

-- a dark plate with a thin gold line inside its edge and a small diamond on two corners
function Pieces.plate(pen: Pen, x: number, y: number, w: number, h: number, alpha: number)
	pen:box(x, y, w, h, C.ink, alpha * 0.92, { round = 4 })
	pen:box(x, y, w - 9, h - 9, C.gold, 0, { line = C.gold, width = 1.2, lineAlpha = alpha * 0.85 })
	for side = -1, 1, 2 do
		diamond(pen, x + side * (w / 2 - 4.5), y + side * (h / 2 - 4.5), 9, C.ink, alpha)
		diamond(pen, x + side * (w / 2 - 4.5), y + side * (h / 2 - 4.5), 4.6, C.gold, alpha)
	end
end

-- A thick button: a strong colour, a darker lip it sinks into, an ink edge and a thin light on top. The gold one is
-- paler above like cut foil and has a gem on both sides. Returns the height of the middle of its face.
function Pieces.slab(pen: Pen, x: number, y: number, w: number, h: number, paint: Paint, alpha: number, down: boolean?, gold: boolean?): number
	pen:box(x, y, w, h, C.ink, alpha, { round = 7 })
	pen:box(x, y, w - 5, h - 5, paint.deep, alpha, { round = 5 })
	local tall = h - 9
	local mid = y - 2 + (if down then 3 else 0)
	pen:box(x, mid, w - 5, tall, paint.main, alpha, { round = 5 })
	if gold then
		pen:box(x, mid - tall * 0.27, w - 5, tall * 0.46, C.goldPale, alpha * 0.55, { round = 5 })
		for side = -1, 1, 2 do
			diamond(pen, x + side * (w / 2 - 2.5), mid, 6.4, C.ink, alpha)
		end
	end
	pen:box(x, mid - tall / 2 + 3.4, w - 15, 2, C.white, alpha * 0.55, { round = 1 })
	return mid
end

-- a strip of colour with pointed ends and an ink edge. w leaves out the points
function Pieces.tag(pen: Pen, x: number, y: number, w: number, h: number, color: Color3, alpha: number)
	for i, paint in { C.ink, color } do
		local tall = h - (i - 1) * 4.8
		for side = -1, 1, 2 do
			diamond(pen, x + side * w / 2, y, tall / 1.4142, paint, alpha)
		end
		pen:box(x, y, w, tall, paint, alpha)
	end
	pen:box(x, y - h / 2 + 5, w - 2, 1.6, C.white, alpha * 0.45, { round = 0.8 })
end

-- a round stamp, the same as the buttons of a fight
function Pieces.seal(pen: Pen, x: number, y: number, size: number, paint: Paint, alpha: number)
	local face = size - 8
	pen:box(x, y, size, size, C.ink, alpha, { round = size / 2 })
	pen:box(x, y, size - 4.6, size - 4.6, paint.deep, alpha, { round = size / 2 })
	pen:box(x, y - 1.5, face, face, paint.main, alpha, { round = size / 2 })
	-- a bright edge on the upper left, like light on wet ink
	for i = 0, 3 do
		local a = math.rad(192 + i * 19)
		pen:box(x + math.cos(a) * (face / 2 - 2.4), y - 1.5 + math.sin(a) * (face / 2 - 2.4), face * 0.2, 1.7, C.white, alpha * 0.6, { rot = math.deg(a) + 90, round = 0.8 })
	end
end

-- One of the game's ink drawings. They sit on a grid of 24 x 24: see the list at the top of UI/Parts/Icon.luau.
function Pieces.sign(pen: Pen, name: string, x: number, y: number, size: number, color: Color3, behind: Color3, second: Color3, alpha: number)
	local marks = Pieces.signs[name]
	if not marks then
		diamond(pen, x, y, size * 0.5, color, alpha)
		return
	end
	local u = size / 24
	local function put(px: number, py: number, w: number, h: number, turn: number, paint: Color3, round: number?)
		pen:box(x + (px - 12) * u, y + (py - 12) * u, w * u, h * u, paint, alpha, { rot = turn, round = round and round * u })
	end
	local function line(x1: number, y1: number, x2: number, y2: number, w: number, paint: Color3)
		local dx, dy = x2 - x1, y2 - y1
		put((x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy) + w, w, math.deg(math.atan2(dy, dx)), paint, w / 2)
	end
	-- a line that swells and thins like a brush
	local function brush(point: (number) -> (number, number), from: number, middle: number, to: number, steps: number, paint: Color3)
		local px, py = point(0)
		for i = 1, steps do
			local t = (i - 0.5) / steps
			local qx, qy = point(i / steps)
			local swell = math.sin(t * math.pi)
			line(px, py, qx, qy, if t < 0.5 then from + (middle - from) * swell else to + (middle - to) * swell, paint)
			px, py = qx, qy
		end
	end
	for _, m in marks do
		local kind, paint = m[1], if m.c == 0 then behind elseif m.c == 2 then second else color
		if kind == "o" then
			put(m[2], m[3], m[4] * 2, m[4] * 2, 0, paint, m[4])
		elseif kind == "O" then
			local s = (m[4] * 2 - m[5]) * u
			pen:box(x + (m[2] - 12) * u, y + (m[3] - 12) * u, s, s, paint, 0, { round = s / 2, line = paint, width = m[5] * u, lineAlpha = alpha })
		elseif kind == "l" then
			line(m[2], m[3], m[4], m[5], m[6], paint)
		elseif kind == "r" then
			put(m[2], m[3], m[4], m[5], m[6] or 0, paint, m[7])
		elseif kind == "d" then
			put(m[2], m[3], m[4] / 1.4142, m[4] / 1.4142, 45, paint)
		elseif kind == "b" then
			local x1, y1, bx, by, x2, y2 = m[2], m[3], m[4], m[5], m[6], m[7]
			brush(function(t: number)
				local v = 1 - t
				return v * v * x1 + 2 * v * t * bx + t * t * x2, v * v * y1 + 2 * v * t * by + t * t * y2
			end, m[8], m[9], m[10], math.max(3, math.floor((math.abs(x2 - x1) + math.abs(y2 - y1)) / 3)), paint)
		elseif kind == "a" then
			local cx, cy, r, from, to = m[2], m[3], m[4], math.rad(m[5]), math.rad(m[6])
			brush(function(t: number)
				local a = from + (to - from) * t
				return cx + math.cos(a) * r, cy + math.sin(a) * r
			end, m[7], m[8], m[9], math.max(5, math.floor(math.abs(to - from) * r / 3)), paint)
		end
	end
end

-- horns for the letter of a devil. size = the diamond between them
local HORN = { { 0.5, -0.5, 0.3, 0.4, 48 }, { 0.74, -0.74, 0.24, 0.36, 34 }, { 0.88, -1.0, 0.17, 0.34, 14 }, { 0.9, -1.24, 0.1, 0.3, -8 }, { 0.85, -1.43, 0.05, 0.2, -20 } }
-- A hand that shows where to tap: its fingertip is at x, y. down = 1 while it presses. On a controller it is the button
local HAND = { -- from the tip: right, down, wide, high, round, turned
	{ -8.5, 37, 10, 25, 5, -40 }, -- thumb
	{ 14, 41, 38, 27, 10, 0 }, -- the back of the hand
	{ 0, 17, 11, 36, 5.5, 0 }, -- the finger
	{ 10, 27.5, 10.5, 20, 5.2, 0 },
	{ 19.7, 29, 10.5, 19, 5.2, 0 },
	{ 29, 31.5, 10, 17, 5, 0 },
}
local LEANS = -20 -- degrees
function Pieces.finger(pen: Pen, x: number, y: number, size: number, down: number, alpha: number, pad: boolean?)
	local k = size / 56 * (1 - 0.08 * down)
	if pad then
		local r = 40 * k
		pen:box(x, y + 4 * (1 - down) * k, r + 5, r + 5 + 5 * (1 - down), C.ink, alpha, { round = r / 2 + 2.5 })
		pen:box(x, y, r, r, C.gold:Lerp(C.white, 0.35 * down), alpha, { round = r / 2 })
		pen:text(x, y, "A", { size = r * 0.7, color = C.ink, font = "number", alpha = alpha })
		return
	end
	local cos, sin = math.cos(math.rad(LEANS)), math.sin(math.rad(LEANS))
	local fx, fy = x + 7 * k * (1 - down), y + 11 * k * (1 - down)
	local function part(right: number, low: number, w: number, h: number, round: number, turn: number, color: Color3, more: number)
		right *= k
		low *= k
		pen:box(fx + right * cos - low * sin, fy + right * sin + low * cos, w * k + more, h * k + more, color, alpha, { round = round * k + more / 2, rot = LEANS + turn })
	end
	for _, p in HAND do
		part(p[1], p[2], p[3], p[4], p[5], p[6], C.ink, 5)
	end
	for _, p in HAND do
		part(p[1], p[2], p[3], p[4], p[5], p[6], C.parchment, 0)
	end
	for i = 0, 2 do
		part(5 + 9.7 * i, 29 + 1.5 * i, 1.5, 15 - 2 * i, 0.7, 0, C.oldPage:Lerp(C.ink, 0.45), 0)
	end
end

function Pieces.horns(pen: Pen, x: number, y: number, size: number, color: Color3, alpha: number)
	for i, paint in { C.ink, color } do
		local more = if i == 1 then 0.1 * size else 0
		for side = -1, 1, 2 do
			for _, h in HORN do
				pen:box(x + side * h[1] * size, y + h[2] * size, h[3] * size + more, h[4] * size + more, paint, alpha, { rot = side * h[5] })
			end
		end
	end
end

-- The mark of a find in a diamond of its colour: the letter of its rank, or a sign. A devil has no letter: the diamond has
-- horns, and in it is the devils' sign from the other screens.
-- hit = seconds since it slammed down
function Pieces.stamp(pen: Pen, x: number, y: number, mark: Mark, color: Color3, size: number, hit: number, alpha: number)
	if hit < 0 or alpha <= 0 then
		return
	end
	local k = size * lerp(2.7, 1, Ease.outCubic(at(hit, 0, 0.13)))
	local a = alpha * at(hit, 0, 0.05)
	if mark.devil then
		Pieces.horns(pen, x, y, k, color, a)
	end
	local on = Pieces.over(color)
	diamond(pen, x, y, k * 1.17, C.ink, a)
	diamond(pen, x, y, k * 1.05, color:Lerp(C.ink, 0.45), a)
	diamond(pen, x, y - k * 0.035, k * 0.98, color, a)
	diamond(pen, x, y - k * 0.035, k * 0.84, color, a, color:Lerp(C.white, 0.6), 1.4)
	if mark.devil then
		Pieces.sign(pen, "devil", x, y - k * 0.02, k * 0.7, on, color, on, a)
	elseif mark.letter then
		pen:text(x, y - k * 0.05, mark.letter, { size = k * (if #mark.letter > 1 then 0.74 else 0.94), color = on, font = "number", alpha = a })
	elseif mark.sign then
		Pieces.sign(pen, mark.sign, x, y - k * 0.03, k * 0.7, on, color, color, a)
	end
	-- the blow runs outward
	local wave = at(hit, 0.1, 0.45)
	if wave > 0 and wave < 1 then
		local s = k * (1.1 + 1.3 * Ease.outCubic(wave))
		pen:box(x, y, s, s, color, 0, { rot = 45, line = color, width = 4 * (1 - wave), lineAlpha = alpha * (1 - wave) })
	end
end

return Pieces
