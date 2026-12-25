-- Loads game modules from disk with a stand-in for `script`.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local M = {}
local ROOT = require("@lune/process").env.HOME .. "/bpn/src/"
local cache, nodes = {}, {}
local env
local function node(path)
	if nodes[path] then return nodes[path] end
	local n = setmetatable({ __path = path }, { __index = function(_, k)
		if k == "Parent" then
			local up = string.match(path, "^(.*)/[^/]+$")
			return node(up)
		elseif k == "Name" then
			return string.match(path, "([^/]+)$")
		elseif k == "FindFirstChild" then
			return function(_, name)
				local p = path .. "/" .. name
				if fs.isFile(ROOT .. p .. ".luau") or fs.isDir(ROOT .. p) then return node(p) end
				return nil
			end
		elseif k == "WaitForChild" then
			return function(_, name) return node(path .. "/" .. name) end
		elseif k == "GetChildren" then
			return function()
				local out = {}
				for _, f in fs.readDir(ROOT .. path) do
					if f ~= "init.luau" and (string.match(f, "%.luau$") or fs.isDir(ROOT .. path .. "/" .. f)) then
						table.insert(out, node(path .. "/" .. (string.gsub(f, "%.luau$", ""))))
					end
				end
				return out
			end
		end
		return node(path .. "/" .. k)
	end })
	nodes[path] = n
	return n
end
local function need(n)
	local path = if type(n) == "string" then n else n.__path
	if cache[path] ~= nil then return cache[path] end
	local file = ROOT .. path .. ".luau"
	if not fs.isFile(file) then file = ROOT .. path .. "/init.luau" end
	local e = setmetatable({ script = node(path) }, { __index = env })
	local fn = luau.load(fs.readFile(file), { debugName = path, environment = e, injectGlobals = false, codegenEnabled = true })
	local v = fn()
	cache[path] = v
	return v
end
local g = {
	require = need, CFrame = roblox.CFrame, Vector3 = roblox.Vector3, Vector2 = roblox.Vector2, Color3 = roblox.Color3,
	Enum = roblox.Enum, TweenInfo = { new = function(...) return { ... } end }, Font = { fromEnum = function(e) return e end },
	typeof = function(v)
		local t = type(v)
		if t ~= "userdata" then return t end
		return typeof(v)
	end,
	workspace = {}, task = { spawn = function() end }, os = os,
	game = { GetService = function(_, name)
		if name == "ReplicatedStorage" then return setmetatable({ Shared = node("shared"), WaitForChild = function(_, k) return node("shared") end }, {}) end
		return {}
	end },
}
env = setmetatable(g, { __index = getfenv and getfenv() or _G })
for _, k in { "assert", "error", "ipairs", "pairs", "next", "select", "tonumber", "tostring", "type", "unpack", "pcall", "xpcall", "print", "warn", "setmetatable", "getmetatable", "rawget", "rawset", "math", "table", "string", "buffer", "bit32", "coroutine", "utf8" } do
	if g[k] == nil then
		g[k] = ({ assert = assert, error = error, ipairs = ipairs, pairs = pairs, next = next, select = select, tonumber = tonumber, tostring = tostring, type = type, unpack = unpack, pcall = pcall, xpcall = xpcall, print = print, warn = warn, setmetatable = setmetatable, getmetatable = getmetatable, rawget = rawget, rawset = rawset, math = math, table = table, string = string, buffer = buffer, bit32 = bit32, coroutine = coroutine, utf8 = utf8 })[k]
	end
end
M.need = need
M.node = node
M.exists = function(path) return fs.isFile(ROOT .. path .. ".luau") end
return M
