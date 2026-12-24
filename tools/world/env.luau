--!nocheck
-- The light of tools/world pictures. It copies the feel of src/shared/Looks/Areas/Light.luau, it is not the Roblox light itself.
return {
	day = {
		top = "#2F67A6", mid = "#7FAAD0", low = "#EADFC8", under = "#76806E", sunDir = { -0.74, 0.58, 0.36 }, sun = "#FFDFA8", sunSize = 0.03, glow = 0.55,
		stars = 0, cloud = "#FFF3E0", shade = "#8794B0", cover = 0.6, ambient = "#8D9FCC", bounce = "#8C7F68", ambientPower = 0.78, light = "#FFD9A2", sunPower = 3.3,
		lightDir = { -0.74, 0.58, 0.36 }, fog = { "#BCC8D6", 0.00155 }, bloom = 0.2, sat = 0.98, con = 1.1, tint = "#FFFAF2", corners = 0.85,
	},
	evening = {
		top = "#3E5C96", mid = "#A9A3AE", low = "#F6C383", under = "#6E665E", sunDir = { -0.72, 0.5, 0.48 }, sun = "#FFC878", sunSize = 0.042, glow = 0.95, rays = 0.55,
		stars = 0, cloud = "#FFD9AE", shade = "#76789A", cover = 0.58, ambient = "#98A4D4", bounce = "#94785C", ambientPower = 1.12, light = "#FFC586", sunPower = 3.5,
		lightDir = { -0.72, 0.5, 0.48 }, fog = { "#C9AE9C", 0.0015 }, bloom = 0.28, sat = 1, con = 1.08, tint = "#FFF7EC", corners = 0.82,
	},
	sunset = {
		top = "#34437A", mid = "#96748A", low = "#F2AC68", under = "#5C4E54", sunDir = { -0.52, 0.72, 0.46 }, sun = "#FFB05A", sunSize = 0.045, glow = 1.1, rays = 0.5,
		stars = 0, cloud = "#F0AC80", shade = "#5A5474", cover = 0.6, ambient = "#959AD0", bounce = "#80675A", ambientPower = 1.18, light = "#FFB26C", sunPower = 3.3,
		lightDir = { -0.52, 0.72, 0.46 }, fog = { "#A88A90", 0.0015 }, bloom = 0.3, sat = 1.02, con = 1.06, tint = "#FFF6EC", corners = 0.75,
	},
	night = {
		top = "#0B1230", mid = "#22305E", low = "#5A6CA6", under = "#1C2340", sunDir = { -0.62, 0.3, 0.7 }, sun = "#BFD0FF", sunSize = 0, glow = 0.2,
		stars = 1, cloud = "#7C8CC0", shade = "#2A3660", cover = 0.5, ambient = "#6474C0", bounce = "#3E4468", ambientPower = 0.95, light = "#AFC6FF", sunPower = 1.5,
		lightDir = { -0.7, 0.55, 0.45 }, fog = { "#46567F", 0.0019 }, bloom = 0.6, sat = 1, con = 1.08, corners = 0.85,
	},
	-- areas that change a preset
	wood = {
		top = "#37586A", mid = "#93AD9C", low = "#F4DB9C", under = "#7C8C6C", sunDir = { -0.72, 0.5, 0.48 }, sun = "#FFE2A4", sunSize = 0.04, glow = 1, rays = 0.6,
		stars = 0, cloud = "#EBE0BA", shade = "#7F9088", cover = 0.4, ambient = "#A9BDB0", bounce = "#948C62", ambientPower = 1.06, light = "#FFD48A", sunPower = 3.5,
		lightDir = { -0.72, 0.5, 0.48 }, fog = { "#BFC6A2", 0.0016 }, bloom = 0.3, sat = 1.03, con = 1.08, tint = "#FFFCF2", corners = 0.8,
	},
	winter = {
		top = "#22376E", mid = "#7388BE", low = "#F2BE9A", under = "#B9C4DA", sunDir = { -0.72, 0.5, 0.48 }, sun = "#FFD2A0", sunSize = 0.035, glow = 0.9, rays = 0.4,
		stars = 0.25, cloud = "#F0C8B8", shade = "#7480AC", cover = 0.45, ambient = "#8FA6E0", bounce = "#A3B2CE", ambientPower = 0.98, light = "#FFCFA0", sunPower = 2.5,
		lightDir = { -0.72, 0.5, 0.48 }, fog = { "#BDC2DA", 0.0012 }, bloom = 0.26, sat = 1.04, con = 1.07, tint = "#FAF9FF", corners = 0.82,
	},
	storm = {
		top = "#27324F", mid = "#5B6B8E", low = "#E3C6A0", under = "#8592AC", sunDir = { -0.7, 0.52, 0.49 }, sun = "#FFE0A8", sunSize = 0.03, glow = 0.7, rays = 0.4,
		stars = 0, cloud = "#A9B4CC", shade = "#3A4664", cover = 0.8, ambient = "#93A5D4", bounce = "#6E7890", ambientPower = 1.16, light = "#FFDDA8", sunPower = 3.1,
		lightDir = { -0.7, 0.52, 0.49 }, fog = { "#93A1BC", 0.00135 }, bloom = 0.3, sat = 1, con = 1.1, tint = "#F8FAFF", corners = 0.8,
	},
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
	reach = {
		top = "#1E6BE4", mid = "#58A6FA", low = "#DCEBFF", under = "#DCE8FF", sunDir = { -0.5, 0.62, 0.6 }, sun = "#FFF2CC", sunSize = 0.03, glow = 0.3,
		stars = 0, cloud = "#FFFFFF", cover = 0.6, ambient = "#A8BAF4", bounce = "#BCD0A8", ambientPower = 1.1, light = "#FFE8BE", sunPower = 2.4,
		lightDir = { -0.5, 0.72, 0.48 }, fog = { "#CBDDFC", 0.0006 }, bloom = 0.14, sat = 1.1, con = 1.03,
	},
	wiped = {
		top = "#E9E1D2", mid = "#F2EBDD", low = "#F8F3E8", under = "#E6DECE", sunDir = { -0.62, 0.3, 0.7 }, sun = "#FFFFFF", sunSize = 0, glow = 0,
		stars = 0, cloud = "#FFFFFF", cover = 0.2, ambient = "#D9D6E8", bounce = "#CFC6BC", ambientPower = 1.35, light = "#FFF6E8", sunPower = 1.15,
		lightDir = { -0.6, 0.55, 0.62 }, fog = { "#F1EADC", 0.0009 }, bloom = 0, sat = 1, con = 1.02,
	},
}
