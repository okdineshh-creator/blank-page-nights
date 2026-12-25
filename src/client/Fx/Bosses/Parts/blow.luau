--!strict
-- What a heavy blow does to the place it hits: dust or water thrown up, a hard flash of streaks along the floor, scraps.
-- Shared by all bosses, so every hit has the same weight. A call draws one frame; since = seconds from the blow.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)

local Ease = Kit.Ease
local rand = Ease.rand
local hex = Color3.fromHex
local UP = Vector3.yAxis
local FADE = { 0, 1, 0.8, 0 }
local STREAK = { 0, 0.8, 0.9, 0 }
local TOOTH = { 0.9, 0.8, 0 }

-- light, middle and deep colour of what flies up, and the particles that go with it
local KIND: { [string]: { tone: { Color3 }, cloud: string, bits: string, dust: { Color3 }? } } = {
	stone = { tone = { hex("E4D9C4"), hex("A3968A"), hex("4A4340") }, cloud = "roll", bits = "dust" },
	paper = { tone = { hex("EFE3C8"), hex("B4696A"), hex("4E141C") }, cloud = "dust", bits = "dust", dust = { hex("D9CCB4"), hex("8E7A70") } },
	bell = { tone = { hex("FBEBBE"), hex("D2A24C"), hex("5E421C") }, cloud = "dust", bits = "burst" },
	water = { tone = { hex("E4F4F6"), hex("7CBCD0"), hex("1D5060") }, cloud = "mist", bits = "spray" },
	ice = { tone = { hex("F0F7FF"), hex("A6C6E6"), hex("3E5E90") }, cloud = "mist", bits = "sparkle" },
	wind = { tone = { hex("F0F5EA"), hex("B0CFB8"), hex("4F7C68") }, cloud = "dust", bits = "dust" },
	storm = { tone = { hex("F1EAFF"), hex("A889F5"), hex("2E1C66") }, cloud = "dust", bits = "sparkle", dust = { hex("8D7FB8"), hex("4A3F70") } },
	fire = { tone = { hex("FFE9B0"), hex("FF8A2A"), hex("7A1A08") }, cloud = "roll", bits = "burst" },
}

local FLASH: { [string]: { Color3 } } = {}
for name, look in KIND do
	FLASH[name] = { look.tone[1] }
end
local BELLY: { [string]: { Color3 } }, EDGE: { [string]: { Color3 } } = {}, {}
for name, look in KIND do
	BELLY[name], EDGE[name] = { look.tone[3], look.tone[2] }, { look.tone[2], look.tone[1] }
end
-- a cut has a soft glow, a solid coloured blade and a hard bright core
local SLASH = { { wide = 2.6, tone = 1, alpha = 0.7, kind = "soft" }, { wide = 1.1, tone = 1, alpha = 1, kind = "ink" }, { wide = 0.42, tone = 2, alpha = 1, kind = "hard" } }
-- the same colours for a hole in the floor: its seams glow in them
local GLOW: { [string]: { Color3 } } = {
	stone = { hex("1C1716"), hex("3A302C"), hex("6E5F55"), hex("B7AA98") },
	paper = { hex("24090F"), hex("5A1820"), hex("A8434A"), hex("E9DDC2") },
	bell = { hex("2A1C0C"), hex("7A4E18"), hex("D2A24C"), hex("FBEBBE") },
	water = { hex("0A2029"), hex("1D5060"), hex("6FB4CC"), hex("DFF2F4") },
	ice = { hex("141F3A"), hex("3E5E90"), hex("9CC0E8"), hex("F0F7FF") },
	storm = { hex("150E2E"), hex("4A2FA0"), hex("9C78F5"), hex("F1EAFF") },
	wind = { hex("14241D"), hex("3F6A56"), hex("9CC8AC"), hex("F0F5EA") },
}
local HOLE: { [string]: any } = { fire = Kit.Blaze.fireTone }
for name, vein in GLOW do
	local tone = table.clone(Kit.Blaze.fireTone)
	tone.vein, tone.glow = vein, vein[3]
	HOLE[name] = tone
