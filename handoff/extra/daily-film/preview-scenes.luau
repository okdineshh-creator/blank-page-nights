-- ───────────── the 28 nights ─────────────
local function press(stage, name)
	for _, b in stage.player:FindFirstChild("PlayerGui"):GetDescendants() do
		if b.Name == name and b:IsA("TextButton") then
			stage.tap(b)
			return
		end
	end
	error("no button " .. name)
end
-- n = gifts taken, days = since the last one, look = what is worn, more(stage) = what is pressed then
local function sky(n, days, look, more, settle)
	return { play = function(stage)
		stage.State.play("mid")
		local today = 1.8e9 // 86400
		stage.State.set({ daily = { n = n, last = today - days, look = look or "" }, company = {} })
		stage.UI.start()
		stage.run(3.4)
		if days == 0 then
			press(stage, "Daily")
			stage.run(0.6)
		end
		if more then
			more(stage)
		end
		return { settle = settle or 1, world = { element = "sound", colour = 0.8 } }
	end }
end
Scenes.nights = sky(2, 1)
Scenes.nightsDone = sky(3, 0)
Scenes.nightsLook = sky(6, 1)
Scenes.nightsWorn = sky(7, 0, "pages", function(stage)
	press(stage, "Week1")
	stage.run(0.5)
end)
Scenes.nightsAhead = sky(9, 1, "pages", function(stage)
	press(stage, "Week4")
	stage.run(0.5)
end)
Scenes.nightsLast = sky(27, 1, "stars")
Scenes.nightsTake = sky(2, 1, "", function(stage)
	press(stage, "Gold")
	stage.State.set({ daily = { n = 3, last = 1.8e9 // 86400, look = "" }, ink = stage.State.view.ink + 5130 })
	stage.run(0.35)
end, 0.05)

