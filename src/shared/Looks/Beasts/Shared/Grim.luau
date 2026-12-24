--!strict
-- What the fierce beasts (rank F to SS) are built from: thorns, blades, wings that fold like a cloak, and four legs that hunt.
local Kit = require(script.Parent.Parent.Parent.Parent.Kit)
local Letters = require(script.Parent.Parent.Parent.Areas.Letters)
local Ease, Legs = Kit.Ease, Kit.Legs

type V = { number }
type B = Kit.Builder
type Keys = { [string]: any }

local Grim = {}

local function vec(p: V): Vector3
	return Vector3.new(p[1], p[2], p[3])
end
local function raw(p: Vector3): V
	return { p.X, p.Y, p.Z }
end

-- the turn of a shape whose y runs along dir and whose flat side looks to face
function Grim.lay(dir: Vector3, face: Vector3?): V
	local y = dir.Unit
	local f = if face then face.Unit else Vector3.new(0, 1, 0)
	if math.abs(y:Dot(f)) > 0.97 then
		f = if math.abs(y.Z) > 0.9 then Vector3.new(0, 1, 0) else Vector3.new(0, 0, 1)
	end
	local x = y:Cross(f).Unit
	local rx, ry, rz = CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y)):ToEulerAnglesYXZ()
	return { math.deg(rx), math.deg(ry), math.deg(rz) }
end

-- one slim thorn from a to b, its root hidden in what it grows from.
-- flat 0.35 makes a blade of it, and face says where the flat side looks
function Grim.thorn(s: B, bone: string, a: V, b: V, thick: number, color: string, o: any?, flat: number?, face: V?)
	local from = vec(a)
	local way = vec(b) - from
	local opts = table.clone(o or {})
	opts.rot = Grim.lay(way, if face then vec(face) else nil)
	s:ball(bone, { thick, way.Magnitude * 1.3, thick * (flat or 1) }, raw(from + way * 0.36), color, opts)
end

-- a flat pointed plate: `wide` at a, its point at b
function Grim.blade(s: B, bone: string, a: V, b: V, wide: number, thick: number, color: string, o: any?, face: V?)
	local p, q = vec(a), vec(b)
	local side = (q - p):Cross(if face then vec(face) else Vector3.new(0, 0, 1))
	side = side.Unit * wide / 2
	s:tri(bone, raw(p + side), raw(p - side), b, thick, color, o)
end

