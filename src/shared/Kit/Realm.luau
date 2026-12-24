--!strict
-- The beast's own world. While a deep ultimate plays, painted paper rolls down all around the fight, ink runs over the
-- floor, and at the end both run back and the real place is there again. Only the one who called the beast sees it.
--
-- An effect asks for it in its scene:
--   realm = { sky = { "FFE3A0", "FF8F6B", "3B2A78" },      from the horizon up
--             floor = { "27458F", "3C6CC4", "5B4AA8" },    the ground, then the brush strokes on it
--             things = function(d, t, c) ... end }         what stands on the horizon. t: the scene's clock
-- c.realm says where: at (middle of the floor, facing the enemies), radius, height, open (how far the ink on the floor has
-- run, 0 to 1), sky (how far the paper behind the enemies is down, 0 to 1). Let things rise with `sky`.
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)

type Draw = DrawModule.Draw
export type Look = { sky: { any }, floor: { any }, things: any?, rim: any? }
export type Place = { at: CFrame, from: Vector3, radius: number, height: number, open: number, sky: number }

local Realm = {}
Realm.Radius = 58
Realm.Height = 72
Realm.Open = 0.5 -- seconds until everything is painted
Realm.Close = 0.62 -- and until it is gone

local TAU = 2 * math.pi
local UP = Vector3.new(0, 1, 0)
local PAPER, CORE = Color3.fromHex("FBF4E2"), Color3.fromHex("C9B48A")
local DOWN = CFrame.Angles(math.rad(-90), 0, 0) -- a sheet that looks at the floor
local STAND = CFrame.Angles(math.rad(90), 0, 0) -- a round piece that stands on its edge

-- "FFE3A0" or Color3, turned into colours once
local known: { [any]: { Color3 } } = setmetatable({}, { __mode = "k" }) :: any
local function colors(list: { any }): { Color3 }
	local out = known[list]
	if not out then
		out = {}
		for i, c in list do
			out[i] = if type(c) == "string" then Color3.fromHex(c) else c
		end
		known[list] = out
	end
	return out
end
Realm.colors = colors

-- at: middle of the floor, facing the enemies. from: where the ink starts to run, the caster's feet.
function Realm.place(at: CFrame, from: Vector3): Place
	return { at = at, from = Vector3.new(from.X, at.Position.Y, from.Z), radius = Realm.Radius, height = Realm.Height, open = 0, sky = 0 }
end

-- How far the ink on the floor has run, 0 to 1. t: seconds since it began. left: seconds until it is over.
function Realm.share(t: number, left: number): number
	return Ease.outQuad(Ease.at(t, 0, Realm.Open - 0.06)) * (1 - Ease.inQuad(1 - math.clamp(left / Realm.Close, 0, 1)))
end

-- The circle the ink covers right now: its middle and how far it reaches.
function Realm.blot(place: Place, share: number): (Vector3, number)
	return place.from:Lerp(place.at.Position, share), (place.radius + 3) * share
end

-- How far a sheet is down. far: 0 behind the enemies, 1 behind the caster.
function Realm.down(open: number, close: number, far: number): number
	return Ease.smooth(Ease.at(open, 0.4 * far, 0.6 + 0.4 * far)) * (1 - Ease.smooth(Ease.at(close, 0.3 * far, 0.7 + 0.3 * far)))
end

local cap: { [any]: { Color3 } } = setmetatable({}, { __mode = "k" }) :: any -- the ceiling has the top colour of the sky

