--!strict
-- Colours, fonts, sizes and timings for everything on screen. See docs/STYLE.md.
-- Use these names. Never type a colour, font or tween time anywhere else.

local function hex(code: string): Color3
	return Color3.fromHex(code)
end

local Theme = {}

Theme.hex = hex

Theme.Color = {
	ink = hex("14121A"),
	night = hex("262133"),
	parchment = hex("F3E9D2"),
	oldPage = hex("D9C7A0"),
	pageWhite = hex("FBF8F0"),
	gold = hex("E2B04A"),
	goldPale = hex("FFE3A0"),
	goldDeep = hex("9A6A1E"),
	textOnInk = hex("F6EEDC"),
	textOnPage = hex("2A2230"),
	textQuiet = hex("A99FB5"),
	danger = hex("FF5A3C"),
	easy = hex("6CC24A"),
	fair = hex("E2B04A"),
	hard = hex("FF5A3C"),
	health = hex("6CC24A"),
	white = hex("FFFFFF"),
}

Theme.Rarity = {
	common = { name = "Common", color = hex("B9B2A3"), order = 1 },
	uncommon = { name = "Uncommon", color = hex("6CC24A"), order = 2 },
	rare = { name = "Rare", color = hex("3E9BFF"), order = 3 },
	epic = { name = "Epic", color = hex("A95CFF"), order = 4 },
	legendary = { name = "Legendary", color = hex("FFB627"), order = 5 },
	mythic = { name = "Mythic", color = hex("FF4F81"), order = 6 },
}

-- Enum.Font items; FontFace is built from them so weights stay available.
Theme.Font = {
	title = Font.fromEnum(Enum.Font.GrenzeGotisch),
	label = Font.fromEnum(Enum.Font.Oswald),
	body = Font.fromEnum(Enum.Font.BuilderSansMedium),
	bodyBold = Font.fromEnum(Enum.Font.BuilderSansBold),
}

-- Tween vocabulary. Name the feeling, not the number.
Theme.Tween = {
	tap = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	quick = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	normal = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	big = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	leave = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
	reveal = TweenInfo.new(0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
}

-- Layer order for ScreenGuis.
Theme.Layer = {
	hud = 10,
	bossBar = 12,
	menu = 20,
	reveal = 40,
	cutscene = 50,
	curtain = 60,
	toast = 70,
	loading = 100,
}

-- Phone button centres, measured left and up from the bottom right corner, in pixels on a
-- 812 x 375 phone. The input controller scales them by screen height.
Theme.Buttons = {
	dodge = { x = 58, y = 55, size = 70 },
	basic = { x = 150, y = 88, size = 92 },
	skill1 = { x = 235, y = 55, size = 64 },
	skill2 = { x = 225, y = 140, size = 64 },
	special = { x = 155, y = 180, size = 64 },
	ultimate = { x = 65, y = 165, size = 76 },
}

return Theme
