--!strict
-- Keeps feet on the ground. Give it the keys of a clip and it adds the keys for the legs, so the body can
-- crouch, lean and jump while every foot stays where it stands, or goes exactly where you send it.
--
-- s:clip("attack", Legs.plant(s, legs, { length = 1, hit = 0.6, keys = { Body = {...} }, waves = {...} }, { LegFL = { { t, x, y, z }, ... } }))
--   legs   { LegFL = { low = "LegFLb", foot = { x, y, z } }, ... }   upper bone, lower bone, the sole from the lower bone
--   third  the clip as usual. Legs that already have keys are left alone
--   move   where a foot goes, in studs from its resting place, seen from the ground. Left out = it stays put.
--          With free = 1 in a key the foot hangs from the body instead (jumping, swimming), and x, y, z are from its place there
-- Returns the same clip, with the legs filled in.
local Ease = require(script.Parent.Ease)
local SheetModule = require(script.Parent.Sheet)

type V = { number }
export type Leg = { low: string, foot: V }
type Clip = { [string]: any }

local Legs = {}

-- how far between which two keys
local function between(keys: { any }, t: number): (any, any, number)
	local n = #keys
	if t >= keys[n][1] then
		return keys[n], keys[n], 0
	end
	for i = 2, n do
		if keys[i][1] > t then
			local a, b = keys[i - 1], keys[i]
			return a, b, if t <= a[1] then 0 else (Ease.By[b.e or "smooth"])((t - a[1]) / (b[1] - a[1]))
		end
	end
	return keys[1], keys[1], 0
end

-- place and turn of a bone at time t, from its keys and waves
local FIELD: { any } = { 2, 3, 4, "x", "y", "z" }
local CHANNEL = { rx = 1, ry = 2, rz = 3, x = 4, y = 5, z = 6 }
local function sample(clip: Clip, bone: string, t: number): CFrame
	local v = { 0, 0, 0, 0, 0, 0 }
	local keys = clip.keys[bone]
	if keys then
		local a, b, x = between(keys, t)
		for i, k in FIELD do
			v[i] = (a[k] or 0) + ((b[k] or 0) - (a[k] or 0)) * x
		end
	end
	for _, w in clip.waves or {} do
		if w[1] == bone then
			v[CHANNEL[w[2]]] += w[3] * math.sin((t / w[4] + (w[5] or 0)) * 2 * math.pi)
		end
	end
	return CFrame.new(v[4], v[5], v[6]) * CFrame.fromEulerAnglesYXZ(math.rad(v[1]), math.rad(v[2]), math.rad(v[3]))
end

-- place of a foot from its path, and how freely it hangs
local function slide(path: { any }?, t: number): (Vector3, number)
	if not path then
		return Vector3.new(), 0
	end
	local a, b, x = between(path, t)
	return Vector3.new(a[2] or 0, a[3] or 0, a[4] or 0):Lerp(Vector3.new(b[2] or 0, b[3] or 0, b[4] or 0), x), (a.free or 0) + ((b.free or 0) - (a.free or 0)) * x
end

local function angles(cf: CFrame): (number, number, number)
	local _, _, _, _, _, r02, r10, r11, r12, _, _, r22 = cf:GetComponents()
	return math.deg(math.asin(math.clamp(-r12, -1, 1))), math.deg(math.atan2(r02, r22)), math.deg(math.atan2(r10, r11))
end

-- a key whose turns never jump a full circle from the key before
local function near(last: any, t: number, x: number, y: number, z: number): any
	local key = { t, x, y, z, e = "lin" } :: any
	for i = 2, 4 do
		if last then
			key[i] += math.round((last[i] - key[i]) / 360) * 360
		end
	end
	return key
end

-- drops keys that a straight line between their neighbours already hits
local function thin(keys: { any }): { any }
	local out = { keys[1] }
	local from = 1
	for i = 3, #keys do
		local a, b = keys[from], keys[i]
		for k = from + 1, i - 1 do
			local x = (keys[k][1] - a[1]) / (b[1] - a[1])
			local off = 0
			for j = 2, 4 do
				off = math.max(off, math.abs(a[j] + (b[j] - a[j]) * x - keys[k][j]))
			end
			if off > 0.8 then
				from = i - 1
				table.insert(out, keys[from])
				break
			end
		end
	end
	table.insert(out, keys[#keys])
	return out
end

function Legs.plant(s: SheetModule.Builder, legs: { [string]: Leg }, clip: Clip, paths: { [string]: { any } }?): Clip
	local keys, move = clip.keys or {}, paths or {}
	clip.keys = keys
	local count = math.max(2, math.ceil(clip.length / 0.04))
	for name, leg in legs do
		if not keys[name] then
			local hip, low = assert(s.index[name], `{s.id}: no bone {name}`), assert(s.index[leg.low], `{s.id}: no bone {leg.low}`)
			-- bones above the hip, nearest first
			local above = {}
			local p = s.parent[hip]
			while p > 1 do
				table.insert(above, p)
				p = s.parent[p]
			end
			local still = CFrame.new()
			for i = #above, 1, -1 do
				still *= s.rest[above[i]]
			end
			local knee = s.rest[low].Position
			local foot = Vector3.new(leg.foot[1], leg.foot[2], leg.foot[3])
			local sole = still * s.rest[hip] * (knee + foot)
			local hinge = knee:Cross(foot).Unit
			local a, b = knee.Magnitude, foot.Magnitude
			local bent = math.acos(math.clamp(knee:Dot(foot) / (a * b), -1, 1))
			local up, down = {}, {}
			for i = 0, count do
				local t = clip.length * i / count
				local at = CFrame.new()
				for k = #above, 1, -1 do
					at *= s.rest[above[k]] * sample(clip, s.names[above[k]], t)
				end
				local step, free = slide(move[name], t)
				local want = (at * s.rest[hip]):PointToObjectSpace(sole + step):Lerp(knee + foot + step, free)
				local far = math.clamp(want.Magnitude, math.abs(a - b) * 1.02 + 0.01, (a + b) * 0.998)
				local angle = math.acos(math.clamp((far * far - a * a - b * b) / (2 * a * b), -1, 1)) - bent
				local fold = CFrame.fromAxisAngle(hinge, angle)
				local now = (knee + fold:VectorToWorldSpace(foot)).Unit
				local aim = want.Unit
				local axis = now:Cross(aim)
				local swing = if axis.Magnitude < 1e-5 then CFrame.new() else CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(now:Dot(aim), -1, 1)))
				table.insert(up, near(up[#up], t, angles(swing)))
				table.insert(down, near(down[#down], t, angles(fold)))
			end
			keys[name], keys[leg.low] = thin(up), thin(down)
		end
	end
	return clip
end

-- One foot's path for walking: on the ground for `stay` of the time, moving back, then through the air to the front.
-- phase 0 to 1 shifts it against the other feet. side is studs outward while in the air.
function Legs.pace(length: number, phase: number, reach: number, lift: number, stay: number?): { any }
	local hold = stay or 0.55
	local out = {}
	for i = 0, 24 do
		local x = (i / 24 + phase) % 1
		local y, z
		if x < hold then
			y, z = 0, -reach + 2 * reach * (x / hold)
		else
			local k = (x - hold) / (1 - hold)
			y, z = lift * math.sin(math.pi * k), reach - 2 * reach * Ease.smooth(k)
		end
		table.insert(out, { i / 24 * length, 0, y, z, e = "lin" })
	end
	return out
end

return Legs
