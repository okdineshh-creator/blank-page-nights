--!strict
-- Stone for the Endless Library, in the manner of the lobby outside: the hooded Wardens, arches, columns, wings and letters.
-- A mason stands somewhere in a sheet and builds from there, so everything can be put anywhere and at any size.
-- Fronts look to -z. Colours the pieces ask for: stone stoneB base trimStone hole iron gold glow pages cloth clothTrim.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Letters = require(ReplicatedStorage.Shared.Looks.Areas.Letters)

type V = { number }
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local rand = Kit.Ease.rand

local Mason = {}
Mason.__index = Mason

export type Mason = typeof(setmetatable(
	{} :: {
		s: Kit.Builder,
		cf: CFrame, -- where the mason stands
		d: number, -- the detail of what is being built: 1 always, 2 not on weak phones, 3 only on computers
		glowing: string, -- the material of `glow`
		fire: boolean, -- it also burns inside the hoods
		dye: { [string]: string }?, -- other colours for what is being built: from this name to that one
	},
	Mason
))

function Mason.new(s: Kit.Builder): Mason
	return setmetatable({ s = s, cf = CFrame.new(), d = 1, glowing = "smooth", fire = false }, Mason) :: any
end

local function turn(r: V?): CFrame
	return if r then CFrame.fromEulerAnglesYXZ(rad(r[1]), rad(r[2]), rad(r[3])) else CFrame.new()
end

-- everything inside fn is measured from this place
function Mason.put(self: Mason, x: number, y: number, z: number, r: V?, fn: () -> ())
	local keep = self.cf
	self.cf = keep * CFrame.new(x, y, z) * turn(r)
	fn()
	self.cf = keep
end

-- small things that weaker devices leave out
function Mason.fine(self: Mason, d: number, fn: () -> ())
	local keep = self.d
	self.d = math.max(keep, d)
	fn()
	self.d = keep
end

