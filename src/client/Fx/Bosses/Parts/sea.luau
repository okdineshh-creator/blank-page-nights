--!strict
-- Water for the bosses of Saltstair Harbor and snow for Mirrorwinter: waves with a dark back and a torn edge, jets, crowns of water.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)

local Ease = Kit.Ease
local hex = Color3.fromHex
local UP = Vector3.yAxis
local SEA, DEEP, NIGHT = hex("2C7EA6"), hex("14405E"), hex("0B2436")
local FOAM, SPRAY = hex("AEBFC5"), hex("6FAFC4")
local BODY = { { DEEP, SEA, DEEP }, { NIGHT, DEEP, SEA } }
local CREST, TORN, JET = { FOAM, SPRAY, FOAM }, { SPRAY, FOAM }, { DEEP, SEA, SPRAY, FOAM }
local FULL, SOFT, TAIL = { 0.35, 1, 1, 0.35 }, { 0, 1, 1, 0 }, { 0.9, 0.8, 0 }

type Tone = { body: { { Color3 } }, crest: { Color3 }, torn: { Color3 } }
local WATER: Tone = { body = BODY, crest = CREST, torn = TORN }
local COLD, SNOW, WHITE = hex("4C6A90"), hex("8FB0CC"), hex("DCE8F0")
local Sea = {
	back = BODY[1],
	torn = TORN,
	snow = { body = { { COLD, SNOW, COLD }, { hex("35507A"), COLD, SNOW } }, crest = { WHITE, SNOW, WHITE }, torn = { SNOW, WHITE } } :: Tone,
}

-- one piece of a wave that leans the way it runs (the look direction): a dark back, a bright torn edge, foam blown off it
function Sea.surf(d: any, at: CFrame, w: number, h: number, seed: number, torn: number, tone: Tone?)
	if h < 0.2 then
		return
	end
	local look = tone or WATER
	local body = look.body[seed % 2 + 1]
	local rise = h * (0.75 + 0.25 * math.sin(seed * 1.7))
	local function shape(up: number, ahead: number): (Vector3, Vector3, Vector3, Vector3)
		return at * Vector3.new(-w * 0.66, up, 0), at * Vector3.new(-w * 0.26, up + rise * 0.7, -ahead), at * Vector3.new(w * 0.2, up + rise * 0.8, -ahead), at * Vector3.new(w * 0.66, up, 0)
	end
	local p, q, r, s = shape(h * 0.22, h * 0.2)
	d:lick(p, q, r, s, h * 1.5, h * 1.5, body, FULL, 1, "dark")
	d:lick(p, q, r, s, h * 0.7, h * 0.7, body, FULL, 0.95, "ink")
	p, q, r, s = shape(h * 0.62, h * 0.4)
	d:lick(p, q, r, s, h * 0.42, h * 0.42, look.crest, SOFT, 1, "soft")
	for k = 1, if d.low then 0 else torn do
		local x = (k - (torn + 1) / 2) * 0.4 + 0.2 * math.sin(seed * 2.3)
		local foot = at * Vector3.new(x * w, h * 0.85, -h * 0.3)
		local tip = at * Vector3.new(x * w * 1.1, h * (1.5 + 0.3 * math.sin(seed * 2.7 + k)), -h * 0.95)
		d:lick(foot, foot:Lerp(tip, 0.3) + UP * h * 0.2, foot:Lerp(tip, 0.7) + UP * h * 0.2, tip, h * 0.5, 0.1, look.torn, TAIL, 0.85, "soft")
	end
end

-- water shot straight up out of the floor. age in seconds, h how high, lean: where its tip hangs over, 0 to 1
function Sea.jet(d: any, foot: Vector3, age: number, wide: number, h: number, seed: number, lean: Vector3?)
	if age <= 0 or age > 0.8 then
		return
	end
	local up = Ease.outCubic(math.min(1, age / 0.16)) * (1 - Ease.inQuad(Ease.at(age, 0.3, 0.8)))
	local over = (lean or Vector3.new(math.sin(seed * 2.1) * 0.14, 0, math.cos(seed * 1.3) * 0.14)) * h
	local tip = foot + UP * h * up + over * (0.4 + age)
	if h * up > 0.4 then
		local b1, b2 = foot + UP * h * up * 0.45, foot + UP * h * up * 0.9 + over * 0.3
		d:lick(foot, b1, b2, tip, wide * 1.7, wide * 0.7, JET, FULL, 1, "dark")
		d:lick(foot, b1, b2, tip, wide * 0.9, wide * 0.24, JET, FULL, 1, "ink")
		d:lick(foot:Lerp(b1, 0.4), b1, b2, tip + UP * h * 0.1 * up, wide * 0.4, wide * 0.14, TORN, FULL, 0.9, "soft")
	end
end

-- a crown of water around a place. age in seconds, r how wide, h how high, n how many jets
function Sea.crown(d: any, at: CFrame, age: number, r: number, h: number, n: number)
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local turn = at * CFrame.Angles(0, i * 6.283 / n + (i % 3) * 0.12, 0)
		local foot = turn * Vector3.new(0, -0.3, -r * (0.55 + 0.45 * Ease.outCubic(math.clamp(age / 0.4, 0, 1))))
		Sea.jet(d, foot, age, r * 0.42, h * (0.75 + 0.45 * math.abs(math.sin(i * 2.3))), i, turn.LookVector * 0.55)
	end
	if age > 0 and age < 0.14 then
		d:emit("spray", at, Vector3.new(r, 0.4, r), r / 5, 2.6)
		d:emit("mist", at, Vector3.new(r * 1.4, 0.6, r * 1.4), r / 4, 3)
	end
end

return Sea
