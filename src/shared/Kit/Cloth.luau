--!strict
--!native
--!optimize 2
-- Cloth that hangs and flows: capes, mantles, cloaks, ribbons. Inside it is a net of points that feel their own weight, the air
-- they are pulled through, and the back and the limbs of the body in front of them. Over the net lies one smooth surface in soft
-- folds, covered by many thin pieces whose edges meet. Every piece is a bone, and so is every stretch of the hem and of both
-- sides, so seams, marks and lamps are sewn onto it like onto any other bone. Made with s:cloth(...), see Sheet.
--
-- The net moves in steps of 1/120 second, however fast the screen is, and a picture shows it between its last two steps. It lives
-- in the space of the body: every movement takes the whole cloth along, and what the cloth feels of it is a smooth pull the other
-- way. So it looks the same on a slow phone and on a fast screen, and never trembles against the body.

export type Def = {
	bone: number, -- hangs from this one
	hang: { Vector3 }, -- where every rope of the net begins, measured from that bone
	ropes: number, -- 5 yourself, 3 nearby, 1 far away
	knots: number, -- points down each rope
	step: number, -- from one to the next
	apart: { number }, -- how far two ropes hang apart, for every knot. Entry 1 is the edge
	back: number, -- the body begins here: the cloth stays behind it
	body: { number }, -- limbs it may not pass through: bone, how thick, half the length, and again
	boards: { number }, -- flat things that hang down in front of it: bone, half the width, how long, how thick, and again
	over: number, -- lies on this other cloth of the same sheet. 0: on none
	gap: number, -- this far from it
	on: { number }, -- line by line, seam by seam: four points of the other one's surface that lie below, and how much each of them counts
	keep: { number }, -- the same: how far away it stays from there, so that no fold of one shows through the other. 0: nothing is below
	worn: boolean, -- another cloth lies on this one
	weight: number, -- 20 silk, 55 heavy wool
	drag: number, -- how strongly air pulls
	calm: number, -- how soon its own waves die down
	firm: number, -- how much it dislikes sharp bends
	pace: number, -- steps a second
	-- the surface
	rows: number,
	cols: number,
	down: { number }, -- rope by rope, line by line: four points of the rope and how much each of them counts
	side: { number }, -- seam by seam: how much every rope counts
	seam: { number }, -- where the seams are, from the middle: -0.5 to 0.5
	wide: { number }, -- line by line: how wide it hangs at rest
	piece: { number }, -- line by line: how wide one piece is
	lift: { number }, -- line by line: how far it lies outside of the net, so that the folds do not touch the body
	deep: { number }, -- line by line, piece by piece: how deep this flank of a fold goes, down to the body < 0 or up again > 0
	give: { number }, -- the same: how much of a change in width it takes up
	round: { number }, -- line by line, seam by seam: a cloth with one rope has no folds, but is a little round
	cells: { number }, -- the bones, row by row
	hem: { number },
	left: { number },
	right: { number },
}
export type State = {
	at: { Vector3 }, -- rope by rope, from the first point below the edge to the hem
	was: { Vector3 }, -- the same one step before
	go: { Vector3 }, -- how fast each point moves, seen from the body
	hang: { Vector3 }, -- where the edge is
	base: CFrame,
	pace: Vector3, -- how fast the body moves, without its small jerks
	push: Vector3, -- what the net has not felt of that yet
	spare: number, -- time that was too short for a step
	ready: boolean,
	clock: number,
	phase: number, -- of the waves. It adds up, so that a change of speed never makes them jump
	rush: number, -- how fast the air has been going past
	gust: Vector3, -- a push that fades: a spell going off, a landing
	skin: { Vector3 }?, -- the smooth surface of the last picture and where its outside is, for the cloth that lies on it
	face: { Vector3 }?,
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
	local many = def.ropes * def.knots
	return {
		at = table.create(many, Vector3.zero), was = table.create(many, Vector3.zero), go = table.create(many, Vector3.zero),
		hang = table.create(def.ropes, Vector3.zero), base = CFrame.new(), pace = Vector3.zero, push = Vector3.zero, spare = 0, ready = false, clock = 0, phase = 0, rush = 0, gust = Vector3.zero,
		skin = if def.worn then {} else nil, face = if def.worn then {} else nil,
	}
end

-- hangs straight down, a little away from the body
local function settle(def: Def, state: State, base: CFrame)
	local right = base.XVector
	right = Vector3.new(right.X, 0, right.Z)
	right = if right.Magnitude > 0.05 then right.Unit else Vector3.xAxis
	local away = right:Cross(Vector3.yAxis)
	local middle = (def.ropes + 1) / 2
	local i = 0
	for k = 1, def.ropes do
		local p = base * def.hang[k]
		state.hang[k] = p
		for j = 1, def.knots do
			local out = (k - middle) * (def.apart[j + 1] - def.apart[j])
			local way = right * out + away * (0.05 * def.step)
			p += way + DOWN * math.sqrt(math.max(0.04 * def.step * def.step, def.step * def.step - way:Dot(way)))
			i += 1
			state.at[i], state.was[i], state.go[i] = p, p, Vector3.zero
		end
	end
	state.rush, state.spare, state.pace, state.push = 0, 0, Vector3.zero, Vector3.zero
end

-- how far p has to go along `away` to be out of a limb, a rod with round ends
local function clear(p: Vector3, limb: CFrame, thick: number, half: number, away: Vector3): number
	local axis = limb.YVector
	local from = p - limb.Position
	local along = math.clamp(from:Dot(axis), -half, half)
	local r = from - axis * along
	local near = r:Dot(r)
	if near >= thick * thick then
		return 0
	end
	local ahead = r:Dot(away)
	return math.sqrt(math.max(0, ahead * ahead + thick * thick - near)) - ahead
end

-- One step of the net. base: the bone it hangs from, air: how the air goes past the body, pull: what the body's own
-- speeding up and slowing down does to it
local function swing(def: Def, state: State, base: CFrame, world: { CFrame }, h: number, air: Vector3, pull: Vector3, floor: number, under: State?, below: Def?)
	local old, at = state.at, state.was
	local go, hang = state.go, state.hang
	local ropes, knots, step = def.ropes, def.knots, def.step
	local away = base.ZVector -- behind the body
	away = Vector3.new(away.X, away.Y * 0.4, away.Z).Unit
	local across = base.XVector
	local middle = base.Position
	local phase = state.phase
	local drag, calm, heavy = def.drag, def.calm, DOWN * def.weight + pull

	-- every point falls, and the air takes it along
	local i = 0
	for k = 1, ropes do
		local above = base * def.hang[k]
		hang[k] = above
		local before = Vector3.zero
		for j = 1, knots do
			i += 1
			local p, v = old[i], go[i]
			local next, after = p, v
			if j < knots then
				next, after = old[i + 1], go[i + 1]
			end
			local side = across
			if ropes > 1 then
				side = (if k < ropes then old[i + knots] else p) - (if k > 1 then old[i - knots] else p)
			end
			local out = side:Cross(above - next)
			local size = out.Magnitude
			out = if size > 1e-4 then out / size else away
			-- waves run down the cloth. They grow with the air that goes past, and toward the hem
			local share = j / knots
			local wave = math.sin(phase - share * 6.6 + k * 1.1) + 0.5 * math.sin(phase * 1.63 - share * 9.4 - k * 1.9)
			local rush = air - v
			rush += out * (wave * share * (0.5 + state.rush * 0.1))
			-- most of the push is on its face, little along it
			local force = rush * (drag * 0.55) + out * (rush:Dot(out) * drag * 0.6) + heavy + ((before + after) * 0.5 - v) * calm
			before = v
			local new = v + force * h
			local fast = new.Magnitude
			if fast > 70 then
				new *= 70 / fast
			end
			at[i] = p + new * h -- where it would be, put into place below
			above = p
		end
	end
	state.at, state.was = at, old

	-- the net holds together
	local firm = 1 - math.exp(-def.firm * h)
	local soft = 1 - math.exp(-26 * h)
	local short = step * 0.9
	for _ = 1, 2 do
		-- down each rope: never longer, hardly shorter
		i = 0
		for k = 1, ropes do
			local above = hang[k]
			for j = 1, knots do
				i += 1
				local p = at[i]
				local way = p - above
				local len = way.Magnitude
				local want = if len > step then step elseif len < short then short else len
				if want ~= len then
					local fix = if len > 1e-3 then way * ((len - want) / len) else DOWN * -want
					if j == 1 then
						p -= fix
					else
						at[i - 1] = above + fix * 0.5
						p -= fix * 0.5
					end
					at[i] = p
				end
				above = p
			end
		end
		-- no sharp bends: a point keeps to the middle between its neighbours
		i = 0
		for k = 1, ropes do
			local above = hang[k]
			for j = 1, knots - 1 do
				i += 1
				local p, next = at[i], at[i + 1]
				local off = (p - (above + next) * 0.5) * (firm * 0.5)
				p -= off
				at[i] = p
				at[i + 1] = next + off * 0.5
				if j > 1 then
					at[i - 1] = above + off * 0.5
				end
				above = p
			end
			i += 1
		end
		-- from rope to rope: at most as far as the cloth reaches, closer only against a soft spring
		for k = 1, ropes - 1 do
			local first = (k - 1) * knots
			for j = 1, knots do
				local a, b = at[first + j], at[first + j + knots]
				local way = b - a
				local len = way.Magnitude
				local rest = def.apart[j + 1]
				local most = rest * 1.05
				if len > 1e-3 then
					local fix = way * (((if len > most then len - most else 0) + (math.min(len, most) - rest) * soft) * 0.5 / len)
					at[first + j] = a + fix
					at[first + j + knots] = b - fix
				end
			end
		end
	end

	-- the body is in the way. Being pushed out of it gives no speed
	local limbs, boards = def.body, def.boards
	local most = 45 * h
	i = 0
	for k = 1, ropes do
		local still = def.back - (if ropes > 1 and (k == 1 or k == ropes) then 0.2 else 0) -- the corners may reach round the body
		local above = hang[k]
		for j = 1, knots do
			i += 1
			local p = at[i]
			local v = (p - old[i]) / h
			local need = still - (p - middle):Dot(away)
			if #limbs > 0 and j * 3 > knots then
				for n = 1, #limbs, 3 do
					need = math.max(need, clear(p, world[limbs[n]], limbs[n + 1], limbs[n + 2], away))
				end
			end
			if under and below then -- lies on another cloth: as far down the same place of that one
				local x = math.min(j * step / below.step, below.knots)
				local whole = math.min(math.floor(x), below.knots - 1)
				local rope = if below.ropes == 1 then 1 elseif ropes == 1 then (below.ropes + 1) // 2 else math.floor((k - 1) / (ropes - 1) * (below.ropes - 1) + 1.5)
				local o = (rope - 1) * below.knots
				local a = if whole == 0 then under.hang[rope] else under.at[o + whole]
				need = math.max(need, def.gap - (p - a:Lerp(under.at[o + whole + 1], x - whole)):Dot(away))
			end
			if need > 0 then
				p += away * math.min(need, most)
				local into = v:Dot(away)
				if into < 0 then
					v -= away * into
				end
			end
			if #boards > 0 and j * 3 > knots then
				for n = 1, #boards, 4 do
					local board, long = world[boards[n]], boards[n + 2]
					local q = p - board.Position
					local y = q:Dot(board.YVector)
					if y < 0.1 and y > -long - 0.4 then -- its edges are round, so nothing falls off them
						local out = board.ZVector
						local deep = boards[n + 3] - math.max(0, math.abs(q:Dot(board.XVector)) - boards[n + 1], -y - long) - q:Dot(out)
						if deep > 0 and deep < 1.4 then
							p += out * math.min(deep, most)
							local into = v:Dot(out)
							if into < 0 then
								v -= out * into
							end
						end
					end
				end
			end
			-- at the right length again, whatever pushed it
			local way = p - above
			local len = way.Magnitude
			if len > step * 1.01 then
				p = above + way * (step * 1.01 / len)
			end
			if p.Y < floor then
				p = Vector3.new(p.X, floor, p.Z)
				v = Vector3.new(v.X * 0.9, math.max(0, v.Y), v.Z * 0.9)
			end
			at[i], go[i] = p, v
			above = p
		end
	end
end

local D: { Vector3 } = {} -- the net as this picture shows it
local Q: { Vector3 } = {} -- the ropes, line by line
local P: { Vector3 } = {} -- the corners of the pieces, line by line
local SKIN: { Vector3 } = {} -- the same without folds
local FACE: { Vector3 } = {} -- and where outside is

-- The smooth surface over the net: fills P. right: where the right hand of the body is, under: the cloth it lies on
local function surface(def: Def, state: State, at: { Vector3 }, right: Vector3, under: State?)
	local ropes, knots, cols = def.ropes, def.knots, def.cols
	local hang, S, N = state.hang, state.skin or SKIN, state.face or FACE
	local lines, seams = def.rows + 1, cols + 1
	local down = def.down
	local n, o, first = 0, 0, 0
	for k = 1, ropes do
		local top = hang[k]
		for _ = 1, lines do
			local a, b, c, d = down[o + 1], down[o + 2], down[o + 3], down[o + 4]
			n += 1
			Q[n] = (if a == 0 then top else at[first + a]) * down[o + 5] + (if b == 0 then top else at[first + b]) * down[o + 6]
				+ (if c == 0 then top else at[first + c]) * down[o + 7] + (if d == 0 then top else at[first + d]) * down[o + 8]
			o += 8
		end
		first += knots
	end
	if ropes == 1 then
		n = 0
		for r = 1, lines do
			local p = Q[r]
			local way = Q[math.min(r + 1, lines)] - Q[math.max(r - 1, 1)]
			local flat = (right - way * (right:Dot(way) / math.max(1e-4, way:Dot(way)))).Unit
			local out = way:Cross(flat).Unit
			for i = 1, seams do
				n += 1
				P[n] = p + flat * (def.seam[i] * def.wide[r]) + out * def.round[n]
			end
		end
		return
	end
	local side = def.side
	n = 0
	for r = 1, lines do
		o = 0
		for _ = 1, seams do
			local p = Vector3.zero
			local q = r
			for k = 1, ropes do
				p += Q[q] * side[o + k]
				q += lines
			end
			o += ropes
			n += 1
			S[n] = p
		end
	end
	local skin, face = under and under.skin, under and under.face
	if skin and face and #def.on > 0 then -- never into the cloth below, wherever that one bulges
		local on, keep = def.on, def.keep
		o = 0
		for i = 1, lines * seams do
			if keep[i] > 0 then
				local a, b, c, d = on[o + 1], on[o + 2], on[o + 3], on[o + 4]
				local e, f, g, h = on[o + 5], on[o + 6], on[o + 7], on[o + 8]
				local out = (face[a] * e + face[b] * f + face[c] * g + face[d] * h).Unit
				local need = keep[i] - (S[i] - (skin[a] * e + skin[b] * f + skin[c] * g + skin[d] * h)):Dot(out)
				if need > 0 then
					S[i] += out * need
				end
			end
			o += 8
		end
	end
	n = 0
	for r = 1, lines do
		local up, low = if r > 1 then -seams else 0, if r < lines then seams else 0
		for i = 1, seams do
			n += 1
			N[n] = (S[if i < seams then n + 1 else n] - S[if i > 1 then n - 1 else n]):Cross(S[n + up] - S[n + low]).Unit
		end
	end
	-- Now the folds. Every piece keeps its width. Where the ropes hang closer together the flanks stand up steeper, where they
	-- are pulled apart they lie down, so the folds breathe and nothing ever tears open.
	local middle = (cols + 1) // 2
	for r = 1, lines do
		local width: number = 0
		local q = r
		for _ = 2, ropes do
			width += (Q[q + lines] - Q[q]).Magnitude
			q += lines
		end
		local more = width - def.wide[r]
		local piece, lift = def.piece[r], def.lift[r]
		local line, flanks = (r - 1) * seams, (r - 1) * cols
		local heart, face = (S[line + middle] + S[line + middle + 1]) * 0.5, (N[line + middle] + N[line + middle + 1]).Unit
		for way = -1, 1, 2 do
			local x, out = piece * 0.5, lift
			local i = if way > 0 then middle + 1 else middle
			-- walks along the smooth line, from the middle to the side: between `from` and point m of it, `gone` studs away
			local m, last = i, if way > 0 then seams else 1
			local from, first, gone = heart, face, 0
			local stretch = (S[line + m] - from).Magnitude
			local before = heart
			for c = middle + way, if way > 0 then cols + 1 else 0, way do
				n = line + i
				while x > gone + stretch and m ~= last do
					from, first = S[line + m], N[line + m]
					gone += stretch
					m += way
					stretch = (S[line + m] - from).Magnitude
				end
				local share = (x - gone) / math.max(stretch, 1e-3)
				local p = from + (S[line + m] - from) * share + first:Lerp(N[line + m], math.min(share, 1)) * out
				if i ~= middle and i ~= middle + 1 then
					local far = p - before
					p = before + far * (piece / math.max(far.Magnitude, 1e-3))
				end
				P[n] = p
				before = p
				if c < 1 or c > cols then
					break
				end
				local deep = def.deep[flanks + c]
				if deep == 0 then
					x += piece
				else
					local covers = math.clamp(math.sqrt(piece * piece - deep * deep) + more * def.give[flanks + c], piece * 0.15, piece)
					local tall = math.sqrt(piece * piece - covers * covers)
					x += covers
					out += if deep > 0 then tall else -tall
				end
				i += way
			end
		end
	end
end

-- Writes the place of every piece into world.
local function lay(def: Def, world: { CFrame })
	local rows, cols, cells = def.rows, def.cols, def.cells
	local seams = cols + 1
	local n = 0
	local last = Vector3.zAxis
	for r = 1, rows do
		local o = (r - 1) * seams
		local a, c = P[o + 1], P[o + seams + 1]
		for i = 1, cols do
			local b, d = P[o + i + 1], P[o + seams + i + 1]
			local up = (a + b) - (c + d)
			local z = ((b + d) - (a + c)):Cross(up)
			local size = z.Magnitude
			z = if size > 1e-6 then z / size else last
			up = up.Unit
			n += 1
			world[cells[n]] = CFrame.fromMatrix((a + b + c + d) * 0.25, up:Cross(z), up, z)
			if i == 1 and def.left[r] then
				local y = (a - c).Unit
				local x = y:Cross(z)
				world[def.left[r]] = CFrame.fromMatrix((a + c) * 0.5, x, y, x:Cross(y))
			end
			if i == cols and def.right[r] then
				local y = (b - d).Unit
				local x = y:Cross(z)
				world[def.right[r]] = CFrame.fromMatrix((b + d) * 0.5, x, y, x:Cross(y))
			end
			if r == rows and def.hem[i] then
				local x = (d - c).Unit
				local y = z:Cross(x)
				world[def.hem[i]] = CFrame.fromMatrix((c + d) * 0.5, x, y, x:Cross(y))
			end
			last = z
			a, c = b, d
		end
	end
end

local FAST = 120 -- studs a second. What goes faster is no movement: a blink, a trip across the map
local QUICK = 14 -- and radians a second
local JOLT, INTO = 130, 45 -- the hardest pull it feels, and toward the back, where it would only crumple

-- Moves time on. world holds the bones of the body, already in place, and gets the pieces of the cloth.
-- under, below: the cloth that this one lies on, already moved.
function Cloth.step(def: Def, state: State, world: { CFrame }, dt: number, wind: Vector3?, under: State?, below: Def?)
	local base = world[def.bone]
	local floor = world[1].Position.Y + 0.06
	local at, go = state.at, state.go
	local wild = wind or Cloth.wind(base.Position, state.clock)
	if not state.ready then
		state.ready = true
		settle(def, state, base)
		for _ = 1, 40 do -- hangs as if it had been here for a while
			state.phase += 2.4 / 60
			swing(def, state, base, world, 1 / 60, wild, Vector3.zero, floor, under, below)
		end
		state.base = base
	end
	local step = 1 / def.pace
	if dt > 0 then
		local from = state.base
		local time = math.min(dt, 0.1)
		-- the whole cloth goes with the body
		local moved = base.Position - from.Position
		-- and with a part of every turn. A turn on the spot that is too quick for cloth takes it along completely
		local z0, z1 = from.ZVector, base.ZVector
		local yaw = math.atan2(z0.Z * z1.X - z0.X * z1.Z, z0.X * z1.X + z0.Z * z1.Z)
		local quick = QUICK * time
		local turn = math.clamp(yaw, -quick, quick) * 0.3 + (if yaw > quick then yaw - quick elseif yaw < -quick then yaw + quick else 0)
		local spin = CFrame.Angles(0, turn, 0)
		local here, there = from.Position, base.Position
		local was = state.was
		at, go = state.at, state.go
		for i = 1, #at do
			at[i] = there + spin * (at[i] - here)
			was[i] = there + spin * (was[i] - here)
			go[i] = spin * go[i]
		end
		local first = spin * from.Rotation
		-- what it feels of that
		local pace = state.pace
		if moved.Magnitude < FAST * dt then
			local now = moved / dt
			now = Vector3.new(now.X, now.Y * 0.5, now.Z) -- a jump lifts it, but never over the head
			state.pace = pace + (now - pace) * (1 - math.exp(-20 * dt))
			state.push += pace - state.pace
		end
		state.clock += dt
		state.gust *= math.exp(-3.2 * dt)
		local air = wild + state.gust - state.pace
		state.rush += (math.min(air.Magnitude, 60) - state.rush) * (1 - math.exp(-6 * time))
		local many = math.floor((state.spare + time) / step + 1e-6)
		if many > 0 then
			local pull = state.push / (many * step)
			state.push = Vector3.zero
			local hard = pull.Magnitude
			if hard > JOLT then
				pull *= JOLT / hard
			end
			local behind = Vector3.new(z1.X, 0, z1.Z)
			behind = if behind.Magnitude > 0.05 then behind.Unit else Vector3.zero
			local into = pull:Dot(behind)
			if into < -INTO then
				pull -= behind * (into + INTO)
			end
			local last = base.Rotation
			for i = 1, many do
				state.phase += step * (2.2 + state.rush * 0.26)
				swing(def, state, first:Lerp(last, math.clamp((i * step - state.spare) / time, 0, 1)) + there, world, step, air, pull, floor, under, below)
			end
		end
		state.spare = math.max(0, state.spare + time - many * step)
		state.base = base
	end
	-- what this picture shows of it: between the last two steps, and sewn to where the body is now
	local at, was, hang = state.at, state.was, state.hang
	local share, long = math.min(state.spare / step, 1), def.step * 1.01
	local i = 0
	for k = 1, def.ropes do
		local above = base * def.hang[k]
		hang[k] = above
		for _ = 1, def.knots do
			i += 1
			local p = was[i]:Lerp(at[i], share)
			local way = p - above
			local len = way.Magnitude
			if len > long then
				p = above + way * (long / len)
			end
			D[i] = p
			above = p
		end
	end
	surface(def, state, D, base.XVector, under)
	lay(def, world)
end

-- ───────────── making one ─────────────

export type Make = {
	bone: number, top: { Vector3 }, long: number, wide: { number }, rows: number, cols: number, ropes: number, knots: number,
	core: number, full: { number }, cut: { number }?, back: number, body: { number }, boards: { number }, over: number, on: Def?, gap: number,
	weight: number, drag: number, calm: number, firm: number, pace: number,
}
-- How it hangs at rest, measured from the bone: where every piece is and how big it has to be
export type Rest = {
	cells: { { CFrame } }, size: { { Vector3 } }, -- of every piece, row by row
	fold: { { number } }, -- 1 on a ridge, 0 on a flank or where it is flat, -1 in a valley
	hem: { number }, left: { number }, right: { number }, -- how long the stretches of the edges are
}

-- how much each of n + 1 points in a row counts for the place x on the smooth line through them. 0: the first, n: the last
local function spline(x: number, n: number): { number }
	local out = table.create(n + 1, 0)
	local k = math.clamp(math.floor(x), 0, n - 1)
	local t = x - k
	local function add(i: number, w: number)
		if i < 0 then -- past the end the line goes straight on
			out[1] += 2 * w
			out[2] -= w
		elseif i > n then
			out[n + 1] += 2 * w
			out[n] -= w
		else
			out[i + 1] += w
		end
	end
	add(k - 1, (-t + 2 * t * t - t * t * t) / 2)
	add(k, (2 - 5 * t * t + 3 * t * t * t) / 2)
	add(k + 1, (t + 4 * t * t - 3 * t * t * t) / 2)
	add(k + 2, (t * t * t - t * t) / 2)
	return out
end

-- Works out everything about a cloth once. The bones for cells, hem, left and right are filled in by Sheet.
function Cloth.make(o: Make): (Def, Rest)
	local rows, cols, ropes, knots = o.rows, o.cols, o.ropes, o.knots
	local step = o.long / knots
	-- the edge runs in a bow through its left end, its middle and its right end
	local hang: { Vector3 }, apart: { number } = {}, {}
	for k = 1, ropes do
		local x = if ropes == 1 then 0.5 else (k - 1) / (ropes - 1)
		hang[k] = o.top[1] * (2 * (x - 0.5) * (x - 1)) + o.top[2] * (4 * x * (1 - x)) + o.top[3] * (2 * x * (x - 0.5))
	end
	local gaps = math.max(1, ropes - 1)
	for j = 0, knots do
		apart[j + 1] = (o.wide[1] + (o.wide[2] - o.wide[1]) * j / knots) / gaps
	end

	-- which points of a rope make each line of the surface
	local down: { number } = {}
	for k = 1, ropes do
		local cut = if o.cut then (o.cut :: { number })[k] or 1 else 1 -- how much of its length this rope shows: a pointed hem
		for r = 0, rows do
			local index: { number }, much: { number } = {}, {}
			for i, x in spline(r / rows * cut * knots, knots) do
				if math.abs(x) > 1e-9 then
					table.insert(index, i - 1)
					table.insert(much, x)
				end
			end
			for i = 1, 4 do
				table.insert(down, index[i] or 0)
			end
			for i = 1, 4 do
				table.insert(down, much[i] or 0)
			end
		end
	end

	-- Folds, from the middle out: a flat ridge, a flank down, a flat valley, a flank up, and again
	local half = (cols - 1) / 2
	local folded = ropes > 1 and cols > 2
	local piece: { number }, wide: { number }, lift: { number }, deep: { number }, give: { number }, round: { number } = {}, {}, {}, {}, {}, {}
	local seam = table.create(cols + 1, 0)
	for r = 0, rows do
		local x = r / rows
		local across = o.wide[1] + (o.wide[2] - o.wide[1]) * x
		local full = o.full[1] + (o.full[2] - o.full[1]) * x ^ 0.8
		wide[r + 1] = across
		-- every second piece is a flank. The fuller the cloth, the steeper they stand
		local steep = if folded then math.acos(math.clamp(1 - 2 * (1 - 1 / full), 0.25, 1)) else 0
		local leans: { number }, sum: number, total: number, most: number = {}, 0, 0, 0
		for i = 1, cols do
			local n = math.abs(i - 1 - half)
			local lean: number = 0
			if folded and n % 2 == 1 then
				local number = math.floor(n / 4) -- which fold, from the middle. Both its flanks are equally deep, no two folds are the same
				local off = (number * 4 + 2) / cols * across
				-- a strip in the middle stays flat for a mark, down to two thirds. Below, the folds run through it too
				local calm = math.clamp((off - o.core * 0.36) / math.max(0.01, o.core * 0.3), 0, 1)
				lean = steep * math.max(calm, math.clamp((x - 0.6) / 0.3, 0, 1)) * (0.86 + 0.14 * math.sin(number * 2.7 + (if i > half then 1.3 else 0)))
			end
			leans[i] = lean
			sum += math.cos(lean)
			total += math.sin(lean)
			most = math.max(most, math.sin(lean))
		end
		local each = across / sum
		piece[r + 1], lift[r + 1] = each, most * each * 0.5
		local place = -across / 2
		seam[1] -= 0.5 / (rows + 1)
		for i = 1, cols do
			local n = math.abs(i - 1 - half)
			table.insert(deep, math.sin(leans[i]) * each * (if n % 4 == 1 then -1 else 1))
			table.insert(give, if total > 1e-4 then math.sin(leans[i]) / total else 0)
			place += math.cos(leans[i]) * each
			seam[i + 1] += place / across / (rows + 1)
		end
	end
	for r = 0, rows do
		for i = 1, cols + 1 do
			table.insert(round, if folded or cols == 1 then 0 else -0.22 * wide[r + 1] * seam[i] ^ 2 * (0.4 + 0.6 * r / rows))
		end
	end
	local side: { number } = {}
	if ropes > 1 then
		for _, u in seam do
			for _, w in spline((u + 0.5) * (ropes - 1), ropes - 1) do
				table.insert(side, w)
			end
		end
	end

	-- what lies below which place of it, when it hangs over another cloth
	local on: { number }, keep: { number } = {}, {}
	local other = o.on
	if other and ropes > 1 and other.ropes > 1 then
		other.worn = true
		local reach, each = other.step * other.knots, other.cols + 1
		for r = 0, rows do
			for i = 1, cols + 1 do
				local rope = math.clamp((seam[i] + 0.5) * (ropes - 1), 0, ropes - 1)
				local k = math.min(math.floor(rope), ropes - 2)
				local shows = if o.cut then o.cut[k + 1] + (o.cut[k + 2] - o.cut[k + 1]) * (rope - k) else 1
				local y = math.min(r / rows * shows * o.long / reach, 1) * other.rows
				local line = math.min(math.floor(y), other.rows - 1)
				local f = y - line
				local x = seam[i] * wide[r + 1] / (other.wide[line + 1] * (1 - f) + other.wide[line + 2] * f)
				local c = 1
				while c < other.cols and other.seam[c + 1] < x do
					c += 1
				end
				local g = math.clamp((x - other.seam[c]) / (other.seam[c + 1] - other.seam[c]), 0, 1)
				local n = line * each + c
				for _, value in { n, n + 1, n + each, n + each + 1, (1 - f) * (1 - g), (1 - f) * g, f * (1 - g), f * g } do
					table.insert(on, value)
				end
				local folds = lift[r + 1] + other.lift[line + 1] * (1 - f) + other.lift[line + 2] * f
				table.insert(keep, (folds + 0.06) * math.clamp((0.66 - math.abs(x)) / 0.12, 0, 1)) -- beside the other cloth it hangs free
			end
		end
	end

	local def: Def = {
		on = on, keep = keep, worn = false,
		bone = o.bone, hang = hang, ropes = ropes, knots = knots, step = step, apart = apart, back = o.back, body = o.body, boards = o.boards, over = o.over, gap = o.gap,
		weight = o.weight, drag = o.drag, calm = o.calm, firm = o.firm, pace = o.pace, rows = rows, cols = cols, down = down, side = side,
		seam = seam, wide = wide, piece = piece, lift = lift, deep = deep, give = give, round = round, cells = {}, hem = {}, left = {}, right = {},
	}

	-- hang it up once to see how big the pieces have to be
	local state = Cloth.new(def)
	settle(def, state, CFrame.new())
	surface(def, state, state.at, Vector3.xAxis)
	local rest: Rest = { cells = {}, size = {}, fold = {}, hem = {}, left = {}, right = {} }
	local each = cols + 1
	for r = 1, rows do
		local list: { CFrame }, sizes: { Vector3 }, folds: { number } = {}, {}, {}
		for i = 1, cols do
			local n = (r - 1) * each + i
			local a, b, c, d = P[n], P[n + 1], P[n + each], P[n + each + 1]
			local up = ((a + b) - (c + d)).Unit
			local z = ((b + d) - (a + c)):Cross(up).Unit
			list[i] = CFrame.fromMatrix((a + b + c + d) / 4, up:Cross(z), up, z)
			sizes[i] = Vector3.new(math.max((b - a).Magnitude, (d - c).Magnitude), math.max((a - c).Magnitude, (b - d).Magnitude), 0)
			-- a ridge or a valley shows as much as the steepest flank beside it
			local k = r * cols + i
			local beside = math.max(math.abs(deep[k]), if i > 1 then math.abs(deep[k - 1]) else 0, if i < cols then math.abs(deep[k + 1]) else 0)
			folds[i] = if not folded then 0 else ({ [0] = 1, [1] = 0, [2] = -1, [3] = 0 } :: { [number]: number })[math.abs(i - 1 - half) % 4] * math.min(1, beside / piece[r + 1] / 0.8)
			if r == rows then
				rest.hem[i] = (d - c).Magnitude
			end
			if i == 1 then
				rest.left[r] = (a - c).Magnitude
			end
			if i == cols then
				rest.right[r] = (b - d).Magnitude
			end
		end
		rest.cells[r], rest.size[r], rest.fold[r] = list, sizes, folds
	end
	return def, rest
end

return Cloth