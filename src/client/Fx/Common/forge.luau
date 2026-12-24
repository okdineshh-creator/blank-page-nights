--!strict
-- The forge: sparks for every blow of the hammer, then a pillar with the rank written into the air above the fire.
-- "forge.hit", "forge.F" to "forge.SS" and "forge.devil". Play them with Feel.at(id, place, colours).
-- c.to is the fire. The ground is c.floor, or 0. The times are those of the sounds with the same names.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Shapes)

type Draw = S.Draw
type Cast = S.Cast
type Stroke = { number } -- x, y, x, y ... in a box one wide and two high
type Plan = {
	order: number, -- 1 for F to 8 for SS, 9 for the devil beast
	first: number, crown: number, length: number, -- the blow, when it opens in full, the end
	high: number, wide: number, -- the pillar
}

local Ease = Kit.Ease
local along = Kit.Draw.along
local rand = Ease.rand
local UP = S.UP
local TAU = 2 * math.pi
local HOT, EMBER, SOOT = Color3.fromHex("FFD27A"), Color3.fromHex("FF7A2E"), Color3.fromHex("1A1016")
local BLOOD, COAL = Color3.fromHex("E0203A"), Color3.fromHex("0E090D")

local PLANS: { [string]: Plan } = {
	F = { order = 1, first = 0.02, crown = 0.02, length = 1.1, high = 0, wide = 0 },
	E = { order = 2, first = 0.02, crown = 0.05, length = 1.25, high = 5, wide = 0.5 },
	D = { order = 3, first = 0.02, crown = 0.14, length = 1.4, high = 8, wide = 0.7 },
	C = { order = 4, first = 0.02, crown = 0.23, length = 1.7, high = 13, wide = 0.95 },
	B = { order = 5, first = 0.02, crown = 0.36, length = 2.2, high = 20, wide = 1.3 },
	A = { order = 6, first = 0.02, crown = 0.5, length = 2.8, high = 30, wide = 1.8 },
	S = { order = 7, first = 0.3, crown = 1.4, length = 3.9, high = 50, wide = 2.6 },
	SS = { order = 8, first = 0.45, crown = 2, length = 5.2, high = 72, wide = 3.6 },
	devil = { order = 9, first = 2.3, crown = 4.05, length = 6.8, high = 90, wide = 4.6 },
}

local LETTERS: { [string]: { Stroke } } = {
	F = { { 0, 0, 0, 2, 1.1, 2 }, { 0, 1.05, 0.85, 1.05 } },
	E = { { 1.1, 0, 0, 0, 0, 2, 1.1, 2 }, { 0, 1.05, 0.85, 1.05 } },
	D = { { 0, 0, 0, 2, 0.65, 2, 1.15, 1.5, 1.15, 0.5, 0.65, 0, 0, 0 } },
	C = { { 1.15, 1.6, 0.8, 2, 0.35, 2, 0, 1.6, 0, 0.4, 0.35, 0, 0.8, 0, 1.15, 0.4 } },
	B = { { 0, 0, 0, 2, 0.75, 2, 1.05, 1.7, 1.05, 1.35, 0.75, 1.05, 0, 1.05 }, { 0.75, 1.05, 1.15, 0.72, 1.15, 0.33, 0.8, 0, 0, 0 } },
	A = { { 0, 0, 0.6, 2, 1.2, 0 }, { 0.22, 0.7, 0.98, 0.7 } },
	S = { { 1.12, 1.62, 0.8, 2, 0.35, 2, 0.02, 1.62, 0.1, 1.25, 1.05, 0.76, 1.14, 0.38, 0.8, 0, 0.35, 0, 0, 0.36 } },
}

local function flat(at: Vector3, y: number): CFrame
	return CFrame.new(at.X, y, at.Z)
end

-- ───────────── the pieces ─────────────

