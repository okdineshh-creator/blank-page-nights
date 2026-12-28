--!strict
-- Numbers and times as players read them.
local Fmt = {}

local SUFFIX = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod", "Vg" }

-- 940 -> "940", 9400 -> "9,400", 12400 -> "12.4K", and past the last word 1.2e66
function Fmt.number(n: number): string
	if n ~= n then return "—" end
	if n == math.huge then return "∞" end
	if n == -math.huge then return "−∞" end
	if n < 0 then return "−" .. Fmt.number(-n) end
	if n < 2 ^ 52 then n = math.floor(n + 0.5) end
	if n >= 1e66 then
		local text = string.format("%.2e", n)
		text = text:gsub("0e", "e"):gsub("%.0e", "e"):gsub("e%+0*", "e")
		return text
	end
	if n < 10000 then
		local s = tostring(n)
		return if n >= 1000 then string.sub(s, 1, -4) .. "," .. string.sub(s, -3) else s
	end
	local tier = math.min(math.floor(math.log10(n) / 3), #SUFFIX)
	while tier > 1 and n < 10 ^ (tier * 3) do tier -= 1 end
	while tier < #SUFFIX and n >= 10 ^ ((tier + 1) * 3) do tier += 1 end
	local v = n / 10 ^ (tier * 3)
	local text = if v >= 100 then string.format("%.0f", math.floor(v)) else string.format("%.1f", math.floor(v * 10) / 10)
	return (string.gsub(text, "%.0$", "")) .. SUFFIX[tier]
end

-- 1250000 -> "1,250,000". Every digit, for Robux somebody really paid
function Fmt.whole(n: number): string
	local text, more = string.format("%.0f", n), 1
	while more > 0 do
		text, more = string.gsub(text, "^(%d+)(%d%d%d)", "%1,%2")
	end
	return text
end

function Fmt.time(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	if seconds < 60 then
		return seconds .. "s"
	elseif seconds < 3600 then
		return string.format("%d:%02d", seconds // 60, seconds % 60)
	end
	return string.format("%dh %dm", seconds // 3600, (seconds % 3600) // 60)
end

-- 0.0412 -> "4.12%", never rounded away
function Fmt.percent(share: number): string
	local s = string.format("%.3f", share * 100)
	s = string.gsub(s, "0+$", "")
	s = string.gsub(s, "%.$", "")
	return s .. "%"
end

return Fmt
