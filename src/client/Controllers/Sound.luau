--!strict
-- Every sound and all music. Sounds are short pieces cut out of one long file (see Content/Sounds), so the whole game
-- needs only a handful of uploads. A name nobody knows, or a file that is not there yet, is simply silent.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local Sounds = require(ReplicatedStorage:WaitForChild("Shared").Content.Sounds)
local State = require(script.Parent.State)

type Options = {
	at: any?, -- Vector3, or a function that returns where it is now. Nothing = not in the world, always as loud
	pitch: number?, volume: number?,
	step: number?, heavy: boolean?, -- combo step: the second is higher, the heavy one deep with a thump under it
	seconds: number?, -- only for sounds made to go on, like fire.crackle: this long, then they fade out
}
type Voice = { sound: Sound, spot: Attachment, name: string, free: number, weight: number, at: any?, long: number?, pitch: number, loud: number, high: number }
type Deck = { name: string, layers: { [string]: Sound }, loud: { [string]: number }, mood: string, on: boolean, going: boolean }
type Air = { name: string, sound: Sound, loud: number }

local LOUD = 0.66 -- how loud a normal sound is, before the player's own setting
local SONG = 1.25 -- how loud the music is next to that
local HUSH = 0.55 -- how far the music steps back for a big sound
local VARY = 0.06 -- pitch wanders this much, so no two hits sound the same
local CLIMB = { 1, 9 / 8, 5 / 4, 4 / 3, 3 / 2, 5 / 3, 15 / 8, 2 } -- repeats that come fast walk up the scale
local CLIMB_GAP = 0.6 -- seconds without a repeat before the scale starts again
local FADE = 0.9 -- seconds for one music to become another, and for a long sound to end
local FAR = 220 -- studs. Nothing is heard from further away
local NEAR = 34 -- full loudness up to here
local AIR = 0.75 -- how loud the background life of a place is

local Sound = {}
local voices: { Voice } = {}
local decks: { Deck } = {}
local airs: { Air } = {}
local effects: SoundGroup, music: SoundGroup
local home, homeMood = "", "calm" -- the music of the place you are in
local quietTill, stillTill, still = 0, 0, 1
local levels: { [string]: { volume: number, pitch: number } } = {} -- see Sound.level

-- ───────────────────────── settings and files ─────────────────────────

local function setting(name: string, usual: number): number
	local view = State.view
	return if view and view.settings then tonumber(view.settings[name]) or usual else usual
end

local function light(): boolean
	local view = State.view
	return view ~= nil and view.settings ~= nil and view.settings.effects == "light"
end

local ids: { [string]: string } = {}
-- The id of one of our files. Before the ids are written down, a Sound with the file's name anywhere in
-- Workspace or SoundService does the job, so new files can be tried in Studio by just putting them there.
local function idOf(file: string): string
	local id = ids[file]
	if id == nil then
		id = Sounds.files[file] or ""
		if id == "" then
			local found = Workspace:FindFirstChild(file, true) or SoundService:FindFirstChild(file, true)
			id = if found and found:IsA("Sound") then found.SoundId else ""
		end
		ids[file] = id
	end
	return id
end

-- ───────────────────────── effects ─────────────────────────

local lastPlayed: { [string]: number } = {}
local climbs: { [string]: number } = {}
local lastCut: { [string]: number } = {}

-- The sound behind a name, its own pitch and loudness. "dob.boom.big" is not in the list, but "boom" is a word any
-- creature may use: it gets the sound of that word, a little higher or lower for each creature, and deeper when it is
-- "big". Animations say only the word. They are quieter, because the attack has its own sounds.
type Known = { name: string?, pitch: number, volume: number }
local known: { [string]: Known } = {}
local function find(name: string): Known
	local got = known[name]
	if got then
		return got
	end
	local real: string?, pitch, volume = name, 1, 1
	if not Sounds.list[name] then
		local who, word, size = string.match(name, "^(%w+)%.(%a+)%d*%.?(%a*)")
		local same: string? = if word then Sounds.words[name] or Sounds.words[string.lower(word)] else nil
		if who and same then
			local own = 0
			for i = 1, #who do
				own = (own * 31 + string.byte(who, i)) % 997
			end
			real, pitch = same, (0.86 + 0.28 * own / 996) * (if size == "big" then 0.8 else 1)
		else
			real, volume = Sounds.words[name], 0.55
		end
	end
	local new: Known = { name = real, pitch = pitch, volume = volume }
	known[name] = new
	return new
