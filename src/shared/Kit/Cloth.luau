--!strict
-- Cloth that hangs and flows: capes, cloaks, banners. Ropes fall from its upper edge and feel their own weight, the wind,
-- the run and the body in front of them. The cloth lies in folds between the ropes: the closer they come, the deeper the folds.
-- Every piece of the cloth is a bone, so hems, marks and lamps hang on it like on any other bone. Made with s:cloth(...).

export type Def = {
	bone: number, -- hangs from this one
	top: { Vector3 }, -- left, middle and right end of the upper edge, measured from that bone
	ropes: number, -- 3, or 1 for people far away
	rows: number,
	cols: number,
	step: number, -- length of one row
	span: { number }, -- how far the outer ropes hang apart, for every line between rows
	cloth: { number }, -- how much cloth there is, for the same lines. More than the span: folds
	core: { number }, -- of it the flat strip in the middle, which has no folds
	u: { { number } }, -- where the seams are, 0 left to 1 right, for the same lines
	sign: { number }, -- which way each seam folds
	cells: { number }, -- the bones, row by row
	back: number, -- the body begins here: the cloth stays behind it
	legs: { number }, -- bones it may not pass through, and how thick they are
	thick: number,
	weight: number, -- 30 heavy cloth, 14 silk
	drag: number, -- how strongly air pulls
}
export type State = {
	at: { { Vector3 } }, -- rope by rope, from the first point below the edge to the hem
	was: { { Vector3 } },
	hang: { Vector3 }, -- where the edge was
	base: CFrame,
	h: number,
	clock: number,
	gust: Vector3, -- a push that fades: a spell going off, a landing
}

local Cloth = {}
local DOWN = Vector3.new(0, -1, 0)

-- The breeze everybody stands in. One wind for the whole place, with gusts that travel through it.
function Cloth.wind(at: Vector3, t: number): Vector3
	local far = at.X * 0.035 + at.Z * 0.028
	local gust = 0.6 + 0.35 * math.sin(t * 0.62 - far) + 0.25 * math.sin(t * 1.7 - far * 2.3)
	local turn = 0.7 + 0.35 * math.sin(t * 0.23)
	return Vector3.new(math.cos(turn), 0.05, math.sin(turn)) * (5 * math.max(0.1, gust))
end

function Cloth.new(def: Def): State
	local at, was, hang = {}, {}, {}
	for k = 1, def.ropes do
		at[k], was[k], hang[k] = {}, {}, Vector3.zero
		for j = 1, def.rows do
			at[k][j], was[k][j] = Vector3.zero, Vector3.zero
		end
	end
	return { at = at, was = was, hang = hang, base = CFrame.new(), h = 0, clock = 0, gust = Vector3.zero }
end

local function edge(def: Def, k: number): Vector3
	return def.top[if def.ropes == 1 then 2 else k]
end

-- hangs straight down, a little away from the body
local function settle(def: Def, state: State, base: CFrame)
	for k = 1, def.ropes do
		local from = base * edge(def, k)
		local side = if def.ropes == 1 then 0 else k - 2
		local last = from
		state.hang[k] = from
		for j = 1, def.rows do
			local out = side * (def.span[j + 1] - def.span[j]) / 2
			local way = Vector3.new(out, -def.step, 0.1 * def.step)
			last += base:VectorToWorldSpace(way.Unit * def.step)
			state.at[k][j], state.was[k][j] = last, last
		end
	end
	state.h = 0
end

-- how far a point has to go back to be out of the legs
local function legs(p: Vector3, world: { CFrame }, def: Def, away: Vector3): number
	local most: number = 0
	for i = 1, #def.legs, 3 do
		local leg = world[def.legs[i]]
		local thick, half = def.legs[i + 1], def.legs[i + 2]
		local v = leg:PointToObjectSpace(p)
		if v.Y > -half - 0.25 and v.Y < half + 0.3 and math.abs(v.X) < thick * 1.25 then
			local need = thick - (p - leg.Position):Dot(away)
			if need > most and need < thick * 2.4 then
				most = need
			end
		end
	end
	return most
end

local ORDER = { 2, 1, 3 } -- the rope in the middle leads, the other two keep their distance to it
local HOLD, CALM, TAME = 70, 5, 0.9

-- One moment for the ropes. base: the bone it hangs from, shift: how far the body still has to go in this frame,
-- air: how the air moves here
local function swing(def: Def, state: State, base: CFrame, shift: Vector3, world: { CFrame }, h: number, air: Vector3)
	local away = base.ZVector -- behind the body
	away = Vector3.new(away.X, away.Y * 0.4, away.Z).Unit
	local right = base.XVector
	local middle = base.Position
	local seg, last = def.step, state.h
	local lead, led = state.at[2], state.was[2]
	for n = 1, def.ropes do
		local k = if def.ropes == 1 then 1 else ORDER[n]
		local at, was = state.at[k], state.was[k]
		local parent = base * edge(def, k)
		state.hang[k] = parent
		local side = if def.ropes == 1 then 0 else k - 2
		local still = if side == 0 then def.back else def.back - 0.3 -- the corners may reach round the body
		for j = 1, def.rows do
			local p = at[j]
			local v = if last > 0 then (p - was[j]) / last else Vector3.zero
			if v.Magnitude > 60 then
				v = v.Unit * 60
			end
			-- it flutters more the faster the air goes past, and most at the hem
			local rush = air - v
			local speed = rush.Magnitude
			local wave = math.sin(state.clock * (3.4 + speed * 0.3) - j * 1.15 + side * 1.3)
			rush += away * (wave * (0.5 + speed * 0.1) * (j / def.rows))
			local force = rush * def.drag + DOWN * def.weight
			if side ~= 0 then
				force += (lead[j] + right * (side * def.span[j + 1] / 2) - p) * HOLD
				if last > 0 then
					force += ((lead[j] - led[j]) / last - v) * CALM
				end
			end
			local new = p + v * h + force * (h * h)
			-- behind the body and clear of the legs. Being pushed gives no speed
			local free = still - (new - middle):Dot(away)
			if #def.legs > 0 and j * 2 > def.rows then
				free = math.max(free, legs(new + shift, world, def, away))
			end
			local pushed = if free > 0 then away * math.min(free, 0.6) else Vector3.zero
			new += pushed
			-- and at the right length. What pulls on a point also slows the one above it, or the hem would crack like a whip
			local way = new - parent
			local held = parent + (if way.Magnitude > 1e-3 then way.Unit else DOWN) * seg
			if j > 1 then
				was[j - 1] += (held - new) * TAME
			end
			was[j] = p + pushed
			at[j] = held
			parent = held
		end
	end
	state.h = h
