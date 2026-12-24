--!nocheck
-- Prints how fights go for somebody who never dodges (that is what auto-farm is), at several strengths.
-- Usage: tools/bin/lune run tests/table [area]      strength 1.0 = exactly the recommended power
local Harness = require("./harness")
local process = require("@lune/process")

local sim = Harness.new({ quiet = true })
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Config = sim:need("ReplicatedStorage/Shared/Config")
local Rounds = sim:need("ReplicatedStorage/Shared/Rules/Rounds")
local Fight = sim:need("ServerScriptService/Server/Systems/Fight")
local Runs = sim:need("ServerScriptService/Server/Systems/Runs")

local TRIES = 8
local BOOK = { fire = "matchbook", water = "raindropReader", air = "looseLeaf", earth = "mudbound", sound = "bellHymnal", paper = "thousandFolds", glass = "moltenLedger", storm = "kiteAlmanac", frost = "frostPsalter", ink = "blankBook" }

-- One fight. strength = power / recommended. Returns won, seconds.
local function fight(area, info, strength, beast, element, seed, level)
	local state = seed * 7919 % 2147483646 + 1
	local function rng()
		state = state * 16807 % 2147483647
		return (state - 1) / 2147483646
	end
	local power = info.recommended * strength
	local share = if beast then Config.Power.beast[Content.beast[beast].rarity] else 0
	local stats = {
		book = power / (1 + share), power = power, health = power * Config.Power.healthPerPower, level = level,
		spells = Content.spellsOf(BOOK[element]), beast = beast, share = share, second = nil, secondShare = 0, speed = 0, ultimate = 0,
	}
	local over
	local f = Fight.new({ x = 0, z = 0, radius = 48, now = 0, rng = rng, emit = function(event, e)
		if event == "die" and e.last then
			over = "won"
		elseif event == "down" then
			over = "lost"
		end
	end })
	f:join(1, stats).auto = true
	f:begin(info, info.recommended, Runs.health(area, info))
	local now, x, z = 0, 0, 24
	while not over and now < 240 do
		now += 0.05
		-- walks the way auto-farm does: 22 studs from the nearest enemy
		local near, far = nil, math.huge
		for _, foe in f.foes do
			local d = math.sqrt((foe.x - x) ^ 2 + (foe.z - z) ^ 2)
			if d < far then
				near, far = foe, d
			end
		end
		if near and (far > 30 or far < 14) then
			local go = (if far > 30 then 1 else -1) * math.min(1, 20 * 0.05) / math.max(far, 0.1)
			local nx, nz = x + (near.x - x) * go, z + (near.z - z) * go
			if math.sqrt(nx * nx + nz * nz) < 42 then
				x, z = nx, nz
			end
		end
		f:place(1, x, z, 0)
		f:step(now, 0.05)
	end
	return over == "won", now
end

local function row(area, info, beast, level)
	local text = {}
	for _, strength in { 0.8, 1, 1.25, 1.6 } do
		local wins, time = 0, 0
		for i = 1, TRIES do
			local element = ({ "fire", "water", "air", "earth", "sound", "paper", "glass", "storm" })[(i - 1) % 8 + 1]
			local won, seconds = fight(area, info, strength, beast, element, i * 31 + area.order, level)
			if won then
				wins += 1
				time += seconds
			end
		end
		table.insert(text, string.format("%3d%% %5.1fs", wins / TRIES * 100, if wins > 0 then time / wins else 0))
	end
	print(string.format("%-13s %2d %-8s %s", area.id, info.index, info.kind, table.concat(text, "  ")))
end

print("never dodges                 x0.8        x1.0        x1.25       x1.6")
for _, area in Content.openAreas do
	if not process.args[1] or process.args[1] == area.id then
		for i = 1, Rounds.count(area) do
			local beast = if area.order >= 4 then "amberhorn" else nil
			row(area, Rounds.get(area, i), beast, if area.order == 1 then i + 1 else 30)
		end
		if area.wild[1] then
			row(area, Rounds.wild(area, Rounds.count(area), area.wild[1]), if area.order >= 4 then "amberhorn" else nil, 30)
		end
	end
end
