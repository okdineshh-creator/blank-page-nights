--!strict
-- Grandmother Crease's four attacks: a sleeve as long as the room, a flock of cranes, rings of folded paper,
-- and a letter crumpled so small that it bursts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local S = require(script.Parent.Parent.Common.Shapes)
local Ease = Kit.Ease

local WHITE, PAPER, GOLD = Color3.fromHex("DCC38C"), Color3.fromHex("C9B68A"), Color3.fromHex("C98F3E")
local RED, DEEP, TEAL = Color3.fromHex("A8323E"), Color3.fromHex("6E1E28"), Color3.fromHex("3F848C")
local TINTS = { PAPER, RED, TEAL }
local SCREEN = { { RED, DEEP }, { TEAL, Color3.fromHex("1C4A52") } } -- the light and the dark side of each fold
local FEATHER, FEATHER_FADE = {}, { 0, 0.5, 0.8 } -- what a crane leaves behind it
for _, tint in TINTS do
	FEATHER[tint] = { DEEP, tint, WHITE }
end
local CUT = { { RED, PAPER }, { WHITE } }
local BLADE = { { DEEP, RED }, { PAPER, WHITE } } -- the dark and the bright side of a folded blade

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

return {
	["grandmotherCrease.slam"] = {
		length = 2.9,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			if t < 0.2 or since > 1.5 then
				return
			end
			local tip = (base * CFrame.new(0, 0, -a.range)).Position
			-- the sleeve climbs behind her fold by fold, comes down over her head, lies there and is pulled in again
			local climb, fall = Ease.outCubic(Ease.at(since, 0.2 - c.hit, -0.3)), Ease.at(since, -0.2, 0)
			local back = Ease.smooth(Ease.at(since, 0.6, 1.05))
			local long = a.range * (0.42 * climb + 0.58 * fall ^ 1.5) * (1 - back)
			local n = if d.low then 9 else 16
			local piece = a.range / n
			local step = long / n
			local lean = math.acos(math.clamp(step / (piece * 1.2), 0, 1)) -- short means packed tight
			local lift = math.rad(118) * (1 - fall ^ 2.2)
			local ripple = 2.2 * math.max(0, 1 - since * 2.4) * (if since > 0 then 1 else 0)
			local at = base * Vector3.new(0, 6, -1.5)
			for i = 1, n do
				local turn = lift * (1 + 0.35 * i / n) -- the end hangs behind
				local mid = at + base:VectorToWorldSpace(Vector3.new(0, math.sin(turn), -math.cos(turn))) * step
				local sink = if fall > 0.98 then 2.4 else 0 -- from her shoulder down to the floor
				mid = Vector3.new(mid.X, math.max(base.Position.Y + 1.1 + ripple * math.max(0, math.sin(i * 1.1 - since * 26)), mid.Y - sink), mid.Z)
				if step > 0.05 then
					local up = i % 2 * 2 - 1
					local wide = a.radius * (0.8 + 0.8 * i / n)
					local cf = CFrame.lookAt(at:Lerp(mid, 0.5), mid, base.UpVector) * CFrame.Angles(lean * up, 0, 0)
					d:box(cf, Vector3.new(wide, 0.3, piece * 1.2), if up > 0 then RED else DEEP, 1, "cloth")
					d:box(cf * CFrame.new(0, 0.06, -piece * 0.58), Vector3.new(wide * 1.04, 0.38, 0.42), if i % 4 == 0 then GOLD else WHITE, 1, "smooth")
				end
				at = mid
			end
			-- its end is folded into a heavy point
			if long > 4 then
				local ahead = CFrame.lookAt(at, at + (if fall > 0.98 then base.LookVector else base:VectorToWorldSpace(Vector3.new(0, math.sin(lift * 1.35), -math.cos(lift * 1.35)))))
				for k = 0, 2 do
					local wide = a.radius * (1.5 - 0.36 * k)
					d:box(ahead * CFrame.new(0, 0.55 * k, 0.5 * k) * CFrame.Angles(0, math.rad(45), 0), Vector3.new(wide, 0.7, wide), if k == 1 then PAPER elseif k == 0 then DEEP else RED, 1, "cloth")
				end
			end
			-- the way it came down
			local cut = 1 - Ease.at(since, 0, 0.2)
			if fall > 0.3 and cut > 0 then
				Blow.slash(d, (base * CFrame.new(0, 24, 4)).Position, (base * CFrame.new(0, 27, -a.range * 0.62)).Position, tip + Vector3.new(0, 2, 0), 3 * cut, CUT, cut)
			end
			if since < 0 then
				return
			end
			-- the whole lane jumps, and paper blades tear out of it on both sides, from her to the end
			Blow.lane(d, base.Position, tip, since, a.radius * 1.3, "paper")
			Blow.crater(d, tip, since, a.radius * 1.5, 1.2, "paper", c.seed)
			Blow.land(d, tip, since, a.radius * 3.4, "paper", c.seed)
			if since < 0.5 then
				Blow.swell(d, CFrame.new(tip), a.radius * (0.8 + 2.4 * Ease.outCubic(since / 0.5)), 4, "paper", 1 - since / 0.5, c.seed)
			end
			local rows = if d.low then 3 else 6
			for k = 1, rows do
				local late = since - 0.035 * k
				local grown = Ease.back(Ease.at(late, 0, 0.14)) * (1 - Ease.at(late, 0.55, 0.85))
				for side = -1, 1, 2 do
					local foot = (base * CFrame.new(side * a.radius * 1.05, 0, -a.range * (k - 0.35) / rows)).Position
					Blow.shards(d, foot, base.RightVector * side - base.LookVector * 0.3, 4.6 + 2.4 * Ease.rand(k * 3 + side), grown, BLADE, 1, c.seed + k * 7 + side, 3)
				end
				d:sparks(base * CFrame.new(0, 0.6, -a.range * (k / rows - 0.1)), late, { n = 8, seed = c.seed + k, color = WHITE, color2 = RED, speed = 24, spread = 0.7, gravity = 26, drag = 1.6, size = 0.8, life = 1.1, mat = "smooth", kind = "box" })
			end
		end,
		cues = { { 0.3, "sound", "crease.fold" }, { 0.75, "sound", "crease.fold" }, { "hit", "sound", "crease.slam" }, { "hit", "sound", "any.slam" }, { "hit", "flash", 0.25 }, { "hit", "stop", 0.09 }, { "hit", "impact", 0.06 }, { "hit", "shake", 0.8 }, { 1.85, "sound", "crease.roll" } },
	},
	["grandmotherCrease.cranes"] = {
		length = 3.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local thrown = c.hit - 0.28
			for i, spot in c.spots do
				local land = c.hit + (i - 1) * a.gap
				local since = t - land
				local tint = TINTS[(i - 1) % 3 + 1]
				if t > thrown and since < 0 then
					local x = (t - thrown) / (land - thrown)
					local side = if i % 2 == 0 then 1 else -1
					local from = (base * CFrame.new(side * 3, 17, -1)).Position
					local high = base * CFrame.new(side * (6 + i * 1.5), 27 + i % 3 * 2, 2 - i)
					local function place(back: number): Vector3
						local u = math.clamp(x - back, 0, 1) ^ 1.3
						return from:Lerp(high.Position, u):Lerp(high.Position:Lerp(spot + Vector3.new(0, 0.6, 0), u), u)
					end
					local nose, tail = place(0), place(0.04)
					if (nose - tail).Magnitude > 0.02 then
						local dive = Ease.at(x, 0.6, 0.85)
						local flap = math.sin(t * 16 + i) * (1 - dive) + 1.1 * dive
						S.crane(d, CFrame.lookAt(nose, nose * 2 - tail), 2.1, flap, tint, if tint == PAPER then RED else PAPER, 1)
						d:lick(place(0.26), place(0.18), place(0.1), tail, 0.1, 1.1, FEATHER[tint] or FEATHER[PAPER], FEATHER_FADE, 1, "soft")
					end
				elseif since >= 0 and since < 0.9 then
					local out = Ease.outCubic(math.min(1, since / 0.3))
					local gone = 1 - Ease.at(since, 0.12, 0.6)
					local floor = CFrame.new(spot + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, i, 0)
					d:ring(floor, a.radius * (0.3 + 0.75 * out), 0.9 * gone, WHITE, gone)
					Blow.land(d, spot, since, a.radius * 1.3, "paper", c.seed + i)
					-- the crane bursts open into sharp folds that stand in the floor
					for k = 1, if d.low then 3 else 5 do
						local turn = CFrame.new(spot) * CFrame.Angles(0, i + k * 1.257, 0)
						local tall = a.radius * (0.8 + 0.3 * (k % 2)) * Ease.back(math.min(1, since / 0.14)) * gone
						S.spike(d, c, (turn * CFrame.new(0, -0.2, -a.radius * 0.28)).Position, 0.9, tall, 0.6, turn.LookVector, DEEP, tint, PAPER, 1)
					end
					d:sparks(spot + Vector3.new(0, 1, 0), since, { n = 6, seed = c.seed + i, color = PAPER, color2 = tint, speed = 16, spread = 0.5, gravity = 22, drag = 2, size = 0.55, life = 0.8, mat = "smooth", kind = "box" })
				end
			end
		end,
		cues = { { 0.2, "sound", "crease.fold" }, { 0.82, "sound", "crease.cranes" }, { "each", "sound", "crease.burst" }, { "each", "shake", 0.2 } },
	},
	["grandmotherCrease.unfold"] = {
		length = 4.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for ring = 0, (a.count or 1) - 1 do
				local since = t - c.hit - ring * a.gap
				local r = since * a.speed
				if since > 0 and r < a.range + 6 then
					local fade = 1 - Ease.at(r, a.range - 8, a.range + 6)
					local floor = c.root * CFrame.new(0, 0.12, 0)
					-- a folding screen runs outward: tall pleats of heavy paper, hanging over the way they run, dust under them
					local n = if d.low then 14 else 26
					local wide = 2 * math.pi * r / n
					local tall = (5 + ring * 1.4) * math.min(1, since * 5) * (0.5 + 0.5 * fade)
					for i = 1, n do
						local way = if i % 2 == 0 then 1 else -1
						local pleat = floor * CFrame.Angles(0, i / n * 2 * math.pi, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(-0.42, way * 0.62, 0)
						local h = tall * (0.92 + 0.12 * math.sin(i * 2.1 + since * 9))
						d:box(pleat * CFrame.new(0, h / 2, 0), Vector3.new(wide * 1.2, h, 0.16), SCREEN[ring % 2 + 1][i % 2 + 1], fade, "smooth")
						d:box(pleat * CFrame.new(0, h, 0), Vector3.new(wide * 1.22, 0.3, 0.26), if i % 6 == 0 then GOLD else PAPER, fade, "smooth")
					end
					Blow.swell(d, floor, r + 0.8, 2.4, "paper", fade, ring)
				end
				Blow.land(d, c.root.Position, since, 9, "paper", c.seed + ring)
				if since >= 0 and since < 0.5 then
					d:light(c.root.Position + Vector3.new(0, 6, 0), PAPER, 36, 2.4 * (1 - since * 2))
					d:sparks(c.root.Position + Vector3.new(0, 3, 0), since, { n = 14, seed = c.seed + ring, color = PAPER, color2 = GOLD, speed = 26, spread = 0.7, gravity = 24, drag = 1.6, size = 0.7, life = 1, mat = "smooth", kind = "box" })
				end
			end
		end,
		cues = { { 0.6, "sound", "crease.fold" }, { "hit", "sound", "crease.unfold" }, { "hit", "shake", 0.4 }, { 2.1, "sound", "crease.unfold" }, { 2.1, "shake", 0.5 } },
	},
	["grandmotherCrease.crumple"] = {
		length = 3.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = c.root
			local since = t - c.hit
			if since < 0 then
				-- every loose sheet in the room is pulled in and crushed
				local x = Ease.at(t, 0.3, c.hit)
				for i = 1, if d.low then 9 else 20 do
					local own = (x * 2.2 + Ease.rand(i * 2.3)) % 1
					local r = a.radius * 1.4 * (1 - own * own)
					local turn = i * 2.4 + own * 3.4
					local cf = base * CFrame.new(math.cos(turn) * r, 1.6 + Ease.rand(i) * 5 * (1 - own * 0.4), math.sin(turn) * r) * CFrame.Angles(t * 6 + i, t * 5, i)
					local w = 1.7 * (1 - own * 0.6) * math.min(1, x * 6)
					d:box(cf, Vector3.new(w, 0.07, w * 1.3), TINTS[i % 3 + 1], 0.95 * math.min(1, own * 6), "smooth")
				end
				for k = 0, 1 do
					local own = (t * 1.5 + k * 0.5) % 1
					d:ring(base * CFrame.new(0, 0.12, 0), a.radius * (1 - own), 0.4 * own, PAPER, own * x)
				end
				return
			end
			local out = Ease.outCubic(math.min(1, since / 0.32))
			local gone = 1 - Ease.at(since, 0.3, 0.95)
			local floor = base * CFrame.new(0, 0.14, 0)
			Blow.land(d, base.Position, since, 13, "paper", c.seed)
			Blow.crater(d, base.Position, since, 8, 1.7, "paper", c.seed)
			if gone > 0 then
				-- a folded star as wide as the blow, points first
				local n = if d.low then 8 else 14
				for layer = 0, 1 do
					for i = 1, n do
						local leaf = floor * CFrame.Angles(0, (i + layer * 0.5) / n * 2 * math.pi, 0) * CFrame.new(0, 0.4, -1.5) * CFrame.Angles(-(1.32 - layer * 0.55) - 0.12 * (1 - gone), 0, 0)
						local long = a.radius * (if layer == 0 then 0.96 else 0.8) * out
						d:cone(leaf, 1.9 * (0.4 + 0.6 * gone), long, if layer == 0 then (if i % 2 == 0 then RED else DEEP) else (if i % 2 == 0 then PAPER else TEAL), gone)
					end
				end
				Blow.swell(d, floor, a.radius * (0.4 + 0.85 * out), 5, "paper", gone, c.seed)
				d:light(base.Position + Vector3.new(0, 6, 0), PAPER, 44, 3.4 * gone)
			end
			d:sparks(base.Position + Vector3.new(0, 5, 0), since, { n = 34, seed = c.seed, color = PAPER, color2 = RED, speed = 34, spread = 0.7, gravity = 24, drag = 1.3, size = 0.95, life = 1.5, mat = "smooth", kind = "box" })
		end,
		cues = {
			{ 0.5, "sound", "crease.fold" }, { 0.9, "sound", "crease.fold" }, { 1.3, "sound", "crease.fold" }, { "hit", "sound", "crease.crumple" },
			{ "hit", "stop", 0.08 }, { "hit", "impact", 0.06 }, { "hit", "shake", 0.8 },
		},
	},
}
