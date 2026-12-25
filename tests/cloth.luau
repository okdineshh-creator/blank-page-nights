--!nocheck
-- Cloth (Kit/Cloth) on the cape every player wears: it moves the same on a slow and on a fast screen, stays calm after a long
-- evening, keeps its length, stays out of the body, has no gaps, and survives blinks, late pictures and turns on the spot.
-- Usage: tools/bin/lune run tests/cloth
local roblox = require("@lune/roblox")
local Harness = require("./harness")
local check, done = Harness.checks("cloth")
local Course = require("../tools/lune/course")(roblox)
local V3, CF = roblox.Vector3, roblox.CFrame

local sim = Harness.server()
local Standin = sim:need("ReplicatedStorage/Shared/Kit/Standin")
local Pose = sim:need("ReplicatedStorage/Shared/Kit/Pose")

local sheets = {}
local function sheetOf(rank, fine)
	local key = rank .. " " .. fine
	sheets[key] = sheets[key] or Standin(roblox.Color3.new(1, 0, 0), { clan = "saltHerons", rank = rank, fine = fine })
	return sheets[key]
end

-- runs the course and calls each(t, pose) after every picture
local function run(o, each)
	local sheet = sheetOf(o.rank or 6, o.fine or 3)
	local pose = Pose.new(sheet)
	pose.life = nil
	for _, state in pose.cloths do
		state.clock, state.phase = o.clock or 0, (o.clock or 0) * 3
	end
	if o.still then
		pose.wind = V3.zero
	end
	local t, clip = o.from or 0, ""
	local n = 0
	while t < (o.to or Course.long) do
		n += 1
		local dt = if type(o.fps) == "function" then o.fps(n) else 1 / o.fps
		t += dt
		local at = Course.at(if o.steps then math.floor(t * 240) / 240 else t)
		if at.clip ~= clip then
			clip = at.clip
			pose:play(clip)
		end
		pose:update(at.cf, dt)
		each(t, pose, dt, at)
	end
	return pose
