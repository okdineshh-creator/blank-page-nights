--!strict
-- The 28 nights: what each day's gift holds. After the last one they start again from the first.
-- waves = ink, counted in won waves of the player's best level. emblems = whole emblems from that level, up = how many
-- ranks above the usual one there. look = something to wear, drawn by Controllers/Halos.
export type Night = { waves: number, emblems: number, up: number, look: string? }
export type Look = { id: string, name: string, icon: string }

local nights: { Night } = {
	{ waves = 20, emblems = 1, up = 1 },
	{ waves = 25, emblems = 1, up = 1 },
	{ waves = 30, emblems = 1, up = 1 },
	{ waves = 35, emblems = 2, up = 1 },
	{ waves = 40, emblems = 2, up = 1 },
	{ waves = 45, emblems = 2, up = 1 },
	{ waves = 60, emblems = 2, up = 1, look = "pages" },

	{ waves = 65, emblems = 2, up = 1 },
	{ waves = 70, emblems = 2, up = 1 },
	{ waves = 75, emblems = 2, up = 1 },
	{ waves = 80, emblems = 3, up = 1 },
	{ waves = 85, emblems = 3, up = 1 },
	{ waves = 90, emblems = 3, up = 1 },
	{ waves = 110, emblems = 3, up = 1, look = "ribbons" },

	{ waves = 115, emblems = 2, up = 2 },
	{ waves = 120, emblems = 3, up = 2 },
	{ waves = 125, emblems = 3, up = 2 },
	{ waves = 130, emblems = 3, up = 2 },
	{ waves = 135, emblems = 3, up = 2 },
	{ waves = 140, emblems = 3, up = 2 },
	{ waves = 160, emblems = 4, up = 2, look = "stars" },

	{ waves = 165, emblems = 3, up = 2 },
	{ waves = 170, emblems = 4, up = 2 },
	{ waves = 175, emblems = 4, up = 2 },
	{ waves = 180, emblems = 4, up = 2 },
	{ waves = 185, emblems = 4, up = 2 },
	{ waves = 190, emblems = 4, up = 2 },
	{ waves = 250, emblems = 5, up = 3, look = "dawn" },
}

return {
	nights = nights,
	instead = 2, -- emblems that take the place of a look the player already has
	looks = {
		{ id = "pages", name = "Drifting Pages", icon = "page" },
		{ id = "ribbons", name = "Ink Ribbons", icon = "ink" },
		{ id = "stars", name = "Star Dust", icon = "stars" },
		{ id = "dawn", name = "Dawn Crown", icon = "crown" },
	} :: { Look },
}
