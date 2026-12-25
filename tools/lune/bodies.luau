--!nocheck
-- Avatars of other shapes for previews and tests. Roblox lets the parts of a body be almost anything: a head from 0.5 to 3 studs,
-- arms from 0.15, a chest from 0.4. tall and slender are Roblox's own plain body stretched by its official numbers for both
-- (devforum 199611), slim is measured in a picture of the real game: a narrow body whose upper part reaches up the neck.
return function(env, Kit)
	local V3 = env.Vector3
	local function body(chest, hips, head, arm, fore, leg, shin, chin, arms)
		return {
			chest = V3.new(table.unpack(chest)), hips = V3.new(table.unpack(hips)), head = V3.new(table.unpack(head)), arm = V3.new(table.unpack(arm)),
			fore = V3.new(table.unpack(fore)), leg = V3.new(table.unpack(leg)), shin = V3.new(table.unpack(shin)), chin = chin, arms = arms,
		}
	end
	local Bodies = { order = { "plain", "slim", "slender", "tall", "small", "giant" } }
	Bodies.list = {
		plain = Kit.Avatar.plain,
		slim = body({ 1.25, 1.75, 0.75 }, { 1.1, 0.5, 0.66 }, { 0.78, 0.95, 0.82 }, { 0.36, 1.3, 0.44 }, { 0.32, 1.2, 0.4 }, { 0.5, 1.7, 0.55 }, { 0.42, 1.65, 0.5 }, 0.37, 0.3),
		slender = body({ 1.81, 1.93, 1.01 }, { 1.97, 0.4, 1.01 }, { 1.08, 1.13, 1.08 }, { 1, 1.41, 1 }, { 1, 1.27, 1 }, { 0.98, 1.71, 0.91 }, { 0.98, 1.55, 0.91 }, 0.96, 0.9),
		tall = body({ 2.07, 2.1, 1.14 }, { 2.07, 0.52, 1.14 }, { 1.13, 1.13, 1.13 }, { 1.13, 1.57, 1.13 }, { 1.13, 1.41, 1.13 }, { 1.02, 1.83, 1.02 }, { 1.02, 1.8, 1.02 }, 1.05, 1),
		small = body({ 1, 0.9, 0.6 }, { 0.95, 0.3, 0.55 }, { 1.3, 1.3, 1.3 }, { 0.4, 0.7, 0.4 }, { 0.4, 0.6, 0.4 }, { 0.45, 0.7, 0.45 }, { 0.45, 0.65, 0.45 }, 0.4, 0.42),
		giant = body({ 3.2, 2.6, 1.7 }, { 3, 0.7, 1.6 }, { 1.5, 1.6, 1.5 }, { 1.6, 1.9, 1.5 }, { 1.7, 1.7, 1.6 }, { 1.4, 2, 1.5 }, { 1.4, 1.9, 1.5 }, 1.2, 1.25),
	}

	-- from the soles to the top of the head
	function Bodies.height(b)
		return 0.25 + b.shin.Y * 0.96 + b.leg.Y * 0.673 + b.hips.Y + b.chest.Y / 2 + (b.chin or b.chest.Y / 2) + b.head.Y
	end

	-- A plain figure of this shape that stands still, with the bones a robe needs. The second value: how many shapes are its own
	function Bodies.figure(name, b) -- name: another one for every look, finished bodies are kept by it
		local s = Kit.Sheet.new("body " .. name)
		s:palette({ skin = "F2C79E", shirt = "D9D4E6", trousers = "33304A", hair = "B8432E", eye = "1B1830" })
		Kit.Avatar.bones(s, b)
		local up, c, h = Kit.Avatar.shoulder(b), b.chest, b.head
		local high = c.Y / 2 + up
		s:soft("Chest", { c.X, high, c.Z }, { 0, (up - c.Y / 2) / 2, 0 }, "shirt", 0.08)
		s:soft("Chest", { h.X * 0.45, c.Y * 0.4, h.Z * 0.45 }, { 0, c.Y * 0.3, 0 }, "skin", 0.05) -- the neck, inside the box of the chest
		s:soft("Hips", { b.hips.X, b.hips.Y, b.hips.Z }, { 0, 0, 0 }, "trousers", 0.05)
		s:soft("Head", { h.X, h.Y, h.Z }, { 0, 0, 0 }, "skin", 0.12)
		s:ball("Head", { h.X * 1.16, h.Y * 0.8, h.Z * 1.16 }, { 0, h.Y * 0.28, h.Z * 0.06 }, "hair")
		s:mirror(function(side, L)
			s:ball("Head", { h.X * 0.13, h.Y * 0.25, 0.08 }, { side * h.X * 0.22, h.Y * 0.05, -h.Z / 2 }, "eye", { shadow = false })
			s:soft("Arm" .. L, { b.arm.X, b.arm.Y, b.arm.Z }, { 0, 0, 0 }, "shirt", 0.05)
			s:soft("Fore" .. L, { b.fore.X, b.fore.Y, b.fore.Z }, { 0, 0, 0 }, "skin", 0.05)
			s:soft("Leg" .. L, { b.leg.X, b.leg.Y, b.leg.Z }, { 0, 0, 0 }, "trousers", 0.05)
			s:soft("Shin" .. L, { b.shin.X, b.shin.Y, b.shin.Z }, { 0, 0, 0 }, "trousers", 0.05)
		end)
		return s, #s.shapes
	end

	-- How far the robe on the chest reaches up the head, in parts of the head from the chin: in front of the face, and behind it.
	-- The eyes are at about a half. own: so many shapes at the start are the body itself
	function Bodies.cover(sheet, b, own)
		local chest, front, behind = sheet.index.Chest, -9, -9
		local chin = b.chin or b.chest.Y / 2
		for i, shape in sheet.shapes do
			if shape.bone == chest and i > (own or 0) then
				for corner = 0, 7 do
					local size = shape.size
					local p = shape.offset * V3.new((corner % 2 - 0.5) * size.X, (corner // 2 % 2 - 0.5) * size.Y, (corner // 4 - 0.5) * size.Z)
					local up = (p.Y - chin) / b.head.Y
					if p.Z > 0 then
						behind = math.max(behind, up)
					elseif p.Z < b.head.Z * -0.2 and math.abs(p.X) < b.head.X * 0.45 then
						front = math.max(front, up)
					end
				end
			end
		end
		return front, behind
	end
	return Bodies
end
