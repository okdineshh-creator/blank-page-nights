--!strict
-- The robe and cape every player wears over their own clothes: dark cloth, the colours of the clan, the clan's mark between the
-- shoulders. It grows with the rank that rebirths give, one step after another, and keeps all it had before:
--   1 Rookie: robe, short cape, mark    2 Squire: trimmed front and sleeves       3 Knight: clasp, chain, trimmed skirt
--   4 High Knight: shoulder plate       5 Star Knight: both plates, stars         6 Crown Knight: tall collar, second cape
--   7 Dawn Knight: burning hem          8 Night Sovereign: night sky in the cloth 9 Living Legend: ribbons   10 Endless: ink that rises
-- robe(s, { clan, rank, fine, body }): the bones of an avatar (Kit/Avatar) have to be there. fine: 3 yourself, 2 near, 1 far away.
local Shared = script.Parent.Parent.Parent
local Avatar = require(Shared.Kit.Avatar)
local Clans = require(Shared.Content.Clans) :: { [string]: any }
local Ease = require(Shared.Kit.Ease)
local Marks = require(script.Parent.marks)
local SheetModule = require(Shared.Kit.Sheet)

-- cloak, trim, sign: a cape made for one player, instead of the colours and the mark of the clan (Rules/Gifts)
export type Wear = { clan: string, rank: number, fine: number, body: Avatar.Body, cloak: Color3?, trim: Color3?, sign: string? }

local INK = Color3.fromHex("17141F")
-- the stone in the clasp and everything that shines
local GEM: { [string]: string } = { lanternMoths = "FFB445", saltHerons = "6FD6F2", pennyHares = "FF8747", thornOwls = "B9F25C" }

