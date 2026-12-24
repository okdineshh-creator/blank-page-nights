--!strict
-- Loot on this player's screen: it jumps out of a fallen enemy, lies there and shines, flies to the player who picks
-- it up, pours into the chest at home and burns away when the player falls. The server decides what happens; this
-- only draws it. Sounds and the bag button listen to the same events themselves.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Draw = require(Shared.Kit.Draw)
local Ease = require(Shared.Kit.Ease)
local Look = require(Shared.Looks.Loot)
local Grind = require(Shared.Content.Grind)
local Rules = require(Shared.Rules.Loot)
local Follow = require(script.Parent.Follow)
local Painter = require(script.Parent.Painter)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)
local Try = require(Shared.Util.Try)

type Piece = { item: string, from: Vector3, at: Vector3, born: number, seed: number }
type Flight = { item: string, from: Vector3, to: () -> Vector3, start: number, time: number, high: number, seed: number, size: number }
type Ash = { item: string, at: Vector3, away: Vector3, start: number, seed: number }

local Drops = {}

local JUMP, HOP = 0.4, 0.55 -- seconds until the first and the second landing
local SIZE = 1.6 -- how big a piece is out in the world, where the camera hangs far back
local FLOAT = 1.75 -- studs above the ground
local FADE = 0.35
local NEAR, CROWD = 60, 28 -- studs within which a piece is drawn in full, and when a lot of it lies around
local MANY, SHINE = 22, 12 -- pieces that count as a lot, and how many of the newest keep their full light then
local FLY, POUR = 0.42, 0.75 -- seconds of one flight: to the player, to the chest
local STREAM = 1.1 -- seconds over which the bag empties at home
local HOME = 170 -- studs from the chest that count as being home
local WAIT = 90 -- seconds a full bag waits for its player to arrive at the chest

local me = Players.LocalPlayer
local pieces: { [number]: Piece } = {}
local flights: { Flight } = {}
local ashes: { Ash } = {}
local pouring: { list: { string }, till: number }? = nil
local layer: Painter.Layer
local now, newest = 0, 0

local function chest(): Vector3?
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.CFrame.Position + Vector3.new(0, 0.6, 0) else nil
end

-- A marked place in the lobby: "chest" is the middle of the open lid, "forgeFire" the fire over the anvil.
local function spot(name: string): Vector3?
	local world = Workspace:FindFirstChild("World")
	local hub = world and world:FindFirstChild("chimewick")
	local spots = hub and hub:FindFirstChild("Spots")
	local part = spots and spots:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part.CFrame.Position else nil
end

-- ───────────────────────── events ─────────────────────────

local function drop(e: any)
	local from = Vector3.new(e.x or e.list[1].x, 2.4, e.z or e.list[1].z)
	for i, one in e.list do
		newest = math.max(newest, one.id)
		pieces[one.id] = { item = one.item, from = from, at = Vector3.new(one.x, 0, one.z), born = now + (i - 1) * 0.03, seed = one.id * 1.7 }
	end
end

local function bodyOf(piece: Piece): (Vector3, number)
	local t = now - piece.born
	if t <= 0 then
		return piece.from, 0
	elseif t < JUMP then
		local x = t / JUMP
		return piece.from:Lerp(piece.at + Vector3.new(0, FLOAT, 0), x) + Vector3.new(0, 4 * x * (1 - x) * 5.5, 0), SIZE * (0.4 + 0.6 * x)
	elseif t < HOP then
		local x = (t - JUMP) / (HOP - JUMP)
		return piece.at + Vector3.new(0, FLOAT + 4 * x * (1 - x) * 1.2, 0), SIZE
	end
	return piece.at + Vector3.new(0, FLOAT + math.sin(t * 2.2 + piece.seed) * 0.2, 0), SIZE
end

local function take(e: any)
	for i, id in e.ids or {} do
		local piece = pieces[id]
		if piece then
			pieces[id] = nil
			local from = bodyOf(piece)
			table.insert(flights, {
				item = piece.item, from = from, to = function()
					return chest() or from
				end, start = now + math.min(i - 1, 12) * 0.035, time = FLY, high = 3, seed = piece.seed, size = SIZE,
			})
		end
	end
end