end
-- how solid each piece of a long arc is: nothing at its tail, everything at its head
local STEPS: { { { number } } } = {}
for n = 1, 5 do
	STEPS[n] = {}
	for k = 1, n do
		STEPS[n][k] = { (k - 1) / n, k / n }
	end
end

local Blow = {}

-- A streak along a circle: what a blade, a rope or the wind leaves in the air. cf is the middle, its -z is angle 0 and
-- its right side is plus. It is thin and faint at `from`, wide and bright at `to`.
function Blow.arc(d: any, cf: CFrame, radius: number, from: number, to: number, wide: number, colors: { Color3 }, alpha: number, look: string?)
	local n = math.clamp(math.ceil(math.abs(to - from) / 0.75), 1, 5)
	local step = (to - from) / n
	local pull = 4 / 3 * math.tan(step / 4) * radius
	for k = 1, n do
		local a, b = from + step * (k - 1), from + step * k
		local p, q = cf * Vector3.new(math.sin(a) * radius, 0, -math.cos(a) * radius), cf * Vector3.new(math.sin(b) * radius, 0, -math.cos(b) * radius)
		local u, v = cf:VectorToWorldSpace(Vector3.new(math.cos(a), 0, math.sin(a)) * pull), cf:VectorToWorldSpace(Vector3.new(math.cos(b), 0, math.sin(b)) * pull)
		d:lick(p, p + u, q - v, q, wide * (0.15 + 0.85 * (k - 1) / n), wide * (0.15 + 0.85 * k / n), colors, STEPS[n][k], alpha, look)
	end
end

-- A front that runs outward: strong in the middle, gone at both ends of its angle (in radians)
function Blow.front(d: any, cf: CFrame, radius: number, angle: number, wide: number, colors: { Color3 }, alpha: number, look: string?)
	Blow.arc(d, cf, radius, -angle / 2, 0, wide, colors, alpha, look)
	Blow.arc(d, cf, radius, angle / 2, 0, wide, colors, alpha, look)
end

local EVEN = { 1, 1 }
-- A whole ring of light or water, standing at `radius` around cf. wide: how thick its ribbon is
-- gap: an opening in it, so many degrees wide, where cf looks
function Blow.hoop(d: any, cf: CFrame, radius: number, wide: number, colors: { Color3 }, alpha: number, look: string?, gap: number?)
	if radius < 0.4 or wide < 0.03 or alpha < 0.03 then
		return
	end
	local n = if d.low then 5 else 7
	local open = math.rad(gap or 0)
	local step = (2 * math.pi - open) / n
	local pull = 4 / 3 * math.tan(step / 4) * radius
	for k = 1, n do
		local a, b = open / 2 + step * (k - 1), open / 2 + step * k
		local p, q = cf * Vector3.new(math.sin(a) * radius, 0, -math.cos(a) * radius), cf * Vector3.new(math.sin(b) * radius, 0, -math.cos(b) * radius)
		local u, v = cf:VectorToWorldSpace(Vector3.new(math.cos(a), 0, math.sin(a)) * pull), cf:VectorToWorldSpace(Vector3.new(math.cos(b), 0, math.sin(b)) * pull)
		d:lick(p, p + u, q - v, q, wide, wide, colors, EVEN, alpha, look)
	end
end

-- Tongues that stand on a ring and are blown outward by it. tall: how high, lean: how far they hang over (0 to 1)
function Blow.teeth(d: any, cf: CFrame, radius: number, n: number, tall: number, lean: number, wide: number, colors: { Color3 }, alpha: number, seed: number, gap: number?)
	local open = math.rad(gap or 0)
	n = if d.low then math.ceil(n / 2) else n
	for i = 1, n do
		local s = seed + i * 1.37
		local way = cf * CFrame.Angles(0, open / 2 + (i - 0.6 * rand(s)) / n * (2 * math.pi - open), 0)
		local h = tall * (0.6 + 0.8 * rand(s + 1))
		local foot = way * Vector3.new(0, 0, -radius)
		local tip = way * Vector3.new(0, h, -radius - h * lean)
		d:lick(foot, foot:Lerp(tip, 0.4) + UP * h * 0.2, foot:Lerp(tip, 0.75) + UP * h * 0.15, tip, wide, 0.05, colors, TOOTH, alpha, "soft")
	end
