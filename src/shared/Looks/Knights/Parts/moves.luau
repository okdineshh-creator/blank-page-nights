--!strict
-- Small tools for writing clips, and the few moves all knights share: walking, the flinch, being thrown, the fall.
-- Every knight tunes them and adds a habit of its own.
local Moves = {}

type Keys = { any }

-- the same move on the other side of the body
function Moves.flip(keys: Keys): Keys
	local out = {}
	for i, k in keys do
		out[i] = { k[1], k[2], -(k[3] or 0), -(k[4] or 0), x = -(k.x or 0), y = k.y, z = k.z, e = k.e }
	end
	return out
end

-- a pose used again at another time
function Moves.at(time: number, key: any, ease: string?): any
	local out = table.clone(key)
	out[1] = time
	out.e = ease
	return out
end

-- Whole-body poses one after another -> keys for every bone they name. A bone a pose leaves out goes back to rest.
-- row = { seconds, pose, ease }, pose = { Bone = { rx, ry, rz, x, y, z } }
function Moves.poses(rows: { any }): any
	local keys: any = {}
	for _, row in rows do
		for name in row[2] do
			keys[name] = keys[name] or {}
		end
	end
	for name, list in keys do
		for _, row in rows do
			local p = row[2][name] or {}
			table.insert(list, { row[1], p[1] or 0, p[2] or 0, p[3] or 0, x = p[4], y = p[5], z = p[6], e = row[3] })
		end
	end
	return keys
end

-- the same pose with some bones changed
function Moves.with(pose: any, change: any): any
	local out = table.clone(pose)
	for name, value in change do
		out[name] = value
	end
	return out
end

-- several part poses (arms, legs, body) put together to one
function Moves.join(...: any): any
	local out = {}
	for _, pose in { ... } do
		for name, value in pose do
			out[name] = value
		end
	end
	return out
end

local function merge(into: any, more: any): any
	for name, keys in more or {} do
		into[name] = keys
	end
	return into
end

-- Two steps. stride = how far the legs swing, bob = how much the hips bounce, arms = how far the arms swing, lean = forward tilt.
-- hold = bones that must not swing (they carry something), keys and waves = what makes this walk its own.
function Moves.walk(s: any, o: { time: number, stride: number, bob: number, arms: number, lean: number, sway: number, hold: { string }?, keys: any?, waves: { any }?, cue: string? })
	local t, half = o.time, o.time / 2
	local a, b = o.stride, o.arms
	local keys: any = {
		LegL = { { 0, a, 0, 0 }, { half, -a, 0, 0 } }, LegR = { { 0, -a, 0, 0 }, { half, a, 0, 0 } },
		FootL = { { 0, -10, 0, 0 }, { half / 2, 6, 0, 0 }, { half, a * 0.9, 0, 0 }, { half * 1.5, a * 0.7, 0, 0 } },
		FootR = { { 0, a * 0.9, 0, 0 }, { half / 2, a * 0.7, 0, 0 }, { half, -10, 0, 0 }, { half * 1.5, 6, 0, 0 } },
		ArmL = { { 0, -b, 0, -6 }, { half, b, 0, -6 } }, ArmR = { { 0, b, 0, 6 }, { half, -b, 0, 6 } },
		ForeL = { { 0, b * 0.7, 0, 0 } }, ForeR = { { 0, b * 0.7, 0, 0 } },
	}
	merge(keys, o.keys)
	for _, name in o.hold or {} do
		keys[name] = nil
	end
	local waves: { any } = {
		{ "Hips", "y", o.bob, half, 0.1 }, { "Hips", "rz", o.sway, t }, { "Chest", "ry", o.sway * 1.6, t, 0.25 },
		{ "Chest", "rx", -o.lean, 100, 0.25 }, { "Head", "rx", o.lean * 0.7, 100, 0.25 }, { "Head", "rz", -o.sway, t },
	}
	for _, w in o.waves or {} do
		table.insert(waves, w)
	end
	s:clip("walk", { length = t, loop = true, keys = keys, waves = waves, cues = { { 0.02, o.cue or "step" }, { half + 0.02, o.cue or "step" } } })
end

