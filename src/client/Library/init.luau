--!strict
-- The Endless Library on this phone: plays the show for everything the altar and the vessel give.
--   Library.start()        once. Builds the set quietly in the background
--   Library.play(result)   for every Reveal. Results that arrive while one plays wait their turn
--   Library.busy()         true while the show has the screen, the camera and the buttons
--   Library.stop()         ends it at once and puts everything back
-- What was won is already saved on the server before any of this starts. If the show ever breaks, the player
-- gets the screen back and a plain message with the name.
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Sounds = require(Shared.Content.Sounds)
local Try = require(Shared.Util.Try)
local Card = require(script.Card)
local Devil = require(script.Devil)
local Overlay = require(script.Overlay)
local Pieces = require(script.Pieces)
local Ranks = require(script.Ranks)
local Show = require(script.Show)
local Stage = require(script.Stage)
local Wins = require(script.Wins)

export type Result = {
	source: string, -- forge vessel altar starter captain
	items: { Wins.Item }, -- a devil's grimoire comes right after the devil
	aspect: string?, before: number?, pity: number?,
	loot: { { id: string, n: number? } }?, -- what was forged, best first; for a beast the five sockets in their order
	lean: string?, -- the element the emblems lean to
	factor: number?, -- the forge factor the emblems give, 1 and up
	work: { id: number, most: number }?, -- a beast was forged: the player heats and strikes, and says how well it went (ForgeWork)
	luck: string?, -- none lucky ultra
	sure: string?, -- the rank that was promised
	first: boolean?, -- the first forge of this player: the long version plays
	again: { recipe: any, count: number, charm: string? }?, -- the same forge can be paid once more: a recipe or five emblems
	long: boolean?, -- only set by the samples in Studio
}

local STEP = "LibraryShow"
local PATIENCE = 20 -- seconds the finished card waits before it closes by itself
local CLOSE, OPEN = 0.26, 0.32 -- seconds the strokes of ink need to cover the screen and to leave it
local KEYS = {
	Enum.KeyCode.Space, Enum.KeyCode.E, Enum.KeyCode.Return, Enum.KeyCode.F, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonR2,
	Enum.KeyCode.X, Enum.KeyCode.Q, Enum.KeyCode.Backspace, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonB, Enum.KeyCode.R, Enum.KeyCode.ButtonY,
}
local LEAVE = { [Enum.KeyCode.X] = true, [Enum.KeyCode.Q] = true, [Enum.KeyCode.Backspace] = true, [Enum.KeyCode.ButtonX] = true, [Enum.KeyCode.ButtonB] = true }
local MORE = { [Enum.KeyCode.R] = true, [Enum.KeyCode.ButtonY] = true }

local Library = {}

local overlay: Overlay.Overlay? = nil
local stage: Stage.Stage? = nil
local queue: { Result } = {}
local running = false
local turn = 0 -- goes up whenever a show ends, so a stopped one never carries on
local undo: { () -> () } = {}
local held = false -- the show has the buttons, the camera and the light
local show: Show.Show? = nil
local info: Card.Info? = nil
local answer: string? = nil -- the button that was pressed: close again
local asked = 0 -- when another vessel was asked for
local more: { recipe: any, count: number, charm: string? }? = nil -- what "Forge another" pays for
local job: number? = nil -- the number of the forge that is being worked by hand, until the server knows how well it went
local veil = { alpha = 0, from = 0, to = 0, t = 0, time = 0 } -- the curtain of ink: 0 open, 1 closed
local slow = 0 -- seconds of bad frame rate in a row
local seen = false -- the long version has played on this visit

-- ───────────────────────── the rest of the game, if it is there ─────────────────────────
local function part(name: string): any
	local folder = script.Parent and script.Parent:FindFirstChild("Controllers")
	return Try.load(folder, name)
end
local function tell(module: any, name: string, ...: any)
	local fn = if module then module[name] else nil
	if type(fn) == "function" then
		local ok, why = pcall(fn, ...)
		if not ok then
			warn(`[Endless Library] {name}: {why}`)
		end
	end
end
local function screens(): any
	return Try.load(script.Parent, "UI")
