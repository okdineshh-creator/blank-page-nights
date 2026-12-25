--!nocheck
-- A pretend player for tests. It only knows what a phone knows: it listens to the server's messages, walks its
-- character and sends the same requests. Two kinds: "hand" reacts after a quarter second, gets out of most
-- warnings and spends its ink at home; "auto" switches auto-farm on as soon as it can and mostly watches.
-- Both fetch the loot between two rounds and take it to the forge.
local Looter = require("./looter")
local Sim = require("../tools/lune/sim")

local Bot = {}
Bot.__index = Bot

local SPEED, REACT = 20, 0.25
local FETCH = 14 -- seconds between two rounds it spends on picking up loot at the most
local STROLL, WATCH = 8, 4 -- seconds from the gate to the forge, and to look at what came out of it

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
		Path = sim:need("ReplicatedStorage/Shared/Rules/Path"), Farm = sim:need("ReplicatedStorage/Shared/Rules/Farm"),
		Skills = sim:need("ReplicatedStorage/Shared/Rules/Skills"), Levels = sim:need("ReplicatedStorage/Shared/Rules/Levels"),
		view = {}, foes = {}, warns = {}, run = nil, phase = "hub", ready = {}, log = {}, times = {}, reveals = {}, toasts = {},
		nextThink = 0, homeAt = 0, dash = nil, down = false, falls = 0, homes = 0, rounds = {}, state = (options.seed or id) % 2147483646 + 1,
		pieces = {}, forged = {},
	}, Bot)
	self.looter = Looter.new(sim, self.view)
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
			for _, e in self.Net.unpack(a, self.run.cx, self.run.cz).list do
				local foe = self.foes[e.id]
				if foe then
					foe.x, foe.z = e.x, e.z
				end
			end
		end
	elseif name == "Reveal" then
		self.nextThink = self.sim.now + WATCH
		table.insert(self.reveals, a)
		for _, item in a.items do
			if item.kind == "beast" then
				self:mark("firstBeast")
				if item.rank then
					self:mark("beast rank " .. item.rank)
					self.forged[item.rank] = (self.forged[item.rank] or 0) + 1
				end
			end
		end
	elseif name == "Toast" then
		table.insert(self.toasts, a)
	end
end

function Bot:on_enter(e)
	self.run = { area = e.area, level = e.level, x = e.x, z = e.z, cx = e.x, cz = e.z, radius = e.radius }
	self.foes, self.warns, self.phase, self.gate = {}, {}, "gate", nil
	self:mark("level" .. e.level)
end
function Bot:on_leave()
	self.run, self.foes, self.phase, self.gate, self.down = nil, {}, "hub", nil, false
	self.homeAt = self.sim.now
end
function Bot:on_over(e)
	self.over, self.pieces = e, {}
	self[if e.how == "fell" then "falls" else "homes"] += 1
end
function Bot:on_gate(e)
	if self.phase ~= "gate" or not self.gate then
		self.gateAt, self.goes = self.sim.now, false
	end
	self.phase, self.gate, self.foes = "gate", e, {}
end
function Bot:on_round(e)
	self.phase, self.foes, self.warns, self.round, self.gate = "fight", {}, {}, e, nil
	self.run.cx, self.run.cz = e.x, e.z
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
end
function Bot:on_clear(e)
	self.phase = "gate"
	self.warns = {}
	table.insert(self.rounds, {
		level = e.level, index = e.index, kind = e.kind, seconds = self.sim.now - self.roundAt, power = e.power,
		ratio = (self.view.power or 1) / self.round.recommended, at = self.sim.now / 60,
	})
	if e.kind == "mid" then
		self:mark("firstMid")
	end
end
function Bot:on_drop(e)
	for _, piece in e.list do
		self.pieces[piece.id] = piece
	end
end
function Bot:on_lootGone(e)
	for _, id in e.ids do
		self.pieces[id] = nil
	end
end
function Bot:on_take(e)
	self:on_lootGone(e)
	self.looter.pieces += #e.ids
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

-- The way there leads through the gaps between the circles.
function Bot:way(x, z, tx, tz)
	local o = self.Content.area[self.run.area].origin
	local nx, nz = self.Path.next(x - o.x, z - o.z, tx - o.x, tz - o.z, self.Content.area[self.run.area])
	return nx + o.x, nz + o.z
end

-- The nearest piece of loot that fits into the bag.
function Bot:piece(x, z)
	local best, far = nil, math.huge
	for _, piece in self.pieces do
		local d = near(x, z, piece.x, piece.z)
		if d < far and self.looter.Loot.fits(self.view.bag, self.view.bagRoom, piece.item) then
			best, far = piece, d
		end
	end
	return best
end

-- Time to bring the loot home: the bag is full.
function Bot:loaded()
	return self.looter.Loot.count(self.view.bag) >= self.view.bagRoom
end

