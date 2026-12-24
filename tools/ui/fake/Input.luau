--!nocheck
-- Stands in for Controllers/Input: which device is in use and what its buttons are called.
local UserInputService = game:GetService("UserInputService")
local Input = { device = if UserInputService.TouchEnabled then "touch" else "keys", log = {} }
local KEYS = { basic = "Click", skill1 = "Q", skill2 = "E", special = "R", ultimate = "G", dodge = "Space", wall = "B" }
function Input.label(slot)
	return if Input.device == "touch" then "" else KEYS[slot]
end
function Input.press(slot)
	table.insert(Input.log, slot)
end
function Input.release(_) end
function Input.on(_, _)
	return function() end
end
return Input
