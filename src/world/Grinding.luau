--!strict
-- Power Level Grinding: a stepped hill of old stone. Each step is one level with a row of eight stations, four free ones left
-- of the stairs and four for Robux right of them. The Rebirth Bell hangs on the top, with a station for every rebirth.
-- What a station is and pays is in Rules/Yard. Phones write the names on the stairs and stand the targets on the pads.
local Kit = require(script.Parent.Kit)
local Land = require(script.Parent.Land)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
type W = Kit.Kit

local Grinding = {}

-- the hill in its own numbers: +z goes up the hill, +x is the left side for somebody who walks in
local LEVELS, RISE, DEEP, RUN = 6, 7, 22, 9 -- steps, how high and deep each is, and how far its stairs reach out
local FIRST = 10 -- where the first step begins
local WIDE = 132
local LANE = 8 -- half the width of the stairs
local TOP = FIRST + LEVELS * DEEP
local ROW = { 16, 30, 44, 58, -58, -44, -30, -16 } -- the first free one and the golden one stand beside the stairs
local AHEAD = 7 -- the beast's place, counted from the front edge of a step
local REACH = 8 -- the target stands this far behind it, as in Rules/Yard

-- the ground the hill needs, for the land under it and the trees around it: x, z -> how far outside. In the town's own numbers
Grinding.at = { x = 104, z = 84 }
function Grinding.outside(x: number, z: number): number
	return Land.box(x, z, 84, 104 + TOP + 40, 17, 151, 8)
end

-- two colours for each level: the magic of the land where it is fought
local MAGIC = { { "FFB03C", "FFD488" }, { "46CE86", "A4F0C4" }, { "FF5A24", "FF9A66" }, { "22BCCC", "8CECF4" }, { "7C6AF6", "B8ACFF" }, { "7CCAF4", "C8EEFF" } }

local function palette(w: W)
	for i, m in MAGIC do
		w:palette({ ["court" .. i] = m[1] .. " light neon", ["court" .. i .. "Pale"] = m[2] .. " light neon", ["cloth" .. i] = m[1] .. " cloth fabric" })
	end
	w:palette({
		stepWall = "4E4C52 wall darkblocks", stepWallB = "5E5B60 wall darkblocks", stepFloor = "77736C path slate", stepFloorB = "86817A path limestone", stepTrim = "A39C8E trim limestone",
		padIron = "56687E trim metal", padSilver = "B9C2D4 trim metal", padRuby = "8E1C30 trim metal", padGold = "D6A23A light metal", padGoldPale = "FFE3A0 light neon", carpet = "8E1E2C cloth fabric",
	})
end

-- ───────────── stations ─────────────

local METAL = { "padIron", "padSilver", "padRuby", "padGold" }

local function mark(w: W, name: string)
	w:mark(name, 0, 0, AHEAD, { 11, 0.2, 9 }, 180)
end

-- a round of worn stone where the target stands, and a plate for the beast. x = 0 is the middle, z = 0 the edge of the step
local function free(w: W)
	w:post(10.6, 0.5, 0, -0.14, AHEAD + REACH, "stepTrim", { shade = false })
	w:fine(function()
		w:post(8.8, 0.5, 0, 0, AHEAD + REACH, "stepFloor", { shade = false })
		w:on(8.6, 0.34, 0.5, 0, 0, AHEAD - 5, "stepTrim", { shade = false })
	end)
end

-- the same in metal, higher and with lamps, so that it is seen from the arch
local function bought(w: W, k: number, lit: boolean)
	local metal, best = METAL[k], k == #METAL
	local wide, high = if best then 12.4 else 11, if best then 4.4 else 2.6
	w:post(wide, 0.8, 0, -0.1, AHEAD + REACH, metal, { shade = false })
	for side = -1, 1, 2 do
		w:put(side * 5.6, 0, 1.6, 0, function()
			w:on(1.5, high, 1.5, 0, 0, 0, "stepWall")
			w:fine(function()
				w:on(1.9, 0.5, 1.9, 0, high, 0, metal)
				w:on(0.6, 0.36, 8.6, 0, 0, AHEAD - 2.6, metal, { shade = false })
			end)
			if best then
				w:box(0.9, 0.9, 0.9, 0, 5.8, 0, "padGoldPale", { r = { 45, 0, 45 }, shade = false })
			end
		end)
	end
	w:fine(function()
		w:post(wide - 1.4, 0.9, 0, 0, AHEAD + REACH, "stepWall", { shade = false })
		if best then
			w:on(11.2, 0.3, 0.6, 0, 0, 1.6, metal, { shade = false })
		end
	end)
	if best and lit then
		w:light(0, 7, AHEAD, "padGoldPale", 22, 1)
		w:motes(9, 8, 9, 0, 5, AHEAD + REACH, 4)
	end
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
		w:put(0, 0.75, -0.2, 0, function()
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

-- One step with its wall, floor and edge. i counts from the bottom; its stations are numbered through all levels.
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
			for _, x in { 23, 37, 51 } do -- between the stations below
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
		for i = 1, LEVELS do
			local z = FIRST + (i - 1) * DEEP
			step(w, i, z, DEEP, "court" .. i)
			ends(w, i, "cloth" .. i)
			for k, x in ROW do
				w:put(x, RISE * i, z, 0, function()
					if k <= 4 then
						free(w)
					else
						bought(w, k - 4, i == 1)
					end
					mark(w, string.format("Station%02d", (i - 1) * #ROW + k))
				end)
			end
		end
		-- the top: the bell in the middle of its light, two stations of the rebirths on each side, the old sword behind it
		step(w, LEVELS + 1, TOP, 40, "homeGlow")
		w:put(0, RISE * (LEVELS + 1), TOP, 0, function()
			w:put(0, 0, 21, 0, bell)
			w:cyl(3.4, 90, 0, 45, 21, "homePale", { a = 0.1, shade = false })
			for k, x in { 40, 24, -24, -40 } do
				w:put(x, 0, 4, 0, function()
					free(w)
					w:on(9.6, 0.3, 0.5, 0, 0.1, AHEAD - 5, "homeGlow", { shade = false })
					mark(w, "StationR" .. k)
				end)
			end
			w:put(0, -8, 37, 14, function()
				Relic.sword(w, 84, "sealLight")
			end, 4, 3)
		end)
	end)
end

return Grinding
