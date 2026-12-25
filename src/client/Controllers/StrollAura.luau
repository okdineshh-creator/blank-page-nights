--!strict
-- What the ground and the air do around somebody on the aura walk: quiet, slow, in the colour of the grimoire. Every step sends
-- a ring over the stone and leaves a print that cools down, ink rises like smoke, and small things forget how heavy they are.
-- might (0 to 1) comes from power and rank and brings more of it, one after another: pool, rings and prints from the start,
-- then more smoke, stones, a second ring, cracks of light, and at the top two dark flames over the shoulders.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Ease = require(Shared.Kit.Ease)

export type Step = { at: CFrame, born: number, side: string }
export type Now = {
	t: number, -- seconds since the hands went into the pockets
	at: CFrame, -- the ground under the player
	share: number, -- 0 to 1: how much of it is there, for the beginning and the end
	walk: number, -- 0 stands, 1 walks
	might: number,
	color: { main: Color3, light: Color3, deep: Color3, glow: Color3 },
	steps: { Step },
	mine: boolean,
	plain: boolean?, -- one of many or far away: rings, prints and a little ink are enough
	head: { at: CFrame, size: Vector3 }?, -- for the light in the eyes
}

local Aura = {}
Aura.STAYS = 2.4 -- seconds until the print of a foot has cooled down

local INK = Color3.fromHex("0E0B16")
local FOG, BACK, DUST = Vector3.new(3.4, 0.3, 3.4), Vector3.new(2, 0.6, 0.3), Vector3.new(3, 0.2, 3) -- the boxes that smoke, fog and scraps come out of
local STAYS, FLAME, EYES = { 1, 1 }, { 0.95, 0.9, 0.5 }, { 1, 0.75, 0 } -- how solid a stroke is from its beginning to its end
type Tint = { rise: { Color3 }, top: { Color3 }, light: { Color3 }, flame: { Color3 }, smoke: { Color3 }, mist: { Color3 }, embers: { Color3 }, eyes: { Color3 } }
local tints: { [any]: Tint } = {}

-- one table for every grimoire for good, the painter remembers them
local function tint(color: any): Tint
	local own = tints[color]
	if not own then
		local dark = color.deep:Lerp(INK, 0.5)
		own = {
			rise = { INK, dark }, top = { dark, color.main }, light = { color.main, color.glow }, flame = { INK, color.deep:Lerp(INK, 0.45), color.main },
			smoke = { color.deep, dark, INK }, mist = { color.main:Lerp(INK, 0.3), color.deep }, embers = { color.glow, color.light, color.main }, eyes = { color.glow, color.main },
		}
		tints[color] = own
		return own
	end
	return own :: Tint
end

-- The air around the player, studs a second: it rises, in slow swells.
function Aura.air(root: CFrame, t: number, might: number): Vector3
	local swell = 0.65 + 0.35 * math.sin(t * 1.9) + 0.18 * math.sin(t * 4.3)
	return Vector3.new(0, (1.2 + 2 * might) * swell, 0) + root:VectorToWorldSpace(Vector3.new(math.sin(t * 1.1) * 1.4, 0, (3 + 3 * might) * swell))
end

local function prints(d: any, o: Now)
	local c, might = o.color, o.might
	local plain = d.low or o.plain
	for i, s in o.steps do
		local age = o.t - s.born
		local fresh = i == #o.steps
		-- the print: white hot, then the colour, then ink
		local cool = math.clamp(age / Aura.STAYS, 0, 1)
		local hot = (1 - cool) ^ 1.6 * o.share
		local shade = if cool < 0.14 then c.glow:Lerp(c.light, cool / 0.14) else c.light:Lerp(c.deep, math.min(1, (cool - 0.14) / 0.6))
		d:box(s.at * CFrame.new(0, 0.05, 0), Vector3.new(0.86, 0.05, 0.98), shade, hot, "neon")
		local x = age / 0.95
		if x < 1 then
			local out = Ease.outCubic(x)
			d:ring(s.at * CFrame.new(0, 0.08, 0), 0.6 + out * (2.2 + 3 * might), 0.5 * (1 - x) + 0.05, c.light:Lerp(c.main, x), (1 - x) * 0.95 * o.share)
			if might > 0.34 and not plain then
				local y = math.clamp((age - 0.13) / 0.95, 0, 1)
				d:ring(s.at * CFrame.new(0, 0.07, 0), 0.4 + Ease.outCubic(y) * (3.4 + 4.6 * might), 0.16 * (1 - y) + 0.03, c.main, (1 - y) * 0.6 * o.share)
			end
		end
		if might > 0.5 and fresh and age < 0.8 and not plain then -- light in the cracks of the stone
			local open = Ease.outCubic(math.min(1, age / 0.2))
			local n = if might > 0.8 then 6 else 4
			for k = 1, n do
				local seed = s.born * 7.1 + k * 3.3
				local a = (k + 0.5 * Ease.rand(seed)) / n * 2 * math.pi
				local from = s.at * CFrame.new(math.cos(a) * 0.55, 0.06, math.sin(a) * 0.55)
				for piece = 1, 3 do
					local long = (0.5 + 0.7 * might) * (1.2 - piece * 0.22) * open
					a += (Ease.rand(seed + piece) - 0.5) * 1.5
					local to = from * CFrame.new(math.cos(a) * long, 0, math.sin(a) * long)
					d:beam(from.Position, to.Position, 0.13 - 0.03 * piece, c.light:Lerp(c.main, age / 0.8), (1 - age / 0.8) ^ 1.4 * o.share, "neon")
					from = to
				end
			end
		end
	end
