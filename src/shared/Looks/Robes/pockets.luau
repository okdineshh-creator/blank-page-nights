--!strict
-- What hides the hands during the aura walk (Kit/Stroll): the sides of the coat stand out over them as two deep pockets, wide
-- where the sleeves run in and narrow again further down, so that the coat keeps one line.
-- pockets(s, { body, at, fine }): the bones of an avatar (Kit/Avatar) have to be there, and the colours robe, fold, trim, deep.
-- at: where the right wrist rests, seen from the middle of the pelvis (Stroll.pocket).
local Shared = script.Parent.Parent.Parent
local Avatar = require(Shared.Kit.Avatar)
local SheetModule = require(Shared.Kit.Sheet)

export type Wear = { body: Avatar.Body, at: Vector3, fine: number }

return function(s: SheetModule.Builder, o: Wear)
	local b, at = o.body, o.at
	local inner = b.hips.X / 2 - 0.06
	local out = at.X + b.fore.X * 0.5 - inner -- how far it stands out at the top
	local deep, tall = b.fore.Z * 1.22, math.min(b.leg.Y * 1.16, 1.5)
	local quiet: SheetModule.Opts = { shadow = false }
	s:mirror(function(side, L)
		local p = "Pocket" .. L
		s:bone(p, "Hips", { side * inner, at.Y + 0.06, at.Z + 0.02 }, { 9, 0, 0 })
		-- a wedge that stands on its head: flat on top, its outer side runs back to the leg
		local function flap(x: number, y: number, thick: number, high: number, long: number, color: string)
			s:wedge(p, { long, high, thick }, nil, color)
			s.shapes[#s.shapes].offset = CFrame.fromMatrix(Vector3.new(side * (x + thick / 2), y - high / 2, 0), Vector3.new(0, 0, -side), Vector3.new(0, -1, 0), Vector3.new(-side, 0, 0))
		end
		s:box(p, { out - 0.04, 0.12, deep - 0.06 }, { side * out / 2, 0.02, 0 }, "deep", quiet) -- the dark inside, up against the cuff
		s:box(p, { out, 0.24, deep }, { side * out / 2, -0.12, 0 }, "robe")
		flap(0, -0.24, out, tall, deep, "robe")
		if o.fine == 1 then
			return
		end
		s:box(p, { 0.12, 0.17, deep + 0.14 }, { side * (out + 0.02), -0.05, 0 }, "trim", quiet) -- the lip of the opening
		s:box(p, { out, 0.17, 0.12 }, { side * out / 2, -0.05, -deep / 2 - 0.02 }, "trim", quiet)
		s:box(p, { out, 0.17, 0.12 }, { side * out / 2, -0.05, deep / 2 + 0.02 }, "trim", quiet)
	end)
end
