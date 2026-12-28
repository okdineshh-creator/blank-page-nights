--!strict
-- The Hall of Names in Vigil Hold: three tall boards for the players who have the most power, donated the most and gave the
-- most time. The first three of each board stand below it on their plinths. The hooded stone figures belong to nobody; the
-- server takes one away as soon as a player has earned its place (server/Systems/Statues). In front stands a jar for
-- donations. The words on the boards and the plinths are drawn on the marks by client/Controllers/Leaders. Front toward -z.
local Kit = require(script.Parent.Kit)
local Stone = require(script.Parent.Stone)
type W = Kit.Kit

local Names = {}

local BAY = 17.6 -- from the middle of one board to the next
local FOOT, BOARD = 1.5, 23.4 -- how high the terrace is, and the middle of the boards
-- seen from the square: power on the left, donators in the middle, time on the right. The first two numbers of a place are
-- where its plinth stands, the third is how high it is
local BAYS = { { kind = "power", name = "Power", x = BAY, gem = "rune" }, { kind = "donated", name = "Top Donators", x = 0, gem = "heart" }, { kind = "time", name = "Time Played", x = -BAY, gem = "wayFrost" } }
local PLACES = { { 0, -5.6, 3.2 }, { 5.3, -4.8, 2.2 }, { -5.3, -4.8, 1.5 } }

-- a flat heart made of a square on its corner, s studs on each side, and two discs
local function heart(w: W, s: number, thick: number, color: string)
	local k = s * 0.354
	w:box(s, s, thick, 0, -k / 2, 0, color, { r = { 0, 0, 45 } })
	for side = -1, 1, 2 do
		w:cyl(s, thick, side * k, k / 2, 0, color, { r = { 90, 0, 0 } })
	end
end

-- ───────────── what each board counts, as a sign of gold on the gable ─────────────
local SIGN: { [string]: (W) -> () } = {
	-- an hourglass
	time = function(w)
		for side = -1, 1, 2 do
			w:box(3.4, 0.5, 0.8, 0, side * 2, 0, "goldBright")
			w:put(0, side * 1.8, 0, 90, function()
				w:gable(0.7, 1.9, 2.8, 0, 0, 0, "goldBright")
			end, if side > 0 then 180 else 0)
		end
	end,
	-- the nib of a quill, point up
	power = function(w)
		w:box(1.9, 1.9, 0.7, 0, 0.9, 0, "goldBright", { r = { 0, 0, 45 } })
		w:box(1.5, 2.4, 0.7, 0, -0.9, 0, "goldBright")
		w:box(0.3, 2.2, 0.8, 0, 0.6, 0, "hole", { shade = false })
	end,
	donated = function(w)
		heart(w, 2.3, 0.7, "goldBright")
	end,
}

-- ───────────── the figures ─────────────
-- a hooded knight without a name who holds a closed book, 6.4 studs high
local function nobody(w: W)
	w:on(1.9, 4.6, 1.2, 0, 0, 0, "stone")
	w:wedge(2.3, 4, 0.8, 0, 0, -1, "stoneB")
	w:wedge(2.6, 5.2, 0.9, 0, 0, 1, "stoneB", { r = { 0, 180, 0 } })
	w:on(2.8, 0.7, 1.5, 0, 4.4, 0, "trimStone")
	w:on(1.2, 1.3, 0.5, 0, 5, 0.5, "stone")
	w:on(0.85, 1, 0.8, 0, 5, 0.05, "hole", { shade = false })
	w:box(1.3, 1.6, 0.4, 0, 3.4, -1.05, "trimStone", { r = { -14, 0, 0 } })
	w:fine(function()
		for side = -1, 1, 2 do
			w:put(side * 0.95, 0, 0, side * -90, function()
				w:wedge(1.5, 3.6, 0.6, 0, 0, -0.2, "stoneB")
			end)
			w:box(0.9, 0.5, 1.5, side * 1.4, 4.85, 0, "stoneB", { r = { 0, 0, side * -24 } })
			w:bar(side * 1.35, 4.5, 0, side * 0.5, 3.1, -1.1, 0.62, "stone")
			-- the hood
			w:box(0.32, 1.3, 1.2, side * 0.53, 5.55, 0, "stone", { r = { 0, 0, side * 12 } })
			w:box(0.78, 0.3, 1.4, side * 0.27, 6.2, -0.05, "stone", { r = { 0, 0, side * -34 } })
		end
	end)
end

local function plinth(w: W, kind: string, place: number)
	local p = PLACES[place]
	w:put(p[1], FOOT, p[2], 0, function()
		w:on(4.4, p[3], 3.8, 0, 0, 0, "stone", { solid = true })
		w:on(4.9, 0.5, 4.3, 0, p[3] - 0.1, 0, "trimStone")
		w:fine(function()
			w:on(4.8, 0.5, 4.2, 0, 0, 0, "trimStone")
		end)
		w:box(3.9, 1, 0.2, 0, p[3] / 2 + 0.05, -1.92, "hole", { shade = false })
		w:mark(`plate_{kind}{place}`, 0, p[3] / 2 + 0.05, -2.06, { 3.8, 0.95, 0.1 })
		w:put(0, p[3] + 0.4, 0, 0, function()
			w:mark(`statue_{kind}{place}`, 0, 3.3, 0, { 4, 6.6, 4 })
			w:named(`statue_{kind}{place}`, function()
				nobody(w)
			end)
		end)
	end)
end