end
local function view(): any
	local State = part("State")
	return (State and State.view) or {}
end
-- is a cutscene using the camera?
local function filming(): boolean
	local scene = part("Stage")
	if not scene or not scene.busy then
		return false
	end
	local ok, on = pcall(scene.busy)
	return ok and on == true
end
local function setting(name: string): string?
	local settings = view().settings
	return if settings then settings[name] else nil
end

local function isCalm(): boolean
	return setting("flashes") == "off" or GuiService.ReducedMotionEnabled
end
-- weak phones get fewer shelves and fewer effects
local function isLow(): boolean
	local effects = setting("effects")
	if effects == "light" then
		return true
	elseif effects == "full" then
		return false
	end
	local ok, level = pcall(function()
		return ((UserSettings() :: any):GetService("UserGameSettings").SavedQualityLevel :: EnumItem).Value
	end)
	return ok and level > 0 and level <= 3
end
-- touch keys pad
local function device(): string
	local Input = part("Input")
	return if Input then Input.device elseif UserInputService.TouchEnabled then "touch" else "keys"
end

-- ───────────────────────── holding the screen ─────────────────────────
local function press(name: string)
	local now = show
	if not now or answer then
		return
	end
	if name == "skip" then
		if now.phase ~= "card" then
			now:skip()
		end
	elseif now:done() then
		tell(part("Sound"), "play", "ui.tap")
		if name == "close" and now:next() then
			return
		end
		answer = name
		if name == "again" then
			asked = os.clock()
			if more then
				tell(part("Actions"), "ask", "Forge", more.recipe, more.count, more.charm or "none")
			else
				tell(part("Actions"), "openVessel")
			end
		end
	end
end
local function tap()
	if show then
		show:tap()
	end
end

local function key(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin and show then
		if LEAVE[input.KeyCode] then
			press(if show:done() then "close" else "skip")
		elseif MORE[input.KeyCode] then
			if info and info.again then
				press("again")
			end
		elseif show:done() then
			press("close")
		else
			show:tap()
		end
	end
	return Enum.ContextActionResult.Sink
end
local function still(): Enum.ContextActionResult
	return Enum.ContextActionResult.Sink
end

local function hold()
	held = true
	local UI = screens()
	tell(UI, "close")
	tell(UI, "hud", false)
	table.insert(undo, function()
		tell(UI, "hud", true)
	end)
	for _, kind in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.Health } do
		pcall(function()
			if StarterGui:GetCoreGuiEnabled(kind) then
				StarterGui:SetCoreGuiEnabled(kind, false)
				table.insert(undo, function()
					StarterGui:SetCoreGuiEnabled(kind, true)
				end)
			end
		end)
	end
	if GuiService.TouchControlsEnabled then
		GuiService.TouchControlsEnabled = false
		table.insert(undo, function()
			GuiService.TouchControlsEnabled = true
		end)
	end
	-- above Roblox's own controls, so the character stands still and no spell goes off
	local above = Enum.ContextActionPriority.High.Value + 100
	ContextActionService:BindActionAtPriority("LibraryKeys", key, false, above, table.unpack(KEYS :: { any }))
	local actions = ContextActionService :: any -- the checker does not know that PlayerActions may be bound too
	actions:BindActionAtPriority(
		"LibraryStill", still, false, above,
		Enum.PlayerActions.CharacterForward, Enum.PlayerActions.CharacterBackward, Enum.PlayerActions.CharacterLeft,
		Enum.PlayerActions.CharacterRight, Enum.PlayerActions.CharacterJump, Enum.KeyCode.Thumbstick1, Enum.KeyCode.Thumbstick2
	)
	table.insert(undo, function()
		ContextActionService:UnbindAction("LibraryKeys")
		ContextActionService:UnbindAction("LibraryStill")
	end)
end

local function release()
	for i = #undo, 1, -1 do
		local ok, why = pcall(undo[i])
		if not ok then
			warn(`[Endless Library] {why}`)
		end
	end
	undo = {}
end

-- gives everything back. Safe to call twice
local function leave()
	if stage then
		stage:close()
	end
	if held then
		held = false
		tell(part("Sound"), "music", nil)
		release()
		tell(part("World"), "refresh") -- the area may have changed meanwhile, and its light with it
	end
