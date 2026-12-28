--!strict
-- Returning players get their matching book once, even when the beast predates its book.
-- Seed only the simulator. Check what each player sees after two visits to different servers.
local Harness = require("./harness")
local Bot = require("./bot")
local check, done = Harness.checks("returning")
local stores = {}
local function server(job: string)
	return Harness.server({ jobId = job, stores = stores, quiet = true, flags = { IsStudio = false } })
end

local first = server("before")
local Blank = first:need("ServerScriptService/Server/Systems/Blank")
local store = first:store(first:need("ReplicatedStorage/Shared/Config").StoreName)
local cases = {
	{ id = 501, beast = "deadweight", book = "paperweight" },
	{ id = 502, beast = "halfpast", book = "overdue" },
	{ id = 503, beast = "emberhound", book = "" },
}
for _, case in cases do
	local p = Blank.new(first.env.os.time())
	p.book, p.clan, p.forges, p.cleared = "matchbook", "lanternMoths", 3, 2
	p.books.matchbook = { n = 1 }
	p.beast = case.beast
	p.beasts[p.beast] = { star = 1, aspect = "bright", rank = if case.book == "" then "F" else "SS", factor = 1, level = 2 }
	store:SetAsync("User_" .. case.id, { data = p })
end

for visit = 1, 2 do
	local sim = if visit == 1 then first else server("after")
	for _, case in cases do
		local bot = Bot.new(sim, "Returning" .. case.id, case.id)
		sim:run(2)
		local view = bot.view
		check("kept the old book and beast", view.books.matchbook.n == 1 and view.beast == case.beast)
		for _, book in { "paperweight", "overdue" } do
			local owned = view.books[book]
			check(`{case.beast} has the right copy count for {book}`, (if owned then owned.n else 0) == (if case.book == book then 1 else 0))
		end
		sim:leave(bot.player)
		sim:run(2)
	end
	check("no errors on this visit", #sim.errors == 0, sim.errors[1])
end
done()
