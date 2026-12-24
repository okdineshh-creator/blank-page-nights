--!strict
-- The great seals: walls of magic between the player and the next fight. Every area has five: 1 in the great gate, 2 to 4
-- between the duel rings, 5 at the way on. They crack as they are hit and burst into pieces when a spell breaks them.
-- Every phone shows its own. The parts come from src/world/Realm.luau: Piece, Glow, Seal, Crack1 to Crack3, Lock and Wall.
local Workspace = game:GetService("Workspace")

type Shard = { part: BasePart, rest: CFrame, color: Color3, push: Vector3, turn: Vector3, wait: number }
type Seal = {
	x: number, z: number, wall: BasePart, away: Vector3, shards: { Shard }, light: { Instance }, cracks: { { Instance } }, lock: { Instance },
	crack: number, gone: boolean, shut: boolean, hit: number, burst: number?,
	at: CFrame, half: number, veil: number, -- veil = 0 to be seen, up to VEIL while it stands between the camera and the player
}
local Seals = {}

local NEAR = 16 -- studs, how far an event may be from the seal it means
local LAST = 1.7 -- seconds until the last piece is gone
local FLASH = 0.22
local VEIL = 0.9 -- how clear a seal gets in front of the camera
local MARGIN = 7 -- studs beside a seal that still count as in front of the camera
local REACH = 45 -- studs, a camera farther from the player than this is telling a story and sees every seal

local seals: { Seal } = {}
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
	for _, d in s.light do
		see(d, if d:IsA("PointLight") and not s.gone then 0 else hide)
	end
	for stage, parts in s.cracks do
		for _, d in parts do
			see(d, if s.crack >= stage then hide else 1)
		end
	end
	for _, d in s.lock do
		see(d, if s.shut then hide else 1)
	end
end

-- shows a seal as it is now, with nothing in the air
local function rest(s: Seal)
	s.burst = nil
	s.wall.CanCollide = not s.gone
	for _, shard in s.shards do
		shard.part.CFrame, shard.part.Color = shard.rest, shard.color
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
		x = at.X, z = at.Z, wall = wall, away = at.LookVector, shards = {}, light = {}, cracks = { {}, {}, {} }, lock = {},
		crack = 0, gone = false, shut = false, hit = -9, burst = nil, at = at, half = wall.Size.X / 2, veil = 0,
	}
	for _, group in model:GetChildren() do
		if weak and group:GetAttribute("Fine") then
			continue
		end
		local list = if group.Name == "Lock" then s.lock else s.light
		local stage = tonumber(string.match(group.Name, "^Crack(%d)$"))
		if stage then
			list = s.cracks[stage]
		end
		for _, d in group:GetDescendants() do
			if group.Name == "Piece" and d:IsA("BasePart") then
				local far = (d.CFrame.Position - at.Position) * Vector3.new(1, 0, 1)
				table.insert(s.shards, {
					part = d, rest = d.CFrame, color = d.Color, wait = far.Magnitude / 130 + math.random() * 0.12,
					push = far * 0.7 + Vector3.new(0, 6 + math.random() * 24, 0), turn = Vector3.new(math.random() * 10 - 5, math.random() * 10 - 5, math.random() * 10 - 5),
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

-- Takes the seals of one area. All of them are whole.
function Seals.take(area: Instance?, low: boolean)
	for _, s in seals do
		if s.burst then
			s.gone = true
			rest(s)
		end
	end
	table.clear(seals)
	weak = low
	for n = 1, 5 do
		local model = area and area:FindFirstChild(if n > 1 then "Barrier" .. n else "Barrier")
		local s = model and read(model)
		if s then
			table.insert(seals, s)
			rest(s)
		end
	end
end

-- Every seal is whole and nothing is cracked: the start of a run.
function Seals.mend()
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
		return false
	elseif hp > 0 then
		s.hit = if crack > 0 or s.crack > 0 then os.clock() else -9
		s.crack, s.gone = crack, false
		rest(s)
	elseif not s.gone then
		s.gone, s.burst = true, os.clock()
		s.wall.CanCollide = false
		if s.away:Dot(Vector3.new(s.x, 0, s.z) - me * Vector3.new(1, 0, 1)) < 0 then
			s.away = -s.away
		end
		for _, d in s.lock do
			see(d, 1)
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
local before = 0

-- does the look from the camera to the player go through this seal?
local function between(s: Seal, me: Vector3, eye: Vector3): boolean
	local a, b = s.at:PointToObjectSpace(me), s.at:PointToObjectSpace(eye)
	if a.Z * b.Z >= 0 or (me - eye).Magnitude > REACH then
		return false
	end
	local x = a.X + (b.X - a.X) * a.Z / (a.Z - b.Z)
	return math.abs(x) < s.half + MARGIN
end

-- the pieces in the air, and the flash of a hit. me = the player, eye = the camera
function Seals.step(now: number, me: Vector3, eye: Vector3)
	table.clear(parts)
	table.clear(places)
	local most = (now - before) * 5
	before = now
	for _, s in seals do
		local burst = s.burst
		local veil = if not s.gone and between(s, me, eye) then VEIL else 0
		if veil ~= s.veil then
			s.veil += math.clamp(veil - s.veil, -most, most)
			if not burst then
				show(s)
			end
		end
		if burst then
			local t = now - burst
			if t > LAST then
				rest(s)
				continue
			end
			-- the light flares up and dies, then the pieces fly
			local dim = math.clamp(t / 0.5, 0, 1)
			for _, d in s.light do
				see(d, dim)
			end
			for _, list in s.cracks do
				for _, d in list do
					see(d, dim)
				end
			end
			for i, shard in s.shards do
				local own = t - shard.wait
				if own > 0 then
					if weak and i % 3 ~= 0 then
						see(shard.part, 1)
						continue
					end
					local at = shard.rest.Position + (shard.push + s.away * (34 + i % 7 * 6)) * own - Vector3.new(0, 30 * own * own, 0)
					table.insert(parts, shard.part)
					table.insert(places, CFrame.new(at) * CFrame.Angles(shard.turn.X * own, shard.turn.Y * own, shard.turn.Z * own) * shard.rest.Rotation)
					see(shard.part, math.clamp((own - 0.7) / 0.7, 0, 1))
				end
			end
		elseif now - s.hit < FLASH + 0.1 then
			-- a short bright shiver through the glass
			local x = math.clamp((now - s.hit) / FLASH, 0, 1)
			for i, shard in s.shards do
				if i % 2 == 0 or not weak then
					shard.part.Color = Color3.new(1, 1, 1):Lerp(shard.color, x)
				end
			end
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return Seals