-- The flinch, being thrown and the fall. low = how far the hips drop before the body rests on the floor.
-- heavy ones land flat on their back, light ones turn over in the air. fall = "spin", "front" or "back".
function Moves.hits(s: any, o: { low: number, heavy: boolean?, fall: string, side: number?, hurt: any?, launch: any?, down: any? })
	local low, side = o.low, o.side or 1
	s:clip("hurt", {
		length = 0.36, fade = 0.04, faces = { { 0, "hurt" } },
		keys = merge({
			Chest = { { 0, 0, 0, 0 }, { 0.07, 24, 14 * side, 0, e = "out" }, { 0.36, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.1, 24, 0, 9 * side, e = "out" }, { 0.36, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.08, 6, 0, 0, z = 0.25, e = "out" }, { 0.36, 0, 0, 0 } },
		}, o.hurt),
	})

	local body, legL, legR
	if o.heavy then
		body = { { 0, 0, 0, 0 }, { 0.12, 30, 0, 0, y = 1.1, z = 0.4, e = "out" }, { 0.32, 62, 0, 0, y = 1.5, z = 1.0 }, { 0.55, 88, 0, 0, y = -low, z = 1.6, e = "in" }, { 0.64, 82, 0, 0, y = 0.4 - low, z = 1.6, e = "out" }, { 0.73, 88, 0, 0, y = -low, z = 1.6, e = "in" }, { 0.88, 34, 0, 0, y = -low * 0.55, z = 0.7 }, { 1, 0, 0, 0 } }
		legL = { { 0, 0, 0, 0 }, { 0.2, 50, 0, -10 }, { 0.55, 24, 0, -16, e = "in" }, { 0.64, 46, 0, -16, e = "out" }, { 0.73, 14, 0, -14 }, { 0.88, 56, 0, -8 }, { 1, 0, 0, 0 } }
		legR = { { 0, 0, 0, 0 }, { 0.2, 30, 0, 10 }, { 0.55, 40, 0, 16, e = "in" }, { 0.64, 60, 0, 16, e = "out" }, { 0.73, 20, 0, 14 }, { 0.88, 10, 0, 8 }, { 1, 0, 0, 0 } }
	else
		body = { { 0, 0, 0, 0 }, { 0.1, 26, 0, 0, y = 0.9, z = 0.3, e = "out" }, { 0.32, 180, 0, 0, y = 2.3, z = 0.9 }, { 0.55, 344, 0, 0, y = -low * 0.8, z = 1.4, e = "in" }, { 0.66, 334, 0, 0, y = -low * 0.7, z = 1.7, e = "out" }, { 0.8, 346, 0, 0, y = -low * 0.6, z = 1.2 }, { 0.97, 360, 0, 0 }, { 0.98, 0, 0, 0, e = "hold" } }
		legL = { { 0, 0, 0, 0 }, { 0.14, -30, 0, -6 }, { 0.32, 84, 0, -10 }, { 0.55, 62, 0, -14 }, { 0.8, 50, 0, -10 }, { 1, 0, 0, 0 } }
		legR = { { 0, 0, 0, 0 }, { 0.14, -16, 0, 6 }, { 0.32, 70, 0, 10 }, { 0.55, -10, 0, 14 }, { 0.8, -6, 0, 10 }, { 1, 0, 0, 0 } }
	end
	local flung = { { 0, 0, 0, 0 }, { 0.12, 80, 0, -50, e = "out" }, { 0.36, 140, 0, -40 }, { 0.56, 50, 0, -56, e = "in" }, { 0.78, 34, 0, -24 }, { 1, 0, 0, 0 } }
	s:clip("launch", {
		length = 1, fade = 0.03, faces = { { 0, "hurt" }, { 0.8, "angry" } }, cues = { { 0.55, "land" } },
		keys = merge({
			Hips = body, LegL = legL, LegR = legR, ArmL = flung, ArmR = Moves.flip(flung),
			Chest = { { 0, 0, 0, 0 }, { 0.08, 26, 0, 0, e = "out" }, { 0.32, -24, 0, 0 }, { 0.56, -20, 0, 0 }, { 0.8, -12, 0, 0 }, { 1, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.08, 34, 0, 0, e = "out" }, { 0.32, -30, 0, 0 }, { 0.56, -20, 0, 0 }, { 0.72, 10, 0, 0 }, { 1, 0, 0, 0 } },
		}, o.launch),
	})

	local keys: any
	if o.fall == "back" then
		-- stiff as a plank
		keys = {
			Root = { { 0, 0, 0, 0 }, { 0.2, -5, 0, 0, e = "out" }, { 0.42, 4, 0, 0 }, { 0.92, 88, 0, 0, y = 0.75, e = "fall" }, { 1.02, 82, 0, 0, y = 0.9, e = "out" }, { 1.12, 88, 0, 0, y = 0.75, e = "in" } },
			ArmL = { { 0, 0, 0, 0 }, { 0.42, 20, 0, -30 }, { 0.92, 96, 0, -40, e = "in" }, { 1.1, 70, 0, -46 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.42, 20, 0, 30 }, { 0.92, 96, 0, 40, e = "in" }, { 1.1, 70, 0, 46 } },
			Head = { { 0, 0, 0, 0 }, { 0.92, -16, 0, 0 }, { 1.04, 14, 0, 0, e = "out" }, { 1.15, 4, 0, 0 } },
		}
	elseif o.fall == "front" then
		-- down on the knees, then on the nose
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 0.12, 10, 0, 0, y = 0.1, e = "out" }, { 0.4, 0, 0, 0, y = -low * 0.62, e = "in" }, { 0.62, -8, 0, 0, y = -low * 0.62 }, { 0.95, -84, 0, 0, y = -low * 0.86, z = -0.9, e = "fall" }, { 1.04, -76, 0, 0, y = -low * 0.74, z = -0.9, e = "out" }, { 1.14, -84, 0, 0, y = -low * 0.86, z = -0.9, e = "in" } },
			LegL = { { 0, 0, 0, 0 }, { 0.4, -64, 0, -6, e = "in" }, { 0.62, -64, 0, -6 }, { 0.95, 0, 0, -10 } },
			LegR = { { 0, 0, 0, 0 }, { 0.4, -64, 0, 6, e = "in" }, { 0.62, -64, 0, 6 }, { 0.95, 0, 0, 10 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.14, 40, 0, -50, e = "out" }, { 0.45, -8, 0, -10 }, { 0.62, -10, 0, -8 }, { 0.95, -30, 0, -24 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.14, 40, 0, 50, e = "out" }, { 0.45, -8, 0, 10 }, { 0.62, -10, 0, 8 }, { 0.95, 150, 0, 24 } },
			Head = { { 0, 0, 0, 0 }, { 0.14, 24, 0, 0, e = "out" }, { 0.5, -26, 0, 0 }, { 0.95, 20, 0, 10 }, { 1.15, 12, 24, 8 } },
		}
	else
		-- turns once and sits down hard
		keys = {
			Hips = { { 0, 0, 0, 0 }, { 0.28, 18, 150 * side, 0, y = 0.8, z = 0.7, e = "out" }, { 0.55, 32, 330 * side, 0, y = -low, z = 1.2, e = "fall" }, { 0.66, 26, 344 * side, 0, y = 0.2 - low, z = 1.2 }, { 0.8, 30, 344 * side, 0, y = -low, z = 1.2 } },
			LegL = { { 0, 0, 0, 0 }, { 0.55, 72, 0, -18 } }, LegR = { { 0, 0, 0, 0 }, { 0.55, 72, 0, 18 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.28, 60, 0, -70 }, { 0.6, 8, 0, -30 } }, ArmR = { { 0, 0, 0, 0 }, { 0.28, 60, 0, 70 }, { 0.6, 4, 0, 26 } },
			Head = { { 0, 0, 0, 0 }, { 0.5, 20, 0, 0 }, { 0.78, -24, 0, 10 * side, e = "back" } },
		}
	end
	s:clip("fall", { length = 1.2, hold = true, fade = 0.05, faces = { { 0, "hurt" } }, keys = merge(keys, o.down), cues = { { if o.fall == "spin" then 0.55 else 0.95, "land" } } })
end

-- An idle habit (a wave, a sip, a shiver) must not carry on underneath an attack: every other clip holds those bones itself.
-- Call it once, after the last clip.
function Moves.settle(s: any)
	for _, clip in s.clips do
		for bone in if clip.loop then {} else s.clips.idle.keys do
			if not clip.touched[bone] then
				clip.keys[bone] = { { 0, 0, 0, 0 } }
				clip.touched[bone] = true
			end
		end
	end
end

return Moves
