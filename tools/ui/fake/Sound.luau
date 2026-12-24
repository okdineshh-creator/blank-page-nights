--!nocheck
-- Writes down which sounds the screens asked for.
local Sound = { log = {} }
function Sound.play(name)
	table.insert(Sound.log, name)
end
function Sound.music() end
function Sound.duck() end
return Sound