-- The rank, written with light, always turned to whoever looks and in front of the pillar. tall in studs, near: how far in front.
local function rank(d: Draw, c: Cast, at: Vector3, word: string, tall: number, near: number, x: number, alpha: number)
	if x <= 0 or alpha <= 0.02 then
		return
	end
	local turned = S.facing(d, c, at)
	local cf = turned + turned.UpVector * near
	local k = tall / 2 * Ease.back(math.min(1, x))
	local gap = 1.72
	local n = #word
	for i = 1, n do
		local left = (i - 1) * gap - ((n - 1) * gap + 1.15) / 2
		for _, stroke in LETTERS[string.sub(word, i, i)] do
			for j = 1, #stroke - 3, 2 do
				local a = cf * Vector3.new((left + stroke[j]) * k, 0, -(stroke[j + 1] - 1) * k)
				local b = cf * Vector3.new((left + stroke[j + 2]) * k, 0, -(stroke[j + 3] - 1) * k)
				local long = (b - a).Unit * 0.13 * k
				local back = cf.UpVector * 0.12 * k
				d:beam(a - long - back, b + long - back, 0.54 * k, S.ink, alpha, "smooth")
				d:beam(a - long * 0.7 + back, b + long * 0.7 + back, 0.38 * k, c.color.main, alpha, "smooth")
				d:beam(a + back * 2.6, b + back * 2.6, 0.1 * k, c.color.light, alpha)
			end
		end
	end
end

-- A column of light: dark outside so it shows in daylight, the colour in it, white in the middle, ribbons around it.
local function column(d: Draw, at: Vector3, t: number, o: { high: number, wide: number, life: number, seed: number, skin: Color3, main: Color3, core: Color3 })
	if t <= 0 or t >= o.life or o.high <= 0 then
		return
	end
	local shut = 1 - Ease.inQuad(Ease.at(t, o.life * 0.55, o.life))
	local high = o.high * Ease.outQuint(math.min(1, t / 0.22))
	local wide = o.wide * shut * (1 + 0.7 * math.exp(-t * 9) + 0.05 * math.sin(t * 31))
	local middle = at + UP * high / 2
	d:post(middle, wide * 1.75, high, o.skin, 0.55, "smooth")
	d:post(middle, wide * 1.3, high * 1.01, o.main, 0.9)
	d:post(middle, wide * 0.6, high * 1.02, o.core, 1)
	local n = if d.low then 2 else 3
	local steps = if d.low then 8 else 15
	for i = 1, n do
		local points = {}
		for j = 0, steps do
			local y = j / steps
			local a = i / n * TAU + y * 5 - t * 6.5 + o.seed
			local r = wide * (1.25 + 0.5 * math.sin(y * 3 + t * 3 + i))
			table.insert(points, at + Vector3.new(math.cos(a) * r, high * 0.94 * y, math.sin(a) * r))
		end
		d:path(points, 0.34 * wide, 0.1 * wide, if i % 2 == 0 then o.core else o.main, shut, 0.5 * shut)
	end
end

-- Hot bits of metal thrown out of the fire.
local function spray(d: Draw, at: Vector3, t: number, n: number, speed: number, seed: number, main: Color3)
	d:sparks(at, t, { n = n, seed = seed, color = HOT, color2 = EMBER, speed = speed, spread = 0.62, gravity = 62, size = 0.24, long = 5, life = 0.6 })
	d:sparks(at, t, { n = math.ceil(n / 3), seed = seed + 5, color = main, color2 = S.white, speed = speed * 0.7, spread = 0.4, gravity = 48, size = 0.42, kind = "box", life = 0.66 })
end

