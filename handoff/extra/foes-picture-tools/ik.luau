-- lune run ik.luau kind id spec.json : finds bone angles that put sockets on targets
-- spec: { fixed = { Bone = {rx,ry,rz,x,y,z} }, solve = { "ArmR.rx", ... }, start = { ... }, goals = { { socket="Hand", at={x,y,z}, rel="Skin"?, w=1 }, { socket=, dir={x,y,z}, axis={0,0,-1}, w= } }, keep = 0.002 }
local process = require("@lune/process")
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local L = require("./load")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local kind, id = process.args[1], process.args[2]
local specs = serde.decode("json", fs.readFile(process.args[3]))
local Kit = L.need("shared/Kit")
local b = Kit.Sheet.new(id)
L.need(`shared/Looks/{kind}/{id}`)(b)
local sheet = b:finish()
local CH = { rx = 1, ry = 2, rz = 3, x = 4, y = 5, z = 6 }
local function world(chan)
	local w = {}
	for i, rest in sheet.rest do
		local c = chan[sheet.names[i]]
		local at = if sheet.parent[i] == 0 then CFrame.new() else w[sheet.parent[i]]
		w[i] = if c then at * rest * CFrame.new(c[4] or 0, c[5] or 0, c[6] or 0) * CFrame.fromEulerAnglesYXZ(math.rad(c[1] or 0), math.rad(c[2] or 0), math.rad(c[3] or 0)) else at * rest
	end
	return w
end
local function V(t) return Vector3.new(t[1], t[2], t[3]) end
for _, spec in (if specs[1] then specs else { specs }) do
	local chan = {}
	for k, v in spec.fixed or {} do chan[k] = table.clone(v) for i = 1, 6 do chan[k][i] = chan[k][i] or 0 end end
	local vars = {}
	for i, name in spec.solve do
		local bone, ch = string.match(name, "^(%w+)%.(%w+)$")
		chan[bone] = chan[bone] or { 0, 0, 0, 0, 0, 0 }
		local x0 = (spec.start and spec.start[i]) or chan[bone][CH[ch]]
		chan[bone][CH[ch]] = x0
		vars[i] = { bone = bone, ch = CH[ch], x0 = x0, name = name }
	end
	local function err()
		local w = world(chan)
		local e = 0
		for _, g in spec.goals do
			local s = sheet.sockets[g.socket]
			local cf = if s then w[s.bone] * s.offset else w[sheet.index[g.socket]]
			if g.at then
				local target = V(g.at)
				if g.rel then
					local rs = sheet.sockets[g.rel]
					local rc = if rs then w[rs.bone] * rs.offset else w[sheet.index[g.rel]]
					target = (rc * CFrame.new(target)).Position
				end
				e += (cf.Position - target).Magnitude ^ 2 * (g.w or 1)
			end
			if g.dir then
				local d = cf:VectorToWorldSpace(V(g.axis or { 0, 0, -1 }))
				e += (d - V(g.dir).Unit).Magnitude ^ 2 * (g.w or 1)
			end
		end
		for _, v in vars do e += ((chan[v.bone][v.ch] - v.x0) * (spec.keep or 0.002)) ^ 2 end
		return e
	end
	local best = err()
	local step = 20
	while step > 0.2 do
		local better = false
		for _, v in vars do
			for _, dir in { 1, -1 } do
				local old = chan[v.bone][v.ch]
				chan[v.bone][v.ch] = old + dir * step * (if v.ch > 3 then 0.02 else 1)
				local e = err()
				if e < best - 1e-9 then best = e better = true else chan[v.bone][v.ch] = old end
			end
		end
		if not better then step *= 0.6 end
	end
	local parts = {}
	for _, v in vars do table.insert(parts, `{v.name}={math.floor(chan[v.bone][v.ch] * 10 + 0.5) / 10}`) end
	if spec.bake then
		local seen = {}
		for _, v in vars do
			if not seen[v.bone] then
				seen[v.bone] = true
				local c = chan[v.bone]
				local cf = sheet.rest[sheet.index[v.bone]] * CFrame.fromEulerAnglesYXZ(math.rad(c[1]), math.rad(c[2]), math.rad(c[3]))
				local rx, ry, rz = cf:ToEulerAnglesYXZ()
				print(`   bake {v.bone} = \{ {math.floor(math.deg(rx) * 10 + 0.5) / 10}, {math.floor(math.deg(ry) * 10 + 0.5) / 10}, {math.floor(math.deg(rz) * 10 + 0.5) / 10} \}`)
			end
		end
	end
	print(`{spec.name or ""}  err {math.floor(best * 1000) / 1000}  ` .. table.concat(parts, " "))
end
