--!strict
-- The ink script: the one invented writing of this world, for seals, stones, books and spells. It is made of drops, flat
-- brush strokes and bowls and has no slanted twigs, so nobody can take it for real letters or runes. Please use only these.
-- A letter is two to four marks in a box about 1 wide and 1.6 high, from its middle:
--   { "drop", x, y, size } a round dot   { "leaf", x, y, size } a square on its corner   { "bar", x, y, wide, high } a stroke
export type Mark = { any }
local Letters: { { Mark } } = {
	{ { "drop", 0, 0.56, 0.42 }, { "bar", 0, 0, 0.95, 0.2 }, { "drop", 0, -0.56, 0.42 } },
	{ { "bar", -0.34, 0, 0.2, 1.35 }, { "drop", 0.22, 0.28, 0.56 } },
	{ { "bar", 0, 0.55, 0.95, 0.2 }, { "bar", 0, 0.12, 0.6, 0.2 }, { "drop", 0, -0.46, 0.5 } },
	{ { "bar", -0.38, 0.06, 0.2, 0.96 }, { "bar", 0.38, 0.06, 0.2, 0.96 }, { "bar", 0, -0.5, 0.96, 0.2 }, { "drop", 0, 0.2, 0.34 } },
	{ { "leaf", 0, 0.3, 0.6 }, { "bar", 0, -0.52, 0.95, 0.2 } },
	{ { "drop", -0.3, -0.42, 0.4 }, { "drop", 0.3, -0.42, 0.4 }, { "drop", 0, 0.32, 0.6 } },
	{ { "bar", -0.34, 0.1, 0.2, 1.1 }, { "bar", 0, -0.55, 0.9, 0.2 }, { "drop", 0.26, 0.26, 0.42 } },
	{ { "bar", 0, 0.58, 0.95, 0.2 }, { "bar", -0.38, 0.04, 0.2, 0.9 }, { "drop", 0.18, -0.24, 0.46 } },
	{ { "bar", 0, 0.62, 0.46, 0.2 }, { "drop", 0, 0.06, 0.62 }, { "bar", 0, -0.55, 0.95, 0.2 } },
	{ { "leaf", 0, 0.46, 0.4 }, { "leaf", 0, -0.12, 0.4 }, { "bar", 0, -0.62, 0.6, 0.2 } },
}

return Letters