-- ───────────── one board with everything around it ─────────────
local function bay(w: W, b: any)
	w:put(b.x, 0, 0, 0, function()
		-- a pointed niche behind the first three
		w:box(12.4, 9.2, 0.4, 0, FOOT + 4.6, -0.3, "hole", { shade = false })
		for side = -1, 1, 2 do
			w:box(1.1, 10.4, 1.2, side * 6.5, FOOT + 5.2, -0.6, "trimStone")
		end
		w:box(14.4, 1.1, 1.8, 0, FOOT + 10.7, -0.8, "trimStone")
		-- the board: pale stone, a gold frame, a dark face
		w:box(16.4, 21, 1.2, 0, BOARD, -0.5, "homeStone")
		w:box(15.8, 19.8, 0.8, 0, BOARD, -0.9, "gold")
		w:box(15.2, 19.2, 0.8, 0, BOARD, -1.05, "hole", { shade = false })
		w:mark("board_" .. b.kind, 0, BOARD, -1.55, { 15.2, 19.2, 0.1 })
		w:fine(function()
			for sx = -1, 1, 2 do
				for sy = -1, 1, 2 do
					w:box(1.5, 1.5, 0.7, sx * 7.9, BOARD + sy * 9.9, -1.2, "goldBright", { r = { 0, 0, 45 } })
					w:box(0.55, 0.55, 0.4, sx * 7.9, BOARD + sy * 9.9, -1.6, b.gem, { r = { 0, 0, 45 }, shade = false })
				end
			end
		end)
		-- what it counts, in letters that can be read from the other side of the square
		w:box(15.4, 3.9, 1, 0, 35.8, -1.2, "timber")
		w:fine(function()
			w:box(15.8, 0.4, 1.3, 0, 37.7, -1.2, "gold")
			w:box(15.8, 0.4, 1.3, 0, 33.9, -1.2, "gold")
		end)
		w:sign(15, 3.4, 0, 35.8, -1.75, b.name, "goldText", "title")
		-- a gable with its sign
		w:put(0, 38.2, 2.2, 90, function()
			w:gable(6.4, 9.4, 18.4, 0, 0, 0, "slateRoof")
			w:gable(6.8, 6.6, 13, 0, 0.2, 0, "stoneB")
		end)
		w:put(0, 41, -1.5, 0, function()
			SIGN[b.kind](w)
		end)
	end)
end

-- ───────────── the jar for donations ─────────────
-- a glass jar of gold coins on a round stone, with a heart that beats above it. The kind of motion gets a fixed phase, so
-- that no stone behind it in the plan moves
local function jar(w: W)
	w:post(5, 0.6, 0, -0.1, 0, "trimStone", { solid = true })
	w:post(3.6, 2.2, 0, 0.5, 0, "stone", { solid = true })
	w:post(4.2, 0.4, 0, 2.7, 0, "trimStone")
	w:post(2.8, 1.7, 0, 3.1, 0, "jarGold")
	w:post(3.2, 3.2, 0, 3.1, 0, "jarGlass", { a = 0.16, shade = false })
	w:post(3.5, 0.3, 0, 3.1, 0, "gold")
	w:post(3.5, 0.3, 0, 6.2, 0, "gold")
	w:fine(function()
		for k = 0, 4 do
			local a = k * 1.26
			w:cyl(0.95, 0.2, math.cos(a) * 0.75, 4.85 + k % 2 * 0.12, math.sin(a) * 0.75, "jarGold", { r = { 18 * math.sin(a), 0, -18 * math.cos(a) } })
		end
	end)
	w:put(0, 8.1, 0, 0, function()
		w:moving("beat", 0.35, 1.6, function()
			heart(w, 1.5, 0.6, "heart")
		end, 0, 0)
	end)
	w:box(3.6, 1.2, 0.3, 0, 1.6, -1.95, "timber")
	w:sign(3.3, 1, 0, 1.6, -2.14, "Donate", "goldText", "title")
	w:mark("donate", 0, 3, -2.5, { 5, 6, 4 })
end

function Names.hall(w: W)
	w:palette({ heart = "FF5FA8 light neon", jarGold = "E2A93A light", jarGlass = "CFE6EE light glass" })
	-- a terrace with two steps
	w:on(60, 1.2, 21, 0, -0.5, 0.6, "base", { solid = true })
	w:on(57, 0.9, 18.4, 0, 0.6, 1.2, "trimStone", { solid = true })
	w:fine(function()
		Stone.rubble(w, 28, 5, 1.6)
	end)
	-- the wall that carries it all
	w:on(54, 36.6, 5, 0, FOOT, 2.6, "stoneB", { solid = true })
	for _, b in BAYS do
		bay(w, b)
		for place = 1, 3 do
			w:put(b.x, 0, 0, 0, function()
				plinth(w, b.kind, place)
			end)
		end
	end
	-- four tall pillars between the boards
	for _, x in { -1.5 * BAY, -0.5 * BAY, 0.5 * BAY, 1.5 * BAY } do
		w:on(1.9, 37.6, 3, x, FOOT, -1, "stone")
		w:on(3, 1.8, 4, x, FOOT, -1, "trimStone")
		w:on(2.8, 1.2, 3.8, x, 12.6, -1, "trimStone")
		w:on(2.9, 1.4, 3.9, x, 38, -1, "trimStone")
		w:spire(2.6, 7, 2.6, x, 39.4, -1, "slateRoof")
		w:fine(function()
			w:box(0.9, 0.9, 0.5, x, 26, -2.6, "goldBright", { r = { 0, 0, 45 } })
		end)
	end
	Stone.moss(w, 52, 38.4, 0, 5)
	w:put(-BAY * 1.5 - 3.4, FOOT, -6.4, 0, function()
		Stone.brazier(w, 6, true)
	end)
	w:light(0, 14, -13, "lamp", 40, 0.9)
	w:mark("leaders", 0, 5, -10, { 40, 8, 6 })
	w:put(-BAY / 2, 0, -14, 0, function()
		jar(w)
	end)
end

return Names
