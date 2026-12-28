--!strict
-- The three tall boards in the Hall of Names: highest power, most Robux donated, most time played. The best eight with face,
-- name, achievement and score, at the bottom your own place and when the next list comes, and a name on every plinth. The
-- server sends everything; this only draws it.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Theme = require(Shared.Theme)
local Titles = require(Shared.Rules.Titles)
local Turns = require(Shared.Rules.Turns)
local State = require(script.Parent.State)

type Row = { rank: number, id: number, name: string, value: number, feat: number }
type Line = { frame: Frame, rank: TextLabel, face: ImageLabel, name: TextLabel, feat: TextLabel, value: TextLabel }
type Board = { gui: SurfaceGui, lines: { Line }, you: Line }

local Leaders = {}

local C, F = Theme.Color, Theme.Font
local KINDS = { "power", "donated", "time" }
local ROWS, FIRST = 8, 3
local STUD = 40 -- pixels on one stud
Leaders.size = Vector2.new(608, 768) -- 15.2 x 19.2 studs
-- gold, silver, bronze: the bright colour and the ground of the row
local MEDAL = { { C.gold, Color3.fromHex("4A3614") }, { Color3.fromHex("C9D2E0"), Color3.fromHex("333A47") }, { Color3.fromHex("D08A54"), Color3.fromHex("40281A") } }
local QUIET = Color3.fromHex("8C8398")
local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local me = Players.LocalPlayer
local boards: { [string]: Board } = {}
local plates: { [string]: { gui: SurfaceGui, label: TextLabel } } = {}

local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local item: any = Instance.new(class :: any)
	if item:IsA("GuiObject") then
		item.BorderSizePixel = 0
		item.BackgroundTransparency = if props.BackgroundColor3 then 0 else 1
	end
	for name, value in props do
		item[name] = value
	end
	item.Parent = parent
	return item
end

-- Words as big as `size`, and smaller if they would not fit into the width or into that many lines.
local function text(parent: Instance, font: Font, size: number, x: number, y: number, wide: number, side: Enum.TextXAlignment, color: Color3, lines: number?): TextLabel
	local label: TextLabel = make("TextLabel", parent, {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(wide, size * 1.12 * (lines or 1)), FontFace = font, TextScaled = true, TextColor3 = color, TextXAlignment = side, Text = "",
	})
	make("UITextSizeConstraint", label, { MaxTextSize = size, MinTextSize = math.floor(size * 0.4) })
	return label
end

-- One row. The first three are twice as high as the others.
local function lineOf(parent: Instance, y: number, big: boolean, ground: Color3, bright: Color3): Line
	local wide, high = Leaders.size.X - 16, if big then 122 else 58
	local frame: Frame = make("Frame", parent, { Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(wide, high), BackgroundColor3 = ground })
	make("UICorner", frame, { CornerRadius = UDim.new(0, 8) })
	local size = if big then 100 else 46
	local left = if big then 72 else 62
	local plate: Frame = make("Frame", frame, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, left, 0.5, 0), Size = UDim2.fromOffset(size, size), BackgroundColor3 = C.ink })
	make("UICorner", plate, { CornerRadius = UDim.new(0, if big then 12 else 8) })
	make("UIStroke", plate, { Color = bright, Thickness = if big then 4 else 2 })
	local face: ImageLabel = make("ImageLabel", plate, { Size = UDim2.fromScale(1, 1), Image = "" })
	make("UICorner", face, { CornerRadius = UDim.new(0, if big then 12 else 8) })
	if big then
		make("UIStroke", frame, { Color = bright, Thickness = 2 })
		make("UIGradient", frame, { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("6E6878")) })
		return {
			frame = frame, face = face, rank = text(frame, F.title, 84, 4, 14, 64, CENTER, bright), name = text(frame, F.bodyBold, 50, 190, 4, wide - 200, LEFT, C.white),
			feat = text(frame, F.bodyBold, 25, 190, 58, 230, LEFT, C.textOnInk, 2), value = text(frame, F.label, 46, wide - 172, 62, 160, RIGHT, bright),
		}
	end
	return {
		frame = frame, face = face, rank = text(frame, F.label, 34, 4, 10, 54, CENTER, bright), name = text(frame, F.bodyBold, 30, 122, 1, 290, LEFT, C.textOnInk),
		feat = text(frame, F.body, 19, 122, 33, 290, LEFT, QUIET), value = text(frame, F.label, 32, wide - 172, 11, 160, RIGHT, C.goldPale),
	}
end

-- Draws an empty board into a frame of Leaders.size.
function Leaders.draw(parent: Instance): { lines: { Line }, you: Line }
	local lines: { Line } = {}
	for i = 1, ROWS do
		local medal = MEDAL[i]
		if medal then
			lines[i] = lineOf(parent, 8 + (i - 1) * 128, true, medal[2], medal[1])
		else
			lines[i] = lineOf(parent, 394 + (i - FIRST - 1) * 62, false, C.night, C.textQuiet)
		end
	end
	local you = lineOf(parent, 705, false, C.gold, C.ink)
	for _, label in { you.rank, you.name, you.feat, you.value } do
		label.TextColor3 = C.ink
	end
	return { lines = lines, you = you }
