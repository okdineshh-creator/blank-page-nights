-- goes at the end of tools/ui/scenes.luau, before 'return Scenes'
-- the seventh night: the sky opens by itself, the star is taken and its look appears on the player
Scenes.filmNight = { play = function(stage)
	stage.State.play("mid")
	stage.State.set({ daily = { n = 6, last = 1.8e9 // 86400 - 1, look = "" }, company = {} })
	stage.UI.start()
	stage.run(1.9)
	stage.later(3.1, function()
		press(stage, "Gold")
	end)
	stage.later(3.25, function()
		stage.State.set({ daily = { n = 7, last = 1.8e9 // 86400, look = "pages" }, ink = stage.State.view.ink + 406000 })
	end)
	return { film = 6.6, world = { element = "sound", colour = 0.8 } }
end }

-- friends come into the same server one after the other
Scenes.filmFriends = { play = function(stage)
	stage.State.play("mid")
	stage.State.set({ daily = { n = 7, last = 1.8e9 // 86400, look = "pages" }, company = {} })
	stage.UI.start()
	stage.run(1.9)
	stage.later(0.3, function()
		stage.State.set({ company = { 156 } })
	end)
	stage.later(1.9, function()
		stage.State.set({ company = { 156, 261 } })
	end)
	return { film = 3.7, world = { element = "sound", colour = 0.8 } }
end }

local function company(ids)
	return { play = function(stage)
		stage.State.play("mid")
		stage.State.set({ daily = { n = 7, last = 1.8e9 // 86400, look = "pages" }, company = ids })
		stage.UI.start()
		stage.run(2.4)
		return { settle = 1, world = { element = "sound", colour = 0.8, backdrop = `out/town/0138.jpg` } }
	end }
end
Scenes.companyOne = company({ 156 })
Scenes.companyThree = company({ 156, 261, 300 })
Scenes.companyTwo = company({ 156, 261 })

