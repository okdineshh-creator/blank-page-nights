--!strict
-- Big signs over every place you can walk up to, seen from far away: the shops and the forge in the town, and over every
-- station of Power Level Grinding how much faster power grows there and what it costs. A sign belongs to a walk-up prompt and
-- reads its attribute Go. Those of the town step aside when you stand there, because then the prompt speaks. In a run there
-- are none.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Posts = require(Parts.Posts)

local C, E = Theme.Color, Content.element
local at, px = Fit.at, Fit.px
local MIDDLE, CENTER = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center

-- what a sign says, by the Go of its prompt. A place that is not here has no sign
local SIGNS: { [string]: { word: string, icon: string, color: Color3 } } = {
	forge = { word = "Forge", icon = "forge", color = C.gold }, sell = { word = "Sell", icon = "sell", color = E.earth.main },
	enhance = { word = "Enhance", icon = "up", color = E.water.main }, power = { word = "Skills", icon = "luck", color = E.storm.main },
	altar = { word = "Grimoires", icon = "book", color = E.fire.main }, library = { word = "Knights", icon = "allies", color = E.glass.main },
	skills = { word = "Spells", icon = "star", color = E.frost.main }, rebirth = { word = "Rebirth", icon = "rebirth", color = E.sound.main },
	boards = { word = "Leaders", icon = "crown", color = C.goldPale }, bag = { word = "Your chest", icon = "chest", color = E.paper.main },
	train = { word = "Grind", icon = "train", color = E.earth.light }, grind = { word = "Grind", icon = "train", color = E.earth.light },
	square = { word = "Town", icon = "leave", color = C.parchment },
}
local WIDE, HIGH = 230, 124 -- the room one sign has, in units
local FAR, NEAR_STATIONS = 260, 130 -- studs a place and a station are seen from
local INSIDE = 36 -- this close to a station you stand on the hill, not in the town any more
local FULL = 34 -- a station's number is this many studs away when it has its full size
local STEP = 8 -- the next row of stations is less than this much higher
local UP = 16 -- studs over the prompt, above the boards of the stalls. The attribute SignUp on the prompt can say another height
local OVER = { on = 8, free = 12, bought = 15 } -- a station's sign hangs over its target: studs from the prompt towards it, and up
local LOW = 5 -- the camera looks down on the player, so from below a station's sign comes down as far as this to stay on the screen
local PACE = 0.2 -- seconds between two looks around

-- keep = the buttons on the screen that no sign of the town may lie behind. The Hud puts its own in
local Places = { signs = SIGNS, keep = {} :: { GuiObject } }

-- ───────────── what a sign looks like ─────────────
local LETTERS, STONE = 30, 46 -- a name, and the stone above it with the icon
local function blade(word: string): number
	return #word * LETTERS * 0.44 + 26
end

-- a place of the town: its icon on a stone, its name on a blade. quiet = the icon alone
function Places.town(parent: Instance, word: string, icon: string, color: Color3, quiet: boolean?): Frame
	local box = Make.box(parent, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = word })
	if not quiet then
		Plate.blade(box, blade(word), 40, at(0.5, 0, 1, -34), color)
		local name = Make.text(box, "title", LETTERS, word, C.white, { Size = at(1, 0, 0, LETTERS), Position = at(0, 0, 1, -34 - LETTERS / 2 - 1), TextXAlignment = CENTER, ZIndex = 4 })
		Make.outline(name, C.ink, 2)
		Plate.gem(box, at(0.5, 0, 1, -8), 9, color)
	end
	local sign = Page.sign(box, icon, STONE, color, at(0.5, -STONE / 2, 0, 14))
	sign.ZIndex = 3
	return box
end
-- how large it is from so many studs away
function Places.size(far: number): number
	return math.clamp(40 / far, 0.5, 1)
end
function Places.near(far: number): number -- the same for a station
	return math.clamp(FULL / far, 0.36, 1)
end
function Places.letters(row: Posts.Row): number
	return if row.kind == "premium" then 74 elseif row.price then 64 else 58