-- one letter of our own ink script, carved or glowing. cf: its middle, its face looks along -z
function Grim.letter(s: B, bone: string, cf: CFrame, which: number, tall: number, color: string, o: any?)
	local k = tall / 1.6
	for _, m in Letters[(which - 1) % #Letters + 1] do
		local kind, x, y = m[1], m[2] * k, m[3] * k
		local opts = table.clone(o or { mat = "neon", shadow = false, line = false })
		local at = cf * CFrame.new(-x, y, 0) * (if kind == "leaf" then CFrame.Angles(0, 0, math.pi / 4) else CFrame.new())
		local rx, ry, rz = at:ToEulerAnglesYXZ()
		opts.rot = { math.deg(rx), math.deg(ry), math.deg(rz) }
		if kind == "bar" then
			s:box(bone, { m[4] * k, m[5] * k, 0.08 }, raw(at.Position), color, opts)
		elseif kind == "leaf" then
			s:box(bone, { m[4] * k * 0.8, m[4] * k * 0.8, 0.08 }, raw(at.Position), color, opts)
		else
			s:ball(bone, { m[4] * k, m[4] * k, 0.1 }, raw(at.Position), color, opts)
		end
	end
end

-- ───── wings ─────
-- Angles are read in the plane of the wing, in degrees clockwise from straight up, as on the right side: 0 up, 90 outward, 180 down.
export type Wing = {
	root: V, sweep: number?, tilt: number?, -- where it grows, and how far it lies back
	arm: { number }, fore: { number }, -- angle and length when it is open
	fingers: { { number } }, -- { angle, length } from the leading edge to the body
	shut: { number }, -- angles folded: arm, fore, then every finger
	thick: number, bone: string, skin: string, web: string?, quill: string?, claw: string?,
	scallop: number?, hem: V?, opts: any?, skinOpts: any?,
}
export type Wings = { names: { string }, shut: { number }, arm: string, fore: string, fingers: { string } }

function Grim.wing(s: B, parent: string, side: number, L: string, w: Wing): Wings
	local function dir(angle: number): Vector3
		local a = math.rad(angle)
		return Vector3.new(side * math.sin(a), math.cos(a), 0)
	end
	local arm, fore = "Wing" .. L, "Fore" .. L
	s:bone(arm, parent, { side * w.root[1], w.root[2], w.root[3] }, { w.tilt or 0, -side * (w.sweep or 0), 0 })
	local elbow = dir(w.arm[1]) * w.arm[2]
	s:bone(fore, arm, raw(elbow))
	local wrist = dir(w.fore[1]) * w.fore[2]
	local th = w.thick
	local bend = elbow * 0.5 + Vector3.new(0, 0, 0.12)
	s:curve(arm, { { 0, 0, 0, th * 1.5 }, { bend.X, bend.Y, bend.Z, th * 1.15 }, { elbow.X, elbow.Y, elbow.Z, th } }, 3, w.bone, { long = 1.9 })
	s:curve(fore, { { 0, 0, 0, th * 1.05 }, { wrist.X * 0.5, wrist.Y * 0.5, 0.06, th * 0.8 }, { wrist.X, wrist.Y, 0, th * 0.72 } }, 2, w.bone, { long = 1.6 })
	-- the claw on the wrist
	if w.claw then
		local up = dir(w.fore[1] - 40)
		local c0, c1 = wrist + up * 0.05, wrist + up * th * 2.6 + Vector3.new(0, 0, -th * 1.7)
		Grim.thorn(s, fore, raw(c0), raw(c1), th * 0.62, w.claw)
	end
	local names, shut, fingers = { arm, fore }, {}, {}
	local rArm = side * (w.arm[1] - w.shut[1])
	local rFore = side * (w.fore[1] - w.shut[2])
	shut[1], shut[2] = rArm, rFore - rArm
	local web = w.skinOpts or {}
	local n = #w.fingers
	for i, f in w.fingers do
		local name = `Fin{L}{i}`
		s:bone(name, fore, { wrist.X, wrist.Y, 0.02 * i })
		table.insert(names, name)
		table.insert(fingers, name)
		table.insert(shut, side * (f[1] - w.shut[i + 2]) - rFore)
		local tip = dir(f[1]) * f[2]
		local knee = dir(f[1] - 7) * f[2] * 0.52
		s:curve(name, { { 0, 0, 0, th * 0.6 }, { knee.X, knee.Y, -0.03, th * 0.44 }, { tip.X, tip.Y, 0, th * 0.16 } }, 2, w.quill or w.bone, { long = 1.5, d = if i % 2 == 1 then 1 else 2 })
		local nextOne = w.fingers[i + 1]
		if nextOne then
			-- skin to the next finger, cut in deep between the two
			local other = dir(nextOne[1]) * nextOne[2]
			local mid = dir((f[1] + nextOne[1]) / 2) * (f[2] + nextOne[2]) / 2 * (w.scallop or 0.7)
			local z = 0.05
			s:tri(name, { 0, 0, z }, { tip.X * 0.97, tip.Y * 0.97, z }, { mid.X, mid.Y, z }, 0.05, w.skin, web)
			s:tri(name, { 0, 0, z }, { mid.X, mid.Y, z }, { other.X * 0.97, other.Y * 0.97, z }, 0.05, w.web or w.skin, web)
		end
	end
	-- the last sail, from the arm to the body
	if w.hem then
		local last = w.fingers[n]
		local tip = wrist + dir(last[1]) * last[2]
		local hem = Vector3.new(side * w.hem[1], w.hem[2], w.hem[3])
		local far = hem - elbow
		local mid = (tip + far) * 0.5 * 0.72
		s:tri(fore, { 0, 0, 0.06 }, raw(wrist + Vector3.new(0, 0, 0.06)), raw(tip), 0.05, w.skin, web)
		s:tri(fore, { 0, 0, 0.06 }, raw(tip), raw(mid), 0.05, w.web or w.skin, web)
		s:tri(arm, { 0, 0, 0.05 }, raw(elbow + Vector3.new(0, 0, 0.05)), raw(hem), 0.05, w.skin, web)
	end
	return { names = names, shut = shut, arm = arm, fore = fore, fingers = fingers }
end

-- Writes the keys of both wings: { { time, open 0 to 1, lift, back, e = }, ... }. lift: degrees up. back: degrees the wing goes behind the body
function Grim.wings(keys: Keys, both: { Wings }, list: { { [any]: any } }): Keys
	for k, w in both do
		local side = if k == 1 then -1 else 1
		for i, name in w.names do
			local out = {}
			for j, key in list do
				local shut = w.shut[i] * (1 - key[2])
				-- the finger tips follow a moment later
				local late = if i > 2 and j > 1 and j < #list then 0.02 * (i - 2) else 0
				out[j] = { key[1] + late, 0, if i == 1 then -side * (key[4] or 0) else 0, shut + (if i == 1 then side * (key[3] or 0) else 0), e = key.e }
			end
			keys[name] = out
		end
	end
	return keys
end

-- Waves for a beating wing: the arm leads, the forearm and the fingers follow
function Grim.flap(waves: { any }, both: { Wings }, much: number, period: number, late: number?): { any }
	local off = late or 0
	for k, w in both do
		local side = if k == 1 then -1 else 1
		table.insert(waves, { w.arm, "rz", side * much, period, off })
		table.insert(waves, { w.arm, "ry", side * much * 0.3, period, off + 0.25 })
		table.insert(waves, { w.fore, "rz", side * much * 0.55, period, off - 0.13 })
		for i, name in w.fingers do
			table.insert(waves, { name, "rz", side * much * 0.16, period, off - 0.2 - 0.02 * i })
			table.insert(waves, { name, "rx", -much * 0.42, period, off - 0.2 - 0.02 * i })
		end
	end
	return waves
end

-- ───── four legs that hunt ─────
-- Bones: Body, Chest, Hips, Neck, Head, Jaw, Tail1.., LegFL LegFR LegBL LegBR (each with its lower bone).
-- big: 1 a hound, larger is slower and heavier. low: how deep it carries its head. tail: how many tail bones
export type Hunter = { big: number, low: number?, tail: number, stride: number?, tall: number?, mane: { string }?, howl: number? }

function Grim.hunt(s: B, legs: any, o: Hunter): ((string, { [string]: any }, { [string]: { any } }?) -> ())
	local big, low, tall = o.big, o.low or 0, o.tall or 2.3
	local mane = o.mane or {}
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	local function tail(waves: { any }, much: number, period: number): { any }
		for i = 1, o.tail do
			table.insert(waves, { `Tail{i}`, "ry", much, period, -0.11 * i })
			table.insert(waves, { `Tail{i}`, "rx", much * 0.3, period * 2, -0.09 * i })
		end
		return waves
	end
	local function hair(waves: { any }, much: number, period: number): { any }
		for i, name in mane do
			table.insert(waves, { name, "rx", much, period, 0.1 * i })
		end
		return waves
	end

	-- waits for you to look away: weight from paw to paw, eyes that never leave you, a growl, one slow scrape over the stone
	local L = 6.4
	clip("idle", {
		length = L, loop = true,
		waves = hair(tail({ { "Body", "y", 0.05 * big, 3.2 }, { "Chest", "rx", 1.4, 3.2, 0.1 }, { "Hips", "ry", 2, 6.4 }, { "Jaw", "rx", 1.4, 1.6 }, { "Neck", "rx", 1.6, 3.2, 0.3 } }, 9, 3.2), 3, 3.2),
		keys = {
			Body = { { 0, 0, 0, 0 }, { 1.2, -2.5, 0, 2, x = -0.14, y = -0.12 * big }, { 2.5, -2.5, 0, 2, x = -0.14, y = -0.12 * big }, { 3.4, -1, 0, -2, x = 0.14, y = -0.05 }, { 4.6, 1.5, 0, -1, x = 0.1 }, { L, 0, 0, 0 } },
			Neck = { { 0, -low, 0, 0 }, { 1.2, -low - 9, 6, 0 }, { 1.42, -low - 6, 27, 0, e = "back" }, { 2.4, -low - 7, 29, 0 }, { 2.66, -low - 9, -24, 0, e = "back" }, { 3.6, -low - 9, -26, 0 }, { 4.1, -low + 2, 0, 0 }, { 4.5, -low + 12, 0, 0, e = "out" }, { 5.3, -low + 12, 0, 0 }, { L, -low, 0, 0 } },
			Head = { { 0, low * 0.7, 0, 0 }, { 1.2, low * 0.7 + 7, 0, 0 }, { 1.45, low * 0.7 + 3, 12, -9, e = "back" }, { 2.4, low * 0.7 + 3, 12, -9 }, { 2.7, low * 0.7 + 3, -12, 10, e = "back" }, { 3.6, low * 0.7 + 3, -12, 10 }, { 4.2, low * 0.7 - 6, 0, 0 }, { 4.55, low * 0.7 - 2, 0, 5, e = "out" }, { 4.8, low * 0.7 - 2, 0, -6 }, { 5.05, low * 0.7 - 2, 0, 5 }, { 5.4, low * 0.7, 0, 0 }, { L, low * 0.7, 0, 0 } },
			Jaw = { { 0, -4, 0, 0 }, { 4.15, -3, 0, 0 }, { 4.5, -27, 0, 0, e = "out" }, { 5.2, -24, 0, 0 }, { 5.36, 0, 0, 0, e = "in" }, { L, -4, 0, 0 } },
		},
		faces = { { 0, "angry" } }, cues = { { 4.5, "growl" } },
	}, { LegFL = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 1.92, 0, 0.46, -0.34, e = "out" }, { 2.06, 0, 0, -0.42, e = "in" }, { 2.3, 0, 0, -0.42 }, { 2.62, 0, 0, 0.12 }, { 2.8, 0, 0, 0 } } })

	-- the prowl: four beats, the shoulders roll, the head stays level
	local W = 0.72 * big ^ 0.5
	local reach = (o.stride or 1.5) * big ^ 0.4
	local function pace(phase: number): { any }
		return Legs.pace(W, phase, reach, 0.62 * big ^ 0.3, 0.6)
	end
	clip("walk", {
		length = W, loop = true,
		waves = hair(tail({ { "Body", "y", 0.08 * big, W / 2, 0.2 }, { "Body", "rx", 1.8, W / 2 }, { "Chest", "rz", 4.5, W, 0.1 }, { "Chest", "ry", 4, W }, { "Hips", "rz", -4.5, W, 0.1 }, { "Hips", "ry", -5, W }, { "Neck", "rx", 3.6, W / 2, 0.35 }, { "Head", "rx", -3, W / 2, 0.3 }, { "Head", "rz", -3, W, 0.1 } }, 11, W), 6, W / 2),
		keys = { Jaw = { { 0, -10, 0, 0 } }, Neck = { { 0, -low - 7, 0, 0 } }, Head = { { 0, low * 0.7 + 7, 0, 0 } } },
		faces = { { 0, "angry" } }, cues = { { 0.02, "step" }, { W / 2, "step" } },
	}, { LegFL = pace(0), LegBR = pace(0.12), LegFR = pace(0.5), LegBL = pace(0.62) })

	-- flat out: gathered under itself, then stretched until its belly nearly touches the stone
	local R = 0.42 * big ^ 0.4
	local function stride(late: number, back: number): { any }
		local out = {}
		for i = 0, 12 do
			local a = ((i / 12 + late) % 1) * 2 * math.pi
			table.insert(out, { i / 12 * R, 0, 0.4 + 0.4 * math.sin(a), -0.1 + back - 1.2 * big ^ 0.3 * math.cos(a), free = 1, e = "lin" })
		end
		return out
	end
	local raised = { Jaw = { { 0, -16, 0, 0 } }, Neck = { { 0, -low * 0.4 - 12, 0, 0 } }, Head = { { 0, low * 0.3 + 12, 0, 0 } }, Body = { { 0, 0, 0, 0, y = 0.05 } } } :: Keys
	if o.tail > 0 then
		raised.Tail1 = { { 0, 24, 0, 0 } }
	end
	clip("run", {
		length = R, loop = true, fade = 0.1, keys = raised, faces = { { 0, "angry" } },
		waves = hair({ { "Body", "rx", 10, R }, { "Body", "y", 0.32 * big, R, 0.2 }, { "Chest", "rx", 9, R, 0.1 }, { "Hips", "rx", -14, R, 0.1 }, { "Neck", "rx", 8, R, 0.5 } }, 12, R),
		cues = { { 0.05, "step" }, { R * 0.6, "step" } },
	}, { LegFL = stride(0, 0), LegFR = stride(0.1, 0), LegBL = stride(0.52, 0.1), LegBR = stride(0.6, 0.1) })

	clip("hurt", {
		length = 0.46, fade = 0.04,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.08, 8, 12, 8, y = -0.3, z = 0.45, e = "out" }, { 0.46, 0, 0, 0 } }, Neck = { { 0, -low, 0, 0 }, { 0.08, -low - 16, 26, 0, e = "out" }, { 0.46, -low, 0, 0 } },
			Head = { { 0, low * 0.7, 0, 0 }, { 0.1, low * 0.7 + 10, 14, -16, e = "out" }, { 0.46, low * 0.7, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 0.08, -34, 0, 0, e = "out" }, { 0.46, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" } },
	})
	-- the front legs give way first. It tries to rise once more, and falls on its side
	do
		local function give(at: number, x: number, z: number): { any }
			return { { 0, 0, 0, 0 }, { at - 0.1, 0, 0, 0 }, { at + 0.25, x, tall * 0.3, z, free = 1 }, { 1.5, x * 1.4, tall * 0.42, z * 1.3, free = 1 } }
		end
		local down = tall * 0.62
		clip("fall", {
			length = 1.6, hold = true, fade = 0.06,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.12, 7, 0, 0, y = 0.1, e = "out" }, { 0.42, -15, 0, 4, y = -down * 0.55, e = "in" }, { 0.72, -7, 0, 8, y = -down * 0.32, e = "out" }, { 1.02, -4, 6, 58, y = -down, e = "in" }, { 1.12, -4, 6, 54, y = -down * 0.94 }, { 1.24, -4, 6, 60, y = -down, e = "in" }, { 1.6, -4, 6, 60, y = -down } },
				Neck = { { 0, -low, 0, 0 }, { 0.42, -low - 12, 0, 0 }, { 0.72, -low + 16, 10, 0, e = "out" }, { 1.05, -low - 22, 0, 0, e = "in" }, { 1.6, -low - 24, 0, 0 } },
				Head = { { 0, low * 0.7, 0, 0 }, { 0.72, low * 0.7 - 12, 0, 0 }, { 1.08, 14, 0, -14, e = "in" }, { 1.6, 14, 0, -14 } },
				Jaw = { { 0, 0, 0, 0 }, { 0.12, -30, 0, 0, e = "out" }, { 0.72, -34, 0, 0 }, { 1.2, -9, 0, 0 }, { 1.6, -9, 0, 0 } },
			},
			faces = { { 0, "hurt" }, { 1.1, "blink" } }, cues = { { 0.42, "thud" }, { 1.02, "thud" } },
		}, { LegFL = give(0.24, -0.1, 0.3), LegFR = give(0.28, 0.1, 0.4), LegBL = give(0.76, -0.2, -0.2), LegBR = give(0.8, 0.2, -0.3) })
	end
	-- it does not wag. It lifts its head and calls, and the stone answers
	if o.howl ~= 0 then
		local up = o.howl or 46
		clip("happy", {
			length = 2.6, loop = true,
			waves = hair(tail({ { "Neck", "ry", 5, 2.6 }, { "Jaw", "rx", 2.5, 0.13 }, { "Body", "y", 0.04, 1.3 } }, 7, 2.6), 5, 0.65),
			keys = {
				Body = { { 0, 6, 0, 0, y = -0.2, z = 0.2 }, { 0.5, 11, 0, 0, y = -0.28, z = 0.3 }, { 2.1, 11, 0, 0, y = -0.28, z = 0.3 }, { 2.6, 6, 0, 0, y = -0.2, z = 0.2 } },
				Neck = { { 0, 8, 0, 0 }, { 0.5, up, 0, 0, e = "out" }, { 2.1, up - 4, 0, 0 }, { 2.6, 8, 0, 0 } },
				Head = { { 0, 4, 0, 0 }, { 0.5, up * 0.42, 0, 0, e = "out" }, { 2.1, up * 0.42, 0, 0 }, { 2.6, 4, 0, 0 } },
				Jaw = { { 0, -6, 0, 0 }, { 0.45, -30, 0, 0, e = "out" }, { 1.9, -34, 0, 0 }, { 2.3, -6, 0, 0 }, { 2.6, -6, 0, 0 } },
			},
			faces = { { 0, "angry" } }, cues = { { 0.4, "howl" } },
		})
	end
	return clip
end

-- how strongly a clip runs right now: comes in between a and b, leaves between y and z. 0 when it does not run
function Grim.when(c: any, name: string, a: number, b: number, y: number, z: number): number
	local now = c.clip(name)
	return if now then Ease.at(now, a, b) * (1 - Ease.at(now, y, z)) else 0
end

-- the same movement faster or slower: every time in it is multiplied by k
function Grim.pace(def: any, k: number): any
	local function times(list: any): any
		local out = {}
		for i, row in list do
			local copy = table.clone(row)
			copy[1] = row[1] * k
			out[i] = copy
		end
		return out
	end
	local out = table.clone(def)
	for _, one in { "length", "hit", "hold" } do
		if type(out[one]) == "number" then
			out[one] *= k
		end
	end
	for _, one in { "faces", "cues" } do
		if out[one] then
			out[one] = times(out[one])
		end
	end
	if out.keys then
		local keys = {}
		for bone, list in out.keys do
			keys[bone] = times(list)
		end
		out.keys = keys
	end
	return out
end

return Grim
