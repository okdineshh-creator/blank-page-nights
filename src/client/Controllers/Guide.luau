--!strict
-- The gold line on the ground, from the player's feet to the next useful place, and the steps of the first run.
-- What each step says and which button it points at belongs to the screens: UI.guide(id) shows a step, UI.guide() ends it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Goals = require(Shared.Rules.Goals)
local Stations = require(Shared.Rules.Yard)
local Ways = require(Shared.Looks.Areas.Ways)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Actions = require(script.Parent.Actions)
local Painter = require(script.Parent.Painter)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

local C = Theme.Color
local HUB = Content.areas[1]
local STEPS = { "forge", "walk", "barrier", "cross", "wave", "dodge", "burst", "loot", "choice", "train", "mark", "done" }

local FLAME = Color3.fromHex("FFA61F") -- the arrows are deeper than the gold of the screens, because the paving is pale
local GAP = 3.6 -- studs between two arrows
local FLOW = 8 -- studs a second they run
local SEEN = 58 -- studs of the line that are drawn
local WIDE, SLIM = 3.6, 2.2 -- half the width of an arrow, at the player's feet and further on
local LIFT = 0.42 -- how far above the ground it lies: worn paving stones stand up to 0.2 out of the floor
local BACK = 0.73 -- how far its two ends lie behind the tip, for every stud of half its width
local CLOSE = 7 -- nearer than this the goal is reached
local FAR = 420 -- a goal further away is in another area
local NEWS = 25 -- seconds the line stays when it leads somewhere new
local STILL = 7 -- standing around this long brings it back

local Guide = {}
local UI: any, Library: any, Drops: any = nil, nil, nil
local me = Players.LocalPlayer
local layer: Painter.Layer
local strength = 0 -- 0 hidden, 1 fully there
local path: { Vector3 } = {} -- the corners of the way, the goal last
local atBarrier = false -- the goal is a barrier
local pathFrom, pathTo = Vector3.zero, Vector3.zero
local square: Ways.Map? = nil -- what stands in the way in the lobby
local goalPlace, showUntil = "", 0
local lastPlace, movedAt = Vector3.zero, 0
local step: string? = nil -- of the first run

-- ───────────────────────── where to go ─────────────────────────

local function feet(): (Vector3?, BasePart?)
	local character = me.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.CFrame.Position - Vector3.new(0, 2.9, 0), root
	end
	return nil, nil
end