end

-- ───────────────────────── every frame ─────────────────────────
-- The devil's sounds came later than the others, in a file of their own. Until that file is uploaded they borrow an
-- older sound, at another pitch, and the fanfare only its last chord (third value: seconds to wait).
local BORROW: { [string]: { any } } = {
	["library.dark"] = { "library.hush", 0.7 }, ["library.out"] = { "library.stopper", 0.8 }, ["library.heart"] = { "library.land", 0.6 },
	["library.eyes"] = { "library.colour", 0.55 }, ["library.crush"] = { "library.snap", 0.7 }, ["library.tear"] = { "library.split", 0.7 },
	["library.grip"] = { "library.tug", 0.6 }, ["library.rip"] = { "library.crack", 0.6 }, ["library.leap"] = { "library.up", 0.7 },
	["library.slam"] = { "library.burst", 0.65 }, ["library.devil"] = { "library.mythic", 0.75, Devil.Chord }, ["library.drop"] = { "library.land", 0.8 },
	["library.chain"] = { "library.tug", 1.2 }, ["library.stamp"] = { "library.gate", 1.3 },
}
local there: { [string]: boolean } = {}
-- true if the file this sound is cut from can be played. In Studio a Sound with the file's name is enough
local function uploaded(name: string): boolean
	local entry = (Sounds.list :: any)[name]
	if not entry then
		return false
	end
	local file: string = entry.file
	if there[file] == nil then
		there[file] = (Sounds.files :: any)[file] ~= "" or SoundService:FindFirstChild(file, true) ~= nil or Workspace:FindFirstChild(file, true) ~= nil
	end
	return there[file]
end
local function cue(kind: string, a: any, b: any)
	if kind == "sound" then
		local other = BORROW[a]
		if not other or uploaded(a) then
			tell(part("Sound"), "play", a, { pitch = b or 1 })
		elseif other[3] and show and not show.skipped then
			local mine = show
			task.delay(other[3], function()
				if show == mine and not mine.skipped then
					tell(part("Sound"), "play", other[1], { pitch = other[2] })
				end
			end)
		else
			tell(part("Sound"), "play", other[1], { pitch = (b or 1) * other[2] })
		end
	elseif kind == "loop" then
		tell(part("Sound"), "play", a, { seconds = b })
	elseif kind == "quiet" then
		tell(part("Sound"), "stop", a)
	elseif kind == "worked" then
		-- the hammer has fallen for the last time. This only makes what came out stronger
		if job then
			tell(part("Actions"), "ask", "ForgeWork", job, a)
			job = nil
		end
	elseif kind == "music" then
		tell(part("Sound"), "music", a)
	elseif kind == "duck" then
		tell(part("Sound"), "duck", a)
	elseif kind == "split" and not isCalm() then
		tell(part("Screen"), "split", a)
	elseif kind == "shake" and a > 0.15 then
		tell(part("Screen"), "buzz", a) -- in the hand
	end
end

local function lightUp(pen: Overlay.Overlay, set: Stage.Stage)
	local flash = set.flash
	if flash and not set.calm then
		local x = (os.clock() - flash.at) / 0.32
		if x < 1 then
			pen:box(pen.w / 2, pen.h / 2, pen.w + 4, pen.h + 4, flash.color, flash.alpha * (1 - x) * (1 - x))
		end
	end
end

local function frame(dt: number)
	local pen, set = overlay, stage
	if not pen or not set then
		return
	end
	if veil.time > 0 then
		veil.t += dt
		local x = math.clamp(veil.t / veil.time, 0, 1)
		veil.alpha = veil.from + (veil.to - veil.from) * x
		if x >= 1 then
			veil.time = 0
		end
	end
	pen:curtain(if set.calm or veil.alpha >= 1 then veil.alpha else 0)
	pen:begin()
	local now, words = show, info
	if now and words and set.open then
		-- a long hitch must not swallow a whole beat of the show
		dt = math.min(dt, 0.1)
		now:update(dt)
		set:frame(now, dt)
		lightUp(pen, set)
		words.waiting = answer == "again"
		Card.draw(pen :: any, now, words)
		slow = if dt > 0.045 then slow + dt else math.max(0, slow - dt * 2)
		if slow > 1.5 and not set.canvas.low then
			set.canvas.low, set.draw.low = true, true -- fewer sparks and pages from here on
		end
	end
	if not set.calm and veil.alpha < 1 then
		Card.wipe(pen :: any, veil.alpha, veil.to < veil.from)
	end
	pen:finish()
