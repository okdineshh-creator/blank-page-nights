--!strict
-- What you hear besides the magic itself: the music and life of each place, footsteps, the pages of the book, and the
-- voices of knights, bosses and beasts. Common/Feel starts it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Cutscene = require(Shared.Kit.Cutscene)
local Controllers = script.Parent.Parent.Parent:WaitForChild("Controllers")
local Pose = require(Controllers.Pose)
local Run = require(Controllers.RunView)
local Sound = require(Controllers.Sound)

local HUB = "city"
local GROUND = { chimewick = "stone", paperwood = "leaf", kilnDeep = "stone", saltstair = "wood", kiteReach = "grass", mirrorwinter = "snow" } :: { [string]: string }
local REST = 2.4 -- seconds after a wave before the music calms down. The next wave usually comes first
local CALL = { 24, 50 } -- seconds between two calls of your beast while nobody fights

local Heard = {}
local me = Players.LocalPlayer
local Fx: any = nil

local function later(seconds: number, name: string, options: any)
	task.delay(seconds, function()
		Sound.play(name, options)
	end)
end

-- ───────────────────────── music ─────────────────────────

local function mood(name: string)
	Sound.music(Run.area or HUB, name)
end

local WIN = { wave = "win.wave", mid = "win.boss", captain = "win.captain", wild = "win.beast" } :: { [string]: string }

local function onRound(e: any)
	mood(if e.kind == "wave" then "fight" else "boss")
end

local function onClear(e: any)
	if WIN[e.kind] then
		later(0.35, WIN[e.kind], nil)
	end
	task.delay(if e.kind == "wave" then REST else 0.4, function()
		if Run.phase ~= "fight" then
			mood("calm")
		end
	end)
end

-- ───────────────────────── voices ─────────────────────────

local silentTill: { [string]: number } = {}

-- An enemy says something. chance: how often it does so at all. gap: seconds before anybody says the same again.
local function say(foe: any, word: string, chance: number, gap: number, volume: number)
	local now = os.clock()
	if now < (silentTill[word] or 0) or math.random() > chance then
		return
	end
	silentTill[word] = now + gap
	Sound.play(`{foe.content}.{word}`, {
		volume = volume,
		at = function(): Vector3
			return foe.pos + Vector3.new(0, if foe.boss then 8 else 4, 0)
		end,
	})
end

local function onWarn(e: any)
	local foe = e.foe
	if not foe then
		return
	elseif foe.kind == "knight" then
		say(foe, "shout", 0.4, 1.1, 0.8)
	else
		say(foe, if foe.kind == "boss" then "voice" else "cry", 0.3, 6, 0.7)
	end
end

local function onHit(e: any)
	local foe = e.foe
	if foe and foe.kind == "knight" then
		say(foe, "hurt", 0.3, 0.35, 0.7)
	elseif foe and e.stagger then
		say(foe, if foe.kind == "boss" then "voice" else "cry", 1, 2, 0.9)
	end
end

local function onDie(e: any)
	local foe = e.foe
	if foe then
		local beast = foe.kind == "beast"
		Sound.play(foe.content .. (if beast then ".cry" else ".end"), { at = foe.pos + Vector3.new(0, 4, 0), pitch = if beast then 0.8 else 1, volume = if foe.boss then 1 else 0.8 })
	end
end

-- A wave shouts together. Bosses and wild beasts speak when the dust of their landing is still in the air.
local function onSpawn(list: any)
	local first = list[1]
	if #list > 2 and first.kind == "knight" then
		later(0.25, "foe.rally", { at = Vector3.new(first.x, 4, first.z) })
	end
	for _, one in list do
		if one.kind ~= "knight" then
			local at = Vector3.new(one.x, 8, one.z)
			Sound.duck(2.4)
			later(1.15, one.content .. (if one.kind == "beast" then ".roar" else ".voice"), { at = at })
		end
	end
end

local function onPhase(e: any)
	local foe = e.foe
	if foe then
		task.delay(Config.Fight.roar - 1.1, function()
			if Run.enemies[foe.id] == foe then
				Sound.duck(1.4)
				Sound.play(foe.content .. (if foe.kind == "beast" then ".roar" else ".voice"), { at = foe.pos + Vector3.new(0, 8, 0), pitch = 0.9 })
			end
		end)
	end
end

-- ───────────────────────── book and beast ─────────────────────────

-- Some effect files let their beast call by themselves.
local function calls(id: string): boolean
	local entry = Fx.entry(id)
	for _, cue in if entry then entry.cues or {} else {} do
		if cue[2] == "sound" and (string.find(cue[3], "%.roar$") or string.find(cue[3], "%.cry$")) then
			return true
		end
	end
	return false
end

local function onCast(e: any)
	local caster = Players:GetPlayerByUserId(e.by)
	if not caster then
		return
	end
	local source = e.source or "book"
	if source == "book" then
		if caster == me then
			Sound.play("book.flip", { at = Pose.from(me, "book").Position, volume = 0.8 })
		end
		return
	end
	local who, what = string.match(e.attack, "^(%w+)%.(%w+)")
	if not who or calls(e.attack) then
		return
	end
	local function at(): Vector3
		return Pose.from(caster, source).Position
	end
	if what == "ultimate" then
		later(if caster == me then Cutscene.Opening else 0, who .. ".roar", { at = at })
	elseif what == "special" then
		Sound.play(who .. ".cry", { at = at, volume = 0.9 })
	end
end

-- Your heart, when there is little health left.
local function heart()
	while true do
		task.wait(0.95)
		local health = Run.me
		if Run.area and health.hp > 0 and health.hp < health.max * 0.28 then
			Sound.play("me.heart")
		end
	end
end

local function wander()
	while true do
		task.wait(math.random(CALL[1], CALL[2]))
		local beast = Pose.info(me).beast
		if beast and Run.phase ~= "fight" and Run.phase ~= "down" then
			Sound.play(beast .. ".cry", {
				volume = 0.4,
				at = function(): Vector3
					return Pose.from(me, "beast").Position
				end,
			})
		end
	end
end

-- ───────────────────────── footsteps ─────────────────────────

-- Our own steps take the place of the ones Roblox gives every character.
function Heard.step(at: Vector3)
	if Sound.play("step." .. (GROUND[Run.area or HUB] or "stone"), { at = at }) then
		local character = me.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local usual = root and root:FindFirstChild("Running")
		if usual and usual:IsA("Sound") then
			usual.Volume = 0
		end
	end
end

function Heard.start(fx: any)
	Fx = fx
	Run.on("enter", function()
		mood("calm")
		Sound.play("book.open")
		Sound.play("place.enter")
	end)
	Run.on("leave", function()
		mood("calm")
		Sound.play("book.close")
	end)
	Run.on("round", onRound)
	Run.on("clear", onClear)
	Run.on("down", function()
		mood("calm")
	end)
	Run.on("warn", onWarn)
	Run.on("hit", onHit)
	Run.on("die", onDie)
	Run.on("spawn", onSpawn)
	Run.on("phase", onPhase)
	Run.on("cast", onCast)
	mood("calm")
	task.spawn(wander)
	task.spawn(heart)
end

return Heard
