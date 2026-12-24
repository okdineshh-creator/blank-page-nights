--!nocheck
-- A pretend player for tests. It only knows what a phone knows: it listens to the server's messages, walks its
-- character and sends the same requests. Two kinds: "hand" reacts after a quarter second, gets out of most
-- warnings and spends its ink; "auto" switches auto-farm on as soon as it can and mostly watches.
local Sim = require("../tools/lune/sim")

local Bot = {}
Bot.__index = Bot

local SPEED, REACT = 20, 0.25

-- options: kind = "hand" | "auto", dodge = share of warnings it gets out of, element, clan, seed
function Bot.new(sim, name, id, options)
	options = options or {}
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local self = setmetatable({
		sim = sim, name = name, id = id, kind = options.kind or "hand", dodges = options.dodge or 0.7,
		element = options.element or "fire", clan = options.clan or "lanternMoths", Content = Content,
		Shapes = sim:need("ReplicatedStorage/Shared/Rules/Shapes"), Net = sim:need("ReplicatedStorage/Shared/Net"),
		Economy = sim:need("ReplicatedStorage/Shared/Rules/Economy"), Config = sim:need("ReplicatedStorage/Shared/Config"),
		Rounds = sim:need("ReplicatedStorage/Shared/Rules/Rounds"), Combo = sim:need("ReplicatedStorage/Shared/Rules/Combo"),
		view = {}, foes = {}, warns = {}, run = nil, phase = "none", ready = {}, log = {}, times = {}, reveals = {}, toasts = {},
		goal = nil, nextThink = 0, dash = nil, down = false, falls = 0, rounds = {}, state = (options.seed or id) % 2147483646 + 1,
	}, Bot)
	table.insert(sim.taps, function(player, message, ...)
		if player == self.player then
			self:hear(message, ...)
		end
	end)
	self.player = sim:join(name, id)
	self:ask("Ready")
	return self
end

function Bot:random()
	self.state = self.state * 16807 % 2147483647
	return (self.state - 1) / 2147483646
end

function Bot:ask(name, ...)
	local folder = self.sim.game:GetService("ReplicatedStorage"):FindFirstChild(self.Net.Folder)
	Sim.signalOf(folder:FindFirstChild(name), "OnServerEvent"):Fire(self.player, ...)
end

function Bot:mark(name)
	if not self.times[name] then
		self.times[name] = self.sim.now / 60
	end
end

function Bot:clock()
	return self.sim.now + 1.8e9 -- the sim's server time
end

function Bot:hear(name, a, b)
	if name == "State" then
		for key, value in a do
			self.view[key] = Sim.copy(value)
		end
		for _, key in b or {} do
			self.view[key] = nil
		end
	elseif name == "Run" then
		for _, e in a do
			local fn = self["on_" .. e.name]
			if fn then
				fn(self, e.fields)
			end
		end
	elseif name == "Snap" then
		if self.run then
			for _, e in self.Net.unpack(a, self.run.x, self.run.z).list do
				local foe = self.foes[e.id]
				if foe then
					foe.x, foe.z = e.x, e.z
				end
			end
		end
	elseif name == "Reveal" then
		table.insert(self.reveals, a)
		for _, item in a.items do
			if item.kind == "beast" then
				self:mark("firstBeast")
			end
		end
	elseif name == "Toast" then
		table.insert(self.toasts, a)
	end
end

function Bot:on_enter(e)
	self.run = { area = e.area, x = e.x, z = e.z, radius = e.radius }
	self.foes, self.warns, self.phase = {}, {}, "rest"
	self:mark("enter " .. e.area)
end
function Bot:on_leave()
	self.run, self.foes, self.phase = nil, {}, "none"
end
function Bot:on_barrier(e)
	if e.hp > 0 then
		self.phase = "barrier"
		self.foes = { [e.id] = { x = e.x, z = e.z, wall = true } }
	end
end
function Bot:on_round(e)
	self.phase, self.foes, self.warns, self.round = "fight", {}, {}, e
	self.roundAt = self.sim.now
end
function Bot:on_spawn(e)
	for _, foe in e do
		self.foes[foe.id] = { x = foe.x, z = foe.z, kind = foe.kind }
	end
end
function Bot:on_die(e)
	self.foes[e.id] = nil
