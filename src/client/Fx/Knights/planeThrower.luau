--!strict
-- What Paper Planes looks like: three planes loop over the arena, dive on their marks and burst into paper.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local PAPER = Color3.fromHex("C9B68A")
local TINTS = { Color3.fromHex("B03A44"), Color3.fromHex("5F9AA2"), Color3.fromHex("C98F3E") }
local TRAILS, ALONG = {}, { 0, 0.4, 0.9 }
for i, tint in TINTS do
	TRAILS[i] = { tint, PAPER }
end
local THROWN = 0.42

-- a big loop: up over the mark, back over his head, then straight down on the mark
local function loop(from: Vector3, to: Vector3, side: number, x: number): Vector3
	local gap = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local across = Vector3.new(-gap.Z, 0, gap.X).Unit * side
	local a = from + gap * 0.9 + Vector3.new(0, 17, 0) + across
	local b = from - gap * 0.35 + Vector3.new(0, 21, 0) + across * 1.6
	local n = 1 - x
	return from * n * n * n + a * 3 * n * n * x + b * 3 * n * x * x + to * x * x * x
end

return {
	["planeThrower.attack"] = {
		length = 2.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local from = (c.root * CFrame.new(0.7, 5.2, -0.8)).Position
			for i, spot in c.spots do
				local land = c.hit + (i - 1) * a.gap
				local tint = TINTS[(i - 1) % 3 + 1]
				local since = t - land
				if t > THROWN and since < 0 then
					local x = (t - THROWN) / (land - THROWN)
					local side = (i - 2) * 5
					local function place(back: number): Vector3
						return loop(from, spot + Vector3.new(0, 0.3, 0), side, math.max(0, x - back) ^ 1.25)
					end
					local nose, tail = place(0), place(0.03)
					if (nose - tail).Magnitude > 0.01 then
						local cf = CFrame.lookAt(nose, nose * 2 - tail) * CFrame.Angles(0, 0, t * 5 + i)
						for wing = -1, 1, 2 do
							d:box(cf * CFrame.Angles(0, wing * 0.26, wing * 0.24) * CFrame.new(wing * 0.42, 0, 0.3), Vector3.new(0.8, 0.07, 2.4), if wing > 0 then PAPER else tint, 1, "smooth")
						end
						d:box(cf * CFrame.new(0, -0.24, 0.5), Vector3.new(0.07, 0.5, 1.7), tint, 1, "smooth")
						local far = place(0.34)
						d:lick(far, place(0.24), place(0.12), tail, 0.06, 0.9, TRAILS[(i - 1) % 3 + 1], ALONG, 0.9, "soft")
					end
				elseif since >= 0 and since < 0.8 then
					local out = Ease.outCubic(math.min(1, since / 0.35))
					local fade = 1 - Ease.at(since, 0.08, 0.5)
					local floor = CFrame.new(spot + Vector3.new(0, 0.1, 0))
					Blow.land(d, spot, since, 5.5, "paper", c.seed + i)
					Blow.hoop(d, floor * CFrame.new(0, 0.4, 0), a.radius * (0.3 + 0.75 * out), 1.2 * fade, TRAILS[(i - 1) % 3 + 1], fade, "soft")
					-- the paper stands up like a crown, then blows away
					for k = 0, if d.low then 3 else 6 do
						local turn = floor * CFrame.Angles(0, k / 7 * 2 * math.pi + i, 0)
						local h = 3.2 * out * (1 - Ease.at(since, 0.18, 0.6))
						d:box(turn * CFrame.new(0, h * 0.45, -a.radius * (0.25 + 0.5 * out)) * CFrame.Angles(-0.7 * out - since, 0, 0), Vector3.new(0.7, h, 0.05), if k % 2 == 0 then PAPER else tint, fade, "smooth")
					end
					d:sparks(floor * CFrame.new(0, 0.6, 0), since, { n = 9, seed = c.seed + i, color = PAPER, color2 = tint, speed = 15, spread = 0.5, gravity = 20, drag = 2.2, size = 0.4, life = 0.8, mat = "smooth", kind = "box" })
				end
			end
		end,
		cues = { { 0.42, "sound", "planeThrower.throw" }, { "each", "sound", "planeThrower.burst" }, { "each", "shake", 0.12 } },
	},
}