end

-- A shock wave that runs outward in a ring: a dark belly, a bright torn edge that hangs over, dust thrown up under it.
-- radius: how far it got, tall: how high it stands, gap: an opening where floor looks
function Blow.swell(d: any, floor: CFrame, radius: number, tall: number, kind: string, alpha: number, seed: number, gap: number?)
	if radius < 1 or alpha < 0.04 then
		return
	end
	local look = KIND[kind]
	local h = tall * alpha
	Blow.hoop(d, floor * CFrame.new(0, h * 0.4, 0), radius - h * 0.3, h * 1.5, BELLY[kind], 0.85 * alpha, "dark", gap)
	Blow.hoop(d, floor * CFrame.new(0, h * 0.8, 0), radius, h * 0.55, EDGE[kind], alpha, "soft", gap)
	Blow.hoop(d, floor * CFrame.new(0, 0.25, 0), radius + 0.6, 0.3, FLASH[kind], alpha, "hard", gap)
	Blow.teeth(d, floor * CFrame.new(0, h * 0.7, 0), radius, 16, h * 0.9, 1.4, h * 0.6, EDGE[kind], alpha, seed, gap)
	local n = if d.low then 3 else 7
	local open = math.rad(gap or 0)
	for i = 1, n do
		local at = floor * CFrame.Angles(0, open / 2 + (i - 0.5 + 0.3 * rand(seed + i)) / n * (2 * math.pi - open), 0) * CFrame.new(0, 0.4, -radius)
		d:emit(look.bits, at, Vector3.new(radius * 0.8, 0.4, 1.5), 1.1, 0.5 * alpha, look.dust)
	end
end

-- A cut through the air from a to b over mid: pointed at both ends, thickest in the middle. tone: glow colours, then core
-- Every layer lies a little nearer to the eye than the one before, or the body of the cut would cover its bright core.
function Blow.slash(d: any, a: Vector3, mid: Vector3, b: Vector3, wide: number, tone: { { Color3 } }, alpha: number)
	if wide < 0.04 or alpha < 0.04 then
		return
	end
	local run, bend = (b - a) * 0.22, (mid - a:Lerp(b, 0.5)) * 0.24
	local way = if d.eye then d.eye.Position - mid else Vector3.zero
	local near = if way.Magnitude > 1 then way.Unit * 0.14 else Vector3.zero
	for i, look in SLASH do
		local w, p, q, m = wide * look.wide, a + near * i, b + near * i, mid + near * i
		d:lick(p, p:Lerp(m, 0.4) + bend, m - run, m, 0.02, w, tone[look.tone], EVEN, alpha * look.alpha, look.kind)
		d:lick(m, m + run, q:Lerp(m, 0.4) + bend, q, w, 0.02, tone[look.tone], EVEN, alpha * look.alpha, look.kind)
	end
end