end
function Bot:on_warn(e)
	if self.kind == "hand" and self:random() < self.dodges then
		local attack = self.Content.attack[e.attack]
		table.insert(self.warns, {
			from = self.sim.now + REACT, attack = attack, body = 1.2,
			pieces = self.Shapes.pieces(attack, {
				x = e.x, z = e.z, face = e.face, tx = e.tx, tz = e.tz, hitAt = e.hitAt, spots = e.spots, arena = self.run.radius + 6,
			}),
		})
	end
end
function Bot:on_cool(e)
	self.ready[e.slot] = self.sim.now + e.left
end
function Bot:on_down()
	self.down = true
	self.falls += 1
end
function Bot:on_up()
	self.down = false
end
function Bot:on_clear(e)
	self.phase = "rest"
	self.warns = {}
	if self.roundAt and e.kind ~= "barrier" then
		table.insert(self.rounds, {
			area = self.run.area, number = e.number, kind = e.kind, seconds = self.sim.now - self.roundAt,
			ratio = (self.view.power or 1) / self.round.recommended, at = self.sim.now / 60,
		})
	end
	if e.kind == "mid" then
		self:mark("firstMid")
	end
end
function Bot:on_captain(e)
	self:mark("firstCaptain")
	self:mark("captain " .. e.boss)
end
function Bot:on_wild(e)
	self:mark("wild " .. e.beast)
end

-- Is this place touched by any warning between now and `ahead` seconds from now?
function Bot:danger(x, z, now)
	local worst = nil
	for _, w in self.warns do
		if self.sim.now >= w.from then
			for _, p in w.pieces do
				if p.till >= now - 0.05 and p.at < now + 1.6 then
					for i = 0, (if p.till > p.at then 6 else 0) do
						local at = p.at + (p.till - p.at) * i / 6
						if at >= now - 0.05 and self.Shapes.touches(p, at, x, z, w.body + 0.6) then
							worst = math.min(worst or math.huge, at)
						end
					end
				end
			end
		end
	end
	return worst
end

function Bot:where()
	local root = self.player.Character and self.player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil, 0, 0
	end
	return root, root.CFrame.Position.X, root.CFrame.Position.Z
end

local function near(x, z, tx, tz)
	return math.sqrt((x - tx) ^ 2 + (z - tz) ^ 2)
end

-- Where to stand: out of every warning, inside the circle, at casting distance.
function Bot:choose(x, z)
	local run, now = self.run, self:clock()
	if not run then
		return self.sim.game and 0 or 0, 20
	end
	local area = self.Content.area[run.area]
	if self.phase == "barrier" then
		return area.origin.x + (self.id % 5 - 2) * 4, area.origin.z + 45
	end
	local foe, far = nil, math.huge
	for _, f in self.foes do
		local d = near(x, z, f.x, f.z)
		if d < far then
			foe, far = f, d
		end
	end
	local due = self:danger(x, z, now)
	if due then
		local best, bestScore = nil, math.huge
		for ring = 1, 5 do
			for i = 1, 12 do
				local turn = i / 12 * 2 * math.pi
				local gx, gz = x + math.cos(turn) * ring * 5, z + math.sin(turn) * ring * 5
				if near(gx, gz, run.x, run.z) < run.radius - 2 and not self:danger(gx, gz, now) then
					local score = ring * 5 + (if foe then math.abs(near(gx, gz, foe.x, foe.z) - 24) * 0.2 else 0)
					if score < bestScore then
						best, bestScore = { gx, gz }, score
					end
				end
			end
		end
		if best then
			if bestScore / SPEED > due - now and (self.ready.dodge or 0) <= self.sim.now then
				self:ask("Dodge")
				self.ready.dodge = self.sim.now + 2
				self.dash = self.sim.now + 0.3
			end
			return best[1], best[2]
		end
	end
	if near(x, z, run.x, run.z) > run.radius - 4 then
		return run.x, run.z + run.radius * 0.5
	elseif foe and far < 13 then
		-- step back, but slide along the edge instead of leaving the circle
		local ax, az = x + (x - foe.x) / math.max(far, 1) * 8, z + (z - foe.z) / math.max(far, 1) * 8
		if near(ax, az, run.x, run.z) > run.radius - 4 then
			ax, az = run.x - (foe.x - run.x) * 0.5, run.z - (foe.z - run.z) * 0.5
		end
		return ax, az
	elseif foe and far > 32 then
		return foe.x, foe.z
	end
	return x, z
