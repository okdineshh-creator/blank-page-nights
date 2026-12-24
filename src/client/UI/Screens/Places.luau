--!strict
-- Big signs over every place you can walk up to, seen from far away: the shops and the forge in the town, and the number
-- over every station of Power Level Grinding. A sign belongs to a walk-up prompt and reads its attribute Go. It steps aside
-- when you stand there, because then the prompt speaks, and in a run there are none.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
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
local FAR, NEAR_STATIONS = 260, 120 -- studs a place and a station are seen from
local INSIDE = 36 -- this close to a station you stand on the hill, not in the town any more
local FULL = 24 -- a station's number is this many studs away when it has its full size. Neighbours stand 14 studs apart
local STEP = 8 -- the next row of stations is less than this much higher
local UP = 16 -- studs over the prompt, above the boards of the stalls. The attribute SignUp on the prompt can say another height
-- a station's sign stands at the foot of its target, so that nobody mixes up two neighbours; the row behind has its own over the
-- targets. Studs from the prompt towards the target, and up
local FOOT, HEAD = { on = 4.4, up = 2.6 }, { on = 8, up = 8 }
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

-- The signs of the town never lie on top of each other or behind a button. The nearest one has its name, one that would cover
-- it keeps only its icon, and one without room even for that is not drawn. x, y = the middle of the sign, in pixels from corner
export type Sign = { x: number, y: number, far: number, word: string }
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

-- a station: how much faster power grows there, and below it what it costs, waits for or earns. The one you use is gold and
-- shines. quiet = the row behind the one you stand in: the number alone
function Places.station(parent: Instance, view: any, row: Posts.Row, quiet: boolean?): Frame
	local look, using = Posts.look(row), Posts.using(view, row)
	local shut = not row.open and not Posts.sells(view, row)
	local box = Make.box(parent, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = row.id })
	local color = if shut then look.color:Lerp(C.oldPage, 0.6) else look.color
	local premium = row.kind == "premium"
	if (using or premium) and not quiet then
		Make.glow(box, at(0, 210, 0, 150), at(0.5, 0, 0, 42), if using then C.gold else look.color, 0.55)
	end
	local big = if quiet then 46 elseif premium then 76 else 62
	local number = Page.loud(box, "number", big, Posts.times(row), if using then C.goldPale elseif quiet then color:Lerp(C.ink, 0.22) else color, {
		Size = at(1, 0, 0, big), Position = at(0, 0, 1, -38 - big), TextXAlignment = CENTER, ZIndex = 3,
	})
	Make.outline(number, C.ink, 4)
	local word, tone = Posts.state(view, row)
	if word ~= "" and not quiet then
		Page.chip(box, word, tone, at(0.5, 0, 1, -20), 20, nil, { ZIndex = 4 })
	end
	if using and Motion.idle() then
		Motion.sway(number, 0.5, { TextSize = px(big * 1.08) })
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

-- a sign of the town hangs so far over its prompt
local function above(place: Place): Vector3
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
		face = table.concat({ row.id, tostring(row.open), tostring(row.owned), tostring(quiet), (Posts.state(view, row)) }, "|")
	end
	if place.gui and place.face == face then
		return
	end
	local fresh = place.gui == nil
	hide(place)
	local offset = above(place)
	if row then
		local to = if quiet then HEAD else FOOT
		offset = (place.prompt.Parent :: BasePart).CFrame.LookVector * to.on + Vector3.new(0, to.up, 0)
	end
	local gui = Make.new("BillboardGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "Place", Adornee = place.prompt.Parent, AlwaysOnTop = true, LightInfluence = 0, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Size = UDim2.fromOffset(px(WIDE), px(HIGH)), StudsOffsetWorldSpace = offset,
	})
	local holder = Make.box(gui, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE })
	place.scale = Make.new("UIScale", holder, { Scale = 1 })
	local box = if row then Places.station(holder, view, row, quiet) else Places.town(holder, sign.word, sign.icon, sign.color, quiet)
	if fresh then
		Motion.pop(box, 0.4)
	end
	place.gui, place.face = gui, face
end

type Seen = { place: Place, far: number, up: number, sign: Sign? }

-- the height of the row of stations the player stands in, or in front of
local function rowOf(near: { Seen }, me: Vector3): number
	local row, off = 0, math.huge
	for _, one in near do
		local away = math.abs(one.up - me.Y)
		if one.place.spot and away < off then
			row, off = one.up, away
		end
	end
	return row
end

-- one look around: which signs are near enough, and how large they are from here
local function look(on: boolean, view: any, corner: Vector2)
	local camera = workspace.CurrentCamera
	local body = Players.LocalPlayer.Character
	local root = if body then body:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	local me = if root then root.CFrame.Position elseif camera then camera.CFrame.Position else Vector3.zero
	local from = if camera then camera.CFrame.Position else me
	local near: { Seen }, signs: { Sign } = {}, {}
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
		if on and prompt.Enabled and close > prompt.MaxActivationDistance + 1 and far < (if place.spot then NEAR_STATIONS else FAR) then
			local word, sign = SIGNS[place.go], nil :: Sign?
			if word and camera then
				local p = camera:WorldToViewportPoint(spot + above(place))
				if p.Z > 0 then
					sign = { x = p.X, y = p.Y, far = far, word = word.word }
					table.insert(signs, sign :: Sign)
				end
			end
			table.insert(near, { place = place, far = far, up = spot.Y, sign = sign })
		else
			hide(place)
		end
	end
	local row, room = rowOf(near, me), Places.arrange(signs, corner)
	for _, one in near do
		local quiet, there = false, true
		if one.place.spot then
			-- only the row in front of you is written out, the next one shows its numbers, everything else would be a heap of words
			local higher = one.up - row
			quiet, there = higher > 1, higher >= -1 and higher <= STEP
		elseif one.sign then
			quiet, there = room[one.sign] == "icon", room[one.sign] ~= "none"
		end
		if not there then
			hide(one.place)
			continue
		end
		show(one.place, view, quiet)
		if one.place.scale then
			one.place.scale.Scale = if one.place.spot then math.clamp(FULL / one.far, 0.3, 1) else Places.size(one.far)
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