-- Lightning from a to b: a soft glow, a thin crooked core that jumps all the time, and side branches. seed: another bolt
function Blow.bolt(d: any, a: Vector3, b: Vector3, wide: number, colors: { { Color3 } }, alpha: number, t: number, seed: number)
	local gap = b - a
	local long = gap.Magnitude
	if long < 0.5 or alpha < 0.05 then
		return
	end
	local jump = seed + math.floor(t * 24) * 3.7
	local side, up = d.eye.RightVector, d.eye.UpVector
	d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, wide * 5, wide * 5, colors[1], EVEN, alpha * 0.8, "soft")
	local n = if d.low then 4 else 7
	local last = a
	for i = 1, n do
		local wild = if i == n then 0 else math.min(3.4, long * 0.09)
		local here = a:Lerp(b, i / n) + side * (rand(jump + i) - 0.5) * 2 * wild + up * (rand(jump + i * 2.3) - 0.5) * wild
		d:lick(last, last:Lerp(here, 0.33), last:Lerp(here, 0.66), here, wide, wide, colors[2], EVEN, alpha, "hard")
		if i % 3 == 2 and not d.low then
			local out = here + (side * (rand(jump + i * 5) - 0.5) * 2 - up * 0.3 + gap.Unit * 0.7) * long * 0.16
			d:lick(here, here:Lerp(out, 0.3) + up * long * 0.02, here:Lerp(out, 0.7) - up * long * 0.02, out, wide * 0.7, 0.05, colors[2], EVEN, alpha * 0.8, "hard")
		end
		last = here
	end
end

-- Ice or glass that shoots out of the floor: a bundle of long sharp crystals, one side dark and one bright.
-- dir: the way they lean, up 0 to 1, tone: a dark and a bright pair of colours, n: how many (4)
function Blow.shards(d: any, foot: Vector3, dir: Vector3, size: number, up: number, tone: { { Color3 } }, alpha: number, seed: number, n: number?)
	if up < 0.03 or alpha < 0.03 then
		return
	end
	local flat = Vector3.new(dir.X, 0, dir.Z)
	local out = if flat.Magnitude < 0.05 then Vector3.zAxis else flat.Unit
	local across = out:Cross(UP)
	for i = 1, if d.low then math.min(2, n or 4) else n or 4 do
		local s = seed + i * 2.3
		local h = size * (if i == 1 then 1 else 0.4 + 0.4 * rand(s)) * up
		local w = size * (if i == 1 then 0.3 else 0.2)
		local spread = if i == 1 then 0 else (rand(s + 2) - 0.5) * 1.5
		local axis = (UP + out * (0.25 + 0.35 * rand(s + 1)) + across * spread).Unit
		local base = foot + (across * spread + out * (rand(s + 3) - 0.5)) * size * 0.3
		local tip = base + axis * h
		local side = axis:Cross(d.eye.LookVector)
		side = if side.Magnitude < 0.05 then across else side.Unit
		local left, right = base - side * w * 0.2, base + side * w * 0.24
		d:lick(left, left:Lerp(tip, 0.33), left:Lerp(tip, 0.66), tip, w, 0.02, tone[1], EVEN, alpha, "ink")
		d:lick(right, right:Lerp(tip, 0.33), right:Lerp(tip, 0.66), tip, w * 0.5, 0.02, tone[2], EVEN, alpha, "ink")
	end
end

-- A streak wound like a screw. cf is its head and looks where it goes; it is `long` studs behind it and grows wider to the back
function Blow.screw(d: any, cf: CFrame, long: number, radius: number, turns: number, spin: number, wide: number, colors: { Color3 }, alpha: number, look: string?)
	local n = math.clamp(math.ceil(turns * 4), 1, 5)
	local function place(u: number): Vector3
		local a = spin + u * turns * 2 * math.pi
		local r = radius * (1 - 0.8 * u * u)
		return cf * Vector3.new(math.cos(a) * r, math.sin(a) * r, long * (1 - u))
	end
	for k = 1, n do
		local u, v = (k - 1) / n, k / n
		local p, q = place(u), place(v)
		local from, to = (place(u + 0.02) - place(u - 0.02)) / 0.12 / n, (place(v + 0.02) - place(v - 0.02)) / 0.12 / n
		d:lick(p, p + from, q - to, q, wide * (0.2 + 0.8 * u), wide * (0.2 + 0.8 * v), colors, STEPS[n][k], alpha, look)
	end
end