end

-- Signs never lie on top of each other or behind a button. The nearest one of the town has its name, one that would cover it
-- keeps only its icon, and one without room even for that is not drawn. The number of a station is there or it is not.
-- x, y = the middle of the sign, in pixels from corner. big = the letters of a station's number
export type Sign = { x: number, y: number, far: number, word: string, big: number?, shown: boolean? }
function Places.arrange(signs: { Sign }, corner: Vector2): { [Sign]: string }
	table.sort(signs, function(a: Sign, b: Sign)
		return a.far < b.far
	end)
	local taken: { { number } }, out: { [Sign]: string } = {}, {}
	for _, button in Places.keep do
		if button.Visible then
			local size = button.AbsoluteSize
			local spot = button.AbsolutePosition + size / 2 - corner
			table.insert(taken, { spot.X, spot.Y, size.X, size.Y })
		end
	end
	local function free(box: { number }): boolean
		for _, other in taken do
			if math.abs(box[1] - other[1]) < (box[3] + other[3]) / 2 and math.abs(box[2] - other[2]) < (box[4] + other[4]) / 2 then
				return false
			end
		end
		return true
	end
	for _, one in signs do
		if one.big then
			-- a number that is already there needs a little less room, so that it does not come and go all the time
			local k = px(one.big) * Places.near(one.far) * (if one.shown then 0.8 else 1)
			local number = { one.x, one.y + (HIGH / 2 - 36 - one.big / 2) * px(1) * Places.near(one.far), (#one.word * 0.46 + 0.8) * k, 0.9 * k }
			out[one] = if free(number) then "name" else "none"
			if out[one] == "name" then
				table.insert(taken, number)
			end
			continue
		end
		local k = px(1) * Places.size(one.far)
		local stone = { one.x, one.y + (14 + STONE / 2 - HIGH / 2) * k, STONE * 1.42 * k, STONE * 1.42 * k }
		local name = { one.x, one.y + (HIGH / 2 - 34) * k, blade(one.word) * k, 40 * k }
		out[one] = if not free(stone) then "none" elseif free(name) then "name" else "icon"
		if out[one] ~= "none" then
			table.insert(taken, stone)
		end
		if out[one] == "name" then
			table.insert(taken, name)
		end
	end
	return out
end

-- a station: the sign of power, how much faster it grows there, and below that free, its price or what it waits for. The one
-- you use is gold and beats. A closed one is pale
function Places.station(parent: Instance, view: any, row: Posts.Row): Frame
	local using, word = Posts.using(view, row), Posts.times(row)
	local shut = not row.open and not row.price
	local tag, tone = Posts.tag(view, row)
	local box = Make.box(parent, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = row.id })
	if using or row.price then
		Make.glow(box, at(0, 250, 0, 150), at(0.5, 0, 0, 46), if using then C.gold else Posts.look(row).color, if using then 0.6 else 0.4)
	end
	local big = Places.letters(row)
	local line = Make.box(box, at(1, 0, 0, big), at(0, 0, 1, -36 - big), { Name = "Line", ZIndex = 3 })
	local mark, wide = big * 0.8, #word * big * 0.46
	local left = -(mark + 6 + wide) / 2
	local pale = if shut then 0.5 else 0
	local sign = Icon.draw(line, "power", mark, C.gold:Lerp(C.oldPage, pale), C.ink)
	sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, at(0.5, left + mark / 2, 0.5, 0), 3
	local number = Page.loud(line, "number", big, word, C.goldPale:Lerp(C.oldPage, pale), { Size = at(0, wide + 20, 1, 0), Position = at(0.5, left + mark + 6, 0, 0), ZIndex = 3 })
	Make.outline(number, C.ink, 4)
	Page.chip(box, tag, tone, at(0.5, 0, 1, -18), 21, nil, { ZIndex = 4 })
	if using and Motion.idle() then
		Motion.sway(number, 0.5, { TextSize = px(big * 1.1) })
	end
	return box
end

-- ───────────── where they are ─────────────
type Place = { prompt: ProximityPrompt, go: string, spot: string?, gui: BillboardGui?, scale: UIScale?, face: string }
local all: { [ProximityPrompt]: Place } = {}
local watching = false

local function add(item: Instance)
	if item:IsA("ProximityPrompt") and item.Style == Enum.ProximityPromptStyle.Custom and not all[item] then
		local go = item:GetAttribute("Go")
		if type(go) == "string" then
			all[item] = { prompt = item, go = go, spot = string.match(go, "^station:(.+)$"), face = "" }
		end
	end
end
local function watch()
	if watching then
		return
	end
	watching = true
	for _, item in workspace:GetDescendants() do
		add(item)
	end
	workspace.DescendantAdded:Connect(add)
end

local function middle(prompt: ProximityPrompt): Vector3?
	local home: any = prompt.Parent
	if not home or not home:IsDescendantOf(workspace) then
		return nil
	end
	return if home:IsA("Attachment") then home.WorldPosition elseif home:IsA("BasePart") then home.CFrame.Position else nil
end

local function hide(place: Place)
	if place.gui then
		place.gui:Destroy()
		place.gui, place.scale, place.face = nil, nil, ""
	end
end

-- true while the player stands among the stations
local inside = false
function Places.grinding(): boolean
	return inside
end

-- how far a sign hangs from its prompt
local function above(place: Place, row: Posts.Row?): Vector3
	if row then
		return (place.prompt.Parent :: BasePart).CFrame.LookVector * OVER.on + Vector3.new(0, if row.price then OVER.bought else OVER.free, 0)
	end
	return Vector3.new(0, tonumber(place.prompt:GetAttribute("SignUp")) or UP, 0)
end

local function show(place: Place, view: any, quiet: boolean)
	local row = if place.spot then Posts.at(view, place.spot) else nil
	local sign = SIGNS[place.go]
	if not row and not sign then
		return
	end
	local face = place.go .. (if quiet then "|quiet" else "")
	if row then
		-- while you train the number on the chip goes up and down with your strikes
		face = table.concat({ row.id, tostring(row.open), tostring(row.owned), (Posts.tag(view, row)) }, "|")
	end
	if place.gui and place.face == face then
		return
	end
	local fresh = place.gui == nil
	hide(place)
	local gui = Make.new("BillboardGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "Place", Adornee = place.prompt.Parent, AlwaysOnTop = true, LightInfluence = 0, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Size = UDim2.fromOffset(px(WIDE), px(HIGH)), StudsOffsetWorldSpace = above(place, row),
	})
	local holder = Make.box(gui, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE })
	place.scale = Make.new("UIScale", holder, { Scale = 1 })
	local box = if row then Places.station(holder, view, row) else Places.town(holder, sign.word, sign.icon, sign.color, quiet)
	if fresh then
		Motion.pop(box, 0.4)
	end
	place.gui, place.face = gui, face
