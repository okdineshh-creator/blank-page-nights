--!strict
-- Power Level Grinding: a stepped hill of old stone. A level has two steps: its four free stations, and behind and above
-- them its four for Robux. The Rebirth Bell hangs on the top, with a station for every rebirth.
-- The stone is bare here. What a station is and pays is in Rules/Yard, and every phone builds those that its player has
-- reached (Controllers/Stands), so nobody sees a heap of stations that are closed anyway.
local Kit = require(script.Parent.Kit)
local Land = require(script.Parent.Land)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
type W = Kit.Kit

local Grinding = {}

-- the hill in its own numbers: +z goes up the hill, +x is the left side for somebody who walks in
local STEPS, RISE, DEEP, RUN = 6, 7, 22, 9 -- how many, how high and deep each is, and how far its stairs reach out
local FIRST = 10 -- where the first step begins
local WIDE = 132
local LANE = 8 -- half the width of the stairs
local TOP = FIRST + STEPS * DEEP
-- Where the stations of a step stand. The two weakest free ones stand beside the stairs: they are what somebody new sees
-- first. Those for Robux look out between the free ones in front of them, the weakest on the left.
local ROWS = { { 18, -18, 46, -46 }, { 57, 32, -32, -57 } }
local AHEAD = 7 -- the beast's place, counted from the front edge of a step

-- the ground the hill needs, for the land under it and the trees around it: x, z -> how far outside. In the town's own numbers
Grinding.at = { x = 104, z = 84 }
function Grinding.outside(x: number, z: number): number
	return Land.box(x, z, 84, 104 + TOP + 40, 17, 151, 8)
end

-- the colour of each level: the magic of the land where it is fought
local MAGIC = { "FFB03C", "46CE86", "FF5A24" }

local function palette(w: W)
	for i, m in MAGIC do
		w:palette({ ["court" .. i] = m .. " light neon", ["cloth" .. i] = m .. " cloth fabric" })
	end
	w:palette({
		stepWall = "4E4C52 wall darkblocks", stepWallB = "5E5B60 wall darkblocks", stepFloor = "77736C path slate", stepFloorB = "86817A path limestone", stepTrim = "A39C8E trim limestone",
		padGold = "D6A23A light metal", padGoldPale = "FFE3A0 light neon",
	})
end

-- ───────────── the steps ─────────────

-- The stairs up to a step. Phones write the level on the stone that rises with them, so it can be read from below.
-- A weak phone draws a ramp instead of the steps.
local function stairs(w: W, i: number, glow: string, lit: boolean)
	local tilt = math.deg(math.atan2(RISE, RUN))
	w:put(0, 0, -RUN, 0, function()
		w:wedge(LANE * 2, RISE, RUN, 0, 0, RUN / 2, "stepFloor", { shade = false })
		w:fine(function()
			for k = 1, 4 do
				w:on(LANE * 2, RISE / 4, RUN / 4 + 0.1, 0, RISE / 4 * (k - 1), (k - 0.5) * RUN / 4, if k % 2 == 0 then "stepFloor" else "stepFloorB", { shade = false })
			end
		end)
		for side = -1, 1, 2 do
			w:box(1.6, 1.2, math.sqrt(RISE * RISE + RUN * RUN) + 1.4, side * (LANE + 0.8), RISE / 2 + 0.5, RUN / 2, "stepTrim", { r = { -tilt, 0, 0 } })
		end
	end)
	-- what feet stand on is smooth
	w:put(0, RISE / 2, -RUN / 2, 0, function()
		w:mark("floor", 0, -0.42, 0, { LANE * 2, 1, math.sqrt(RISE * RISE + RUN * RUN) + 0.6 })
		-- the words float just in front of the edges of the steps, so that no step cuts them in half
		w:put(0, RISE / 4 * math.cos(math.rad(tilt)) + 0.2, -0.2, 0, function()
			w:mark(string.format("Row%02d", i), 0, 0, 0, { 15, 8, 0.1 })
		end, 90)
	end, -tilt)
	-- a lamp on each side of the way
	for side = -1, 1, 2 do
		w:put(side * (LANE + 1), RISE, 1, 0, function()
			w:on(2.2, 4.6, 2.2, 0, 0, 0, "stepWallB")
			w:fine(function()
				w:on(2.8, 0.6, 2.8, 0, 4.6, 0, "stepTrim")
			end)
			w:moving("bob", 0.25, 3, function()
				w:box(1.2, 1.2, 1.2, 0, 6.6, 0, glow, { r = { 45, 0, 45 }, shade = false })
			end, 0, w:tempo())
		end)
	end
	if lit then
		w:light(0, RISE + 7, 3, glow, 28, 0.9)
	end
end

