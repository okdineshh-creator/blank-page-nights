--!strict
-- Sample every beast clip, including alternate forms and unfinished models. Check that the rig moves and stays finite.
-- Run after a build with lune run tools/lune/motioncheck. The private report stays in out/.
local Sim = require("./sim")
local fs = require("@lune/fs")
local sim = Sim.new("dist/game.rbxl", { quiet = true })
local shared = sim.game:GetService("ReplicatedStorage").Shared
local Kit = sim:need(shared.Kit)
local rows = {}
local total, frames, faults = 0, 0, 0
local function sample(sheet: any, name: string, clip: any)
	local pose = Kit.Pose.new(sheet)
	pose.big = name == "ultimate"
	pose:play(name, { fade = 0 })
	local n = math.max(2, math.ceil(clip.length * 30))
	local initial, moved = {}, {}
	for frame = 0, n do
		pose:update(sim.env.CFrame.new(), if frame == 0 then 0 else clip.length / n)
		frames += 1
		for i, cf in pose.world do
			local p = cf.Position + cf.UpVector + cf.LookVector
			assert(p.Magnitude < math.huge, `{sheet.id} {name} frame {frame} bone {i}`)
			if frame == 0 then
				initial[i] = cf
			elseif (initial[i].Position - cf.Position).Magnitude > 0.001
				or (initial[i].LookVector - cf.LookVector).Magnitude > 0.001
				or (initial[i].UpVector - cf.UpVector).Magnitude > 0.001 then
				moved[i] = true
			end
		end
	end
	local count = 0
	for _ in moved do count += 1 end
	return count
end
for _, group in { "Beasts", "Kids" } do
	for _, module in shared.Looks[group]:GetChildren() do
		if not module:IsA("ModuleScript") then continue end
		local builder = Kit.Sheet.new(module.Name)
		sim:need(module)(builder)
		local sheet = builder:finish()
		local low, count, warnings = 0, 0, {}
		for _, shape in sheet.shapes do
			if shape.d == 1 then low += 1 end
		end
		for name, clip in sheet.clips do
			count += 1
			assert(clip.length > 0 and (not clip.hit or (clip.hit > 0 and clip.hit <= clip.length)), module.Name .. " " .. name)
			if sample(sheet, name, clip) == 0 then
				table.insert(warnings, name .. " still")
			end
		end
		for _, name in if group == "Beasts" then { "idle", "walk", "attack", "special", "ultimate", "appear", "hurt", "fall", "happy" } else { "idle" } do
			if not sheet.clips[name] then table.insert(warnings, name .. " absent") end
		end
		total += count
		faults += #warnings
		local function hit(key: string)
			local clip = sheet.clips[key]
			return if clip and clip.hit then string.format("%.2f", clip.hit) else "–"
		end
		table.sort(warnings)
		table.insert(rows, `| {group}/{module.Name} | {count} | {#sheet.names} | {#sheet.shapes} / {low} | {hit("attack")} / {hit("special")} / {hit("ultimate")} | {if #warnings > 0 then table.concat(warnings, ", ") else "OK"} |`)
	end
end
table.sort(rows)
local summary = `{#rows} rigs, {total} clips, {frames} poses sampled, {faults} clips to review.`
local intro = "# Beast motion check\n\n" .. summary .. "\n\nSamples at 30 Hz in the local simulator. Part totals count authored shapes at full and low detail. Hit times are clip markers in seconds before combat timing adjustments. A dash means no marker.\n\n| Rig | Clips | Bones | Parts | Basic / special / ultimate | Review |\n|---|---:|---:|---:|---|---|\n"
fs.writeFile("out/beast-motion.md", intro .. table.concat(rows, "\n") .. "\n")
print(summary)