end

local function trace(why: any): string
	return `{why}\n{debug.traceback()}`
end
local fail: (why: string) -> ()
local function step(dt: number)
	local ok, why = (xpcall :: any)(frame, trace, dt)
	if not ok then
		fail(tostring(why))
	end
end

-- draws the curtain. Returns false if the show was stopped meanwhile
local function curtain(to: number, time: number): boolean
	local mine = turn
	veil.from, veil.to, veil.t, veil.time = veil.alpha, to, 0, time
	while turn == mine and veil.time > 0 do
		task.wait()
	end
	return turn == mine
end

-- ───────────────────────── one result ─────────────────────────
local function perform(result: Result, set: Stage.Stage, pen: Overlay.Overlay)
	local win, gift, all = Wins.best(result.items)
	local own = view()
	local vessel = result.source == "vessel"
	-- the long version once: the very first vessel or forge, and the very first book
	local long = result.long
	if long == nil then
		local first = if vessel then (own.vessels or 1) <= 1 else result.source == "starter" or result.first == true
		long = first and not seen
		seen = seen or (first and result.source ~= "starter")
	end
	-- a beast is forged by hand: all of it the first time, in a few blows later, with a single one when the same forge is
	-- paid again or ten come out at once
	local work: any = nil
	if result.source == "forge" and win.kind ~= "book" then
		local mix = Try.load(Shared:FindFirstChild("Rules"), "Mix")
		work = {
			kind = if long then "long" elseif answer == "again" or all then "quick" else "usual",
			lean = result.lean, things = Wins.emblems(result.loot), factor = result.factor,
			most = if result.work then result.work.most else nil, share = if mix then mix.worked else nil,
		}
	end
	job = if work and result.work then result.work.id else nil
	local mine = turn
	show, answer = nil, nil -- the last winner leaves behind the curtain
	set:cast(win, gift)
	if turn ~= mine then
		return
	end
	set.calm = isCalm()
	set.shake = setting("shake") ~= "off"
	more = if result.source == "forge" and type(result.again) == "table" then result.again else nil
	local again = more ~= nil or vessel and (own.torn or 0) >= Config.Vessel.pages
	info = {
		-- how long until a certain beast. Nothing is shown for a counter that does not move, and a devil is never certain
		sure = if result.pity and result.before and result.pity ~= result.before
			then { before = result.before, after = result.pity, most = Config.Vessel.beastSure }
			else nil,
		again = again,
		device = device(),
		source = result.source,
		all = all,
		luck = result.luck,
		waiting = false,
	}
	veil.from, veil.to, veil.t, veil.time = 1, 0, 0, OPEN
	show = Show.new(set :: any, win, {
		bright = result.aspect ~= "burning", short = not long, calm = set.calm, aspect = pen.w / pen.h, all = all :: any, gift = gift,
		sure = if result.sure and win.letter then Ranks.find(Ranks.beast, result.sure) else nil, loot = Wins.loot(result.loot), luck = result.luck,
		work = work,
	})
	local ended = 0
	while true do
		local dt = task.wait()
		local now = show
		if turn ~= mine or not now then
			return
		end
		now.aspect = pen.w / pen.h
		if answer == "close" then
			break
		elseif answer == "again" then
			if #queue > 0 then
				break -- the next vessel is here
			elseif os.clock() - asked > 6 then
				answer = nil -- the server said no; its own message says why
				if info then
					info.again = false
				end
			end
		elseif now:done() then
			ended += dt
			if ended > PATIENCE then
				break
			end
		end
	end
end

local function finish()
	turn += 1
	RunService:UnbindFromRenderStep(STEP)
	show, info, answer = nil, nil, nil
	leave()
	if overlay then
		overlay:show(false)
	end
	running = false
