--!strict
-- The people and cats who live in an area. Each player's own device makes and moves them, so they cost the server nothing.
-- They walk their rounds, do their jobs, look at whoever comes near, wave, step aside, and cheer when a wave falls.
-- An area lists them under people in its look file. Everything above "in the game" is plain sums, so tools/world draws it too.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

export type Bit = { limb: string, kind: string, size: Vector3, cf: CFrame, color: Color3, mat: string }
export type Person = {
	spec: any, s: number, cat: boolean, at: Vector3, yaw: number, bits: { Bit }, route: { any }?, leg: number, walked: number, going: number, phase: number,
	wait: number, look: number, wave: number, hop: number, aside: Vector3, cheer: number, greeted: number, beat: number,
}
local Folk = {}

local sin, cos, abs, max, min = math.sin, math.cos, math.abs, math.max, math.min
local SEEN = 17 -- studs, closer than this and they turn their head
local HELLO = 10 -- closer than this and they wave
local ROOM = 3.4 -- closer than this and they hop aside
local FRONT = 14 -- studs, closer than this to the camera and one person fills the picture

-- picked in turn when a person does not say
local COATS = { "3D4A5C", "5C2B2E", "4A4438", "34483C", "57422F", "3A3550", "6A6152", "2F4852" }
local TRIMS = { "A08447", "8C8478", "2B2433", "7A5A38" }
local SKINS = { "E3B48E", "C98F64", "9A6847", "F0CBA6", "7A5038" }
local HAIRS = { "3A2A22", "211C22", "7E5530", "8C8680", "5E2E24", "B08A4C" }
local WEARS = { "cloak", "robe", "cloak", "armour" }
local HATS = { "hood", "bare", "tied", "bare", "wide" }

-- ───────────────────────── bodies ─────────────────────────

local ALONG = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder part lies along x, ours stand

type Pen = (string, string, number, number, number, number, number, number, string, CFrame?) -> ()

