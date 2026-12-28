--!strict
-- What a part looks like while its page is wiped: cool stone with ink lines and warm windows.
-- Keep the path brighter than nearby rocks, even before the first wave.
local Paint = {}

local INK = Color3.fromHex("14121A")
-- The two ends of each range keep neighbouring blocks distinct.
local PAPER: { [string]: { Color3 } } = {
	ground = { Color3.fromHex("434961"), Color3.fromHex("747D92") },
	path = { Color3.fromHex("87879A"), Color3.fromHex("C9BEAD") },
	wall = { Color3.fromHex("42445D"), Color3.fromHex("81859D") },
	roof = { Color3.fromHex("27283F"), Color3.fromHex("555675") },
	leaf = { Color3.fromHex("273447"), Color3.fromHex("556C77") },
	cloth = { Color3.fromHex("553957"), Color3.fromHex("946784") },
	rock = { Color3.fromHex("303447"), Color3.fromHex("636B81") },
	light = { Color3.fromHex("D8874C"), Color3.fromHex("FFDB91") },
	pane = { Color3.fromHex("84534A"), Color3.fromHex("E3A668") },
	sky2 = { Color3.fromHex("575475"), Color3.fromHex("B99299") },
}
-- lines stay ink. wood and water are drawn as ink too
local LINES = { trim = true, wood = true, water = true }

Paint.INK = INK

-- Only the surface colours change. Saved progress, light and returning villagers keep their original scale.
function Paint.restored(percent: number, world: { colour: number, painted: number }): number
	if percent <= world.colour then
		return world.painted * math.clamp(percent / world.colour, 0, 1)
	end
	local share = math.clamp((percent - world.colour) / (100 - world.colour), 0, 1)
	return world.painted + (100 - world.painted) * share
end

-- Neon is far brighter on screen than its colour: its light is thirteen times the fourth power of the colour, and then goes
-- through Studio's tone curve. This is that way turned round, so that what glows is seen in the colour it is given.
local DIM = 2 ^ -0.5 -- the exposure of every light in Light.luau
local function under(want: number): number
	local y = math.min(want, 0.97)
	local a, b, c = 0.3 * (1 - y), 0.4 - 0.38 * y, -0.12 * y
	local light = (math.sqrt(b * b - 4 * a * c) - b) / (2 * a)
	return (light / DIM / 13.286) ^ 0.25
end

function Paint.glow(color: Color3): Color3
	return Color3.new(under(color.R), under(color.G), under(color.B))
end

Paint.LIT = Paint.glow(Color3.fromHex("EEA048")) -- windows after sunset

-- colour while wiped, and whether it stops glowing. "keep" is the one thing that never fades
function Paint.blank(slot: string, color: Color3): Color3
	if slot == "keep" then
		return color
	elseif LINES[slot] then
		return INK
	end
	local paper = PAPER[slot] or PAPER.wall
	local light = color.R * 0.3 + color.G * 0.59 + color.B * 0.11
	return paper[1]:Lerp(paper[2], light)
end

-- Roblox's materials swallow light: of a part's colour only this share is left, because of the stone, wood or leaves drawn on
-- it (measured in Studio). So parts are painted brighter, and look like the colour in the palette
local SHARE: { [string]: number } = {
	slate = 0.7, cobble = 0.6, rock = 0.36, brick = 0.62, planks = 0.66, shingle = 0.49, clay = 0.36, grass = 0.4, leaf = 0.21,
	ground = 0.2, mud = 0.26, sand = 0.74, plaster = 0.74, limestone = 0.83, sandstone = 0.44, granite = 0.4, marble = 0.6,
	basalt = 0.36, metal = 0.6, rust = 0.35, foil = 0.6, fabric = 0.3, leather = 0.77, pavement = 0.45, lava = 0.25, wood = 0.78,
	concrete = 0.66, pebble = 0.66, snow = 0.72, glacier = 0.79, blocks = 0.8, darkblocks = 0.62, -- between the blocks (0.62) and the plain stone under them
}
local BACK = 0.375 -- how much of it is given back: 0.5 is all, and a little less keeps rough stone dark and heavy

-- what a part is painted: done once its page has its colour back
function Paint.of(slot: string, color: Color3, mat: string?, done: boolean): Color3
	if not done and slot ~= "keep" then
		return Paint.blank(slot, color)
	elseif mat == "neon" then
		return Paint.glow(color)
	end
	local k = (SHARE[mat or ""] or 1) ^ -BACK
	return Color3.new(math.min(1, color.R * k), math.min(1, color.G * k), math.min(1, color.B * k))
end

-- The same for creatures, knights, books and robes, in the words of the kit: their films were made without that loss.
-- No colour gets brighter than its strongest channel can carry, so none changes its hue
local STRENGTH = 1 -- 1 gives everything back, 0 leaves models as dark as their material makes them
local LEFT: { [string]: number } = { slate = 0.6, fabric = 0.165, granite = 0.195, lava = 0.09, rust = 0.25, foil = 1 } -- measured. The walls are told a little more than that
local WORDS: { [string]: string } = { stone = "slate", cloth = "fabric", weave = "fabric", hide = "leather", steel = "metal", bark = "wood" }
local GIVE: { [string]: number } = {}
for name, share in SHARE do
	GIVE[name] = (LEFT[name] or share) ^ (-0.5 * STRENGTH)
end
for word, name in WORDS do
	GIVE[word] = GIVE[name]
end

function Paint.body(color: Color3, mat: string): Color3
	if mat == "neon" then
		return Paint.glow(color)
	end
	local k = math.min(GIVE[mat] or 1, 1 / math.max(color.R, color.G, color.B, 0.01))
	return Color3.new(color.R * k, color.G * k, color.B * k)
end

-- The big blocks of the walls: Roblox's own brick pictures, drawn larger. Their numbers are in its documentation
-- (create.roblox.com/docs/parts/materials). tools/world/bake.luau puts the two variants into the place file
Paint.BLOCKS = {
	names = { blocks = "Wall Blocks", darkblocks = "Dark Wall Blocks" } :: { [string]: string },
	pictures = { ColorMap = "rbxassetid://9920482813", NormalMap = "rbxassetid://9438453152", RoughnessMap = "rbxassetid://9438453413" } :: { [string]: string },
	studs = 24, -- how far one picture reaches. Bricks have 8
}

-- A lamp of Roblox is at full strength for most of its range, so it is made a good deal weaker than its plan says.
-- Gives brightness and range
function Paint.lamp(power: number, range: number): (number, number)
	return power * 0.33, math.min(60, range * 0.8)
end

return Paint
