--!strict
-- Turns the area plans into real parts. tools/world/bake.luau runs this in Lune, so the finished world is already in the
-- place file. A server that finds an area missing can run it too:
--   local Build = require(ServerStorage.WorldBuild)
--   Build.missing(Workspace.World, skies)      builds every finished area that is not there yet. Returns their ids
--
-- An area is a Model named after its id: Floor (invisible, holds people up), Main, Detail (weak phones drop it),
-- Move (things the client moves), Named (groups the client looks up), Spots (places and walk-up prompts), Barrier (the great
-- seal) and Barrier2 to Barrier9 (the seals between the duel rings, and the way on).
-- The land is Roblox terrain. tools/world/first.luau puts it into the place file; where it is missing or wrong, the server
-- writes it when it starts.
-- The parts sit in small models with an attribute At: the colour percent at which they get their colour back.
-- A part's name says how it is painted: "wall F6E6C8", "light FFC861 neon". The skyline goes to skies/<id> instead.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Areas = Shared.Looks.Areas
local Air = require(Areas.Air)
local Content = require(Shared.Content)
local Paint = require(Areas.Paint)
local Theme = require(Shared.Theme)
local Ways = require(Areas.Ways)
local Kit = require(script.Kit)
local Land = require(script.Land)
local Pattern = require(script.Pattern)
local Plan = require(script.Plan)

local Build = {}

-- walk-up prompts: mark name -> name, button words, what it opens
local PROMPT: { [string]: { string } } = {
	altar = { "The Altar", "Roll a book", "altar" },
	library = { "The Endless Library", "Fill a vessel", "library" },
	rebirth = { "Rebirth Bell", "Be reborn", "rebirth" },
	rebirthHill = { "Rebirth Bell", "Be reborn", "rebirth" },
	leaders = { "Hall of Names", "Look", "boards" },
	donate = { "Donate", "Support the game", "donate" },
	seller = { "Sell", "Sell loot", "sell" },
	enhance = { "Enhance", "Make it stronger", "enhance" },
	power = { "Skills", "Buy skills", "power" },
	forge = { "The Forge", "Forge", "forge" },
	skills = { "The Spell Oak", "Learn spells", "skills" },
	chest = { "Your Bag", "Open", "bag" },
	boardTraining = { "Power Level Grinding", "All stations", "train" },
	home = { "Vigil Hold", "Go back", "area:chimewick" },
}
local MATERIAL: { [string]: Enum.Material } = {
	smooth = Enum.Material.SmoothPlastic, neon = Enum.Material.Neon, metal = Enum.Material.Metal, ice = Enum.Material.Ice,
	slate = Enum.Material.Slate, cobble = Enum.Material.Cobblestone, rock = Enum.Material.Rock, brick = Enum.Material.Brick,
	planks = Enum.Material.WoodPlanks, wood = Enum.Material.Wood, shingle = Enum.Material.RoofShingles, clay = Enum.Material.ClayRoofTiles,
	grass = Enum.Material.Grass, leaf = Enum.Material.LeafyGrass, ground = Enum.Material.Ground, mud = Enum.Material.Mud, sand = Enum.Material.Sand,
	plaster = Enum.Material.Plaster, limestone = Enum.Material.Limestone, sandstone = Enum.Material.Sandstone, granite = Enum.Material.Granite,
	marble = Enum.Material.Marble, basalt = Enum.Material.Basalt, lava = Enum.Material.CrackedLava, concrete = Enum.Material.Concrete,
	pebble = Enum.Material.Pebble, pavement = Enum.Material.Pavement, rust = Enum.Material.CorrodedMetal, foil = Enum.Material.Foil,
	fabric = Enum.Material.Fabric, leather = Enum.Material.Leather, snow = Enum.Material.Snow, glacier = Enum.Material.Glacier, glass = Enum.Material.Glass,
	blocks = Enum.Material.Limestone, darkblocks = Enum.Material.Slate,
}
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))
local BARRIER = { Piece = true, Seal = true, Glow = true, Crack1 = true, Crack2 = true, Crack3 = true, Lock = true }

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame = size, cf
	p.Parent = parent
	return p
end

local function hidden(parent: Instance, name: string, size: Vector3, cf: CFrame): Part
	local p = part(parent, name, size, cf)
	p.Transparency, p.CastShadow = 1, false
	return p
end

-- where characters appear, until the server has their save and moves them. Without it Roblox drops them at 0, 100, 0
local function spawnPlace(parent: Instance, size: Vector3, cf: CFrame)
	local p = Instance.new("SpawnLocation")
	p.Name = "spawn"
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Transparency, p.Neutral, p.Duration = 1, true, 0
	p.Size, p.CFrame = size, cf
	p.Parent = parent
