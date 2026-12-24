--!strict
-- The gold line on the ground, from the player's feet to the next useful place, and the steps of the first run.
-- What each step says and which button it points at belongs to the screens: UI.guide(id) shows a step, UI.guide() ends it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Goals = require(Shared.Rules.Goals)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Actions = require(script.Parent.Actions)
local Painter = require(script.Parent.Painter)
local Run = require(script.Parent.RunView)
local State = require(script.Parent.State)

local C = Theme.Color
local HUB = Content.areas[1]
local STEPS = { "walk", "barrier", "wave", "dodge", "burst", "loot", "choice", "forgeHome", "forge", "train", "mark", "done" }

local GAP = 3.6 -- studs between two arrows
local FLOW = 8 -- studs a second they run
local SEEN = 58 -- studs of the line that are drawn
local WIDE, SLIM = 3.6, 2.2 -- half the width of an arrow, at the player's feet and further on
local CLOSE = 7 -- nearer than this the goal is reached
local FAR = 420 -- a goal further away is in another area
local NEWS = 25 -- seconds the line stays when it leads somewhere new
local STILL = 7 -- standing around this long brings it back

local Guide = {}
local UI: any, Library: any, Drops: any = nil, nil, nil
local me = Players.LocalPlayer
local layer: Painter.Layer
local strength = 0 -- 0 hidden, 1 fully there
local target: Vector3? = nil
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

-- Where the line leads right now. The second result: it belongs to a run and is always shown.
local function aim(at: Vector3, view: any): (Vector3?, boolean)
	local centre = Run.centre
	if Run.phase == "gate" then
		return Run.front(), true
	elseif Run.phase == "fight" and centre then
		return if apart(at, centre) > Run.radius - 2 then centre else nil, true -- outside the circle: back into it
	elseif Run.phase == "hub" then
		local go = if step == "mark" and view.training then string.format("Train%02d", view.training.place) else view.goal.go
		return signs[go] or wall(), false
	end
	return nil, true
end

-- ───────────────────────── the line ─────────────────────────

-- Every floor lies at height 0. Only bridges, steps and stages answer to a ray.
local sight = RaycastParams.new()
local function ground(at: Vector3, from: number): Vector3
	local hit = Workspace:Raycast(Vector3.new(at.X, from + 4.5, at.Z), Vector3.new(0, -4.5 - from, 0), sight)
	return Vector3.new(at.X, if hit then hit.Position.Y else 0, at.Z)
end

-- One arrow: two gold strokes with a dark edge, so it reads on bright stone and on dark grass.
local function arrow(d: any, at: CFrame, wide: number, color: Color3, alpha: number)
	for side = -1, 1, 2 do
		local wing = at * CFrame.new(side * wide * 0.5, 0, wide * 0.36) * CFrame.Angles(0, math.rad(side * 54), 0)
		local long = wide * 1.24
		d:box(wing * CFrame.new(0, -0.05, 0), Vector3.new(0.62, 0.06, long + 0.3), C.ink, alpha * 0.6, "smooth")
		d:box(wing, Vector3.new(0.32, 0.07, long), color, alpha, "neon")
	end
end

-- Arrows that run toward the goal. They stand in the world, so walking does not drag them along. Near the player
-- they are wide, because from the usual camera the player's own back hides whatever lies straight ahead.
local function arrows(d: any, from: Vector3, to: Vector3, now: number, alpha: number)
	local far = apart(from, to)
	local way = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Unit
	local gap = if Painter.low then GAP * 1.6 else GAP
	local flow = now * FLOW % gap
	local last = from
	for i = 0, math.floor(SEEN / gap) + 1 do
		local s = i * gap + (far - flow) % gap
		if s > math.min(far - 3, SEEN) then
			break
		end
		local at = ground(from + way * s, last.Y)
		local step = math.max(apart(at, last), 0.1)
		local along = Vector3.new(way.X * step, math.clamp(at.Y - last.Y, -step, step), way.Z * step).Unit
		last = at
		local fade = alpha * math.clamp(s / 1.4, 0, 1) * math.clamp((SEEN - s) / 12, 0, 1) * math.clamp((far - 3 - s) / 3, 0, 1)
		local beat = 0.5 + 0.5 * math.cos((s - now * 16) * 0.32)
		local spot = at + Vector3.new(0, 0.24, 0)
		arrow(d, CFrame.lookAt(spot, spot + along), SLIM + (WIDE - SLIM) * math.clamp(1 - s / 16, 0, 1), C.gold:Lerp(C.goldPale, beat * 0.7), fade * (0.8 + 0.2 * beat))
	end
