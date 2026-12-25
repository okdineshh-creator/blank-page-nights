--!strict
-- The great seals: walls of magic between the player and the next fight. Every area has nine: 1 in the great gate, 2 to 8
-- between the duel rings, 9 at the way on. They crack while a wave is beaten and burst when its last enemy falls.
-- Every phone shows its own. The parts come from src/world/Realm.luau: Piece, Glow, Seal, Crack1 to Crack3, Lock and Wall.
local Workspace = game:GetService("Workspace")

type Shard = { part: BasePart, rest: CFrame, color: Color3, glass: number, push: Vector3, turn: Vector3, wait: number, swell: number, clear: number }
type Seal = {
	x: number, z: number, wall: BasePart, away: Vector3, shards: { Shard }, glow: { Instance }, sign: { Instance }, cracks: { { Instance } }, lock: { Instance },
	out: { Instance }, -- small parts that a weak phone leaves out
	crack: number, gone: boolean, shut: boolean, hit: number, burst: number?,
	at: CFrame, half: number, veil: number, turned: number, -- veil = 0 to be seen, up to VEIL while it stands between the camera and the player
	white: number, dim: number, -- how far the flash of a hit and the dying glow have come. Both go in a few steps: every change of a part costs time
}
local Seals = {}

local COUNT = 9
local NEAR = 16 -- studs, how far an event may be from the seal it means
local LAST = 1.7 -- seconds until the last piece is gone
local SWELL = 0.1 -- seconds the glass swells and trembles before it gives way
local DRAG = 1.5 -- how fast the pieces lose their speed
local FADE = { { 0.75, 0.35 }, { 0.95, 0.65 }, { 1.15, 1 } } -- after so many seconds in the air a piece is so clear
local FLASH = 0.22
local VEIL = 0.9 -- how clear a seal gets in front of the camera
local MARGIN = 7 -- studs beside a seal that still count as in front of the camera
local REACH = 45 -- studs, a camera farther from the player than this is telling a story and sees every seal

local seals: { [number]: Seal } = {} -- by their number, 1 to COUNT
local fell: { Vector3 } = {} -- where a seal broke that this phone did not have yet
local world: Instance? = nil -- the folder of all areas, and the area these seals stand in
local area = ""
local looked = 0
local weak = false

local function see(d: Instance, hide: number)
	if d:IsA("BasePart") then
		d.LocalTransparencyModifier = hide
	elseif d:IsA("PointLight") then
		d.Enabled = hide < 0.5 and not weak
	end
end

-- every piece as clear as it has to be now
local function show(s: Seal)
	local hide = if s.gone then 1 else s.veil
	for _, shard in s.shards do
		see(shard.part, hide)
	end
	for _, d in s.glow do
		see(d, if d:IsA("PointLight") and not s.gone then 0 else hide)
	end
	for _, d in s.sign do
		see(d, hide)
	end
	for stage, parts in s.cracks do
		for _, d in parts do
			see(d, if s.crack >= stage then hide else 1)
		end
	end
	for _, d in s.lock do
		see(d, if s.shut then hide else 1)
	end
	for _, d in s.out do
		see(d, 1)
	end
end

-- shows a seal as it is now, with nothing in the air
local function rest(s: Seal)
	s.burst, s.white = nil, 1
	s.wall.CanCollide = not s.gone
	for _, shard in s.shards do
		shard.part.CFrame, shard.part.Color, shard.part.Transparency = shard.rest, shard.color, shard.glass
	end
	show(s)
end