end
local function hem(pose) -- the lower end of the middle rope, seen from the body
	local def, state = pose.sheet.cloths[1], pose.cloths[1]
	return pose.root:PointToObjectSpace(state.at[(def.ropes // 2 + 1) * def.knots])
end

-- 1. the same on every screen
local tracks = {}
for _, fps in { 30, 60, 144 } do
	local list = {}
	run({ fps = fps, still = true }, function(t, pose)
		list[math.floor(t * 10 + 0.5)] = hem(pose)
	end)
	tracks[fps] = list
end
local function apart(a, b)
	local most, sum, n = 0, 0, 0
	for i, p in tracks[a] do
		local q = tracks[b][i]
		if q then
			local d = (p - q).Magnitude
			most, sum, n = math.max(most, d), sum + d, n + 1
		end
	end
	return sum / n, most
end
local mean, worst = apart(60, 144)
check("60 and 144 pictures a second show the same cape", mean < 0.25 and worst < 1.4, string.format("%.2f studs apart, at most %.2f", mean, worst))
mean, worst = apart(30, 60)
check("30 and 60 pictures a second show the same cape", mean < 0.25 and worst < 1.4, string.format("%.2f studs apart, at most %.2f", mean, worst))

-- 2. calm: in a steady run nothing jerks from picture to picture, at the start and after hours
local function tremble(clock, fps)
	local a, b, c, before
	local sum, n, most = 0, 0, 0
	run({ fps = fps, clock = clock, from = 4.7, to = 5.44 }, function(t, pose)
		a, b, c = b, c, hem(pose)
		if a then
			local push = (a + c - b * 2) * (fps / 60) ^ 2 -- how its speed changes
			if before and t > 5.0 then
				local jerk = (push - before).Magnitude * fps / 60
				sum, n, most = sum + jerk, n + 1, math.max(most, jerk)
			end
			before = push
		end
	end)
	return sum / n, most
end
local early, earlyMost = tremble(0, 60)
local late, lateMost = tremble(7200, 60)
check("a cape does not tremble in a run", early < 0.006 and earlyMost < 0.02, string.format("%.4f, at most %.4f", early, earlyMost))
check("nor after two hours of play", late < 0.006 and lateMost < 0.02, string.format("%.4f, at most %.4f", late, lateMost))
do -- pictures that come now sooner, now later, of a body that moves in whole steps of 1/240 s: beside the same run in even pictures
	local even = {}
	run({ fps = 240, from = 4.7, to = 5.44 }, function(t, pose)
		even[math.floor(t * 240 + 0.5)] = hem(pose)
	end)
	local far, jump, last = 0, 0, nil
	run({ fps = function(n)
		return if n % 5 == 0 then 1 / 38 elseif n % 3 == 0 then 1 / 90 else 1 / 60
	end, steps = true, from = 4.7, to = 5.4 }, function(t, pose)
		local f = t * 240
		local i = math.floor(f)
		local off = hem(pose) - even[i]:Lerp(even[i + 1], f - i)
		far = math.max(far, off.Magnitude)
		if last and t > 5 then
			jump = math.max(jump, (off - last).Magnitude)
		end
		last = off
	end)
	check("nor when pictures come unevenly", far < 0.5 and jump < 0.08, string.format("at most %.3f studs from its smooth way, %.3f more or less from one picture to the next", far, jump))
end

-- 3. shape: length, body, gaps
local long, inside, deepest, broken, ground = 0, 0, 0, 0, 0
local gaps = {} -- picture by picture: the widest gap between two neighbours
local pictures = 0
local below, over = 0, 0 -- pieces of the upper cloths that lie on another one, and how many of them that one shows through
run({ fps = 60 }, function(t, pose, _, at)
	pictures += 1
	gaps[pictures] = 0
	local sheet = pose.sheet
	for i, def in sheet.cloths do
		local state = pose.cloths[i]
		local n = 0
		for k = 1, def.ropes do
			local above = state.hang[k]
			for _ = 1, def.knots do
				n += 1
				long = math.max(long, (state.at[n] - above).Magnitude / def.step)
				above = state.at[n]
			end
		end
	end
	local cape = sheet.cloths[1]
	local world = pose.world
	if pictures % 12 == 0 then
		for _, def in sheet.cloths do
			local low = sheet.cloths[def.over]
			for _, index in if low then def.cells else {} do
				for _, other in low.cells do
					local q = world[other]:PointToObjectSpace(world[index].Position)
					if math.abs(q.X) < low.piece[1] / 2 and math.abs(q.Y) < low.step * low.knots / low.rows / 2 and math.abs(q.Z) < 0.35 then
						over += 1
						below += if q.Z < 0.03 then 1 else 0
					end
				end
			end
		end
	end
	local chest = pose:bone("Chest")
	for r = 1, cape.rows do
		for i = 1, cape.cols do
			local cf = world[cape.cells[(r - 1) * cape.cols + i]]
			if cf.Position ~= cf.Position then
				broken += 1
			end
			ground = math.min(ground, cf.Position.Y - at.cf.Position.Y)
			if i < cape.cols then -- pieces that share a seam meet there
				local next = world[cape.cells[(r - 1) * cape.cols + i + 1]]
				local wide = (cape.piece[r] + cape.piece[r + 1]) / 4
				gaps[pictures] = math.max(gaps[pictures], (next * V3.new(-wide, 0, 0) - cf * V3.new(wide, 0, 0)):Dot((cf.XVector + next.XVector).Unit))
			end
			-- nothing of the cloth in the trunk or the limbs
			local p = chest:PointToObjectSpace(cf.Position)
			if math.abs(p.X) < 1 and math.abs(p.Y) < 0.8 and p.Z < 0.5 then
				inside += 1
			end
			for _, name in { "LegL", "LegR", "ShinL", "ShinR" } do
				local q = pose:bone(name):PointToObjectSpace(cf.Position)
				if math.abs(q.X) < 0.5 and math.abs(q.Y) < 0.6 and math.abs(q.Z) < 0.5 then
					deepest += 1
				end
			end
		end
	end
end)
check("no numbers are lost", broken == 0, broken)
check("no cape shows through the one above it", over > 1000 and below / over < 0.015, string.format("%d of %d pieces", below, over))
check("the cloth keeps its length", long < 1.03, string.format("%.3f", long))
check("nothing of it goes through the trunk", inside == 0, inside)
local share = deepest / pictures / (sheetOf(6, 3).cloths[1].rows * sheetOf(6, 3).cloths[1].cols)
check("nor through the legs", share < 0.0004, string.format("%d pieces in %d pictures", deepest, pictures))
check("the hem stays above the ground", ground > -0.1, string.format("%.2f", ground))
table.sort(gaps)
local usual, nearly = gaps[#gaps // 2], gaps[math.floor(#gaps * 0.97)]
check("neighbouring pieces meet", usual < 0.015 and nearly < 0.1 and gaps[#gaps] < 0.3, string.format("the widest gap is %.3f studs in half of the pictures, %.3f in 97 of 100, %.3f in the wildest", usual, nearly, gaps[#gaps]))

-- 4. what no body can do
do
	local sheet = sheetOf(1, 3)
	local pose = Pose.new(sheet)
	pose:play("idle")
	local cf = CF.new()
	for _ = 1, 60 do
		pose:update(cf, 1 / 60)
	end
	local before = hem(pose)
	cf = CF.new(0, 0, -9)
	pose:update(cf, 1 / 60)
	check("a blink of 9 studs takes the cape along", (hem(pose) - before).Magnitude < 2.4, string.format("%.2f", (hem(pose) - before).Magnitude))
	cf = CF.new(300, 0, 0)
	pose:update(cf, 1 / 60)
	check("and so does a trip across the map", (hem(pose) - before).Magnitude < 1.2, string.format("%.2f", (hem(pose) - before).Magnitude))
	pose:update(cf, 0.8)
	for _ = 1, 90 do
		pose:update(cf, 1 / 60)
	end
	check("a picture that comes 0.8 s late breaks nothing", (hem(pose) - before).Magnitude < 1, string.format("%.2f", (hem(pose) - before).Magnitude))
	local most = 0
	pose:update(cf * CF.Angles(0, math.pi, 0), 1 / 60) -- round in one picture
	for _ = 1, 30 do
		pose:update(cf * CF.Angles(0, math.pi, 0), 1 / 60)
		most = math.min(most, hem(pose).Z)
	end
	check("a turn in one picture leaves it behind the back", most > -0.2, string.format("%.2f", most))
end

-- 5. every size of it, and how much it is
for _, row in { { 1, 3 }, { 10, 3 }, { 1, 2 }, { 10, 2 }, { 1, 1 }, { 10, 1 } } do
	local pose = run({ fps = 30, rank = row[1], fine = row[2], to = 6.2 }, function() end)
	local pieces = 0
	for _, shape in pose.sheet.shapes do
		if pose.sheet.laid[shape.bone] then
			pieces += 1
		end
	end
	local most = ({ 90, 260, 560 })[row[2]]
	check(string.format("rank %d, %s", row[1], ({ "far away", "nearby", "yourself" })[row[2]]), pieces <= most and hem(pose) == hem(pose), `{pieces} pieces`)
end

-- 9. avatars of other shapes: slim ones, small ones, a head that sits deep between the shoulders. The face stays free at every rank
local Bodies = require("../tools/lune/bodies")(sim.env, sim:need("ReplicatedStorage/Shared/Kit"))
local robe = sim:need("ReplicatedStorage/Shared/Looks/Robes/robe")
for _, name in Bodies.order do
	local body = Bodies.list[name]
	local front, low, high = -9, -9, -9
	for rank = 1, 10 do
		for fine = 1, 3 do
			local s, own = Bodies.figure(`{name} {rank} {fine}`, body)
			robe(s, { clan = "saltHerons", rank = rank, fine = fine, body = body })
			local before, behind = Bodies.cover(s:finish(), body, own)
			front = math.max(front, before)
			if rank >= 6 then
				high = math.max(high, behind)
			else
				low = math.max(low, behind)
			end
		end
	end
	local told = string.format("in front %.2f of the head, behind %.2f, tall collars %.2f", front, low, high)
	print(`{name}: {told}`)
	check(`{name}: nothing of the robe covers the face`, front < 0.4 and low < 0.62 and high < 0.9, told)
end
done()