end

type Seen = { place: Place, far: number, spot: Vector3, sign: Sign?, offset: Vector3?, behind: boolean }

-- the height of the row of stations the player stands in, or in front of
local function rowOf(near: { Seen }, me: Vector3): number
	local row, off = 0, math.huge
	for _, one in near do
		local away = math.abs(one.spot.Y - me.Y)
		if one.place.spot and away < off then
			row, off = one.spot.Y, away
		end
	end
	return row
end

-- How far from its prompt a sign hangs so that the whole of it is on the screen. The game's camera looks down on the player:
-- a station's sign comes down until it can be read. One of the town stays away then (nil), its place has a board of its own.
-- see = where a spot of the world is on the screen
function Places.hang(spot: Vector3, offset: Vector3, station: boolean, size: number, see: (Vector3) -> Vector3): Vector3?
	local edge, p = px(HIGH) / 2 * size + px(4), see(spot + offset)
	if p.Z <= 0 or p.Y >= edge then
		return offset
	elseif not station then
		return nil
	end
	local low = Vector3.new(offset.X, LOW, offset.Z)
	return offset:Lerp(low, math.clamp((edge - p.Y) / math.max(1, see(spot + low).Y - p.Y), 0, 1))
end

-- one look around: which signs are near enough, and how large they are from here
local function look(on: boolean, view: any, corner: Vector2)
	local camera = workspace.CurrentCamera
	local body = Players.LocalPlayer.Character
	local root = if body then body:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	local me = if root then root.CFrame.Position elseif camera then camera.CFrame.Position else Vector3.zero
	local from = if camera then camera.CFrame.Position else me
	local near: { Seen } = {}
	inside = false
	for prompt, place in all do
		local spot = middle(prompt)
		if not spot then
			hide(place)
			if not prompt.Parent then
				all[prompt] = nil
			end
			continue
		end
		local far, close = (spot - from).Magnitude, (spot - me).Magnitude
		inside = inside or (place.spot ~= nil and close < INSIDE)
		if on and prompt.Enabled and (place.spot or close > prompt.MaxActivationDistance + 1) and far < (if place.spot then NEAR_STATIONS else FAR) then
			table.insert(near, { place = place, far = far, spot = spot, behind = false })
		else
			hide(place)
		end
	end
	local row, signs = rowOf(near, me), {} :: { Sign }
	for _, one in near do
		local place = one.place
		local word: string?, big: number? = nil, nil
		local station = if place.spot then Posts.at(view, place.spot) else nil
		if station then
			-- only the step in front of you and the one behind it have words, everything else would be a heap of them
			local higher = one.spot.Y - row
			if higher >= -1 and higher <= STEP then
				word, big = Posts.times(station), Places.letters(station)
			end
		elseif SIGNS[place.go] then
			word = SIGNS[place.go].word
		end
		local p: Vector3? = nil
		if word and camera then
			local size = if station then Places.near(one.far) else Places.size(one.far)
			local offset = Places.hang(one.spot, above(place, station), station ~= nil, size, function(spot)
				return (camera:WorldToViewportPoint(spot))
			end)
			if offset then
				p, one.offset = camera:WorldToViewportPoint(one.spot + offset), offset
			end
		end
		one.behind = p ~= nil and p.Z <= 0
		if word and p and p.Z > 0 then
			one.sign = { x = p.X, y = p.Y, far = one.far, word = word, big = big, shown = place.gui ~= nil }
			table.insert(signs, one.sign :: Sign)
		end
	end
	local room = Places.arrange(signs, corner)
	for _, one in near do
		if one.behind then
			continue -- it stays as it is until you turn around
		end
		local how = if one.sign then room[one.sign] else "none"
		if how == "none" then
			hide(one.place)
			continue
		end
		local new = one.place.gui == nil
		show(one.place, view, how == "icon")
		local board = one.place.gui
		if board and one.offset then
			if new then
				board.StudsOffsetWorldSpace = one.offset
			elseif board.StudsOffsetWorldSpace ~= one.offset then
				Motion.to(board, "quick", { StudsOffsetWorldSpace = one.offset })
			end
		end
		if one.place.scale then
			one.place.scale.Scale = if one.place.spot then Places.near(one.far) else Places.size(one.far)
		end
	end
end

function Places.build(clean: any, _: any): ScreenGui
	watch()
	-- the layer holds nothing, but it is switched off together with the others while a page or a show is open
	local gui = clean:add(Fit.layer("Places", Theme.Layer.hud))
	local wait = 0
	clean:add(Motion.each(gui, function(dt)
		wait -= dt
		if wait <= 0 then
			wait = PACE
			local view, Run = Link.State and Link.State.view, Link.Run
			local free = view ~= nil and view.book ~= "" and not (Run ~= nil and Run.area ~= nil)
			look(gui.Enabled and free, view, (gui :: any).AbsolutePosition)
		end
	end))
	clean:add(function()
		for _, place in all do
			hide(place)
		end
	end)
	return gui
end

return Places