end

-- The goal itself: rings that open, and an arrow that hops above. Far away it is bigger, so it is still seen.
local function beacon(d: any, to: Vector3, from: Vector3, now: number, alpha: number)
	local at = ground(to, from.Y)
	for i = 0, 1 do
		local x = (now * 0.7 + i * 0.5) % 1
		d:ring(CFrame.new(at + Vector3.new(0, 0.2, 0)), 1.4 + x * 3.8, 0.4 * (1 - x) + 0.05, C.gold, alpha * (1 - x))
	end
	local size = math.clamp(apart(from, to) / 24, 1, 3.2)
	local hop = math.abs(math.sin(now * 3)) * 0.8 * size
	d:cone(CFrame.new(at + Vector3.new(0, 6 + 1.6 * size + hop, 0)) * CFrame.Angles(math.pi, 0, 0), 0.9 * size, 1.8 * size, C.gold, alpha)
end

-- ───────────────────────── the first run ─────────────────────────

local stepAt = 0
local did: { [string]: boolean } = {}
local waves, dodges = 0, 0

-- From the first step until the first beast is forged and trains, or until the player clearly knows the way without it.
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
	if waves == 0 then
		return "barrier"
	elseif not did.loot and Drops and Drops.count() > 0 then
		did.loot = true
		return "loot"
	elseif fresh("loot", 5) then
		return "loot"
	elseif Goals.firstBeast(view) then
		return "forgeHome"
	end
	return if waves <= 3 then "choice" else nil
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
	return if view.forges > 0 then "done" else "walk"
end

-- Which step fits what is happening. nil = say nothing.
local function lesson(view: any): string?
	if view.book == "" or view.clan == "" or (Library and Library.busy()) or (UI and UI.isOpen()) then
		return nil
	elseif Run.phase == "hub" then
		return atHome(view)
	elseif Run.phase == "gate" then
		return atWall(view)
	end
	return if Run.phase == "fight" then inFight() else nil
end

local function teach()
	local view = State.view
	if view and view.book == "" then -- nothing done yet, or started over in Studio
		waves, dodges = 0, 0
		table.clear(did)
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
		local to, always = aim(at, view)
		if to and apart(at, to) > CLOSE and apart(at, to) < FAR and not (Library and Library.busy()) then
			want = always or step ~= nil or now < showUntil
			if want then
				target = if Run.area then Run.way(at, to) else to
			end
		end
	end
	strength = math.clamp(strength + (if want then dt else -dt) * 3, 0, 1)
	local goal = target
	if strength <= 0 or not goal or not at then
		layer:clear()
		return
	end
	layer:open()
	local d = layer:draw()
	if apart(at, goal) > 3 then
		arrows(d, at, goal, now, strength)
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
	sight.FilterDescendantsInstances = { home }
	for _, thing in home:GetDescendants() do
		note(thing)
	end
	home.DescendantAdded:Connect(note)
	Actions.onSkip = Guide.skip
	Run.on("clear", function()
		waves += 1
	end)
	Run.on("warn", function()
		if step == "wave" and learning() and not did.dodge and dodges < 2 then
			dodges += 1
			say("dodge")
		end
	end)
	Run.on("cool", function(e: any)
		if e.slot == "dodge" then
			did.dodge = true
		elseif e.slot == "ultimate" and e.length - e.left < 1 then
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