-- what they carry. "hold" is in front of the chest, "armR" is the right hand
local HOLD: { [string]: (Pen, any) -> () } = {
	books = function(add)
		for i, c in { "C4453C", "3F8E88", "E2A544" } do
			add("hold", "box", 1.5, 0.34, 1.1, 0, 0.36 * i - 0.6, 0, c, CFrame.Angles(0, i * 0.3 - 0.5, 0))
			add("hold", "box", 1.4, 0.2, 1.14, 0.06, 0.36 * i - 0.6, 0, "FFF3D6", CFrame.Angles(0, i * 0.3 - 0.5, 0))
		end
	end,
	open = function(add) -- an open book to read
		for side = -1, 1, 2 do
			add("hold", "box", 0.9, 0.1, 1.1, side * 0.42, 0, 0, "C4453C", CFrame.Angles(0.5, 0, side * 0.25))
			add("hold", "box", 0.82, 0.14, 1, side * 0.4, 0.09, 0, "FFF3D6", CFrame.Angles(0.5, 0, side * 0.25))
		end
	end,
	broom = function(add)
		add("hold", "cyl", 0.18, 4.4, 0.18, 0.4, -0.5, -0.2, "8A6242", CFrame.Angles(0.35, 0, 0.2))
		add("hold", "box", 1.3, 0.9, 0.5, 0, -2.6, -1, "E9C46A", CFrame.Angles(0.35, 0, 0.2))
	end,
	tray = function(add)
		add("hold", "cyl", 2, 0.16, 2, 0, -0.2, -0.1, "B98A5E")
		for i = 0, 2 do
			add("hold", "ball", 0.7, 0.7, 0.7, sin(i * 2.1) * 0.5, 0.15, cos(i * 2.1) * 0.5 - 0.1, "E2A05A")
		end
	end,
	brush = function(add)
		add("armR", "cyl", 0.14, 1.5, 0.14, 0, -1.5, -0.5, "8A6242", CFrame.Angles(1.3, 0, 0))
		add("armR", "ball", 0.36, 0.36, 0.36, 0, -1.3, -1.25, "4C80C8")
		add("armL", "cyl", 1.3, 0.14, 1.3, 0, -1.5, -0.3, "FFF3D6", CFrame.Angles(1.2, 0, 0))
		add("armL", "ball", 0.3, 0.3, 0.3, -0.3, -1.45, -0.42, "CB3B4C")
		add("armL", "ball", 0.3, 0.3, 0.3, 0.25, -1.3, -0.5, "4C80C8")
	end,
	rod = function(add)
		add("armR", "cyl", 0.12, 5, 0.12, 0, -1.7, -2.1, "8A6242", CFrame.Angles(1.75, 0, 0))
		add("armR", "cyl", 0.05, 5.5, 0.05, 0, -4.5, -4.5, "FFFFFF", CFrame.Angles(1.4, 0, 0))
	end,
	lantern = function(add)
		add("armR", "cyl", 0.12, 2.4, 0.12, 0, -1.4, -0.9, "6E4A34", CFrame.Angles(1.5, 0, 0))
		add("armR", "ball", 0.8, 0.8, 0.8, 0, -2, -2, "FFD98A")
	end,
	kite = function(add)
		add("armR", "cyl", 0.05, 11, 0.05, 1.6, -5.4, -4.4, "FFFFFF", CFrame.Angles(0.75, 0, 0.3))
		add("kite", "box", 2, 2, 0.12, 0, 0, 0, "CB3B4C", CFrame.Angles(0, 0, math.pi / 4))
		add("kite", "box", 1, 1, 0.16, 0, 0, 0, "F4C45C", CFrame.Angles(0, 0, math.pi / 4))
		for i = 1, 3 do
			add("tail", "box", 0.5, 0.3, 0.1, 0, -i * 0.8, 0, if i % 2 == 0 then "F4C45C" else "4A6DB4", CFrame.Angles(0, 0, i))
		end
	end,
	drum = function(add)
		add("hold", "cyl", 1.7, 1, 1.7, 0, -0.5, -0.3, "C4453C")
		add("hold", "cyl", 1.75, 0.12, 1.75, 0, 0.05, -0.3, "FFF3D6")
		for side = -1, 1, 2 do
			add(if side < 0 then "armL" else "armR", "cyl", 0.14, 1.2, 0.14, 0, -1.7, -0.4, "8A6242", CFrame.Angles(0.9, 0, 0))
		end
	end,
	balls = function(add)
		for i, c in { "CB3B4C", "F4C45C", "4C80C8" } do
			add("ball" .. i, "ball", 0.62, 0.62, 0.62, 0, 0, 0, c)
		end
	end,
	crate = function(add)
		add("hold", "box", 1.9, 1.7, 1.7, 0, 0, -0.3, "D8AE78")
		add("hold", "box", 2, 0.3, 1.8, 0, 0.3, -0.3, "7A4E34")
	end,
	-- two flags to talk to ships with
	flags = function(add)
		for side = -1, 1, 2 do
			local arm = if side < 0 then "armL" else "armR"
			add(arm, "cyl", 0.12, 2, 0.12, 0, -2.2, 0, "8A6242")
			add(arm, "wedge", 0.1, 1.2, 1.2, 0, -2.5, 0.6, if side < 0 then "E4573F" else "F4B942")
		end
	end,
	hammer = function(add)
		add("armR", "cyl", 0.16, 2.2, 0.16, 0, -1.4, -0.9, "8A6242", CFrame.Angles(1.57, 0, 0))
		add("armR", "box", 0.7, 0.7, 1.1, 0, -1.4, -1.9, "6B6677", CFrame.Angles(1.57, 0, 0))
		add("armL", "cyl", 0.14, 2, 0.14, 0, -1.4, -0.8, "6B6677", CFrame.Angles(1.57, 0, 0))
		add("armL", "box", 0.5, 0.4, 0.9, 0, -1.4, -1.9, "FF8A2E")
	end,
	-- a pipe with a drop of hot glass at the end
	pipe = function(add)
		add("hold", "cyl", 0.2, 4.6, 0.2, 0, -0.1, -0.9, "B9834A", CFrame.Angles(1.15, 0, 0))
		add("hold", "ball", 1.5, 1.5, 1.5, 0, -1.2, -3.2, "FFB04A")
		add("hold", "ball", 0.8, 0.8, 0.8, 0.2, -1, -3.7, "FFE2A0")
	end,
	pinwheel = function(add)
		add("armR", "cyl", 0.12, 2.2, 0.12, 0, -1.4, -0.9, "8A6242", CFrame.Angles(1.5, 0, 0))
		for i = 0, 3 do
			add("wheel", "wedge", 0.12, 0.9, 0.9, cos(i * math.pi / 2) * 0.45 - sin(i * math.pi / 2) * 0.45, sin(i * math.pi / 2) * 0.45 + cos(i * math.pi / 2) * 0.45, 0, ({ "D8432F", "F6BC3E", "2B9C93", "FFF7E6" })[i + 1], CFrame.Angles(0, 0, i * math.pi / 2) * CFrame.Angles(0, math.pi / 2, 0))
		end
	end,
	letters = function(add)
		add("body", "box", 1.5, 1.2, 0.6, 0.9, 0.2, 0.3, "8A6242")
		add("armR", "box", 0.9, 0.6, 0.06, 0, -1.6, -0.3, "FFFDF4")
	end,
}