end

local function newVoice(): Voice
	local spot = Instance.new("Attachment")
	spot.Name = "Voice"
	spot.Parent = Workspace.Terrain
	local sound = Instance.new("Sound")
	sound.PlaybackRegionsEnabled = true
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.SoundGroup = effects
	sound.Parent = spot
	return { sound = sound, spot = spot, name = "", free = 0, weight = 0, at = nil, long = nil, pitch = 1, loud = 1, high = 1 }
end

-- A free voice, or the least important one that is nearly over.
local function pickVoice(name: string, most: number, weight: number): Voice?
	local now = os.clock()
	local limit = if light() then 8 else 14
	local same, best = 0, nil :: Voice?
	for i, v in voices do
		if v.free > now and v.name == name then
			same += 1
		end
		if i <= limit then
			local better = best == nil or (v.free <= now and best.free > now) or (best.free > now and (v.weight < best.weight or (v.weight == best.weight and v.free < best.free)))
			if better then
				best = v
			end
		end
	end
	if same >= most then
		return nil
	end
	if #voices < limit and (not best or best.free > now) then
		best = newVoice()
		table.insert(voices, best :: Voice)
	end
	return if best and (best.free <= now or best.weight <= weight) then best else nil
end

local function placeOf(at: any): Vector3?
	return if type(at) == "function" then (at :: any)() elseif typeof(at) == "Vector3" then at elseif typeof(at) == "CFrame" then at.Position else nil
end