end

local function draw(parent: Instance, s: Kit.Shape, move: CFrame)
	local round = s.kind == "cyl"
	local name = `{s.slot} {s.color:ToHex()}` .. (if s.mat == "smooth" then "" else " " .. s.mat)
	local p = part(parent, name, if round then Vector3.new(s.size.Y, s.size.X, s.size.Z) else s.size, move * (if round then s.cf * UPRIGHT else s.cf))
	p.Color, p.Material, p.Transparency, p.CastShadow = Paint.of(s.slot, s.color, s.mat, true), MATERIAL[s.mat] or Enum.Material.SmoothPlastic, 1 - s.a, s.shade
	if Paint.BLOCKS.names[s.mat] then
		p.MaterialVariant = Paint.BLOCKS.names[s.mat]
	end
	if s.solid then
		p.CanCollide, p.CanQuery = true, true
	end
	if round then
		p.Shape = Enum.PartType.Cylinder
	elseif s.kind == "wedge" then
		p.Shape = Enum.PartType.Wedge
	elseif s.kind == "corner" then
		p.Shape = Enum.PartType.CornerWedge
	elseif s.kind == "ball" then
		if s.size.X == s.size.Y and s.size.Y == s.size.Z then
			p.Shape = Enum.PartType.Ball
		else
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
	end
end

