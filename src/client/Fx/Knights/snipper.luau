--!strict
-- What the Snipper's Snip looks like: two white blades close from both sides and cut the air into strips.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local S = require(script.Parent.Parent.Common.Shapes)
local Ease = Kit.Ease

local WHITE, PAPER, RED = Color3.fromHex("DCC38C"), Color3.fromHex("C9B68A"), Color3.fromHex("B03A44")
local BODY, EDGE = { Color3.fromHex("6E1420"), RED }, { WHITE, Color3.fromHex("FFF6E0") }
local CUT = { BODY, EDGE }

return {
	["snipper.attack"] = {
		length = 1.7,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local half = a.angle / 2
			local at = c.root * CFrame.new(0, 1.6, 0)
			local since = t - c.hit
			-- the blades swing shut during the last tenth of a second
			local shut = Ease.at(since, -0.12, 0.02)
			local fade = 1 - Ease.at(since, 0.05, 0.4)
			if shut > 0 and fade > 0 then
				for side = -1, 1, 2 do
					-- each blade cuts from its side to the middle: a wine red body with a bright edge
					local from = math.rad(side * half)
					Blow.arc(d, at, a.range * 0.8, from, from * (1 - shut), 3 * fade, BODY, 0.9 * fade, "soft")
					Blow.arc(d, at, a.range * 0.98, from, from * (1 - shut), 0.8 * fade, EDGE, fade, "hard")
				end
			end
			if since < 0 or since > 0.7 then
				return
			end
			-- the cut itself: two blades that cross in front of him, the second a blink later, and hang in the air for a moment
			local x = math.min(1, since / 0.42)
			local wide = a.range * 0.62
			for i, side in { -1, 1 } do
				local own = since - (i - 1) * 0.05
				if own > 0 then
					local far = Ease.outQuint(math.min(1, own / 0.09))
					local from = (at * CFrame.new(side * wide, 4.6, -a.range * 0.45)).Position
					local to = from:Lerp((at * CFrame.new(-side * wide, -1.2, -a.range * 0.7)).Position, far)
					Blow.slash(d, from, from:Lerp(to, 0.5) + at.LookVector * 1.6, to, 1.3 * (1 - x), CUT, 1 - x * x)
				end
			end
			Blow.land(d, (c.root * CFrame.new(0, 0, -a.range * 0.75)).Position, since, 5, "paper", c.seed)
			S.scraps(d, (c.root * CFrame.new(0, 1.6, -a.range * 0.6)).Position, since, { n = 14, seed = c.seed, speed = 16, up = 6, size = 0.7, life = 0.7, color = PAPER, color2 = RED, fall = 5 })
			d:light((c.root * CFrame.new(0, 2, -4)).Position, PAPER, 16, 1.8 * (1 - x))
		end,
		cues = { { 0.3, "sound", "snipper.jump" }, { "hit", "sound", "snipper.snip" }, { "hit", "shake", 0.18 } },
	},
}
