--!strict
-- Short messages under the top of the screen, and the two dark bands of a cutscene.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local EDGE = { good = C.gold, plain = C.oldPage, bad = C.textQuiet }
local STAY, MOST = 2.3, 3

local Toast = {}

local shown: { { text: string, tone: string?, box: Frame, gui: ScreenGui } } = {}
local waiting: { { text: string, tone: string? } } = {} -- they come after the cutscene
local bands: { Frame } = {}
local gui: ScreenGui? = nil

local function place()
	for i, t in shown do
		Motion.to(t.box, "quick", { Position = at(0.5, 0, 0, 84 + (#shown - i) * 40) })
	end
end
local function remove(entry: any)
	local i = table.find(shown, entry)
	if i then
		table.remove(shown, i)
		Motion.to(entry.box, "leave", { Position = entry.box.Position - at(0, 0, 0, 26) })
		Motion.to(entry.box:FindFirstChild("Pop") or Make.new("UIScale", entry.box, { Name = "Pop" }), "leave", { Scale = 0 }).Completed:Once(function()
			entry.box:Destroy()
		end)
		place()
	end
end

-- tone: good bad plain
function Toast.say(text: string, tone: string?)
	if #bands > 0 then
		table.insert(waiting, { text = text, tone = tone })
		return
	end
	-- the same words twice only beat once more
	for _, t in shown do
		if t.text == text and t.box.Parent then
			Motion.beat(t.box, 1.1)
			return
		end
	end
	if not gui or not gui.Parent then
		gui = Fit.layer("Toast", Theme.Layer.toast)
	end
	local edge = (EDGE :: any)[tone or "plain"] or C.oldPage
	local high = 32
	local box = Make.box(gui, at(0, 0, 0, high), at(0.5, 0, 0, 60), { AnchorPoint = Vector2.new(0.5, 0), AutomaticSize = Enum.AutomaticSize.X, Name = "Toast" })
	for i, paint in { edge, C.ink } do
		local h = px(high) - (i - 1) * 2 * px(1.8)
		local side = math.round(h / 1.4142)
		Make.smooth(Make.box(box, UDim2.new(1, 0, 0, h), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, BackgroundColor3 = paint, ZIndex = i }))
		for _, x in { 0, 1 } do
			Make.smooth(Make.box(box, UDim2.fromOffset(side, side), UDim2.fromScale(x, 0.5), { AnchorPoint = MIDDLE, Rotation = 45, BackgroundColor3 = paint, ZIndex = i }))
		end
	end
	local label = Make.word(box, "label", 19, text, if tone == "good" then C.goldPale else C.textOnInk, { Size = UDim2.fromScale(0, 1), ZIndex = 3 })
	Make.pad(label, 10, 0, 10, 0)
	local entry = { text = text, tone = tone, box = box, gui = gui :: ScreenGui }
	table.insert(shown, entry)
	Motion.pop(box, 0.5)
	place()
	Link.sound(if tone == "good" then "ui.good" elseif tone == "bad" then "ui.no" else "ui.note")
	if #shown > MOST then
		remove(shown[1])
	end
	task.delay(STAY + #text * 0.02, remove, entry)
end

-- a cutscene starts: whatever still stands there has not been read yet and comes back afterwards
local function hold()
	for _, t in shown do
		table.insert(waiting, { text = t.text, tone = t.tone })
		t.box:Destroy()
	end
	table.clear(shown)
end
local function release()
	local held = table.move(waiting, math.max(1, #waiting - MOST + 1), #waiting, 1, {})
	table.clear(waiting)
	for i, t in held do
		task.delay(0.3 * i, Toast.say, t.text, t.tone)
	end
end

function Toast.filming(): boolean
	return #bands > 0
end

-- the bands of a cutscene
function Toast.bars(on: boolean)
	if on then
		if bands[1] and bands[1].Parent then
			return
		end
		local layer = Fit.layer("Bands", Theme.Layer.cutscene - 1, true)
		for i, side in { 0, 1 } do
			local band = Make.box(layer, UDim2.fromScale(1, 0.12), UDim2.fromScale(0, side), { AnchorPoint = Vector2.new(0, 1 - side), BackgroundColor3 = C.ink, Name = "Band" })
			Make.box(band, UDim2.new(1, 0, 0, px(1.6)), UDim2.new(0, 0, 1 - side, px(if side == 0 then -7 else 5)), { BackgroundColor3 = C.gold })
			Motion.to(band, "big", { AnchorPoint = Vector2.new(0, side) })
			bands[i] = band
		end
		hold()
	else
		for i, band in bands do
			local layer = band.Parent
			Motion.to(band, "leave", { AnchorPoint = Vector2.new(0, 2 - i) }).Completed:Once(function()
				if layer then
					layer:Destroy()
				end
			end)
		end
		table.clear(bands)
		release()
	end
end

return Toast
