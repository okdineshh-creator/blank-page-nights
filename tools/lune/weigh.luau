--!nocheck
-- What each area puts on a phone, against a limit for each kind of thing. Run it after every change of the map.
--   tools/bin/rojo build default.project.json -o dist/game.rbxl && tools/bin/lune run tools/lune/weigh [place.rbxl]
-- Where the limits come from: docs/LAUNCH_CHECKS.md. "!" marks what is over.
local Harness = require("../../tests/harness")
local sim = Harness.server({})
local ws = sim.game:GetService("Workspace")
local world = ws:FindFirstChild("World")
-- one area, on a strong device / on a weak phone (which drops Detail, lamps and emitters)
local LIMIT = { parts = 8000, weak = 4500, tri = 300000, shadow = 2000, clear = 250, neon = 1500, lights = 30, sparks = 15, signs = 25, kinds = 50 }
local ORDER = { "parts", "weak", "tri", "shadow", "clear", "neon", "lights", "sparks", "signs", "kinds" }
local TITLE = { parts = "shapes", weak = "weak phone", tri = "triangles", shadow = "shadows", clear = "see-through", neon = "glowing", lights = "lamps", sparks = "emitters", signs = "signs", kinds = "kinds" }
local TRI = { Block = 12, Ball = 400, Cylinder = 96, Wedge = 8, CornerWedge = 6 }

local function tally(root)
	local t = { parts = 0, weak = 0, tri = 0, shadow = 0, clear = 0, neon = 0, lights = 0, sparks = 0, signs = 0, kinds = 0 }
	local kinds, sum, n = {}, sim.env.Vector3.zero, 0
	local function walk(o, detail)
		for _, d in o:GetChildren() do
			local fine = detail or d.Name == "Detail" or d:GetAttribute("Fine") == true -- small things that move carry the attribute
			if d:IsA("BasePart") then
				t.parts += 1
				if not fine then
					t.weak += 1
				end
				local mesh = d:FindFirstChildOfClass("SpecialMesh")
				local shape = if d:IsA("Part") then d.Shape.Name else d.ClassName
				t.tri += if mesh then 400 else TRI[shape] or 12
				if d.CastShadow and d.Transparency < 1 then t.shadow += 1 end
				if d.Transparency > 0.01 and d.Transparency < 1 then t.clear += 1 end
				local material = d.Material.Name
				if material == "Neon" then t.neon += 1 end
				local key = shape .. material .. (if d.Transparency > 0.01 then "clear" else "")
				if not kinds[key] then
					kinds[key] = true
					t.kinds += 1
				end
				sum += d.CFrame.Position
				n += 1
			elseif d:IsA("Light") then
				t.lights += 1
			elseif d:IsA("ParticleEmitter") then
				t.sparks += 1
			elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
				t.signs += 1
			end
			walk(d, fine)
		end
	end
	walk(root, false)
	return t, if n > 0 then sum / n else sum
end

local function line(name, t, limit)
	local out = { string.format("%-13s", name) }
	for _, key in ORDER do
		local over = limit and limit[key] and t[key] > limit[key]
		table.insert(out, string.format("%12s", (if over then "! " else "") .. tostring(t[key])))
	end
	print(table.concat(out))
end
local head = { string.format("%-13s", "") }
for _, key in ORDER do
	table.insert(head, string.format("%12s", TITLE[key]))
end
print(table.concat(head))
line("limit", LIMIT)
local middles = {}
for _, area in world:GetChildren() do
	local t, middle = tally(area)
	line(area.Name, t, LIMIT)
	middles[area.Name] = middle
end
local list = {}
for name, at in middles do
	table.insert(list, `{name} {math.floor(at.X)}, {math.floor(at.Z)}`)
end
print("middle of each area (studs): " .. table.concat(list, " · "))
print("streaming from", ws.StreamingMinRadius, "to", ws.StreamingTargetRadius)
