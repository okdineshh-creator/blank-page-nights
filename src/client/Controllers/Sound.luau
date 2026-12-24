--!strict
-- Every sound and all music. Sounds are short pieces cut out of a few long files (see Content/Sounds), so the whole
-- game needs only a handful of uploads. A name nobody knows, or a file that is not there yet, is simply silent.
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
}
type Voice = { sound: Sound, spot: Attachment, name: string, free: number, weight: number, at: any? }
type Deck = { name: string, layers: { [string]: Sound }, loud: { [string]: number }, mood: string, on: boolean }

local VARY = 0.06 -- pitch wanders this much, so no two hits sound the same
local CLIMB = { 1, 9 / 8, 5 / 4, 4 / 3, 3 / 2, 5 / 3, 15 / 8, 2 } -- repeats that come fast walk up the scale
local CLIMB_GAP = 0.6 -- seconds without a repeat before the scale starts again
local FADE = 0.9 -- seconds for one music to become another

local Sound = {}
local voices: { Voice } = {}
local decks: { Deck } = {}
local effects: SoundGroup, music: SoundGroup
local home, homeMood = "", "calm" -- the music of the place you are in
local quietTill = 0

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

local function newVoice(): Voice
	local spot = Instance.new("Attachment")
	spot.Name = "Voice"
	spot.Parent = Workspace.Terrain
	local sound = Instance.new("Sound")
	sound.PlaybackRegionsEnabled = true
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance, sound.RollOffMaxDistance = 34, 220
	sound.SoundGroup = effects
	sound.Parent = spot
	return { sound = sound, spot = spot, name = "", free = 0, weight = 0, at = nil }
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

-- name: from Content/Sounds. Nothing happens if there is no such sound.
function Sound.play(name: string, options: Options?)
	local entry = Sounds.list[name]
	local id = if entry then idOf(entry.file or "bpn-effects") else ""
	if not entry or id == "" then
		return
	end
	local o: Options = options or {}
	local now = os.clock()
	local since = now - (lastPlayed[name] or -9)
	if since < (entry.gap or 0.03) then
		return
	end
	local pitch = (entry.pitch or 1) * (o.pitch or 1)
	if entry.climb then
		climbs[name] = if since < CLIMB_GAP then math.min((climbs[name] or 0) + 1, #CLIMB) else 1
		pitch *= CLIMB[climbs[name]]
	elseif not entry.tune then
		pitch *= 1 + (math.random() * 2 - 1) * VARY
	end
	if o.heavy or o.step == 3 then
		pitch *= 0.86
		Sound.play("heavy", { at = o.at })
	elseif o.step == 2 then
		pitch *= 1.12
	end
	local voice = pickVoice(name, entry.most or 4, entry.weight or 1)
	if not voice then
		return
	end
	lastPlayed[name] = now
	local place = placeOf(o.at)
	local sound = voice.sound
	sound:Stop()
	sound.SoundId = id
	sound.PlaybackRegion = NumberRange.new(entry.from, entry.to)
	sound.PlaybackSpeed = pitch
	sound.Volume = (entry.volume or 0.6) * (o.volume or 1)
	sound.Parent = if place then voice.spot else SoundService
	voice.name, voice.weight, voice.at = name, entry.weight or 1, if type(o.at) == "function" then o.at else nil
	voice.free = now + (entry.to - entry.from) / pitch + 0.03
	if place then
		voice.spot.WorldPosition = place
	end
	sound:Play()
end

-- ───────────────────────── music ─────────────────────────
-- A track has up to three layers of the same length that start together: calm, fight and boss. Changing the mood only
-- fades layers in and out, so the tune never breaks.

local LAYERS: { [string]: { [string]: number } } = { calm = { calm = 1 }, fight = { calm = 0.75, fight = 1 }, boss = { calm = 0.5, fight = 1, boss = 1 } }

local function newDeck(name: string, mood: string): Deck?
	local track = Sounds.music[name]
	if not track or idOf(track.file) == "" then
		return nil
	end
	local deck: Deck = { name = name, layers = {}, loud = {}, mood = mood, on = true }
	for layer, region in track.layers do
		local sound = Instance.new("Sound")
		sound.Name = name .. "." .. layer
		sound.SoundId = idOf(track.file)
		sound.PlaybackRegionsEnabled = true
		sound.PlaybackRegion = NumberRange.new(region[1], region[2])
		sound.LoopRegion = NumberRange.new(region[1], region[2])
		sound.Looped = true
		sound.Volume = 0
		sound.SoundGroup = music
		sound.Parent = SoundService
		deck.layers[layer], deck.loud[layer] = sound, 0
	end
	for _, sound in deck.layers do
		sound:Play()
	end
	return deck
end

local function fadeDecks(dt: number)
	for i = #decks, 1, -1 do
		local deck = decks[i]
		local track = Sounds.music[deck.name]
		local wanted = LAYERS[deck.mood] or LAYERS.calm
		local heard = false
		for layer, sound in deck.layers do
			local goal = if deck.on then wanted[layer] or 0 else 0
			local loud = deck.loud[layer]
			loud += math.clamp(goal - loud, -dt / FADE, dt / FADE)
			deck.loud[layer] = loud
			sound.Volume = (track.volume or 0.5) * loud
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

-- mood: "calm", "fight" or "boss". name = nil goes back to the music of the place you are in.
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
	fadeDecks(dt)
	local goal = if os.clock() < quietTill then 0.35 else 1
	quiet += (goal - quiet) * (1 - math.exp(-dt * (if goal < quiet then 14 else 2.5)))
	music.Volume = setting("music", 75) / 100 * quiet
	effects.Volume = setting("sound", 100) / 100
	for _, v in voices do
		local place = if v.at and v.free > os.clock() then placeOf(v.at) else nil
		if place then
			v.spot.WorldPosition = place
		end
	end
end

function Sound.start()
	effects, music = group("Effects"), group("Music")
	RunService.Heartbeat:Connect(every)
	local id = idOf("bpn-effects")
	if id ~= "" then
		local first = Instance.new("Sound")
		first.SoundId = id
		ContentProvider:PreloadAsync({ first })
		first:Destroy()
	end
end

return Sound