end

-- Something broke: give everything back and at least say what was won.
function fail(why: string)
	warn("[Endless Library] the show stopped: " .. why)
	local lost = table.clone(queue)
	local now = show
	table.clear(queue)
	finish()
	local names = {}
	if now then
		table.insert(names, (now.win :: any).name)
	end
	for _, result in lost do
		for _, item in result.items do
			local ok, win = pcall(Wins.read, item)
			table.insert(names, if ok then win.name else item.id)
		end
	end
	if #names > 0 then
		tell(screens(), "toast", "You got " .. table.concat(names, ", "), "good")
	end
end

local function run()
	local pen, set = overlay :: Overlay.Overlay, stage :: Stage.Stage
	veil.alpha, veil.time, slow = 0, 0, 0
	set.calm = isCalm()
	pen:show(true)
	RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, step)
	hold()
	tell(part("Stage"), "release") -- the scene of an ultimate may still have the camera
	if not curtain(1, CLOSE) then
		return
	end
	local mine, since = turn, os.clock()
	while filming() and os.clock() - since < 1 do
		task.wait()
		if turn ~= mine then
			return
		end
	end
	-- usually built long ago; if not, hurry
	set.budget = 0.014
	set:prepare()
	if turn ~= mine then
		return
	end
	if isLow() then
		set.canvas.low, set.draw.low = true, true -- the setting may have changed since the set was built
	end
	pen:measure()
	set:begin()
	local opening = true
	while queue[1] do
		if not opening and not curtain(1, CLOSE) then
			return
		end
		opening = false
		perform(table.remove(queue, 1) :: Result, set, pen)
		if turn ~= mine then
			return
		end
	end
	if curtain(1, CLOSE) then
		show, info = nil, nil
		leave()
		if curtain(0, OPEN) then
			finish()
			if queue[1] then
				Library.play(nil) -- something came in while the curtain opened
			end
		end
	end
end

-- ───────────────────────── for the rest of the game ─────────────────────────
function Library.busy(): boolean
	return running
end

function Library.play(result: any?)
	if type(result) == "table" and type(result.items) == "table" and #result.items > 0 then
		table.insert(queue, result)
	end
	Library.start()
	if not running and queue[1] then
		running = true
		task.spawn(function()
			local ok, why = (xpcall :: any)(run, trace)
			if not ok then
				fail(tostring(why))
			end
		end)
	end
end

function Library.stop()
	table.clear(queue)
	if running then
		finish()
	end
end

-- K plays a sample, J the long version that a player sees once
local function studioKeys()
	UserInputService.InputBegan:Connect(function(input: InputObject, typing: boolean)
		local long = input.KeyCode == Enum.KeyCode.J
		if not typing and not running and (long or input.KeyCode == Enum.KeyCode.K) then
			Library.play(require(script.Samples).next(long))
		end
	end)
	print("[Endless Library] Only in Studio: K plays a sample summon, a different one every time. J plays the long first one.")
end

function Library.start()
	if stage then
		return
	end
	if RunService:IsStudio() then
		studioKeys()
	end
	local pen = Overlay.new(Players.LocalPlayer:WaitForChild("PlayerGui"))
	pen.onTap = tap
	pen.onPress = press
	overlay = pen
	local interface = script.Parent and script.Parent:FindFirstChild("UI")
	local icons = Try.load(interface and interface:FindFirstChild("Parts"), "Icon")
	Pieces.signs = if icons and icons.marks then icons.marks else Pieces.signs
	local low = isLow()
	local set = Stage.new(low, if low then 1 elseif device() == "touch" then 2 else 3)
	set.onCue = cue
	stage = set
	-- the settings arrive a moment after the player; build once they are here, a little every frame
	task.spawn(function()
		local waited = 0
		while not view().settings and waited < 8 and not running do
			waited += task.wait(0.2)
		end
		if isLow() and not set.low then
			set.low, set.detail, set.canvas.low, set.draw.low = true, 1, true, true
		end
		local ok, why = pcall(set.prepare, set)
		if not ok then
			warn("[Endless Library] the set could not be built: " .. tostring(why))
		end
	end)
end

return Library