-- what is on their heads. The head is about 1.2 wide, its middle 0.62 over the neck
local HEAD: { [string]: (Pen, string, string) -> () } = {
	bare = function() end,
	tied = function() end,
	-- a travelling hat
	wide = function(add, hat, band)
		add("head", "cyl", 2.3, 0.12, 2.3, 0, 1.12, 0, hat .. " leather", CFrame.Angles(0.08, 0, 0.05))
		add("head", "box", 1.16, 0.62, 1.16, 0, 1.42, 0.04, hat .. " leather", CFrame.Angles(0.06, 0, 0))
		add("head", "box", 1.22, 0.18, 1.22, 0, 1.2, 0.02, band)
	end,
	hood = function(add, hat)
		local cloth = hat .. " fabric"
		for side = -1, 1, 2 do
			add("head", "box", 0.22, 1.5, 1.5, side * 0.72, 0.62, 0.12, cloth, CFrame.Angles(0, 0, side * 0.1))
			add("head", "box", 0.86, 0.22, 1.6, side * 0.36, 1.42, 0.1, cloth, CFrame.Angles(0, 0, side * -0.36))
		end
		add("head", "box", 1.4, 1.5, 0.24, 0, 0.6, 0.8, cloth, CFrame.Angles(-0.08, 0, 0))
		add("head", "wedge", 0.7, 0.5, 0.7, 0, 1.36, 0.9, cloth, CFrame.Angles(0, math.pi, 0))
	end,
	helm = function(add, hat, band)
		local steel = "7C828C metal"
		add("head", "box", 1.4, 0.9, 1.42, 0, 1.02, 0.03, steel)
		add("head", "wedge", 1.4, 0.36, 0.72, 0, 1.64, -0.33, steel)
		add("head", "wedge", 1.4, 0.36, 0.72, 0, 1.64, 0.39, steel, CFrame.Angles(0, math.pi, 0))
		add("head", "box", 0.2, 0.86, 0.2, 0, 0.6, -0.7, band .. " metal")
		for side = -1, 1, 2 do
			add("head", "box", 0.3, 0.86, 1.1, side * 0.6, 0.36, 0.05, steel)
		end
		add("head", "box", 0.22, 0.6, 1.5, 0, 1.96, 0.2, hat .. " fabric")
	end,
}