local function read(model: Instance): Seal?
	local wall = model:FindFirstChild("Wall")
	if not wall or not wall:IsA("BasePart") then
		return nil
	end
	local at = wall.CFrame
	local s: Seal = {
		x = at.X, z = at.Z, wall = wall, away = at.LookVector, shards = {}, glow = {}, sign = {}, cracks = { {}, {}, {} }, lock = {}, out = {},
		crack = 0, gone = false, shut = false, hit = -9, burst = nil, at = at, half = wall.Size.X / 2, veil = 0, turned = 0, white = 1, dim = 0,
	}
	for _, group in model:GetChildren() do
		local out = weak and group:GetAttribute("Fine") == true
		local stage = tonumber(string.match(group.Name, "^Crack(%d)$"))
		local list = if out then s.out elseif stage then s.cracks[stage] elseif group.Name == "Lock" then s.lock elseif group.Name == "Glow" then s.glow else s.sign
		for _, d in group:GetDescendants() do
			if group.Name == "Piece" and not out and d:IsA("BasePart") then
				local far = (d.CFrame.Position - at.Position) * Vector3.new(1, 0, 1)
				local edge = math.min(1, far.Magnitude / s.half)
				table.insert(s.shards, {
					part = d, rest = d.CFrame, color = d.Color, glass = d.Transparency, wait = far.Magnitude / 200 + math.random() * 0.1, swell = 2.2 * (1 - edge * edge), clear = 0,
					push = far * 1.3 + Vector3.new(0, 12 + math.random() * 30, 0), turn = Vector3.new(math.random() * 18 - 9, math.random() * 18 - 9, math.random() * 18 - 9),
				})
			elseif group ~= wall and (d:IsA("BasePart") or d:IsA("PointLight")) then
				table.insert(list, d)
			end
		end
	end
	return s
end

local function nearest(x: number, z: number): Seal?
	local found, best = nil :: Seal?, NEAR
	for _, s in seals do
		local far = math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2)
		if far < best then
			found, best = s, far
		end
	end
	return found
end

-- A seal always comes whole, but on a phone often a moment after the scripts have started
local function look()
	local home = world and world:FindFirstChild(area)
	for n = 1, COUNT do
		local model = home and not seals[n] and home:FindFirstChild(if n > 1 then "Barrier" .. n else "Barrier")
		local s = model and read(model)
		if s then
			for _, at in fell do
				s.gone = s.gone or (at - Vector3.new(s.x, 0, s.z)).Magnitude < NEAR
			end
			seals[n] = s
			rest(s)
		end
	end
end

-- Takes the seals of one area in the folder of all areas. All of them are whole.
function Seals.take(folder: Instance, id: string, low: boolean)
	for _, s in seals do
		if s.burst then
			s.gone = true
			rest(s)
		end
	end
	table.clear(seals)
	world, area, weak = folder, id, low
	look()
end

-- A phone that turned out to be slow, or fast enough after all: the same seals with fewer or more parts.
function Seals.low(low: boolean)
	weak = low
	for n, s in seals do
		rest(s)
		local new = read(s.wall.Parent :: Instance) :: Seal
		new.crack, new.gone, new.shut = s.crack, s.gone, s.shut
		seals[n] = new
		rest(new)
	end
end

-- Hides once more what is not to be seen now. A great scene swallows the place around it and then shows every part again,
-- also the pieces of a wall that was broken before.
function Seals.hide()
	for _, s in seals do
		if s.gone and not s.burst then
			show(s)
		end
		for stage, list in s.cracks do
			for _, d in if s.crack < stage then list else {} do
				see(d, 1)
			end
		end
		for _, list in { s.out, if s.shut then {} else s.lock } do
			for _, d in list do
				see(d, 1)
			end
		end
	end
end

-- Every seal is whole and nothing is cracked: the start of a run.
function Seals.mend()
	table.clear(fell)
	for _, s in seals do
		s.crack, s.gone, s.shut = 0, false, false
		rest(s)
	end
end

-- Is there a finished seal near this place?
function Seals.at(x: number, z: number): boolean
	return nearest(x, z) ~= nil
end

-- A seal was hit, or came back. crack = 0 whole to 3 nearly through. hp 0 breaks it, away from the player at me.
function Seals.hit(x: number, z: number, crack: number, hp: number, me: Vector3): boolean
	local s = nearest(x, z)
	if not s then
		if hp <= 0 then
			table.insert(fell, Vector3.new(x, 0, z))
		end
		return false
	elseif hp > 0 then
		local shiver = crack > 0 or s.crack > 0
		if crack ~= s.crack or s.gone then
			s.crack, s.gone = crack, false
			rest(s)
		end
		if shiver then
			s.hit, s.white = os.clock(), -1
		end
	elseif not s.gone then
		s.gone, s.burst, s.dim = true, os.clock(), 0
		s.wall.CanCollide = false
		if s.away:Dot(Vector3.new(s.x, 0, s.z) - me * Vector3.new(1, 0, 1)) < 0 then
			s.away = -s.away
		end
		-- the flash hides that the sign, the cracks and the chains go at once
		for _, list in { s.sign, s.lock, s.cracks[1], s.cracks[2], s.cracks[3] } do
			for _, d in list do
				see(d, 1)
			end
		end
		for i, shard in s.shards do
			shard.clear = if weak and i % 3 ~= 0 then 1 else 0 -- weak phones see every third piece fly
			see(shard.part, shard.clear)
			-- the magic is torn: every piece burns brighter than the wall did
			shard.part.Color = shard.color:Lerp(Color3.new(1, 1, 1), 0.3)
			shard.part.Transparency = shard.glass * 0.4
		end
	end
	return true
