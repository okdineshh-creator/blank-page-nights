--!strict
-- The three stalls in the lobby: Sell takes loot for ink, Enhance makes beasts stronger, Skills are bought with ink. Each one
-- stands on y = 0 with its front toward -z, 16 wide, 12 deep and 16 high, and has a colour of its own: gold, blue, green.
-- Behind the counter, around 0, 0, 3, there is room for the keeper.
local Kit = require(script.Parent.Kit)
local Stone = require(script.Parent.Stone)
type W = Kit.Kit

local Stalls = {}

local palette: { [string]: string } = {
	stallGold = "FFDFA0 light neon", stallBlue = "BFDCFF light neon", stallGreen = "BDF2CF light neon",
	stallBlueGlow = "6FA8FF light neon", stallGreenGlow = "5FCB8C light neon",
	stallBlueCloth = "2B3C66 cloth fabric", stallGreenCloth = "24503F cloth fabric", stallHide = "6B4630 cloth leather",
	lootRed = "D9543C light", lootBlue = "4C8FD6 light", lootViolet = "8A63D8 light",
}

-- the slab, four posts and the counter
local function frame(w: W, post: string, front: string, top: string)
	w:palette(palette)
	w:on(16, 0.8, 12, 0, -0.5, 0, "base")
	for side = -1, 1, 2 do
		w:on(1.1, 12.2, 1.1, side * 7.2, 0, -4.8, post)
		w:on(1.1, 12.2, 1.1, side * 7.2, 0, 5, post)
		w:on(1.9, 1, 1.9, side * 7.2, 0, -4.8, "base")
	end
	w:on(13, 3.3, 2.4, 0, 0, -2.6, front, { solid = true })
	w:on(13.9, 0.5, 3.3, 0, 3.3, -2.6, top)
	w:mark("edge", 0, 6, 0.9, { 13.4, 12, 9.4 }) -- only the keeper stands behind the counter
end

-- the board over the counter that says what this stall is for. It can be read from the other end of the square
local function board(w: W, word: string, edge: string, color: string)
	w:box(15.4, 3.2, 0.8, 0, 11, -5.6, "timber")
	for side = -1, 1, 2 do
		w:box(16, 0.4, 1.2, 0, 11 + side * 1.6, -5.6, edge)
		w:box(0.5, 3.2, 1.2, side * 7.6, 11, -5.6, edge)
	end
	w:sign(14, 3.7, 0, 11, -6.08, word, color, "title")
end

-- a lantern under the board, in the colour of the stall
local function lantern(w: W, x: number, glow: string, bright: boolean?)
	w:put(x, 9.3, -5.6, 0, function()
		w:moving("sway", 8, 2.4, function()
			w:box(0.12, 0.9, 0.12, 0, -0.4, 0, "iron", { shade = false })
			w:box(1.1, 0.25, 1.1, 0, -0.9, 0, "iron")
			w:box(0.75, 1.2, 0.75, 0, -1.6, 0, glow, { shade = false })
			w:box(1.1, 0.25, 1.1, 0, -2.3, 0, "iron")
			if bright then
				w:light(0, -1.8, 1.4, glow, 24, 1)
			end
		end, 0, w:tempo())
	end)
end

-- a tent roof of heavy cloth in stripes, its ridge along x
local function tent(w: W, one: string, two: string)
	for k = -2, 2 do
		local cloth = if k % 2 == 0 then one else two
		for side = -1, 1, 2 do
			w:bar(k * 3.25, 12.4, side * 6.2, k * 3.25, 15.6, 0, 3.25, cloth, nil, false, 0.35)
		end
	end
	w:box(16.8, 0.5, 0.5, 0, 15.8, 0, "timber")
end

local function crate(w: W, x: number, y: number, z: number, s: number, ry: number)
	w:put(x, y, z, ry, function()
		w:on(s, s, s, 0, 0, 0, "plank")
		w:on(s + 0.16, s * 0.16, s + 0.16, 0, 0.02, 0, "timber")
		w:on(s + 0.16, s * 0.16, s + 0.16, 0, s * 0.84, 0, "timber")
	end)
end

-- a cut stone that floats: a point up and a point down
local function crystal(w: W, wide: number, high: number, color: string)
	w:spire(wide, high * 0.6, wide, 0, 0, 0, color, { shade = false })
	w:put(0, 0, 0, 0, function()
		w:spire(wide, high * 0.4, wide, 0, 0, 0, color, { shade = false })
	end, 180)
end

