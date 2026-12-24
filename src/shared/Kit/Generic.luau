--!strict
-- The body anything gets while it has no look file of its own: a hooded page guard, a masked giant, a round little
-- beast or a plain book, in the colours of its magic. So nothing in the game is ever invisible or a bare block.
local SheetModule = require(script.Parent.Sheet)
local Content = require(script.Parent.Parent.Content)

type Builder = SheetModule.Builder

local Generic = {}

local function hexOf(c: Color3): string
	return c:ToHex()
end

local function palette(s: Builder, element: string)
	local e = Content.element[element] or Content.element.ink
	s:palette({
		cloth = hexOf(e.deep:Lerp(Color3.fromHex("2A2536"), 0.45)), dark = "2A2536", trim = hexOf(e.main), light = hexOf(e.light),
		gold = "E2B04A", page = "FBF8F0", old = "D9C7A0", skin = "F0C9A0", glow = hexOf(e.glow or e.light),
	})
end

-- keys for a swing of the right arm and the whole body behind it
local function swing(length: number, hit: number, up: number, down: number, turn: number): any
	local wind = hit - 0.13
	return {
		length = length, hit = hit,
		keys = {
			ArmR = { { 0, 0, 0, 0 }, { wind, up, 0, 18, e = "back" }, { hit, down, 0, -6, e = "in" }, { hit + 0.12, down - 14, 0, -6, e = "out" }, { length, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { wind, -30, 0, -26, e = "out" }, { hit, 46, 0, -10, e = "in" }, { length, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { wind, 14, turn, 0, e = "out" }, { hit, -26, -turn, 0, e = "in" }, { hit + 0.14, -30, -turn, 0, e = "out" }, { length, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { wind, 0, 0, 0, y = -0.25, z = 0.35, e = "out" }, { hit, 0, 0, 0, y = -0.1, z = -0.8, e = "in" }, { length, 0, 0, 0 } },
		},
		faces = { { 0, "angry" }, { hit + 0.2, "open" } },
	}
end

-- a figure in a bell-shaped robe. k = size, 1 is a small knight
local function figure(s: Builder, k: number, boss: boolean)
	local function v(x: number, y: number, z: number): { number }
		return { x * k, y * k, z * k }
	end
	s:bone("Hips", "Root", v(0, 1.35, 0))
	s:bone("Chest", "Hips", v(0, 1.05, 0))
	s:bone("Head", "Chest", v(0, 1.25, 0))
	s:stack("Hips", { v(2.5, 0.34, 0), v(2.2, 0.5, 0), v(1.84, 0.6, 0), v(1.5, 0.7, 0) }, v(0, -1.3, 0), "cloth")
	s:cyl("Hips", 2.54 * k, 0.16 * k, v(0, -1.16, 0), "trim")
	s:cyl("Hips", 1.6 * k, 0.26 * k, v(0, 0.62, 0), "gold", { mat = "metal" })
	s:ball("Chest", v(1.7, 1.9, 1.25), v(0, 0.4, 0), "cloth")
	s:cyl("Chest", 1.5 * k, 0.24 * k, v(0, 1.02, 0), "trim")
	s:ball("Head", v(1.5, 1.6, 1.5), v(0, 0.55, 0.06), "cloth")
	s:ball("Head", v(1.1, 1.2, 0.5), v(0, 0.48, -0.5), "page")
	s:ball("Head", v(0.7, 1, 0.9), v(0, 1.2, 0.42), "cloth", { rot = { 38, 0, 0 } })
	s:mirror(function(side, L)
		s:ball("Head", v(0.2, 0.34, 0.12), v(side * 0.24, 0.5, -0.74), "glow", { mat = "neon", shadow = false })
		s:bone("Arm" .. L, "Chest", v(side * 0.95, 0.75, 0))
		s:ball("Arm" .. L, v(0.86, 0.8, 0.9), v(0, 0, 0), "trim")
		s:stack("Arm" .. L, { v(0.94, 0.4, 0), v(0.76, 0.5, 0), v(0.58, 0.5, 0) }, v(side * 0.06, -1.42, 0), "cloth")
		s:ball("Arm" .. L, v(0.5, 0.5, 0.5), v(side * 0.06, -1.5, 0), "page")
	end)
	-- a giant quill
	s:cyl("ArmR", 0.16 * k, 3.6 * k, v(0.06, -0.8, -0.35), "gold", { mat = "metal" })
	s:ball("ArmR", v(0.12, 2.4, 0.8), v(0.06, 1.5, -0.35), "page")
	s:ball("ArmR", v(0.16, 1.5, 0.4), v(0.06, 1.7, -0.35), "trim")
	s:trail("ArmR", v(0.06, -0.6, -0.35), v(0.06, -2.7, -0.35), "light")
	s:socket("Hand", "ArmR", v(0.06, -1.6, -0.5))
	s:socket("Mouth", "Chest", v(0, 0.6, -1))
	if boss then
		for i = -2, 2 do
			s:ball("Head", v(0.24, 1.3 - 0.18 * math.abs(i), 0.24), v(i * 0.32, 1.5 - 0.07 * i * i, 0.05), "gold", { rot = { 0, 0, -11 * i }, mat = "metal" })
		end
		s:mirror(function(side)
			s:ball("Chest", v(1.2, 0.9, 1.2), v(side * 1.05, 1.0, 0), "dark")
			s:ball("Chest", v(0.36, 1.2, 0.36), v(side * 1.3, 1.5, 0), "light", { rot = { 0, 0, side * -30 } })
		end)
	end
	local cape = s:chain("Cape", "Chest", 3, v(0, 0.95, 0.55), v(0, -0.85, 0), { 8, 0, 0 })
	for i, b in cape do
		s:box(b, v(1.5 + i * 0.26, 0.95, 0.1), v(0, -0.42, 0), if i == 3 then "trim" else "cloth", { d = 2 })
	end
	s:sway(cape, { stiff = 60, damp = 8, lift = 50, wind = 6 })
	s:clip("idle", { length = 2.2, loop = true, waves = { { "Chest", "y", 0.06 * k, 2.2 }, { "Head", "ry", 5, 4.4 }, { "ArmL", "rz", 5, 2.2 }, { "ArmR", "rz", -4, 2.2, 0.3 } } })
	s:clip("walk", { length = 0.7, loop = true, waves = { { "Hips", "y", 0.14 * k, 0.35 }, { "Hips", "rz", 5, 0.7 }, { "ArmL", "rx", 26, 0.7 }, { "ArmR", "rx", 20, 0.7, 0.5 } } })
	s:clip("attack", swing(0.95, 0.5, 150, -30, 26))
	s:clip("hurt", { length = 0.4, keys = { Chest = { { 0, 0, 0, 0 }, { 0.07, 24, 14, 0, e = "out" }, { 0.4, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.07, 26, 0, 0, e = "out" }, { 0.4, 0, 0, 0 } } }, faces = { { 0, "hurt" } } })
	s:clip("fall", { length = 1, hold = true, keys = { Hips = { { 0, 0, 0, 0 }, { 0.2, 10, 0, 0, y = 0.5 * k, e = "out" }, { 0.6, 84, 0, 0, y = -0.9 * k, z = 0.8 * k, e = "in" }, { 1, 84, 0, 0, y = -0.9 * k, z = 0.8 * k } } }, faces = { { 0, "blink" } } })
	s:clip("spawn", { length = 0.8, keys = { Hips = { { 0, 0, 200, 0, y = -2.6 * k }, { 0.5, 0, 0, 0, y = 0.4 * k, e = "out" }, { 0.8, 0, 0, 0 } }, ArmR = { { 0, 160, 0, 0 }, { 0.5, 160, 0, 0 }, { 0.8, 0, 0, 0 } } } })
	s:clip("cheer", { length = 1.2, loop = true, waves = { { "Hips", "y", 0.25 * k, 0.4 } }, keys = { ArmR = { { 0, 160, 0, 0 }, { 1.2, 160, 0, 0 } } } })
	if boss then
		s:clip("attack1", swing(1.2, 0.6, 160, -34, 30))
		s:clip("attack2", swing(1.2, 0.6, 40, 60, 62))
		s:clip("attack3", swing(1.4, 0.7, 175, -50, 6))
		s:clip("attack4", swing(1.4, 0.7, 100, 80, -50))
		s:clip("intro", { length = 1.6, keys = { Hips = { { 0, 0, 0, 0, y = 9 * k }, { 0.45, 0, 0, 0, y = -0.5 * k, e = "in" }, { 0.8, 0, 0, 0 } }, ArmR = { { 0, 170, 0, 0 }, { 0.5, 170, 0, 0 }, { 1, 120, 0, 0 }, { 1.6, 0, 0, 0 } } }, cues = { { 0.45, "land", 7 } } })
		s:clip("roar", { length = 1.2, keys = { Chest = { { 0, 0, 0, 0 }, { 0.3, -24, 0, 0 }, { 0.5, 26, 0, 0, e = "back" }, { 1.2, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.5, 30, 0, 0, e = "back" }, { 1.2, 0, 0, 0 } }, ArmL = { { 0, 0, 0, 0 }, { 0.5, 20, 0, -70, e = "back" }, { 1.2, 0, 0, 0 } }, ArmR = { { 0, 0, 0, 0 }, { 0.5, 20, 0, 70, e = "back" }, { 1.2, 0, 0, 0 } } }, faces = { { 0.3, "angry" } } })
		s:clip("stagger", { length = 1.1, keys = { Chest = { { 0, 0, 0, 0 }, { 0.12, 34, 20, 0, e = "out" }, { 0.5, 20, -16, 6 }, { 1.1, 0, 0, 0 } }, Hips = { { 0, 0, 0, 0 }, { 0.15, 8, 0, 0, z = 1.4 * k, e = "out" }, { 1.1, 0, 0, 0 } } }, faces = { { 0, "hurt" } } })
	end
end

local function critter(s: Builder)
	s:bone("Body", "Root", { 0, 1.7, 0 })
	s:bone("Head", "Body", { 0, 1, -1 })
	s:ball("Body", { 3, 2.7, 3.6 }, { 0, 0, 0 }, "trim")
	s:ball("Body", { 2.4, 2, 3 }, { 0, -0.45, -0.2 }, "page")
	s:ball("Head", { 2.3, 2.1, 2 }, { 0, 0.4, -0.2 }, "trim")
	s:ball("Head", { 1.1, 0.8, 0.8 }, { 0, 0.05, -1.05 }, "page")
	s:ball("Head", { 0.3, 0.22, 0.2 }, { 0, 0.26, -1.42 }, "dark")
	s:eyes("Head", { 0.52, 0.56, -1.02 }, { 0.36, 0.46 }, s.colors.cloth:ToHex())
	s:mirror(function(side, L)
		s:bone("Ear" .. L, "Head", { side * 0.7, 1.2, 0 })
		s:ball("Ear" .. L, { 0.6, 1.5, 0.4 }, { side * 0.15, 0.5, 0 }, "trim", { rot = { 0, 0, side * -22 } })
		s:ball("Ear" .. L, { 0.34, 1, 0.3 }, { side * 0.15, 0.46, -0.1 }, "light", { rot = { 0, 0, side * -22 } })
		for _, z in { -0.95, 0.95 } do
			local leg = `Leg{if z < 0 then "F" else "B"}{L}`
			s:bone(leg, "Body", { side * 0.85, -0.75, z })
			s:ball(leg, { 0.85, 1.4, 0.95 }, { 0, -0.3, 0 }, "trim")
			s:ball(leg, { 0.8, 0.5, 1 }, { 0, -0.75, -0.12 }, "cloth")
		end
	end)
	local tail = s:chain("Tail", "Body", 4, { 0, 0.5, 1.6 }, { 0, 0.18, 0.55 }, { 24, 0, 0 })
	for i, b in tail do
		s:ball(b, { 0.7 + i * 0.12, 0.7 + i * 0.12, 0.95 }, { 0, 0, 0.3 }, if i == 4 then "light" else "trim")
	end
	s:sway(tail, { stiff = 70, damp = 7, lift = 40, wind = 14 })
	s:socket("Mouth", "Head", { 0, 0.05, -1.6 })
	s:clip("idle", { length = 2, loop = true, waves = { { "Body", "y", 0.07, 2 }, { "Head", "rz", 4, 4 }, { "EarL", "rz", 5, 1 }, { "EarR", "rz", -5, 1, 0.2 } } })
	s:clip("walk", { length = 0.5, loop = true, waves = { { "Body", "y", 0.16, 0.25 }, { "LegFL", "rx", 34, 0.5 }, { "LegBR", "rx", 34, 0.5 }, { "LegFR", "rx", 34, 0.5, 0.5 }, { "LegBL", "rx", 34, 0.5, 0.5 } } })
	local function leap(length: number, hit: number, power: number): any
		local wind = hit - 0.13
		return { length = length, hit = hit, keys = {
			Body = { { 0, 0, 0, 0 }, { wind, 12, 0, 0, y = -0.5, z = 0.7, e = "back" }, { hit, -16, 0, 0, y = 0.5 * power, z = -1.6 * power, e = "in" }, { length, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { wind, 20, 0, 0, e = "out" }, { hit, -20, 0, 0, e = "in" }, { length, 0, 0, 0 } },
		}, faces = { { 0, "angry" } } }
	end
	s:clip("attack", leap(0.7, 0.36, 1))
	s:clip("special", leap(1, 0.55, 1.5))
	s:clip("ultimate", leap(1.4, 0.8, 2))
	s:clip("appear", { length = 0.6, keys = { Body = { { 0, 0, 180, 0, y = 4 }, { 0.35, 0, 0, 0, y = -0.4, e = "in" }, { 0.6, 0, 0, 0 } } } })
	s:clip("hurt", { length = 0.4, keys = { Body = { { 0, 0, 0, 0 }, { 0.08, 14, 10, 0, z = 0.5, e = "out" }, { 0.4, 0, 0, 0 } } }, faces = { { 0, "hurt" } } })
	s:clip("happy", { length = 0.9, keys = { Body = { { 0, 0, 0, 0 }, { 0.3, 0, 180, 0, y = 1.2, e = "out" }, { 0.6, 0, 360, 0, e = "in" }, { 0.9, 0, 360, 0 } } }, faces = { { 0, "happy" } } })
	s:clip("fall", { length = 0.9, hold = true, keys = { Body = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 86, y = -0.5, e = "in" }, { 0.9, 0, 0, 86, y = -0.5 } } }, faces = { { 0, "blink" } } })
end

local function book(s: Builder, tier: number)
	s.info.floats = 3
	s:bone("Book", "Root", { 0, 0, 0 })
	for _, side in { 1, -1 } do
		local cover, pages = if side == 1 then "CoverF" else "CoverB", if side == 1 then "PagesF" else "PagesB"
		s:bone(cover, "Book", { 0, 0, 0 }, { 0, side * 28, 0 })
		s:bone(pages, cover, { 0, 0, 0 })
		s:soft(cover, { 1.4, 2, 0.14 }, { side * 0.72, 0, 0.1 }, "cloth")
		s:box(pages, { 1.24, 1.8, 0.2 }, { side * 0.66, 0, -0.06 }, "old")
		s:box(pages, { 1.2, 1.74, 0.06 }, { side * 0.66, 0, -0.17 }, "page")
		s:ball(cover, { 0.8, 0.8, 0.16 }, { side * 0.72, 0, 0.18 }, "trim")
		s:ball(cover, { 0.4, 0.4, 0.2 }, { side * 0.72, 0, 0.2 }, "glow", { mat = "neon" })
		for _, y in { -0.92, 0.92 } do
			s:ball(cover, { 0.3 + tier * 0.03, 0.3 + tier * 0.03, 0.26 }, { side * 1.34, y, 0.1 }, "gold", { mat = "metal" })
		end
	end
	s:cyl("Book", 0.26, 2.04, { 0, 0, 0.16 }, "trim")
	s:socket("Pages", "Book", { 0, 0.2, -0.7 })
	s:clip("idle", { length = 3, loop = true, waves = { { "Book", "y", 0.08, 3 }, { "Book", "rz", 3, 6 } } })
	local function snap(length: number, hit: number, wide: number): any
		return { length = length, hit = hit, keys = {
			CoverF = { { 0, 0, 0, 0 }, { hit - 0.1, 0, -50, 0, e = "out" }, { hit, 0, wide, 0, e = "in" }, { length, 0, 0, 0 } },
			CoverB = { { 0, 0, 0, 0 }, { hit - 0.1, 0, 50, 0, e = "out" }, { hit, 0, -wide, 0, e = "in" }, { length, 0, 0, 0 } },
			Book = { { 0, 0, 0, 0 }, { hit - 0.1, 14, 0, 0, z = 0.4, e = "out" }, { hit, -14, 0, 0, z = -0.5, e = "in" }, { length, 0, 0, 0 } },
		} }
	end
	s:clip("basic", snap(0.45, 0.18, 20))
	s:clip("skill1", snap(0.7, 0.3, 26))
	s:clip("skill2", snap(0.8, 0.35, 30))
	s:clip("burst", snap(1.4, 0.8, 34))
	s:clip("open", snap(0.9, 0.4, 34))
	s:clip("appear", { length = 0.7, keys = { Book = { { 0, 0, 360, 0, y = -2 }, { 0.7, 0, 0, 0, e = "out" } } } })
end

-- kind: Knights Bosses Beasts Grimoires
function Generic.sheet(kind: string, id: string, tier: number?): SheetModule.Sheet
	local s = SheetModule.new(id)
	if kind == "Knights" then
		local k = Content.knight[id]
		palette(s, if k then Content.area[k.area].element else "ink")
		figure(s, if k and k.role == "heavy" then 1.35 elseif k and k.role == "caster" then 1.05 else 1, false)
	elseif kind == "Bosses" then
		local b = Content.boss[id]
		palette(s, if b then b.element else "ink")
		figure(s, if b and b.kind == "captain" then 2.9 else 2.2, true)
	elseif kind == "Beasts" then
		local b = Content.beast[id]
		palette(s, if b then b.element else "ink")
		critter(s)
	else
		local b = Content.book[id]
		palette(s, if b then b.element else "ink")
		book(s, tier or 0)
	end
	return s:finish()
end

return Generic
