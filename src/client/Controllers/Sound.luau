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
	seconds: number?, -- only for sounds made to go on, like fire.crackle: this long, then they fade out. Asked for again before that, they simply go on
}
type Voice = { sound: Sound, spot: Attachment, id: string, name: string, free: number, weight: number, at: any?, long: number?, born: number, pitch: number, loud: number, high: number, held: number, tune: boolean }
type Deck = {
	name: string, layers: { [string]: Sound }, loud: { [string]: number }, mood: string, on: boolean, going: boolean,
	from: number, length: number, -- where the song lies in its file, and how long it is before it begins again
	at: number, base: number?, told: number, stuck: number, -- where it is now, see follow
}
type Air = { name: string, sound: Sound, loud: number }
type Kept = { sound: Sound, there: boolean, lost: boolean, since: number }

local LOUD = 0.66 -- how loud a normal sound is, before the player's own setting
local SONG = 1.25 -- how loud the music is next to that
local HUSH = 0.55 -- how far the music steps back for a big sound
local VARY = 0.06 -- pitch wanders this much, so no two hits sound the same
local CLIMB = { 1, 9 / 8, 5 / 4, 4 / 3, 3 / 2, 5 / 3, 15 / 8, 2 } -- repeats that come fast walk up the scale
local TOO_SLOW = { spawn = true, poof = true, ["boss.fall"] = true, ["boss.land"] = true, ["foe.rally"] = true } -- not heard in a speed run
local CLIMB_GAP = 0.6 -- seconds without a repeat before the scale starts again
local FADE = 0.9 -- seconds for one music to become another, and for a long sound to end
local RISE = 0.3 -- and for a quiet long one, like a hum or a fire, to be there
local FAR = 220 -- studs. Nothing is heard from further away
local NEAR = 34 -- full loudness up to here
local AIR = 0.75 -- how loud the background life of a place is
local HELD = 0.35 -- seconds. This long after the last Sound.slow the tape runs at its usual speed again
local OPEN = 36 -- voices that are kept, each with the file it played last. To open another file costs a moment, and a hit cannot wait
local LATEST = 25 -- seconds. If a file has not said by then that it has arrived, its sounds are played all the same

local Sound = {
	fast = false, -- a speed run: a wave every second. Common/Heard sets it
}
local voices: { Voice } = {}
local decks: { Deck } = {}
local airs: { Air } = {}
local effects: SoundGroup, music: SoundGroup
local home, homeMood = "", "calm" -- the music of the place you are in
local quietTill, stillTill, breathTill, still = 0, 0, 0, 1
local levels: { [string]: { volume: number, pitch: number } } = {} -- see Sound.level
local STOPPED = 0.03 -- how fast the tape still runs while time stands still: too slow to be heard
local tape = { music = 1, effects = 1, till = 0, now = 1, stop = 0, began = 0 } -- see Sound.slow and Sound.freeze
local lesson = { on = false, till = 0, beat = 0 } -- see Sound.lesson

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

local kept: { [string]: Kept } = {} -- one silent sound for each file: it holds the file in memory from now on
local function keep(id: string): Kept
	local got = kept[id]
	if got then
		return got
	end
	local sound = Instance.new("Sound")
	sound.Name, sound.Volume, sound.SoundId = "Kept", 0, id
	local new: Kept = { sound = sound, there = false, lost = false, since = os.clock() }
	kept[id] = new
	sound.Loaded:Connect(function()
		new.there = true
	end)
	sound.Parent = SoundService
	task.spawn(function()
		ContentProvider:PreloadAsync({ sound }, function(_, status)
			new.lost = status == Enum.AssetFetchStatus.Failure
		end)
		new.there = new.there or not new.lost
		if new.lost then
			warn(`[Blank Page Nights] The sound file {id} cannot be played here. Was it uploaded by the owner of this game?`)
		end
	end)
	return new
end

-- Can this file of ours be heard on this device now? While it is still loading, a plain sound right on the blow is
-- better than the real one seconds too late, and all the late ones together.
local function ready(id: string): boolean
	if id == "" then
		return false
	end
	local one = keep(id)
	return one.there or not one.lost and os.clock() - one.since > LATEST