-- The wait before something great: the circle draws itself, light runs in from all sides, the fire swells. x from 0 to 1.
local function gather(d: Draw, c: Cast, at: Vector3, floor: number, x: number, t: number, wide: number, sides: number)
	if x <= 0 then
		return
	end
	local grow = Ease.smooth(math.min(1, x))
	S.glyph(d, flat(at, floor + 0.02), wide, c.color.main, 1, t, grow, sides)
	local n = if d.low then 9 else 22
	for i = 1, n do
		local s = c.seed + i * 2.3
		local y = (x * (1.6 + rand(s)) + rand(s + 1)) % 1
		if x > 0.35 * rand(s + 2) then
			local a = i / n * TAU + 1.6 * y + rand(s + 3)
			local function place(k: number): Vector3
				local r = (wide + 5) * (1 - k) ^ 1.4 + 0.3
				return at + Vector3.new(math.cos(a + k * 1.4) * r, 6 * (rand(s + 4) - 0.2) * (1 - k) + 1.2 * k, math.sin(a + k * 1.4) * r)
			end
			d:beam(place(math.max(0, y - 0.14)), place(y), 0.12 + 0.2 * y, if i % 3 == 0 then S.white else c.color.main, math.min(1, y * 4))
		end
	end
	d:ball(at + UP * 0.8, 1 + 2.6 * grow + 0.3 * math.sin(t * 38), c.color.main, 0.9)
	d:ball(at + UP * 0.8, 0.5 + 1.5 * grow, S.white, 1)
	d:light(at + UP * 2, c.color.main, 14 + 22 * grow, 0.6 + 1.8 * grow)
end

-- ───────────── one blow of the hammer ─────────────
local function blow(d: Draw, t: number, c: Cast)
	local at: Vector3 = c.to
	local x = math.min(1, t / 0.16)
	if x < 1 then
		S.star(d, c, at, 3.4 * Ease.pop(x, 0.25), HOT, 1 - x, c.seed, 8, 0.1, EMBER)
	end
	S.wave(d, S.facing(d, c, at), Ease.at(t, 0, 0.28), 0.5, 3.6, 0.6, c.color.main, 1, SOOT)
	spray(d, at, t, 20, 24, c.seed, c.color.main)
	d:light(at, HOT, 18, 2.4 * (1 - Ease.at(t, 0, 0.3)))
end

-- ───────────── what came out ─────────────
local function result(word: string, plan: Plan): (Draw, number, Cast) -> ()
	local grade = plan.order / 8
	return function(d: Draw, t: number, c: Cast)
		local at: Vector3 = c.to
		local floor = (c.floor or 0) + 0.14
		local main, light, deep = c.color.main, c.color.light, c.color.deep or S.ink
		local first, crown = t - plan.first, t - plan.crown
		if first > 0 then
			spray(d, at, first, math.ceil(12 + 16 * grade), 20 + 14 * grade, c.seed, main)
			S.puffs(d, c, at, first, { n = math.ceil(8 + 10 * grade), bunch = 3, size = 1.2 + 0.7 * grade, spread = 3 + 5 * grade, rise = 3.2, life = 0.8, color = S.smoke, rim = SOOT, seed = c.seed })
			S.wave(d, flat(at, floor), Ease.at(first, 0, 0.55), 2, 7 + 14 * grade, 1 + 2 * grade, main, 1, S.ink)
		end
		if crown <= 0 then
			if plan.order >= 7 then
				gather(d, c, at, floor, first / (plan.crown - plan.first), t, 5 + 7 * grade, plan.order - 2)
			end
			return
		end
		local life = plan.length - plan.crown
		column(d, at, crown, { high = plan.high, wide = plan.wide, life = life * 0.85, seed = c.seed, skin = deep, main = main, core = S.white })
		if plan.order >= 4 then
			S.wave(d, flat(at, floor + 0.05), Ease.at(crown, 0, 0.7), 3, 12 + 20 * grade, 1.4 + 2.4 * grade, light, 1, deep)
		end
		if plan.order >= 6 then -- A and better: a circle on the ground, a flash and light that climbs around the pillar
			local shut = 1 - Ease.inQuad(Ease.at(crown, life * 0.6, life * 0.95))
			S.glyph(d, flat(at, floor + 0.02), 5 + 7 * grade, main, shut, t, Ease.outQuint(Ease.at(crown, 0, 0.35)), plan.order - 2)
			if crown < 0.36 then
				S.star(d, c, at + UP * 5, (9 + 9 * grade) * Ease.pop(crown / 0.36, 0.25), light, 1 - crown / 0.36, 0, 8, 0.08, main)
			end
			spray(d, at, crown, math.ceil(24 * grade), 34, c.seed + 9, main)
			for i = 1, if d.low then 6 else 14 do
				local s = c.seed + i * 1.9
				local x = Ease.at(crown, 0.4 * rand(s), life * (0.55 + 0.3 * rand(s + 1)))
				if x > 0 and x < 1 then
					local a, r = i / 14 * TAU, plan.wide * (1.8 + 1.4 * rand(s + 2))
					local from, to = plan.high * 0.6 * Ease.inQuad(x), plan.high * 0.6 * Ease.outCubic(x)
					d:cone(along(at + Vector3.new(math.cos(a) * r, from, math.sin(a) * r), UP), 0.3, to - from, if i % 3 == 0 then S.white else light, 1)
				end
			end
		end
		if plan.order >= 7 then -- S and better: rings run up the pillar
			for i = 1, if d.low then 2 else 4 do
				local x = Ease.at(crown, 0.12 * i, 0.12 * i + 1.1)
				if x > 0 and x < 1 then
					d:ring(CFrame.new(at + UP * plan.high * 0.75 * Ease.outQuad(x)), plan.wide * (1.6 + 1.6 * x), 0.5 * (1 - x), light, 1 - x * x)
				end
			end
		end
		local size = 2.3 + 2.3 * grade
		rank(d, c, at + UP * (size * 0.7 + 1.4 + 0.3 * math.sin(t * 2.4)), word, size, plan.wide * 1.2 + 0.8, crown / 0.24, 1 - Ease.at(crown, life * 0.74, life * 0.97))
		d:light(at + UP * 4, main, 16 + 30 * grade, 2.5 * (1 - Ease.at(crown, life * 0.5, life)))
	end
