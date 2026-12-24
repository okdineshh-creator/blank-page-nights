local want = { LENGTHS }
local found, all = {}, {}
for _, root in { workspace, game:GetService("SoundService") } do
	for _, s in root:GetDescendants() do
		local name = string.gsub(string.gsub(string.lower(s.Name), "%.%w+$", ""), "%W", "")
		if s:IsA("Sound") and string.sub(name, 1, 3) == "bpn" then
			found[name] = s
			table.insert(all, s)
		end
	end
end
print("Blank Page Nights sound check, a few seconds please ...")
game:GetService("ContentProvider"):PreloadAsync(all)
local line, good = {}, 0
for _, one in want do
	local s = found[(string.gsub(one[1], "%W", ""))]
	if not s then
		print("MISSING    " .. one[1] .. "  double-click it in the Asset Manager, then run this again")
	else
		table.insert(line, one[1] .. "=" .. tostring(string.match(s.SoundId, "%d+")))
		if s.TimeLength == 0 then
			print("NOT READY  " .. one[1] .. "  Roblox is still checking it, try again in a few minutes")
		elseif math.abs(s.TimeLength - one[2]) > 1 then
			print("WRONG FILE " .. one[1] .. "  it is " .. math.floor(s.TimeLength) .. " s long and should be " .. math.floor(one[2]) .. " s")
		else
			good += 1
			print("OK         " .. one[1])
		end
	end
end
for name, s in found do -- files from the first set, if they are there
	local others = true
	for _, one in want do
		others = others and string.gsub(one[1], "%W", "") ~= name
	end
	if others then
		table.insert(line, name .. "=" .. tostring(string.match(s.SoundId, "%d+")))
	end
end
print(good .. " of " .. #want .. " ready. Copy the next line and send it to Claude:")
print(table.concat(line, " "))
