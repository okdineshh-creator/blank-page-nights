--!strict
-- A devil is out: the light goes down, the colours drain toward its own, and it comes back when the devil is gone.
--   Presence.hold(color, power)   every frame while your devil stands in its Adult form. Stops by itself when nobody calls any more
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local Presence = {}
local WHITE = Color3.new(1, 1, 1)
local grade: ColorCorrectionEffect? = nil
local running: RBXScriptConnection? = nil
local now, want, left = 0, 0, 0
local tint = WHITE

local function step(dt: number)
	left -= dt
	local to = if left > 0 then want else 0
	-- it falls dark in half a second and clears a little slower
	now += math.clamp(to - now, -dt * 1.1, dt * 2.2)
	local e = grade
	if e then
		e.Enabled = now > 0.004
		e.Brightness, e.Contrast, e.Saturation = -0.12 * now, 0.24 * now, -0.06 * now
		e.TintColor = WHITE:Lerp(tint, 0.24 * now)
	end
	if now <= 0.004 and left <= 0 and running then
		running:Disconnect()
		running = nil
	end
end

function Presence.hold(color: Color3, power: number?)
	want, left, tint = power or 1, 0.2, color
	if not grade then
		local e = Instance.new("ColorCorrectionEffect")
		e.Name, e.Enabled = "Presence", false
		e.Parent = Lighting
		grade = e
	end
	if not running then
		running = RunService.Heartbeat:Connect(step)
	end
end

return Presence
