--!strict
-- What Open Door looks like: light leaks out of the belly, then a roaring cone of fire.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blaze = require(script.Parent.Parent.Bosses.Parts.blaze)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local LIGHT, FIRE = Color3.fromHex("FFC469"), Color3.fromHex("E8601F")
local LEAK, OUT = { FIRE, LIGHT }, { 0.9, 0 }
local ROAR = 0.42

return {
	["furnaceGuard.attack"] = {
		length = 2.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < 0 then
				-- thin rays push out between the door and the frame
				local heat = Ease.at(t, 0.25, c.hit - 0.1)
				local door = c.from
				for i = 1, if d.low then 2 else 4 do
					local turn = door * CFrame.Angles(0, 0, i * 1.6 + math.floor(t * 9) * 0.7)
					local long = (0.6 + 1.8 * heat) * (0.5 + 0.5 * math.abs(math.sin(t * 13 + i * 3)))
					local a1, b1 = (turn * CFrame.new(0, 0.8, 0.1)).Position, (turn * CFrame.new(0, 0.8 + long, -0.8)).Position
					d:lick(a1, a1:Lerp(b1, 0.33), a1:Lerp(b1, 0.66), b1, 0.7 * heat, 0.1, LEAK, OUT, 0.8 * heat, "soft")
				end
				d:emit("embers", door, Vector3.new(1.4, 0.4, 1.4), 1, heat)
				d:light(door.Position, FIRE, 8 + 10 * heat, 1.6 * heat)
				return
			end
			c.begin = c.begin or (c.root * CFrame.new(0, 2.9, -2.2))
			local mouth: CFrame = c.begin
			local floor = mouth * CFrame.new(0, -2.78, 0)
			local on = if since < ROAR then 1 else 1 - Ease.at(since, ROAR, ROAR + 0.2)
			local reach = a.range * Ease.outQuad(math.min(1, since / 0.16))
			-- a stream of fire out of his belly, and flames that run over the floor to both sides of it
			if on > 0 then
				local far = (mouth * CFrame.new(0, -1.6, -reach * 0.8)).Position
				Blaze.jet(d, mouth.Position, far, 1.9, t, on)
				d:light((mouth * CFrame.new(0, 1, -8)).Position, FIRE, 30, 2.4 * on)
			end
			Blaze.wave(d, floor, since, t, { range = a.range, angle = a.angle, tall = 4.8, sweep = 0, time = 0.42, lanes = 5, seed = c.seed })
			Blow.land(d, (floor * CFrame.new(0, 0, -3)).Position, since, 6, "fire", c.seed)
			d:sparks(mouth * CFrame.Angles(-math.pi / 2, 0, 0), since, { n = 16, seed = c.seed, color = LIGHT, color2 = FIRE, speed = 42, spread = 0.24, gravity = 12, drag = 1.8, size = 0.26, long = 2.4, life = 0.9 })
		end,
		cues = { { 0.3, "sound", "furnaceGuard.rattle" }, { "hit", "sound", "furnaceGuard.roar" }, { "hit", "flash", 0.16 }, { "hit", "shake", 0.45 }, { 2.06, "sound", "furnaceGuard.shut" } },
	},
}
