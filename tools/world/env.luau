--!nocheck
-- The light of tools/world pictures. It copies the feel of src/shared/Looks/Areas/Light.luau, it is not the Roblox light itself.
return {
	day = {
		top = "#2C7BE0", mid = "#64AEF4", low = "#D2EAFB", under = "#BFD8A8", sunDir = { -0.5, 0.62, 0.6 }, sun = "#FFF2CC", sunSize = 0.03, glow = 0.3,
		stars = 0, cloud = "#FFFFFF", cover = 0.52, ambient = "#A9B4F0", bounce = "#B9BC98", ambientPower = 1.08, light = "#FFE2B0", sunPower = 2.4,
		lightDir = { -0.5, 0.72, 0.48 }, fog = { "#BAD4F6", 0.0007 }, bloom = 0.14, sat = 1.1, con = 1.03,
	},
	sunset = {
		top = "#4C68C8", mid = "#E99AA6", low = "#FFD48E", under = "#D8A070", sunDir = { -0.62, 0.2, -0.75 }, sun = "#FFC070", sunSize = 0.05, glow = 0.9,
		stars = 0, cloud = "#FFC6A4", cover = 0.5, ambient = "#9C90E0", bounce = "#C99080", ambientPower = 1.15, light = "#FFA658", sunPower = 2.3,
		lightDir = { -0.72, 0.34, 0.6 }, fog = { "#EFB6B0", 0.0008 }, bloom = 0.35, sat = 1.1, con = 1.04,
	},
	night = {
		top = "#10164A", mid = "#2B3A8C", low = "#7482D2", under = "#2A3060", sunDir = { -0.62, 0.3, 0.7 }, sun = "#BFD0FF", sunSize = 0, glow = 0.2,
		stars = 1, cloud = "#7C8AD8", cover = 0.4, ambient = "#8291F0", bounce = "#5A5C9A", ambientPower = 1.15, light = "#C4D4FF", sunPower = 0.95,
		lightDir = { -0.5, 0.65, 0.57 }, fog = { "#6B78C8", 0.0008 }, bloom = 0.6, sat = 1.12, con = 1.05,
	},
	-- areas that change a preset
	paper = {
		top = "#2F86E0", mid = "#7CC0F2", low = "#FBEBD2", under = "#E9C98E", sunDir = { -0.5, 0.62, 0.6 }, sun = "#FFF2CC", sunSize = 0.03, glow = 0.35,
		stars = 0, cloud = "#FFFFFF", cover = 0.5, ambient = "#B4AEE4", bounce = "#E0BE92", ambientPower = 1.08, light = "#FFE0AC", sunPower = 2.4,
		lightDir = { -0.5, 0.72, 0.48 }, fog = { "#FBE3C8", 0.0007 }, bloom = 0.14, sat = 1.12, con = 1.03,
	},
	kiln = {
		top = "#2E2566", mid = "#8A4C86", low = "#FFA262", under = "#463F5C", sunDir = { -0.62, 0.24, -0.72 }, sun = "#FFB060", sunSize = 0.05, glow = 0.8,
		stars = 0.35, cloud = "#D58CA0", cover = 0.5, ambient = "#8C78CC", bounce = "#E8703A", ambientPower = 1.25, light = "#FFB07A", sunPower = 1.9,
		lightDir = { -0.72, 0.4, 0.56 }, fog = { "#A8688C", 0.0009 }, bloom = 0.5, sat = 1.12, con = 1.05,
	},
	harbor = {
		top = "#2A86DA", mid = "#66BFEE", low = "#D6F4F0", under = "#7CC4CC", sunDir = { -0.5, 0.62, 0.6 }, sun = "#FFF2CC", sunSize = 0.03, glow = 0.35,
		stars = 0, cloud = "#FFFFFF", cover = 0.5, ambient = "#A4C4EC", bounce = "#8CC8C8", ambientPower = 1.1, light = "#FFE6B8", sunPower = 2.4,
		lightDir = { -0.5, 0.72, 0.48 }, fog = { "#BFE6E8", 0.0009 }, bloom = 0.14, sat = 1.1, con = 1.03,
	},
	wiped = {
		top = "#E9E1D2", mid = "#F2EBDD", low = "#F8F3E8", under = "#E6DECE", sunDir = { -0.62, 0.3, 0.7 }, sun = "#FFFFFF", sunSize = 0, glow = 0,
		stars = 0, cloud = "#FFFFFF", cover = 0.2, ambient = "#D9D6E8", bounce = "#CFC6BC", ambientPower = 1.35, light = "#FFF6E8", sunPower = 1.15,
		lightDir = { -0.6, 0.55, 0.62 }, fog = { "#F1EADC", 0.0009 }, bloom = 0, sat = 1, con = 1.02,
	},
}
