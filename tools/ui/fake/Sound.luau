--!nocheck
-- Writes down which sounds the screens asked for, and when.
local Sound = { log = {} }
function Sound.play(name, options)
	table.insert(Sound.log, { os.clock(), name, options and options.volume or 1, options and options.pitch or 1 })
end
function Sound.music() end
function Sound.duck() end
return Sound