-- About 5.8 studs tall. wear: cloak (tunic, belt and a long cloak), robe (down to the ground), armour (plate and a short
-- cloak), smith (bare arms and a leather apron)
local function person(add: Pen, spec: any, i: number)
	local function turn(list: { string }, given: string?, n: number): string
		return given or list[(i * n) % #list + 1]
	end
	local coat, trim = turn(COATS, spec.coat, 1), turn(TRIMS, spec.trim, 1)
	local skin, hair = turn(SKINS, spec.skin, 3), turn(HAIRS, spec.hair, 1)
	local wear, hat = turn(WEARS, spec.wear, 1), turn(HATS, spec.hat, 2)
	local cloth, dark, plate = coat .. " fabric", "2E2A2C fabric", "7C828C metal"
	local armour, robe, smith = wear == "armour", wear == "robe", wear == "smith"
	for side = -1, 1, 2 do
		local leg, arm = if side < 0 then "legL" else "legR", if side < 0 then "armL" else "armR"
		add(leg, "box", 0.7, 1.5, 0.76, 0, -0.7, 0, dark)
		add(leg, "box", 0.66, 1.1, 0.74, 0, -1.86, 0, if armour then plate else "3B2C22 leather")
		add(leg, "box", 0.7, 0.36, 1.12, 0, -2.52, -0.16, if armour then plate else "2C211B leather")
		add(arm, "box", 0.6, 1.1, 0.66, 0, -0.42, 0, if smith then skin elseif armour then "3A3B42 fabric" else cloth)
		add(arm, "box", 0.52, 0.94, 0.56, 0, -1.36, 0, if armour then plate elseif smith then "3B2C22 leather" else cloth, CFrame.Angles(0.06, 0, 0))
		add(arm, "box", 0.42, 0.44, 0.46, 0, -1.96, -0.02, skin)
		if armour then
			add(arm, "box", 1, 0.5, 1.06, side * 0.12, 0.1, 0, plate, CFrame.Angles(0, 0, side * -0.3))
			add(arm, "box", 0.86, 0.36, 0.94, side * 0.2, -0.28, 0, trim .. " metal", CFrame.Angles(0, 0, side * -0.36))
		end
	end
	-- chest, belt and skirt
	add("body", "box", 1.66, 1.2, 0.96, 0, 1.3, 0, if armour then plate else cloth)
	add("body", "box", 1.44, 0.8, 0.86, 0, 0.42, 0, if armour then "3A3B42 fabric" else cloth)
	add("body", "box", 1.54, 0.24, 0.98, 0, 0.08, 0, trim .. " leather")
	add("body", "box", 0.34, 0.34, 0.12, 0, 0.08, -0.52, "A08447 metal")
	if armour then
		add("body", "wedge", 1.5, 0.96, 0.3, 0, 1.34, -0.56, plate, CFrame.Angles(math.pi, 0, 0))
		add("body", "box", 0.26, 1.1, 0.2, 0, 1.3, -0.66, trim .. " metal")
		add("body", "box", 0.7, 1.3, 0.2, 0, -0.68, -0.5, cloth)
	elseif robe then
		add("body", "box", 1.7, 1.3, 1.3, 0, -0.66, 0, cloth)
		add("body", "box", 2, 1.26, 1.6, 0, -1.9, 0, cloth)
		add("body", "box", 0.46, 3.6, 0.16, 0, -0.7, -0.72, trim .. " fabric", CFrame.Angles(0.08, 0, 0))
	elseif smith then
		add("body", "box", 1.4, 2.7, 0.18, 0, 0, -0.56, "4A3526 leather")
	else
		add("body", "box", 1.6, 0.9, 1.08, 0, -0.44, 0, cloth)
	end
	-- the cloak
	if wear == "cloak" or armour then
		local cape = (spec.cape or coat) .. " fabric"
		local long = if armour then 2.9 else 3.9
		add("cape", "box", 1.9, long * 0.55, 0.16, 0, -long * 0.27, 0.02, cape)
		add("cape", "box", 2.3, long * 0.5, 0.16, 0, -long * 0.74, 0.12, cape, CFrame.Angles(-0.09, 0, 0))
		add("body", "box", 2, 0.4, 1.3, 0, 1.92, 0.06, cape)
		add("body", "box", 0.4, 0.4, 0.14, 0.4, 1.86, -0.64, "A08447 metal", CFrame.Angles(0, 0, math.pi / 4))
	else
		add("body", "box", 1.3, 0.34, 1.02, 0, 1.94, 0, trim .. " fabric")
	end
	-- the head
	add("body", "box", 0.5, 0.4, 0.5, 0, 2.1, 0, skin)
	add("head", "box", 1.08, 1.16, 1.06, 0, 0.62, 0, skin)
	add("head", "box", 0.8, 0.26, 0.9, 0, 0.02, -0.04, skin)
	add("head", "box", 0.18, 0.3, 0.2, 0, 0.5, -0.58, skin)
	for side = -1, 1, 2 do
		add("head", "box", 0.2, 0.17, 0.06, side * 0.27, 0.68, -0.54, "F2EEE6")
		add("head", "box", 0.11, 0.17, 0.08, side * 0.25, 0.68, -0.55, "241C22")
		add("head", "box", 0.32, 0.09, 0.1, side * 0.28, 0.87, -0.55, hair, CFrame.Angles(0, 0, side * 0.14))
	end
	if hat ~= "helm" and hat ~= "hood" then
		add("head", "box", 1.2, 0.42, 1.2, 0, 1.22, 0.04, hair)
		add("head", "box", 1.18, 1.1, 0.34, 0, 0.72, 0.5, hair)
		add("head", "wedge", 1.16, 0.36, 0.3, 0, 1.02, -0.6, hair, CFrame.Angles(math.pi, 0, 0))
		if hat == "tied" then
			add("head", "box", 0.5, 0.5, 0.46, 0, 1.24, 0.82, hair, CFrame.Angles(0.5, 0, 0))
			add("head", "box", 0.34, 1.5, 0.3, 0, 0.5, 0.86, hair, CFrame.Angles(-0.12, 0, 0))
		end
	end
	if spec.beard then
		add("head", "box", 0.92, 0.6, 0.36, 0, 0.02, -0.44, hair)
		add("head", "box", 0.6, 0.5, 0.26, 0, -0.36, -0.44, hair)
	end
	HEAD[if HEAD[hat] then hat else "bare"](add, turn(COATS, spec.hatColor or coat, 3), trim)
	if spec.hold then
		-- things are drawn for a hand 1.45 under the shoulder
		HOLD[spec.hold](function(limb: string, kind: string, sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, r: CFrame?)
			add(limb, kind, sx, sy, sz, x, if limb == "armL" or limb == "armR" then y - 0.5 else y, z, color, r)
		end, spec)
	end
end

local function cat(add: Pen, spec: any)
	local fur, light = spec.coat or "E2A05A", spec.trim or "FFF3D6"
	add("body", "box", 0.9, 0.85, 2, 0, 0, 0, fur)
	add("body", "box", 0.92, 0.3, 0.4, 0, 0.3, 0.1, light)
	add("body", "box", 0.92, 0.3, 0.3, 0, 0.3, 0.7, light)
	add("head", "ball", 1.15, 1.15, 1.15, 0, 0.3, -0.35, fur)
	add("head", "ball", 0.5, 0.5, 0.5, 0, 0.12, -0.8, light)
	for side = -1, 1, 2 do
		add("head", "wedge", 0.36, 0.5, 0.3, side * 0.34, 0.95, -0.3, fur)
		add("head", "box", 0.14, 0.24, 0.1, side * 0.24, 0.42, -0.88, "2B2433")
		add(if side < 0 then "legL" else "legR", "box", 0.26, 0.7, 0.28, side * 0.28, -0.3, -0.7, fur)
		add(if side < 0 then "legR" else "legL", "box", 0.26, 0.7, 0.28, side * 0.28, -0.3, 0.7, fur)
	end
	add("tail", "cyl", 0.26, 1.5, 0.26, 0, 0.6, 0.1, fur)
	add("tail", "ball", 0.36, 0.36, 0.36, 0, 1.4, 0.1, light)
end

-- origin = the area's place in the world, i = which one it is
function Folk.make(spec: any, origin: Vector3, i: number): Person
	local s = spec.size or ({ 1, 0.92, 1.08, 0.96, 1.04 })[i % 5 + 1]
	local bits: { Bit } = {}
	-- a colour may carry a material: "7C828C metal"
	local function add(limb: string, kind: string, sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, r: CFrame?)
		local mat = string.match(color, " (%a+)$") or "smooth"
		table.insert(bits, { limb = limb, kind = kind, size = Vector3.new(sx, sy, sz) * s, cf = CFrame.new(x * s, y * s, z * s) * (r or CFrame.new()), color = Color3.fromHex(string.sub(color, 1, 6)), mat = mat })
	end
	if spec.cat then
		cat(add, spec)
	else
		person(add, spec, i)
	end
	local route: { any }? = nil
	if spec.route then
		route = {}
		for k, p in spec.route do
			(route :: { any })[k] = { at = origin + Vector3.new(p[1], p[3] or 0, p[2]), wait = p[4] }
		end
	end
	local first = spec.start or 1
	local at = if route then route[first].at else origin + Vector3.new(spec.at[1], spec.at[3] or 0, spec.at[2])
	local face = spec.face or { at.X - origin.X, at.Z - origin.Z - 10 }
	return {
		spec = spec, s = s, cat = spec.cat == true, at = at, bits = bits, route = route,
		yaw = math.atan2(-(face[1] + origin.X - at.X), -(face[2] + origin.Z - at.Z)),
		leg = if route then first % #route + 1 else 1, walked = i * 1.7, going = 0, phase = i * 1.37, wait = 0, look = 0, wave = -10, hop = -10,
		aside = Vector3.zero, cheer = -10, greeted = -20, beat = 0,
	}
end

-- ───────────────────────── what they do ─────────────────────────

local function turnTo(from: number, to: number, most: number): number
	local gap = (to - from + math.pi) % (2 * math.pi) - math.pi
	return from + math.clamp(gap, -most, most)
end

-- One moment. me = the player, speed = how fast they run. Returns true when they have just said hello
function Folk.think(p: Person, now: number, dt: number, me: Vector3, speed: number): boolean
	local spec = p.spec
	local gap = Vector3.new(me.X - p.at.X, 0, me.Z - p.at.Z)
	local far = gap.Magnitude
	local close = abs(me.Y - p.at.Y) < 14
	local yaw = p.yaw
	-- walking
	local walking = false
	if p.route and now >= p.wait then
		local goal = p.route[p.leg]
		local way = goal.at - p.at
		local left, step = way.Magnitude, (spec.speed or 5) * dt
		if left <= step then
			p.at = goal.at
			p.leg = p.leg % #p.route + 1
			if goal.wait then
				p.wait = now + goal.wait
			end
		else
			p.at += way / left * step
			p.walked += step
			yaw = math.atan2(-way.X, -way.Z)
			walking = true
		end
	end
	p.going += ((if walking then 1 else 0) - p.going) * min(1, dt * 8)
	-- hello
	local hello = false
	if close and far < HELLO and now - p.greeted > 14 and not p.cat then
		p.greeted, p.wave = now, now
		if p.route then
			p.wait = max(p.wait, now + 1.7)
		end
		hello = true
	end
	if now - p.wave < 1.7 and far > 0.5 and spec.job ~= "fish" and spec.job ~= "sit" then
		yaw = math.atan2(-gap.X, -gap.Z)
	end
	if spec.job == "guard" and close and far < 30 then
		yaw = math.atan2(-gap.X, -gap.Z)
	end
	p.yaw = turnTo(p.yaw, yaw, dt * 7)
	-- heads turn
	local want = if close and far < SEEN and far > 0.5 then math.atan2(-gap.X, -gap.Z) - p.yaw else 0.5 * sin(now * 0.5 + p.phase) * sin(now * 0.23 + p.phase * 2)
	want = (want + math.pi) % (2 * math.pi) - math.pi
	if abs(want) > 2.2 then
		want = 0
	end
	p.look += (math.clamp(want, -1.15, 1.15) - p.look) * min(1, dt * 7)
	-- out of the way
	local room = if p.cat then ROOM + 2 else ROOM
	local push = Vector3.zero
	if close and far < room and far > 0.05 then
		push = gap / far * (far - room)
		if speed > 8 and now - p.hop > 0.9 then
			p.hop = now
		end
	end
	p.aside = p.aside:Lerp(push, min(1, dt * 9))
	return hello
end

-- where every limb is
function Folk.pose(p: Person, now: number): { [string]: CFrame }
	local s, t, job = p.s, now + p.phase, p.spec.job
	local x = (now - p.hop) / 0.42
	local up = if x > 0 and x < 1 then 1.7 * sin(x * math.pi) else 0
	local happy = now < p.cheer and now > p.cheer - 4
	if happy then
		up += 1.3 * abs(sin(t * 5.2))
	end
	local swing = sin(p.walked * (if p.cat then 1.75 else 1.15) / s) * p.going
	local root = CFrame.new(p.at + p.aside + Vector3.new(0, up, 0)) * CFrame.Angles(0, p.yaw, 0)
	if p.cat then
		local body = root * CFrame.new(0, (0.95 + 0.05 * abs(swing)) * s, 0)
		return {
			body = body, head = body * CFrame.new(0, 0.4 * s, -0.95 * s) * CFrame.Angles(0.1 * sin(t), p.look, 0),
			tail = body * CFrame.new(0, 0.2 * s, 0.95 * s) * CFrame.Angles(0.5 + 0.12 * sin(t * 1.9), 0, 0.5 * sin(t * 1.4)),
			legL = body * CFrame.Angles(0.35 * swing, 0, 0), legR = body * CFrame.Angles(-0.35 * swing, 0, 0),
		}
	end

	local hips = 2.7 * s + 0.1 * s * abs(swing)
	local bodyTurn, bodyTip, nod = 0, -0.07 * p.going, 0.05 * sin(t * 1.3)
	local legL, legR = 0.62 * swing, -0.62 * swing
	local lx, lz, rx, rz = -0.55 * swing, -0.12, 0.55 * swing, 0.12 -- arms: x forward, z outward
	local breath = 0.05 * sin(t * 1.8)
	if job == "talk" then
		local mine = sin(now * 0.8 + p.phase * 2.3) > 0
		if mine then
			rx, rz = 1 + 0.35 * sin(t * 4.1), 0.25 + 0.2 * sin(t * 2.7)
			lx = 0.5 + 0.4 * sin(t * 3.3)
			nod = 0.12 * sin(t * 4)
		else
			nod = 0.1 * max(0, sin(t * 2.4))
			rz, lz = 0.3, -0.3
		end
	elseif job == "sweep" then
		bodyTurn, lx, rx, lz, rz = 0.45 * sin(t * 2), 0.75, 0.95, 0.35, -0.35
	elseif job == "paint" then
		rx, rz, lx, lz = 1.45 + 0.28 * sin(t * 2.6), 0.25 * sin(t * 1.9), 1, 0.15
		nod = 0.08 * sin(t * 0.9)
	elseif job == "juggle" then
		lx, rx, nod = 1.15 + 0.35 * sin(t * 6.9), 1.15 - 0.35 * sin(t * 6.9), 0.22
	elseif job == "music" then
		lx, rx = 1 + 0.5 * max(0, sin(t * 7)), 1 + 0.5 * max(0, -sin(t * 7))
		bodyTurn, nod = 0.14 * sin(t * 3.5), 0.12 * sin(t * 7)
		hips += 0.12 * abs(sin(t * 3.5))
	elseif job == "ring" then
		local pull = 0.5 + 0.5 * sin(t * 1.7)
		lx, rx, lz, rz, nod = 2.7 - pull * 1.3, 2.9 - pull * 1.3, 0.2, -0.2, 0.3 - pull * 0.3
		hips -= 0.3 * pull
	elseif job == "guard" then
		rx = 0.5
	elseif job == "hammer" then
		-- up slowly, down fast
		local beat = (t * 0.9) % 1
		rx, lx = if beat < 0.7 then 0.7 + 1.9 * beat / 0.7 else 2.6 - 1.9 * (beat - 0.7) / 0.12, 0.8
		rx = max(0.7, rx)
		nod = -0.2
	elseif job == "signal" then
		-- a new letter every second and a half
		local function letter(k: number): (number, number)
			return ({ 0.4, 1.57, 2.4, 3, 0.9 })[k % 5 + 1], ({ 2.4, 0.4, 1.57, 0.9, 3 })[(k * 2 + 1) % 5 + 1]
		end
		local k = t / 1.5
		local l0, r0 = letter(math.floor(k))
		local l1, r1 = letter(math.floor(k) + 1)
		local f = math.clamp((k % 1) * 3, 0, 1)
		lx, rx, lz, rz = 0, 0, -(l0 + (l1 - l0) * f), r0 + (r1 - r0) * f
	elseif job == "blow" then
		bodyTurn, nod = 0.35 * sin(t * 0.7), -0.12
	elseif job == "sell" then
		lx, rx, lz, rz = 0.7 + 0.15 * sin(t * 1.4), 0.9 + 0.5 * max(0, sin(t * 1.1)), -0.2, 0.2 + 0.4 * max(0, sin(t * 1.1))
	elseif job == "dance" then
		hips += 0.4 * abs(sin(t * 4))
		legL, legR, lz, rz = 0.5 * sin(t * 4), -0.5 * sin(t * 4), -1.6 - 0.4 * sin(t * 4), 1.6 - 0.4 * sin(t * 4)
		bodyTurn = 0.5 * sin(t * 2)
	end
	if job == "fish" or job == "sit" then
		hips = 0.5 * s
		legL, legR = 1.25 + 0.22 * sin(t * 1.6), 1.25 - 0.22 * sin(t * 1.6)
		if job == "fish" then
			rx, lx, lz = 0.95 + (if sin(t * 0.7) > 0.93 then 0.3 else 0), 0.8, 0.4
		end
	end
	local hold = p.spec.hold
	if hold == "books" or hold == "tray" or hold == "crate" then
		lx, rx, lz, rz = 1.05, 1.05, 0.12, -0.12
	elseif hold == "pipe" then
		lx, rx, lz, rz = 1.25, 1.05, 0.4, -0.35
	elseif hold == "pinwheel" then
		rx = 1.1 + 0.2 * sin(t)
	elseif hold == "open" then
		lx, rx, lz, rz, nod = 1, 1, 0.45, -0.45, -0.36 + 0.04 * sin(t)
	elseif hold == "kite" then
		rx, rz = 2.3 + 0.15 * sin(t * 2), 0.1
	elseif hold == "lantern" then
		rx = 0.5 + 0.1 * swing
	end
	if happy then
		lx, rx, lz, rz = 0, 0, -2.6 + 0.3 * sin(t * 9), 2.6 - 0.3 * sin(t * 9)
	elseif now - p.wave < 1.7 then
		rx, rz = 0, 2.45 + 0.42 * sin(now * 11)
	end
	local body = root * CFrame.new(0, hips, 0) * CFrame.Angles(bodyTip, bodyTurn, 0)
	local out: { [string]: CFrame } = {
		legL = root * CFrame.new(-0.42 * s, hips, 0) * CFrame.Angles(legL, 0, 0), legR = root * CFrame.new(0.42 * s, hips, 0) * CFrame.Angles(legR, 0, 0),
		body = body,
		armL = body * CFrame.new(-1.12 * s, (1.62 + breath) * s, 0) * CFrame.Angles(lx, 0, lz),
		armR = body * CFrame.new(1.12 * s, (1.62 + breath) * s, 0) * CFrame.Angles(rx, 0, rz),
		head = body * CFrame.new(0, (2.2 + breath) * s, 0) * CFrame.Angles(0, p.look - bodyTurn * 0.6, 0) * CFrame.Angles(nod, 0, 0),
		hold = body * CFrame.new(0, 0.86 * s, -1.4 * s),
		-- the cloak trails behind a walker and moves with the wind
		cape = body * CFrame.new(0, 1.9 * s, 0.56 * s) * CFrame.Angles(-0.1 - 0.34 * p.going - 0.05 * sin(t * 1.7), 0, 0.04 * sin(t * 1.1)),
	}
	if hold == "balls" then
		for k = 1, 3 do
			local u = (t * 1.1 + k / 3) % 1
			local half = (u * 2) % 1
			local side = if u < 0.5 then half * 2 - 1 else 1 - half * 2
			out["ball" .. k] = body * CFrame.new(side * 0.95 * s, (1 + 3.4 * 4 * half * (1 - half)) * s, -1.5 * s)
		end
	elseif hold == "pinwheel" then
		out.wheel = out.armR * CFrame.new(0, -1.5 * s, -2.1 * s) * CFrame.Angles(-rx, 0, 0) * CFrame.Angles(0, 0, t * 5)
	elseif hold == "kite" then
		local fly = root * CFrame.new((3.2 + 0.8 * sin(t * 0.9)) * s, (11.5 + 0.8 * sin(t * 1.3)) * s, 6.4 * s) * CFrame.Angles(-0.5, 0.3, 0.3 * sin(t * 1.7))
		out.kite, out.tail = fly, fly * CFrame.new(0, -1.3 * s, 0) * CFrame.Angles(0.4 * sin(t * 3), 0, 0.5 * sin(t * 2.6))
	end
	return out
end

-- ───────────────────────── in the game ─────────────────────────

local MATERIAL = { smooth = Enum.Material.SmoothPlastic, metal = Enum.Material.Metal, fabric = Enum.Material.Fabric, leather = Enum.Material.Leather }
local SHAPE = { box = Enum.PartType.Block, ball = Enum.PartType.Ball, cyl = Enum.PartType.Cylinder, wedge = Enum.PartType.Wedge }
local TALK = { "Hello!", "Good day!", "Nice book!", "Go get them!" }

type Body = { p: Person, parts: { BasePart }, rel: { CFrame }, limb: { string }, head: BasePart, folder: Folder, inside: boolean, faded: number }
local all: { Body } = {}
local folder: Folder? = nil
local talk: { string } = TALK
local turnOf = 0
local clock = 0 -- the time of the last step. It slows down with the world, see Controllers/World
local bubbles = 0

-- called with "hello", "hammer" or "cat", a place and a pitch
Folk.sound = nil :: ((string, Vector3, number) -> ())?

local function build(p: Person): Body
	local home = Instance.new("Folder")
	home.Name = p.spec.job or "walk"
	local b: Body = { p = p, parts = {}, rel = {}, limb = {}, head = nil :: any, folder = home, inside = false, faded = 0 }
	for _, bit in p.bits do
		local d = Instance.new("Part")
		d.Name = bit.limb
		d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
		d.Material, d.Color, d.Shape = MATERIAL[bit.mat] or Enum.Material.SmoothPlastic, bit.color, SHAPE[bit.kind]
		local round = bit.kind == "cyl"
		d.Size = if round then Vector3.new(bit.size.Y, bit.size.X, bit.size.Z) else bit.size
		d.CastShadow = bit.size.X > 1.4 * p.s
		d.Parent = home
		table.insert(b.parts, d)
		table.insert(b.rel, if round then bit.cf * ALONG else bit.cf)
		table.insert(b.limb, bit.limb)
		if bit.limb == "head" and not b.head then
			b.head = d
		end
	end
	return b
end

-- a few words over a head
local function say(b: Body, words: string)
	if bubbles >= 2 or not b.head then
		return
	end
	bubbles += 1
	local Theme = require(ReplicatedStorage:WaitForChild("Shared").Theme)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Bubble"
	gui.Size, gui.StudsOffsetWorldSpace = UDim2.fromScale(math.clamp(#words * 0.42, 3.4, 9), 1.5), Vector3.new(0, 2.6 * b.p.s, 0)
	gui.LightInfluence, gui.MaxDistance = 0, 70
	local card = Instance.new("Frame")
	card.Size, card.BackgroundColor3, card.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromHex("FFFDF4"), 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.45, 0)
	corner.Parent = card
	local line = Instance.new("UIStroke")
	line.Color, line.Thickness = Color3.fromHex("2B2433"), 2
	line.Parent = card
	local label = Instance.new("TextLabel")
	label.Size, label.Position, label.AnchorPoint = UDim2.fromScale(0.86, 0.66), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)
	label.BackgroundTransparency, label.TextScaled, label.Text = 1, true, words
	label.FontFace, label.TextColor3 = Theme.Font.body, Color3.fromHex("2B2433")
	label.Parent = card
	card.Parent = gui
	gui.Parent = b.head
	task.delay(2.4, function()
		gui:Destroy()
		bubbles -= 1
	end)
end

-- the people of an area. plan = its look file, percent = how much of its page is painted
function Folk.set(plan: any, origin: Vector3, percent: number, weak: boolean)
	for _, b in all do
		b.folder:Destroy()
	end
	table.clear(all)
	if not folder then
		local f = Instance.new("Folder")
		f.Name = "Folk"
		f.Parent = Workspace
		folder = f
	end
	talk = plan.talk or TALK
	for i, spec in plan.people or {} do
		-- weak phones get every third one
		if not weak or i % 3 == 1 then
			table.insert(all, build(Folk.make(spec, origin, i)))
		end
	end
	Folk.show(percent)
end

-- people come home as the colour does
function Folk.show(percent: number)
	for _, b in all do
		local inside = percent >= (b.p.spec.from or 0)
		if inside ~= b.inside then
			b.inside = inside
			b.p.hop = clock
			b.folder.Parent = if inside then folder else nil
		end
	end
end

-- everybody near a place jumps for joy
function Folk.cheer(at: Vector3, seconds: number)
	for _, b in all do
		if (b.p.at - at).Magnitude < 190 then
			b.p.cheer = clock + seconds * (0.7 + math.random() * 0.5)
		end
	end
end

-- Whoever walks right past the camera fades away for that moment. When the camera is close to the player, only what is closer
-- still has to go, so nobody the player walks up to vanishes.
local function makeRoom(b: Body, eye: Vector3, me: Vector3)
	local most = min(if b.faded > 0 then FRONT + 2 else FRONT, (eye - me).Magnitude / 2)
	local near = not b.p.cat and (b.p.at + Vector3.new(0, 3.5, 0) - eye).Magnitude < most
	local faded = math.clamp(b.faded + (if near then 0.5 else -0.5), 0, 1)
	if faded ~= b.faded then
		b.faded = faded
		for _, d in b.parts do
			d.LocalTransparencyModifier = faded
		end
	end
end

local parts: { BasePart }, places: { CFrame } = {}, {}

function Folk.step(now: number, dt: number, eye: Vector3, me: Vector3, speed: number)
	clock = now
	turnOf += 1
	table.clear(parts)
	table.clear(places)
	for i, b in all do
		local far = (b.p.at - eye).Magnitude
		-- the ones far away move less often
		local every = if far < 80 then 1 elseif far < 170 then 3 else 12
		if b.inside and (turnOf + i) % every == 0 then
			if Folk.think(b.p, now, min(0.5, dt * every), me, speed) then
				say(b, (b.p.spec.say or talk)[math.random(#(b.p.spec.say or talk))])
				if Folk.sound then
					Folk.sound("hello", b.p.at + Vector3.new(0, 4, 0), 1.15 / b.p.s)
				end
			end
			-- hammers ring when they land, and a cat has something to say now and then
			local beat = math.floor(if b.p.cat then now / 23 + b.p.phase else (now + b.p.phase) * 0.9 + 0.18)
			if beat ~= b.p.beat then
				b.p.beat = beat
				if Folk.sound and (b.p.cat or b.p.spec.job == "hammer") and (b.p.at - me).Magnitude < 45 then
					Folk.sound(if b.p.cat then "cat" else "hammer", b.p.at + Vector3.new(0, 2, 0), 0.9 + b.p.phase * 0.37 % 0.25)
				end
			end
			makeRoom(b, eye, me)
			local pose = Folk.pose(b.p, now)
			for k, d in b.parts do
				table.insert(parts, d)
				table.insert(places, pose[b.limb[k]] * b.rel[k])
			end
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Folk.count(): number
	local n = 0
	for _, b in all do
		n += if b.inside then 1 else 0
	end
	return n
end

return Folk
