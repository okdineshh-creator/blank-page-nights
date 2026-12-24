--!strict
-- The leaderboards that stand in the lobby: the best eight players on each board, who of them is here, and your own
-- place at the bottom. Boards for power, ink and waves cover everybody who plays; the one in the yard covers this server.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Theme = require(Shared.Theme)
local Fmt = require(Shared.Util.Fmt)
local State = require(script.Parent.State)

type Row = { rank: number, id: number, name: string, value: number }
type Line = { frame: Frame, gem: Frame, rank: TextLabel, face: ImageLabel, name: TextLabel, value: TextLabel }
type Board = { spot: string, kind: string, title: string, gui: SurfaceGui?, lines: { Line }, you: Line? }

local Signs = {}

local C, F = Theme.Color, Theme.Font
local WIDE, HIGH, LINE = 580, 470, 43 -- the drawing, in pixels. It is fitted to whatever size the board has
local ROWS = 8
local MEDAL = { C.gold, Color3.fromHex("C3C8D4"), Color3.fromHex("B0733F") } -- gold, silver, bronze
local boards: { Board } = {
	{ spot = "boardPower", kind = "power", title = "Strongest", lines = {} },
	{ spot = "boardInk", kind = "ink", title = "Richest", lines = {} },
	{ spot = "boardWaves", kind = "waves", title = "Most waves", lines = {} },
	{ spot = "boardTraining", kind = "training", title = "Top trainers here", lines = {} },
}
local me = Players.LocalPlayer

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

local function text(parent: Instance, font: Font, size: number, x: number, wide: number, side: Enum.TextXAlignment): TextLabel
	return make("TextLabel", parent, {
		Position = UDim2.new(0, x, 0, 0), Size = UDim2.new(0, wide, 1, 0), FontFace = font, TextSize = size, TextColor3 = C.textOnInk, TextXAlignment = side,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
	})
end

local function lineOf(parent: Instance, y: number): Line
	local frame: Frame = make("Frame", parent, { Position = UDim2.fromOffset(18, y), Size = UDim2.fromOffset(WIDE - 36, LINE - 5), BackgroundColor3 = C.night, Visible = false })
	make("UICorner", frame, { CornerRadius = UDim.new(0, 5) })
	local gem: Frame = make("Frame", frame, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 32, 0.5, 0), Size = UDim2.fromOffset(25, 25), Rotation = 45, BackgroundColor3 = C.gold })
	make("UICorner", gem, { CornerRadius = UDim.new(0, 3) })
	local face: ImageLabel = make("ImageLabel", frame, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 82, 0.5, 0), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = C.goldDeep, Image = "" })
	make("UICorner", face, { CornerRadius = UDim.new(0.5, 0) })
	return {
		frame = frame, gem = gem, rank = text(frame, F.label, 25, 0, 64, Enum.TextXAlignment.Center), face = face,
		name = text(frame, F.bodyBold, 25, 126, 260, Enum.TextXAlignment.Left), value = text(frame, F.label, 27, 390, 140, Enum.TextXAlignment.Right),
	}
end

