--!nocheck
-- How many pieces the effects may put on screen (Controllers/Painter), and who gets them when there are not enough (Fx/init):
-- the great scene first, warnings of enemy attacks always, old hits of other players leave.
-- Usage: tools/bin/lune run tests/pieces
local Harness = require("./harness")
local check, done = Harness.checks("pieces")

local sim = Harness.server()
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local get = Harness.client(sim, me)
local Painter, Stage = get("Painter"), get("Stage")
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Kit = sim:need("ReplicatedStorage/Shared/Kit")
local Draw = sim:need("ReplicatedStorage/Shared/Kit/Draw")

local weak = false
get("Screen").low = function()
	return weak
end

-- the limit follows the device
sim:run(14, 1 / 60)
check("a fast device gets room for a whole great scene", Painter.limit == 3000, Painter.limit)
sim:run(5, 1 / 30)
check("a slow one gets half of it", Painter.limit == 1500, Painter.limit)
weak = true
sim:run(14, 1 / 60)
check("a weak phone never gets more than 600", Painter.limit > 500 and Painter.limit <= 600, Painter.limit)
sim:run(5, 1 / 30)
check("and 420 when it is tired", Painter.limit == 420, Painter.limit)
weak = false
sim:run(1.5, 1 / 60)

local base = CF.new(0, 0, 0)
local to = V3.new(0, 0, -26)
local function cast(id, more)
	local attack = Content.attack[id]
	local c = {
		attack = attack, color = Content.element[Content.beast[string.split(id, ".")[1]].element], root = base, to = to, hit = attack.warn or Kit.Depth.of(id, false).hit,
		hits = {}, seed = 3, power = 1, mine = false, low = false, calm = false, arena = 48,
		target = function()
			return to
		end,
		socket = function()
			return base * CF.new(1.2, 3.4, -1.4)
		end,
	}
	for key, value in more or {} do
		c[key] = value
	end
	return setmetatable(c, { __index = function(t, key)
		return if key == "from" then t.socket(nil) else nil
	end })
end
sim.env.workspace.CurrentCamera.CFrame = CF.new(V3.new(0, 9, 20), to)

local function begin(mine)
	local great = cast("overlord.ultimate", { mine = mine ~= false })
	Painter.limit, Painter.missed = 1e9, 0
	assert(Stage.ultimate(great, { beast = "overlord" }), "no scene")
end
-- Holds the limit where the test wants it. Once a second Painter sets its own, and one picture may take more.
local function play(seconds, limit)
	for _ = 1, math.floor(seconds * 15 + 0.5) do
		Painter.limit = limit
		sim:run(1 / 15, 1 / 15)
	end
end
local function rest()
	Fx.clear()
	sim:run(7, 0.2)
	Fx.clear()
	sim:run(0.2)
end

-- the whole scene, with all the room it wants
rest()
local _, before = Painter.count()
begin()
local most, when = 0, 0 -- the moment that wants the most
for i = 1, 25 do
	play(0.2, 1e9)
	local _, held = Painter.count()
	if held - before > most then
		most, when = held - before, i * 0.2
	end
end
print(`the scene wants {most} pieces at {when} s`)
check("a great scene fits into the room of a fast device", most > 500 and most < 3000, `{most} at {when}`)
rest()
local _, left = Painter.count()
check("and gives every piece back", left <= before + 5, `{before} before, {left} after`)

-- the same between the hits of a full fight, with too little room
local tight = math.floor(most * 0.6)
local small = "emberhound.ultimate"
for i = 1, 12 do
	Fx.play(small, cast(small, { seed = i, hit = 0.2 }))
end
play(0.3, tight)
local busy = Fx.count()
begin()
local enemy = cast("overlord.special", { enemy = true, hit = when + 1 })
enemy.attack = table.clone(enemy.attack)
enemy.attack.shape = enemy.attack.shape or "circle"
Fx.play("nothing", enemy)
play(when, tight)
local _, held = Painter.count()
check("the old hits leave when pieces are missing", Fx.count() < busy, `{busy} before, {Fx.count()} after`)
check("the scene uses all the room there is", held >= tight * 0.9 and Painter.missed > 0, `{held} of {tight}, {Painter.missed} missed, {Fx.count()} effects`)
check("the scene and the warning stay", Fx.count() >= 2, Fx.count())
rest()

-- the scene of another player takes nothing away from your own fight
for i = 1, 4 do
	Fx.play(small, cast(small, { seed = i, hit = 0.2, mine = true }))
end
for i = 1, 8 do
	Fx.play(small, cast(small, { seed = i, hit = 0.2 }))
end
play(0.3, tight)
begin(false)
play(0.8, 60)
check("for somebody else's scene only the effects of others leave", Fx.count() == 5, Fx.count())
rest()

-- without a scene nobody has to go
for i = 1, 12 do
	Fx.play(small, cast(small, { seed = i, hit = 0.2 }))
end
play(0.3, 60)
check("without a scene nobody leaves early", Fx.count() == 12, Fx.count())
check("no errors", #sim.errors == 0, sim.errors[1])
-- finished bodies wait for the next one of their kind, but not all of them for ever: an hour of farming meets every kind there is
do
	local Rigs = get("Rigs")
	local function meet(many)
		for id in Content.beast do
			local here = {}
			for i = 1, many do
				here[i] = Rigs.spawn("Beasts", id, { at = CF.new(i * 6, 0, 0), detail = 2 })
			end
			for _, rig in here do
				rig:Destroy()
			end
		end
	end
	local function parts()
		local n = 0
		for _, d in sim.env.workspace:FindFirstChild("Bodies"):GetDescendants() do
			n += if d:IsA("BasePart") then 1 else 0
		end
		return n
	end
	local alive = parts() - Rigs.parked()
	meet(2)
	local most = Rigs.parked()
	check("the bodies that wait have a limit", most > 2500 and most <= 4000, most)
	check("and the others are really gone", parts() - most == alive, `{alive} {parts() - most}`)
	local again = Rigs.spawn("Beasts", next(Content.beast), { at = CF.new(), detail = 2 })
	check("a kind that had to leave comes back whole", #again.shell.items > 10 and again.shell.model.Parent ~= nil)
	again:Destroy()
	weak = true
	sim:run(1.5, 1 / 60)
	meet(1)
	check("a weak phone keeps fewer", Rigs.parked() <= 1500, Rigs.parked())
	weak = false
end

done()