end

function Bot:walk(dt)
	local root, x, z = self:where()
	if not root or self.down then
		return
	end
	local tx, tz = self:choose(x, z)
	local far = near(x, z, tx, tz)
	if far > 0.3 then
		local pace = if self.dash and self.sim.now < self.dash then 45 else SPEED
		local go = math.min(far, pace * dt)
		local face = self.Shapes.faceTo(x, z, tx, tz)
		root.CFrame = self.sim.env.CFrame.new(x + (tx - x) / far * go, 3, z + (tz - z) / far * go) * self.sim.env.CFrame.Angles(0, math.rad(face), 0)
	end
end

function Bot:press()
	local now, view = self.sim.now, self.view
	if self.down or not (self.phase == "fight" or self.phase == "barrier") or not next(self.foes) then
		return
	end
	if now >= (self.nextBasic or 0) then
		self:ask("Cast", "basic")
		self.combo = self.Combo.step(self.combo or 0, now - (self.lastBasic or 0))
		self.lastBasic, self.nextBasic = now, now + self.Combo.wait(self.combo, view.boosts.speed) * 1.02
	end
	if self.phase == "barrier" and view.level < 3 then
		return
	end
	for _, slot in { "ultimate", "special", "skill2", "skill1" } do
		if now >= (self.ready[slot] or 0) + 0.35 and now >= (self.nextSkill or 0) then
			local usable = slot == "ultimate" or (slot == "special" and view.beast ~= "") or (view.level >= (self.Config.Skill[slot] or 999))
			local save = slot == "ultimate" and self.round and self.round.kind == "wave" and self.phase == "fight"
			if usable and not save then
				self:ask("Cast", slot)
				self.nextSkill = now + 0.5
				self.ready[slot] = now + 1
				return
			end
		end
	end
end

-- Spends ink, opens vessels, moves on. About what somebody does between fights.
function Bot:shop()
	local v = self.view
	if v.book == nil then
		return
	elseif v.book == "" then
		self:ask("ChooseElement", self.element)
		return
	elseif v.clan == "" then
		self:ask("ChooseClan", self.clan)
		return
	end
	if v.offline then
		self:ask("ClaimOffline")
	end
	if v.canRebirth then
		self:ask("Rebirth")
		self:mark("rebirth " .. v.rebirths + 1)
		self.ready = {}
		return
	end
	if v.torn >= self.Config.Vessel.pages and next(v.wild) then
		self:ask("OpenVessel")
	end
	if v.bookLevel < self.Config.Book.maxLevel and v.ink >= v.bookPrice and v.bookPrice <= v.rollPrice * 6 then
		self:ask("UpgradeBook")
	elseif v.ink >= v.rollPrice * 1.5 then
		self:ask("RollBook", 1)
	end
	local auto = (v.stats.captains or 0) >= 1
	if self.kind == "auto" and auto and not self.autoOn then
		self.autoOn = true
		self:ask("SetAuto", true)
	end
	if self.phase == "rest" or self.phase == "none" then
		-- go on when the next place is fair, or back when this one is too hard
		local best = self.Content.areas[1]
		for _, area in self.Content.openAreas do
			local before = self.Content.areas[area.order - 1]
			local save = before and v.areas[before.id]
			if (not before or (save and save.captain > 0)) and v.power >= area.base * 0.75 then
				best = area
			end
		end
		if not self.run or self.run.area ~= best.id then
			self:ask("EnterArea", best.id)
			self:mark("area" .. best.order)
		end
	end
end

function Bot:step(dt)
	self:walk(dt)
	if not (self.kind == "auto" and self.autoOn) then
		self:press()
	end
	if self.sim.now >= self.nextThink then
		self.nextThink = self.sim.now + 1
		self:shop()
	end
end

-- Plays for a while. every(bot) runs once a game minute.
function Bot.play(sim, bots, seconds, until_)
	local left = seconds
	while left > 0 do
		sim:run(0.05)
		left -= 0.05
		for _, bot in bots do
			if bot.player.Parent then
				bot:step(0.05)
			end
		end
		if until_ and until_() then
			break
		end
	end
end

return Bot
