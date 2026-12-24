--!nocheck
-- Shake and flashes do nothing in a still picture.
local Screen = {}
for _, name in { "shake", "flash", "split", "slow", "number" } do
	Screen[name] = function() end
end
return Screen
