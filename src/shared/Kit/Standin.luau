--!strict
-- A plain player figure with a cloak, for previews only. The game uses the player's own avatar.
local Sheet = require(script.Parent.Sheet)

return function(accent: Color3)
	local s = Sheet.new("standin")
	s:palette({ skin = "F2C79E", shirt = "2B2740", dark = "1B1830", cloak = "3A2F73", hair = "3A2A22" })
	s.colors.accent = accent
	s:bone("Hips", "Root", { 0, 2, 0 })
	s:bone("Chest", "Hips", { 0, 1, 0 })
	s:bone("Head", "Chest", { 0, 1.05, 0 })
	s:soft("Chest", { 1.9, 1.9, 0.95 }, { 0, 0, 0 }, "shirt")
	s:soft("Head", { 1.2, 1.2, 1.2 }, { 0, 0.6, 0 }, "skin", 0.16)
	s:ball("Head", { 1.5, 1.1, 1.5 }, { 0, 0.95, 0.06 }, "hair")
	s:ball("Head", { 1.4, 1.3, 0.8 }, { 0, 0.66, 0.42 }, "hair")
	s:mirror(function(side, L)
		s:ball("Head", { 0.14, 0.3, 0.1 }, { side * 0.26, 0.62, -0.61 }, "dark", { shadow = false })
		s:bone("Arm" .. L, "Chest", { side * 1.32, 0.7, 0 })
		s:soft("Arm" .. L, { 0.82, 1.8, 0.86 }, { 0, -0.62, 0 }, "shirt")
		s:soft("Arm" .. L, { 0.78, 0.5, 0.8 }, { 0, -1.42, 0 }, "skin")
		s:bone("Leg" .. L, "Hips", { side * 0.48, 0, 0 })
		s:soft("Leg" .. L, { 0.9, 2, 0.9 }, { 0, -1, 0 }, "dark")
	end)
	s:cyl("Chest", 1.5, 0.3, { 0, 1, 0 }, "cloak")
	local cloak = s:chain("Cloak", "Chest", 3, { 0, 0.92, 0.56 }, { 0, -0.92, 0 }, { 8, 0, 0 })
	for i, b in cloak do
		s:box(b, { 2 + i * 0.22, 1.02, 0.12 }, { 0, -0.46, 0 }, "cloak")
	end
	s:box("Cloak3", { 2.7, 0.12, 0.16 }, { 0, -0.94, 0 }, "accent")
	s:box("Cloak1", { 0.7, 0.7, 0.05 }, { 0, -0.7, 0.08 }, "accent", { rot = { 0, 0, 45 } })
	s:sway(cloak, { stiff = 60, damp = 8, lift = 50, wind = 6 })
	s:clip("idle", { length = 2.4, loop = true, waves = { { "Chest", "y", 0.05, 2.4 }, { "ArmL", "rx", 4, 2.4 }, { "ArmR", "rx", 4, 2.4, 0.4 } } })
	s:clip("walk", { length = 0.6, loop = true, waves = {
		{ "Hips", "y", 0.14, 0.3 }, { "Chest", "ry", 7, 0.6 }, { "Chest", "rx", -6, 100, 0.25 }, { "LegL", "rx", 38, 0.6 }, { "LegR", "rx", 38, 0.6, 0.5 }, { "ArmL", "rx", 32, 0.6, 0.5 }, { "ArmR", "rx", 32, 0.6 },
	} })
	s:clip("cast", { length = 0.7, hit = 0.18, keys = { ArmR = { { 0, 0, 0, 0 }, { 0.12, -40, 0, 0 }, { 0.2, 95, 0, 0, e = "in" }, { 0.45, 92, 0, 0 }, { 0.7, 0, 0, 0 } }, Chest = { { 0, 0, 0, 0 }, { 0.12, 0, -16, 0 }, { 0.2, -4, 14, 0, e = "in" }, { 0.7, 0, 0, 0 } } } })
	return s:finish()
end
