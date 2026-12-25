--!strict
-- How deep an ultimate goes. A common beast gets a quick, small one. The top rank gets a whole scene in several layers
-- that leaves the ground burning. Numbers only: the server times the damage with them, phones time the picture.
-- All times are seconds after the tap, except `blows`, `stay` and `after`, which count from the first blow.
local Content = require(script.Parent.Parent.Content)

export type Depth = {
	level: number, -- 1 shallow to 6 deep, 7 a devil. 0 for a book's own burst
	open: number, -- the book, before the beast's own scene begins
	hit: number, -- the first blow
	hold: number, -- the camera is back with the player, enemies move again
	safe: number, -- the caster cannot be hurt until then
	blows: { { at: number, share: number } }, -- every blow and its share of the damage
	after: number, -- how long the ground stays marked
	burn: number, -- share of the ultimate's damage that this ground deals each second
	radius: number, -- how far the burning ground reaches
	camera: boolean, -- does the camera leave the player
	realm: boolean, -- does the place turn into the beast's own world
}

local Depth = {}

local ONE = { { at = 0, share = 1 } }

Depth.By = {
	common = { level = 1, open = 0.15, hit = 0.8, hold = 1.5, safe = 1.7, blows = ONE, after = 2.5, burn = 0, radius = 10, camera = false, realm = false },
	uncommon = { level = 2, open = 0.2, hit = 0.9, hold = 1.7, safe = 1.9, blows = ONE, after = 3, burn = 0, radius = 12, camera = false, realm = false },
	rare = { level = 3, open = 0.6, hit = 2.2, hold = 3.4, safe = 3.7, blows = ONE, after = 5, burn = 0, radius = 16, camera = true, realm = true },
	epic = { level = 4, open = 0.7, hit = 2.5, hold = 3.9, safe = 4.2, blows = { { at = 0, share = 0.75 }, { at = 0.55, share = 0.25 } }, after = 6, burn = 0.015, radius = 18, camera = true, realm = true },
	legendary = {
		level = 5, open = 0.8, hit = 2.8, hold = 4.5, safe = 4.8, after = 8, burn = 0.02, radius = 20, camera = true, realm = true,
		blows = { { at = 0, share = 0.6 }, { at = 0.5, share = 0.15 }, { at = 1.1, share = 0.25 } },
	},
	mythic = {
		level = 6, open = 0.8, hit = 3, hold = 5, safe = 5.3, after = 10, burn = 0.02, radius = 22, camera = true, realm = true,
		blows = { { at = 0, share = 0.6 }, { at = 0.5, share = 0.15 }, { at = 1.2, share = 0.25 } },
	},
	-- a devil stands above every rank
	devil = {
		level = 7, open = 0.8, hit = 3, hold = 5.6, safe = 5.9, after = 12, burn = 0.025, radius = 26, camera = true, realm = true,
		blows = { { at = 0, share = 0.5 }, { at = 0.5, share = 0.1 }, { at = 1.2, share = 0.15 }, { at = 1.9, share = 0.25 } },
	},
} :: { [string]: Depth }

-- A grimoire's own burst, and the short one that auto-farm uses in waves.
Depth.Burst = { level = 0, open = 0, hit = 1.15, hold = 1.9, safe = 2.4, blows = ONE, after = 3, burn = 0, radius = 14, camera = true, realm = false } :: Depth
Depth.Short = { level = 0, open = 0, hit = 0.35, hold = 0.6, safe = 1.1, blows = ONE, after = 1.5, burn = 0, radius = 12, camera = false, realm = false } :: Depth

-- Is this attack one that has a depth at all?
function Depth.is(id: string): boolean
	return string.find(id, "%.ultimate$") ~= nil or string.find(id, "%.burst$") ~= nil
end

-- id: "puddle.ultimate" or "water.burst". short: the quick one of auto-farm.
function Depth.of(id: string, short: boolean?): Depth
	if short then
		return Depth.Short
	end
	local beast = Content.beast[string.match(id, "^(.-)%.ultimate$") or ""]
	if beast then
		if (beast :: any).depth then -- one whose scene is longer brings its own numbers in its row
			return (beast :: any).depth
		end
		return if (beast :: any).rank == "DEVIL" then Depth.By.devil else Depth.By[beast.rarity] or Depth.By.rare
	end
	return Depth.Burst
end

return Depth
