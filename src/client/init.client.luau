--!strict
-- Starts everything on this player's side. A missing or broken part never stops the others.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Now and then Roblox starts scripts a moment before everything has arrived, and one missing module would leave the player
-- without a game. Its own loading picture still covers the screen until then, so this wait costs nobody anything.
local from = os.clock()
while not game:IsLoaded() and os.clock() - from < 10 do
	task.wait()
end

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Try = require(Shared.Util.Try)

local uiRoot = script:FindFirstChild("UI")
local cover = Try.load(if uiRoot then uiRoot:FindFirstChild("Parts") else nil, "Frontispiece")
local finishCover: (() -> ())? = nil
if cover then
	local ok, finish = pcall(cover.show)
	if ok then finishCover = finish else warn("[Blank Page Nights] Cover failed", finish) end
end

local Controllers = script:WaitForChild("Controllers")
local Camera = require(Controllers.Camera)
local Guide = require(Controllers.Guide)
local Input = require(Controllers.Input)
local Plain = require(Controllers.Plain)
local Pose = require(Controllers.Pose)
local RunView = require(Controllers.RunView)
local State = require(Controllers.State)

local function start(part: any, name: string)
	if part and type(part.start) == "function" then
		task.spawn(function()
			local ok, why = pcall(part.start)
			if not ok then
				warn(`[Blank Page Nights] {name} did not start: {why}`)
			end
		end)
	end
end

local UI: any = Try.load(script, "UI")
local Library: any = Try.load(script, "Library")
local Fx: any = Try.load(script, "Fx")
local effects = script:FindFirstChild("Fx")
local Common = if effects then effects:FindFirstChild("Common") else nil

Pose.start()
RunView.start()
Input.start()
Camera.start()
for _, name in { "Rigs", "Robes", "Marks", "Stage", "Screen", "Sound", "World", "Gate", "Drops", "Yard", "Signs", "Leaders", "Chapters", "Vip", "Stay", "Tester", "Halos" } do
	start(Try.load(Controllers, name), name)
end
start(Fx, "Fx")
if Fx then
	start(Try.load(Common, "Feel"), "Feel")
end
start(Library, "Library")
if UI then
	start(UI, "UI")
else
	Plain.start(RunView, Input)
end

Guide.start(UI, Library)

-- Calls part.name(...) if there is one. Returns false if not.
local function ask(part: any, name: string, ...: any): boolean
	local fn = if part then part[name] else nil
	if type(fn) ~= "function" then
		return false
	end
	fn(...)
	return true
end

local folder = ReplicatedStorage:WaitForChild(Net.Folder);
(folder:WaitForChild("Reveal") :: RemoteEvent).OnClientEvent:Connect(function(result)
	if not ask(Library, "play", result) and not ask(UI, "reveal", result) then
		Plain.reveal(result)
	end
end);
(folder:WaitForChild("Toast") :: RemoteEvent).OnClientEvent:Connect(function(text, tone)
	if not ask(UI, "toast", text, tone) then
		Plain.toast(text)
	end
end)

if finishCover then
	local finish: () -> () = finishCover
	State.ready(function() finish() end)
end
State.start() -- last, so everybody hears the first view
