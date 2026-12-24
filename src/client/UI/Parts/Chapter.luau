--!strict
-- How a Lost Chapter looks on every screen: its sign, its magic, and the page where you use it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local E = require(Shared:WaitForChild("Content")).element

export type Look = { icon: string, magic: any, go: string?, word: string? }
local LOOK: { [string]: Look } = {
	twin = { icon = "twin", magic = E.glass, go = "book", word = "Pick a book" },
	notes = { icon = "page", magic = E.air },
	colossus = { icon = "giant", magic = E.earth },
	red = { icon = "ink", magic = E.fire, go = "map", word = "Pick a curse" },
	slow = { icon = "hourglass", magic = E.frost },
	pen = { icon = "quill", magic = E.sound },
}
local BLANK: Look = { icon = "page", magic = E.ink }

local Chapter = {}

function Chapter.look(id: string): Look
	return LOOK[id] or BLANK
end

return Chapter