-- One step with its wall, floor and edge. i counts from the bottom.
local function step(w: W, i: number, z: number, deep: number, glow: string)
	local half = WIDE / 2
	w:on(WIDE, RISE * i + 1, deep, 0, -1, z + deep / 2, "stepWall", { solid = true, shade = true })
	w:put(0, RISE * i, z, 0, function()
		w:on(WIDE, 0.12, deep, 0, 0, deep / 2, "stepFloor", { shade = false })
		w:fine(function()
			-- worn slabs in the floor
			for _ = 1, 8 do
				w:on(w:rand(5, 9), 0.1, w:rand(4, 7), w:rand(-half + 6, half - 6), 0.08, w:rand(3, deep - 3), "stepFloorB", { r = { 0, w:rand(-2, 2), 0 }, tint = w:rand(-0.1, 0.06), shade = false })
			end
		end)
		w:on(WIDE - 1, 0.7, 1.4, 0, -0.5, 0.4, "stepTrim")
		w:on(WIDE - 4, 0.16, 0.2, 0, -1.4, -0.12, glow, { shade = false })
	end)
	-- the wall under the edge, behind the row below
	w:put(0, RISE * (i - 1), z, 0, function()
		w:fine(function()
			for _, x in { 20, 44, 62 } do
				for side = -1, 1, 2 do
					w:on(1.8, RISE - 0.5, 1, side * x, 0, -0.4, "stepWallB")
				end
			end
		end)
		Stone.relief(w, WIDE - 30, RISE - 1, 0, -0.2, 5, "stepWallB")
	end)
	w:put(0, RISE * (i - 1), z, 0, function()
		stairs(w, i, glow, i == 1 or i == 4)
	end)
	w:mark(string.format("Way%02d", i), 0, RISE * i, z + 5, { 12, 0.2, 6 }, 180)
end

-- a fire on a pillar at each end of a step
local function ends(w: W, i: number, cloth: string)
	for side = -1, 1, 2 do
		w:put(side * (WIDE / 2 - 1.4), RISE * i, 2, 0, function()
			w:on(3.4, 9.6, 3.4, 0, 0, 0, "stepWallB")
			w:post(2.9, 1.1, 0, 9.8, 0, "rustIron")
			w:put(0, 11.6, 0, 0, function()
				w:moving("sway", 7, 0.5, function()
					w:box(1.3, 1.6, 1.3, 0, 0, 0, "fire", { r = { 35, 20, 45 }, shade = false })
				end, 0, w:tempo())
			end)
			w:fine(function()
				w:on(4.2, 0.8, 4.2, 0, 9, 0, "stepTrim")
			end)
			w:put(0, 8, -1.9, 0, function()
				w:moving("cloth", 1, 3, function()
					w:box(2.6, 6.4, 0.14, 0, -3.2, 0, cloth, { tint = -0.3 })
				end, 7, w:tempo())
			end)
		end)
	end
end

-- ───────────── all of it ─────────────

-- The arch faces the town, so its name can be read from the square.
local function arch(w: W)
	for side = -1, 1, 2 do
		w:put(side * 14, 0, 0, 0, function()
			Stone.tower(w, 9, 38, { windows = 1, glass = "lit" })
			w:put(0, 27, -5.4, 0, function()
				Stone.banner(w, 5, 16, "clothA", function()
					Stone.emblem(w, 3.4, "clothTrim", true)
				end)
			end)
		end)
	end
	w:put(0, 20, 0, 0, function()
		Stone.arch(w, 20, 8.4, 3, 6, 9, "stone")
		w:fine(function()
			Stone.arch(w, 26, 12, 1.2, 7, 9, "trimStone")
		end)
	end)
	-- the name on a dark board with a golden rim
	w:put(0, 35.5, -7.4, 0, function()
		w:box(45, 9.4, 1, 0, 0, 0.5, "padGold")
		w:box(43.6, 8, 1, 0, 0, 0.2, "hole", { shade = false })
		w:sign(41, 6, 0, 0, -0.36, "Power Level Grinding", "sealPale", "title")
		for side = -1, 1, 2 do
			w:box(2.4, 2.4, 1.6, side * 22.5, 0, 0, "padGold", { r = { 0, 0, 45 } })
			w:box(1, 1, 1.8, side * 22.5, 0, -0.1, "padGoldPale", { r = { 0, 0, 45 }, shade = false })
		end
	end)
end

-- bell(w) draws the Rebirth Bell, the same one that hangs in the town.
function Grinding.build(w: W, bell: () -> ())
	palette(w)
	-- the edge of the place, high enough for its top
	w:put(0, 44, 0, 0, function()
		w:fence({ { 150, 149 }, { 284, 149 }, { 284, 19 }, { 150, 19 } })
	end)
	w:object(86, 0, 81, 90, function()
		arch(w)
	end)
	w:object(Grinding.at.x, 0, Grinding.at.z, 90, function()
		-- the ground in front of the hill, where "Grind" brings you
		w:on(WIDE, 0.6, 24, 0, -0.5, -4, "stepFloorB", { shade = false })
		w:mark("Grind", 0, 0, -6, { 8, 0.2, 8 }, 180)
		local function station(name: string, x: number)
			w:mark(name, x, 0, AHEAD, { 11, 0.2, 9 }, 180)
		end
		for i = 1, STEPS do
			local z, level = FIRST + (i - 1) * DEEP, (i + 1) // 2
			step(w, i, z, DEEP, "court" .. level)
			ends(w, i, "cloth" .. level)
			w:put(0, RISE * i, z, 0, function()
				local row = ROWS[(i - 1) % #ROWS + 1]
				for k, x in row do
					station(string.format("Station%02d", (i - 1) * #row + k), x)
				end
			end)
		end
		-- the top: the bell in the middle of its light, two stations of the rebirths on each side, the old sword behind it
		step(w, STEPS + 1, TOP, 40, "homeGlow")
		w:put(0, RISE * (STEPS + 1), TOP, 0, function()
			w:put(0, 0, 21, 0, bell)
			w:cyl(3.4, 90, 0, 45, 21, "homePale", { a = 0.1, shade = false })
			w:put(0, 0, 4, 0, function()
				for k, x in { 46, 25, -25, -46 } do
					station("StationR" .. k, x)
				end
			end)
			w:put(0, -8, 37, 14, function()
				Relic.sword(w, 84, "sealLight")
			end, 4, 3)
		end)
	end)
end

return Grinding