local function build(board: Board, part: BasePart)
	local perStud = 50
	local gui: SurfaceGui = make("SurfaceGui", me:WaitForChild("PlayerGui"), {
		Name = board.spot, Adornee = part, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = perStud, LightInfluence = 0, MaxDistance = 170,
		ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local fit = math.min(part.Size.X * perStud / WIDE, part.Size.Y * perStud / HIGH)
	local plate: Frame = make("Frame", gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundColor3 = C.ink })
	make("UIScale", plate, { Scale = fit })
	make("UICorner", plate, { CornerRadius = UDim.new(0, 8) })
	make("UIStroke", plate, { Color = C.gold, Thickness = 3 })
	local title = text(plate, F.title, 50, 0, WIDE, Enum.TextXAlignment.Center)
	title.Size, title.Text, title.TextColor3 = UDim2.fromOffset(WIDE, 62), board.title, C.goldPale
	make("Frame", plate, { Position = UDim2.fromOffset(60, 62), Size = UDim2.fromOffset(WIDE - 120, 2), BackgroundColor3 = C.gold })
	for i = 1, ROWS do
		board.lines[i] = lineOf(plate, 72 + (i - 1) * LINE)
	end
	local you = lineOf(plate, 74 + ROWS * LINE)
	you.frame.BackgroundColor3 = C.gold
	for _, label in { you.rank, you.name, you.value } do
		label.TextColor3 = C.ink
	end
	board.gui, board.you = gui, you
end

-- 1st 2nd 3rd 4th ... 11th
local function place(n: number): string
	local last, two = n % 10, n % 100
	local tail = if two >= 11 and two <= 13 then "th" elseif last == 1 then "st" elseif last == 2 then "nd" elseif last == 3 then "rd" else "th"
	return n .. tail
end

local function write(line: Line, row: Row?, rank: string)
	line.frame.Visible = row ~= nil
	if not row then
		return
	end
	local medal = MEDAL[row.rank]
	line.gem.Visible = medal ~= nil and rank == tostring(row.rank)
	if medal then
		line.gem.BackgroundColor3 = medal
	end
	line.rank.Text, line.name.Text, line.value.Text = rank, row.name, Fmt.number(row.value)
	line.face.Image = `rbxthumb://type=AvatarHeadShot&id={row.id}&w=48&h=48`
end

-- What everybody here has trained since they came in.
local function trained(): { Row }
	local rows: { Row } = {}
	for _, player in Players:GetPlayers() do
		local value = player:GetAttribute("Trained")
		if type(value) == "number" and value > 0 then
			table.insert(rows, { rank = 0, id = player.UserId, name = player.DisplayName, value = value })
		end
	end
	table.sort(rows, function(a: Row, b: Row)
		return a.value > b.value
	end)
	for i, row in rows do
		row.rank = i
	end
	return rows
end

-- Your own place: in the list, or what the server says for places further down.
local function mine(board: Board, rows: { Row }): (Row?, string)
	for _, row in rows do
		if row.id == me.UserId then
			return row, place(row.rank)
		end
	end
	local own = State.boards.mine :: any
	local found = own and own[board.kind]
	if found and found.value > 0 then
		return { rank = 0, id = me.UserId, name = "You", value = found.value }, if found.rank then place(found.rank) else `{found.beyond}+`
	end
	return nil, ""
end

local function fill(board: Board)
	local rows: { Row } = if board.kind == "training" then trained() else State.boards[board.kind] or {}
	for i, line in board.lines do
		local row = rows[i]
		write(line, row, tostring(i))
		if row then
			local here = Players:GetPlayerByUserId(row.id) ~= nil
			line.rank.TextColor3 = if MEDAL[i] then C.ink else C.textQuiet
			line.name.TextColor3 = if row.id == me.UserId then C.gold elseif here then C.goldPale else C.textOnInk
		end
	end
	local row, rank = mine(board, rows)
	if board.you then
		write(board.you, row, rank)
		if row then
			board.you.name.Text = "You"
		end
	end
end

-- Boards may not have arrived on this phone yet, or be gone while the player is far away.
local function look()
	local world = Workspace:FindFirstChild("World")
	local hub = world and world:FindFirstChild(Content.areas[1].id)
	local spots = hub and hub:FindFirstChild("Spots")
	for _, board in boards do
		local part = spots and spots:FindFirstChild(board.spot)
		local gui = board.gui
		if part and part:IsA("BasePart") then
			if not gui then
				build(board, part)
				fill(board)
			elseif gui.Adornee ~= part then
				gui.Adornee = part
			end
			if board.kind == "training" then
				fill(board)
			end
		end
	end
end

function Signs.start()
	State.on("boards", function()
		for _, board in boards do
			if board.gui then
				fill(board)
			end
		end
	end)
	task.spawn(function()
		while true do
			look()
			task.wait(4)
		end
	end)
end

return Signs
