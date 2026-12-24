--!strict
-- Grown-up heads for bosses and knights: planes instead of balls, narrow eyes under a straight brow, a real nose and jaw.
-- `k` is the height of the head in studs, chin to crown. The Head bone sits at the top of the neck.
local Kit = require(script.Parent.Parent.Parent.Parent.Kit)

local Human = {}

export type Face = {
	skin: string, shade: string, eye: string, brow: string,
	jaw: number?, -- 0.8 slim, 1 normal, 1.25 heavy
	tilt: number?, -- how fierce the eyes sit
	open: number?, -- 1 narrow, 1.5 wide awake
	lit: boolean?, -- eyes that shine
	line: string?, ears: boolean?, on: string?,
}

-- two narrow eyes; the moods are the same as the kit's own eyes
function Human.eyes(s: Kit.Builder, bone: string, at: { number }, size: { number }, o: Face)
	local w, h = size[1], size[2]
	local line, on = o.line or "17131C", o.on
	local thick = w * 0.3
	s:mirror(function(side)
		local x, y, z = at[1] * side, at[2], at[3]
		local yaw, tilt = -18 * side, (o.tilt or 9) * side
		local rot = { 0, yaw, tilt }
		local lit = if o.lit then "neon" else nil
		-- a shadow under the brow, deeper when the eyes shine
		local deep = if o.lit then 1 else 0.62
		s:ball(bone, { w * 1.36, h * (1.1 + deep), thick }, { x, y + h * 0.34, z + thick * 0.26 }, o.shade, { rot = rot, shadow = false, line = false, d = 2, on = on })
		s:ball(bone, { w, h, thick }, { x, y, z }, if o.lit then o.eye else "F4EFEA", { rot = rot, face = "open|angry", shadow = false, line = false, on = on, mat = lit })
		if not o.lit then
			s:ball(bone, { h * 1.02, h * 1.06, thick }, { x * 0.97, y, z - thick * 0.14 }, o.eye, { rot = rot, face = "open|angry", shadow = false, line = false, on = on })
			s:ball(bone, { h * 0.42, h * 0.6, thick }, { x * 0.97, y, z - thick * 0.24 }, line, { rot = rot, face = "open|angry", shadow = false, line = false, d = 3, on = on })
			s:ball(bone, { h * 0.26, h * 0.26, thick }, { x * 0.97 - h * 0.2, y + h * 0.24, z - thick * 0.32 }, "FFFFFF", { rot = rot, face = "open|angry", shadow = false, line = false, d = 3, on = on, mat = "neon" })
		end
		s:box(bone, { w * 1.22, h * 0.36, thick }, { x, y + h * 0.46, z - thick * 0.2 }, line, { rot = rot, face = "open", shadow = false, line = false, on = on })
		s:box(bone, { w * 1.3, h * 0.5, thick }, { x, y + h * 0.4, z - thick * 0.24 }, line, { rot = { 0, yaw, tilt + 9 * side }, face = "angry", shadow = false, line = false, on = on })
		s:box(bone, { w * 1.1, h * 0.26, thick }, { x, y - h * 0.1, z - thick * 0.1 }, line, { rot = rot, face = "blink|happy", shadow = false, line = false, on = on })
		s:box(bone, { w * 1.1, h * 0.3, thick }, { x, y, z - thick * 0.1 }, line, { rot = { 0, yaw, -20 * side }, face = "hurt", shadow = false, line = false, on = on })
		s:box(bone, { w * 1.45, h * 0.46, thick * 1.1 }, { x * 1.02, y + h * 1.15, z - thick * 0.1 }, o.brow, { rot = { 0, yaw, tilt * 1.5 }, shadow = false, line = false, on = on })
	end)
	s.info.blinks = true
end

-- skull, face plane, jaw, chin, nose, ears, mouth and eyes
function Human.head(s: Kit.Builder, k: number, o: Face)
	local jaw = o.jaw or 1
	local on = o.on
	s:ball("Head", { k * 0.8, k * 0.84, k * 0.92 }, { 0, k * 0.6, k * 0.06 }, o.skin)
	s:ball("Head", { k * 0.68, k * 0.82, k * 0.6 }, { 0, k * 0.46, k * -0.16 }, o.skin)
	s:ball("Head", { k * 0.56 * jaw, k * 0.44, k * 0.6 }, { 0, k * 0.24, k * -0.13 }, o.skin)
	s:ball("Head", { k * 0.24 * jaw, k * 0.13, k * 0.18 }, { 0, k * 0.095, k * -0.335 }, o.skin, { d = 2, line = false })
	s:cone("Head", k * 0.068, k * 0.32, { 0, k * 0.355, k * -0.5 }, o.skin, { rot = { 14, 0, 0 }, shadow = false, line = false, on = on })
	s:ball("Head", { k * 0.13, k * 0.075, k * 0.12 }, { 0, k * 0.355, k * -0.49 }, o.skin, { shadow = false, line = false, d = 3, on = on })
	s:box("Head", { k * 0.21, k * 0.026, k * 0.06 }, { 0, k * 0.215, k * -0.42 }, o.line or "17131C", { face = "open|blink|happy", shadow = false, line = false, d = 2, on = on })
	s:box("Head", { k * 0.2, k * 0.06, k * 0.06 }, { 0, k * 0.21, k * -0.415 }, o.line or "17131C", { face = "angry|hurt", shadow = false, line = false, d = 2, on = on })
	if o.ears ~= false then
		s:mirror(function(side)
			s:ball("Head", { k * 0.1, k * 0.24, k * 0.16 }, { side * k * 0.41, k * 0.47, k * 0.04 }, o.skin, { rot = { 14, side * -14, 0 }, d = 2 })
		end)
	end
	Human.eyes(s, "Head", { k * 0.175, k * 0.515, k * -0.445 }, { k * 0.21, k * 0.115 * (o.open or 1) }, o)
end

return Human
