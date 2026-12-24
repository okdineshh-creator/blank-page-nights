--!strict
-- What a phone may ask of the Lost Chapters, the ways to play that rebirths open. Same words as in Net: see Shared/Net.
return {
	Twin = { args = { "id" }, rate = 2, burst = 4 }, -- the second grimoire, "" = none
	Note = { args = { "int:1:3" }, rate = 2, burst = 3 }, -- which of the three cards
	Grow = { args = {}, rate = 2, burst = 3 }, -- the beast becomes a giant
	Page = { args = {}, rate = 2, burst = 3 }, -- the giant book falls open
	Pen = { args = { "text" }, rate = 2, burst = 3 }, -- the drawn line, see Rules/Chapters.pack. "" = the pen writes by itself
	Curse = { args = { "int:0:5" }, rate = 4, burst = 8 }, -- how much Red Ink
}