local function sign(parent: Instance, s: Kit.Sign, move: CFrame)
	local p = hidden(parent, "sign", Vector3.new(s.w, s.h, 0.05), move * s.cf)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	-- Roblox draws no letters higher than 100 pixels, so a high sign gets fewer pixels, else its words come out too small
	local scale = math.min(if s.lines then 100 else 50, 1000 / s.w, if s.lines then math.huge else 100 / s.h)
	gui.CanvasSize = Vector2.new(math.round(s.w * scale), math.round(s.h * scale))
	gui.LightInfluence = 0
	gui.Parent = p
	local function words(text: string, color: Color3, font: Font, y: number, high: number): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = `trim {color:ToHex()}`
		label.Position, label.Size = UDim2.fromScale(0, y), UDim2.fromScale(1, high)
		label.BackgroundTransparency = 1
		label.FontFace = font
		label.Text, label.TextScaled, label.TextColor3 = text, true, color
		label.Parent = gui
		return label
	end
	local title = if s.font == "label" then Theme.Font.label else Theme.Font.title
	if not s.lines then
		words(s.text, s.color, title, 0, 1)
		return
	end
	-- a page is only read from close by
	gui.MaxDistance = 90
	words(s.text, s.color, title, 0, 0.42)
	-- all lines as big as the longest one can be
	local longest = 1
	for _, line in s.lines do
		longest = math.max(longest, #line)
	end
	for i, line in s.lines do
		local label = words(line, s.under or s.color, Theme.Font.label, 0.22 + i * 0.26, 0.24)
		label.TextScaled, label.TextSize = false, math.floor(math.min(s.h * scale * 0.2, s.w * scale / longest * 2.3))
	end
end

-- a pattern of light, drawn with plain frames on top of a part nobody sees. Only drawn while the camera is near
local function net(parent: Instance, n: Kit.Net, i: number, move: CFrame)
	local p = hidden(parent, "net", Vector3.new(n.size, 0.05, n.size), move * n.cf)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize, gui.LightInfluence, gui.MaxDistance = Vector2.new(600, 600), 0, 170
	gui.Parent = p
	for _, s in if n.kind == "water" then Pattern.water(i, 6) else Pattern.leaves(i, 18) do
		local bit = Instance.new("Frame")
		bit.AnchorPoint, bit.Position, bit.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(s.x, s.y), UDim2.fromScale(s.long, s.wide)
		bit.Rotation, bit.BorderSizePixel = s.turn, 0
		bit.BackgroundColor3, bit.BackgroundTransparency = n.color, 1 - s.a * n.a
		if n.kind == "leaves" then
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(1, 0)
			round.Parent = bit
		end
		bit.Parent = gui
	end
end

local function prompt(spot: Part, name: string)
	local words = PROMPT[name]
	local gate = string.match(name, "^gate_(.+)$")
	if gate then
		words = { Content.area[gate].name, "Go in", "area:" .. gate }
	end
	if string.sub(name, 1, 7) == "Station" then -- the words depend on the player, the screens find them by the name
		words = { "Station", "Train here", "station:" .. name }
	end
	if words then
		local p = Instance.new("ProximityPrompt")
		p.ObjectText, p.ActionText = words[1], words[2]
		p.Style = Enum.ProximityPromptStyle.Custom
		p.HoldDuration, p.MaxActivationDistance, p.RequiresLineOfSight = 0, 12, false
		p:SetAttribute("Go", words[3])
		p.Parent = spot
	end
end

local function folder(parent: Instance, class: string, name: string): any
	local f = Instance.new(class)
	f.Name = name
	f.Parent = parent
	return f
end

-- ───────────── where people walk ─────────────
local FRONT = 16 -- in front of this z nobody fights. Behind it the camera would jump at every pillar that is solid
local HILL = 90 -- east of this x the hill of Power Level Grinding begins
local THICK, KNEE, HEAD = 3, 1.7, 5 -- studs: what counts as thick, what one steps over, what one walks under

local function extents(s: Kit.Shape): (number, number, number)
	local r, u, b, h = s.cf.RightVector, s.cf.UpVector, s.cf.LookVector, s.size / 2
	return math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(b.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(b.Y) * h.Z,
		math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(b.Z) * h.Z
end

-- nobody walks through a tower or a trunk: what stands still, thick and as high as a body is solid
local function firm(w: Kit.Kit)
	for _, s in w.shapes do
		local at = s.cf.Position
		local _, high = extents(s)
		if s.mover == 0 and not (s.fine or s.far) and s.a == 1 and s.mat ~= "neon" and s.cf.UpVector.Y > 0.9 and at.Z > FRONT and math.abs(at.X) < 100 then
			s.solid = s.solid or (math.min(s.size.X, s.size.Z) >= THICK and at.Y - high < KNEE and at.Y + high > HEAD)
		end
	end
end

-- what stands in the way in the square, for the gold arrows
local function ways(w: Kit.Kit): string
	local list = {}
	local function add(cf: CFrame, x: number, z: number)
		local look = cf.LookVector
		table.insert(list, { cf.Position.X, cf.Position.Z, math.atan2(look.X, look.Z), x, z })
	end
	for _, m in w.marks do
		if m.name == "edge" and m.cf.Position.Z > 12 and m.cf.Position.X < 120 then
			add(m.cf, m.size.X / 2, m.size.Z / 2)
		end
	end
	for _, s in w.shapes do
		local at = s.cf.Position
		local x, high, z = extents(s)
		if s.solid and at.Z > FRONT and at.X < 106 and at.Y + high > KNEE and at.Y - high < HEAD then
			if s.cf.UpVector.Y > 0.99 then
				add(s.cf, s.size.X / 2, s.size.Z / 2)
			else
				add(CFrame.new(at), x, z)
			end
		end
	end
	return Ways.write(list, 0, 70)
end

-- One area: its model, and its skyline.
function Build.area(id: string): (Model, Model)
	local look = require((Areas :: any)[id]) :: any
	local w = Kit.new(look.seed)
	local plan = require((script :: any)[id]) :: (Kit.Kit) -> ()
	plan(w)
	firm(w)
	local at = Plan.order(w)
	local origin = Content.area[id].origin
	local move = CFrame.new(origin.x, 0, origin.z)

	local model = Instance.new("Model")
	model.Name = id
	local sky = Instance.new("Model")
	sky.Name = id
	-- always there on every phone, so nobody falls while the rest is still loading
	local floor = folder(model, "Model", "Floor")
	floor.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	if id == Content.areas[1].id then
		local text = folder(floor, "StringValue", "Ways")
		text.Value = ways(w)
	end
	local homes: { [string]: Instance } = {}
	for _, name in { "Main", "Detail", "Move", "Named", "Spots" } do
		homes[name] = folder(model, "Folder", name)
	end
	-- the model of seal number n
	local function sealOf(n: number): Model
		local key = if n > 1 then "Barrier" .. n else "Barrier"
		homes[key] = homes[key] or folder(model, "Model", key)
		local m = homes[key] :: Model
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		return m
	end

	-- one small model for every object, or for every moving or named group of an object
	local groups: { [string]: Model } = {}
	local function group(thing: number, mover: number, fine: boolean, far: boolean): Model
		local key = `{thing} {mover} {fine} {far}`
		local g = groups[key]
		if g then
			return g
		end
		local m = w.movers[mover]
		local home = if far then sky elseif fine then homes.Detail else homes.Main
		g = folder(home, "Model", "o")
		g:SetAttribute("At", at[thing])
		local stands = w.things[thing].at
		if id == Content.areas[1].id and not far and stands.Z > FRONT and stands.X < HILL then
			g:SetAttribute("House", thing) -- it makes room when it stands before the camera: Looks/Areas/Sight.luau
		end
		if m then
			g.Name = m.name or m.kind
			if not far then
				g.Parent = if BARRIER[m.name or ""] then sealOf(m.seal) elseif m.kind ~= "named" then homes.Move else homes.Named
				g.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
			end
			if m.kind ~= "named" then
				for name, value in { Pivot = move * m.cf, Kind = m.kind, Amount = m.amount, Period = m.period, Phase = m.phase, Extra = m.extra } :: { [string]: any } do
					g:SetAttribute(name, value)
				end
				if m.path then
					local corners = {}
					for i, p in m.path do
						local at = move * p
						corners[i] = string.format("%.2f %.2f %.2f", at.X, at.Y, at.Z)
					end
					g:SetAttribute("Path", table.concat(corners, " "))
				end
				if far then
					g:SetAttribute("Sky", true)
				end
			end
			if fine then
				g:SetAttribute("Fine", true)
			end
		end
		groups[key] = g
		return g
	end

	for _, s in w.shapes do
		draw(group(s.thing, s.mover, s.fine, s.far), s, move)
	end
	for _, l in w.lights do
		local p = hidden(group(l.thing, l.mover, l.fine, l.far), "lamp", Vector3.new(0.2, 0.2, 0.2), move * CFrame.new(l.at))
		local lamp = Instance.new("PointLight")
		lamp.Name = if l.lamp then "Lamp" else "Glow" -- lamps are lit after sunset
		lamp.Color, lamp.Shadows = l.color, false
		lamp.Brightness, lamp.Range = Paint.lamp(l.power, l.range)
		lamp.Parent = p
	end
	for _, m in w.sparks do
		if m.kind == "smoke" then
			Air.smoke(hidden(group(m.thing, 0, false, false), "smoke", Vector3.new(1, 0.2, 1), move * m.cf), m.size.X)
			continue
		elseif m.kind == "mist" then
			Air.mist(hidden(group(m.thing, 0, true, false), "mist", m.size, move * m.cf), m.rate, look.life.mist)
			continue
		end
		local kind = table.clone(look.life.motes)
		kind.rate = m.rate
		Air.emitter(hidden(group(m.thing, 0, false, false), "motes", m.size, move * m.cf), "motes", kind, false)
	end
	for _, s in w.signs do
		sign(group(s.thing, s.mover, false, false), s, move)
	end
	for i, n in w.nets do
		net(group(n.thing, n.mover, n.fine, false), n, i, move)
	end
	for _, m in w.marks do
		if m.name == "floor" or m.name == "edge" then
			hidden(floor, m.name, m.size, move * m.cf).CanCollide = true
		elseif m.name == "spawn" then
			spawnPlace(floor, m.size, move * m.cf)
		elseif m.name == "barrier" then
			hidden(sealOf(m.seal), "Wall", m.size, move * m.cf).CanCollide = true
		else
			prompt(hidden(homes.Spots, m.name, m.size, move * m.cf), m.name)
		end
	end
	return model, sky
end

-- Writes the land of every finished area that did not come with the place file, the lobby's first, a piece in every frame.
-- Lune has no terrain to write to
local function land(world: Instance)
	local ground = Workspace:FindFirstChildOfClass("Terrain") :: any
	local can = ground ~= nil and pcall(function()
		return ground.WriteVoxels
	end)
	if not can then
		return
	end
	local function lay(plot: any, x: number, z: number)
		if not Land.there(ground, plot, x, z) then
			Land.write(ground, plot, x, z, function()
				task.wait()
			end)
		end
	end
	task.spawn(function()
		for _, area in Content.areas do
			local plot = script.Lands:FindFirstChild(area.id)
			if plot and world:FindFirstChild(area.id) then
				local fine, why = pcall(lay, require(plot) :: any, area.origin.x, area.origin.z)
				if not fine then
					warn(`{area.name} has no ground: {why}`) -- the other areas still get theirs
				end
			end
		end
	end)
end

-- Builds every finished area that is not in the world yet, and the land under all of them.
function Build.missing(world: Instance, skies: Instance): { string }
	local made = {}
	for _, area in Content.areas do
		if script:FindFirstChild(area.id) and not world:FindFirstChild(area.id) then
			local model, sky = Build.area(area.id)
			model.Parent, sky.Parent = world, skies
			table.insert(made, area.id)
		end
	end
	land(world)
	return made
end

return Build
