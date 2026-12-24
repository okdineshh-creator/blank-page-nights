--!nocheck
-- Runs the game's own Luau files in Lune, with Roblox's Vector3, CFrame, Color3, Instance and Enum.
--   local load = require("./load")
--   local Kit = load("src/world/Kit")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local cache = {}
local load
local real = { place = nil } -- load.place = a place opened with Lune, for files that need Lighting or Workspace

local PLACES = { ReplicatedStorage = { Shared = "src/shared" }, ServerStorage = { WorldBuild = "src/world" } }

local function find(path)
	if fs.isFile(path .. ".luau") then
		return path .. ".luau"
	elseif fs.isFile(path .. "/init.luau") then
		return path .. "/init.luau"
	end
	return nil
end

-- stands in for a script or folder in the source tree
local function node(path)
	local self = { __path = path, Name = string.match(path, "[^/]+$") }
	self.FindFirstChild = function(_, name)
		local p = path .. "/" .. name
		return if find(p) or fs.isDir(p) then node(p) else nil
	end
	self.WaitForChild = self.FindFirstChild
	self.GetChildren = function()
		local out, seen = {}, {}
		for _, name in fs.readDir(path) do
			local short = string.gsub(name, "%.luau$", "")
			if short ~= "init" and not seen[short] and find(path .. "/" .. short) then
				seen[short] = true
				table.insert(out, node(path .. "/" .. short))
			end
		end
		return out
	end
	return setmetatable(self, {
		__index = function(_, key)
			return if key == "Parent" then node(string.match(path, "^(.*)/[^/]+$") or "") else node(path .. "/" .. key)
		end,
	})
end

local env = {
	Vector3 = roblox.Vector3, Vector2 = roblox.Vector2, CFrame = roblox.CFrame, Color3 = roblox.Color3, Instance = roblox.Instance,
	Enum = roblox.Enum, UDim2 = roblox.UDim2, UDim = roblox.UDim, Font = roblox.Font, NumberRange = roblox.NumberRange,
	NumberSequence = roblox.NumberSequence, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
	ColorSequence = roblox.ColorSequence, ColorSequenceKeypoint = roblox.ColorSequenceKeypoint, PhysicalProperties = roblox.PhysicalProperties,
	TweenInfo = { new = function(...) return { ... } end },
	game = {
		GetService = function(_, name)
			if real.place then
				return real.place:GetService(name)
			end
			local function at(_, key)
				return node(assert(PLACES[name] and PLACES[name][key], `{name}.{key} is not known here`))
			end
			local function none() end
			return setmetatable({ WaitForChild = at, FindFirstChild = at, FindFirstChildOfClass = none }, { __index = at })
		end,
	},
}

function load(path)
	if cache[path] ~= nil then
		return cache[path]
	end
	local file = assert(find(path), `no such module: {path}`)
	local scope = table.clone(env)
	scope.script = node(path)
	scope.require = function(n)
		return load(n.__path)
	end
	scope.task = { wait = function() end }
	local chunk = luau.load(fs.readFile(file), { debugName = file, environment = scope, injectGlobals = true, codegenEnabled = true })
	local result = chunk()
	cache[path] = result
	return result
end

return setmetatable(real, {
	__call = function(_, path)
		return load(path)
	end,
})