return function(s: SheetModule.Builder, o: Wear)
	local clan = Clans[o.clan] or { cloak = Color3.fromHex("6E6A72"), trim = Color3.fromHex("CFC7B4") }
	local b, rank, fine = o.body, o.rank, o.fine
	local cape: Color3, trim: Color3 = o.cloak or clan.cloak, o.trim or clan.trim
	if rank >= 8 and not o.cloak then
		cape = cape:Lerp(Color3.fromHex("0D0B1A"), 0.42)
	end
	s.colors.cape, s.colors.fold = cape:Lerp(Color3.new(1, 1, 1), 0.05), cape:Lerp(INK, 0.34)
	s.colors.robe, s.colors.deep = cape:Lerp(INK, 0.66), cape:Lerp(INK, 0.84)
	s.colors.trim, s.colors.rim = trim, trim:Lerp(Color3.fromHex("8A6A3C"), 0.42)
	s.colors.leather, s.colors.glow = Color3.fromHex("3B2A22"), if o.cloak then trim else Color3.fromHex(GEM[o.clan] or "E8E2D2")
	local c, h = b.chest, b.hips
	local hw, hh, hd = c.X / 2, Avatar.shoulder(b), c.Z / 2 -- hh: the shoulders, seen from the middle of the chest
	-- The cloth on the shoulders is measured on Roblox's plain body, where all four are 1. On a slim one it reaches less far over
	-- the arms (arms), leaves a smaller gap for the neck (neck) and covers less of the chest (deep). face: how big the head is
	local arms, neck = math.clamp(b.arm.X, 0.45, 1), math.clamp(b.head.X / 1.2, 0.5, 1)
	local deep, face = math.clamp((c.Y / 2 + hh) / 1.6, 0.6, 1), math.clamp(b.head.Y / 1.2, 0.45, 1.25)
	local trunk, mid = c.Y / 2 + hh, (hh - c.Y / 2) / 2 -- the chest up to the shoulders: how high it is, and its middle
	local metal: SheetModule.Opts = { mat = "foil" }
	local quiet: SheetModule.Opts = { shadow = false }

	-- ───────── coat: open in front, so the player's own clothes show ─────────
	if fine == 1 then
		s:box("Chest", { c.X + 0.12, trunk + 0.04, c.Z + 0.12 }, { 0, mid, 0.03 }, "robe")
	else
		s:box("Chest", { c.X + 0.16, trunk + 0.06, 0.12 }, { 0, mid, hd + 0.05 }, "robe")
		s:mirror(function(side)
			s:box("Chest", { 0.1, trunk + 0.06, c.Z + 0.14 }, { side * (hw + 0.03), mid, 0 }, "robe")
			s:box("Chest", { c.X * 0.31, trunk + 0.08, 0.1 }, { side * (hw - c.X * 0.135), mid, -hd - 0.05 }, "robe", { rot = { 0, 0, side * 4 } })
			s:box("Chest", { if rank >= 2 then 0.13 else 0.08, trunk + 0.1, 0.13 }, { side * (hw - c.X * 0.3), mid, -hd - 0.07 }, if rank >= 2 then "trim" else "rim", { rot = { 0, 0, side * 4 } })
		end)
	end
	s:box("Hips", { h.X + 0.14, h.Y + 0.12, h.Z + 0.14 }, { 0, 0, 0 }, "robe")
	s:box("Hips", { h.X + 0.24, 0.24, h.Z + 0.24 }, { 0, h.Y / 2 + 0.02, 0 }, "leather")
	if fine >= 2 then
		local z = -h.Z / 2 - 0.15
		s:box("Hips", { 0.42, 0.36, 0.08 }, { 0, h.Y / 2 + 0.02, z }, "trim", metal)
		s:box("Hips", { 0.2, 0.2, 0.1 }, { 0, h.Y / 2 + 0.02, z - 0.02 }, "deep", { rot = { 0, 0, 45 }, shadow = false })
	end
	if fine == 3 and rank >= 4 then -- the strap the grimoire hangs from
		s:box("Chest", { 0.2, math.min(trunk * 1.34, c.X * 1.1), 0.07 }, { 0.06, mid - 0.04, -hd - 0.12 }, "leather", { rot = { 0, 0, 44 } })
		s:box("Chest", { 0.26, 0.2, 0.1 }, { 0.06 + 0.13 * c.X, mid - 0.04 + 0.13 * c.X, -hd - 0.13 }, "trim", { rot = { 0, 0, 44 }, mat = "foil", shadow = false })
	end

	-- ───────── sleeves, wide at the hand ─────────
	s:mirror(function(side, L)
		local a, f = b.arm, b.fore
		s:box("Arm" .. L, { a.X + 0.12, a.Y + 0.04, a.Z + 0.12 }, { 0, 0, 0 }, "robe")
		local cuff = -f.Y * 0.22
		if fine == 1 then
			s:box("Fore" .. L, { f.X + 0.24, f.Y * 0.96, f.Z + 0.26 }, { 0, 0.02, 0 }, "robe")
			return
		end
		s:box("Fore" .. L, { f.X + 0.16, f.Y * 0.6, f.Z + 0.16 }, { 0, f.Y * 0.2, 0 }, "robe")
		s:box("Fore" .. L, { f.X + 0.3, f.Y * 0.42, f.Z + 0.34 }, { 0, cuff, 0.03 }, "robe")
		s:box("Fore" .. L, { f.X + 0.38, 0.12, f.Z + 0.42 }, { 0, cuff - f.Y * 0.2, 0.03 }, if rank >= 2 then "trim" else "rim", quiet)
		-- the sleeve hangs open below the wrist
		s:bone("Hang" .. L, "Fore" .. L, { 0, cuff + 0.06, f.Z / 2 + 0.12 })
		s:wedge("Hang" .. L, { f.X * 0.62, 0.66, 0.34 }, { 0, -0.3, 0.1 }, "robe", { rot = { 180, 0, 0 } })
		s:box("Hang" .. L, { f.X * 0.66, 0.1, 0.12 }, { 0, -0.62, -0.04 }, if rank >= 2 then "trim" else "rim", quiet)
	end)

	-- ───────── mantle over the shoulders ─────────
	local top = hh + 0.3 * neck
	local low = hh - (if rank >= 6 then 0.7 else 0.54) * deep
	local gap, rise = 0.34 * neck, hh + 0.26 * neck
	if fine >= 2 then
		-- its back is cloth and lies on the cape, see below
		s:mirror(function(side)
			s:tri("Chest", { side * gap, rise, -hd * 0.88 }, { side * (hw + 0.2 * arms), low + 0.08, -hd - 0.24 }, { side * 0.22 * neck, low - 0.1, -hd - 0.2 }, 0.1, "cape")
			s:tri("Chest", { side * gap, rise, -hd * 0.88 }, { side * (hw + 0.2 * arms), low + 0.08, -hd - 0.24 }, { side * (hw + 0.72 * arms), hh + 0.02, -hd - 0.1 }, 0.1, "fold")
			-- a line along its edge
			local from, to = Vector3.new(side * (hw + 0.2 * arms), low + 0.08, -hd - 0.27), Vector3.new(side * 0.22 * neck, low - 0.1, -hd - 0.23)
			s:box("Chest", { 0.13, 0.13, (to - from).Magnitude + 0.06 }, nil, "trim", quiet)
			s.shapes[#s.shapes].offset = CFrame.lookAt((from + to) / 2, to)
			-- and slopes from the collar down to the arms
			local out = hw + b.arm.X * 0.86
			local slope = CFrame.new(side * (gap + out) / 2, hh + 0.17 * neck, 0) * CFrame.Angles(0, 0, side * -0.2)
			s:box("Chest", { (out - gap) * 1.03, 0.14, c.Z + 0.26 }, nil, "cape")
			s.shapes[#s.shapes].offset = slope
		end)
	else
		s:box("Chest", { c.X + 0.4, 0.5, c.Z + 0.42 }, { 0, hh - 0.16, 0.06 }, "cape")
	end
	s:mirror(function(side, L)
		-- its sides lie on the arms and lift with them
		local a = b.arm
		local up = a.Y / 2 - math.max((b.arms or hh) - hh, 0) -- arms that begin higher than the neck would stand beside the face
		local plate = rank >= 5 or rank >= 4 and side < 0
		s:box("Arm" .. L, { a.X + 0.18, 0.5, a.Z + 0.2 }, { side * 0.02, up - 0.23, 0 }, "cape")
		if fine >= 2 then
			s:box("Arm" .. L, { a.X + 0.24, 0.1, a.Z + 0.26 }, { side * 0.02, up - 0.48, 0 }, "trim", quiet)
		end
		if plate then -- three plates that step down over the shoulder
			local long = a.Z + 0.26
			local steps = { { 0.02, 0.2, 0.62, -7 }, { 0.46, 0.09, 0.46, -36 }, { 0.68, -0.18, 0.4, -72 } }
			for i, p in steps do
				if fine >= 2 or i < 3 then
					s:box("Arm" .. L, { p[3] * arms, 0.11, long + i * 0.05 }, { side * p[1] * a.X, up + p[2] * arms, 0 }, if i == 2 then "trim" else "rim", { rot = { 0, 0, side * p[4] }, mat = "foil" })
				end
			end
			if fine >= 2 then
				s:ball("Arm" .. L, { 0.26, 0.2, 0.26 }, { side * 0.04, up + 0.08 + 0.2 * arms, 0 }, "glow", { mat = "neon", shadow = false })
			end
		end
	end)

	-- ───────── collar ─────────
	-- it stands around the lower part of the head and never in front of the eyes, however small the head is and however deep it sits
	local chin = (b.chin or c.Y / 2) - hh
	local tall = math.max((if rank >= 6 then 0.78 elseif rank >= 3 then 0.58 else 0.46) * face + math.clamp(chin, -0.1, 0.1), 0.16)
	local ring = math.max(b.head.X * 0.5 + 0.2 * neck, 0.72 * neck)
	local many = if fine == 1 then 3 elseif fine == 2 then 5 else 7
	for i = 1, many do
		local x = (i - 0.5) / many * 2 - 1 -- -1 left front, 0 behind the neck, 1 right front
		local a = x * math.rad(122)
		local at = CFrame.new(0, hh - 0.02, 0.06) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, ring) * CFrame.Angles(math.rad(13), 0, 0)
		local wide = ring * 2 * math.tan(math.rad(122) / many) * 1.14
		local high = tall * (1 - 0.34 * math.abs(x) ^ 2) + (if rank >= 6 and i % 2 == 1 then 0.16 * face else 0)
		s:box("Chest", { wide, high, 0.08 }, nil, if i % 2 == 0 then "cape" else "fold")
		s.shapes[#s.shapes].offset = at * CFrame.new(0, high / 2, 0)
		if fine >= 2 then
			s:box("Chest", { wide * 1.03, 0.08, 0.13 }, nil, "trim", quiet)
			s.shapes[#s.shapes].offset = at * CFrame.new(0, high, 0)
		end
	end
	if fine >= 2 then
		local z = -hd - 0.24
		s:ball("Chest", { 0.38 * neck, 0.38 * neck, 0.18 }, { 0, hh - 0.2 * neck, z }, "trim", metal)
		s:ball("Chest", { 0.21 * neck, 0.21 * neck, 0.16 }, { 0, hh - 0.2 * neck, z - 0.06 }, "glow", { mat = "neon", shadow = false })
		if rank >= 3 then -- a chain from the clasp to both shoulders
			s:mirror(function(side)
				for i = 1, if fine == 3 then 4 else 2 do
					local x = i / (if fine == 3 then 4.6 else 2.6)
					s:ball("Chest", { 0.13, 0.13, 0.1 }, { side * (0.16 * neck + x * (hw - 0.2 * neck)), hh - 0.24 * neck - math.sin(x * math.pi) * 0.12, z + 0.02 }, "trim", { mat = "foil", shadow = false })
				end
			end)
		end
	end

	-- ───────── skirt: panels that follow the legs ─────────
	local down = b.leg.Y + b.shin.Y + 0.24 -- from the belt to the ground
	local long = down * (if rank >= 6 then 0.9 else 0.82)
	local first = b.leg.Y * 0.92
	local edge = if rank >= 3 then "trim" else "rim"
	local wide = h.X / 2
	local function panel(name: string, x: number, z: number, across: number, face: number, long2: number)
		s:bone(name .. "1", "Hips", { x, -0.02, z }, { 0, face, 0 })
		s:bone(name .. "2", name .. "1", { 0, -first, 0 })
		s:box(name .. "1", { across, first + 0.1, 0.1 }, { 0, -first / 2, 0 }, "robe")
		s:box(name .. "2", { across * 1.16, long2 - first + 0.04, 0.1 }, { 0, -(long2 - first) / 2, 0.01 }, "robe")
		if fine >= 2 then
			s:box(name .. "2", { across * 1.18, 0.13, 0.14 }, { 0, -(long2 - first) + 0.04, 0.01 }, edge, quiet)
		end
	end
	s:mirror(function(side, L)
		panel("Front" .. L, side * (wide * 0.62), -h.Z / 2 - 0.12, wide * 0.8, 180, long)
		if fine >= 2 then
			s:box(`Front{L}1`, { 0.1, first + 0.1, 0.13 }, { side * -1 * -wide * 0.4, -first / 2, 0 }, edge, quiet)
			panel("Side" .. L, side * (wide + 0.14), 0, h.Z * 0.92, side * 90, long * 0.97)
		end
		if fine == 3 then
			panel("Back" .. L, side * (wide * 0.52), h.Z / 2 + 0.12, wide * 1.04, 0, long)
		end
	end)
	s:drive(function(pose, turn, dt)
		local hips = pose:bone("Hips") :: CFrame
		local drift = hips:VectorToObjectSpace(pose.drift)
		local rush = math.clamp(drift.Z * -1.1, -24, 24) -- running forward presses the front against the legs and lifts the back
		s:mirror(function(side, L)
			local way = hips:VectorToObjectSpace(-(pose:bone("Leg" .. L) :: CFrame).UpVector)
			local swing = math.deg(math.atan2(-way.Z, -way.Y)) -- how far this leg is ahead
			local shin = hips:VectorToObjectSpace(-(pose:bone("Shin" .. L) :: CFrame).UpVector)
			local knee = math.deg(math.atan2(-shin.Z, -shin.Y))
			local spread = math.deg(math.atan2(way.X * side, -way.Y))
			local breeze = math.sin(pose.clock * 1.9 + side) * 2
			local ahead = pose:chase("f" .. L, math.max(swing, 1.5) - rush * 0.1, dt, 420, 30)
			-- the panels in front are turned round, so they swing the other way
			turn(`Front{L}1`, -ahead, 0, 0)
			turn(`Front{L}2`, math.clamp(ahead * 0.84, -8, 70) + pose:chase("g" .. L, rush * 0.4 + breeze, dt, 150, 11), 0, 0)
			if fine >= 2 then
				turn(`Side{L}1`, pose:chase("s" .. L, 5 + math.max(0, spread) + math.abs(swing) * 0.1, dt, 160, 12), 0, 0)
				turn(`Side{L}2`, breeze, 0, 0)
			end
			if fine == 3 then
				local behind = pose:chase("b" .. L, math.max(-swing * 0.9, 3) + math.max(rush, 0) * 0.15, dt, 300, 22)
				turn(`Back{L}1`, -behind, 0, 0)
				turn(`Back{L}2`, -math.max(0, -knee * 0.94 - behind) + pose:chase("h" .. L, breeze, dt, 140, 10), 0, 0)
			end
			if fine >= 2 then -- the open sleeve hangs toward the ground
				local arm = pose:bone("Fore" .. L) :: CFrame
				local fall = arm:VectorToObjectSpace(Vector3.new(0, -1, 0))
				turn("Hang" .. L, pose:chase("a" .. L, math.clamp(math.deg(math.atan2(-fall.Z, -fall.Y)), -84, 30), dt, 180, 12), 0, 0)
			end
		end)
	end)

	-- ───────── cape ─────────
	-- The colour of a piece of cloth: darker in the valleys of its folds and up under the mantle, clearest at the hem
	local function tones(name: string, from: Color3, count: number): (row: number, col: number, fold: number) -> string
		return function(row, _, fold)
			local k = math.clamp(math.round(fold * 8), -8, 8)
			local own = `{name}{row}_{k + 8}`
			if not s.colors[own] then
				local base = from:Lerp(INK, 0.3 * (1 - (row - 0.5) / count) ^ 1.3)
				s.colors[own] = if k < 0 then base:Lerp(INK, -0.045 * k) else base:Lerp(Color3.new(1, 1, 1), 0.009 * k)
			end
			return own
		end
	end
	local shoulder = hh - 0.06
	local reach = down + h.Y + trunk - 0.12 -- from the shoulders to the ground
	local length = reach * ({ 0.76, 0.8, 0.84, 0.87, 0.9, 0.92, 0.93, 0.94, 0.95, 0.96 })[math.clamp(rank, 1, 10)]
	local rows, cols = if fine == 3 then 14 elseif fine == 2 then 6 else 5, if fine == 3 then 17 elseif fine == 2 then 9 else 3
	local ropes = if fine == 3 then 5 elseif fine == 2 then 3 else 1
	local hem = c.X * (1.74 + math.min(rank, 7) * 0.06)
	local start = c.X * 1.04
	-- what is in its way: the legs, or the coat tails that hang behind them, and the arms
	local limbs: { { any } }, tails: { { any } } = {}, {}
	if fine >= 2 then
		for _, L in { "L", "R" } do
			if fine == 3 then
				table.insert(tails, { `Back{L}1`, wide * 1.04, first, 0.16 })
				table.insert(tails, { `Back{L}2`, wide * 1.2, long - first, 0.18 })
				table.insert(limbs, { "Fore" .. L, b.fore.Z / 2 + 0.16, b.fore.Y / 2 })
			else
				table.insert(limbs, { "Leg" .. L, b.leg.Z / 2 + 0.24, b.leg.Y / 2 })
				table.insert(limbs, { "Shin" .. L, b.shin.Z / 2 + 0.28, b.shin.Y / 2 })
			end
		end
	end
	-- how far down something else lies on it: no trim is needed there
	local hidden = if rank >= 6 then 1.5 else top - low + 0.1
	local cloth = s:cloth("Cape", "Chest", {
		top = { { -start / 2, shoulder, hd + 0.08 }, { 0, shoulder + 0.02, hd + 0.14 }, { start / 2, shoulder, hd + 0.08 } },
		long = length, wide = { start, hem }, rows = rows, cols = cols, ropes = ropes, knots = if fine == 3 then 8 elseif fine == 2 then 5 else 4,
		core = 1.3, full = { 1.03, 1.27 }, back = hd + 0.2, legs = limbs, boards = tails, color = tones("cape", cape, rows), weight = 54, drag = 2.8, firm = 22, pace = if fine == 3 then 120 else 60,
	})
	local cells = cloth.cells
	local rest = cloth.rest
	local cord = if rank >= 3 then 0.19 else 0.15
	for i, name in cloth.hem do
		local across = rest.hem[i] + 0.04
		s:box(name, { across, cord, 0.065 }, { 0, cord / 2 - 0.05, 0.005 }, "trim", quiet)
		if rank >= 7 then -- a burning line above it
			s:box(name, { across, 0.06, 0.075 }, { 0, cord + 0.03, 0.005 }, "glow", { mat = "neon", shadow = false })
		end
		if rank >= 6 and fine == 3 and i % 2 == 0 then -- the hem ends in points
			local wide = rest.hem[i] * 0.95
			s:wedge(name, { 0.05, 0.36, wide / 2 }, { -wide / 4, -0.2, 0 }, "cape", { rot = { 180, 90, 0 } })
			s:wedge(name, { 0.05, 0.36, wide / 2 }, { wide / 4, -0.2, 0 }, "cape", { rot = { 180, -90, 0 } })
		end
	end
	if fine >= 2 then -- a line down both sides
		for row = math.max(1, math.floor(hidden / length * rows)), rows do
			s:box(cloth.left[row], { 0.1, rest.left[row] * 1.04 + 0.02, 0.06 }, { 0.03, 0, 0.005 }, "trim", quiet)
			s:box(cloth.right[row], { 0.1, rest.right[row] * 1.04 + 0.02, 0.06 }, { -0.03, 0, 0.005 }, "trim", quiet)
		end
	end
	-- the mark of the clan between the shoulders, just below the mantle
	local middle = (cols + 1) / 2
	local tall = length / rows
	if fine >= 2 then
		local want = (if rank >= 6 then 2.24 else 1.78) * (0.5 + 0.5 * deep)
		local row = math.clamp(math.round(want / tall + 0.5), 1, rows)
		s:sew(cloth, row, middle, function(bone)
			Marks[o.sign or o.clan and clan.emblem or ""](s, bone, 0.62 * math.clamp(c.X / 1.6, 0.5, 1), fine, (row - 0.5) * tall - want)
		end)
	else
		s:box(cells[2][2], { 0.8 * deep, 0.8 * deep, 0.1 }, { 0, -0.1, 0.03 }, "trim", { rot = { 0, 0, 45 }, shadow = false })
	end
	if rank >= 5 and fine >= 2 then -- stars sewn along the hem, the whole sky from Night Sovereign on
		local sky = rank >= 8
		local many = (if sky then 30 else 12) * (if fine == 3 then 1 else 0.5)
		for n = 1, many do
			local r = rows - math.floor(Ease.rand(n * 1.7) ^ 1.5 * (if sky then rows - 2 else 3))
			local i = 1 + math.floor((n * 0.618034 % 1) * cols)
			local far = math.abs(r - 0.5 - (if rank >= 6 then 2.24 else 1.78) * (0.5 + 0.5 * deep) / tall) * tall
			if far > 1 or math.abs(rest.cells[r][i].X) > 0.95 then -- the mark stays clear
				local big = 0.05 + 0.09 * Ease.rand(n + 0.4) ^ 2
				local size = rest.size[r][i]
				s:box(cells[r][i], { big, big, 0.05 }, { (Ease.rand(n) - 0.5) * size.X * 0.5, (Ease.rand(n + 0.7) - 0.5) * size.Y * 0.7, 0.02 }, "glow", { rot = { 0, 0, 45 }, mat = "neon", shadow = false })
			end
		end
	end

	-- ───────── what lies on the cape: a second, shorter one, and the back of the mantle ─────────
	if fine >= 2 then
		local under = cloth
		if rank >= 6 then
			local many = if fine == 3 then 13 else 9
			local over = s:cloth("Over", "Chest", {
				top = { { -start / 2 - 0.06, shoulder - 0.06, hd + 0.16 }, { 0, shoulder - 0.04, hd + 0.24 }, { start / 2 + 0.06, shoulder - 0.06, hd + 0.16 } },
				long = 1.54 * deep, wide = { start + 0.12, start * 1.34 }, rows = if fine == 3 then 4 else 3, cols = many, ropes = 3, knots = 3, core = 0.5, full = { 1.02, 1.2 },
				back = hd + 0.3, over = under, gap = 0.14, color = tones("over", s.colors.fold:Lerp(s.colors.robe, 0.45), 4), weight = 56, drag = 2.6, pace = 60,
			})
			for i, name in over.hem do
				s:box(name, { over.rest.hem[i] + 0.035, 0.1, 0.06 }, { 0, 0.02, 0.005 }, "trim", quiet)
			end
			under = over
		end
		local side = hw + 0.38 * arms
		local mantle = s:cloth("Mantle", "Chest", {
			top = { { -side, hh + 0.1, hd + 0.1 }, { 0, top + 0.02, hd + 0.2 }, { side, hh + 0.1, hd + 0.1 } }, long = top - low + 0.4, wide = { side * 2.06, side * 2.16 },
			rows = 3, cols = if fine == 3 then 13 else 7, ropes = 3, knots = 2, cut = { 0.72, 1, 0.72 }, core = 0.3, full = { 1.01, 1.08 }, back = hd + 0.3, over = under, gap = 0.16,
			color = tones("mantle", cape:Lerp(Color3.new(1, 1, 1), 0.03), 3), weight = 60, drag = 2.2, pace = 60,
		})
		for i, name in mantle.hem do
			s:box(name, { mantle.rest.hem[i] + 0.03, 0.11, 0.06 }, { 0, 0.02, 0.005 }, "trim", quiet)
		end
	end
	if rank >= 9 and fine >= 2 then -- two ribbons that never come to rest
		s:mirror(function(side, L)
			local from = { side * (hw + 0.7 * arms), hh + 0.2 * neck, hd + 0.2 }
			local ribbon = s:cloth("Ribbon" .. L, "Chest", {
				top = { from, from, from }, long = 3.1, wide = { 0.14, 0.24 }, rows = if fine == 3 then 10 else 5, cols = 1, ropes = 1, knots = if fine == 3 then 6 else 3,
				back = hd + 0.7, color = "trim", weight = 22, drag = 2.4, pace = 60,
			})
			s:box(ribbon.hem[1], { 0.2, 0.2, 0.07 }, { 0, 0, 0 }, "glow", { rot = { 0, 0, 45 }, mat = "neon", shadow = false })
		end)
	end

	-- ───────── light around the highest ranks ─────────
	if rank >= 7 and fine >= 2 then
		local glow = s.colors.glow
		s:aura(function(d, t, cx)
			local count = if d.low then 2 elseif rank >= 10 then 9 else 5
			for i = 1, count do
				local x = (t * 0.45 + i / count) % 1
				local lane = cloth.hem[(i * 5 - 1) % cols + 1]
				local at = (cx.bone(lane) :: CFrame).Position
				local seed = math.floor(t * 0.45 + i / count) * 3.7 + i
				local drift = Vector3.new(math.sin(t * 1.3 + i) * 0.4, 0.2 + x * 2.6, math.cos(t * 1.1 + i * 2) * 0.4)
				local big = (0.09 + 0.09 * Ease.rand(seed)) * Ease.bump(x)
				d:box(CFrame.new(at + drift) * CFrame.Angles(t + i, t * 1.4 + i, 0), Vector3.new(big, big, big), glow, 0.9, "neon")
			end
			if rank >= 10 and not d.low then -- the hem dissolves into rising ink
				for i = 1, cols, if fine == 3 then 2 else 1 do
					local cf = cx.bone(cloth.hem[i]) :: CFrame
					for k = 1, 2 do
						local x = (t * 0.8 + i * 0.31 + k * 0.5) % 1
						local at = cf * Vector3.new(math.sin(i * 5 + k * 3) * 0.12, -0.1 + x * 0.9, 0.12 + 0.1 * x)
						local big = 0.34 * (1 - x) ^ 0.7
						d:ball(at, big, if k == 1 then INK else glow, 0.8 * math.sin(x * math.pi) ^ 0.5)
					end
				end
			end
		end)
	end
end