-- Where to stand: out of every warning, inside the circle, at casting distance. Between rounds it walks on through the
-- barrier once it has decided to, see decide.
function Bot:choose(x, z)
	local run, now = self.run, self:clock()
	if not run then
		return if self.setsOut then 0 else x, if self.setsOut then 24 else z
	elseif self.phase == "gate" then
		local gate, piece = self.gate, self:piece(x, z)
		if gate and piece and self.sim.now < self.gateAt + FETCH then
			return self:way(x, z, piece.x, piece.z)
		elseif not gate or gate.shut or not (self.goes or (self.autoOn and not gate.stay)) then
			return x, z
		end
		local dx, dz = self.Shapes.dir(gate.face)
		local ahead = if gate.open then 12 else -8
		return self:way(x, z, gate.x + dx * ahead, gate.z + dz * ahead)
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
				if near(gx, gz, run.cx, run.cz) < run.radius - 2 and not self:danger(gx, gz, now) then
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
	if near(x, z, run.cx, run.cz) > run.radius - 4 then
		return self:way(x, z, run.cx, run.cz)
	elseif foe and far < 13 then
		-- step back, but slide along the edge instead of leaving the circle
		local ax, az = x + (x - foe.x) / math.max(far, 1) * 8, z + (z - foe.z) / math.max(far, 1) * 8
		if near(ax, az, run.cx, run.cz) > run.radius - 4 then
			ax, az = run.cx - (foe.x - run.cx) * 0.5, run.cz - (foe.z - run.cz) * 0.5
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
	if self.down or self.phase ~= "fight" or not next(self.foes) then
		return
	end
	if now >= (self.nextBasic or 0) then
		self:ask("Cast", "basic")
		self.combo = self.Combo.step(self.combo or 0, now - (self.lastBasic or 0))
		self.lastBasic, self.nextBasic = now, now + self.Combo.wait(self.combo, view.boosts.speed) * 1.02
	end
	for _, slot in { "ultimate", "special", "skill2", "skill1" } do
		if now >= (self.ready[slot] or 0) + 0.35 and now >= (self.nextSkill or 0) then
			local usable = slot == "ultimate" or (slot == "special" and view.beast ~= "") or (view.skills[slot] or 0) > 0
			local save = slot == "ultimate" and self.round and self.round.kind == "wave"
			if usable and not save then
				self:ask("Cast", slot)
				self.nextSkill = now + 0.5
				self.ready[slot] = now + 1
				return
			end
		end
	end
end

-- Between two rounds: first the loot, then on if the next one looks fair and there is room in the bag. Else home, to spend.
function Bot:decide()
	local gate, power = self.gate, self.view.power
	if not gate or self.goes or self.sim.now < self.gateAt + 2.5 then
		return
	end
	local _, x, z = self:where()
	if self:piece(x, z) and self.sim.now < self.gateAt + FETCH then
		return
	end
	local fair = power >= gate.recommended * (if gate.kind == "wave" then 0.75 else 0.95)
	local new = gate.level > self.view.cleared -- with a full bag it only turns back on a level it has beaten before
	if fair and not gate.shut and (new or not self:loaded()) then
		self.goes = true
	elseif self.run and self.sim.now > self.gateAt + 4 then
		self:ask("Leave")
	end
end

-- At home: takes the loot to the forge, spends ink on the cheapest useful thing, opens vessels, is reborn, and sets
-- out again. One thing a second.
function Bot:shop()
	local v = self.view
	if v.offline then
		self:ask("ClaimOffline")
	end
	if v.canRebirth then
		self:ask("Rebirth")
		self:mark("rebirth " .. v.rebirths + 1)
		self.ready = {}
		return true
	end
	if v.torn >= self.Config.Vessel.pages then
		self:ask("OpenVessel")
	end
	if next(v.loot) and self.sim.now < self.homeAt + STROLL then
		return true
	end
	local recipe, count, charm = self.looter:plan()
	if recipe then
		self:ask("Forge", recipe, count, charm or "none")
		return true
	end
	local skill, cost = nil, math.huge
	for _, slot in self.Skills.slots do
		local price = self.Skills.price(v, slot)
		if price < cost then
			skill, cost = slot, price
		end
	end
	local power = self.looter:power(math.min(v.ink, cost, v.bookPrice))
	if power then
		self:ask("Forge", power, 1, "none")
		return true
	end
	if v.ink >= cost and cost <= v.bookPrice then
		self:ask("Skill", skill)
		return true
	elseif v.ink >= v.bookPrice and v.bookPrice <= v.rollPrice * 6 then
		self:ask("UpgradeBook")
		return true
	elseif v.ink >= v.rollPrice * 1.5 then
		self:ask("RollBook", 1)
		return true
	end
	return false
end

function Bot:auto(on)
	if (self.autoOn or false) ~= on then
		self.autoOn = on
		self:ask("SetAuto", on)
	end
end

function Bot:think()
	local v = self.view
	if v.book == nil then
		return
	elseif v.book == "" then
		self:ask("ChooseElement", self.element)
	elseif v.clan == "" then
		self:ask("ChooseClan", self.clan)
	elseif self.phase == "hub" then
		self.setsOut = false
		if self:shop() then
			self:auto(false) -- else it would set out in the middle of it
		elseif self.sim.now > self.homeAt + 3 then
			self:auto(self.kind == "auto" and (v.stats.captains or 0) >= 1)
			if v.cleared == 0 then
				self.setsOut = true -- the first time on foot
			else
				self:ask("EnterLevel", self.Farm.level(v, v.power * 1.1, 1))
			end
		end
	elseif self.phase == "gate" and not self.autoOn then
		self:decide()
	end
end

function Bot:step(dt)
	self:walk(dt)
	if not (self.kind == "auto" and self.autoOn) then
		self:press()
	end
	if self.sim.now >= self.nextThink then
		self.nextThink = self.sim.now + 1
		self:think()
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
