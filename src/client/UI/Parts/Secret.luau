--!strict
-- Devils are a secret. Until one is yours no screen shows its name, its body or its grimoire, only this shape in the dark
-- and the word "Devil". Its exact chance is never hidden: Words.devil.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Loot = require(Shared:WaitForChild("Rules"):WaitForChild("Loot"))
local Icon = require(script.Parent.Icon)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Fit = require(script.Parent.Fit)

local Secret = {}

-- the colours of a devil, whatever its magic is
Secret.magic = { id = "ink", main = Content.devil.color, light = Content.devil.light, deep = Content.devil.deep }

-- a devil, or the grimoire that comes with it, that this player does not have
function Secret.is(view: any, id: string): boolean
	local book: any = Content.book[id]
	if book then
		return book.withBeast ~= nil and view.books[id] == nil
	end
	return Loot.isDevil(id) and view.beasts[id] == nil
end

-- the shape in the dark, breathing slowly. size in units, position = its middle
function Secret.draw(parent: Instance, size: number, position: UDim2): Frame
	local box = Make.box(parent, Fit.at(0, size, 0, size), position, { AnchorPoint = Vector2.new(0.5, 0.5), Name = "Secret" })
	Make.glow(box, UDim2.fromScale(1.5, 1.5), UDim2.fromScale(0.5, 0.5), Secret.magic.main, 0.5)
	local shape = Icon.draw(box, "devil", size * 0.86, Secret.magic.deep:Lerp(Color3.new(), 0.72), Secret.magic.main, Secret.magic.light)
	shape.AnchorPoint, shape.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	if Motion.idle() then
		Motion.sway(shape, 1.7, { Position = UDim2.fromScale(0.5, 0.47) })
	end
	return box
end

return Secret
