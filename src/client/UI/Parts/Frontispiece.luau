--!strict
-- The cover opens while the client gets its first saved view. Draw it with the same ink as the menu.
-- No assets to fetch, no invented progress number and no wait in the client startup path.
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)
local Fit = require(script.Parent.Fit)
local Make = require(script.Parent.Make)
local Plate = require(script.Parent.Plate)
local at, C = Fit.at, Theme.Color
local middle = Vector2.new(0.5, 0.5)
local center = Enum.TextXAlignment.Center
local Frontispiece = {}

local function stroke(parent: Instance, x: number, y: number, w: number, h: number, angle: number, ink: Color3): Frame
	return Make.box(parent, at(0, w, 0, h), at(0.5, x, 0.5, y), { AnchorPoint = middle, Rotation = angle, BackgroundColor3 = ink })
end

local function ease(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

function Frontispiece.show(): () -> ()
	local gui = Fit.layer("Frontispiece", Theme.Layer.loading, true)
	local back = Make.box(gui, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, Name = "Binding" })
	local ok, reduce = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	local calm = ok and reduce
	local scale = if Fit.kind == "phone" then 1 else 1.47
	local frame = Make.box(back, at(1, -48, 1, -32), at(0, 24, 0, 16))
	Make.stroke(frame, C.goldDeep, 1, 0.74)
	for _, side in { -1, 1 } do
		for _, vertical in { -1, 1 } do
			local x, y = (side + 1) / 2, (vertical + 1) / 2
			Plate.gem(frame, at(x, 0, y, 0), 12, C.gold)
			Plate.gem(frame, at(x, -side * 14, y, 0), 5, C.goldPale)
			Make.box(frame, at(0, 44, 0, 1), at(x, -side * 42, y, 0), { AnchorPoint = middle, BackgroundColor3 = C.gold })
		end
	end
	local medallion = Make.box(back, at(0, 460, 0, 268), at(0.5, 0, 0.5, -4), { AnchorPoint = middle, Name = "Bookplate" })
	Make.new("UIScale", medallion, { Scale = scale })
	local crest = Make.box(medallion, at(0, 148, 0, 130), at(0.5, 0, 0, 77), { AnchorPoint = middle, Name = "Crest" })
	local moon = stroke(crest, 0, -16, 84, 84, 0, C.gold)
	Make.round(moon)
	Make.round(stroke(crest, 9, -23, 77, 77, 0, C.ink))
	local stars = {}
	for i = 1, 17 do
		local x = (i * 71 % 329) - 164
		local y = (i * 37 % 85) - 57
		if math.abs(x) < 53 then
			continue
		end
		local star = Plate.gem(crest, at(0.5, x, 0.5, y), if i % 3 == 0 then 5 else 3, C.goldPale)
		table.insert(stars, star)
	end
	local leaves = {}
	for _, side in { -1, 1 } do
		for i = 1, 4 do
			local spoke = stroke(crest, side * (65 + i * 3), -34 + i * 13, if i == 3 then 28 else 13, 1, side * (i * 12 - 40), C.gold)
			spoke.BackgroundTransparency = 0.14 * i
		end
		for j = 1, 3 do
			local leaf =
				stroke(crest, 0, 30, 61 - j * 3, 36 - j * 2, 0, if j == 1 then C.goldDeep elseif j == 2 then C.gold else C.parchment)
			leaf.AnchorPoint = middle
			Make.stroke(leaf, C.ink, 1.5)
			if j == 3 then
				for k = 1, 3 do
					stroke(leaf, if k == 3 then -4 * side else 0, 6 * k - 12, if k == 3 then 24 else 32, 1, 0, C.goldDeep)
				end
			end
			table.insert(leaves, { leaf = leaf, side = side, index = j })
		end
	end
	stroke(crest, 0, 29, 4, 43, 0, C.ink)
	Plate.gem(crest, at(0.5, 0, 0.5, 52), 9, C.goldPale)
	local spark = Make.box(crest, at(0, 40, 0, 40), at(0.5, 4, 0.5, -18), { AnchorPoint = middle })
	stroke(spark, 0, 0, 2, 37, 0, C.goldPale)
	stroke(spark, 0, 0, 27, 2, 0, C.goldPale)
	Plate.gem(spark, at(0.5, 0, 0.5, 0), 15, C.goldPale)
	local title = Make.text(
		medallion,
		"title",
		53,
		"Blank Page Nights",
		C.parchment,
		{ Size = at(1, 0, 0, 64), Position = at(0, 0, 0, 142), TextXAlignment = center }
	)
	local rule = Plate.rule(medallion, at(0.5, 0, 0, 219), 290, C.gold, 0.85)
	rule.AnchorPoint = middle
	local line = Make.text(
		medallion,
		"label",
		16,
		"Opening your book",
		C.goldPale,
		{ Size = at(1, 0, 0, 26), Position = at(0, 0, 0, 231), TextXAlignment = center }
	)
	local elapsed, leaving, ready = 0, 0, false
	local render: RBXScriptConnection
	local skip: RBXScriptConnection
	local function close()
		if not gui.Parent then
			return
		end
		render:Disconnect()
		skip:Disconnect()
		gui:Destroy()
	end
	skip = Input.InputBegan:Connect(function()
		if ready then
			close()
		end
	end)
	local function draw(t: number)
		local open = if calm then 1 else ease(t / 0.65)
		for _, item in leaves do
			local angle = 73 * (1 - open) + (item.index * 5 + 1) * open
			local half = (61 - item.index * 3) * 0.5
			item.leaf.Rotation = -item.side * angle
			item.leaf.Position = at(0.5, item.side * half * math.cos(math.rad(angle)), 0.5, 38 - half * math.sin(math.rad(angle)))
		end
		title.TextTransparency = if calm then 0 else 1 - ease((t - 0.09) / 0.46)
		title.Position = at(0, 0, 0, 142 + 12 * (1 - open))
		rule.Size = at(0, math.max(2, 290 * open), 0, 1)
		if not calm then
			spark.Rotation = 90 * open + 7 * math.sin(t * 2)
			for i, star in stars do
				star.BackgroundTransparency = 0.39 + 0.33 * math.sin(t * 2.3 + i * 4)
			end
		end
	end
	draw(0)
	render = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if ready and (calm or elapsed >= 0.84) then
			leaving += dt
			if calm or leaving >= 0.26 then
				close()
				return
			end
			back.Position = UDim2.fromScale(0, -(leaving / 0.26) ^ 2)
		elseif elapsed > 6 then
			close()
			return
		end
		draw(elapsed)
	end)
	task.delay(7, close)
	return function()
		if gui.Parent then
			ready = true
			line.Text = "Forge a Beast"
		end
	end
end
return Frontispiece
