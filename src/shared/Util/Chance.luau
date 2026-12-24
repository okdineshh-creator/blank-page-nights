--!strict
-- A chance in plain words, the same in every place: "31.761%", and for small ones "0.01%, 1 in 10,000".
local SMALL = 0.01 -- below this share it also says one in how many

local function commas(n: number): string
	local text = string.reverse((string.gsub(string.reverse(string.format("%.0f", n)), "(%d%d%d)", "%1,")))
	return (string.gsub(text, "^,", ""))
end

return function(share: number): string
	if share <= 0 then
		return "0%"
	end
	local percent = share * 100
	local text = if percent < 0.1 then string.format("%.3g", percent) else (string.gsub(string.format("%.3f", percent), "%.?0+$", ""))
	return if share < SMALL then `{text}%, 1 in {commas(1 / share)}` else `{text}%`
end