end

local function write(line: Line, kind: string, row: Row?, rank: string, big: boolean)
	line.rank.Text = rank
	line.frame.BackgroundTransparency = if row then 0 else 0.55
	if not row then
		line.name.Text, line.feat.Text, line.value.Text, line.face.Image = "Still free", "", "", ""
		line.name.TextTransparency = 0.6
		return
	end
	local title, deed = Titles.read(row.feat)
	line.name.Text, line.name.TextTransparency = row.name, 0
	line.feat.Text = if big then `{title}\n{deed}` else `{title}, {string.lower(string.sub(deed, 1, 1))}{string.sub(deed, 2)}`
	line.value.Text = Titles.score(kind, row.value)
	line.face.Image = `rbxthumb://type=AvatarHeadShot&id={row.id}&w=150&h=150`
end

-- 1st 2nd 3rd 4th ... 11th
local function place(n: number): string
	local last, two = n % 10, n % 100
	local tail = if two >= 11 and two <= 13 then "th" elseif last == 1 then "st" elseif last == 2 then "nd" elseif last == 3 then "rd" else "th"
	return n .. tail
end

-- rows = the board from the server, own = your own value and place, id = you
function Leaders.fill(board: { lines: { Line }, you: Line }, kind: string, rows: { Row }, own: any, id: number)
	local mine: Row? = nil
	for _, row in rows do
		if row.id == id then
			mine = row
		end
	end
	for i, line in board.lines do
		write(line, kind, rows[i], tostring(i), i <= FIRST)
	end
	local you = board.you
	you.name.Text, you.face.Image = "You", `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150`
	you.value.Text = Titles.score(kind, if mine then mine.value elseif own then own.value else 0)
	you.rank.Text = if mine then place(mine.rank) elseif own and own.rank then place(own.rank) elseif own and own.beyond >= 100 then `{own.beyond}+` else "–"
	you.feat.Text = Turns.words(Workspace:GetServerTimeNow())
end

local function board(kind: string, part: BasePart): Board
	local gui: SurfaceGui = make("SurfaceGui", me:WaitForChild("PlayerGui"), {
		Name = "Leaders " .. kind, Adornee = part, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = STUD, LightInfluence = 0,
		MaxDistance = 400, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local drawn = Leaders.draw(gui)
	return { gui = gui, lines = drawn.lines, you = drawn.you }
end

local function show(kind: string)
	local rows: { Row } = State.boards[kind] or {}
	local own = State.boards.mine and State.boards.mine[kind]
	if boards[kind] then
		Leaders.fill(boards[kind], kind, rows, own, me.UserId)
	end
	for i = 1, FIRST do
		local plate = plates[kind .. i]
		if plate then
			plate.label.Text = if rows[i] then rows[i].name else "Still free"
			plate.label.TextTransparency = if rows[i] then 0 else 0.5
		end
	end
end

local function plate(kind: string, i: number, part: BasePart)
	local gui: SurfaceGui = make("SurfaceGui", me:WaitForChild("PlayerGui"), {
		Name = `Plinth {kind} {i}`, Adornee = part, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = 0,
		MaxDistance = 90, ResetOnSpawn = false,
	})
	local label: TextLabel = make("TextLabel", gui, { Size = UDim2.fromScale(1, 1), FontFace = F.bodyBold, TextScaled = true, TextColor3 = MEDAL[i][1], Text = "" })
	make("UITextSizeConstraint", label, { MaxTextSize = 38, MinTextSize = 12 })
	plates[kind .. i] = { gui = gui, label = label }
end

-- The hall may not have arrived on this phone yet, or be gone while the player is far away.
local function look()
	local world = Workspace:FindFirstChild("World")
	local hub = world and world:FindFirstChild(Content.areas[1].id)
	local spots = hub and hub:FindFirstChild("Spots")
	if not spots then
		return
	end
	for _, kind in KINDS do
		local new = false
		local part = spots:FindFirstChild("board_" .. kind)
		if part and part:IsA("BasePart") then
			if not boards[kind] then
				boards[kind], new = board(kind, part), true
			end
			boards[kind].gui.Adornee = part
		end
		for i = 1, FIRST do
			local spot = spots:FindFirstChild(`plate_{kind}{i}`)
			if spot and spot:IsA("BasePart") then
				if not plates[kind .. i] then
					plate(kind, i, spot)
					new = true
				end
				plates[kind .. i].gui.Adornee = spot
			end
		end
		if new then
			show(kind)
		end
	end
end

function Leaders.start()
	State.on("boards", function()
		for _, kind in KINDS do
			show(kind)
		end
	end)
	task.spawn(function()
		local second = 0
		while true do
			if second % 4 == 0 then
				look()
			end
			for _, one in boards do
				one.you.feat.Text = Turns.words(Workspace:GetServerTimeNow())
			end
			second += 1
			task.wait(1)
		end
	end)
end

return Leaders
