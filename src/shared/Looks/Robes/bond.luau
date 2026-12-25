--!strict
-- What the bond with a beast does to its player. It is worn over the robe and keeps all it had before:
--   1 Marked: ink climbs up the right arm and burns, two cuts over one eye       2 Half armour: the right arm in plates, half a mask, a horn
--   3 Full armour: both arms, the chest with a burning core, two horns, wings    4 United: a crown of horns, wide wings, a broken ring that turns
-- bond(s, { stage, fine, body, main, light, wing }): the bones of an avatar (Kit/Avatar) have to be there.
-- fine: 3 yourself, 2 near, 1 far away. main and light are the colours of the beast. wing: "skin" or "blade".
local Shared = script.Parent.Parent.Parent
local Avatar = require(Shared.Kit.Avatar)
local Ease = require(Shared.Kit.Ease)
local SheetModule = require(Shared.Kit.Sheet)

export type Wear = { stage: number, fine: number, body: Avatar.Body, main: Color3, light: Color3, wing: string? }
type Opts = SheetModule.Opts

local COAL, SHADE = Color3.fromHex("15101A"), Color3.fromHex("2C2433")

return function(s: SheetModule.Builder, o: Wear)
	local b, stage, fine = o.body, o.stage, o.fine
	s.colors.coal, s.colors.shade = COAL, SHADE:Lerp(o.main, 0.1)
	s.colors.edge, s.colors.hot = o.main, o.light
	local c, h, a, f = b.chest, b.hips, b.arm, b.fore
	local hw, hh, hd = c.X / 2, Avatar.shoulder(b), c.Z / 2
	local burn: Opts = { mat = "neon", shadow = false }
	local function lit(rot: { number }?): Opts
		return { rot = rot, mat = "neon", shadow = false }
	end

	-- a thorn: a thick blade from foot to tip. A cone would cost seven parts, this costs two
	local function thorn(bone: string, foot: Vector3, tip: Vector3, wide: number, color: string?)
		local way = tip - foot
		local flat = way:Cross(Vector3.zAxis) -- its broad side looks backwards, where the camera is, and a little to the side
		if flat.Magnitude < 0.35 * way.Magnitude then
			flat = way:Cross(Vector3.xAxis)
		end
		local across = CFrame.fromAxisAngle(way.Unit, 0.55) * (flat.Unit * (wide / 2))
		local p, q = foot - across, foot + across
		s:tri(bone, { p.X, p.Y, p.Z }, { q.X, q.Y, q.Z }, { tip.X, tip.Y, tip.Z }, wide * 0.4, color or "coal", { shadow = fine == 3 })
	end

	-- ───────── the arm ─────────
	-- ink that has run up the sleeve, with our own strokes burning in it
	local function marked(side: number, L: string)
		local fore = "Fore" .. L
		s:box(fore, { f.X + 0.36, f.Y * 0.44, f.Z + 0.4 }, { 0, f.Y * 0.16, 0.03 }, "coal")
		if fine == 1 then
			s:box(fore, { f.X + 0.42, 0.09, f.Z + 0.46 }, { 0, f.Y * 0.16, 0.03 }, "edge", burn)
			return
		end
		s:box(fore, { f.X + 0.4, 0.07, f.Z + 0.44 }, { 0, f.Y * 0.38, 0.03 }, "edge", lit({ 0, 0, side * 5 }))
		s:box(fore, { f.X + 0.4, 0.05, f.Z + 0.44 }, { 0, -f.Y * 0.03, 0.03 }, "edge", lit({ 0, 0, side * -4 }))
		for i = 1, 3 do -- on the outside of the sleeve, where the camera sees them
			local y, z = f.Y * (0.26 - 0.09 * i), (i - 2) * 0.27 + 0.03
			s:box(fore, { 0.07, 0.3 + 0.06 * (i % 2), 0.075 }, { side * (f.X / 2 + 0.19), y + 0.08, z }, "hot", lit({ (i - 2) * 26 + 14, 0, 0 }))
			s:box(fore, { 0.075, 0.1, 0.075 }, { side * (f.X / 2 + 0.19), y - 0.14, z + 0.08 }, "hot", lit({ 45, 0, 0 }))
			s:box(fore, { 0.075, 0.26, 0.07 }, { (i - 2) * 0.25, y + 0.08, f.Z / 2 + 0.24 }, "hot", lit({ 0, 0, (i - 2) * 24 - 12 }))
		end
		-- splashes that reach for the shoulder
		for i = 1, 3 do
			s:wedge("Arm" .. L, { 0.1, 0.5 + 0.2 * (i % 2), 0.26 }, { side * (a.X / 2 + 0.07), -a.Y * 0.3 + 0.06 * i, (i - 2) * 0.32 }, "coal", { rot = { 0, if i % 2 == 0 then 180 else 0, 0 }, shadow = false })
		end
	end
	-- plates from the shoulder to the claws
	local function armoured(side: number, L: string)
		local arm, fore, up = "Arm" .. L, "Fore" .. L, a.Y / 2
		local deep = a.Z + 0.54
		-- x, y from the shoulder, width, tilt: three plates like the scales of a beetle
		local plates = { { -0.04, 0.36, 0.86, -7 }, { 0.5, 0.17, 0.74, -36 }, { 0.8, -0.27, 0.74, -78 } }
		for i, p in plates do
			if fine >= 2 or i == 2 then
				local at = CFrame.new(side * p[1] * a.X, up + p[2], 0) * CFrame.Angles(0, 0, math.rad(side * p[4]))
				s:box(arm, { p[3], 0.22, deep - i * 0.06 }, nil, if i == 2 then "shade" else "coal")
				s.shapes[#s.shapes].offset = at
				if fine >= 2 then -- the lower edge burns
					s:box(arm, { 0.08, 0.24, deep - i * 0.06 + 0.03 }, nil, "edge", burn)
					s.shapes[#s.shapes].offset = at * CFrame.new(side * p[3] * 0.5, 0, 0)
				end
			end
		end
		local grow = if stage >= 4 then 1.35 else 1
		thorn(arm, Vector3.new(side * 0.1, up + 0.4, 0.05), Vector3.new(side * (0.1 + 0.62 * grow), up + 0.4 + 0.86 * grow, 0.16), 0.36)
		if fine == 3 then
			thorn(arm, Vector3.new(side * 0.52, up + 0.2, -0.3), Vector3.new(side * (0.52 + 0.56 * grow), up + 0.2 + 0.44 * grow, -0.42), 0.27)
			thorn(arm, Vector3.new(side * 0.52, up + 0.2, 0.36), Vector3.new(side * (0.52 + 0.56 * grow), up + 0.2 + 0.44 * grow, 0.62), 0.27)
			s:box(arm, { a.X + 0.26, a.Y * 0.36, a.Z + 0.28 }, { 0, -a.Y * 0.2, 0 }, "shade")
		end
		-- gauntlet
		s:box(fore, { f.X + 0.46, f.Y * 0.72, f.Z + 0.52 }, { 0, -0.03, 0.03 }, "coal")
		s:box(fore, { f.X + 0.56, 0.17, f.Z + 0.62 }, { 0, f.Y * 0.32, 0.03 }, if fine >= 2 then "shade" else "edge", if fine >= 2 then nil else burn)
		if fine >= 2 then
			s:box(fore, { f.X + 0.6, 0.055, f.Z + 0.66 }, { 0, f.Y * 0.32 - 0.1, 0.03 }, "edge", burn)
			s:box(fore, { 0.07, f.Y * 0.52, 0.1 }, { side * (f.X / 2 + 0.24), -0.08, 0.03 }, "hot", burn)
			s:box(fore, { 0.07, 0.3, 0.08 }, { side * (f.X / 2 + 0.24), -0.02, 0.2 }, "edge", lit({ 34, 0, 0 }))
			s:box(fore, { 0.07, 0.3, 0.08 }, { side * (f.X / 2 + 0.24), -0.02, -0.14 }, "edge", lit({ -34, 0, 0 }))
		end
		if fine == 3 then
			thorn(fore, Vector3.new(side * 0.1, f.Y * 0.24, f.Z / 2 + 0.2), Vector3.new(side * 0.16, f.Y * 0.24 + 0.5 * grow, f.Z / 2 + 0.2 + 0.62 * grow), 0.32) -- on the elbow
			for i = -1, 1 do
				thorn(fore, Vector3.new(i * 0.3, -f.Y / 2 - 0.2, -0.28), Vector3.new(i * 0.26, -f.Y / 2 - 0.68, -0.46), 0.2)
			end
			s:box(fore, { f.X + 0.1, 0.24, f.Z + 0.14 }, { 0, -f.Y / 2 - 0.12, 0 }, "shade")
		end
	end
	if stage == 1 then
		marked(1, "R")
	else
		armoured(1, "R")
		if stage >= 3 then
			armoured(-1, "L")
		elseif fine >= 2 then
			marked(-1, "L")
		end
	end

	-- ───────── the head ─────────
	local head = b.head
	local hx, hy, hz = head.X / 2, head.Y / 2, head.Z / 2
	local front = -hz - 0.05
	if stage == 1 then
		if fine >= 2 then -- two cuts over the right eye
			s:box("Head", { 0.075, hy * 0.98, 0.05 }, { hx * 0.5, hy * 0.06, front + 0.02 }, "edge", lit({ 0, 0, -9 }))
			s:box("Head", { 0.06, hy * 0.5, 0.05 }, { hx * 0.72, -hy * 0.14, front + 0.05 }, "hot", lit({ 0, 0, -15 }))
		end
	else -- half a mask with a burning slit
		s:box("Head", { hx * 0.94, hy * 0.92, 0.1 }, { hx * 0.55, hy * 0.12, front }, "coal", { rot = { 0, -7, 0 } })
		if fine >= 2 then
			s:tri("Head", { hx * 0.12, -hy * 0.3, front - 0.02 }, { hx * 1.0, -hy * 0.3, front + 0.06 }, { hx * 0.86, -hy * 0.86, front + 0.06 }, 0.09, "coal")
		end
		s:box("Head", { hx * 0.58, 0.085, 0.05 }, { hx * 0.52, hy * 0.05, front - 0.07 }, "hot", lit({ 0, -7, 15 }))
		if fine >= 2 then
			s:box("Head", { 0.05, hy * 0.5, 0.05 }, { hx * 0.8, -hy * 0.36, front - 0.03 }, "edge", lit({ 0, -7, -12 }))
		end
	end
	local function horn(side: number, scale: number, from: number, out: number)
		local shades = { "coal", "coal", "shade", "edge" }
		s:curve("Head", {
			{ side * hx * from, hy * 0.62, -0.12, 0.3 * scale }, { side * (hx * from + 0.3 * out), hy * 0.86 + 0.16 * scale, -0.06, 0.25 * scale },
			{ side * (hx * from + 0.42 * out), hy * 0.9 + 0.56 * scale, 0.16, 0.16 * scale }, { side * (hx * from + 0.24 * out), hy * 0.9 + 0.98 * scale, 0.1, 0.04 },
		}, if fine == 3 then 8 elseif fine == 2 then 4 else 3, shades, { shadow = fine == 3 })
	end
	if stage >= 2 then
		horn(1, if stage >= 4 then 1.3 else 1, 0.74, 1)
	end
	if stage >= 3 then
		horn(-1, if stage >= 4 then 1.3 else 1, 0.74, 1)
	end
	if stage >= 4 and fine >= 2 then -- two more make a crown
		horn(1, 0.72, 0.3, 0.45)
		horn(-1, 0.72, 0.3, 0.45)
	end

	-- ───────── the chest ─────────
	if stage >= 2 and fine >= 2 then
		local z = -hd - 0.24
		local function plate(side: number)
			s:tri("Chest", { side * 0.2, hh * 0.86, z - 0.04 }, { side * (hw + 0.12), hh * 0.8, z + 0.1 }, { side * 0.24, -hh * 0.42, z - 0.04 }, 0.13, "coal")
			s:tri("Chest", { side * (hw + 0.12), hh * 0.8, z + 0.1 }, { side * 0.24, -hh * 0.42, z - 0.04 }, { side * (hw + 0.06), -hh * 0.12, z + 0.1 }, 0.13, "shade")
			for i = 1, 2 do
				s:box("Chest", { hw * 0.62, 0.06, 0.06 }, { side * hw * 0.62, hh * (0.24 - 0.36 * i), z - 0.09 + 0.03 * i }, "edge", lit({ 0, side * -8, side * (18 + 6 * i) }))
			end
		end
		plate(1)
		if stage >= 3 then
			plate(-1)
			local at = { 0, -hh * 0.02, z - 0.1 }
			s:box("Chest", { 0.6, 0.6, 0.12 }, at, "coal", { rot = { 0, 0, 45 } })
			s:box("Chest", { 0.34, 0.34, 0.16 }, at, "hot", lit({ 0, 0, 45 }))
			s:box("Chest", { 0.07, 0.62, 0.08 }, { 0, -hh * 0.62, z }, "edge", burn)
			s:mirror(function(side) -- plates over the hips
				s:box("Hips", { 0.13, 0.78, h.Z * 0.78 }, { side * (h.X / 2 + 0.34), -0.26, 0 }, "coal", { rot = { 0, 0, side * 13 } })
				s:box("Hips", { 0.15, 0.06, h.Z * 0.8 }, { side * (h.X / 2 + 0.43), -0.62, 0 }, "edge", lit({ 0, 0, side * 13 }))
			end)
		end
	end

	-- ───────── wings ─────────
	if stage >= 3 then
		local size = if stage >= 4 then 4.1 else 2.9
		local blade = o.wing == "blade"
		s:mirror(function(side, L)
			local wing, tip = "Wing" .. L, "Tip" .. L
			local wx, wy = 0.42 * size, 0.36 * size -- the wrist
			s:bone(wing, "Chest", { side * 0.34, hh * 0.5, hd + 0.42 })
			s:bone(tip, wing, { side * wx, wy, 0.04 })
			local function at(x: number, y: number, z: number): { number } -- in parts of the size, from the root
				return { side * x * size, y * size, z }
			end
			local function out(x: number, y: number, z: number): { number } -- the same place, from the wrist
				return { side * (x * size - wx), y * size - wy, z - 0.04 }
			end
			if fine == 1 then
				s:tri(wing, at(0, 0, 0), at(0.42, 0.36, 0), at(0.5, -0.34, 0.1), 0.06, "coal", { shadow = false })
				s:tri(tip, out(0.42, 0.36, 0), out(1, 0.6, 0.06), out(0.8, -0.1, 0.12), 0.06, "coal", { shadow = false })
				return
			end
			local thin: Opts = { shadow = false }
			if blade then -- long blades, one over the other
				local inner, outer = if fine == 3 then 4 else 3, if fine == 3 then 5 else 4
				for i = 1, inner do
					local x = i / inner
					local foot = at(0.09 + 0.26 * x, 0.08 + 0.22 * x, 0.03 * i)
					local way = math.rad(-104 + 34 * x)
					local long = size * (0.34 + 0.24 * x)
					local point = { foot[1] + side * math.cos(way) * long, foot[2] + math.sin(way) * long, foot[3] + 0.1 }
					local wide = size * 0.3 / inner
					s:tri(wing, { foot[1] - side * wide, foot[2] - wide * 0.4, foot[3] }, { foot[1] + side * wide, foot[2] + wide, foot[3] }, point, 0.05, if i % 2 == 0 then "shade" else "coal", thin)
				end
				for i = 1, outer do
					local x = (i - 1) / (outer - 1)
					local foot = out(0.42 + 0.3 * x, 0.36 + 0.13 * x, 0.03 * i)
					local way = math.rad(-66 + 92 * x)
					local long = size * (0.6 - 0.06 * x)
					local point = { foot[1] + side * math.cos(way) * long, foot[2] + math.sin(way) * long, foot[3] + 0.1 }
					local wide = size * 0.35 / outer
					local nx, ny = -math.sin(way) * wide, math.cos(way) * wide
					s:tri(tip, { foot[1] - side * nx, foot[2] - ny, foot[3] }, { foot[1] + side * nx, foot[2] + ny, foot[3] }, point, 0.05, if i % 2 == 0 then "shade" else "coal", thin)
					if fine == 3 then -- the quill
						s:tube(tip, { { foot[1], foot[2], foot[3] + 0.05 }, { foot[1] + (point[1] - foot[1]) * 0.86, foot[2] + (point[2] - foot[2]) * 0.86, point[3] + 0.02 } }, 0.05, 0.02, "edge", burn)
					end
				end
			else -- skin between long fingers, torn at the edge
				s:tri(wing, at(0, 0.02, 0), at(0.42, 0.36, 0), at(0.4, -0.3, 0.1), 0.05, "shade", thin)
				s:tri(wing, at(0, 0.02, 0), at(0.4, -0.3, 0.1), at(0.06, -0.36, 0.06), 0.05, "coal", thin)
				s:tri(tip, out(0.42, 0.36, 0), out(0.4, -0.3, 0.1), out(0.74, -0.32, 0.14), 0.05, "coal", thin)
				s:tri(tip, out(0.42, 0.36, 0), out(0.7, -0.14, 0.12), out(1.02, 0.06, 0.12), 0.05, "shade", thin)
				s:tri(tip, out(0.42, 0.36, 0), out(0.94, 0.2, 0.1), out(1.06, 0.6, 0.06), 0.05, "coal", thin)
				if fine == 3 then
					s:tube(tip, { out(0.42, 0.36, 0.02), out(0.74, -0.32, 0.16) }, 0.1, 0.03, "coal")
					s:tube(tip, { out(0.42, 0.36, 0.02), out(1.02, 0.06, 0.14) }, 0.1, 0.03, "coal")
				end
			end
			-- the arm of the wing, its upper edge burns
			s:tube(wing, { at(0, 0, 0), at(0.16, 0.27, 0), at(0.42, 0.36, 0) }, 0.26, 0.18, "coal")
			s:tube(tip, { out(0.42, 0.36, 0), out(0.76, 0.54, 0), out(1.06, 0.6, 0.06) }, 0.17, 0.04, "coal")
			s:tube(wing, { at(0.02, 0.05, 0.02), at(0.16, 0.31, 0.02), at(0.42, 0.395, 0.02) }, 0.08, 0.07, "edge", burn)
			s:tube(tip, { out(0.42, 0.395, 0.02), out(0.76, 0.565, 0.02), out(1.06, 0.605, 0.07) }, 0.07, 0.03, "edge", burn)
			if fine == 2 then
				return
			end
			local claw = out(0.43, 0.38, 0)
			thorn(tip, Vector3.new(claw[1], claw[2], claw[3]), Vector3.new(claw[1] + side * 0.12, claw[2] + 0.17 * size, claw[3] - 0.16), 0.2)
		end)
		s:drive(function(pose, turn, dt)
			local chest = pose:bone("Chest") :: CFrame
			local drift = chest:VectorToObjectSpace(pose.drift)
			local run, fall = math.clamp(-drift.Z / 20, 0, 1), math.clamp(math.abs(drift.Y) / 14, 0, 1)
			local open = pose:chase("wings", 1 - 0.3 * run + 0.9 * fall, dt, 60, 9) -- a spell throws them open, see Marks.blow
			local beat = math.sin(pose.clock * (1.7 + 7 * fall)) * (2.5 + 20 * fall)
			local fold = 58 - 26 * open - (if stage >= 4 then 6 else 0)
			s:mirror(function(side, L)
				turn("Wing" .. L, -14 * run, -side * fold, side * (beat - 7 + 9 * open))
				turn("Tip" .. L, 0, -side * (34 - 20 * open), side * (beat * 1.3 - 10 + 8 * open))
			end)
		end)
	end

	-- ───────── the broken ring behind the head ─────────
	if stage >= 4 and fine >= 2 then
		local r = 1.32
		s:bone("Ring", "Chest", { 0, hh + 0.78, hd + 0.66 })
		local n = if fine == 3 then 15 else 9
		for i = 1, n do
			if i % 5 ~= 0 then
				local at = CFrame.Angles(0, 0, i / n * 2 * math.pi) * CFrame.new(0, r, 0)
				s:box("Ring", { r * 2 * math.pi / n * 0.86, 0.09, 0.05 }, nil, if i % 5 == 3 then "hot" else "edge", burn)
				s.shapes[#s.shapes].offset = at
			end
		end
		for i = 1, 3 do -- thorns where it is broken
			local out = CFrame.Angles(0, 0, i / 3 * 2 * math.pi)
			thorn("Ring", out * Vector3.new(0, r - 0.12, 0), out * Vector3.new(0.1, r + 0.5, 0), 0.26)
		end
		s:drive(function(pose, turn)
			turn("Ring", 0, 0, pose.clock * 16)
		end)
	end

	-- ───────── ink that comes off ─────────
	if fine >= 2 then
		local main, light = o.main, o.light
		s:aura(function(d, t, cx)
			local many = if d.low then 1 elseif stage >= 3 then 7 elseif stage == 2 then 4 else 2
			for i = 1, many do
				local x = (t * 0.55 + i / many) % 1
				local seed = math.floor(t * 0.55 + i / many) * 5.3 + i
				local bone = if stage >= 3 and i % 2 == 0 then "ArmL" elseif i % 3 == 0 then "Chest" else "ArmR"
				local cf = cx.bone(bone) :: CFrame
				local at = cf.Position + Vector3.new((Ease.rand(seed) - 0.5) * 1.1, 0.3 + x * 2.1, (Ease.rand(seed + 0.5) - 0.5) * 1.1)
				local big = (0.12 + 0.12 * Ease.rand(seed + 0.7)) * Ease.bump(x)
				d:box(CFrame.new(at) * CFrame.Angles(t * 2 + i, t + i, 0), Vector3.new(big, big, big), if i % 3 == 1 then light elseif i % 3 == 2 then COAL else main, 0.95, if i % 3 == 2 then "smooth" else "neon")
			end
		end)
	end
end
