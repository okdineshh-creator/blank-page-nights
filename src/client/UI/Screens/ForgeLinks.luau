--!strict
-- The ring of the five bowls. Two neighbours with the same magic are joined by a glowing groove in the stone, and every
-- pair makes the forge factor larger. The last pair, the fifth bowl and the first one, closes the ring behind the mould.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Link = require(Parts.Link)

local Links = {}

-- spots = where the bowls are, in pixels of the screen
function Links.new(layer: Instance, s: number, forge: any, spots: { Vector2 }): any
	local self: any = {}
	local magic: { [number]: string? } = {} -- which one joins bowl i and the next

	-- on = which neighbours match, mix = what lies in the bowls, gain = what one pair is worth, in words
	function self:show(on: { boolean }, mix: { [number]: string }, loud: boolean, gain: string)
		forge:links(on)
		for i, spot in spots do
			local id = if on[i] then Content.lootItem[mix[i]].element else nil
			if id == magic[i] then
				continue
			end
			magic[i] = id
			if id and loud then
				local middle = spot:Lerp(spots[i % #spots + 1], 0.5)
				local place = UDim2.fromOffset(middle.X, middle.Y)
				Burst.sparks(layer, place, Content.element[id].light, { count = 8, reach = 60 * s, size = 9 * s, z = 12 })
				Burst.rise(layer, place, gain, Theme.Color.goldPale, 23 * s)
				Link.sound("emblem.link")
			end
		end
	end
	return self
end

return Links
