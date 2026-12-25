--!strict
-- Plays effects. Every file under this folder is loaded once and gives a table of entries (see docs/INTERFACES.md).
-- An attack without an entry gets a plain effect in its own colours, so the game never waits for a file.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Kit = require(Shared.Kit)
local Shapes = require(Shared.Rules.Shapes)
local Try = require(Shared.Util.Try)
local Controllers = script.Parent:WaitForChild("Controllers")
local Painter = require(Controllers.Painter)
local Tempo = require(Controllers.Tempo)

export type Entry = { length: any, draw: any, cues: { any }?, hit: number?, scene: any?, move: any?, after: any?, stay: number?, blows: any?, foes: any? }
type Cue = { at: number, kind: string, value: any, more: any? }
type Playing = {
	id: string, entry: Entry, c: any, t: number, length: number, line: any?, -- line: for scenes with a clock of their own
	cues: { Cue }, nextCue: number, layer: Painter.Layer?, d: any, began: number, pieces: any?, broken: boolean, mine: boolean,
	great: boolean, warned: boolean, -- great: the attack of the scene that is on. warned: its marks on the ground are still up
	loose: boolean?, -- its hold on the enemies failed
	depth: Kit.Depth?, after: any?, stay: number, -- what stays on the ground after the first blow, and for how long
}

local MOST = { full = 46, low = 18 } -- effects at once

local Fx = {}
local entries: { [string]: Entry } = {}
local loaded = false
local playing: { Playing } = {}
local spare: { { layer: Painter.Layer, d: any } } = {}
local Sound: any, Screen: any, Stage: any = nil, nil, nil
local eye = CFrame.new()

local PLAIN: Entry = { length = Kit.Floor.length, draw = Kit.Floor.plain, cues = nil }

-- ───────────── loading ─────────────
local function load()
	if loaded then
		return
	end
	loaded = true
	for _, module in script:GetDescendants() do
		if module:IsA("ModuleScript") then
			local ok, pack = pcall(require :: any, module)
			if not ok then
				warn(`[Blank Page Nights] effect file {module.Name}: {pack}`)
			elseif type(pack) == "table" then
				for id, entry in pack :: { [any]: any } do
					if type(id) == "string" and type(entry) == "table" and (type(entry.draw) == "function" or type(entry.move) == "function") then
						entries[id] = entry
					end
				end
			end
		end
	end
end

function Fx.has(id: string): boolean
	load()
	return entries[id] ~= nil
end

function Fx.entry(id: string): Entry?
	load()
	return entries[id]
end

-- Where a beast stands during an attack ("puddle.special") or between attacks ("puddle.fight"). nil = its usual place.
function Fx.move(id: string, t: number, c: any): CFrame?
	load()
	local entry = entries[id]
	if not entry or not entry.move then
		return nil
	end
	local ok, at = pcall(entry.move, t, c)
	return if ok and typeof(at) == "CFrame" then at else nil
end

-- Where an enemy is drawn while an effect has hold of it: lifted, pulled, tilted. at: where it really stands. An entry says it with
-- foes = function(t, c, at, foe) -> CFrame?   t is the time of its own scene. Only the picture moves, the fight knows nothing of it.
function Fx.foe(at: CFrame, foe: any): CFrame
	for _, p in playing do
		if p.entry.foes and not p.broken and not p.loose and p.t <= p.length then
			local own: number? = if p.line then Kit.Cutscene.clock(p.line, p.t) else p.t
			if own then
				local ok, to = pcall(p.entry.foes, own, p.c, at, foe)
				if ok and typeof(to) == "CFrame" then
					at = to
				elseif not ok then
					p.loose = true -- it lets go of them for good, the rest of the picture goes on
					warn("Effect " .. p.id .. " could not hold an enemy: " .. tostring(to))
				end
			end
		end
	end
	return at
end

