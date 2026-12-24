--!strict
-- Every sound and piece of music by name, and where it sits inside our long sound files.
-- All of them are our own, made in code. Seconds are measured from the start of the file.
export type Entry = {
	from: number, to: number, -- seconds
	file: string?, -- "bpn-effects" when left out
	volume: number?, pitch: number?,
	most: number?, -- how many of it at once, default 4
	gap: number?, -- not again within this many seconds, default 0.03
	weight: number?, -- when too many play at once the lightest go first, default 1
	climb: boolean?, -- quick repeats walk up a scale
	tune: boolean?, -- a melody: pitch never wanders
}
export type Track = { file: string, volume: number?, place: boolean?, layers: { [string]: { number } } }

-- Written in once the files are uploaded, for example "rbxassetid://123". Empty means silent.
local files: { [string]: string } = {
	["bpn-effects"] = "",
	["bpn-music-1"] = "",
	["bpn-music-2"] = "",
}

local list: { [string]: Entry } = {}
local music: { [string]: Track } = {}

return { files = files, list = list, music = music }
