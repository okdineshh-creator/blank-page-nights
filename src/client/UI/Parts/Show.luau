--!strict
-- A live 3D model inside a screen: beasts, books, knights and bosses, built by Controllers/Rigs.
-- The model goes away together with the picture frame it is in, so nothing keeps running unseen.
local Link = require(script.Parent.Link)
local Make = require(script.Parent.Make)

local Show = {}

-- cover tier of a book: 0 at level 1, one more at 5, 10, 15 and 20
function Show.tier(level: number): number
	return math.clamp(level // 5, 0, 4)
end

-- options go to Rigs.show: tier, colour, clip, still. dark = only its shadow. wait = seconds before it is built,
-- so a page with many models still opens at once. Returns a function that removes it
function Show.model(parent: Instance, kind: string, id: string, size: UDim2, position: UDim2, options: { [string]: any }?): () -> ()
	local o: { [string]: any } = options or {}
	local view = Make.new("ViewportFrame", parent, { Size = size, Position = position, BackgroundTransparency = 1, Name = id, ZIndex = o.z or 1 })
	if o.dark then
		view.ImageColor3 = Color3.new(0, 0, 0)
		view.ImageTransparency = o.fade or 0.25
	end
	local rig: any = nil
	local gone = false
	local function remove()
		gone = true
		local old = rig
		rig = nil
		if old then
			pcall(function()
				old:Destroy()
			end)
		end
	end
	view.Destroying:Connect(remove)
	task.delay(o.wait or 0, function()
		if gone or not view.Parent then
			return
		end
		local ok, made = pcall(function()
			return Link.call(Link.Rigs, "show", kind, id, view, o)
		end)
		if not ok then
			warn(`UI: no model for {id}: {made}`)
			return
		end
		rig = made
		if gone then
			remove()
		end
	end)
	return function()
		remove()
		view:Destroy()
	end
end

return Show