end

-- ───────────── the devil beast ─────────────
-- The fire goes black and the ground breaks open, something with horns looks out of the smoke, and then it is yours.
local function devil(d: Draw, t: number, c: Cast)
	local plan = PLANS.devil
	local at: Vector3 = c.to
	local floor = (c.floor or 0) + 0.14
	local first, crown = t - plan.first, t - plan.crown
	local gone = 1 - Ease.inQuad(Ease.at(t, plan.length - 0.9, plan.length - 0.05))
	local open = 0.45 * Ease.at(t, 0, plan.first) + 0.55 * Ease.outQuint(Ease.at(first, 0, 0.25))
	d:post(flat(at, floor - 0.06), 26 * open * gone, 0.1, COAL, 1, "smooth")
	S.cracks(d, Vector3.new(at.X, floor - 0.06, at.Z), 19 * open, 9, 1, COAL, BLOOD, gone, c.seed, 2)
	for _, toll in { 0.05, 1.1 } do -- the two bells before it
		S.wave(d, flat(at, floor + 0.06), Ease.at(t, toll, toll + 0.8), 16, 3, 1.6, BLOOD, 1, COAL)
	end
	d:motes(flat(at, floor), t, { n = 26, radius = 9, height = 12, color = EMBER, size = 0.42, period = 1.3, seed = c.seed, alpha = gone })
	if first < 0 then
		local x = t / plan.first
		d:ball(at + UP * 0.6, 1.6 + 2.6 * x + 0.25 * math.sin(t * 26), COAL, 1, "smooth")
		d:ball(at + UP * 0.6 + (S.eye(d, c).Position - at).Unit * (0.9 + 1.2 * x), 0.7 + 1.3 * x, BLOOD, x)
		return
	end
	spray(d, at, first, 34, 40, c.seed, BLOOD)
	S.wave(d, flat(at, floor + 0.08), Ease.at(first, 0, 0.7), 3, 34, 4.5, BLOOD, 1, COAL)
	S.wave(d, flat(at, floor + 0.1), Ease.at(first, 0.12, 0.9), 3, 24, 2, HOT, 1)
	local calm = 1 - 0.55 * Ease.outCubic(Ease.at(crown, 0, 0.3))
	column(d, at, first, { high = plan.high, wide = plan.wide * calm, life = plan.length - plan.first - 0.5, seed = c.seed, skin = COAL, main = if crown > 0 then c.color.main else COAL, core = if crown > 0 then S.white else BLOOD })
	S.puffs(d, c, at, first, { n = 24, bunch = 4, size = 2.6, spread = 10, rise = 6, life = 1.4, color = SOOT, rim = COAL, seed = c.seed })
	-- its face, as wide as a house, until the light takes it
	local seen = Ease.outCubic(Ease.at(first, 0.15, 0.6)) * (1 - Ease.at(crown, 0, 0.18))
	if seen > 0.02 then
		local cf = S.facing(d, c, at + UP * (7.5 + 2 * seen)) * CFrame.new(0, 5, 0)
		for side = -1, 1, 2 do
			local horn = {}
			for i = 0, if d.low then 4 else 7 do
				local a = i / (if d.low then 4 else 7)
				table.insert(horn, cf * Vector3.new(side * (1.5 + 3.9 * math.sin(a * 2)), 0, 1 - 6.5 * a * a - 2 * a))
			end
			d:path(horn, 2 * seen, 0.2, COAL, seen, seen, "smooth")
			d:path(horn, 0.7 * seen, 0.08, BLOOD, 0.9 * seen, seen)
			local eye = cf * CFrame.new(side * 1.6, 0.6, 2.2) * CFrame.Angles(0, side * 0.42, 0)
			d:ball(eye, Vector3.new(2.2, 0.4, 0.8) * seen, BLOOD, seen)
			d:ball(eye * CFrame.new(0, 0.25, 0), Vector3.new(1.3, 0.3, 0.32) * seen, S.white, seen)
		end
	end
	if crown > 0 then
		S.wave(d, flat(at, floor + 0.12), Ease.at(crown, 0, 0.8), 4, 40, 5, c.color.main, 1, COAL)
		if crown < 0.4 then
			S.star(d, c, at + UP * 9, 24 * Ease.pop(crown / 0.4, 0.25), HOT, 1 - crown / 0.4, 0, 10, 0.07, BLOOD)
		end
		S.glyph(d, flat(at, floor + 0.04), 13, c.color.main, gone, t, Ease.outQuint(Ease.at(crown, 0, 0.35)), 5)
		rank(d, c, at + UP * (6.5 + 0.4 * math.sin(t * 2.4)), "SS", 5, plan.wide * calm * 1.2 + 1, crown / 0.24, 1 - Ease.at(crown, 1.9, 2.5))
	end
	d:light(at + UP * 5, if crown > 0 then HOT else BLOOD, 50, 3 * gone)
