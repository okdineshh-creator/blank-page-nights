--!strict
-- A plain player figure, for previews only. The game uses the player's own avatar. It has the joints of a real one, so it can
-- wear the robe: Standin(accent, { clan = "saltHerons", rank = 1 }). Without the second value it wears that of a rookie.
-- bond = { stage = 3, main = ..., light = ..., wing = "skin" } adds what the bond with a beast does to its player.
local Avatar = require(script.Parent.Avatar)
local Sheet = require(script.Parent.Sheet)

type Bond = { stage: number, main: Color3, light: Color3, wing: string? }

return function(accent: Color3, wears: { clan: string?, rank: number?, fine: number?, bare: boolean?, bond: Bond? }?)
	local clan, rank, fine = wears and wears.clan or "lanternMoths", wears and wears.rank or 1, wears and wears.fine or 3
	local s = Sheet.new(`standin {clan} {rank} {fine} {if wears and wears.bond then wears.bond.stage else 0}`)
	local b = Avatar.plain
	s:palette({ skin = "F2C79E", shirt = "D9D4E6", trousers = "33304A", shoe = "1B1830", hair = "3A2A22", eye = "1B1830" })
	s.colors.accent = accent
	s:bone("Hips", "Root", { 0, 2.2, 0 })
	s:bone("Waist", "Hips", { 0, 0.2, 0 })
	s:bone("Chest", "Waist", { 0, 0.8, 0 })
	s:bone("Neck", "Chest", { 0, 0.8, 0 })
	s:bone("Head", "Neck", { 0, 0.6, 0 })
	s:soft("Hips", { 2, 0.5, 1 }, { 0, 0, 0 }, "trousers", 0.08)
	s:soft("Chest", { 2, 1.6, 1 }, { 0, 0, 0 }, "shirt", 0.12)
	s:box("Chest", { 0.5, 0.5, 0.05 }, { 0, 0.1, -0.51 }, "accent", { rot = { 0, 0, 45 } })
	s:soft("Head", { 1.2, 1.2, 1.2 }, { 0, 0, 0 }, "skin", 0.16)
	s:ball("Head", { 1.46, 1.1, 1.46 }, { 0, 0.36, 0.06 }, "hair")
	s:ball("Head", { 1.36, 1.24, 0.8 }, { 0, 0.08, 0.4 }, "hair")
	for i = -2, 2 do
		s:ball("Head", { 0.4, 0.5, 0.3 }, { i * 0.27, 0.42 - math.abs(i) * 0.05, -0.56 + math.abs(i) * 0.05 }, "hair", { rot = { 0, 0, i * 14 } })
	end
	s:mirror(function(side, L)
		s:ball("Head", { 0.15, 0.3, 0.1 }, { side * 0.26, -0.02, -0.6 }, "eye", { shadow = false })
		s:bone("Shoulder" .. L, "Chest", { side * 1, 0.563, 0 })
		s:bone("Arm" .. L, "Shoulder" .. L, { side * 0.5, -0.394, 0 })
		s:bone("Elbow" .. L, "Arm" .. L, { 0, -0.334, 0 })
		s:bone("Fore" .. L, "Elbow" .. L, { 0, -0.259, 0 })
		s:soft("Arm" .. L, { b.arm.X, b.arm.Y, b.arm.Z }, { 0, 0, 0 }, "shirt", 0.1)
		s:soft("Fore" .. L, { b.fore.X, b.fore.Y, b.fore.Z }, { 0, 0, 0 }, "skin", 0.1)
		s:soft("Fore" .. L, { 1, 0.3, 1 }, { 0, -0.62, 0 }, "skin", 0.08)
		s:bone("Hip" .. L, "Hips", { side * 0.5, -0.2, 0 })
		s:bone("Leg" .. L, "Hip" .. L, { 0, -0.42, 0 })
		s:bone("Knee" .. L, "Leg" .. L, { 0, -0.4, 0 })
		s:bone("Shin" .. L, "Knee" .. L, { 0, -0.38, 0 })
		s:soft("Leg" .. L, { b.leg.X - 0.04, b.leg.Y, b.leg.Z - 0.04 }, { 0, 0, 0 }, "trousers", 0.1)
		s:soft("Shin" .. L, { b.shin.X - 0.06, b.shin.Y, b.shin.Z - 0.06 }, { 0, 0, 0 }, "trousers", 0.1)
		s:soft("Shin" .. L, { 1, 0.36, 1.06 }, { 0, -0.62, -0.02 }, "shoe", 0.08)
	end)
	s:socket("Hand", "ForeR", { 0, -0.7, 0 })
	s:clip("idle", { length = 2.6, loop = true, waves = {
		{ "Waist", "rx", 1.4, 2.6 }, { "ShoulderL", "rz", 2.4, 2.6, 0.5 }, { "ShoulderR", "rz", 2.4, 2.6 }, { "ShoulderL", "rx", 3, 2.6 }, { "ShoulderR", "rx", 3, 2.6, 0.4 }, { "Neck", "ry", 7, 5.2 },
	}, keys = { ElbowL = { { 0, 10, 0, 0 } }, ElbowR = { { 0, 10, 0, 0 } }, ShoulderL = { { 0, 0, 0, -5 } }, ShoulderR = { { 0, 0, 0, 5 } } } })
	s:clip("walk", { length = 0.62, loop = true, waves = {
		{ "Hips", "y", 0.12, 0.31, 0.1 }, { "Hips", "ry", 5, 0.62 }, { "Waist", "ry", -11, 0.62 }, { "HipL", "rx", 44, 0.62 }, { "HipR", "rx", 44, 0.62, 0.5 },
		{ "KneeL", "rx", 34, 0.62, 0.72 }, { "KneeR", "rx", 34, 0.62, 0.22 }, { "ShoulderL", "rx", 44, 0.62, 0.5 }, { "ShoulderR", "rx", 44, 0.62 },
	}, keys = {
		Waist = { { 0, -9, 0, 0 } }, HipL = { { 0, 12, 0, 0 } }, HipR = { { 0, 12, 0, 0 } }, KneeL = { { 0, -40, 0, 0 } }, KneeR = { { 0, -40, 0, 0 } },
		ElbowL = { { 0, 62, 0, 0 } }, ElbowR = { { 0, 62, 0, 0 } }, ShoulderL = { { 0, 0, 0, -6 } }, ShoulderR = { { 0, 0, 0, 6 } }, Neck = { { 0, 7, 0, 0 } },
	} })
	s:clip("jump", { length = 0.5, loop = true, keys = {
		ShoulderL = { { 0, 40, 0, -34 } }, ShoulderR = { { 0, 40, 0, 34 } }, ElbowL = { { 0, 34, 0, 0 } }, ElbowR = { { 0, 34, 0, 0 } }, Waist = { { 0, -5, 0, 0 } },
		HipL = { { 0, 34, 0, 0 } }, HipR = { { 0, -10, 0, 0 } }, KneeL = { { 0, -58, 0, 0 } }, KneeR = { { 0, -34, 0, 0 } },
	} })
	s:clip("cast", { length = 0.7, hit = 0.18, keys = {
		ShoulderR = { { 0, 0, 0, 5 }, { 0.12, -40, 0, 8 }, { 0.2, 98, 0, 4, e = "in" }, { 0.45, 94, 0, 4 }, { 0.7, 0, 0, 5 } }, ElbowR = { { 0, 10, 0, 0 }, { 0.12, 60, 0, 0 }, { 0.2, 4, 0, 0 }, { 0.5, 4, 0, 0 }, { 0.7, 10, 0, 0 } },
		Waist = { { 0, 0, 0, 0 }, { 0.12, 3, -18, 0 }, { 0.2, -7, 16, 0, e = "in" }, { 0.45, -6, 14, 0 }, { 0.7, 0, 0, 0 } }, HipL = { { 0, 0, 0, 0 }, { 0.2, 16, 0, 0 }, { 0.5, 15, 0, 0 }, { 0.7, 0, 0, 0 } }, HipR = { { 0, 0, 0, 0 }, { 0.2, -20, 0, 0 }, { 0.5, -18, 0, 0 }, { 0.7, 0, 0, 0 } },
	} })
	s:clip("call", { length = 1.3, hit = 0.4, keys = {
		ShoulderR = { { 0, 0, 0, 5 }, { 0.3, 165, 0, 26 }, { 0.9, 162, 0, 26 }, { 1.3, 0, 0, 5 } }, ShoulderL = { { 0, 0, 0, -5 }, { 0.3, 165, 0, -26 }, { 0.9, 162, 0, -26 }, { 1.3, 0, 0, -5 } },
		Waist = { { 0, 0, 0, 0 }, { 0.3, 12, 0, 0 }, { 0.9, 11, 0, 0 }, { 1.3, 0, 0, 0 } },
	} })
	local looks = script.Parent.Parent:FindFirstChild("Looks")
	local robes = looks and looks:FindFirstChild("Robes")
	local robe, marks = robes and robes:FindFirstChild("robe"), robes and robes:FindFirstChild("bond")
	if robe and not (wears and wears.bare) then
		(require :: any)(robe)(s, { clan = clan, rank = rank, fine = fine, body = b })
	end
	local bond = wears and wears.bond
	if marks and bond then
		(require :: any)(marks)(s, { stage = bond.stage, main = bond.main, light = bond.light, wing = bond.wing, fine = fine, body = b })
	end
	return s:finish()
end