local function lay(self: Mason, kind: string, w: number, h: number, l: number, at: CFrame, color: string)
	local s = self.s
	color = self.dye and self.dye[color] or color
	local o: any = { d = self.d, mat = if color == "glow" or color == "hole" and self.fire then self.glowing else nil }
	if kind == "box" then
		s:box("Root", { w, h, l }, nil, color, o)
	elseif kind == "wedge" then
		s:wedge("Root", { w, h, l }, nil, color, o)
	elseif kind == "ball" then
		s:ball("Root", { w, h, l }, nil, color, o)
	else
		s:cyl("Root", w, h, nil, color, o)
	end
	s.shapes[#s.shapes].offset = self.cf * at
end

-- a block by its middle
function Mason.box(self: Mason, w: number, h: number, l: number, x: number, y: number, z: number, color: string, r: V?)
	lay(self, "box", w, h, l, CFrame.new(x, y, z) * turn(r), color)
end
-- a block, a ramp (tall at the back) and a round post, standing on y
function Mason.on(self: Mason, w: number, h: number, l: number, x: number, y: number, z: number, color: string, r: V?)
	lay(self, "box", w, h, l, CFrame.new(x, y, z) * turn(r) * CFrame.new(0, h / 2, 0), color)
end
function Mason.ramp(self: Mason, w: number, h: number, l: number, x: number, y: number, z: number, color: string, r: V?)
	lay(self, "wedge", w, h, l, CFrame.new(x, y, z) * turn(r) * CFrame.new(0, h / 2, 0), color)
end
function Mason.post(self: Mason, d: number, h: number, x: number, y: number, z: number, color: string, r: V?)
	lay(self, "cyl", d, h, d, CFrame.new(x, y, z) * turn(r) * CFrame.new(0, h / 2, 0), color)
end
function Mason.ball(self: Mason, w: number, h: number, l: number, x: number, y: number, z: number, color: string, r: V?)
	lay(self, "ball", w, h, l, CFrame.new(x, y, z) * turn(r), color)
end
-- a beam from a to b, w wide and t deep
function Mason.bar(self: Mason, ax: number, ay: number, az: number, bx: number, by: number, bz: number, w: number, color: string, t: number?)
	local a, b = Vector3.new(ax, ay, az), Vector3.new(bx, by, bz)
	local gap = b - a
	local len = gap.Magnitude
	if len < 1e-3 then
		return
	end
	local up = gap / len
	local x = up:Cross(if math.abs(up.Y) > 0.98 then Vector3.new(1, 0, 0) else Vector3.new(0, 1, 0)).Unit
	lay(self, "box", w, len, t or w, CFrame.fromMatrix((a + b) / 2, x, up, x:Cross(up)), color)
end

-- one letter of the ink script on the plane z, about s wide and 1.6 s high
function Mason.letter(self: Mason, i: number, x: number, y: number, z: number, s: number, color: string)
	for _, m in Letters[(i - 1) % #Letters + 1] do
		local mx, my = x + m[2] * s, y + m[3] * s
		if m[1] == "drop" then
			lay(self, "cyl", m[4] * s, 0.2 * s, 0, CFrame.new(mx, my, z) * CFrame.Angles(pi / 2, 0, 0), color)
		elseif m[1] == "leaf" then
			lay(self, "box", m[4] * s, m[4] * s, 0.2 * s, CFrame.new(mx, my, z) * CFrame.Angles(0, 0, pi / 4), color)
		else
			lay(self, "box", m[4] * s, m[5] * s, 0.2 * s, CFrame.new(mx, my, z), color)
		end
	end
end

-- a chain that hangs from a to b
function Mason.chain(self: Mason, a: V, b: V, link: number, color: string)
	local long = math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
	local n = math.max(2, math.floor(long / link))
	local lx, ly, lz = a[1], a[2], a[3]
	for i = 1, n do
		local f = i / n
		local x, y, z = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
		self:bar(lx, ly, lz, x, y, z, link * (if i % 2 == 0 then 0.46 else 0.16), color, link * (if i % 2 == 0 then 0.16 else 0.46))
		lx, ly, lz = x, y, z
	end
end

-- the stones of an arch from side to side, standing on y = 0. gone(i) says which ones have fallen
function Mason.arch(self: Mason, span: number, rise: number, thick: number, deep: number, n: number, color: string, gone: ((number) -> boolean)?)
	for i = 1, n do
		if not gone or not gone(i) then
			local a0, a1 = pi * (i - 1) / n, pi * i / n
			local a = (a0 + a1) / 2
			local ox, oy = -cos(a) * thick / 2, sin(a) * thick / 2
			self:bar(-cos(a0) * span / 2 + ox, sin(a0) * rise + oy, 0, -cos(a1) * span / 2 + ox, sin(a1) * rise + oy, 0, thick, if i % 3 == 0 then "stoneB" else color, deep + (i % 2) * deep * 0.08)
		end
	end
end

-- a fluted column, h high. broken: how much of it is left
function Mason.column(self: Mason, d: number, h: number, left: number)
	self:on(d * 1.7, d * 0.4, d * 1.7, 0, 0, 0, "base")
	self:post(d * 1.36, d * 0.36, 0, d * 0.4, 0, "trimStone")
	self:post(d, h * left, 0, d * 0.7, 0, "stone")
	self:fine(2, function()
		for k = 1, 8 do
			local a = k * pi / 4
			self:box(d * 0.2, h * left - d * 0.2, d * 0.2, sin(a) * d * 0.47, d * 0.7 + h * left / 2, cos(a) * d * 0.47, "stoneB", { 0, k * 45, 0 })
		end
	end)
	local top = d * 0.7 + h * left
	if left >= 1 then
		self:post(d * 1.3, d * 0.3, 0, top, 0, "gold")
		self:on(d * 1.66, d * 0.42, d * 1.66, 0, top + d * 0.3, 0, "trimStone")
	else
		self:post(d * 0.94, d * 0.8, d * 0.06, top - d * 0.2, 0, "stone", { 14, rand(h) * 360, 0 })
	end
end

-- a wing of stone, h high, that opens toward +x (side = 1) or -x (side = -1): rows of blades from one root
function Mason.wing(self: Mason, h: number, side: number, rows: number)
	for row = 1, rows do
		local r = ({ { 8, 0.9, 0.092, 0.05, 74 }, { 7, 0.62, 0.09, 0, 64 }, { 5, 0.38, 0.09, -0.05, 54 } })[row]
		for k = 0, r[1] - 1 do
			local t = k / (r[1] - 1)
			local long = h * r[2] * (1 - 0.42 * t * t) * (0.95 + 0.08 * rand(k * 3.1 + row))
			local color = if row == 2 then "stoneB" elseif (k + row) % 3 == 0 then "trimStone" else "stone"
			self:put(0, 0, h * (r[4] + (k % 2) * 0.012), { 0, 0, side * (8 - r[5] * t) }, function()
				self:on(h * r[3], long, h * 0.03, 0, 0, 0, color)
				self:box(h * r[3] * 0.71, h * r[3] * 0.71, h * 0.029, 0, long, 0, color, { 0, 0, 45 })
			end)
		end
	end
	self:box(h * 0.17, h * 0.17, h * 0.16, 0, h * 0.02, -h * 0.01, "stoneB", { 0, 0, 45 })
	self:box(h * 0.11, h * 0.11, h * 0.18, 0, h * 0.02, -h * 0.012, "gold", { 0, 0, 45 })
end

-- One of the Wardens: a hooded giant of stone, h high with its base. It leans on a sword like the ones at the gate, or
-- reads (book = true). Mason.Eyes: where its eyes are, for a warden 1 stud high.
Mason.Eyes = { x = 0.018, y = 0.845, z = -0.062 }
Mason.Page = { y = 0.66, z = -0.15 } -- above the open book
function Mason.warden(self: Mason, h: number, book: boolean)
	self:on(h * 0.44, h * 0.06, h * 0.4, 0, 0, 0, "base")
	self:on(h * 0.38, h * 0.09, h * 0.34, 0, h * 0.06, 0, "stoneB")
	self:on(h * 0.4, h * 0.02, h * 0.36, 0, h * 0.15, 0, "trimStone")
	self:fine(2, function()
		for k = -2, 2 do
			self:letter(k + 5 + math.floor(h), k * h * 0.066, h * 0.105, -h * 0.172, h * 0.026, "glow")
		end
	end)
	self:put(0, h * 0.17, h * 0.02, nil, function()
		-- the robe: long folds, wide at the ground
		for k = 0, 8 do
			local a = rad(k * 40)
			local r0, r1 = h * (0.135 + (k % 2) * 0.012), h * 0.07
			self:bar(sin(a) * r0, 0, cos(a) * r0 * 0.8, sin(a) * r1, h * 0.4, cos(a) * r1 * 0.8, h * 0.1, if k % 2 == 0 then "stone" else "stoneB", h * 0.06)
		end
		self:on(h * 0.17, h * 0.4, h * 0.12, 0, 0, 0, "stoneB")
		-- belt, chest and shoulders in plate
		self:on(h * 0.19, h * 0.03, h * 0.15, 0, h * 0.38, 0, "trimStone")
		self:ramp(h * 0.22, h * 0.17, h * 0.09, 0, h * 0.41, -h * 0.03, "stone", { 0, 180, 0 })
		self:on(h * 0.23, h * 0.16, h * 0.1, 0, h * 0.41, h * 0.02, "stone")
		for side = -1, 1, 2 do
			self:box(h * 0.12, h * 0.07, h * 0.15, side * h * 0.145, h * 0.565, 0, "trimStone", { 0, 0, -side * 22 })
			self:box(h * 0.1, h * 0.06, h * 0.13, side * h * 0.165, h * 0.525, 0, "stoneB", { 0, 0, -side * 30 })
			self:bar(side * h * 0.16, h * 0.53, 0, side * h * 0.15, h * 0.4, -h * 0.05, h * 0.06, "stone")
			if book then
				self:bar(side * h * 0.15, h * 0.4, -h * 0.05, side * h * 0.1, h * 0.4, -h * 0.17, h * 0.05, "stoneB")
			else
				self:bar(side * h * 0.13, h * 0.4, -h * 0.05, side * h * 0.02, h * 0.42, -h * 0.13, h * 0.05, "stoneB")
				self:box(h * 0.045, h * 0.05, h * 0.05, side * h * 0.018, h * 0.425 - side * h * 0.012, -h * 0.135, "trimStone")
			end
		end
		-- a cloak down the back
		self:ramp(h * 0.32, h * 0.6, h * 0.1, 0, 0, h * 0.09, "stoneB")
		-- the hood, dark inside
		self:put(0, h * 0.62, -h * 0.012, nil, function()
			self:on(h * 0.09, h * 0.1, h * 0.09, 0, 0, 0, "hole")
			for side = -1, 1, 2 do
				self:box(h * 0.035, h * 0.13, h * 0.13, side * h * 0.055, h * 0.05, h * 0.01, "stone", { 0, 0, side * 12 })
				self:box(h * 0.075, h * 0.03, h * 0.15, side * h * 0.028, h * 0.125, h * 0.005, "stone", { 0, 0, -side * 34 })
			end
			self:on(h * 0.12, h * 0.13, h * 0.05, 0, 0, h * 0.055, "stone")
		end)
		-- a ring of broken stone behind the head, like the edge of a coin
		self:fine(2, function()
			self:put(0, h * 0.68, h * 0.09, nil, function()
				for k = 0, 13 do
					if k ~= 3 and k ~= 9 then
						local a = k * pi / 7
						self:box(h * 0.058, h * 0.026, h * 0.02, sin(a) * h * 0.145, cos(a) * h * 0.145, 0, "trimStone", { 0, 0, -k * 360 / 14 })
					end
				end
			end)
		end)
		if book then
			-- an open book as wide as its shoulders, the covers turned to us
			self:put(0, h * 0.44, -h * 0.18, { -24, 0, 0 }, function()
				for side = -1, 1, 2 do
					self:put(0, 0, 0, { 0, side * 16, 0 }, function()
						self:box(h * 0.17, h * 0.21, h * 0.016, side * h * 0.085, 0, 0, "trimStone")
						self:box(h * 0.13, h * 0.17, h * 0.018, side * h * 0.085, 0, -h * 0.001, "stoneB")
						self:box(h * 0.16, h * 0.195, h * 0.022, side * h * 0.08, h * 0.004, h * 0.018, "pages")
						self:fine(2, function()
							self:box(h * 0.036, h * 0.036, h * 0.022, side * h * 0.152, h * 0.088, -h * 0.001, "gold", { 0, 0, 45 })
							self:box(h * 0.036, h * 0.036, h * 0.022, side * h * 0.152, -h * 0.088, -h * 0.001, "gold", { 0, 0, 45 })
						end)
						self:fine(3, function()
							self:letter(6 + side, side * h * 0.085, 0, -h * 0.01, h * 0.045, "gold")
						end)
					end)
				end
				self:box(h * 0.02, h * 0.215, h * 0.03, 0, 0, -h * 0.002, "gold")
			end)
		else
			-- the sword, point down between the feet
			self:put(0, 0, -h * 0.15, nil, function()
				self:on(h * 0.05, h * 0.36, h * 0.018, 0, h * 0.01, 0, "stoneB")
				self:on(h * 0.012, h * 0.3, h * 0.022, 0, h * 0.05, 0, "glow")
				self:box(h * 0.17, h * 0.022, h * 0.034, 0, h * 0.375, 0, "gold")
				self:on(h * 0.024, h * 0.08, h * 0.024, 0, h * 0.38, 0, "iron")
				self:box(h * 0.045, h * 0.045, h * 0.045, 0, h * 0.475, 0, "gold", { 45, 0, 45 })
			end)
		end
	end)
end

return Mason
