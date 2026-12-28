--!strict
-- What the owner's phone may ask of the gifting menu. The server checks again who sends it: Systems/Gifts.
return {
	-- who: "#12345" = a player's number, anything else = a Roblox name. kind and id: see Rules/Gifts. words: a title or the
	-- name of a beast. n: how many, or the level of a station. a, b, c: colours and sign of a cape, colour of a title
	Gift = { args = { "text", "id", "text?", "id?", "int:0:1000000000000000?", "id?", "id?", "id?" }, rate = 1, burst = 4 },
}