local function apart(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- The forge, the seller, the skills, the rebirth spot: places in the lobby. The world marks them with parts in a
-- folder called Spots, or with a sign that opens something. They never move.
local signs: { [string]: Vector3 } = {}
local function note(thing: Instance)
	local at = thing.Parent
	if thing:IsA("StringValue") and thing.Name == "Ways" then
		square, pathTo = Ways.read(thing.Value), Vector3.zero
		return
	end
	local go = if thing:IsA("ProximityPrompt") then thing:GetAttribute("Go") else nil
	if type(go) == "string" and at and at:IsA("BasePart") then
		signs[go] = at.CFrame.Position
	elseif at and at.Name == "Spots" and thing:IsA("BasePart") and at.Parent and at.Parent.Name == HUB.id then
		signs[thing.Name] = signs[thing.Name] or thing.CFrame.Position
	end
end

local function wall(): Vector3
	return Vector3.new(HUB.origin.x + HUB.barrier.x, 0, HUB.origin.z + HUB.barrier.z + 9)
end

-- The place in the lobby that helps most: the goal, and for training the station itself, not the board beside the hill.
local function whereTo(view: any): string
	local training = if step == "mark" or view.goal.go == "train" then Stations.get(view, if view.training then view.training.target else Stations.best(view).id) else nil
	return if training then training.spot else view.goal.go
end

-- The stations stand on a hill, and beside its stairs there are walls. So first to the middle of the stairs, then up.
local function climb(at: Vector3, to: Vector3): Vector3
	local foot = signs.Grind
	if not foot or to.Y - at.Y < 2 then
		return to
	end
	local own, up = if at.Y < 3 then foot else nil, nil
	for i = 1, Stations.steps + 1 do
		local way = signs[string.format("Way%02d", i)]
		if way and math.abs(way.Y - at.Y) < 3 then
			own = way
		elseif way and math.abs(way.Y - to.Y) < 3 then
			up = way
		end
	end
	if not up then
		return to
	end
	local along = Vector3.new(up.X - foot.X, 0, up.Z - foot.Z).Unit
	local gap = Vector3.new(at.X - foot.X, 0, at.Z - foot.Z)
	return if own and (gap - along * gap:Dot(along)).Magnitude > 8 then own else up
end

-- Where the line leads right now. The second result: it belongs to a run and is always shown. The third: it ends at a barrier.
local function aim(at: Vector3, view: any): (Vector3?, boolean, boolean)
	local centre = Run.centre
	if Run.phase == "gate" and Goals.beastFirst(view) then
		return signs.forge, true, false
	elseif Run.phase == "gate" then
		-- too weak for what comes next: the line leads back to what makes the player stronger, where it can be reached on foot
		local home = if Run.gate and Run.gate.weak and Run.round and Run.area == HUB.id then signs[whereTo(view)] else nil
		return if home then climb(at, home) else Run.front(), true, home == nil
	elseif Run.phase == "fight" and centre then
		return if apart(at, centre) > Run.radius - 2 then centre else nil, true, false -- outside the circle: back into it
	elseif Run.phase == "hub" then
		local place = signs[whereTo(view)]
		return climb(at, place or wall()), false, place == nil
	end
	return nil, true, false
end

local function inSquare(at: Vector3): boolean
	return at.Z > HUB.origin.z + HUB.barrier.z and math.abs(at.X - HUB.origin.x) < FAR
end

-- The line to a goal. In the square it leads around the shops and walls, in a level through every gap up to the goal.
local function lead(at: Vector3, to: Vector3)
	if to == pathTo and apart(at, pathFrom) < 2.5 then
		return
	end
	pathFrom, pathTo = at, to
	if square and inSquare(at) and inSquare(to) then
		path = Ways.path(square, at, to)
		return
	end
	path = {}
	local from = at
	repeat
		from = if Run.area then Run.way(from, to) else to
		table.insert(path, from)
	until apart(from, to) < 1 or #path == 4
end

-- ───────────────────────── the line ─────────────────────────

-- How high the ground is at a place, for somebody who stands `from` high. Every floor lies at 0 and does not answer to a
-- ray. Bridges, steps, stages and the land do.
local sight = RaycastParams.new()
local function height(at: Vector3, from: number): number
	local hit = Workspace:Raycast(Vector3.new(at.X, from + 4.5, at.Z), Vector3.new(0, -4.5 - from, 0), sight)
	return if hit then hit.Position.Y else 0
end

local function ground(at: Vector3, from: number): Vector3
	return Vector3.new(at.X, height(at, from), at.Z)
end

-- Lays an arrow with its tip at `at` on the ground: as steep as the ground is under its tip and its two ends, and so high
-- that no step or stone under it looks through.
local function laid(at: Vector3, way: Vector3, wide: number): CFrame
	local right = Vector3.new(-way.Z, 0, way.X)
	local spots = { { 0, 0 }, { -wide, -wide * BACK }, { wide, -wide * BACK }, { -wide / 2, -wide * BACK / 2 }, { wide / 2, -wide * BACK / 2 } } -- to the right, ahead
	local high = {}
	for i, spot in spots do
		high[i] = height(at + right * spot[1] + way * spot[2], at.Y)
	end
	local up = math.clamp((high[1] - (high[2] + high[3]) / 2) / (wide * BACK), -1, 1)
	local over = math.clamp((high[3] - high[2]) / (2 * wide), -0.7, 0.7)
	local top = -math.huge
	for i, spot in spots do
		top = math.max(top, high[i] - spot[1] * over - spot[2] * up)
	end
	local ahead, across = (way + Vector3.new(0, up, 0)).Unit, (right + Vector3.new(0, over, 0)).Unit
	local normal = across:Cross(ahead).Unit
	return CFrame.fromMatrix(Vector3.new(at.X, top + LIFT, at.Z), ahead:Cross(normal), normal, -ahead)
end

-- One arrow: two gold strokes with a dark edge, so it reads on bright stone and on dark grass. It is never see-through:
-- see-through pieces that lie on each other get drawn in the wrong order. It comes and goes by growing and shrinking.
local function arrow(d: any, at: CFrame, wide: number, color: Color3, size: number)
	if size < 0.08 then
		return
	end
	wide *= size
	for side = -1, 1, 2 do
		local wing = at * CFrame.new(side * wide * 0.5, 0, wide * 0.36) * CFrame.Angles(0, math.rad(side * 54), 0)
		local long = wide * 1.24
		d:box(wing * CFrame.new(0, -0.05, 0), Vector3.new(0.98 * size, 0.06, long + 0.44 * size), C.ink, 1, "smooth")
		d:box(wing, Vector3.new(0.56 * size, 0.08, long), color, 1, "neon")
	end
end

-- Arrows that run toward the goal, around every corner of the path. They stand in the world, so walking does not drag them
-- along. Near the player they are wide, because from the usual camera the player's own back hides whatever lies straight ahead.
local function arrows(d: any, from: Vector3, now: number, alpha: number)
	local far, last = 0, from
	local ends: { number }, ways: { Vector3 } = {}, {} -- how long the way is up to each corner, and where it leads there
	for i, to in path do
		local leg = Vector3.new(to.X - last.X, 0, to.Z - last.Z)
		far += leg.Magnitude
		ends[i], ways[i] = far, if leg.Magnitude > 0.01 then leg.Unit else Vector3.zAxis
		last = to
	end
	local gap = if Painter.low then GAP * 1.6 else GAP
	local flow = now * FLOW % gap
	local corner = 1
	last = from
	for i = 0, math.floor(SEEN / gap) + 1 do
		local s = i * gap + (far - flow) % gap
		if s > math.min(far - 3, SEEN) then
			break
		end
		while s > ends[corner] do
			corner += 1
		end
		local way = ways[corner]
		last = ground(path[corner] - way * (ends[corner] - s), last.Y)
		local fade = alpha * math.clamp(s / 1.4, 0, 1) * math.clamp((SEEN - s) / 12, 0, 1) * math.clamp((far - 3 - s) / 3, 0, 1)
		local beat = 0.5 + 0.5 * math.cos((s - now * 16) * 0.32)
		local wide = SLIM + (WIDE - SLIM) * math.clamp(1 - s / 16, 0, 1)
		arrow(d, laid(last, way, wide), wide, FLAME:Lerp(C.goldPale, beat * 0.45), math.sqrt(fade) * (0.88 + 0.12 * beat))
	end
end

-- The goal itself: rings that open, and an arrow that hops above. Far away it is bigger, so it is still seen. Before a
-- barrier it hops close to the ground, because the sign with the power hangs there.
local function beacon(d: any, to: Vector3, from: Vector3, now: number, alpha: number)
	local at = ground(to, from.Y)
	for i = 0, 1 do
		local x = (now * 0.7 + i * 0.5) % 1
		d:ring(CFrame.new(at + Vector3.new(0, LIFT, 0)), 1.4 + x * 3.8, 0.4 * (1 - x) + 0.05, C.gold, alpha * (1 - x))
	end
	local size = math.clamp(apart(from, to) / 24, 1, 3.2)
	local hop = math.abs(math.sin(now * 3)) * 0.8 * size
	local tip = at + Vector3.new(0, (if atBarrier then 1.2 else 6 + 1.6 * size) + hop, 0)
	-- right beside the camera it would fill the screen, so there it shrinks away
	size *= math.clamp(((Workspace.CurrentCamera.CFrame.Position - tip).Magnitude - 10) / 8, 0, 1)
	if size > 0.05 then
		d:cone(CFrame.new(tip) * CFrame.Angles(math.pi, 0, 0), 0.9 * size, 1.8 * size, C.gold, alpha)
	end
end

-- ───────────────────────── the first run ─────────────────────────

local stepAt = 0
local did: { [string]: boolean } = {}
local waves, dodges = 0, 0

-- From the first beast until it has fought and trains, or until the player clearly knows the way without all this.
local function learned(view: any): boolean
	return view.cleared >= 3 or (view.cleared >= 1 and view.forges > 0 and view.goal.go ~= "train")
end

local function learning(): boolean
	local v = State.view
	return v ~= nil and v.settings.tutorial == "new" and not learned(v)
end

local function say(id: string?)
	if id ~= step then
		step, stepAt = id, os.clock()
		local tell: ((string?, any?) -> ())? = if UI then UI.guide else nil
		if tell then
			tell(id, if id then { count = table.find(STEPS, id), of = #STEPS } else nil)
		end
	end
end

local function finish()
	say(nil)
	Actions.setting("tutorial", "done")
end

local function ready(slot: string): boolean
	local cool = Run.cool[slot]
	return not cool or cool.ready <= os.clock()
end

-- True for the first `seconds` of a step that has already begun, false for one that has not.
local function fresh(id: string, seconds: number): boolean
	return step == id and os.clock() - stepAt < seconds
end

local function atWall(view: any): string?
	if Goals.beastFirst(view) then
		return "forge"
	elseif waves == 0 then
		return if Run.gate and Run.gate.open then "cross" else "barrier" -- it has burst: what waits behind it comes next
	elseif not did.loot and Drops and Drops.count() > 0 then
		did.loot = true
		return "loot"
	elseif fresh("loot", 5) then
		return "loot"
	end
	return if waves <= 3 and not (Run.gate and Run.gate.weak) then "choice" else nil
end

local function inFight(): string?
	if fresh("dodge", 5) and not did.dodge then
		return "dodge"
	elseif fresh("burst", 12) and not did.burst then
		return "burst"
	elseif waves >= 1 and not did.burst and ready("ultimate") then
		did.burst = step == "burst" -- shown long enough
		return "burst"
	end
	return if waves < 2 then "wave" else nil
end

local function atHome(view: any): string
	local go = view.goal.go
	if go == "forge" or go == "train" then
		did.train = go == "train"
		return go
	elseif did.train and view.yard.target ~= "" and view.yard.marks == 0 then -- the beast has just begun to train
		did.train = step ~= "mark" or fresh("mark", 25)
		return "mark"
	end
	return if view.waves > 0 then "done" else "walk"
end

-- Which step fits what is happening. nil = say nothing.
local function lesson(view: any): string?
	if view.opening then
		return nil -- the first fight has its own lessons, see Run.lesson
	elseif view.book == "" or view.clan == "" or (Library and Library.busy()) or (UI and UI.isOpen()) then
		return nil
	elseif Run.phase == "hub" then
		return atHome(view)
	elseif Run.phase == "gate" then
		return atWall(view)
	end
	return if Run.phase == "fight" then inFight() else nil
end

local asked = 0
local function teach()
	local view = State.view
	if view and view.book == "" then -- nothing done yet, or started over in Studio
		waves, dodges = 0, 0
		table.clear(did)
	elseif view and view.opening and Run.phase == "hub" and os.clock() > asked + 2 then
		asked = os.clock()
		Actions.opening()
	end
	if step == "done" then
		if os.clock() - stepAt > 3.5 then
			finish()
		end
	elseif view and learning() then
		say(lesson(view))
	elseif step and not (UI and UI.isOpen()) and not (Library and Library.busy()) then
		say("done") -- learned
	end
end

-- ───────────────────────── every frame ─────────────────────────

local function watch(at: Vector3, now: number)
	if apart(at, lastPlace) > 1.5 then
		lastPlace, movedAt = at, now
	end
	local view = State.view
	if view.goal.go ~= goalPlace then
		goalPlace, showUntil = view.goal.go, now + NEWS
	elseif now - movedAt > STILL then
		showUntil = math.max(showUntil, now + 4)
	end
end

local function frame(dt: number)
	local now = os.clock()
	local view = State.view
	local at, root = feet()
	local want = false
	if view and at and root and view.book ~= "" and view.clan ~= "" and view.settings.guide ~= "off" then
		watch(at, now)
		local to, always, barrier = aim(at, view)
		if to and apart(at, to) > CLOSE and apart(at, to) < FAR and not (Library and Library.busy()) then
			want = always or step ~= nil or now < showUntil
			if want then
				lead(at, to)
				atBarrier = barrier
			end
		end
	end
	strength = math.clamp(strength + (if want then dt else -dt) * 3, 0, 1)
	local goal = path[#path]
	if strength <= 0 or not goal or not at then
		layer:clear()
		return
	end
	layer:open()
	local d = layer:draw()
	if apart(at, goal) > 3 then
		arrows(d, at, now, strength)
	end
	beacon(d, goal, at, now, strength)
	layer:close()
end

-- The player does not want to be taught.
function Guide.skip()
	if step or learning() then
		finish()
	end
end

function Guide.start(ui: any, library: any)
	UI, Library, Drops = ui, library, Try.load(script.Parent, "Drops")
	layer = Painter.layer()
	sight.FilterType = Enum.RaycastFilterType.Include
	sight.RespectCanCollide = true
	local home = Workspace:WaitForChild("World")
	sight.FilterDescendantsInstances = { home, Workspace:FindFirstChildOfClass("Terrain") } :: { Instance }
	for _, thing in home:GetDescendants() do
		note(thing)
	end
	home.DescendantAdded:Connect(note)
	Actions.onSkip = Guide.skip
	Run.on("clear", function()
		waves += 1
	end)
	Run.on("warn", function()
		if step == "wave" and learning() and not State.view.opening and not did.dodge and dodges < 2 then
			dodges += 1
			say("dodge")
		end
	end)
	Run.on("cool", function(e: any)
		if e.slot == "dodge" then
			did.dodge = true
		elseif e.slot == "ultimate" and e.length - e.left < 1 and not State.view.opening then
			did.burst = true
		end
	end)
	Painter.each(5, frame)
	task.spawn(function()
		while true do
			teach()
			task.wait(0.25)
		end
	end)
end

return Guide
