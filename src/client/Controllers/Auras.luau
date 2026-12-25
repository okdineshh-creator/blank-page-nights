--!strict
-- Who burns with the aura of Power Level Grinding. The server says how far each player has come, 0 to 4, in the attribute
-- Aura; here it builds up in time with the bass, moves with its player, and fades when they stop. Fx/Yard/Aura draws it.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Pad = require(Shared.Looks.Pad)
local Types = require(Shared.Types)
local Bass = require(script.Parent.Parent.Fx.Common.Bass)
local Look = require(script.Parent.Parent.Fx.Yard.Aura)
local Painter = require(script.Parent.Painter)
local Pose = require(script.Parent.Pose)
local Screen = require(script.Parent.Screen)
local Stands = require(script.Parent.Stands)

type Aura = Look.Look & { who: Player, far: number, last: number, lift: number } -- lift = the plate under the feet

local Auras = {}

local FAR = 150 -- studs. Nobody's is drawn beyond
local MOST = { full = 10, low = 3 } -- drawn at once, the nearest first
local FINE = { full = 3, low = 1 } -- of them with all their parts
local COMES, GOES = 0.7, 1.4 -- seconds
local TORN = 2.5 -- studs a player may walk before the ground closes behind them
local FEET = 2.9 -- studs from the middle of a body down to the ground
local SHAKE = { 0.12, 0.2, 0.3, 0.45 } -- when your own begins a new step

local me = Players.LocalPlayer
local auras: { [Player]: Aura } = {}
local order: { Aura } = {}
local layer: any, d: any = nil, nil
local busy = false -- something is still on screen

local function stepsOf(player: Player): number
	local steps = player:GetAttribute("Aura")
	return if type(steps) == "number" then steps else 0
end

local function fresh(who: Player, at: Vector3, color: Types.Element): Aura
	return {
		who = who, far = 0, last = 0, lift = 0, step = 0, show = 0, since = 0, t = 0, hit = 0, feet = at, torn = at, open = 0, waves = {}, color = color, seed = who.UserId % 97 + 1, fine = false,
	}
end

local function move(a: Aura, at: Vector3, want: number, dt: number)
	a.t += dt
	a.since += dt
	a.feet = at
	local hit, step = 0, a.step
	if want > 0 then
		hit, step = Bass.at(a.who, at, want, a.who == me)
		if step ~= a.step then
			a.step, a.since = step, 0
			if a.who == me and step > 0 then
				Screen.shake(SHAKE[step])
			end
		end
	end
	if hit > a.last + 0.15 then
		table.insert(a.waves, { t = 0, hard = hit, at = at })
	end
	a.hit, a.last = hit, hit
	for i = #a.waves, 1, -1 do
		a.waves[i].t += dt
		if a.waves[i].t > 1 then
			table.remove(a.waves, i)
		end
	end
	a.show = if want > 0 and a.step > 0 then math.min(1, a.show + dt / COMES) else math.max(0, a.show - dt / GOES)
	-- the ground is torn open where they stand. When they walk on it closes, and opens again under the new place
	if (a.torn - at).Magnitude > TORN then
		a.open -= dt * 4
		if a.open <= 0 then
			a.torn, a.open = at, 0
		end
	else
		a.open = math.min(1, a.open + dt * 2.2)
	end
end

-- Four times a second: who has one, or had one a moment ago.
local function look(eye: Vector3)
	for _, player in Players:GetPlayers() do
		local at = if stepsOf(player) > 0 and not auras[player] then Pose.where(player) else nil
		if at and (at - eye).Magnitude < FAR then
			auras[player] = fresh(player, at - Vector3.new(0, FEET, 0), Pose.color(player, "book"))
		end
	end
	for player, a in auras do
		local at = Pose.where(player)
		a.lift = if at and Stands.under(at) then Pad.plate.high else 0
	end
end

local wait = 0
local function step(dt: number, eye: CFrame)
	wait -= dt
	if wait <= 0 then
		wait = 0.25
		look(eye.Position)
	end
	table.clear(order)
	for player, a in auras do
		local at, steps = Pose.where(player), stepsOf(player)
		local far = if at then (at - eye.Position).Magnitude else math.huge
		if at and far < FAR and (steps > 0 or a.show > 0) then
			a.far = if player == me then -1 else far
			move(a, at - Vector3.new(0, FEET - a.lift, 0), steps, dt)
			table.insert(order, a)
		else
			auras[player] = nil
		end
	end
	if #order == 0 and not busy then
		return
	end
	busy = #order > 0
	table.sort(order, function(a: Aura, b: Aura)
		return a.far < b.far
	end)
	local most, fine = if Painter.low then MOST.low else MOST.full, if Painter.low then FINE.low else FINE.full
	layer:open()
	for i = 1, math.min(#order, most) do
		order[i].fine = i <= fine
		Look.draw(d, order[i])
	end
	layer:close()
end

function Auras.start()
	local own = Painter.layer()
	layer, d = own, own:draw()
	Painter.each(1, step)
	Players.PlayerRemoving:Connect(function(player)
		auras[player] = nil
	end)
end

return Auras