-- ───────────── sell ─────────────
-- who buys what the knights bring home: a scale, towers of coins and a strongbox that never closes
function Stalls.sell(w: W)
	frame(w, "timber", "plank", "timber")
	board(w, "Sell", "goldBright", "stallGold")
	tent(w, "clothA", "clothOld")
	lantern(w, -6, "lamp")
	lantern(w, 6, "lamp", true)
	-- the scale: loot on one side, ink on the other
	w:put(3.9, 3.8, -2.6, 0, function()
		w:post(1.5, 0.3, 0, 0, 0, "gold")
		w:post(0.34, 3.2, 0, 0, 0, "gold")
		w:moving("swing", 7, 5, function()
			w:box(4, 0.24, 0.3, 0, 3.2, 0, "goldBright")
			for side = -1, 1, 2 do
				w:box(0.1, 1.5, 0.1, side * 1.9, 2.5, 0, "iron", { shade = false })
				w:cyl(1.5, 0.24, side * 1.9, 1.7, 0, "gold")
			end
			w:box(0.7, 0.7, 0.7, -1.9, 2.1, 0, "lootBlue", { r = { 45, 20, 45 } })
		end)
	end)
	for k = 0, 5 do
		w:post(0.95, 0.3 + (k * 7 % 5) * 0.22, -1.1 + k * 0.62, 3.8, -3.4 + (k % 2) * 1.2, "goldBright")
	end
	-- the strongbox
	w:put(-4.3, 3.8, -2.5, 14, function()
		w:on(3.2, 1.3, 2, 0, 0, 0, "timber")
		w:on(3.4, 0.24, 2.2, 0, 1.1, 0, "iron")
		w:box(3.2, 0.3, 2, 0, 2.2, 0.9, "timber", { r = { -64, 0, 0 } })
		w:box(2.7, 0.5, 1.5, 0, 1.35, 0, "goldBright")
		w:box(0.6, 0.6, 0.6, -0.7, 1.8, 0, "lootRed", { r = { 45, 0, 45 } })
		w:box(0.5, 0.5, 0.5, 0.6, 1.75, -0.2, "lootViolet", { r = { 30, 40, 45 } })
	end)
	crate(w, -5.4, 0, 3.6, 2.8, 8)
	crate(w, -5.2, 2.8, 3.8, 2, -14)
	w:post(2.6, 3.4, 5.3, 0, 3.6, "plank")
	w:post(2.8, 0.36, 5.3, 0.6, 3.6, "iron")
	w:post(2.8, 0.36, 5.3, 2.5, 3.6, "iron")
	-- a coin as big as a shield on the front of the counter
	w:put(0, 1.75, -3.95, 0, function()
		w:cyl(2.8, 0.3, 0, 0, 0, "goldBright", { r = { 90, 0, 0 } })
		w:cyl(2.2, 0.34, 0, 0, 0, "gold", { r = { 90, 0, 0 } })
		w:put(0, 0, -0.24, 0, function()
			Stone.emblem(w, 1.7, "goldBright", true)
		end)
	end)
	w:mark("seller", 0, 5, -8, { 14, 10, 8 })
end

-- ───────────── enhance ─────────────
-- where a beast grows stronger: a stone table under a row of five sockets that wake when somebody comes near
function Stalls.enhance(w: W)
	frame(w, "stone", "stoneB", "trimStone")
	board(w, "Enhance", "steelEdge", "stallBlue")
	w:gable(16.8, 3.6, 12.6, 0, 12.2, 0, "slateRoof")
	w:box(17, 0.5, 0.6, 0, 15.8, 0, "ridge")
	lantern(w, -6, "stallBlueGlow")
	lantern(w, 6, "stallBlueGlow", true)
	for k = -2, 2 do
		w:put(k * 2.5, 7.6 - k * k * 0.42, 0.6, 0, function()
			w:cyl(1.9, 0.5, 0, 0, 0, "steelB", { r = { 90, 0, 0 } })
			w:cyl(1.3, 0.56, 0, 0, 0, "hole", { r = { 90, 0, 0 }, shade = false })
			w:moving("wake", 0.12, 1, function()
				w:box(0.75, 0.75, 0.3, 0, 0, -0.3, "stallBlue", { r = { 0, 0, 45 }, shade = false })
			end, 26, k / 5)
		end)
		if k < 2 then
			local y, next = 7.6 - k * k * 0.42, 7.6 - (k + 1) * (k + 1) * 0.42
			w:bar(k * 2.5 + 0.8, y, 0.6, (k + 1) * 2.5 - 0.8, next, 0.6, 0.3, "steelB")
		end
	end
	-- the crystal that does the work, between four claws of steel
	w:put(0, 3.8, -2.6, 0, function()
		w:post(2.6, 0.4, 0, 0, 0, "steel")
		for k = 0, 3 do
			w:put(0, 0, 0, 45 + k * 90, function()
				w:bar(0, 0.3, -1.2, 0, 1.4, -1.35, 0.32, "steelEdge")
				w:bar(0, 1.4, -1.35, 0, 2.1, -0.85, 0.22, "steelEdge")
			end)
		end
		w:put(0, 1.9, 0, 0, function()
			w:moving("bob", 0.22, 3, function()
				w:moving("spin", 0, 9, function()
					crystal(w, 1.3, 2.8, "stallBlueGlow")
				end)
			end)
		end)
		w:motes(2, 2, 2, 0, 2.6, 0, 3)
	end)
	-- what beasts leave behind when they outgrow it: a pair of horns and a claw
	for side = -1, 1, 2 do
		w:put(side * 4.8, 3.8, -2.6, side * -16, function()
			w:on(2.2, 0.5, 1.8, 0, 0, 0, "timber")
			w:bar(-side * 0.5, 0.4, 0, -side * 0.9, 1.5, 0, 0.6, "bone", nil, true)
			w:bar(-side * 0.9, 1.5, 0, -side * 0.4, 2.5, 0, 0.44, "bone", nil, true)
			w:bar(-side * 0.4, 2.5, 0, side * 0.4, 3.1, 0, 0.26, "boneB", nil, true)
		end)
		w:on(2.6, 5, 2.4, side * 5.4, 0, 3.6, "stoneB")
		w:on(3, 0.5, 2.8, side * 5.4, 5, 3.6, "trimStone")
	end
	w:put(0, 1.75, -3.9, 0, function()
		w:box(2, 2, 0.3, 0, 0, 0, "steelB", { r = { 0, 0, 45 } })
		w:box(1.2, 1.2, 0.36, 0, 0, 0, "stallBlueGlow", { r = { 0, 0, 45 }, shade = false })
	end)
	w:mark("enhance", 0, 5, -8, { 14, 10, 8 })
