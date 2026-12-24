--!strict
-- What Dob's attacks look like: drum waves that ripple out, a belly that bounces, giant mallets from the sky.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Ease = Kit.Ease

local GOLD, PALE, DEEP = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84"), Color3.fromHex("8A5A12")
local RED, HIDE, POST, IRON = Color3.fromHex("8E2A30"), Color3.fromHex("A8977A"), Color3.fromHex("4A2F26"), Color3.fromHex("3E3D4B")

local HALF = { 0, 0.5 }
local ECHO, SKIN = { DEEP, GOLD }, { GOLD, PALE }

-- one drum wave: dust and gold light that roll outward, with a thinner echo behind them
local function wave(d: any, at: CFrame, r: number, reach: number, tall: number)
	if r <= 0.5 or r > reach + 1.5 then
		return
	end
	local k = math.clamp((reach + 1.5 - r) / 6, 0, 1)
	Blow.swell(d, at, r, tall, "bell", k, tall)
	Blow.hoop(d, at * CFrame.new(0, 0.3, 0), r - 2.6, 0.5, ECHO, 0.7 * k, "soft")
end

-- a note that hops along
local function note(d: any, at: CFrame, size: number, color: Color3, alpha: number)
	d:ball(at, Vector3.new(0.5, 0.38, 0.38) * size, color, alpha)
	d:box(at * CFrame.new(0.2 * size, 0.5 * size, 0), Vector3.new(0.09, 1.0, 0.09) * size, color, alpha)
	d:box(at * CFrame.new(0.42 * size, 0.86 * size, 0) * CFrame.Angles(0, 0, -0.7), Vector3.new(0.52, 0.12, 0.09) * size, color, alpha)
end

-- flash and flying notes where the mallet meets the drum
local function beat(d: any, belly: CFrame, t: number, size: number, seed: number)
	if t < 0 or t > 0.6 then
		return
	end
	local k = Ease.pop(t / 0.4, 0.1)
	d:ring(belly * CFrame.Angles(math.rad(90), 0, 0), 2 + t * 14 * size, 0.5 * (1 - t / 0.6), PALE, (1 - t / 0.6))
	d:ball(belly, Vector3.new(3.4, 3.4, 0.6) * size * k, PALE, 0.7 * k)
	d:light(belly.Position, GOLD, 24 * size, 2.2 * k)
	local n = if d.low then 3 else 6
	for i = 1, n do
		local a = i / n * 2 * math.pi + seed
		local go = Ease.outQuad(t / 0.6) * 5 * size
		note(d, belly * CFrame.new(math.cos(a) * go, math.sin(a) * go + 0.5, -go * 0.5), 1.1 * size * (1 - t / 0.6), if i % 2 == 0 then GOLD else PALE, 1 - t / 0.6)
	end
end

-- a mallet as big as a house post, head down
local function mallet(d: any, at: CFrame, alpha: number, big: number)
	d:post(at * CFrame.new(0, 7.4 * big, 0), 0.8 * big, 9 * big, POST, alpha, "wood")
	for i = 0, 1 do
		d:post(at * CFrame.new(0, (5.6 + 3.2 * i) * big, 0), 1.1 * big, 0.5 * big, IRON, alpha, "smooth")
	end
	-- the head lies on its side: a log in old hide, bound with iron at both ends, with a spike below
	local head = at * CFrame.new(0, 1.9 * big, 0) * CFrame.Angles(math.rad(90), 0, 0)
	d:post(head, 3.5 * big, 5 * big, HIDE, alpha, "cloth")
	for side = -1, 1, 2 do
		d:post(head * CFrame.new(0, side * 2.1 * big, 0), 3.9 * big, 0.9 * big, IRON, alpha, "smooth")
		d:post(head * CFrame.new(0, side * 2.62 * big, 0), 2.2 * big, 0.3 * big, RED, alpha, "smooth")
	end
	d:post(at * CFrame.new(0, 12 * big, 0), 1.2 * big, 0.6 * big, IRON, alpha, "smooth")
