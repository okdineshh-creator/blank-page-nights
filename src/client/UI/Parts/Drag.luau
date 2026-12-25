--!strict
-- Picks things up with a finger or the mouse and carries them. A touch that stays where it is counts as a tap, and so
-- does a press with a controller, so nothing here needs dragging. Every finger is watched by itself.
local UserInputService = game:GetService("UserInputService")
local Fit = require(script.Parent.Fit)

local Drag = {}

local SLIP = 8 -- units a finger may slip before a tap becomes a drag

-- places are pixels from the corner of the layer. lift says whether there is anything to carry
export type Hands = { tap: () -> (), lift: (Vector2) -> boolean, move: (Vector2) -> (), drop: () -> () }

function Drag.on(layer: ScreenGui, b: GuiButton, hands: Hands)
	local holder: InputObject?, let = nil, 0 -- the finger that carries, and when it let go: the button reports that as a press too
	b.InputBegan:Connect(function(input)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local from = Fit.touched(layer, input)
		local moved: RBXScriptConnection, ended: RBXScriptConnection
		local function done()
			moved:Disconnect()
			ended:Disconnect()
		end
		local function go(now: InputObject)
			if not layer.Parent then
				done() -- the page was closed meanwhile
				return
			end
			local place = Fit.touched(layer, now)
			if holder ~= input and (place - from).Magnitude > SLIP * Fit.unit then
				if holder or not hands.lift(place) then
					done()
					return
				end
				holder = input
			end
			if holder == input then
				hands.move(place)
			end
		end
		moved = UserInputService.InputChanged:Connect(function(now)
			if now == input or (not touch and now.UserInputType == Enum.UserInputType.MouseMovement) then
				go(now)
			end
		end)
		ended = UserInputService.InputEnded:Connect(function(now)
			if now ~= input and (touch or now.UserInputType ~= Enum.UserInputType.MouseButton1) then
				return
			end
			go(now) -- a quick finger is further along than its last move said
			done()
			if holder == input then
				holder, let = nil, os.clock()
				hands.drop()
			end
		end)
	end)
	b.Activated:Connect(function()
		if not holder and os.clock() - let > 0.15 then
			hands.tap()
		end
	end)
end

return Drag
