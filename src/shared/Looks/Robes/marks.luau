--!strict
-- The marks of our four clans, sewn onto a cape. Our own drawings, the same animals as in the menus (UI/Parts/Icon).
-- marks[emblem](s, bone, half its height, fine 2 or 3, how far up). Outside of the cloth is +z.
local SheetModule = require(script.Parent.Parent.Parent.Kit.Sheet)

type Draw = (s: SheetModule.Builder, bone: string, r: number, fine: number, up: number) -> ()
type Pen = {
	oval: (x: number, y: number, w: number, h: number, turn: number?, color: string?, lift: number?) -> (),
	bar: (x1: number, y1: number, x2: number, y2: number, thick: number, color: string?, lift: number?) -> (),
	tri: (ax: number, ay: number, bx: number, by: number, cx: number, cy: number, color: string?, lift: number?) -> (),
	gem: (x: number, y: number, w: number, color: string?, lift: number?) -> (),
}

-- drawn on a sheet from -1 to 1, seen from behind the player
local function pen(s: SheetModule.Builder, bone: string, r: number, up: number): Pen
	local z = 0.075
	local thick = 0.07
	local seen: SheetModule.Opts = { shadow = false, mat = "foil" }
	local function opts(turn: number?): any
		return { shadow = false, mat = "foil", rot = { 0, 0, turn or 0 } }
	end
	return {
		oval = function(x, y, w, h, turn, color, lift)
			s:ball(bone, { w * r, h * r, thick * 1.5 }, { x * r, y * r + up, z + (lift or 0) }, color or "trim", opts(turn))
		end,
		bar = function(x1, y1, x2, y2, wide, color, lift)
			local dx, dy = x2 - x1, y2 - y1
			s:box(bone, { math.sqrt(dx * dx + dy * dy) * r, wide * r, thick }, { (x1 + x2) / 2 * r, (y1 + y2) / 2 * r + up, z + (lift or 0) }, color or "trim", opts(math.deg(math.atan2(dy, dx))))
		end,
		tri = function(ax, ay, bx, by, cx, cy, color, lift)
			local d = z + (lift or 0)
			s:tri(bone, { ax * r, ay * r + up, d }, { bx * r, by * r + up, d }, { cx * r, cy * r + up, d }, thick, color or "trim", seen)
		end,
		gem = function(x, y, w, color, lift)
			s:box(bone, { w * r * 0.71, w * r * 0.71, thick }, { x * r, y * r + up, z + (lift or 0) }, color or "trim", opts(45))
		end,
	}
end

local marks: { [string]: Draw } = {}

function marks.moth(s, bone, r, fine, up)
	local p = pen(s, bone, r, up)
	for _, side in { -1, 1 } do
		p.tri(side * 0.08, 0.02, side * 1.36, 0.94, side * 1.02, -0.16)
		p.tri(side * 0.08, -0.06, side * 0.98, -0.28, side * 0.56, -1.02)
		p.bar(side * 0.05, 0.5, side * 0.42, 1.12, 0.09)
		if fine == 3 then
			p.oval(side * 0.86, 0.28, 0.34, 0.34, 0, "fold", 0.02)
			p.oval(side * 0.86, 0.28, 0.15, 0.15, 0, "glow", 0.05)
			p.oval(side * 0.54, -0.5, 0.2, 0.26, side * 20, "fold", 0.02)
		end
	end
	p.oval(0, -0.06, 0.26, 1.3, 0, "trim", 0.03)
end

function marks.heron(s, bone, r, fine, up)
	local p = pen(s, bone, r, up)
	-- it lifts off: both wings up, neck stretched forward, legs trailing
	p.oval(0.08, -0.14, 0.94, 0.4, -24)
	p.tri(-0.1, 0.02, 0.4, -0.16, 0.62, 1.16)
	p.tri(-0.16, 0.0, 0.2, 0.02, -0.34, 1.02, "rim", -0.02)
	p.bar(-0.28, 0.0, -0.66, 0.34, 0.17)
	p.bar(-0.64, 0.3, -0.72, 0.62, 0.14)
	p.oval(-0.8, 0.68, 0.32, 0.22, -8)
	p.tri(-0.9, 0.76, -0.9, 0.6, -1.4, 0.6)
	p.bar(0.44, -0.34, 1.02, -0.86, 0.09)
	p.bar(0.34, -0.38, 0.8, -1.02, 0.09)
	if fine == 3 then
		p.bar(-0.7, 0.76, -0.4, 0.9, 0.07)
		p.oval(-0.84, 0.7, 0.07, 0.07, 0, "deep", 0.05)
		p.bar(-0.9, -1.12, 0.1, -1.12, 0.07)
		p.bar(-0.5, -1.28, 0.6, -1.28, 0.07)
	end
end

function marks.hare(s, bone, r, fine, up)
	local p = pen(s, bone, r, up)
	for _, side in { -1, 1 } do
		p.oval(side * 0.4, 0.62, 0.34, 1.16, side * -18)
		p.oval(side * 0.3, -0.52, 0.6, 0.56)
		if fine == 3 then
			p.oval(side * 0.41, 0.64, 0.13, 0.78, side * -18, "fold", 0.03)
			p.bar(side * 0.62, -0.54, side * 1.16, -0.44, 0.06)
			p.bar(side * 0.62, -0.66, side * 1.12, -0.78, 0.06)
		end
		p.oval(side * 0.27, -0.2, 0.17, 0.25, side * 14, "deep", 0.05)
	end
	p.oval(0, -0.28, 1.04, 0.98)
	p.gem(0, -0.54, 0.24, "deep", 0.05)
	if fine == 3 then
		p.gem(0, 0.02, 0.24, "glow", 0.05)
	end
end

function marks.owl(s, bone, r, fine, up)
	local p = pen(s, bone, r, up)
	p.oval(0, -0.28, 1.12, 1.56)
	p.oval(0, 0.28, 1.36, 1.04)
	for _, side in { -1, 1 } do
		p.tri(side * 0.12, 0.6, side * 0.66, 0.36, side * 0.84, 1.2)
		p.oval(side * 0.32, 0.26, 0.56, 0.56, 0, "deep", 0.03)
		p.oval(side * 0.32, 0.26, 0.32, 0.32, 0, "glow", 0.06)
		p.oval(side * 0.66, -0.42, 0.32, 1.0, side * 12, "rim", 0.01)
		if fine == 3 then
			p.oval(side * 0.3, 0.27, 0.12, 0.16, 0, "deep", 0.09)
			p.bar(side * 0.08, 0.5, side * 0.62, 0.68, 0.1, "deep", 0.05)
			p.tri(side * 0.1, -0.5, side * 0.3, -0.5, side * 0.2, -0.7, "fold", 0.05)
		end
	end
	p.gem(0, 0.02, 0.26, "deep", 0.06)
	if fine == 3 then
		p.tri(-0.1, -0.74, 0.1, -0.74, 0, -0.94, "fold", 0.05)
	end
end

marks[""] = function() end -- no clan yet: plain cloth

return marks
