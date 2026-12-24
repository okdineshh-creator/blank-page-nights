--!strict
-- The light a dropped beast stands in. Its colour says how rare the beast is: grey common, green uncommon, purple rare,
-- gold legendary. It lies under the beast's own aura. The last line of a look: Tier(s, "common", { wide = 2, tall = 3.4 }).
local Kit = require(script.Parent.Parent.Parent.Parent.Kit)
local Ease, Blaze = Kit.Ease, Kit.Blaze

local hex = Color3.fromHex
local UP = Vector3.new(0, 1, 0)
local WISP, LINE = { 0, 0.55, 0.4, 0 }, { 0, 1, 1, 0 }

-- smoke: deep to light. n and few: how many wisps on a strong and on a weak phone. flames: tongues of coloured fire behind it
type Look = { smoke: { Color3 }, line: { Color3 }, spark: Color3, n: number, few: number, flames: number, tone: any? }
local TIERS: { [string]: Look } = {
	common = { smoke = { hex("3A3B42"), hex("7C7F88"), hex("A9ACB4") }, line = { hex("6F727B"), hex("A9ACB4") }, spark = hex("B9BCC4"), n = 5, few = 3, flames = 0 },
	uncommon = { smoke = { hex("12361F"), hex("2F8A4C"), hex("7CCB86") }, line = { hex("2F8A4C"), hex("7CCB86") }, spark = hex("8FE09A"), n = 7, few = 3, flames = 0 },
	rare = {
		smoke = { hex("26104A"), hex("6B35B8"), hex("A97BEA") }, line = { hex("6B35B8"), hex("A97BEA") }, spark = hex("C3A0F5"), n = 7, few = 3, flames = 3,
		tone = {
			edge = { hex("5A2799"), hex("37165F"), hex("180A2E"), hex("0C0714") }, body = { hex("C08CF5"), hex("8440D8"), hex("4A1C94"), hex("1E0B40") },
			heart = { hex("E2CCFA"), hex("BB8CF2"), hex("8440D8") }, glow = hex("8440D8"), vein = { hex("26104A"), hex("6B35B8"), hex("A97BEA"), hex("D9C2F7") },
		},
	},
	legendary = {
		smoke = { hex("3E2706"), hex("A8720F"), hex("E2B54A") }, line = { hex("A8720F"), hex("E2B54A") }, spark = hex("F2CB66"), n = 8, few = 3, flames = 5,
		tone = {
			edge = { hex("9A5F0A"), hex("653A07"), hex("2A1806"), hex("140C06") }, body = { hex("F5CB62"), hex("DB9A1E"), hex("9A5F0A"), hex("3E2706") },
			heart = { hex("FBE8B4"), hex("F2CB66"), hex("DB9A1E") }, glow = hex("DB9A1E"), vein = { hex("3E2706"), hex("A8720F"), hex("E2B54A"), hex("F7DF9E") },
		},
	},
}

-- how much stronger it burns while the beast strikes
local LOUD = { "attack", "special", "ultimate", "appear", "happy" }

return function(s: Kit.Builder, tier: string, o: { wide: number, tall: number })
	local look = TIERS[tier]
	local wide, tall = o.wide, o.tall
	s:aura(function(d, t, c)
		local gone = c.clip("fall")
		local on = c.power * (1 - (if gone then Ease.at(gone, 0.4, 1.3) else 0))
		if on < 0.03 then
			return
		end
		local loud = 0
		for _, name in LOUD do
			if c.clip(name) then
				loud = 1
			end
		end
		local floor: Vector3 = c.root.Position
		-- smoke climbs out of the floor around its feet and curls in over it
		for i = 1, if d.low then look.few else look.n do
			local own = t * (0.3 + 0.12 * loud) + i * 0.618
			local x, seed = own % 1, i * 5 + math.floor(own) * 3
			local a = i * 2.4 + math.floor(own) * 1.1 + t * 0.3 -- 2.4: every wisp stands far from the one before
			local r = wide * (0.85 + 0.35 * Ease.rand(seed))
			local high = tall * (0.45 + 0.4 * Ease.rand(seed + 1)) * (0.35 + 0.65 * x)
			local function spot(turn: number, k: number, y: number): Vector3
				return floor + Vector3.new(math.sin(a + turn) * r * k, y, math.cos(a + turn) * r * k)
			end
			d:lick(spot(0, 1, 0.05), spot(0.35, 1.12, high * 0.35), spot(0.6, 0.8, high * 0.7), spot(1.05, 0.72, high), wide * 0.6 * (1 - 0.4 * x), wide * 0.2, look.smoke, WISP, math.sin(x * math.pi) * (0.8 + 0.2 * loud) * on, "soft")
		end
		-- a thin line of light runs around it on the floor, in three pieces
		if not d.low then
			for i = 0, 2 do
				local a = t * 0.55 + i * 2.094
				local r = wide * 1.12
				local function edge(turn: number, k: number): Vector3
					return floor + Vector3.new(math.sin(a + turn) * r * k, 0.07, math.cos(a + turn) * r * k)
				end
				d:lick(edge(0, 1), edge(0.42, 1.09), edge(0.86, 1.09), edge(1.28, 1), 0.11, 0.11, look.line, LINE, (0.8 + 0.2 * loud) * on, "soft")
			end
		end
		d:light(floor + UP * 0.9, look.spark, wide * 4, (0.5 + 0.4 * loud) * on)
		d:motes(c.root, t, { n = if d.low then 2 else 3 + look.flames, radius = wide * 1.15, height = tall * 0.9, color = look.spark, size = 0.09, period = 3.2, alpha = 0.8 * on })
		-- the rare ones burn in their colour, behind them
		local flames = if d.low then math.min(1, look.flames) else look.flames
		for i = 1, flames do
			local own = t * 0.9 + i / flames
			local a = math.rad((i - (flames + 1) / 2) * 34)
			local foot = (c.root * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, wide * 0.95)).Position
			Blaze.tongue(d, foot, UP, tall * (0.34 + 0.2 * Ease.rand(i * 3 + math.floor(own))) * (1 + 0.35 * loud) * on, own % 1, t, i + math.floor(own) * 2, look.tone, true)
		end
	end)
end