end

-- ───────────── skills ─────────────
-- the skills for ink, one thing on the counter for each of the first four: bag, luck, strength, drops
function Stalls.skills(w: W)
	frame(w, "timber", "plank", "trimStone")
	board(w, "Skills", "bronzeEdge", "stallGreen")
	w:spire(17, 3.6, 13, 0, 12.2, 0, "stallGreenCloth")
	w:ball(0.9, 0.9, 0.9, 0, 15.9, 0, "goldBright")
	lantern(w, -6, "stallGreenGlow")
	lantern(w, 6, "stallGreenGlow", true)
	for k = 0, 3 do
		w:on(2.3, 0.5, 2.1, -4.8 + k * 3.2, 3.8, -2.6, "stoneB")
		w:on(2, 0.12, 1.8, -4.8 + k * 3.2, 4.3, -2.6, "stallGreenGlow", { shade = false })
	end
	-- a bag, full to the brim
	w:put(-4.8, 4.4, -2.6, 0, function()
		w:ball(1.9, 1.7, 1.6, 0, 0.8, 0, "stallHide")
		w:post(0.9, 0.5, 0, 1.4, 0, "stallHide")
		w:post(1.15, 0.2, 0, 1.5, 0, "goldBright")
		w:post(1.3, 0.24, 0, 1.85, 0, "stallHide")
	end)
	-- luck: a coin that never lands
	w:put(-1.6, 5.7, -2.6, 0, function()
		w:moving("spin", 0, 3, function()
			w:cyl(1.9, 0.24, 0, 0, 0, "goldBright", { r = { 90, 0, 0 } })
			w:cyl(1.3, 0.3, 0, 0, 0, "gold", { r = { 90, 0, 0 } })
			w:box(0.6, 0.6, 0.36, 0, 0, 0, "stallGold", { r = { 0, 0, 45 }, shade = false })
		end)
	end)
	-- strength: a war hammer that stands on its head
	w:put(1.6, 4.4, -2.6, 0, function()
		w:on(2.1, 1.2, 1.3, 0, 0, 0, "steelEdge")
		w:on(0.5, 1.3, 1.4, 0, -0.05, 0, "goldBright")
		w:post(0.5, 2, 0, 1.2, 0, "stallHide")
		w:post(0.7, 0.36, 0, 3.1, 0, "goldBright")
	end)
	-- drops: loot that falls and falls
	w:put(4.8, 4.6, -2.6, 0, function()
		for k, color in { "lootRed", "lootBlue", "lootViolet" } do
			w:put((k - 2) * 0.62, 0.6 + (k * 2 % 3) * 0.75, (k % 2) * 0.3, 0, function()
				w:moving("bob", 0.3, 2.2, function()
					w:box(0.62, 0.62, 0.62, 0, 0, 0, color, { r = { 45, 20 * k, 45 } })
				end, 0, k / 3)
			end)
		end
	end)
	-- a shelf of worn books and scrolls behind the keeper
	for i, y in { 3.2, 6.4 } do
		w:box(13.2, 0.4, 1.6, 0, y, 5.2, "timber")
		for k = 0, 8 do
			local high = 1.7 + (k * 5 % 4) * 0.22
			w:fineIf(k % 2 == 1, function()
				w:on(0.62 + (k % 3) * 0.14, high, 1.2, -5.4 + k * 1.34, y + 0.2, 5.1, ({ "stallGreenCloth", "clothA", "stallBlueCloth", "stallHide" })[(k + i) % 4 + 1], { r = { 0, 0, if k % 4 == 3 then 9 else 0 } })
			end)
		end
	end
	w:put(0, 1.75, -3.95, 0, function()
		w:cyl(2.6, 0.3, 0, 0, 0, "bronzeEdge", { r = { 90, 0, 0 } })
		w:put(0, 0, -0.2, 0, function()
			Stone.emblem(w, 1.9, "stallGreen", true)
		end)
	end)
	w:mark("power", 0, 5, -8, { 14, 10, 8 })
end

return Stalls
