--!nocheck
-- A course for cloth: a body stands, walks a bend, runs, turns round sharply, dashes, stops, jumps, spins and stands again.
-- The same for the film of the cape (tools/lune/ingame cape) and for its test (tests/cloth), whatever the pictures a second.
--   local Course = require("./course")(roblox)   local at = Course.at(t)   at.cf, at.speed, at.clip, at.air
return function(types)
	local CFrame, Vector3 = types.CFrame, types.Vector3
	local GRAVITY = 196.2 -- as in Roblox
	local STEP = 1 / 240
	-- from when: what the legs want (studs a second) and where it wants to look (degrees), how quickly it turns (degrees a second)
	local PLAN = {
		{ 0, 0, 0, 200 }, { 1.6, 9, 0, 200 }, { 2.4, 9, 75, 60 }, { 3.7, 9, 0, 120 }, { 4.5, 20, 0, 400 }, { 5.5, 20, 178, 620 }, { 6.6, 20, 178, 400 },
		{ 7.0, 62, 178, 400 }, { 7.24, 20, 178, 400 }, { 7.7, 0, 178, 400 }, { 8.9, 15, 178, 300 }, { 9.3, 15, 178, 300, jump = true }, { 10.1, 15, 60, 300 },
		{ 10.6, 0, 60, 300 }, { 11.6, 0, 420, 420 }, { 12.6, 0, 420, 200 },
	}
	local LONG = 14.5
	local track = {}
	do
		local x, y, z, up, speed, face = 0, 0, 0, 0, 0, 0
		local row = 1
		local jumped = false
		for i = 0, math.ceil(LONG / STEP) do
			local t = i * STEP
			while PLAN[row + 1] and t >= PLAN[row + 1][1] do
				row += 1
				jumped = false
			end
			local want, look, quick = PLAN[row][2], PLAN[row][3], PLAN[row][4]
			local hard = if want > 40 then 2000 elseif speed > 25 then 900 else 110
			speed += math.clamp(want - speed, -hard * STEP, hard * STEP)
			face += math.clamp(look - face, -quick * STEP, quick * STEP)
			if PLAN[row].jump and not jumped then
				jumped, up = true, 50
			end
			if y > 0 or up > 0 then
				up -= GRAVITY * STEP
				y += up * STEP
				if y <= 0 then
					y, up = 0, 0
				end
			end
			local a = math.rad(face)
			x += -math.sin(a) * speed * STEP
			z += -math.cos(a) * speed * STEP
			track[i + 1] = { x, y, z, a, speed }
		end
	end
	local Course = { long = LONG }
	function Course.at(t)
		local f = math.clamp(t, 0, LONG - 2 * STEP) / STEP
		local i = math.floor(f)
		local a, b = track[i + 1], track[i + 2]
		local function mix(n)
			return a[n] + (b[n] - a[n]) * (f - i)
		end
		local at = Vector3.new(mix(1), mix(2), mix(3))
		return { cf = CFrame.new(at) * CFrame.Angles(0, mix(4), 0), speed = a[5], air = a[2] > 0.02, clip = if a[2] > 0.02 then "jump" elseif a[5] > 3 then "walk" else "idle" }
	end
	return Course
end
