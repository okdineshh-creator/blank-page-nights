--!strict
-- What a part looks like while its page is wiped: clean manga white with ink lines. Used by the game and by the pictures.
local Paint = {}

local INK = Color3.fromHex("14121A")
-- slot -> { darkest paper, lightest paper }. A part keeps a hint of its own brightness so shapes stay readable
local PAPER: { [string]: { Color3 } } = {
	ground = { Color3.fromHex("EFE8D8"), Color3.fromHex("FBF8F0") },
	path = { Color3.fromHex("F6F0E2"), Color3.fromHex("FFFFFF") },
	wall = { Color3.fromHex("F4EEDF"), Color3.fromHex("FFFFFF") },
	roof = { Color3.fromHex("E9E1CF"), Color3.fromHex("F8F3E8") },
	leaf = { Color3.fromHex("EDE6D6"), Color3.fromHex("FBF8F0") },
	cloth = { Color3.fromHex("F1EADB"), Color3.fromHex("FFFFFF") },
	rock = { Color3.fromHex("E4DCCB"), Color3.fromHex("F6F0E2") },
	light = { Color3.fromHex("FBF8F0"), Color3.fromHex("FFFFFF") },
	pane = { Color3.fromHex("DAD6DC"), Color3.fromHex("ECE9EE") },
	sky2 = { Color3.fromHex("F1EADB"), Color3.fromHex("FBF8F0") },
}
-- lines stay ink. wood and water are drawn as ink too
local LINES = { trim = true, wood = true, water = true }

Paint.INK = INK
Paint.LIT = Color3.fromHex("A98248") -- windows after sunset

-- On screen neon is about half again as bright as its colour and glows into what is next to it (measured in Studio), so
-- everything that shines is painted darker than it should look
function Paint.glow(color: Color3): Color3
	return Color3.new(color.R * 0.66, color.G * 0.66, color.B * 0.66)
end

function Paint.isLine(slot: string): boolean
	return LINES[slot] == true
end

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

return Paint
