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

export type Entry = { length: any, draw: any, cues: { any }?, hit: number?, scene: any?, move: any? }
type Cue = { at: number, kind: string, value: any }
type Playing = {
	id: string, entry: Entry, c: any, t: number, length: number, line: any?, -- line: for scenes with a clock of their own
	cues: { Cue }, nextCue: number, layer: Painter.Layer?, d: any, began: number, pieces: any?, broken: boolean, mine: boolean,
}

local MOST = { full = 46, low = 18 } -- effects at once

local Fx = {}
local entries: { [string]: Entry } = {}
local loaded = false
local playing: { Playing } = {}
local spare: { { layer: Painter.Layer, d: any } } = {}
local Sound: any, Screen: any = nil, nil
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
	for _, cue in entry.cues or {} do
		local at, kind, value = cue[1], cue[2], cue[3]
		if at == "hit" then
			table.insert(out, { at = c.hit, kind = kind, value = value })
		elseif at == "each" then
			local n, gap = beats(c)
			for i = 1, math.min(n, 16) do
				table.insert(out, { at = c.hit + (i - 1) * gap, kind = kind, value = value })
			end
		elseif type(at) == "number" then
			local when: number = at
			if line then -- the scene's own time, turned into seconds after the tap
				local own = line.entry.hit or 0
				when = if at < own then line.opening + line.late + (at - line.begin) / line.rate else line.hit + at - own
			end
			if when >= 0 or kind ~= "sound" then
				table.insert(out, { at = math.max(0, when), kind = kind, value = value })
			end
		end
	end
	table.sort(out, function(a: Cue, b: Cue)
		return a.at < b.at
	end)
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
function Fx.cue(cue: Cue, c: any)
	local kind, value = cue.kind, cue.value
	if kind == "sound" then
		if Sound then
			local place: Vector3 = if cue.at >= c.hit - 0.01 and c.hit > 0 then c.to else c.from.Position
			local basic = c.step ~= nil
			Sound.play(value, { at = place, step = if basic then c.step else nil, heavy = if basic then c.heavy else nil, volume = if c.mine or c.enemy then 1 else 0.45 })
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
	local line: any = if scene then scene elseif entry.hit and entry.scene then Kit.Cutscene.new(entry, c, false) else nil
	local long: any = entry.length
	local length: number = if line then line.length elseif type(long) == "function" then (long :: any)(c) else long
	if length <= 0 then
		length = c.hit + 0.5
	end
	local pieces: any = nil
	if c.enemy and c.attack.shape then
		pieces = Kit.Floor.pieces(c)
	end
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
		id = id, entry = entry, c = c, t = 0, length = length, line = line, cues = cuesOf(entry, c, line), nextCue = 1,
		layer = (paint :: any).layer, d = (paint :: any).d, began = os.clock(), pieces = pieces, broken = false, mine = c.mine == true or c.enemy == true,
	}
	table.insert(playing, one)
	return function()
		one.length, one.pieces = 0, nil
	end
end

local said: { [string]: boolean } = {}

local function step(dt: number, camera: CFrame)
	eye = camera
	for i = #playing, 1, -1 do
		local p = playing[i]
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
		local warned = false
		if p.pieces then
			warned = Kit.Floor.warn(d, os.clock() - p.began, p.pieces)
		end
		if t <= p.length and not p.broken then
			local own: number? = if p.line then Kit.Cutscene.clock(p.line, t) else t
			if own then
				local ok, why = pcall(p.entry.draw, d, own, p.c)
				if not ok then
					p.broken = true
					if not said[p.id] then
						said[p.id] = true
						warn(`[Blank Page Nights] effect {p.id}: {why}`)
					end
				end
			end
		end
		layer:close()
		if t > p.length and not warned then
			finish(p)
			table.remove(playing, i)
		end
	end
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
	Sound, Screen = Try.load(Controllers, "Sound"), Try.load(Controllers, "Screen")
	load()
end

Painter.each(2, step)

return Fx