-- The floor breaks open: slabs stand up around a hole, its seams glow and cool down. Only for the biggest blows
function Blow.crater(d: any, at: Vector3, since: number, r: number, stay: number, kind: string, seed: number)
	Kit.Blaze.crater(d, at, since, r, stay, seed, HOLE[kind], not d.low)
end

-- The rings of an attack, each as a place on the floor that looks into its opening. Worked out once
function Blow.rings(c: any): { CFrame }
	if not c.rings then
		local out = {}
		for i, p in Kit.Floor.pieces(c) do
			out[i] = CFrame.new(p.x, c.root.Position.Y, p.z) * CFrame.Angles(0, math.rad(p.face), 0)
		end
		c.rings = out
	end
	return c.rings
end

-- The lines of a star, each as a place that looks along it, with the moment it strikes and the wave it belongs to
function Blow.rays(c: any): { { at: CFrame, hit: number, wave: number } }
	if not c.rays then
		local out = {}
		for i, p in Kit.Floor.pieces(c) do
			out[i] = {
				at = CFrame.new(p.x, c.root.Position.Y, p.z) * CFrame.Angles(0, math.rad(p.face), 0),
				hit = p.at, wave = math.ceil(i / (c.attack.count or 6)),
			}
		end
		c.rays = out
	end
	return c.rays
end

-- One hit on the floor. size: about how far it reaches, in studs
function Blow.land(d: any, at: Vector3, since: number, size: number, kind: string, seed: number)
	if since < 0 or since > 0.45 then
		return
	end
	local look = KIND[kind]
	local floor = CFrame.new(at + UP * 0.3)
	if since < 0.12 then
		d:emit(look.cloud, floor, Vector3.new(size * 0.6, 0.3, size * 0.6), size / 7, if look.cloud == "mist" then 4 else 1.6, look.dust)
		d:emit(look.bits, floor, Vector3.new(size * 0.4, 0.4, size * 0.4), size / 8, if look.bits == "sparkle" then 4 else 1.4, look.dust)
	end
	-- streaks shoot out of the middle, low over the floor
	local x = since / 0.45
	local go = Ease.outCubic(math.min(1, x * 1.5))
	for i = 1, if d.low then 5 else 10 do
		local s = seed + i * 1.7
		local turn = i * 0.628 + rand(s) * 0.5
		local out = Vector3.new(math.cos(turn), 0.12 + 0.55 * rand(s + 1), math.sin(turn))
		local long = size * (0.7 + 0.6 * rand(s + 2))
		local a, b = at + UP * 0.4 + out * long * go * 0.6 * x, at + UP * 0.4 + out * long * (0.25 + 0.75 * go)
		d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.7), b, size * 0.05 * (1 - x), size * 0.15 * (1 - x), look.tone, STREAK, 1 - x * x, "hard")
	end
	-- and a flash in the heart of it
	if x < 0.4 then
		local r = size * (0.3 + 0.5 * go) * (1 - x * 2.5)
		for i = 0, 1 do
			local side = (if i == 0 then d.eye.RightVector else UP) * r * (if i == 0 then 1.5 else 1)
			local mid = at + UP * size * 0.12
			d:lick(mid - side, mid - side * 0.3, mid + side * 0.3, mid + side, r * 0.7, r * 0.7, FLASH[kind], FADE, 0.9, "soft")
		end
	end
end

-- Dust and scraps thrown up along a whole lane, from `from` to `to`, at the moment of the blow
function Blow.lane(d: any, from: Vector3, to: Vector3, since: number, width: number, kind: string)
	if since < 0 or since > 0.14 then
		return
	end
	local look = KIND[kind]
	local cf = CFrame.lookAt(from:Lerp(to, 0.5), to) * CFrame.new(0, 0.3, 0)
	local box = Vector3.new(width * 1.6, 0.4, (to - from).Magnitude)
	d:emit(look.cloud, cf, box, width / 5, 3.4, look.dust)
	d:emit(look.bits, cf, box, width / 6, 2.6, look.dust)
end

return Blow
