--!nocheck
-- The ten devils of Content/Ten, also the ones that are still switched off: everything the game asks of a devil is there, every
-- attack and the whole ultimate run without an error, and afterwards nothing is left in the air. In a real fight: tools/beast.sh <id>
-- Usage: tools/bin/lune run tests/ten [id]
local process = require("@lune/process")
local Harness = require("./harness")
local ONLY = process.args[1]
local check, done = Harness.checks("ten")

local sim = Harness.new({ quiet = true })
local rows = {}
for _, file in sim.game:GetService("ReplicatedStorage").Shared.Content.Ten:GetChildren() do
	local row = sim:need("ReplicatedStorage/Shared/Content/Ten/" .. file.Name)
	if row.unfinished and ONLY ~= row.id then -- half built and switched off: `lune run tests/ten <id>` shows what it still lacks
		print(`  left out, not finished: {row.id}`)
		continue
	end
	row.open = true -- only in here: a devil is tested before anybody can meet it
	if not ONLY or ONLY == row.id then
		table.insert(rows, row)
	end
end
sim:start("ServerScriptService/Server")
sim:run(0.2)

local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local get = Harness.client(sim, me)
local Painter, Stage, Rigs = get("Painter"), get("Stage"), get("Rigs")
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local Fx = sim:need(CLIENT .. "Fx")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Depth = sim:need("ReplicatedStorage/Shared/Kit").Depth
local weak = false
get("Screen").low = function() -- the strong device sees everything, the weak one less than half
	return weak
end

local ADULT = { "idle", "rise", "appear", "fold", "walk", "attack", "special", "ultimate", "hurt", "fall", "happy", "roar" }
local KID = { "idle", "happy", "walk", "turn", "back", "trick" }
local to = V3.new(0, 0, -20)
sim.camera.CFrame = CF.lookAt(V3.new(0, 11, 26), to)

for _, row in rows do
	local id = row.id
	local function ask(what, ok, more)
		check(`{id}: {what}`, ok, more)
	end
	local info = Content.beast[id]
	ask("is one of the devils", info ~= nil and row.rank == "DEVIL" and Content.element[row.element] ~= nil)
	if info then
		local adult = Rigs.spawn("Beasts", id, { at = CF.new(), detail = 3 })
		local kid = Rigs.spawn("Kids", id, { at = CF.new(0, 0, 6), detail = 3 })
		for _, clip in ADULT do
			ask(`the Adult has "{clip}"`, adult:has(clip))
		end
		for _, clip in KID do
			ask(`the Kid has "{clip}"`, kid:has(clip))
		end
		kid:Destroy()
		local change = sim:need(CLIENT .. "Fx/Devils/" .. id)
		ask("draws its own change and the way back", change.whole == true and change.change ~= nil and change.back ~= nil)
		local share, depth = 0, Depth.of(id .. ".ultimate", false)
		for _, blow in depth.blows do
			share += blow.share
		end
		ask("the blows of the ultimate add up", math.abs(share - 1) < 0.001, share)
		ask("nobody is hit after the scene", depth.hit + depth.blows[#depth.blows].at <= depth.hold and depth.hold <= depth.safe)
		local entry = Fx.entry(id .. ".ultimate")
		ask("the ultimate has a camera and a place for the Adult", entry ~= nil and entry.scene ~= nil and entry.scene.camera ~= nil and entry.scene.beast ~= nil)

		local function cast(attack, hit, mine)
			adult.at = CF.new()
			return setmetatable({
				attack = attack, color = Content.magic(info), root = CF.new(), start = CF.new(), home = CF.new(3, 0, 5), to = to, hit = hit, enemy = false,
				hits = { { t = hit, at = to, big = false } }, spots = { to, to + V3.new(5, 0, 3), to + V3.new(-6, 0, -2) }, seed = 3, power = 1, mine = mine, low = false,
				calm = false, arena = 48, centre = V3.new(0, 0, -10), radius = attack.radius, target = function()
					return to
				end,
				socket = function(name)
					return adult:socket(name)
				end,
				bone = function(name)
					return adult:socket(name)
				end,
			}, { __index = function(t, key)
				return if key == "from" then t.socket(nil) else nil
			end })
		end
		local attacks = { row.basic, row.special }
		for _, wild in if row.wild then row.wild.attacks else {} do
			table.insert(attacks, wild)
		end
		for _, attack in attacks do
			ask(attack.id .. " has an effect", Fx.has(attack.id))
			adult:play(attack.clip or (if attack == row.basic then "attack" else "special"), { hit = attack.warn })
			Fx.play(attack.id, cast(attack, attack.warn or 0.4, true))
			sim:run(3, 1 / 20)
		end
		if Fx.has(id .. ".linger") then
			Fx.play(id .. ".linger", cast(row.wild.attacks[#row.wild.attacks], 0, true))
			sim:run(1, 1 / 20)
		end
		sim:run(2, 0.1)
		Fx.clear()
		sim:run(8, 0.2) -- pieces that nobody uses are given back after a while
		local _, before = Painter.count()
		local limit = Painter.limit
		-- first the owner with the camera on a strong device, then somebody who only watches on a weak phone
		for _, mine in { true, false } do
			weak = not mine
			sim:run(1.5, 0.1)
			local c = cast(row.ultimate, depth.hit, mine)
			c.low = weak
			ask(if mine then "the scene begins" else "others see it too", Stage.ultimate(c, { beast = id, rig = adult }))
			local most, when = 0, 0
			for k = 1, math.ceil(depth.hold * 10) + 6 do
				Painter.limit = 1e9
				sim:run(0.1, 0.1)
				local _, held = Painter.count()
				if held - before > most then
					most, when = held - before, k / 10
				end
			end
			local room = if weak then 420 else 3000
			ask(`the scene fits into the room of a {if weak then "weak phone" else "strong device"}`, most < room, `{most} at {when} s`)
			ask("the camera is free again", not Stage.busy())
			sim:run((depth.after or 0) + 3, 0.2)
			ask("no effect goes on for ever", Fx.count() == 0, Fx.count())
			print(`{id}: the ultimate wants {most} pieces on a {if weak then "weak phone" else "strong device"}, most of them at {when} s`)
		end
		weak = false
		Painter.limit = limit
		adult:Destroy()
		sim:run(1, 0.1)
	end
	ask("no errors", #sim.errors == 0, sim.errors[1])
	table.clear(sim.errors)
end
done()
