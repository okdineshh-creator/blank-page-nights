--!strict
-- The stone under a station of Power Level Grinding: a round for its target, and in front of it the plate on which its player
-- stands. Those for Robux are of metal, higher, and have a lamp on each side. Controllers/Stands puts it on the hill.
local Kit = require(script.Parent.Parent.Kit)
local Yard = require(script.Parent.Parent.Rules.Yard)
local Ease = Kit.Ease

type Kind = {
	main: string, top: string, rim: string, mat: string, glow: string,
	wide: number, high: number, -- of the round
	lamps: number, -- how high they stand, 0 = none
	lights: number, -- that rise from it
}
local STONE = { main = "77736C", top = "86817A", rim = "A39C8E", mat = "stone", glow = "FFD488", wide = 10.6, high = 0.36, lamps = 0, lights = 0 }
local KINDS: { [string]: Kind } = {
	free = STONE,
	rebirth = { main = "4B4660", top = "5C5676", rim = "8C82B4", mat = "stone", glow = "B8ACFF", wide = 11, high = 0.5, lamps = 2.4, lights = 5 },
	robux10 = { main = "3E434F", top = "4A5262", rim = "7C90AE", mat = "metal", glow = "A8D4FF", wide = 11, high = 0.9, lamps = 2.6, lights = 5 },
	robux20 = { main = "5B6273", top = "6E7688", rim = "C6CEDF", mat = "metal", glow = "E4EEFF", wide = 11.4, high = 0.9, lamps = 3, lights = 7 },
	robux30 = { main = "4E1621", top = "661C2B", rim = "D2415A", mat = "metal", glow = "FF6A80", wide = 11.8, high = 0.9, lamps = 3.4, lights = 9 },
	premium = { main = "6A4614", top = "85591B", rim = "F0B02E", mat = "metal", glow = "FFE3A0", wide = 13, high = 0.9, lamps = 4.8, lights = 14 },
}

local Pad = {}

Pad.plate = { wide = 9.6, deep = 6.6, high = 0.34 } -- where the player stands
local PLATE = -Yard.reach -- it lies this far in front of the target

function Pad.high(kind: string): number
	return KINDS[kind].high
end
function Pad.glow(kind: string): Color3
	return Color3.fromHex(KINDS[kind].glow)
end

local function lamp(s: any, k: Kind, side: number)
	local x, z = side * (Pad.plate.wide / 2 + 1.5), PLATE - 1.4
	s:box("Root", { 1.5, k.lamps, 1.5 }, { x, k.lamps / 2, z }, "main", { mat = "stone" })
	s:box("Root", { 1.9, 0.4, 1.9 }, { x, k.lamps + 0.2, z }, "rim", { mat = k.mat, d = 2 })
	s:box("Root", { 1.9, 0.4, 1.9 }, { x, 0.2, z }, "rim", { mat = k.mat, d = 2 })
	local name = if side < 0 then "LampL" else "LampR"
	s:bone(name, "Root", { x, k.lamps + 1.6, z })
	s:box(name, { 0.8, 0.8, 0.8 }, { 0, 0, 0 }, "glow", { mat = "neon", rot = { 45, 0, 45 } })
end

local sheets: { [string]: any } = {}

-- The finished model of one kind of station: free rebirth robux10 robux20 robux30 premium. Faces its player.
function Pad.sheet(kind: string): any
	if sheets[kind] then
		return sheets[kind]
	end
	local k = KINDS[kind]
	local s = Kit.Sheet.new("pad" .. kind)
	s:palette({ main = k.main, top = k.top, rim = k.rim, glow = k.glow })
	-- under the target
	s:cyl("Root", k.wide, k.high - 0.06, { 0, k.high / 2 - 0.03, 0 }, "rim", { mat = k.mat })
	s:cyl("Root", k.wide - 1.6, k.high, { 0, k.high / 2, 0 }, "main", { mat = "stone" })
	-- under the player
	local p = Pad.plate
	s:box("Root", { p.wide + 0.9, p.high - 0.08, p.deep + 0.9 }, { 0, p.high / 2 - 0.04, PLATE }, "rim", { mat = k.mat })
	s:box("Root", { p.wide, p.high, p.deep }, { 0, p.high / 2, PLATE }, "main", { mat = "stone" })
	-- the way from one to the other
	s:box("Root", { 3.4, 0.2, 5 }, { 0, 0.1, PLATE / 2 }, "top", { mat = "stone", d = 2 })
	if k.lamps > 0 then
		lamp(s, k, -1)
		lamp(s, k, 1)
		s:clip("idle", { length = 4, loop = true, waves = { { "LampL", "y", 0.18, 3 }, { "LampR", "y", 0.18, 3, 0.5 } } })
	else
		s:clip("idle", { length = 4, loop = true, keys = {} })
	end
	-- it comes up out of the hill
	s:clip("appear", { length = 0.9, keys = { Root = { { 0, 0, 0, 0, y = -5 }, { 0.6, 0, 0, 0, y = 0.3, e = "out" }, { 0.9, 0, 0, 0 } } } })
	if k.lights > 0 then
		local glow = Color3.fromHex(k.glow)
		s:aura(function(d, t, c)
			d:motes(c.root * CFrame.new(0, k.high, 0), t, { n = k.lights, radius = k.wide / 2, height = 9, color = glow, size = 0.2, period = 3.2 })
			local x = t % 2.4 / 2.4
			if x < 0.7 then
				d:ring(c.root * CFrame.new(0, k.high + 0.05, 0), k.wide / 2 * (0.55 + 0.6 * Ease.outCubic(x / 0.7)), 0.3 * (1 - x / 0.7), glow, 0.8 * (1 - x / 0.7))
			end
		end)
	end
	sheets[kind] = s:finish()
	return sheets[kind]
end

return Pad