end
local FALL = { Color3.fromHex("6A4A2C"), Color3.fromHex("E6CB84") }

return {
	["dob.rings"] = {
		length = 5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local belly = c.root * CFrame.new(0, 5, -3)
			for i = 0, a.count - 1 do
				local since = t - c.hit - i * a.gap
				if since >= 0 then
					local big = 1 + i * 0.35
					wave(d, c.root, since * a.speed, a.range, 1.9 + i * 0.9)
					Blow.land(d, (c.root * CFrame.new(0, 0, -3.4)).Position, since, 6 * big, "bell", c.seed + i)
					if i == a.count - 1 then
						Blow.crater(d, (c.root * CFrame.new(0, 0, -3.4)).Position, since, 6.5, 1.6, "bell", c.seed)
					end
					-- the skin of the drum throws hard rings of air forward
					for k = 0, 2 do
						local own = Ease.at(since, 0.05 * k, 0.32 + 0.08 * k)
						if own > 0 and own < 1 then
							Blow.hoop(d, belly * CFrame.new(0, 0, -5 * own) * CFrame.Angles(math.rad(90), 0, 0), (2 + 5 * own) * big, 1.1 * (1 - own), SKIN, 1 - own, if k == 0 then "hard" else "soft")
						end
					end
					beat(d, belly, since, 0.8 + i * 0.3, c.seed + i)
				elseif since > -0.4 then
					-- the drum draws breath: thin rings close in on it
					local x = 1 + since / 0.4
					d:ring(belly * CFrame.Angles(math.rad(90), 0, 0), 6 - 3.4 * x, 0.16, GOLD, x * 0.8)
				end
			end
		end,
		cues = { { "hit", "sound", "dob.boom" }, { "hit", "shake", 0.25 }, { 2.05, "sound", "dob.boom" }, { 2.05, "shake", 0.3 }, { 2.9, "sound", "dob.boom.big" }, { 2.9, "shake", 0.55 } },
	},
	["dob.bounce"] = {
		length = 2.4,
		draw = function(d: any, t: number, c: any)
			c.begin = c.begin or c.root
			local from = c.begin.Position
			local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
			local along = if gap.Magnitude > 0.1 then CFrame.lookAt(from, from + gap) else c.begin
			-- dust while he scrapes the floor
			for i = 0, 1 do
				d:sparks(along * CFrame.new(1.4, 0.3, 1.5), t - 0.36 - i * 0.32, { n = 8, seed = c.seed + i, color = HIDE, color2 = DEEP, speed = 9, up = (along * CFrame.new(0, 0.7, 1)).Position - from, spread = 0.18, gravity = 14, drag = 2, size = 0.9, life = 0.5, alpha = 0.7, mat = "smooth" })
			end
			local go = t - c.hit
			if go >= 0 and go < 0.55 then
				local x = math.clamp(go / 0.42, 0, 1)
				local len = gap.Magnitude * x
				-- the air he tears along with him
				for i = 1, if d.low then 4 else 9 do
					local s = Ease.rand(c.seed + i) * 2 - 1
					local y = 1 + 7 * Ease.rand(c.seed + i * 3)
					local head = (along * CFrame.new(s * 4.4, y, -len + 1)).Position
					local tail = (along * CFrame.new(s * 5, y * 0.8, -len + 7 + 12 * Ease.rand(i + c.seed))).Position
					d:lick(tail, tail:Lerp(head, 0.33), tail:Lerp(head, 0.66), head, 0.1, 0.9, if i % 2 == 0 then SKIN else ECHO, HALF, 1 - x * x, "soft")
				end
				d:emit("roll", along * CFrame.new(0, 0.4, -len + 2), Vector3.new(6, 0.4, 3), 1.6, 1.4 * (1 - x))
			end
			-- the bounce
			local land = go - 0.42
			if land >= 0 then
				local at = CFrame.new(c.to.X, from.Y, c.to.Z) * along.Rotation
				wave(d, at, 2 + land * 26, 15, 2.4)
				Blow.crater(d, at.Position, land, 6.5, 1.1, "stone", c.seed)
				Blow.land(d, at.Position, land, 13, "stone", c.seed + 2)
				beat(d, at * CFrame.new(0, 5, -3), land, 1.3, c.seed)
				d:sparks(at * CFrame.new(0, 0.4, 0), land, { n = 22, seed = c.seed + 9, color = GOLD, color2 = PALE, speed = 24, spread = 0.75, gravity = 46, size = 0.6, long = 2.4, life = 0.7 })
			end
		end,
		cues = { { 0.36, "sound", "dob.scrape" }, { 0.68, "sound", "dob.scrape" }, { "hit", "sound", "dob.jump" }, { 1.72, "sound", "dob.boom.big" }, { 1.72, "shake", 0.6 } },
	},
	["dob.sticks"] = {
		length = 5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for i, spot in c.spots do
				local land = c.hit + (i - 1) * a.gap
				local since = t - land
				local turn = CFrame.Angles(0, i * 1.9, 0)
				-- the last one is the finisher: twice the mallet, and the floor feels it
				local last = i == #c.spots
				local big = if last then 1.9 else 1
				if since > -0.45 and since < 0 then
					local x = 1 + since / 0.45
					local y = 46 * (1 - x * x)
					mallet(d, CFrame.new(spot + Vector3.new(0, y, 0)) * turn * CFrame.Angles(0.14 * (1 - x), 0, 0), 1, big)
					local top = spot + Vector3.new(0, y + 4 * big, 0)
					d:lick(top + Vector3.new(0, 24, 0), top + Vector3.new(0, 16, 0), top + Vector3.new(0, 8, 0), top, 0.6, 5 * big, FALL, HALF, x, "soft")
				end
				if last then
					Blow.crater(d, spot, since, 5.4, 2.2, "bell", c.seed)
				end
				if since >= 0 and since < 0.95 then
					-- it bounces off the floor, tips and fades
					local up = 5.5 * Ease.bump(math.min(1, since / 0.6))
					local fade = 1 - Ease.at(since, 0.5, 0.95)
					mallet(d, CFrame.new(spot + Vector3.new(0, up, 0)) * turn * CFrame.Angles(since * 1.5, 0, since * 0.6), fade, big)
					local at = CFrame.new(spot)
					local x = math.min(1, since / 0.45)
					d:ring(at * CFrame.new(0, 0.12, 0), a.radius * Ease.outQuad(x), 0.7 * (1 - x) + 0.05, PALE, 1 - x)
					Blow.land(d, spot, since, a.radius * (if last then 2.4 else 1.3), if last then "bell" else "stone", c.seed + i)
					d:sparks(at * CFrame.new(0, 0.3, 0), since, { n = if last then 22 else 8, seed = c.seed + i, color = GOLD, color2 = PALE, speed = 17 * big, spread = 0.7, size = 0.42 * big, long = 2, life = 0.5 })
					if last then
						wave(d, at, 1 + since * 30, 16, 3)
						d:light(spot + Vector3.new(0, 4, 0), GOLD, 34, 2.6 * (1 - x))
					end
				end
			end
		end,
		cues = { { 0.5, "sound", "dob.throw" }, { "hit", "sound", "dob.stick" }, { 1.48, "sound", "dob.stick" }, { 1.76, "sound", "dob.stick" }, { 2.04, "sound", "dob.stick" }, { 2.32, "sound", "dob.stick" }, { 2.6, "sound", "dob.boom.big" }, { "hit", "shake", 0.2 }, { 1.76, "shake", 0.2 }, { 2.32, "shake", 0.25 }, { 2.6, "shake", 0.8 } },
	},
}