-- One of the takes, but not the same one twice in a row.
local function pickCut(name: string, cuts: { { number } }): ({ number }, number)
	local i = math.random(#cuts)
	if #cuts > 1 and i == lastCut[name] then
		i = i % #cuts + 1
	end
	lastCut[name] = i
	return cuts[i], i
end

-- How much higher or lower this time: combo steps, quick repeats, and a little chance.
local function pitchOf(name: string, entry: Sounds.Entry, o: Options, since: number): number
	local pitch = o.pitch or 1
	if entry.climb then
		climbs[name] = if since < CLIMB_GAP then math.min((climbs[name] or 0) + 1, #CLIMB) else 1
		pitch *= CLIMB[climbs[name]]
	elseif not entry.tune then
		pitch *= 1 + (math.random() * 2 - 1) * VARY
	end
	if o.heavy or o.step == 3 then
		pitch *= if entry.tune then 3 / 4 else 0.86
	elseif o.step == 2 then
		pitch *= 9 / 8
	end
	return pitch
end

-- While a file of ours is not uploaded, the few plain sounds that Roblox puts into every game stand in for it: a thud
-- for blows, a splash for water, a rush of air for casts, a rustle for pages. The first row with a word of the name counts.
type Plain = { words: { string }, file: string, pitch: number, volume: number, gap: number }
local PLAIN: { Plain } = {
	{ words = { "water", "splash", "tide", "bubble", "flood", "sizzle", "ink." }, file = "impact_water.mp3", pitch = 0.9, volume = 0.45, gap = 0.3 },
	{ words = { "heavy", "slam", "boom", "quake", "break", "burst", "finish", "crack", "thud", "stomp", "crush" }, file = "action_jump_land.mp3", pitch = 0.5, volume = 1.3, gap = 0.07 },
	{ words = { "hit", "hurt", "strike", "claw", "fist", "bite", "fall", "drop", "stick", "punch", "groan", "rivet" }, file = "action_jump_land.mp3", pitch = 0.95, volume = 0.7, gap = 0.07 },
	{ words = { "cast", "launch", "swing", "flap", "whirl", "dash", "poof", "spawn", "leap", "fly" }, file = "action_jump.mp3", pitch = 0.75, volume = 0.5, gap = 0.2 },
	{ words = { "book", "page", "paper", "take" }, file = "action_get_up.mp3", pitch = 1.2, volume = 0.3, gap = 1.5 },
}
local NOTHING: Plain = { words = {}, file = "", pitch = 1, volume = 0, gap = 0 } -- for steps, buttons and all the rest
local plains: { [string]: Plain } = {}
local function plainOf(name: string): Plain
	local got = plains[name]
	if got then
		return got
	end
	got = NOTHING
	if not (string.find(name, "^step%.") or string.find(name, "^me%.") or string.find(name, "^ui%.")) then
		for i = #PLAIN, 1, -1 do
			for _, word in PLAIN[i].words do
				if string.find(name, word, 1, true) then
					got = PLAIN[i]
				end
			end
		end
	end
	plains[name] = got
	return got
end

local function playPlain(name: string, o: Options): boolean
	local row = plainOf(name)
	local now = os.clock()
	local place, camera = placeOf(o.at), Workspace.CurrentCamera
	if row.file == "" or now - (lastPlayed[row.file] or -9) < row.gap or place and camera and (camera.CFrame.Position - place).Magnitude > FAR then
		return false
	end
	local voice = pickVoice(row.file, 3, 1)
	if not voice then
		return false
	end
	lastPlayed[row.file] = now
	local sound = voice.sound
	sound:Stop()
	sound.SoundId = "rbxasset://sounds/" .. row.file
	sound.PlaybackRegion, sound.Looped = NumberRange.new(0, 60000), false
	sound.RollOffMinDistance, sound.RollOffMaxDistance = NEAR, FAR
	sound.PlaybackSpeed = row.pitch * (o.pitch or 1) * (0.9 + math.random() * 0.2) * (if o.heavy or o.step == 3 then 0.7 elseif o.step == 2 then 1.1 else 1)
	sound.Volume = LOUD * row.volume * (o.volume or 1)
	sound.Parent = if place then voice.spot else SoundService
	voice.name, voice.weight, voice.at, voice.long = row.file, 1, nil, nil
	voice.free = now + 0.7
	if place then
		voice.spot.WorldPosition = place
	end
	sound:Play()
	return true
end

-- name: from Content/Sounds, "<creature>.<word>" or "<word>". Returns false if nothing is played.
function Sound.play(name: string, options: Options?): boolean
	local what = find(name)
	local real = what.name
	local entry = Sounds.list[real or ""]
	if entry and entry.spare and idOf(entry.file) == "" then -- its file is not there yet: the closest older sound
		real = entry.spare
		entry = Sounds.list[real or ""]
	end
	local id = if entry then idOf(entry.file) else ""
	local o: Options = options or {}
	if not real or id == "" then
		return playPlain(name, o)
	end
	local now = os.clock()
	local since = now - (lastPlayed[name] or -9)
	local place = placeOf(o.at)
	local camera = Workspace.CurrentCamera
	local reach = entry.reach or 1
	if since < (entry.gap or 0.03) or place and camera and (camera.CFrame.Position - place).Magnitude > FAR * reach then
		return false
	end
	local heavy = o.heavy or o.step == 3
	local voice = pickVoice(name, entry.most or 4, entry.weight or 1)
	if not voice then
		return false
	end
	local pitch = pitchOf(name, entry, o, since) * what.pitch
	lastPlayed[name] = now
	local cut, take = pickCut(real, entry.cuts)
	local late = if real == what.name then Sounds.late[name] else nil
	local from = cut[1] + (if late then late[take] or 0 else 0) -- this one is only played on a blow, so its run-up is left out
	local sound = voice.sound
	sound:Stop()
	sound.SoundId = id
	sound.PlaybackRegion = NumberRange.new(from, cut[2])
	sound.LoopRegion = sound.PlaybackRegion
	sound.Looped = entry.long == true
	sound.RollOffMinDistance, sound.RollOffMaxDistance = NEAR * reach, FAR * reach
	sound.PlaybackSpeed = pitch
	sound.Volume = LOUD * what.volume * (entry.volume or 1) * (o.volume or 1) * (if heavy then 1.25 elseif o.step == 2 then 1.1 else 1)
	sound.Parent = if place then voice.spot else SoundService
	voice.name, voice.weight, voice.at = name, entry.weight or 1, if type(o.at) == "function" then o.at else nil
	voice.free = now + (if entry.long and o.seconds then o.seconds else (cut[2] - from) / pitch + 0.03)
	voice.long = nil
	if entry.long then
		local level = levels[name]
		voice.long, voice.pitch = sound.Volume, pitch
		voice.loud, voice.high = if level then level.volume else 1, if level then level.pitch else 1
		sound.Volume, sound.PlaybackSpeed = sound.Volume * voice.loud, pitch * voice.high
	end
	if place then
		voice.spot.WorldPosition = place
	end
	sound:Play()
	if heavy and real ~= "heavy" then
		Sound.play("heavy", { at = o.at })
	end
	return true
end

-- Ends a sound that goes on, before its seconds are over.
function Sound.stop(name: string)
	for _, v in voices do
		if v.name == name and v.free > os.clock() then
			v.sound:Stop()
			v.free, v.long = 0, nil
		end
	end
	levels[name] = nil
end

-- How loud (0 to 1) and how high a sound that goes on is from now on: a fire that grows, stone that strains more and more.
-- May be said before the sound begins and as often as you like. It counts until the sound ends.
function Sound.level(name: string, volume: number, pitch: number?)
	local level = levels[name]
	if level then
		level.volume, level.pitch = volume, pitch or 1
	else
		levels[name] = { volume = volume, pitch = pitch or 1 }
	end
end

-- Real silence: everything that is heard stops at once, music and background too. What is played from now on is heard.
function Sound.hush(seconds: number)
	for _, v in voices do
		if v.free > os.clock() then
			v.sound:Stop()
			v.free, v.long = 0, nil
		end
	end
	table.clear(levels)
	stillTill = math.max(stillTill, os.clock() + seconds)
end

-- ───────────────────────── music ─────────────────────────
-- A track has up to three layers of the same length that start together: calm, fight and boss. Changing the mood only
-- fades layers in and out, so the tune never breaks.

local LAYERS: { [string]: { [string]: number } } = { calm = { calm = 1 }, fight = { calm = 0.75, fight = 1 }, boss = { calm = 0.5, fight = 1, boss = 1 } }

-- A piece of a file that goes round and round, silent at first.
local function newLoop(name: string, file: string, region: { number }, group: SoundGroup): Sound
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = idOf(file)
	sound.PlaybackRegionsEnabled = true
	sound.PlaybackRegion = NumberRange.new(region[1], region[2])
	sound.LoopRegion = NumberRange.new(region[1], region[2])
	sound.Looped = true
	sound.Volume = 0
	sound.SoundGroup = group
	sound.Parent = SoundService
	return sound
end

local function newDeck(name: string, mood: string): Deck?
	local track = Sounds.music[name]
	local from: any = if track and idOf(track.file) == "" then track.spare else track
	if not from or idOf(from.file) == "" then
		return nil
	end
	local deck: Deck = { name = name, layers = {}, loud = {}, mood = mood, on = true, going = false }
	local all: { Instance } = {}
	for layer, region in from.layers do
		local sound = newLoop(name .. "." .. layer, from.file, region, music)
		deck.layers[layer], deck.loud[layer] = sound, 0
		table.insert(all, sound)
	end
	task.spawn(function() -- all layers start in the same moment, once every one of them is loaded
		ContentProvider:PreloadAsync(all)
		if deck.on then
			for _, sound in deck.layers do
				sound:Play()
			end
			deck.going = true
		end
	end)
	return deck
end

local function fadeDecks(dt: number)
	for i = #decks, 1, -1 do
		local deck = decks[i]
		local track = Sounds.music[deck.name]
		local wanted = LAYERS[deck.mood] or LAYERS.calm
		local heard = false
		for layer, sound in deck.layers do
			local goal = if deck.on and deck.going then wanted[layer] or 0 else 0
			local loud = deck.loud[layer]
			loud += math.clamp(goal - loud, -dt / FADE, dt / FADE)
			deck.loud[layer] = loud
			sound.Volume = (track.volume or 0.5) * SONG * loud
			heard = heard or loud > 0
		end
		if not deck.on and not heard then
			for _, sound in deck.layers do
				sound:Destroy()
			end
			table.remove(decks, i)
		end
	end
end

local function switch(name: string, mood: string)
	local top = decks[#decks]
	if top and top.on and top.name == name then
		top.mood = mood
		return
	end
	for _, deck in decks do
		deck.on = false
	end
	local deck = newDeck(name, mood)
	if deck then
		table.insert(decks, deck)
	end
end

-- Birds, wind, water and far bells of the place you are in. A show pushes them back, but they never stop.
local function fadeAirs(dt: number)
	local top = decks[#decks]
	local show = top ~= nil and top.on and top.name ~= home
	local here = false
	for i = #airs, 1, -1 do
		local one = airs[i]
		local goal = if one.name ~= home then 0 elseif show then 0.2 else 1
		here = here or one.name == home
		one.loud += math.clamp(goal - one.loud, -dt / FADE, dt / FADE)
		one.sound.Volume = AIR * one.loud * still
		if one.name ~= home and one.loud <= 0 then
			one.sound:Destroy()
			table.remove(airs, i)
		end
	end
	local region = Sounds.air[home]
	if not here and region and idOf("bpn-places") ~= "" then
		local sound = newLoop("Air." .. home, "bpn-places", region, effects)
		sound:Play()
		table.insert(airs, { name = home, sound = sound, loud = 0 })
	end
end

-- mood: "calm", "fight" or "boss". name = nil goes back to the music of the place you are in.
-- The music of a place brings its background life with it.
function Sound.music(name: string?, mood: string?)
	if name == nil then
		switch(home, homeMood)
		return
	end
	local track = Sounds.music[name]
	if track and track.place then
		local away = decks[#decks]
		local elsewhere = away and away.on and not Sounds.music[away.name].place
		home, homeMood = name, mood or "calm"
		if elsewhere then
			return -- a show is on. The place's music comes back when it ends
		end
	end
	switch(name, mood or "calm")
end

-- Music steps back for a moment, so a big sound has room.
function Sound.duck(seconds: number)
	quietTill = math.max(quietTill, os.clock() + seconds)
end

-- ───────────────────────── start ─────────────────────────

local function group(name: string): SoundGroup
	local g = Instance.new("SoundGroup")
	g.Name = name
	g.Parent = SoundService
	return g
end

local quiet = 1
local function every(dt: number)
	still = if os.clock() < stillTill then math.max(0, still - dt * 40) else math.min(1, still + dt * 1.6)
	fadeDecks(dt)
	fadeAirs(dt)
	local goal = if os.clock() < quietTill then HUSH else 1
	quiet += (goal - quiet) * (1 - math.exp(-dt * (if goal < quiet then 14 else 2.5)))
	music.Volume = setting("music", 75) / 100 * quiet * still
	effects.Volume = setting("sound", 100) / 100
	local now = os.clock()
	for _, v in voices do
		local place = if v.at and v.free > now then placeOf(v.at) else nil
		if place then
			v.spot.WorldPosition = place
		end
		if v.long then -- it would go round forever
			local level = levels[v.name]
			local near = 1 - math.exp(-dt * 12)
			v.loud += ((if level then level.volume else 1) - v.loud) * near
			v.high += ((if level then level.pitch else 1) - v.high) * near
			v.sound.Volume = v.long * v.loud * math.clamp((v.free - now) / FADE, 0, 1)
			v.sound.PlaybackSpeed = v.pitch * v.high
			if v.free <= now then
				v.sound:Stop()
				v.long = nil
				levels[v.name] = nil
			end
		end
	end
end

function Sound.start()
	effects, music = group("Effects"), group("Music")
	RunService.Heartbeat:Connect(every)
	for _, file in { "bpn-effects-1", "bpn-effects-5", "bpn-effects-6", "bpn-effects-2", "bpn-effects-4", "bpn-effects-3" } do -- so that the first hit is not silent
		local id = idOf(file)
		if id ~= "" then
			local first = Instance.new("Sound")
			first.SoundId = id
			ContentProvider:PreloadAsync({ first })
			first:Destroy()
		end
	end
end

return Sound
