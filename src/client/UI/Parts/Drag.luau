--!strict
-- Picks things up with a finger or the mouse and carries them. A touch that stays where it is counts as a tap, and so
-- does a press with a controller, so nothing here needs dragging.
local UserInputService = game:GetService("UserInputService")
local Fit = require(script.Parent.Fit)

local Drag = {}

local SLIP = 8 -- units a finger may slip before a tap becomes a drag

-- places are pixels on the screen, like AbsolutePosition. lift says whether there is anything to carry
export type Hands = { tap: () -> (), lift: (Vector2) -> boolean, move: (Vector2) -> (), drop: (Vector2) -> () }

local function placeOf(input: InputObject): Vector2
	return Vector2.new(input.Position.X, input.Position.Y)
end

function Drag.on(b: GuiButton, hands: Hands)
	local up, let = false, 0 -- in the air right now, and when it was let go: the button reports that as a press too
	b.InputBegan:Connect(function(input)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local from = placeOf(input)
		local moved: RBXScriptConnection, ended: RBXScriptConnection
		local function done()
			moved:Disconnect()
			ended:Disconnect()
			up = false
		end
		moved = UserInputService.InputChanged:Connect(function(now)
			if now ~= input and (touch or now.UserInputType ~= Enum.UserInputType.MouseMovement) then
				return
			end
			local place = placeOf(now)
			if not up and (place - from).Magnitude > SLIP * Fit.unit then
				up = hands.lift(place)
				if not up then
					done()
					return
				end
			end
			if up then
				hands.move(place)
			end
		end)
		ended = UserInputService.InputEnded:Connect(function(now)
			if now ~= input and (touch or now.UserInputType ~= Enum.UserInputType.MouseButton1) then
				return
			end
			local carried = up
			done()
			if carried then
				let = os.clock()
				hands.drop(placeOf(now))
			end
		end)
	end)
	b.Activated:Connect(function()
		if not up and os.clock() - let > 0.15 then
			hands.tap()
		end
	end)
end

return Drag