end

local spare: { { Vector3 } } = {} -- corner points, line by line, used again for the next cloth

-- Lays the cloth over the ropes: writes the place of every piece into world.
local function lay(def: Def, state: State, base: CFrame, world: { CFrame })
	local cols = def.cols
	local above: { Vector3 }? = nil
	local right = base.XVector
	for line = 0, def.rows do
		local row: { Vector3 } = spare[line + 1]
		if not row then
			row = {}
			spare[line + 1] = row
		end
		local L: Vector3, M: Vector3, R: Vector3
		local down: Vector3
		if def.ropes == 1 then
			local list = state.at[1]
			M = if line == 0 then state.hang[1] else list[line]
			local before = if line <= 1 then state.hang[1] else list[line - 1]
			local after = list[math.min(def.rows, line + 1)]
			down = (after - before).Unit
			local across = (right - down * right:Dot(down)).Unit
			L, R = M - across * (def.span[line + 1] / 2), M + across * (def.span[line + 1] / 2)
		else
			local a, b, c = state.at[1], state.at[2], state.at[3]
			if line == 0 then
				L, M, R = state.hang[1], state.hang[2], state.hang[3]
				down = b[1] - M
			else
				L, M, R = a[line], b[line], c[line]
				down = b[math.min(def.rows, line + 1)] - (if line == 1 then state.hang[2] else b[line - 1])
			end
			down = down.Unit
		end
		local left, rest = M - L, R - M
		local width = left.Magnitude + rest.Magnitude
		-- folds take up the cloth that the ropes do not need
		local cloth, core = def.cloth[line + 1], def.core[line + 1]
		local flat = math.clamp((width - core) / math.max(0.01, cloth - core), 0.2, 1)
		local deep = (cloth - core) / math.max(1, cols - 1) * math.sqrt(1 - flat * flat) * 0.5
		local out1, out2 = down:Cross(left), down:Cross(rest)
		out1 = if out1.Magnitude > 1e-4 then -out1.Unit else base.ZVector
		out2 = if out2.Magnitude > 1e-4 then -out2.Unit else base.ZVector
		local u = def.u[line + 1]
		for i = 1, cols + 1 do
			local x = u[i]
			local p = L * (2 * (x - 0.5) * (x - 1)) + M * (4 * x * (1 - x)) + R * (2 * x * (x - 0.5))
			row[i] = p + (out1 * (1 - x) + out2 * x) * (def.sign[i] * deep)
		end
		if above then
			for i = 1, cols do
				local a, b, c, d = above[i], above[i + 1], row[i], row[i + 1]
				local up = (a + b) - (c + d)
				local x = (b + d) - (a + c)
				up = if up.Magnitude > 1e-4 then up.Unit else -DOWN
				local z = x:Cross(up)
				z = if z.Magnitude > 1e-5 then z.Unit else base.ZVector
				world[def.cells[(line - 1) * cols + i]] = CFrame.fromMatrix((a + b + c + d) / 4, up:Cross(z), up, z)
			end
		end
		above = row
	end
end

-- Moves time on. world holds the bones of the body, already in place, and gets the pieces of the cloth.
function Cloth.step(def: Def, state: State, world: { CFrame }, dt: number, wind: Vector3?)
	local base = world[def.bone]
	local first = state.clock == 0
	state.clock += dt
	if first or (base * edge(def, 1) - state.hang[1]).Magnitude > 14 then -- new, or moved in one jump
		settle(def, state, base)
		for _ = 1, 24 do -- hangs as if it had been here for a while
			state.clock += 1 / 40
			swing(def, state, base, Vector3.zero, world, 1 / 40, wind or Cloth.wind(base.Position, state.clock))
		end
		state.base = base
	end
	if dt > 0 then
		local many = math.clamp(math.ceil(dt * 45), 1, 3)
		local h = math.min(dt, 0.09) / many
		state.gust *= math.exp(-3.2 * dt)
		local from, air = state.base, (wind or Cloth.wind(base.Position, state.clock)) + state.gust
		for i = 1, many do
			local here = if i == many then base else from:Lerp(base, i / many)
			swing(def, state, here, base.Position - here.Position, world, h, air)
		end
		state.base = base
	end
	lay(def, state, base, world)
end

return Cloth