-- The bag as single pieces, the best last, at most thirty: enough to look like a lot.
local function spread(list: { [string]: number }): { string }
	local out = {}
	local rows = Rules.rows(list)
	for i = #rows, 1, -1 do
		local n = rows[i].n
		for _ = 1, math.min(n, math.max(1, math.ceil(math.sqrt(n)))) do
			table.insert(out, rows[i].id)
		end
	end
	while #out > 30 do
		table.remove(out, 1)
	end
	return out
end

local function lost(e: any)
	local at = chest()
	if not at then
		return
	end
	for i, item in spread(e.list) do
		local turn = i * 2.4
		local far = 2.5 + Ease.rand(i * 1.3) * 5
		table.insert(ashes, { item = item, at = at, away = Vector3.new(math.cos(turn) * far, 2 + Ease.rand(i * 2.1) * 3, math.sin(turn) * far), start = now, seed = i })
	end
end

local function pour()
	local waiting = pouring
	if not waiting then
		return
	end
	local from, to = chest(), spot("chest")
	if now > waiting.till or not to then
		pouring = nil
	elseif from and (from - to).Magnitude < HOME then
		pouring = nil
		for i, item in waiting.list do
			table.insert(flights, {
				item = item, from = from, to = function()
					return to
				end, start = now + 0.5 + (i - 1) / math.max(1, #waiting.list - 1) * STREAM, time = POUR, high = 9, seed = i, size = SIZE,
			})
		end
	end
end

-- Somebody else has forged a beast: the fire in the lobby shows its rank to everybody who stands there.
local function forged(e: any)
	local fire, at = spot("forgeFire"), chest()
	local Effects = script.Parent.Parent:FindFirstChild("Fx")
	local Feel: any = Try.load(Effects and Effects:FindFirstChild("Common"), "Feel")
	if not fire or not at or not Feel or (fire - at).Magnitude > HOME then
		return
	end
	local function play(name: string, colors: any?)
		(Feel :: any).at(name, fire, colors)
	end
	play("forge.hit")
	task.delay(0.35, play, "forge.hit")
	task.delay(0.8, play, "forge." .. (if e.devil then "devil" else e.rank), if e.devil then Content.devil else Content.rank[e.rank])
end

-- ───────────────────────── drawing ─────────────────────────

local function trail(d: Draw.Draw, f: Flight, x: number, color: Color3)
	local to = f.to()
	local points = {}
	for i = 0, 4 do
		local y = math.max(0, x - (4 - i) * 0.055)
		local e = Ease.inQuad(y)
		table.insert(points, f.from:Lerp(to, e) + Vector3.new(0, 4 * y * (1 - y) * f.high, 0))
	end
	d:path(points, 0.02, 0.24 * f.size, color, 0, 0.75)
end

local function fly(d: Draw.Draw)
	for i = #flights, 1, -1 do
		local f = flights[i]
		local x = (now - f.start) / f.time
		local item = Content.lootItem[f.item]
		if x >= 1.5 then
			table.remove(flights, i)
		elseif x >= 1 then
			-- a small splash where it went in
			local y = (x - 1) / 0.5
			d:ring(CFrame.new(f.to()) * CFrame.Angles(math.rad(90), 0, 0), 0.4 + y * 1.3, 0.14 * (1 - y), item.light, 1 - y)
			d:sparks(f.to(), y * 0.3, { n = 5, seed = f.seed, color = item.light, speed = 9, life = 0.3, size = 0.16, gravity = 10 })
		else
			local y = math.max(0, x)
			local at = f.from:Lerp(f.to(), Ease.inQuad(y)) + Vector3.new(0, 4 * y * (1 - y) * f.high, 0)
			if x > 0 then
				trail(d, f, y, item.color)
			end
			if x > 0 or f.time == FLY then
				Look.draw(d, f.item, CFrame.new(at) * CFrame.Angles(now * 9, now * 7 + f.seed, 0), now, f.size * (1 - 0.55 * y))
			end
		end
	end
end

local function burn(d: Draw.Draw)
	for i = #ashes, 1, -1 do
		local a = ashes[i]
		local x = (now - a.start) / 1.5
		if x >= 1 then
			table.remove(ashes, i)
		else
			local at = a.at + a.away * Ease.outCubic(math.min(1, x * 1.4)) - Vector3.new(0, x * x * 5, 0)
			if x < 0.6 then
				Look.draw(d, a.item, CFrame.new(at) * CFrame.Angles(now * 4 + a.seed, now * 3, 0), now, SIZE * (1 - x), 1 - x / 0.6)
			end
			d:sparks(at, (x - 0.3) * 1.5, { n = 6, seed = a.seed, color = Color3.fromHex("FF9A4A"), color2 = Color3.fromHex("6A6070"), speed = 3, up = Vector3.new(0, 1, 0), spread = 0.6, gravity = -5, life = 0.9, size = 0.2 })
		end
	end
end

local function lying(d: Draw.Draw, eye: Vector3)
	local crowded = Drops.count() > MANY
	local near = if crowded then CROWD else NEAR
	if d.low then
		near /= 2
	end
	for id, piece in pieces do
		local t = now - piece.born
		local left = Grind.Drop.lie + 1 - t
		if left <= 0 then
			pieces[id] = nil
			continue
		end
		local alpha = math.clamp(left / FADE, 0, 1)
		local at, size = bodyOf(piece)
		local full = (at - eye).Magnitude < near + 20 -- the camera hangs about 20 studs behind the player
		if t > JUMP then
			Look.glow(d, piece.item, piece.at, now + piece.seed, alpha * math.min(1, (t - JUMP) * 5), d.low or not full or (crowded and id <= newest - SHINE))
		end
		if size > 0 then
			local turn = CFrame.new(at) * CFrame.Angles(0, if t < JUMP then t * 14 else now * 1.3 + piece.seed, 0)
			if full then
				Look.draw(d, piece.item, turn, now + piece.seed, size, alpha)
			else
				Look.simple(d, piece.item, turn, size, alpha)
			end
		end
		if t > JUMP and t < JUMP + 0.6 then
			-- it lands with a burst, a good piece with a bang
			local rank: number = Content.rank[Content.lootItem[piece.item].rank].order
			local x, bang = (t - JUMP) / 0.6, math.max(0, rank - 3)
			local color = Content.lootItem[piece.item].light
			d:ring(piece.at + Vector3.new(0, 0.15, 0), 1 + Ease.outCubic(x) * (1.6 + bang * 0.9), (0.26 + bang * 0.06) * (1 - x), color, 1 - x)
			d:sparks(piece.at + Vector3.new(0, 0.6, 0), t - JUMP, { n = 4 + bang * 4, seed = piece.seed, color = color, speed = 7 + rank, life = 0.55, size = 0.24 })
		end
	end
end

local function frame(dt: number, camera: CFrame)
	now += dt
	if pouring then
		pour()
	end
	if next(pieces) == nil and #flights == 0 and #ashes == 0 then
		layer:clear()
		return
	end
	layer:open()
	local d = layer:draw()
	lying(d, camera.Position)
	fly(d)
	burn(d)
	layer:close()
end

-- ───────────────────────── start ─────────────────────────

-- Pieces lying on the ground.
function Drops.count(): number
	local n = 0
	for _ in pieces do
		n += 1
	end
	return n
end

-- Where the nearest piece lies that fits into the bag, for auto-farm and for showing the way. nil = nothing to fetch
function Drops.near(at: Vector3): Vector3?
	local view = State.view
	local best: Vector3?, nearest = nil, math.huge
	for _, piece in pieces do
		local far = Vector3.new(piece.at.X - at.X, 0, piece.at.Z - at.Z).Magnitude
		if far < nearest and now >= piece.born + HOP and Rules.fits(view.bag, view.bagRoom, piece.item) then
			best, nearest = piece.at, far
		end
	end
	return best
end

function Drops.start()
	layer = Painter.layer()
	Run.on("drop", drop)
	Run.on("take", take)
	Run.on("lootGone", function(e: any)
		for _, id in e.ids do
			local piece = pieces[id]
			if piece then
				piece.born = math.min(piece.born, now - Grind.Drop.lie - 1 + FADE)
			end
		end
	end)
	Run.on("over", function()
		table.clear(pieces)
		newest = 0 -- the server counts from one again
	end)
	Run.on("bagLost", lost)
	Run.on("forged", forged)
	Run.on("bagHome", function(e: any)
		pouring = { list = spread(e.list), till = now + WAIT }
	end)
	Painter.each(4, frame)
	Follow.start()
end

return Drops