end

function Aura.draw(d: any, o: Now)
	local c, might, share, t = o.color, o.might, o.share, o.t
	if share <= 0.01 and #o.steps == 0 then
		return
	end
	local own, plain = tint(c), d.low or o.plain
	prints(d, o)
	if share <= 0.01 then
		return
	end
	local at = o.at
	local pulse = 1 + 0.05 * math.sin(t * 2.1)

	-- a pool of ink that goes along, with an edge of light that turns slowly
	local wide = (1.9 + 1.5 * might) * pulse * share
	d:disc(at * CFrame.new(0, 0.05, 0), wide, c.deep:Lerp(INK, 0.6), 0.42 * share)
	local arcs = if plain then 2 else 3
	for i = 1, arcs do
		local a = t * 0.55 + i / arcs * 2 * math.pi
		d:ring(at * CFrame.new(0, 0.09, 0) * CFrame.Angles(0, a, 0), wide + 0.1 * math.sin(t * 1.3 + i * 2), 0.09 + 0.05 * might, c.main, 0.8 * share, 300 / arcs)
	end

	-- the moment the hands go in: the air goes down once, like a held breath, and runs out over the stone
	local first = t / 0.8
	if first < 1 then
		local out = Ease.outCubic(first)
		d:ring(at * CFrame.new(0, 0.1, 0), 1 + out * (5 + 5 * might), 0.7 * (1 - first) + 0.05, c.light:Lerp(c.main, first), (1 - first) * 0.9)
		d:disc(at * CFrame.new(0, 0.06, 0), 1 + out * (4 + 4 * might), INK, (1 - first) * 0.5)
		if first < 0.3 then
			d:emit("dust", at * CFrame.new(0, 0.2, 0), DUST, 0.6, 1)
		end
	end

	-- low fog around the feet, smoke of ink behind the shoulders, glowing scraps
	d:emit("mist", at * CFrame.new(0, 0.35, 0.3), FOG, 0.75, (if o.mine then 0.9 else 0.4) * share, own.mist)
	if might > 0.2 and not plain then
		d:emit("soot", at * CFrame.new(0, 1.2, 0.85), BACK, 0.4, (0.8 + 1.6 * might) * (if o.mine then 1 else 0.5) * share, own.smoke)
		d:emit("embers", at * CFrame.new(0, 0.3, 0.2), FOG, 0.8, (0.4 + 1.1 * might) * (if o.mine then 1 else 0.4) * share, own.embers)
	end

	-- ink that rises like smoke in slow curves: every stroke begins thin, grows broad and ends thin, and stays behind the walk a little
	local n = if plain then 2 + math.floor(might * 2) else if o.mine then 6 + math.floor(might * 9) else 3 + math.floor(might * 4)
	for i = 1, n do
		local long = 2.6 + 1.1 * ((i * 0.381) % 1)
		local run = t / long + i * 0.618
		local x = run % 1
		local seed = math.floor(run) * 2.4 + i * 1.9
		local tall = (2.4 + 3 * might) * (0.7 + 0.6 * Ease.rand(seed))
		local low, high = tall * math.max(0, x * 1.7 - 0.7), tall * math.min(1, x * 1.45)
		local far, wave = 1.7 + 0.7 * Ease.rand(seed + 0.3), 0.55 + 0.35 * Ease.rand(seed + 0.6)
		local dark = i % 3 ~= 0
		local around = if dark then seed * 2.7 else 0.5 + (seed * 0.86) % 1 * (math.pi - 1) -- the bright ones rise behind the back
		local function way(y: number): Vector3
			local a = around + 0.5 * math.sin(y * 1.25 - t * 1.6 + i)
			local r = far - 0.1 * y + 0.3 * wave * math.sin(y * 1.9 - t * 1.2 + seed)
			return at * Vector3.new(math.cos(a) * r, 0.05 + y, math.sin(a) * r + y * y * 0.07 * (0.25 + o.walk))
		end
		local solid = math.min(1, math.sin(x * math.pi) * 1.6) * share
		local broad = (0.3 + 0.35 * might) * (0.7 + 0.6 * Ease.rand(seed + 0.9))
		local middle = (low + high) / 2
		local part = (high - low) / 6
		broad *= if dark then 1 else 0.6
		d:lick(way(low), way(low + part), way(low + 2 * part), way(middle), 0.04, broad, if dark then own.rise else own.light, STAYS, 0.9 * solid, if dark then "dark" else "soft")
		d:lick(way(middle), way(middle + part), way(middle + 2 * part), way(high), broad, 0.03, if dark then own.top else own.light, STAYS, 0.9 * solid, if dark then "dark" else "soft")
	end

	-- small stones and scraps that forget how heavy they are
	local many = if plain then 3 else if o.mine then 5 + math.floor(might * 11) else 3 + math.floor(might * 5)
	for i = 1, many do
		local long = 3.1 + 1.4 * ((i * 0.27) % 1)
		local x = (t / long + i * 0.618) % 1
		local seed = math.floor(t / long + i * 0.618) * 3.1 + i * 2.7
		local a, r = seed * 2.4 + x * 0.7, 1.7 + 1.6 * Ease.rand(seed)
		local size = (0.1 + 0.16 * Ease.rand(seed + 0.5)) * math.min(1, math.sin(x * math.pi) * 2.2) * share
		local up = x * x * (2.2 + 2.6 * might)
		local spot = at * CFrame.new(math.cos(a) * r, 0.1 + up, math.sin(a) * r + up * 0.5 * o.walk) * CFrame.Angles(seed + t * 0.9, t * 0.7 + i, seed)
		if i % 3 == 0 then
			d:box(spot, Vector3.new(size * 0.7, size * 0.7, size * 0.7), c.glow, 1, "neon")
		else
			d:box(spot, Vector3.new(size * 1.3, size, size * 1.1), c.deep:Lerp(INK, 0.55), 1, "slate")
		end
	end

	-- the strongest carry dark flames on their shoulders
	if might > 0.7 and not plain then
		local strong = math.clamp((might - 0.7) / 0.2, 0, 1) * share
		local tongues = if o.mine then 5 else 2
		for k = 1, tongues * 2 do
			local side = if k % 2 == 0 then 1 else -1
			local life = t * (0.9 + 0.3 * Ease.rand(k)) + k * 0.37
			local x = life % 1
			local seed = math.floor(life) * 1.7 + k
			local from = at * Vector3.new(side * (0.7 + 1.1 * Ease.rand(seed)), 4.25 - 0.3 * Ease.rand(seed), 0.35 + 0.3 * Ease.rand(seed + 0.2))
			local tall = (0.7 + 0.9 * Ease.rand(seed + 0.4)) * Ease.outQuad(math.min(1, x * 2.2)) * strong
			local bend = 0.4 * math.sin(t * 3.1 + seed * 3)
			local function to(y: number): Vector3
				return from + at:VectorToWorldSpace(Vector3.new(side * 0.25 * y + bend * y * (1 - y) * 2, y * tall, 0.7 * y * y * tall * (0.6 + o.walk)))
			end
			d:lick(to(0), to(0.33), to(0.66), to(1), 0.42 * (1 - x) + 0.08, 0.02, own.flame, FLAME, math.sin(x * math.pi) * 0.95 * strong, "dark")
		end
	end

	-- light in the eyes, with a trail that hangs in the air for a moment
	local head = o.head
	if head and might > 0.25 and not plain then
		local bright = math.clamp((might - 0.25) / 0.35, 0, 1) * share * (0.8 + 0.2 * math.sin(t * 3.3))
		for side = -1, 1, 2 do
			local eye = head.at * CFrame.new(side * head.size.X * 0.2, head.size.Y * 0.075, -head.size.Z * 0.5 - 0.08)
			d:ball(eye, Vector3.new(0.2, 0.13, 0.05), c.glow, bright, "neon")
			local function to(y: number): Vector3
				return eye * Vector3.new(side * y * (0.45 + 0.5 * might), 0.05 * y + 0.06 * math.sin(t * 2.7 + y * 2 + side), y * y * y * (0.35 + 0.7 * o.walk) * (0.5 + might))
			end
			d:lick(to(0), to(0.33), to(0.66), to(1), 0.34, 0.03, own.eyes, EYES, bright)
		end
	end
	d:light(at * CFrame.new(0, 1.3, -0.4), c.main, 9 + 7 * might, (0.45 + 0.75 * might) * share * pulse)
end

return Aura
