--!nocheck
-- How much one phone has to do in the worst case: 20 players in robes with grimoires and beasts around you, the map, a fight.
--   tools/bin/rojo build default.project.json -o dist/game.rbxl && tools/bin/lune run tools/lune/load [players, 20] [low]
-- Prints pieces, lights and particles on the screen, how many parts are moved in one picture and by whom, and time shares.
-- Times are of this machine, where every touch of a part is slow: compare them with each other, not with a phone.
local process = require("@lune/process")
local Harness = require("../../tests/harness")
local many, low = tonumber(process.args[1]) or 20, process.args[2] == "low"

local sim = Harness.server({ flags = { touch = low } })
local CLANS = { "lanternMoths", "saltHerons", "pennyHares", "thornOwls" }
local ELEMENTS = { "fire", "water", "air", "earth" }
local People, Config = sim:need("ServerScriptService/Server/Systems/People"), sim:need("ReplicatedStorage/Shared/Config")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Library = sim:need("ServerScriptService/Server/Systems/Library")
local Pay = sim:need("ServerScriptService/Server/Systems/Pay")
local V3, CF = sim.env.Vector3, sim.env.CFrame
local players = {}
for i = 1, many do
	players[i] = sim:join("Player" .. i, 100 + i)
end
sim:run(0.5)
local get = Harness.client(sim, players[1])
local Painter, Rigs = get("Painter"), get("Rigs")
if low then
	get("Screen").low = function()
		return true
	end
end
local beasts = Content.beasts or Content.beast
local ids = {}
for _, b in beasts do
	table.insert(ids, b.id)
end
table.sort(ids)
for i, p in players do
	local person = People.get(p)
	local f = person.profile
	Pay.book(f, "candleGlossary")
	for id in Content.book do
		if Content.book[id].element == ELEMENTS[i % 4 + 1] then
			Pay.book(f, id)
			f.book = id
			break
		end
	end
	f.clan, f.element = CLANS[i % 4 + 1], ELEMENTS[i % 4 + 1]
	f.rebirths = ({ 0, 1, 3, 6, 10, 20, 30, 45, 60, 80 })[i % 10 + 1]
	f.settings.tutorial = "done"
	Library.giveBeast(person, ids[(i * 5) % #ids + 1], "bright")
	for _, own in f.beasts do -- as a forged one has it
		own.rank, own.level = own.rank or "S", own.level or 1
	end
	f.beast = ids[(i * 5) % #ids + 1]
	for _, b in f.beasts do -- every stage of the bond, see Controllers/Marks
		if type(b) == "table" and b.star then
			b.star = i % 5
		end
	end
	People.changed(person, true)
end

local function census(title, frames)
	sim.moved = {}
	local t = os.clock()
	sim:run(frames / 60, 1 / 60) -- pictures at the pace of a good phone
	local ms = (os.clock() - t) / frames * 1000
	local moved, all = {}, 0
	for who, n in sim.moved do
		table.insert(moved, { who, n / frames })
		all += n / frames
	end
	sim.moved = nil
	table.sort(moved, function(a, b)
		return a[2] > b[2]
	end)
	local parts, lights, sparks, glows, see, guis, by = 0, 0, 0, 0, 0, 0, {}
	for _, d in sim.game:GetService("Workspace"):GetDescendants() do
		if d:IsA("BasePart") and d.ClassName ~= "Terrain" then
			parts += 1
			local top = d
			while top.Parent and top.Parent.ClassName ~= "Workspace" do
				top = top.Parent
			end
			by[top.Name] = (by[top.Name] or 0) + 1
		elseif d:IsA("Light") then
			if d.Enabled then lights += 1 end
		elseif d:IsA("ParticleEmitter") then
			if d.Enabled then sparks += 1 end
		elseif d.ClassName == "Highlight" then
			if d.Enabled then glows += 1 end
		elseif d:IsA("LayerCollector") then guis += 1 end
	end
	print(`── {title}: {parts} parts, {lights} lights on, {sparks} emitters on, {glows} outlines, {guis} signs, {string.format("%.1f", ms)} ms a picture here`)
	local line = {}
	for name, n in by do
		if n > 30 then
			table.insert(line, `{name} {n}`)
		end
	end
	print("   where: " .. table.concat(line, ", "))
	line = {}
	for _, row in moved do
		table.insert(line, `{row[1]} {math.floor(row[2] + 0.5)}`)
	end
	print(`   moved in one picture: {math.floor(all + 0.5)}  ({table.concat(line, ", ")})`)
	local figures, own, often = Rigs.load()
	print(`   figures: {figures} with {own} parts, about {math.floor(often)} moved in one picture, room for {math.floor(Painter.room)}`)
end

-- the lobby: everybody walks round the square
local function walk(seconds, middle, wide)
	for i, p in players do
		local root = p.Character.HumanoidRootPart
		local a = i / many * math.pi * 2 + sim.now * 0.4
		root.CFrame = CF.lookAt(middle + V3.new(math.cos(a) * wide, 3, math.sin(a) * wide), middle + V3.new(math.cos(a + 0.2) * wide, 3, math.sin(a + 0.2) * wide))
	end
end
local stepped = sim.game:GetService("RunService")
local place = { V3.new(0, 0, 60), 22 }
local Sim = require("./sim")
Sim.signalOf(stepped, "Stepped"):Connect(function()
	walk(0, place[1], place[2])
end)
local cam = sim.camera
Sim.signalOf(stepped, "Heartbeat"):Connect(function()
	local at = players[1].Character.HumanoidRootPart.CFrame.Position
	cam.CFrame = CF.lookAt(V3.new(place[1].X, 14, place[1].Z + 46), V3.new(place[1].X, 4, place[1].Z))
end)
sim:run(3)
census(`{many} players in the lobby{if low then " on a weak phone" else ""}`, 20)
-- the same without the marks of their bonds
local stages = {}
for _, p in players do
	stages[p] = p:GetAttribute("Bond")
	p:SetAttribute("Bond", 0)
end
sim:run(1.5)
census("the same without bonds", 20)
for _, p in players do
	p:SetAttribute("Bond", stages[p])
end
-- the same without robes
for _, p in players do
	p:SetAttribute("Robe", false)
end
sim:run(1.5)
census("the same without robes", 20)
for _, p in players do
	p:SetAttribute("Robe", true)
end
for _, p in players do
	p:SetAttribute("Beast", "")
end
sim:run(1.5)
census("the same without beasts", 20)
print("errors", #sim.errors)
for i = 1, math.min(3, #sim.errors) do
	print(sim.errors[i])
end
