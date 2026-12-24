--!strict
-- A live 3D model inside a screen: beasts, books, knights and bosses, built by Controllers/Rigs.
local Link = require(script.Parent.Link)
local Make = require(script.Parent.Make)

local Show = {}

-- cover tier of a book: 0 at level 1, one more at 5, 10, 15 and 20
function Show.tier(level: number): number
	return math.clamp(level // 5, 0, 4)
end

-- options go to Rigs.show: tier, colour, clip. dark = only its shadow. Returns a function that removes it
function Show.model(parent: Instance, kind: string, id: string, size: UDim2, position: UDim2, options: { [string]: any }?): () -> ()
	local o: { [string]: any } = options or {}
	local view = Make.new("ViewportFrame", parent, { Size = size, Position = position, BackgroundTransparency = 1, Name = id, ZIndex = o.z or 1 })
	if o.dark then
		view.ImageColor3 = Color3.new(0, 0, 0)
		view.ImageTransparency = o.fade or 0.25
	end
	local rig: any = nil
	local gone = false
	-- built a moment later, so a page with many models still opens at once
	task.delay(o.wait or 0, function()
		if gone or not view.Parent then
			return
		end
		local ok, made = pcall(function()
			return Link.call(Link.Rigs, "show", kind, id, view, o)
		end)
		if ok then
			rig = made
		else
			warn(`UI: no model for {id}: {made}`)
		end
	end)
	return function()
		gone = true
		if rig then
			pcall(function()
				rig:Destroy()
			end)
		end
		view:Destroy()
	end
end

return Show
