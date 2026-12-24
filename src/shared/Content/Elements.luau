--!strict
-- The ten kinds of magic. Colours come from docs/STYLE.md.
local Theme = require(script.Parent.Parent.Theme)
local hex = Theme.hex

local function element(id: string, name: string, word: string, main: string, light: string, deep: string, glow: string)
	return { id = id, name = name, word = word, main = hex(main), light = hex(light), deep = hex(deep), glow = hex(glow) }
end

return {
	fire = element("fire", "Fire", "Pop", "FF7A1A", "FFD27A", "A8320A", "FF9A3D"),
	water = element("water", "Water", "Splash", "1FA2FF", "A6E6FF", "0B4A9E", "4CC3FF"),
	air = element("air", "Air", "Slice", "7FE3C4", "E3FFF4", "1F7F74", "A5FFE0"),
	earth = element("earth", "Earth", "Crack", "9CBF3B", "E3F29A", "5B4A22", "C6E85A"),
	sound = element("sound", "Sound", "Ring", "F5C542", "FFF0B3", "8A5A12", "FFDD66"),
	paper = element("paper", "Paper", "Flutter", "FFF1D0", "FFFFFF", "C8324B", "FFF6DE"),
	glass = element("glass", "Glass", "Shatter", "FF5FA8", "FFE0F0", "8A1D6B", "FF8CC6"),
	storm = element("storm", "Storm", "Fork", "9B6BFF", "E0D0FF", "3A1E8A", "B894FF"),
	frost = element("frost", "Frost", "Snap", "9FE8FF", "F2FDFF", "3C7FB8", "C8F4FF"),
	ink = element("ink", "Ink", "Blot", "5A43B8", "FFE08A", "0B0910", "8E75FF"),
}
