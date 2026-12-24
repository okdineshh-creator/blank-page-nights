--!strict
-- Checks what a phone sends: right types, sane ranges, not too often. The rules come straight from Net.Requests.
-- check() returns the cleaned arguments, or nil when the message must be ignored.
local Guard = {}
Guard.__index = Guard

type Rule = { kind: string, optional: boolean, low: number, high: number }
type Bucket = { left: number, at: number }
export type Guard = typeof(setmetatable({} :: { rules: { Rule }, rate: number, burst: number, buckets: { [any]: Bucket } }, Guard))

function Guard.new(spec: { args: { string }, rate: number, burst: number }): Guard
	local rules: { Rule } = {}
	for i, text in spec.args do
		local optional = string.sub(text, -1) == "?"
		local parts = string.split(if optional then string.sub(text, 1, -2) else text, ":")
		rules[i] = { kind = parts[1], optional = optional, low = tonumber(parts[2]) or 0, high = tonumber(parts[3]) or 0 }
	end
	return setmetatable({ rules = rules, rate = spec.rate, burst = spec.burst, buckets = {} }, Guard)
end

local function word(value: any): boolean
	return type(value) == "string" and #value <= 40 and string.match(value, "^[%w_:%.%-]*$") ~= nil
end

-- One short word, or a list of them. Only the list itself is copied, so nothing else a phone hides in it gets through.
local function words(rule: Rule, value: any): (boolean, any)
	if type(value) ~= "table" then
		return word(value), value
	elseif #value < rule.low or #value > rule.high then
		return false, nil
	end
	local list = {}
	for i = 1, #value do
		if not word(value[i]) then
			return false, nil
		end
		list[i] = value[i]
	end
	return true, list
end

local function clean(rule: Rule, value: any): (boolean, any)
	if value == nil then
		return rule.optional, nil
	end
	local kind = rule.kind
	if kind == "id" then
		return word(value), value
	elseif kind == "ids" then
		return words(rule, value)
	elseif kind == "text" then
		if type(value) ~= "string" or #value > 60 then
			return false, nil
		end
		return true, string.match(value, "^%s*(.-)%s*$")
	elseif kind == "bool" then
		return type(value) == "boolean", value
	elseif kind == "int" then
		return type(value) == "number" and value == value and value % 1 == 0 and value >= rule.low and value <= rule.high, value
	end
	return false, nil
end

function Guard.allow(self: Guard, who: any, now: number): boolean
	local b = self.buckets[who]
	if not b then
		b = { left = self.burst, at = now }
		self.buckets[who] = b
	end
	b.left = math.min(self.burst, b.left + (now - b.at) * self.rate)
	b.at = now
	if b.left < 1 then
		return false
	end
	b.left -= 1
	return true
end

function Guard.check(self: Guard, who: any, now: number, ...: any): { any }?
	if not self:allow(who, now) or select("#", ...) > #self.rules then
		return nil
	end
	local out: { any } = {}
	for i, rule in self.rules do
		local ok, value = clean(rule, (select(i, ...)))
		if not ok then
			return nil
		end
		out[i] = value
	end
	return out
end

function Guard.forget(self: Guard, who: any)
	self.buckets[who] = nil
end

return Guard
