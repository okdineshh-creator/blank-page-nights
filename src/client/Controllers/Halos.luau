--!strict
-- The looks of the 28 nights, worn by players and seen by everybody: drifting pages, ink ribbons, star dust and a crown
-- of dawn light. The server says who wears which, in the attribute Halo of the player. Nothing is drawn near the ground
-- in front of the player, so a fight stays easy to read.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Theme = require(Shared.Theme)
local Painter = require(script.Parent.Painter)

local Halos = {}

local C, INK = Theme.Color, Content.element.ink
local FAR, MOST = 130, 8 -- studs, and how many are drawn at once: the nearest ones
local shown: { [Player]: { look: string, layer: Painter.Layer } } = {}
local lookAt = 0

-- one table of each for good, the painter remembers them
local DUST = { C.gold, C.goldPale, C.white }
local RUN = { { INK.deep, INK.deep:Lerp(INK.main, 0.6) }, { INK.deep:Lerp(INK.main, 0.6), INK.main }, { INK.main, INK.glow } } -- ink, from its tail to its tip
local SUN = { C.goldPale, C.gold, Content.element.fire.main }
local COMES, STAYS, AWAY = { 0, 0.8, 1 }, { 1, 1 }, { 0.85, 0.4, 0 } -- how solid from one end to the other
local WIDE = { 0.06, 0.4, 0.62, 0.04 } -- a stroke of the pen: thin, broad, thin

local function around(root: CFrame, angle: number, radius: number, y: number): CFrame
	return root * CFrame.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
end

-- a band that winds around the player, from angle a on over arc and from low to high
local function wind(d: any, root: CFrame, a: number, arc: number, radius: number, low: number, high: number, w0: number, w1: number, colors: { Color3 }, fade: { number }, look: string?)
	local b, pull = a + arc, 4 / 3 * math.tan(arc / 4) * radius
	local from, to = around(root, a, radius, low).Position, around(root, b, radius, high).Position
	local rise = Vector3.new(0, (high - low) / 3, 0)
	local out = root:VectorToWorldSpace(Vector3.new(-math.sin(a), 0, math.cos(a))) * pull + rise
	local back = root:VectorToWorldSpace(Vector3.new(-math.sin(b), 0, math.cos(b))) * pull + rise
	d:lick(from, from + out, to - back, to, w0, w1, colors, fade, 1, look)
end

