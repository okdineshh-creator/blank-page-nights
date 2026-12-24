--!strict
-- War Post: a stone pillar in iron bands with a scarred shield on it. The first thing every beast learns to hate.
local Kit = require(script.Parent.Parent.Parent.Kit)

local DUST = Color3.fromHex("B8B0A6")

return function(s: Kit.Builder)
	s:palette({
		stone = "6E6A74", stoneTop = "8F8B94", stoneDeep = "4B4853", iron = "2F2D38", ironTop = "5A5866", wood = "5B3F30", red = "8E2F32", redTop = "B4474A",
		gold = "D2A046", rope = "C2A878",
	})
	s:cyl("Root", 4.2, 0.7, { 0, 0.35, 0 }, "stoneDeep", { mat = "stone" })
	s:cyl("Root", 3.5, 0.5, { 0, 0.9, 0 }, "stone", { mat = "stone", d = 2 })
	s:bone("Post", "Root", { 0, 1, 0 })
	s:soft("Post", { 1.9, 8, 1.9 }, { 0, 4, 0 }, "stone", 0.45, { mat = "stone" })
	for i, y in { 0.7, 3.1, 6.9 } do
		s:box("Post", { 2.2, 0.5, 2.2 }, { 0, y, 0 }, "iron", { mat = "metal", d = if i == 1 then 2 else 1 })
		s:box("Post", { 2.3, 0.12, 2.3 }, { 0, y + 0.3, 0 }, "ironTop", { mat = "metal", d = 3 })
	end
	s:soft("Post", { 2.5, 0.8, 2.5 }, { 0, 8.3, 0 }, "stoneTop", 0.2, { mat = "stone" })
	s:cone("Post", 0.85, 1.6, { 0, 8.7, 0 }, "iron", { mat = "metal" })
	-- crossbar with padded arms, so it reads as an enemy
	s:cyl("Post", 0.75, 6.2, { 0, 5.9, 0 }, "wood", { mat = "wood", rot = { 0, 0, 90 } })
	s:mirror(function(side)
		s:cyl("Post", 1.15, 1.7, { side * 2.4, 5.9, 0 }, "rope", { rot = { 0, 0, 90 } })
		for i = 0, 2 do
			s:cyl("Post", 1.22, 0.16, { side * (1.85 + i * 0.55), 5.9, 0 }, "wood", { mat = "wood", rot = { 0, 0, 90 }, d = 3 })
		end
		s:cone("Post", 0.4, 0.8, { side * 3.2, 5.9, 0 }, "iron", { rot = { 0, 0, side * -90 }, mat = "metal", d = 2 })
	end)
	-- the shield takes the blows
	s:bone("Shield", "Post", { 0, 4.7, -1.25 })
	s:cyl("Shield", 3.9, 0.36, { 0, 0, 0 }, "iron", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Shield", 3.4, 0.4, { 0, 0, -0.06 }, "red", { mat = "cloth", rot = { 90, 0, 0 } })
	s:cyl("Shield", 2.3, 0.44, { 0, 0, -0.1 }, "gold", { rot = { 90, 0, 0 }, mat = "metal", d = 2 })
	s:cyl("Shield", 1.9, 0.48, { 0, 0, -0.12 }, "redTop", { mat = "cloth", rot = { 90, 0, 0 }, d = 2 })
	s:ball("Shield", { 1.15, 1.15, 0.7 }, { 0, 0, -0.35 }, "gold", { mat = "metal" })
	for i, cut in { { -0.8, 0.7, 34 }, { 0.75, 0.35, -28 }, { 0.2, -1.0, 18 } } do
		s:box("Shield", { 0.12, 1.15, 0.1 }, { cut[1], cut[2], -0.3 }, "iron", { mat = "metal", rot = { 0, 0, cut[3] }, d = i })
	end
	s:socket("Hand", "Shield", { 0, 0, -0.5 })

	s:clip("idle", { length = 4, loop = true, waves = { { "Shield", "rz", 0.8, 4 } } })
	s:clip("hit", {
		length = 0.6,
		keys = {
			Post = { { 0, 0, 0, 0 }, { 0.05, 7, 0, 0, e = "out" }, { 0.2, -4, 0, 0 }, { 0.36, 2, 0, 0 }, { 0.6, 0, 0, 0 } },
			Shield = { { 0, 0, 0, 0 }, { 0.05, 0, 9, 14, z = 0.2, e = "out" }, { 0.24, 0, -5, -8 }, { 0.42, 0, 2, 4 }, { 0.6, 0, 0, 0 } },
		},
	})
	s:clip("big", {
		length = 1.2,
		keys = {
			Post = { { 0, 0, 0, 0 }, { 0.07, 21, 0, 0, e = "out" }, { 0.3, -12, 0, 3 }, { 0.54, 7, 0, -2 }, { 0.8, -3, 0, 0 }, { 1.2, 0, 0, 0 } },
			Shield = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 200, z = -0.3, e = "out" }, { 0.95, 0, 0, 360, e = "out" }, { 1.2, 0, 0, 360 } },
		},
	})
	s:clip("appear", { length = 0.8, keys = { Post = { { 0, 0, 0, 0, y = -9 }, { 0.45, 0, 0, 0, y = 0.4, e = "out" }, { 0.6, 0, 0, 0 } } } })

	s:aura(function(d, _, c)
		local at: CFrame = c.bone("Shield") * CFrame.new(0, 0, -0.6)
		local small: number? = c.clip("hit")
		if small then
			d:sparks(at, small, { n = 5, seed = 2, color = DUST, speed = 12, gravity = 40, size = 0.26, life = 0.5, kind = "box", mat = "smooth" })
		end
		local big: number? = c.clip("big")
		if big then
			d:sparks(at, big, { n = 14, seed = 6, color = DUST, speed = 20, gravity = 42, size = 0.4, life = 0.8, kind = "box", mat = "smooth" })
		end
	end)
end
