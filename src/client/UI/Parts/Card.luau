--!strict
-- A small manga panel with a live model in it: a book, a beast, a knight or a boss. Only a shadow until you have met it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Fit = require(script.Parent.Fit)
local Button = require(script.Parent.Button)
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Page = require(script.Parent.Page)
local Piece = require(script.Parent.Piece)
local Plate = require(script.Parent.Plate)
local Secret = require(script.Parent.Secret)
local Show = require(script.Parent.Show)

local C = Theme.Color
local at = Fit.at

local Card = {}

export type Options = {
	kind: string, id: string, -- Knights Bosses Beasts Grimoires
	x: number, y: number, w: number, h: number,
	magic: any, -- the element that colours it
	name: string?, -- left out on very small cards
	rarity: string?,
	rank: string?, -- F to SS or "devil", on a stone in the corner
	met: boolean, -- false = a dark shape on old paper
	veil: boolean?, -- met, but not yours yet
	star: number?, mostStars: number?,
	level: number?, -- "Lv 3" in the other corner, from level 2 on
	tier: number?, wait: number?,
	still: boolean?, -- stands still: for pages with many cards
	secret: boolean?, -- a devil that is not yours: only a shape in the dark
}
export type Card = { box: TextButton, on: (boolean) -> (), use: (boolean, Color3?) -> (), beat: () -> () }

-- a name that is too long for its card goes on two lines, broken where both are about the same. Returns it, its size and
-- how many lines it has
local function fitted(name: string, size: number, room: number): (string, number, number)
	local letter = 0.3 -- how wide one is, in parts of its size
	if #name * letter * size <= room then
		return name, size, 1
	end
	local best, longest = name, #name
	for i = 1, #name do
		local line = math.max(i - 1, #name - i)
		if string.sub(name, i, i) == " " and line < longest then
			best, longest = `{string.sub(name, 1, i - 1)}\n{string.sub(name, i + 1)}`, line
		end
	end
	return best, math.min(size, room / (longest * letter)), if longest < #name then 2 else 1
end

function Card.new(parent: Instance, clean: any, o: Options, fn: (() -> ())?): Card
	local b = Button.bare(parent, at(0, o.w, 0, o.h), at(0, o.x, 0, o.y), fn or function() end, nil, "ui.tap")
	b.Name = o.name or o.id
	b.Active = fn ~= nil
	local met = o.met or o.secret == true
	local panel = Plate.panel(b, UDim2.fromScale(1, 1), UDim2.new(), if met then o.magic.deep else C.oldPage, 2)
	panel.ClipsDescendants = true
	local edge = panel:FindFirstChildOfClass("UIStroke") :: UIStroke
	-- the sign of its magic stands behind it, pale while you have not met it
	local back, tone = if met then o.magic.deep else C.oldPage, if met then o.magic.deep:Lerp(o.magic.main, 0.6) else C.oldPage:Lerp(C.goldDeep, 0.22)
	if met then
		Plate.rays(panel, UDim2.fromScale(1.4, 1.4), UDim2.fromScale(-0.2, -0.2), o.magic.main, 0.35, 7)
	else
		Plate.hatch(panel, UDim2.fromScale(1, 1), UDim2.new(), C.goldDeep, 0.13, 6, 45)
	end
	local name, words, lines = "", 0, 0
	if o.name and met then
		name, words, lines = fitted(o.name, math.clamp(o.h * 0.19, 15, 20), o.w - 10)
	end
	if o.secret then
		Secret.draw(panel, math.min(o.w, o.h) * 0.72, UDim2.fromScale(0.5, 0.42))
	else
		local sign = Icon.draw(panel, Icon.ofElement(o.magic.id), math.min(o.w, o.h) * 0.66, tone, back, back:Lerp(tone, 0.5))
		sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.44)
		clean:add(Show.model(panel, o.kind, o.id, at(1, -4, 1, -4 - words * 0.7 * lines), at(0, 2, 0, 2), {
			tier = o.tier, wait = o.wait, dark = not met, fade = 0.3, still = o.still,
		}))
	end
	if lines > 0 then
		local dark, high = 0.3 + 0.15 * lines, (words + 3) * lines
		local shade = Make.box(panel, UDim2.fromScale(1, dark), UDim2.fromScale(0, 1 - dark), { BackgroundColor3 = C.ink, ZIndex = 2 })
		Make.fade(shade, 90, { 0, 0, 1, 0.85 })
		Page.loud(panel, "label", words, name, C.white, {
			Size = at(1, -8, 0, high), Position = at(0, 4, 1, -high - 3), TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3,
		})
	end
	if met and o.veil then
		Make.box(panel, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, ZIndex = 2, Name = "Veil" })
	end
	if o.rarity and met then
		local gem = Plate.gem(panel, at(0, 11, 0, 11), 11, (Theme.Rarity :: any)[o.rarity].color, { ZIndex = 4, Name = "Rarity" })
		Make.stroke(gem, C.ink, 1.6)
	end
	local seal = math.clamp(o.w * 0.3, 20, 34)
	if o.rank then
		Piece.rank(panel, o.rank, seal, at(0, seal / 2 + 1, 0, seal / 2 + 1), { ZIndex = 4 })
	end
	if o.star and o.star > 0 then
		local x, y = if o.rank then seal + 3 else 5, if o.rank then 9 elseif o.rarity then 25 else 10
		Page.stars(panel, o.star, o.mostStars or o.star, at(0, x, 0, y), 8)
	end
	Page.loud(panel, "number", 15, Piece.level(o.level), C.goldPale, { Size = at(1, -6, 0, 17), Position = at(0, 0, 0, if o.star and o.star > 0 then 18 else 3), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4, Name = "Level" })
	if o.wait then
		Motion.arrive(b, o.wait * 0.7)
	end
	local mark: Frame? = nil
	return {
		box = b,
		on = function(chosen: boolean)
			edge.Color = if chosen then C.gold else C.ink
			edge.Thickness = math.max(1, (if chosen then 3.4 else 2) * Fit.unit)
			b.ZIndex = if chosen then 3 else 1
		end,
		-- the gold stone on the one you use, or one of another colour
		use = function(yes: boolean, color: Color3?)
			if mark then
				mark:Destroy()
				mark = nil
			end
			if yes then
				local new = Plate.gem(b, at(1, -2, 0, 2), math.clamp(o.w * 0.22, 13, 19), color or C.gold, { ZIndex = 6, Name = "InUse" })
				Make.stroke(new, C.ink, 1.6)
				mark = new
			end
		end,
		beat = function()
			Motion.beat(b, 1.1)
		end,
	}
end

return Card