-- draw(d, t, root, head): root is the ground under the player, head the top of the head
local DRAW: { [string]: (any, number, CFrame, CFrame) -> () } = {
	-- a whirl of loose pages, each with a little light behind it
	pages = function(d, t, root)
		for i = 1, if d.low then 4 else 8 do
			local a = t * 0.8 + i / 8 * 2 * math.pi
			local y = 0.9 + (i * 0.618) % 1 * 4.2 + math.sin(t * 1.3 + i) * 0.28
			local far = 2.3 + 0.35 * math.sin(t * 0.9 + i * 2)
			local at = around(root, a, far, y) * CFrame.Angles(math.sin(t * 1.7 + i) * 0.5, 0.6 - a, math.cos(t * 1.1 + i * 2) * 0.6)
			d:box(at, Vector3.new(0.62, 0.82, 0.04), if i % 3 == 0 then C.goldPale else C.parchment, 1, "paper")
			for line = -1, if d.low then -1 else 1 do
				d:box(at * CFrame.new(if line == 1 then -0.07 else 0, line * -0.19, 0), Vector3.new(if line == 1 then 0.28 else 0.42, 0.06, 0.06), C.ink, 1, "paper")
			end
			if not d.low then
				wind(d, root, a - 0.75, 0.7, far, y - 0.25, y, 0.05, 0.5, DUST, COMES)
			end
		end
	end,
	-- two strokes of ink that wind up around the player and never dry
	ribbons = function(d, t, root)
		local arc = math.rad(115)
		for side = 0, 1 do
			local a = t * 1.3 + side * math.pi
			local far, low = 2.15 + 0.15 * math.sin(t * 0.9 + side * 2), 0.5 + 0.2 * math.sin(t * 1.7 + side * 3)
			for part = 0, 2 do
				-- a little longer than its share, so no gap shows where two of them meet
				wind(d, root, a + part * arc, arc * 1.04, far, low + part * 1.5, low + (part + 1.04) * 1.5, WIDE[part + 1], WIDE[part + 2], RUN[part + 1], if part == 0 then COMES else STAYS, "ink")
			end
			for drop = 1, if d.low then 1 else 3 do -- and drops that come off the end
				local x = (t * 0.7 + drop / 3 + side * 0.17) % 1
				local size = 0.24 * (1 - x) + 0.05
				d:ball(around(root, a + 3 * arc + drop * 0.35, far + x * 0.5, low + 4.6 + x * 1.1 - x * x * 1.6), Vector3.new(size, size * 1.25, size), INK.glow, 1 - x)
			end
		end
	end,
	-- a band of star dust, and stars that sink down around the player
	stars = function(d, t, root)
		local tilted = root * CFrame.new(0, 2.6, 0) * CFrame.Angles(math.rad(14) * math.sin(t * 0.5), 0, math.rad(16))
		for i = 0, if d.low then 1 else 2 do
			wind(d, tilted, t * 1.1 + i * math.rad(120), math.rad(112), 2.35, 0, 0, 0.12, 0.85, DUST, COMES)
		end
		for i = 1, if d.low then 7 else 16 do
			local x = (t * 0.15 + i * 0.618) % 1 -- 0 up high, 1 on the ground
			local light = math.min(1, 3 * math.sin(x * math.pi))
			local size = (0.13 + 0.2 * ((i * 0.381) % 1)) * light * (0.7 + 0.3 * math.sin(t * 6 + i * 3))
			local at = around(root, i * 2.4 + t * 0.6, 1.5 + 0.9 * light, 6.4 * (1 - x)) * CFrame.Angles(0, t + i, 0)
			-- four points: one long stroke up, one across
			d:box(at * CFrame.Angles(0, 0, math.rad(45)), Vector3.new(size, size, size * 0.5), if i % 3 == 0 then C.white else C.goldPale, light)
			if i % 2 == 0 and not d.low then
				d:box(at, Vector3.new(size * 0.22, size * 3.4, size * 0.22), C.white, light * 0.9)
				d:box(at, Vector3.new(size * 2.6, size * 0.2, size * 0.2), C.white, light * 0.9)
			end
		end
		d:light(root.Position + Vector3.new(0, 3, 0), C.goldPale, 9, 0.35)
	end,
	-- a crown of light, and a sun that comes up behind the head
	dawn = function(d, t, _, head)
		local at = head * CFrame.new(0, 0.62 + 0.08 * math.sin(t * 1.8), 0) * CFrame.Angles(0, t * 0.7, 0)
		d:ring(at, 0.86, 0.16, C.gold, 1)
		d:ring(at * CFrame.new(0, -0.05, 0), 1.16 + 0.05 * math.sin(t * 3), 0.05, C.goldPale, 0.6)
		for i = 1, 8 do
			local tall = i % 2 == 0
			local spike = around(at, i / 8 * 2 * math.pi, 0.84, 0)
			d:cone(spike, 0.16, if tall then 0.95 else 0.55, C.gold:Lerp(C.goldPale, 0.45), 1)
			if tall then
				d:ball(spike * CFrame.new(0, 1.02, 0), 0.17, C.white, 1)
			end
		end
		local sun = head * CFrame.new(0, -0.75, 0.85)
		for i = 1, if d.low then 5 else 11 do
			local n = if d.low then 5 else 11
			local a = math.rad(-8 + (i - 1) / (n - 1) * 196)
			local way = sun:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0))
			local from = sun.Position + way * 0.55
			local to = from + way * (if i % 2 == 0 then 1.9 else 2.7) * (0.9 + 0.1 * math.sin(t * 2.2 + i * 2))
			d:lick(from, from:Lerp(to, 0.33), from:Lerp(to, 0.66), to, 0.5, 0.95, SUN, AWAY, 0.8)
		end
		d:motes(head * CFrame.new(0, -1.2, 0), t, { n = 8, radius = 1.4, height = 3.4, color = C.goldPale, size = 0.13, period = 2.4, spin = 0.8, mat = "neon" })
		d:light(at.Position, C.gold, 10, 0.5)
	end,
}

local function hide(player: Player)
	local halo = shown[player]
	if halo then
		shown[player] = nil
		halo.layer:clear()
	end
end

-- Once a second: who wears what now.
local function look(now: number)
	if now < lookAt then
		return
	end
	lookAt = now + 1
	for _, player in Players:GetPlayers() do
		local id = player:GetAttribute("Halo")
		local halo = shown[player]
		if halo and halo.look ~= id then
			hide(player)
			halo = nil :: any
		end
		if not halo and type(id) == "string" and DRAW[id] then
			shown[player] = { look = id, layer = Painter.layer() }
		end
	end
end

type Near = { player: Player, root: CFrame, head: CFrame, far: number }

local function near(eye: Vector3): { Near }
	local found: { Near } = {}
	for player in shown do
		local character = player.Character
		local body, head = character and character:FindFirstChild("HumanoidRootPart"), character and character:FindFirstChild("Head")
		local human = character and character:FindFirstChildOfClass("Humanoid")
		if body and body:IsA("BasePart") and head and head:IsA("BasePart") then
			local far = (body.CFrame.Position - eye).Magnitude
			if far < FAR then
				local legs = if human and human.HipHeight > 0.5 then human.HipHeight else 2
				table.insert(found, {
					player = player, far = far, root = body.CFrame * CFrame.new(0, -body.Size.Y / 2 - legs, 0),
					head = body.CFrame.Rotation + head.CFrame.Position + Vector3.new(0, head.Size.Y / 2, 0),
				})
			end
		end
	end
	table.sort(found, function(a: Near, b: Near)
		return a.far < b.far
	end)
	return found
end

local function step()
	local t, camera = os.clock(), Workspace.CurrentCamera
	look(t)
	if not camera or not next(shown) then
		return
	end
	local list = near(camera.CFrame.Position)
	for _, halo in shown do
		halo.layer:open()
	end
	for i = 1, math.min(#list, if Painter.low then 3 else MOST) do
		local halo = shown[list[i].player]
		DRAW[halo.look](halo.layer:draw(), t, list[i].root, list[i].head)
	end
	for _, halo in shown do
		halo.layer:close()
	end
end

function Halos.start()
	Players.PlayerRemoving:Connect(hide)
	Painter.each(23, step)
end

return Halos
