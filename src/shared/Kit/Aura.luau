--!strict
-- Ready-made aura pieces to mix. Each returns a function for s:aura(...). A look can also draw its own.
-- c.bone(name) is a bone's place in the world, c.root the ground under the model, c.power 0 to 1 how strong the aura is.
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)

type Draw = DrawModule.Draw
local Aura = {}

-- turning ring of dashes on the ground
function Aura.ring(o: { radius: number, color: Color3, dashes: number?, speed: number?, y: number?, width: number? })
	return function(d: Draw, t: number, c: any)
		local n = o.dashes or 3
		local p = c.power
		local gap = 360 / n
		for i = 1, n do
			local cf = c.root * CFrame.new(0, o.y or 0.12, 0) * CFrame.Angles(0, math.rad(i * gap) + t * (o.speed or 0.8), 0)
			d:ring(cf, o.radius, o.width or 0.14, o.color, 0.85 * p, gap * 0.72)
		end
		d:ring(c.root * CFrame.new(0, (o.y or 0.12) - 0.02, 0), o.radius * (0.82 + 0.03 * math.sin(t * 2)), 0.06, o.color, 0.5 * p)
	end
end

-- lights rising around the body
function Aura.motes(o: { n: number, radius: number, height: number, color: Color3, size: number?, period: number?, spin: number?, mat: string? })
	return function(d: Draw, t: number, c: any)
		d:motes(c.root, t, { n = o.n, radius = o.radius, height = o.height, color = o.color, size = o.size, period = o.period, spin = o.spin, alpha = c.power, mat = o.mat })
	end
end

-- flames licking up from the ground or a bone
function Aura.flame(o: { n: number, radius: number, height: number, color: Color3, tip: Color3, width: number?, bone: string?, y: number? })
	return function(d: Draw, t: number, c: any)
		local n = if d.low then math.ceil(o.n * 0.5) else o.n
		local cf = if o.bone then CFrame.new(c.bone(o.bone).Position) else c.root
		for i = 1, n do
			local s = i * 3.7
			local x = (t * (0.9 + 0.5 * Ease.rand(s)) + Ease.rand(s + 1)) % 1
			local a = i / n * 2 * math.pi + Ease.rand(s + 2)
			local r = o.radius * (1 - x * 0.45)
			local w = (o.width or 0.5) * (1 - x) * (0.7 + 0.6 * Ease.rand(s + 3))
			local at = cf * CFrame.new(math.cos(a) * r, (o.y or 0) + x * o.height, math.sin(a) * r)
			d:ball(at, Vector3.new(w, w * 2.4, w), o.color:Lerp(o.tip, x), (1 - x) * 0.9 * c.power)
		end
	end
end

-- small things circling the body: draw = function(d, at: CFrame, i)
function Aura.orbit(o: { n: number, radius: number, y: number, speed: number?, bob: number?, draw: (Draw, CFrame, number) -> () })
	return function(d: Draw, t: number, c: any)
		for i = 1, o.n do
			local a = i / o.n * 2 * math.pi + t * (o.speed or 1)
			local y = o.y + math.sin(t * 1.7 + i * 2) * (o.bob or 0.2)
			o.draw(d, c.root * CFrame.new(math.cos(a) * o.radius, y, math.sin(a) * o.radius) * CFrame.Angles(0, -a, 0), i)
		end
	end
end

function Aura.glow(o: { color: Color3, range: number, power: number, bone: string? })
	return function(d: Draw, t: number, c: any)
		local at = if o.bone then c.bone(o.bone).Position else (c.root * CFrame.new(0, 2, 0)).Position
		d:light(at, o.color, o.range, o.power * c.power * (0.9 + 0.1 * math.sin(t * 3)))
	end
end

return Aura