end

-- ───────────────────────── effects ─────────────────────────

local lastPlayed: { [string]: number } = {}
local climbs: { [string]: number } = {}
local lastCut: { [string]: number } = {}
local turns: { [string]: number } = {} -- when the next of a sound with a `chain` may begin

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
	local voice: Voice = { sound = sound, spot = spot, id = "", name = "", free = 0, weight = 0, at = nil, long = nil, born = 0, pitch = 1, loud = 1, high = 1, held = 0, tune = false }
	table.insert(voices, voice)
	return voice
end

-- A free voice, if possible one that has this file open. When too many are heard already, the least important one stops for it.
local function pickVoice(name: string, id: string, most: number, weight: number): Voice?
	local now = os.clock()
	local same, busy = 0, 0
	local open, free, worst, first = nil :: Voice?, nil :: Voice?, nil :: Voice?, nil :: Voice?
	for _, v in voices do
		if v.free > now then
			busy += 1
			if v.name == name then
				same += 1
				if not first or v.free < first.free then
					first = v
				end
			end
			if not worst or v.weight < worst.weight or v.weight == worst.weight and v.free < worst.free then
				worst = v
			end
		elseif v.id == id then
			open = v
		elseif not free or v.free < free.free then
			free = v
		end
	end
	if same >= most then
		if first and Sound.fast and now - (lastPlayed[name] or 0) >= 0.3 then
			first.sound:Stop() -- in a speed run the next boom is worth more than the end of the last one
			first.free, first.long = 0, nil
			return first
		end
		return nil
	end
	if worst and busy >= (if light() then 8 else 14) then
		if worst.weight > weight then
			return nil
		end
		worst.sound:Stop()
		worst.free, worst.long = 0, nil
		if worst.id == id then
			open = worst
		end
	end
	return open or (if #voices < OPEN then newVoice() else free or worst)
end

local function openFile(voice: Voice, id: string)
	if voice.id ~= id then
		voice.id, voice.sound.SoundId = id, id
	end
end

local function placeOf(at: any): Vector3?
	return if type(at) == "function" then (at :: any)() elseif typeof(at) == "Vector3" then at elseif typeof(at) == "CFrame" then at.Position else nil
end

-- A hum or a fire that is asked for again while it can still be heard in the same place goes on. It has no second
-- beginning, so whoever wants it for longer than a few seconds just asks again when the seconds are over.
local function goesOn(name: string, id: string, place: Vector3?, o: Options, seconds: number): boolean
	local now = os.clock()
	for _, v in voices do
		if v.name == name and v.long and v.free > now and (not place or (v.spot.WorldPosition - place).Magnitude < 12) then
			if v.id == id then
				v.free, v.at = math.max(v.free, now + seconds), if type(o.at) == "function" then o.at else nil
				if place then
					v.spot.WorldPosition = place
				end
				return true
			end
			v.name, v.free = "", math.min(v.free, now + FADE) -- a stand-in: the right file is here now and takes over
		end
	end
	return false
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
	local pitch = (o.pitch or 1) * (entry.pitch or 1)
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
	{ words = { "water", "splash", "tide", "bubble", "flood", "sizzle", "ink.", "blot." }, file = "impact_water.mp3", pitch = 0.9, volume = 0.45, gap = 0.3 },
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
	local voice = pickVoice(row.file, "rbxasset://sounds/" .. row.file, 3, 1)
	if not voice then
		return false
	end
	lastPlayed[row.file] = now
	local sound = voice.sound
	sound:Stop()
	openFile(voice, "rbxasset://sounds/" .. row.file)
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

local function start(name: string, options: Options?): boolean
	local what = find(name)
	local real = what.name
	local entry = Sounds.list[real or ""]
	if entry and entry.spare and not ready(idOf(entry.file)) then -- its file is not there yet: the closest older sound
		real = entry.spare
		entry = Sounds.list[real or ""]
	end
	local o: Options = options or {}
	local id = if entry then idOf(entry.file) else ""
	if not real or not ready(id) then
		return playPlain(name, o)
	end
	local now = os.clock()
	local since = now - (lastPlayed[name] or -9)
	local place = placeOf(o.at)
	local camera = Workspace.CurrentCamera
	local reach = entry.reach or 1
	if since < (if entry.chain then 0 else entry.gap or 0.03) or place and camera and (camera.CFrame.Position - place).Magnitude > FAR * reach then
		return false
	end
	if now < breathTill and (entry.weight or 1) <= 1 then -- nothing small may break the silence before a great blow
		return false
	end
	local soft = (entry.weight or 1) <= 1 -- a quiet long one: it comes softly and leaves softly, after its seconds
	local seconds = if entry.long and o.seconds then o.seconds + (if soft then FADE else 0) else nil
	if seconds and goesOn(name, id, place, o, seconds) then
		return true
	end
	local heavy = o.heavy or o.step == 3
	local voice = pickVoice(name, id, entry.most or 4, entry.weight or 1)
	if not voice then
		return false
	end
	-- On a slowed tape a clean note goes down with the music, and all else as far as Sound.slow says.
	local pitch = pitchOf(name, entry, o, since) * what.pitch * (if entry.tune and now >= tape.stop then tape.now elseif place and now < tape.till then tape.effects else 1)
	lastPlayed[name] = now
	local cut, take = pickCut(real, entry.cuts)
	local late = if real == what.name then Sounds.late[name] else nil
	local from = cut[1] + (if late then late[take] or 0 else 0) -- this one is only played on a blow, so its run-up is left out
	local sound = voice.sound
	sound:Stop()
	openFile(voice, id)
	sound.PlaybackRegion = NumberRange.new(from, cut[2])
	sound.LoopRegion = sound.PlaybackRegion
	sound.Looped = entry.long == true
	sound.RollOffMinDistance, sound.RollOffMaxDistance = NEAR * reach, FAR * reach
	sound.PlaybackSpeed = pitch
	sound.Volume = LOUD * what.volume * (entry.volume or 1) * (o.volume or 1) * (if heavy then 1.25 elseif o.step == 2 then 1.1 else 1)
	sound.Parent = if place then voice.spot else SoundService
	voice.name, voice.weight, voice.at = name, entry.weight or 1, if type(o.at) == "function" then o.at else nil
	voice.free = now + (seconds or (cut[2] - from) / pitch + 0.03)
	voice.long, voice.held = nil, 0
	if entry.long then
		local level = levels[name]
		voice.tune = entry.tune == true and now >= tape.stop
		voice.long, voice.pitch = sound.Volume, if voice.tune then pitch / tape.now else pitch
		voice.loud, voice.high = if level then level.volume else 1, if level then level.pitch else 1
		voice.born = if soft then now else now - RISE
		sound.Volume, sound.PlaybackSpeed = if voice.born == now then 0 else sound.Volume * voice.loud, pitch * voice.high
	end
	if place then
		voice.spot.WorldPosition = place
	end
	sound:Play()
	if heavy and real ~= "heavy" then
		Sound.play("heavy", { at = o.at })
	end
	for _, more in entry.also or {} do -- built out of several sounds
		local with: Options = { at = o.at, pitch = (o.pitch or 1) * (more.pitch or 1), volume = (o.volume or 1) * (more.volume or 1) }
		task.delay(more.at, Sound.play, more.name, with)
	end
	return true
end

-- name: from Content/Sounds, "<creature>.<word>" or "<word>". Returns false if nothing is played.
-- "hush" is a breath of silence before a great blow, see Sound.breath, only for the player whose blow it is. "hush.long"
-- lasts twice as long, for one dry sound in the middle of it, like a door that shuts. "time.stop" and "time.go", see
-- Sound.freeze, are for that player only as well.
function Sound.play(name: string, options: Options?): boolean
	if Sound.fast and TOO_SLOW[name] then
		return false
	end
	if name == "hush" or name == "hush.long" then
		if options and (options.volume or 1) < 1 then
			return false
		end
		Sound.breath(options and options.seconds or if name == "hush" then 0.22 else 0.42)
		return true
	end
	if name == "time.stop" or name == "time.go" then
		if options and (options.volume or 1) < 1 then
			return false
		end
		Sound.freeze(if name == "time.go" then 0 else options and options.seconds or 8)
		return true
	end
	local entry = Sounds.list[name]
	if entry and entry.chain and ready(idOf(entry.file)) then -- five at once are a run of five, not one loud one
		local now, gap = os.clock(), entry.gap or 0.05
		local wait = (turns[name] or 0) - now
		if wait > entry.chain then
			return false
		end
		turns[name] = math.max(now, turns[name] or 0) + gap
		if wait > 0 then
			task.delay(wait, start, name, options)
			return true
		end
	end
	return start(name, options)
end

-- Seconds since a sound was played last.
function Sound.ago(name: string): number
	return os.clock() - (lastPlayed[name] or -math.huge)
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

-- The world holds its breath before a great blow: all is silent, but sounds that go on, and the music, come back after it.
function Sound.breath(seconds: number)
	local now = os.clock()
	for _, v in voices do
		if v.long then
			v.held = now + seconds
		elseif v.free > now then
			v.sound:Stop()
			v.free = 0
		end
	end
	stillTill, breathTill = math.max(stillTill, now + seconds), now + seconds - 0.03
end

-- Time stands still: the music runs down like a record under a hand, and the wind, the fires and all else that goes on are
-- silent with it. What begins from now on is heard as always. freeze(0) lets everything run on where it stood, and so
-- does the end of the seconds.
function Sound.freeze(seconds: number)
	local now = os.clock()
	if seconds > 0 and now >= tape.stop then
		tape.began = now
	end
	tape.stop = now + seconds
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
	local calm = from.layers.calm
	local deck: Deck = { name = name, layers = {}, loud = {}, mood = mood, on = true, going = false, from = calm[1], length = calm[2] - calm[1], at = 0, told = 0, stuck = 0 }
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

-- Where the song is now. The time Roblox tells for a sound moves in little jumps, so ours runs by itself and is only
-- led by it. Whether that time counts from the start of the file or of our piece of it shows when the song begins.
local function follow(deck: Deck, dt: number)
	local told = deck.layers.calm.TimePosition
	deck.stuck = if told == deck.told and tape.now > 0.5 then deck.stuck + dt else 0
	deck.told = told
	if deck.stuck > 0.5 then
		deck.base = nil -- it does not play
		return
	end
	if not deck.base then
		if told <= 0.02 or told == deck.from then
			return -- not a sound of it yet
		end
		deck.base = if told > deck.from - 0.3 then deck.from else 0
	end
	local real = (told - (deck.base or 0)) % deck.length
	local at = deck.at + dt * tape.now
	local off = (real - at + deck.length / 2) % deck.length - deck.length / 2
	deck.at = (if math.abs(off) > 0.25 then real else at + off * (1 - math.exp(-dt * 2))) % deck.length
end

-- A tape that hardly moves only rumbles, so it goes silent on the last bit.
local function turning(): number
	return math.clamp((tape.now - 0.05) / 0.25, 0, 1)
end

local function fadeDecks(dt: number)
	local top = decks[#decks]
	local late = top ~= nil and top.on and not top.going -- the new music is still loading: the one before it goes on until then
	for i = #decks, 1, -1 do
		local deck = decks[i]
		local on = deck.going and (deck.on or late)
		late = late and not deck.going
		local track = Sounds.music[deck.name]
		local wanted = LAYERS[deck.mood] or LAYERS.calm
		local heard = false
		for layer, sound in deck.layers do
			local goal = if on then wanted[layer] or 0 else 0
			local loud = deck.loud[layer]
			loud += math.clamp(goal - loud, -dt / FADE, dt / FADE)
			deck.loud[layer] = loud
			sound.Volume = (track.volume or 0.5) * SONG * loud * turning()
			sound.PlaybackSpeed = tape.now
			heard = heard or loud > 0
		end
		if deck.going then
			follow(deck, dt)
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
		one.sound.Volume = AIR * one.loud * still * turning()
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
-- The song that is on now and how many seconds of it have been played. For everything that wants to keep its beat.
function Sound.song(): (string?, number)
	local top = decks[#decks]
	if top and top.on and top.going and top.base then
		return top.name, top.at
	end
	return nil, 0
end

-- Music steps back for a moment, so a big sound has room.
function Sound.duck(seconds: number)
	quietTill = math.max(quietTill, os.clock() + seconds)
end

-- As if somebody held back the tape: the music gets slower and deeper and stands in a great hall. 1 is the usual speed,
-- 0.85 a proud walk, 0.7 deep slow motion. `effects` does the same to all that happens in the world from now on.
-- Say it again in every frame while it lasts, then nobody can forget to end it.
function Sound.slow(speed: number, effects: number?)
	tape.music, tape.effects, tape.till = speed, effects or 1, os.clock() + HELD
end

-- ───────────────────────── start ─────────────────────────

local function group(name: string): SoundGroup
	local g = Instance.new("SoundGroup")
	g.Name = name
	g.Parent = SoundService
	return g
end

-- Slow motion while somebody learns something: the world sinks away with a dark breath, your heart beats while it lasts,
-- and with a rush everything runs on again. Say it in every frame while it lasts, nothing else is needed.
function Sound.lesson()
	local now = os.clock()
	Sound.slow(0.7, 0.75)
	if not lesson.on then
		lesson.on, lesson.beat = true, now + 0.6
		Sound.play("slow.in")
	elseif now >= lesson.beat then
		lesson.beat = now + 0.95
		Sound.play("me.heart", { volume = 1.5 })
	end
	lesson.till = now + 0.2
end

local low: EqualizerSoundEffect, hall: ReverbSoundEffect
local function slowTape(dt: number)
	local now = os.clock()
	local goal = if now < tape.stop then STOPPED elseif now < tape.till then tape.music else 1
	tape.now += (goal - tape.now) * (1 - math.exp(-dt * (if now < tape.stop then 9 else 5)))
	if math.abs(goal - tape.now) < 0.001 then
		tape.now = goal
	end
	local deep = math.clamp((1 - tape.now) / 0.15, 0, 1)
	low.Enabled, hall.Enabled = deep > 0, deep > 0 and not light() -- the hall is too much for a weak phone
	low.LowGain, low.HighGain = 4 * deep, -5 * deep
	hall.WetLevel = -40 + 30 * deep
end

local quiet = 1
local function every(dt: number)
	slowTape(dt)
	if lesson.on and os.clock() > lesson.till then
		lesson.on = false
		Sound.play("slow.out")
	end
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
			if now < tape.stop and v.born < tape.began then
				v.held = now
			end
			v.loud += ((if level then level.volume else 1) - v.loud) * near
			v.high += ((if level then level.pitch else 1) - v.high) * near
			v.sound.Volume = v.long * v.loud * math.clamp((now - v.born) / RISE, 0, 1) * math.clamp((v.free - now) / FADE, 0, 1) * math.clamp((now - v.held) / 0.4, 0, 1)
			v.sound.PlaybackSpeed = v.pitch * v.high * (if v.tune then tape.now else 1)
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
	low, hall = Instance.new("EqualizerSoundEffect"), Instance.new("ReverbSoundEffect")
	low.MidGain, low.Enabled, low.Parent = 0, false, music
	hall.DecayTime, hall.DryLevel, hall.Enabled, hall.Parent = 2.4, 0, false, music
	RunService.Heartbeat:Connect(every)
	for _, file in { "bpn-effects-1", "bpn-effects-5", "bpn-effects-6", "bpn-effects-2", "bpn-effects-4", "bpn-effects-3" } do -- the most needed first
		local id = idOf(file)
		if id ~= "" then
			local one = keep(id)
			while not one.lost and not ready(id) do
				task.wait(0.1)
			end
			for _ = 1, if one.lost then 0 elseif light() then 2 else 4 do -- a few voices that have it open already
				openFile(newVoice(), id)
				task.wait()
			end
		end
	end
end

return Sound