-- ───────────── cues ─────────────
-- When each blow of an attack lands, for { "each", ... }.
local function beats(c: any): (number, number)
	local a = c.attack
	if not a or not a.shape then
		return math.max(1, #c.hits), 0.08
	elseif a.shape == "bolt" or a.shape == "chain" then
		return if c.spots then math.max(1, #c.spots) else a.count or 1, if a.shape == "chain" then 0.07 else a.gap or 0.08
	end
	return Shapes.beats(a)
end

local function cuesOf(entry: Entry, c: any, line: any?): { Cue }
	local out: { Cue } = {}
	local function add(at: number, cue: any)
		table.insert(out, { at = at, kind = cue[2], value = cue[3], more = cue[4] })
	end
	for _, cue in entry.cues or {} do
		local at = cue[1]
		local after = cue.after or 0 -- { "hit", "sound", "dob.boom", after = 0.4 }: so long after the blow, or before it
		if at == "hit" then
			add(math.max(0, c.hit + after), cue)
		elseif at == "each" or at == "last" then
			local n, gap = beats(c)
			n = math.min(n, 16)
			for i = if at == "each" then 1 else n, n do
				add(math.max(0, c.hit + (i - 1) * gap + after), cue)
			end
		elseif type(at) == "number" then
			local when: number = at
			if line then -- the scene's own time, turned into seconds after the tap
				local own = line.entry.hit or line.hit - line.opening
				when = if at < own then line.opening + line.late + (at - line.begin) / line.rate else line.hit + at - own
			end
			if when >= 0 or cue[2] ~= "sound" then
				add(math.max(0, when), cue)
			end
		end
	end
	return out
end

local function tint(c: any, name: any): Color3
	if typeof(name) == "Color3" then
		return name
	elseif type(name) == "string" and typeof(c.color[name]) == "Color3" then
		return c.color[name]
	end
	return c.color.light
end

-- One cue. at: seconds after the start, for the place a sound comes from.
-- Full screen ones: { t, "vignette", 0.6, "C01830" }  { t, "tint", 0.3, "FF9A3D" }  { t, "haze", 0.5 }
-- { t, "still", 1.7, 1 }: time stands still, the picture has no colours for so many seconds (0.5: only half of them)
function Fx.cue(cue: Cue, c: any)
	local kind, value = cue.kind, cue.value
	if kind == "sound" then
		if Sound then
			local place: Vector3 = if cue.at >= c.hit - 0.01 and c.hit > 0 then c.to else c.from.Position
			local basic = c.step ~= nil
			Sound.play(value, { at = place, step = if basic then c.step else nil, heavy = if basic then c.heavy else nil, volume = if c.mine or c.enemy then 1 else 0.45 })
		end
		return
	elseif kind == "ground" then -- the sound of ground that goes on burning, as long as it does
		if Sound then
			Sound.play(`ground.{c.color.id}`, { at = c.to, seconds = value, volume = if c.mine or c.enemy then 1 else 0.45 })
		end
		return
	elseif not Screen or kind == "burst" or kind == "number" then
		return -- sparks and numbers come from the real hits, see Common/Feel
	end
	local near = 1
	if not c.mine then
		near = math.clamp(1.3 - (c.to - eye.Position).Magnitude / 90, 0, 1) * (if c.enemy then 1 else 0.35)
	end
	if kind == "shake" then
		if near > 0.05 then
			Screen.shake(value * near)
		end
	elseif c.mine or c.enemy and near > 0.5 then
		if kind == "flash" then
			Screen.flash(tint(c, value))
		elseif kind == "split" then
			Screen.split(value)
		elseif kind == "stop" then
			Screen.stop(value)
		elseif kind == "slow" then
			Screen.slow(value)
		elseif kind == "impact" then
			Screen.impact(value)
		elseif kind == "lines" then
			Screen.lines(value or 0.5)
		elseif Stage and kind == "still" then
			Stage.still(value, cue.more)
		elseif Stage and (kind == "vignette" or kind == "tint" or kind == "haze") then
			Stage.wash(kind, value, if cue.more then (if type(cue.more) == "string" and #cue.more == 6 then Color3.fromHex(cue.more) else tint(c, cue.more)) else c.color.main)
		end
	end
end

-- ───────────── playing ─────────────
local function finish(p: Playing)
	local layer = p.layer
	if layer then
		layer:clear()
		table.insert(spare, { layer = layer, d = p.d })
		p.layer = nil
	end
end

local function weight(p: Playing): number -- what may go first when there is too much: old effects of other players
	return (if p.mine then 100 else 0) - p.t
end

-- c: see docs/INTERFACES.md. scene: the timing of a cutscene that Stage already started. Returns a function that ends it early.
function Fx.play(id: string, c: any, scene: any?): () -> ()
	load()
	local entry: Entry = entries[id] or PLAIN
	if not entry.draw then
		entry = PLAIN
	end
	if entry == PLAIN and not (c.attack and c.attack.shape) then
		return function() end
	end
	c.heavy = c.heavy or c.step == 3
	c.hits = c.hits or {}
	local line: any = if scene then scene elseif entry.hit and entry.scene then Kit.Cutscene.new(entry, c, 0) else nil
	local long: any = entry.length
	local length: number = if line then line.length elseif type(long) == "function" then (long :: any)(c) else long
	if length <= 0 then
		length = c.hit + 0.5
	end
	local pieces: any = nil
	if c.enemy and c.attack.shape then
		pieces = Kit.Floor.pieces(c)
	end
	-- what an ultimate or a burst leaves on the ground, and the later blows of a deep one
	local depth: Kit.Depth? = if Kit.Depth.is(c.attack.id) then Kit.Depth.of(c.attack.id, c.short) else nil
	local after: any = entry.after or (if depth then Kit.After.draw else nil)
	local stay: number = if after then entry.stay or (if depth then depth.after else 4) else 0
	local cues = cuesOf(entry, c, line)
	if depth and not entry.blows then
		for i = 2, #depth.blows do
			local at = c.hit + depth.blows[i].at
			table.insert(cues, { at = at, kind = "shake", value = 0.45 + 0.15 * i })
			table.insert(cues, { at = at, kind = "sound", value = `{c.color.id}.burst` })
			table.insert(cues, { at = at, kind = "split", value = 0.6 })
		end
	end
	if depth and #depth.blows >= 3 and c.hit > 1 then -- the great ones: everything holds its breath before the blow
		table.insert(cues, { at = c.hit - 0.22, kind = "sound", value = "hush" })
	end
	if depth and depth.burn > 0 and after then
		table.insert(cues, { at = c.hit + 0.4, kind = "ground", value = stay })
	end
	table.sort(cues, function(a: Cue, b: Cue)
		return a.at < b.at
	end)
	-- too much at once: the oldest effect of another player leaves
	local most = if Painter.low then MOST.low else MOST.full
	if #playing >= most then
		local worst, at = math.huge, 0
		for i, p in playing do
			if not p.pieces and weight(p) < worst then
				worst, at = weight(p), i
			end
		end
		if at > 0 then
			finish(playing[at])
			table.remove(playing, at)
		end
	end
	local paint = table.remove(spare)
	if not paint then
		local layer = Painter.layer()
		paint = { layer = layer, d = layer:draw() }
	end
	local one: Playing = {
		id = id, entry = entry, c = c, t = 0, length = length, line = line, cues = cues, nextCue = 1,
		layer = (paint :: any).layer, d = (paint :: any).d, began = Tempo.clock(), pieces = pieces, broken = false, mine = c.mine == true or c.enemy == true,
		great = scene ~= nil, warned = pieces ~= nil,
		depth = depth, after = after, stay = stay,
	}
	table.insert(playing, one)
	return function()
		one.length, one.pieces, one.stay = 0, nil, 0
	end
end

local said: { [string]: boolean } = {}
local function complain(p: Playing, why: any)
	if not said[p.id] then
		said[p.id] = true
		warn(`[Blank Page Nights] effect {p.id}: {why}`)
	end
end

-- since: seconds after the first blow
local function aftermath(p: Playing, d: any, since: number)
	local depth = p.depth
	if depth and not p.entry.blows then
		for i = 2, #depth.blows do
			Kit.After.blow(d, since - depth.blows[i].at, p.c, i, depth.radius)
		end
	end
	if since >= 0 and since < p.stay and p.after then
		local ok, why = pcall(p.after, d, since, p.c, depth or Kit.Depth.Burst)
		if not ok then
			p.after = nil
			complain(p, why)
		end
	end
end

-- One picture of one effect. False = it is over.
local function show(p: Playing, dt: number, camera: CFrame): boolean
	p.t += dt
	local t = p.t
	local cue = p.cues[p.nextCue]
	while cue and t >= cue.at do
		p.nextCue += 1
		Fx.cue(cue, p.c)
		cue = p.cues[p.nextCue]
	end
	local layer = p.layer :: Painter.Layer
	layer:open()
	local d = p.d
	d.low, d.eye = layer.low, camera
	-- warnings run on the real clock: they must not wait for a hit-stop
	p.warned = p.pieces ~= nil and Kit.Floor.warn(d, Tempo.clock() - p.began, p.pieces)
	if t <= p.length and not p.broken then
		local own: number? = if p.line then Kit.Cutscene.clock(p.line, t) else t
		if own then
			local ok, why = pcall(p.entry.draw, d, own, p.c)
			if not ok then
				p.broken = true
				complain(p, why)
			end
		end
	end
	local since = t - p.c.hit
	if p.stay > 0 and since > -0.4 then
		aftermath(p, d, since)
	end
	layer:close()
	return t <= p.length or since <= p.stay or p.warned
end

local missed = 0
-- While a scene is on and pieces are missing, the oldest small effects leave, a few in each picture, so that the scene is whole.
-- What still warns of an enemy's attack always stays, and for the scene of another player nothing of your own fight goes.
local function makeRoom()
	local short = Painter.missed > missed
	missed = Painter.missed
	local scene, own = false, false
	for _, p in playing do
		if p.great then
			scene, own = true, own or p.mine
		end
	end
	for _ = 1, if short and scene then 3 else 0 do
		local worst, at = math.huge, 0
		for i, p in playing do
			if not p.great and not p.warned and (own or not p.mine) and weight(p) < worst then
				worst, at = weight(p), i
			end
		end
		if at > 0 then
			finish(playing[at])
			table.remove(playing, at)
		end
	end
end

local function step(dt: number, camera: CFrame)
	eye = camera
	for pass = 1, 2 do -- the scene comes first: it gets the free pieces
		for i = #playing, 1, -1 do
			local p = playing[i]
			if p and p.great == (pass == 1) and not show(p, dt, camera) then
				finish(p)
				local now = if playing[i] == p then i else table.find(playing, p)
				if now then
					table.remove(playing, now)
				end
			end
		end
	end
	makeRoom()
end

-- Ends everything at once, for leaving an area.
function Fx.clear()
	for _, p in playing do
		finish(p)
	end
	table.clear(playing)
end

function Fx.count(): number
	return #playing
end

function Fx.start()
	Sound, Screen, Stage = Try.load(Controllers, "Sound"), Try.load(Controllers, "Screen"), Try.load(Controllers, "Stage")
	load()
end

Painter.each(2, step)

return Fx
