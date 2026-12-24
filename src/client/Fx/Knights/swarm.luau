--!strict
-- What the small ones of each land look like when they come, jump and burst: paper, coal, sea, wind and ice. The ink ones of
-- the first land are in Common/blot. They come by the dozen, so everything here is made of very little.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Sea = require(script.Parent.Parent.Bosses.Parts.sea)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local rand = Ease.rand
local hex = Color3.fromHex
local UP = Vector3.yAxis

type Bits = { color: Color3, color2: Color3, mat: string, kind: string, gravity: number }
type Look = { id: string, kind: string, ring: Color3, bits: Bits?, come: (any, number, any) -> (), rest: ((any, number, Vector3, number, number) -> ())?, boom: string, cry: string }

local PAGE, RED = hex("F2E9D3"), hex("C2454A")
local COAL, FIRE = hex("1D1719"), hex("F0641E")
local WIND = { hex("6E9486"), hex("DCE8E2") }
local FROST = { { hex("3E5E90"), hex("9CC0E8") }, { hex("BFDCEB"), hex("F0F7FF") } }

-- a hole that opens in the floor and closes again
local function hole(t: number): number
	return Ease.back(Ease.at(t, 0, 0.16)) * (1 - Ease.inCubic(Ease.at(t, 0.4, 0.75)))
end

local KINDS: { Look } = {
	{
		id = "crumple", kind = "paper", ring = hex("EFE3C8"), boom = "paper.burst", cry = "paper.cut",
		-- a sheet lies on the floor, folds up at its corners and is gone
		come = function(d, t, c)
			local open = hole(t)
			for i = 0, 3 do
				local fold = Ease.at(t, 0.08, 0.3) * 100
				local flap = CFrame.new(c.to + UP * 0.1) * CFrame.Angles(0, c.seed + i * math.pi / 2, 0) * CFrame.new(0, 0, -0.5 * open) * CFrame.Angles(math.rad(fold), 0, 0)
				d:box(flap * CFrame.new(0, 0, -0.6 * open), Vector3.new(1.3 * open, 0.05, 1.2 * open), PAGE, open, "smooth")
			end
			S.scraps(d, c.to + UP * 0.4, t - 0.1, { n = 4, seed = c.seed, speed = 11, up = 9, size = 0.55, life = 0.6, color = PAGE, color2 = RED, fall = 7 })
		end,
		rest = function(d, t, at, size, seed)
			S.scraps(d, at, t, { n = 10, seed = seed, speed = 14 * size, up = 7, size = 0.7 * size, life = 0.95, color = PAGE, color2 = RED, fall = 4 })
		end,
	},
	{
		id = "cinder", kind = "fire", ring = hex("FFB13A"), boom = "fire.burst", cry = "fire.charge",
		bits = { color = COAL, color2 = FIRE, mat = "smooth", kind = "box", gravity = 62 },
		-- the floor cracks and glows, and spits it out
		come = function(d, t, c)
			local open = hole(t)
			S.cracks(d, c.to, 2.1, 5, open, COAL, FIRE, open, c.seed, 2)
			if t < 0.14 then
				d:emit("embers", CFrame.new(c.to + UP * 0.3), Vector3.new(1, 0.3, 1), 0.6, 1.6)
			end
		end,
		rest = function(d, t, at, size)
			if t < 0.1 then
				d:emit("embers", CFrame.new(at), Vector3.one * size, 0.8 * size, 1.6)
			end
		end,
	},
	{
		id = "brine", kind = "water", ring = hex("BFE3E8"), boom = "water.splash", cry = "water.cast",
		bits = { color = hex("2E8FA3"), color2 = hex("DFF2F4"), mat = "smooth", kind = "ball", gravity = 64 },
		-- a single jet out of the wet floor
		come = function(d, t, c)
			d:disc(CFrame.new(c.to + UP * 0.08), 1.7 * hole(t), hex("14414E"), 0.7)
			Sea.jet(d, c.to, t - 0.04, 0.9, 3.6, c.seed)
		end,
	},
	{
		id = "gust", kind = "wind", ring = hex("DCE8E2"), boom = "air.burst", cry = "air.cast",
		-- a small twister stands up
		come = function(d, t, c)
			local up = Ease.outCubic(Ease.at(t, 0, 0.3))
			Blow.screw(d, CFrame.new(c.to) * CFrame.Angles(math.pi / 2, 0, 0), -3.4 * up, 1.5, 1.1, t * 17 + c.seed, 0.5, WIND, 1 - Ease.at(t, 0.4, 0.72), "soft")
			if t < 0.12 then
				d:emit("dust", CFrame.new(c.to + UP * 0.3), Vector3.new(1.6, 0.3, 1.6), 0.5, 1.2)
			end
		end,
		rest = function(d, t, at, size, seed)
			S.scraps(d, at, t, { n = 8, seed = seed, speed = 17 * size, up = 8, size = 0.75 * size, life = 0.95, color = RED, color2 = PAGE, fall = 2.5 })
		end,
	},
	{
		id = "rime", kind = "ice", ring = hex("CFE6F2"), boom = "frost.shatter", cry = "frost.crack",
		bits = { color = hex("9CC0E8"), color2 = hex("F0F7FF"), mat = "ice", kind = "box", gravity = 58 },
		-- crystals break through the floor around it
		come = function(d, t, c)
			local up = Ease.back(Ease.at(t, 0, 0.14)) * (1 - Ease.inCubic(Ease.at(t, 0.42, 0.72)))
			for i = 1, if d.low then 2 else 3 do
				local a = c.seed + i * 2.1
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				Blow.shards(d, c.to + out * 1.1, out, 1.5, up, FROST, 1, c.seed + i, 1)
			end
			d:disc(CFrame.new(c.to + UP * 0.07), 1.9 * hole(t), hex("CFE6F2"), 0.5)
		end,
	},
}