end

-- Chains over a seal nobody can break yet.
function Seals.lock(x: number, z: number, shut: boolean)
	local s = nearest(x, z)
	if s and s.shut ~= shut then
		s.shut = shut
		rest(s)
	end
end

-- Mends what is broken once nobody is fighting any more.
function Seals.broken(): boolean
	for _, s in seals do
		if s.gone and not s.burst then
			return true
		end
	end
	return false
end

local parts: { BasePart }, places: { CFrame } = {}, {}

-- does the look from the camera to the player go through this seal?
local function between(s: Seal, me: Vector3, eye: Vector3): boolean
	local a, b = s.at:PointToObjectSpace(me), s.at:PointToObjectSpace(eye)
	if a.Z * b.Z >= 0 or (me - eye).Magnitude > REACH then
		return false
	end
	local x = a.X + (b.X - a.X) * a.Z / (a.Z - b.Z)
	return math.abs(x) < s.half + MARGIN
end

-- A burst after t seconds: the glass swells toward the player and trembles, then it is thrown out into the next court
local function fly(s: Seal, t: number)
	local dim = math.ceil(math.clamp(t / 0.32, 0, 1) * 4) / 4
	if dim ~= s.dim then
		s.dim = dim
		for _, d in s.glow do
			see(d, dim)
		end
	end
	for i, shard in s.shards do
		if shard.clear >= 1 then
			continue
		end
		local own = t - SWELL - shard.wait
		local at, turn = shard.rest.Position, shard.rest.Rotation
		if own <= 0 then
			local shake = math.sin(t * 190 + i * 2.4) * 0.22
			at += Vector3.new(shake, shake * 0.6, 0) - s.away * (shard.swell * math.min(1, t / SWELL))
		else
			local far = (1 - math.exp(-DRAG * own)) / DRAG
			at += (shard.push + s.away * (62 + i % 7 * 11)) * far - s.away * shard.swell - Vector3.new(0, 30 * own * own, 0)
			turn = CFrame.Angles(shard.turn.X * own, shard.turn.Y * own, shard.turn.Z * own) * turn
		end
		table.insert(parts, shard.part)
		table.insert(places, CFrame.new(at) * turn)
		for _, f in FADE do
			if own >= f[1] and shard.clear < f[2] then
				shard.clear = f[2]
				see(shard.part, f[2])
			end
		end
	end
end

-- the pieces in the air, and the flash of a hit. me = the player, eye = the camera
function Seals.step(now: number, me: Vector3, eye: Vector3)
	if now - looked > 0.5 then
		looked = now
		look()
	end
	table.clear(parts)
	table.clear(places)
	for _, s in seals do
		local burst = s.burst
		local veil = if not s.gone and between(s, me, eye) then VEIL else 0
		if veil ~= s.veil and now - s.turned > 0.05 then
			s.turned = now
			s.veil += math.clamp(veil - s.veil, -VEIL / 3, VEIL / 3)
			if not burst then
				show(s)
			end
		end
		if burst then
			local t = now - burst
			if t > LAST then
				rest(s)
			else
				fly(s, t)
			end
		elseif s.white < 1 then
			-- a short bright shiver through the glass
			local x = math.floor(math.clamp((now - s.hit) / FLASH, 0, 1) * 3) / 3
			if x > s.white then
				s.white = x
				for i, shard in s.shards do
					if i % 2 == 0 or not weak then
						shard.part.Color = Color3.new(1, 1, 1):Lerp(shard.color, x)
					end
				end
			end
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return Seals