end

-- ───────────── the entries ─────────────
local entries: { [string]: any } = {
	["forge.hit"] = { length = 0.9, draw = blow, cues = { { 0, "sound", "forge.hit" }, { 0, "shake", 0.08 } } },
	["forge.devil"] = {
		length = PLANS.devil.length, draw = devil,
		cues = {
			{ 0, "sound", "forge.devil" }, { 0.05, "shake", 0.15 }, { 1.1, "shake", 0.25 }, { 0.1, "vignette", 0.55, "8A0F20" },
			{ PLANS.devil.first, "shake", 0.8 }, { PLANS.devil.first, "split", 1 }, { PLANS.devil.crown, "flash", "light" }, { PLANS.devil.crown, "shake", 0.5 },
		},
	},
}
for word, plan in PLANS do
	if word ~= "devil" then
		local cues: { any } = { { 0, "sound", "forge." .. word } }
		if plan.order >= 5 then
			table.insert(cues, { plan.crown, "shake", 0.08 * (plan.order - 3) })
		end
		if plan.order >= 7 then
			table.insert(cues, { plan.first, "shake", 0.3 })
			table.insert(cues, { plan.crown, "flash", "light" })
			table.insert(cues, { plan.crown, "split", 0.7 })
		end
		entries["forge." .. word] = { length = plan.length, draw = result(word, plan), cues = cues }
	end
end

return entries
