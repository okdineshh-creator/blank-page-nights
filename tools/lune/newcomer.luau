--!nocheck
-- The hands of a new player for tools/lune/loop (play=first). What is done and in which order comes from tests/first, so film
-- and test cannot drift apart. This adds what a film needs: short pauses, marks where a finger touches, blows at the right
-- moment, the big spell when the guide asks for it, and the first wave after the first barrier.
-- o: sim, me, client (controllers), Sim, open and machine (to load the test), shot() = one picture's time goes by, dt,
--    left() = seconds of the film to come, button(name), spot(at, seconds) = a pale mark on the screen,
--    go() = from now on the pretend player of tests/bot plays
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local CFrame, Vector2, Vector3 = roblox.CFrame, roblox.Vector2, roblox.Vector3

local PACE = 18 -- studs a second
local PAUSES = `local READ, TAP, PACE, STEP = 1.7, 0.55, {PACE}, 1 / 24`
local OFF = { 0, 0.1, 0.02 } -- how late each blow lands, in seconds: Perfect, Great, Perfect
local LOOK = 3.6 -- seconds the new beast is looked at
local BIG = { opening = 6.5, wave = 5 } -- the big spell, in seconds after a fight has begun

return function(o)
	local sim, Run, Sim = o.sim, o.client("RunView"), o.Sim
	local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
	local Library, Forge = sim:need(CLIENT .. "Library"), sim:need(CLIENT .. "Library/Forge")
	local Actions, State = o.client("Actions"), o.client("State")

	local function touch(item, seconds)
		Sim.place(o.me.PlayerGui)
		o.spot(item.AbsolutePosition + item.AbsoluteSize / 2, seconds)
	end

	-- the blows and the chains: a ring closes, and the finger comes down when it meets the other one
	local update, waits = Forge.update, 0
	function Forge.update(self)
		local w = self.work
		local x = Forge.ring(self)
		if x and (x - 1) * w.kind.pace >= OFF[(#w.struck % #OFF) + 1] then
			o.spot(Vector2.new(640, 400), 0.25)
			Forge.tap(self)
		elseif self.phase == "press" and not Forge.still(self) and w.press.wait then
			waits += 1
			if waits % 14 == 0 and #w.press.snap < 2 then
				o.spot(Vector2.new(560 + 160 * #w.press.snap, 380), 0.25)
				Forge.tap(self)
			end
		end
		return update(self)
	end

	-- the big spell, and the button below the new beast
	local fightAt, big, seen = math.huge, false, nil
	Run.on("round", function()
		fightAt, big = sim.now, false
	end)
	local function shot()
		if Run.phase == "fight" and not big and sim.now > fightAt + (if State.view.opening then BIG.opening else BIG.wave) and next(Run.enemies) then
			big = true
			Actions.cast("ultimate")
		end
		if Library.busy() then
			local close = o.button("close")
			seen = if close then seen or sim.now else nil
			if seen and sim.now > seen + LOOK then
				seen = nil
				touch(close, 0.3)
				Sim.signalOf(close, "Activated"):Fire()
			end
		end
		o.shot()
	end

	-- The test plays: whatever time it lets pass goes by here in small steps, until the film is long enough.
	local owed, over = 0, {}
	local watched = setmetatable({}, { __index = function(_, key)
		local value = sim[key]
		return if type(value) == "function" then function(_, ...)
			return value(sim, ...)
		end else value
	end })
	function watched:run(seconds)
		owed += seconds
		while owed > o.dt / 2 do
			owed -= o.dt
			shot()
			if o.left() <= 0 then
				error(over)
			end
		end
	end
	function watched:join()
		return o.me
	end
	local fingers = setmetatable({ signalOf = function(item, event)
		local signal = Sim.signalOf(item, event)
		return { Fire = function(_, ...)
			if item.Name == "Tap" then -- the blows have their own hand
				return
			elseif event ~= "InputEnded" then
				touch(item, if event == "InputBegan" then 1.4 else 0.3)
			end
			signal:Fire(...)
		end }
	end }, { __index = Sim })
	local harness = { server = function()
		return watched
	end, client = function()
		return o.client
	end, checks = function()
		return function(what, ok, more)
			if not ok then
				print(`problem: {what} ({more})`)
			end
		end, function() end
	end }

	return function()
		local text, found = string.gsub(fs.readFile("tests/first.luau"), "local READ, TAP, PACE, STEP = [^\n]+", PAUSES)
		assert(found == 1, "tests/first.luau changed, update tools/lune/newcomer.luau")
		local mine = { ["./harness"] = harness, ["../tools/lune/sim"] = fingers }
		local ok, why = pcall(o.open, text, "first", setmetatable(mine, { __index = o.machine }))
		assert(ok or why == over, why)
		-- the first barrier is broken: into the ring. Once the first wave has fallen, somebody else plays on to the end
		local won = false
		Run.on("clear", function()
			won = true
		end)
		while o.left() > 0 do
			if won and Run.phase == "gate" then
				won = false
				o.go()
			end
			local root = o.me.Character and o.me.Character:FindFirstChild("HumanoidRootPart")
			if root and Run.phase == "fight" and Run.centre then
				local here = root.CFrame.Position
				local way = Vector3.new(Run.centre.X - here.X, 0, Run.centre.Z + 7 - here.Z)
				if way.Magnitude > 1 then
					local to = here + way.Unit * math.min(way.Magnitude, PACE * o.dt)
					root.CFrame = CFrame.lookAt(to, to + way.Unit)
				end
			end
			-- after the first run pages open by themselves, for example the first daily gift: look at it, take it, go on
			if sim.now > (o.closed or 0) + 3 and Run.phase == "hub" then
				o.closed = sim.now
				for _, name in { "Take it", "Close", "close" } do
					local b = o.button(name)
					if b then
						Sim.signalOf(b, "Activated"):Fire()
						break
					end
				end
			end
			shot()
		end
	end
end