-- It bursts: streaks and dust of its own kind, a ring over the floor, pieces in the air
local function burst(d: any, t: number, at: Vector3, look: Look, size: number, seed: number)
	if t < 0 then
		return
	end
	local bits = look.bits
	Blow.land(d, at + UP * 0.5, t, 3.1 * size, look.kind, seed)
	S.wave(d, CFrame.new(at + UP * 0.2), Ease.at(t, 0, 0.32), 0.7, 3.9 * size, 0.6 * size, look.ring, 0.95)
	if bits then
		d:sparks(at + UP, t, {
			n = if d.low then 4 else 9, seed = seed, color = bits.color, color2 = bits.color2, speed = 17 * size, spread = 0.75, gravity = bits.gravity,
			size = 0.36 * size, long = if bits.kind == "box" then 1.9 else 1.2, life = 0.6, mat = bits.mat, kind = bits.kind,
		})
	end
	if look.rest then
		look.rest(d, t, at + UP, size, seed)
	end
end

local Swarm: { [string]: any } = {}
for _, look in KINDS do
	local id = look.id
	Swarm[id .. ".come"] = {
		length = 0.8,
		draw = look.come,
		cues = { { 0, "sound", "blot.come" }, { 0.1, "sound", look.cry }, { 0.16, "sound", "blot.chirp" } },
	}
	Swarm[id .. ".attack"] = {
		length = 1.6,
		draw = function(d: any, t: number, c: any)
			burst(d, t - c.hit, c.to, look, c.attack.radius / 3.2, c.seed + rand(c.seed))
		end,
		cues = { { 0.2, "sound", "blot.jump" }, { "hit", "sound", "blot.bite" }, { "hit", "sound", look.boom } },
	}
	Swarm[id .. ".pop"] = {
		length = 1,
		draw = function(d: any, t: number, c: any)
			burst(d, t, c.to, look, 0.85, c.seed)
		end,
		cues = { { 0, "sound", "blot.pop" }, { 0, "sound", look.boom } },
	}
end
return Swarm