function Realm.draw(d: Draw, look: Look, place: Place, t: number, left: number)
	local open, close = Ease.at(t, 0, Realm.Open), 1 - math.clamp(left / Realm.Close, 0, 1)
	local share = Realm.share(t, left)
	place.open, place.sky = share, Realm.down(open, close, 0)
	if share <= 0.002 then
		return
	end
	local sky, floor = colors(look.sky), colors(look.floor)
	local at, R, H = place.at, place.radius, place.height
	local mid = at.Position
	-- the floor: a blot that runs out from the caster, with a ragged edge while it moves
	local spot, reach = Realm.blot(place, share)
	local rim: Color3 = if look.rim then colors({ look.rim })[1] else sky[1]
	d:post(CFrame.new(spot + UP * 0.06), reach * 2, 0.24, floor[1], 1, "smooth")
	if share < 0.995 then
		for i = 1, if d.low then 8 else 18 do
			local r1, r2 = Ease.rand(i * 3.7), Ease.rand(i * 5.3 + 2)
			local a = (i + r1 * 0.7) / 18 * TAU
			local out = reach * (0.97 + 0.1 * r2)
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			d:post(CFrame.new(spot + dir * out + UP * 0.05), (4 + 10 * r1) * math.min(1, share * 4), 0.22, floor[1], 1, "smooth")
			d:post(CFrame.new(spot + dir * (out + 5 + 4 * r2) + UP * 0.05), 1 + 2.4 * r2, 0.22, floor[1], 1, "smooth")
		end
		d:ring(CFrame.new(spot + UP * 0.24), reach, 1.1, rim, 0.9)
	end
	-- brush strokes that stay on it
	if #floor > 1 and not d.low then
		for i = 1, 13 do
			local r1, r2 = Ease.rand(i * 7.1 + 1), Ease.rand(i * 2.9 + 4)
			local a, r = i * 2.4, R * (0.2 + 0.72 * math.sqrt((i - 0.5) / 13))
			local cf = at * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.19 + 0.004 * (i % 3), -r)
			if (cf.Position - spot).Magnitude < reach then
				d:ball(cf * CFrame.Angles(0, (r1 - 0.5) * 0.6, 0), Vector3.new(12 + 16 * r1, 0.05, 1.4 + 2.6 * r2), floor[2 + i % (#floor - 1)], 0.8, "smooth")
			end
		end
	end
	-- the sky: sheets that unroll from above, first behind the enemies where everybody looks, last behind the caster
	local n = if d.low then 12 else 20
	local wide = 2 * R * math.tan(math.pi / n) * 1.02
	for i = 1, n do
		local a = (i - 0.5) / n * TAU
		local far = math.abs(((a + math.pi) % TAU) - math.pi) / math.pi -- 0 behind the enemies, 1 behind the caster
		local x = Realm.down(open, close, far)
		if x > 0.004 then
			local cf = at * CFrame.Angles(0, -a, 0) * CFrame.new(0, H / 2, -R) * CFrame.Angles(0, math.pi, 0)
			d:sheet(cf, wide, H, sky, 1, 1 - x, 1)
			if x < 0.996 then -- the roll at its lower edge
				local roll = cf * CFrame.new(0, H * (0.5 - x), -1.1) * CFrame.Angles(0, 0, math.rad(90))
				d:post(roll, 1.5 + 2.2 * (1 - x), wide * 1.01, PAPER, 1, "smooth")
				d:post(roll, 1 + 1.2 * (1 - x), wide * 1.04, CORE, 1, "smooth")
			end
		end
	end
	local top = cap[sky]
	if not top then
		top = { sky[#sky] }
		cap[sky] = top
	end
	local lid = 2 * (R + 2) * Ease.outCubic(Ease.at(t, 0, 0.2)) * (1 - Ease.inCubic(close))
	d:sheet(CFrame.new(mid + UP * (H - 0.3)) * at.Rotation * DOWN, lid, lid, top)
end

-- ───────────── cut-outs for the horizon ─────────────
-- A place just in front of the sky. angle: degrees to the right of the enemies, seen from the caster. up: studs.
function Realm.edge(place: Place, angle: number, up: number, inside: number?): CFrame
	return place.at * CFrame.Angles(0, -math.rad(angle), 0) * CFrame.new(0, up, -(place.radius - (inside or 2.5))) * CFrame.Angles(0, math.pi, 0)
end

-- a flat round piece facing the middle: a sun, a moon, a hill whose lower half is under the floor.
-- It is moved in as far as its size needs, so its sides do not vanish behind the curved sky. nearer: studs in front of that.
function Realm.round(d: Draw, place: Place, angle: number, up: number, size: number, color: Color3, alpha: number?, nearer: number?)
	local r = math.min(size / 2, place.radius * 0.8)
	local inside = place.radius - math.sqrt(place.radius ^ 2 - r * r) + 0.6 + (nearer or 0)
	d:post(Realm.edge(place, angle, up, inside) * STAND, size, 0.2, color, alpha, "neon")
end

-- a cloud of round pieces with a flat foot, bent along the sky
function Realm.cloud(d: Draw, place: Place, angle: number, up: number, size: number, color: Color3, alpha: number?, inside: number?)
	local function at(x: number, y: number, near: number): CFrame
		return Realm.edge(place, angle + math.deg(x / place.radius), up + y, (inside or 2.5) + near)
	end
	for i = -2, 2 do
		local w = size * (0.52 - 0.1 * math.abs(i) + 0.05 * (i % 2))
		d:ball(at(i * size * 0.25, w * 0.3, 0.08 * (i + 2)), Vector3.new(w * 1.15, w, 0.5), color, alpha, "neon")
	end
	for i = -1, 1 do
		d:ball(at(i * size * 0.4, 0, 0.6), Vector3.new(size * 0.7, size * 0.2, 0.5), color, alpha, "neon")
	end
end

return Realm
