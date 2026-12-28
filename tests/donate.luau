--!nocheck
-- Donations on the test machine, with a pretend Roblox that sells the products and confirms the payments.
-- The right window opens for every amount, a wish of several windows stops when one is closed, a payment counts once and
-- only when Roblox has confirmed it, and nobody gets anything for it in the game. Then the same with the real screen.
-- Usage: tools/bin/lune run tests/donate [money | page]
local process = require("@lune/process")
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local market = Harness.market
local only = process.args[1]
local check, done = Harness.checks(if only then `donate {only}` else "donate")

local OWNER = 101
local stores = {}

-- a product for each of these amounts, as they lie in Creator Hub. Its number is 7000 + the amount
local function products(list)
	local out = {}
	for i = 1, 26 do
		table.insert(out, { ProductId = 500 + i, Name = "Shop item " .. i, PriceInRobux = 49 }) -- the shop has its own ones
	end
	for _, n in list do
		table.insert(out, { ProductId = 7000 + n, Name = "Donation " .. n, PriceInRobux = n })
	end
	return out
end
local SEVEN = { 5, 10, 20, 30, 50, 80, 100 }
local ALL = { 5, 6, 7, 8, 9, 10, 11, 12, 13, 14 }
for _, step in { 10, 100, 1000 } do
	for i = if step == 10 then 2 else 1, 9 do
		table.insert(ALL, i * step)
	end
end
table.insert(ALL, 10000)

local function server(options)
	options = options or {}
	local sim = Harness.new({
		stores = options.stores or stores, jobId = options.jobId, quiet = true, strict = false, storeLag = 0.2, owner = OWNER,
		flags = { IsStudio = options.studio == true },
	})
	sim.said = {} -- everything the server has told the phones
	table.insert(sim.taps, function(player, name, ...)
		table.insert(sim.said, { player = player, name = name, ... })
	end)
	sim:start("ServerScriptService/Server")
	sim:run(0.5)
	sim.People = sim:need("ServerScriptService/Server/Systems/People")
	return sim
end
local function ask(sim, player, name, ...)
	Sim.signalOf(sim.game:GetService("ReplicatedStorage"):FindFirstChild("Net"):FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
end
local function start(sim, name, id)
	local player = sim:join(name, id)
	sim:run(2)
	ask(sim, player, "Ready")
	local person = sim.People.get(player)
	if person.profile.book == "" then
		ask(sim, player, "ChooseElement", "fire")
		sim:run(1.2)
		ask(sim, player, "ChooseClan", "pennyHares")
		sim:run(1.2)
	end
	return player, person
end
-- what this phone knows by now: every message only brings what is new
local function view(sim, player)
	local out = {}
	for _, one in sim.said do
		if one.player == player and one.name == "State" then
			for key, value in one[1] do
				out[key] = value
			end
			for _, key in one[2] or {} do
				out[key] = nil
			end
		end
	end
	return out
end
local function board(sim, player)
	local out = {}
	for _, one in sim.said do
		if one.player == player and one.name == "Boards" then
			for key, value in one[1] do
				out[key] = value
			end
		end
	end
	return out
end
local function toasts(sim, player)
	local out = {}
	for _, one in sim.said do
		if one.player == player and one.name == "Toast" then
			table.insert(out, one[1])
		end
	end
	return out
end
-- the amounts of all windows opened since the last call
local seen = 0
local function windows()
	local out = {}
	for i = seen + 1, #market.prompts do
		table.insert(out, `{market.prompts[i].player.Name} {market.prompts[i].number - 7000}`)
	end
	seen = #market.prompts
	return table.concat(out, ", ")
end
local function donate(sim, player, amount)
	ask(sim, player, "Donate", amount)
	sim:run(1.2)
	return windows()
end
-- Roblox tells the server that a window has closed
local function closed(sim, player, amount, paid)
	Sim.signalOf(sim.game:GetService("MarketplaceService"), "PromptProductPurchaseFinished"):Fire(player.UserId, 7000 + amount, paid)
	sim:run(2)
	return windows()
end
local function pay(sim, player, number, purchase, spent)
	local answer = { word = "none" }
	sim:spawn(function()
		answer.word = market.receipt({ PlayerId = player.UserId, ProductId = number, PurchaseId = purchase, CurrencySpent = spent }).Name
	end)
	return answer
end
local function saved(id)
	for name, store in stores do
		if string.sub(name, 1, 7) ~= "ordered" and store["User_" .. id] then
			return store["User_" .. id].data
		end
	end
	return nil
end

-- the sums, the windows, the payments and the products, all on the server
local function money()
	-- ───────────── the sums ─────────────
	market.products = products(ALL)
	local live = server()
	local Rules = live:need("ReplicatedStorage/Shared/Rules/Donate")
	local Config = live:need("ReplicatedStorage/Shared/Config")
	for name, amount in { ["Donation 5"] = 5, ["Donation 10000"] = 10000 } do
		check(`"{name}" is a donation`, Rules.named(name) == amount)
	end
	for _, name in { "Donation", "Donation 0", "Donation -5", "Donation 5.5", "Donation 10001", "donation 50", "Donation 50 Robux", " Donation 50", "Starter pack", 50, false, {} } do
		check(`"{tostring(name)}" is none`, Rules.named(name) == nil)
	end
	table.sort(ALL, function(a, b)
		return a > b
	end)
	local wrong, most, small = {}, 0, 0
	for wish = Config.Donate.least, Config.Donate.most do
		local parts, sum = Rules.split(wish, ALL), 0
		for _, n in parts or {} do
			sum += if table.find(ALL, n) then n else 1e9
		end
		if sum ~= wish then
			table.insert(wrong, wish)
		else
			most = math.max(most, #parts)
			small = if wish <= 100 then math.max(small, #parts) else small
		end
	end
	check("37 products pay every number from 5 to 10,000", #ALL == 37 and #wrong == 0, `{#ALL} products, not {table.concat(wrong, " ")}`)
	check("in at most four windows, up to 100 in at most two", most <= 4 and small <= 2, `{most} and {small}`)
	local seven = { 100, 80, 50, 30, 20, 10, 5 }
	local fives = true
	for wish = 5, 270, 5 do
		fives = fives and Rules.split(wish, seven) ~= nil
	end
	check("the seven buttons alone pay every step of 5 up to 270", fives)
	check("and 137 is not one of them, 135 and 140 are close", Rules.split(137, seven) == nil and select(1, Rules.near(137, seven)) == 135 and select(2, Rules.near(137, seven)) == 140)
	check("nothing works without products", Rules.split(50, {}) == nil and Rules.most({}) == 0)
	for _, amount in Config.Donate.amounts do
		check(`the button for {amount} needs one window`, #Rules.split(amount, ALL) == 1 and #Rules.split(amount, seven) == 1)
	end

	-- ───────────── the windows ─────────────
	local amy, a = start(live, "Amy", 1)
	local ben = start(live, "Ben", 2)
	check("the phone knows every amount, biggest first", #view(live, amy).donate == 37 and view(live, amy).donate[1] == 10000 and view(live, amy).donate[37] == 5)
	windows()
	for _, amount in Config.Donate.amounts do
		local got = donate(live, amy, amount)
		check(`{amount} opens one window, for {amount}`, got == `Amy {amount}`, got)
	end
	check("a cancelled window opens nothing else", closed(live, amy, 100, false) == "")
	check("137 begins with 100", donate(live, amy, 137) == "Amy 100")
	check("then 30", closed(live, amy, 100, true) == "Amy 30")
	check("then 7", closed(live, amy, 30, true) == "Amy 7")
	check("then it is over", closed(live, amy, 7, true) == "")
	check("a window that closes twice opens nothing", closed(live, amy, 7, true) == "" and closed(live, amy, 100, true) == "")
	donate(live, amy, 137)
	check("closing the first of three stops the rest", closed(live, amy, 100, false) == "" and closed(live, amy, 100, true) == "")
	donate(live, amy, 137)
	check("the answer to another window does not count", closed(live, amy, 50, true) == "")
	check("nor the answer of another player", closed(live, ben, 100, true) == "")
	check("a new wish takes the place of the old one", donate(live, amy, 20) == "Amy 20" and closed(live, amy, 100, true) == "")
	donate(live, amy, 137)
	Sim.signalOf(live.game:GetService("MarketplaceService"), "PromptProductPurchaseFinished"):Fire(1, 7100, true)
	live:run(0.5) -- between the first and the second window
	live:leave(amy)
	live:run(3)
	check("whoever leaves gets no window any more", windows() == "", windows())
	amy, a = start(live, "Amy", 1)
	check("and none when they are back", windows() == "" and closed(live, amy, 100, true) == "")
	for _, odd in { 4, 0, -50, 10001, 50.5, 0 / 0, 1 / 0, "50", "", true, {}, { 50 } } do
		local got = donate(live, amy, odd)
		check(`no window for {tostring(odd)}`, got == "", got)
	end
	check("nor for nothing", donate(live, amy, nil) == "")
	for _ = 1, 50 do
		ask(live, ben, "Donate", 50)
	end
	live:run(0.5)
	check("fifty presses at once open two at most", select(2, string.gsub(windows(), "Ben", "")) <= 2)

	-- ───────────── what Roblox confirms ─────────────
	local function goods(p) -- everything in the save except what the clock and the payment itself change
		local out = {}
		for key, value in p do
			if key == "stats" then
				for name, n in value do
					out["stats." .. name] = if name == "played" or name == "donated" or name == "spent" then nil else tostring(n)
				end
			elseif key ~= "receipts" and key ~= "farm" and key ~= "lastSeen" then
				local function flat(name, thing)
					if type(thing) == "table" then
						for k, v in thing do
							flat(name .. "." .. tostring(k), v)
						end
					else
						out[name] = tostring(thing)
					end
				end
				flat(key, value)
			end
		end
		return out
	end
	local function difference(before, after)
		local out = {}
		for key, value in before do
			if after[key] ~= value then
				table.insert(out, `{key} {value} -> {after[key]}`)
			end
		end
		for key in after do
			if before[key] == nil then
				table.insert(out, "new " .. key)
			end
		end
		return table.concat(out, ", ")
	end
	local before, power = goods(a.profile), a.stats.power
	closed(live, amy, 50, true)
	check("a phone that says it has paid gives nothing", (a.profile.stats.donated or 0) == 0)
	local first = pay(live, amy, 7050, "d1", 50)
	live:run(3)
	check("the payment is granted", first.word == "PurchaseGranted", first.word)
	check("50 Robux are counted, and as money spent too", a.profile.stats.donated == 50 and a.profile.stats.spent == 50)
	check("they are in the store, together with the receipt", saved(1).stats.donated == 50 and saved(1).receipts.d1 ~= nil)
	check("nobody gets anything for it", difference(before, goods(a.profile)) == "" and a.stats.power == power, difference(before, goods(a.profile)))
	check("the phone knows the new sum", view(live, amy).stats.donated == 50)
	check("a thank you", table.find(toasts(live, amy), "Thank you for 50 Robux!") ~= nil, table.concat(toasts(live, amy), " | "))
	check("but only for the one who gave", table.find(toasts(live, ben), "Thank you for 50 Robux!") == nil)
	for _, who in { amy, ben } do
		local top = board(live, who).donated[1]
		check(`the board shows it at once to {who.Name}`, top ~= nil and top.name == "Amy" and top.value == 50 and top.rank == 1)
	end
	check("Amy is first, Ben has not donated yet", board(live, amy).mine.donated.rank == 1 and board(live, ben).mine.donated.rank == nil)
	local again = pay(live, amy, 7050, "d1", 50)
	live:run(3)
	check("the same payment counts once", again.word == "PurchaseGranted" and a.profile.stats.donated == 50, a.profile.stats.donated)

	live.storeDown = true
	local dark = pay(live, amy, 7030, "d2", 30)
	live:run(20)
	check("not granted while it cannot be saved", dark.word == "NotProcessedYet", dark.word)
	live.storeDown = false
	local light = pay(live, amy, 7030, "d2", 30)
	live:run(3)
	check("granted once it is saved, and counted once", light.word == "PurchaseGranted" and a.profile.stats.donated == 80 and saved(1).stats.donated == 80, a.profile.stats.donated)
	pay(live, amy, 7007, "d3", 7)
	live:leave(amy)
	live:run(8)
	check("paid and gone: sum and receipt are saved together, or neither", (saved(1).receipts.d3 ~= nil) == (saved(1).stats.donated == 87), saved(1).stats.donated)
	amy, a = start(live, "Amy", 1)
	pay(live, amy, 7007, "d3", 7) -- Roblox asks again until it hears "granted"
	live:run(3)
	check("nothing is lost or counted twice after coming back", a.profile.stats.donated == 87 and saved(1).stats.donated == 87, a.profile.stats.donated)

	local plus = pay(live, ben, 7100, "e1", 80)
	live:run(2)
	local b = live.People.get(ben)
	check("a member who pays 80 for 100 is counted with 100", plus.word == "PurchaseGranted" and b.profile.stats.donated == 100, b.profile.stats.donated)
	pay(live, ben, 7100, "e2", 40)
	live:run(2)
	check("who pays 40 for 100 is counted with 40", b.profile.stats.donated == 140, b.profile.stats.donated)
	check("Ben is first now", board(live, amy).donated[1].name == "Ben" and board(live, amy).donated[2].name == "Amy" and board(live, amy).mine.donated.rank == 2)
	for what, purchase in { ["no Robux"] = { 7050, "x1", 0 }, ["odd Robux"] = { 7050, "x2", 0 / 0 }, ["no number"] = { nil, "x3", 50 }, ["no receipt"] = { 7050, nil, 50 }, ["an unknown product"] = { 999, "x5", 50 } } do
		local answer = pay(live, ben, purchase[1], purchase[2], purchase[3])
		live:run(2)
		check(`a payment with {what} is not granted`, answer.word == "NotProcessedYet" and b.profile.stats.donated == 140, answer.word)
	end
	b.profile.stats.tested = 1
	pay(live, ben, 7010, "e3", 10)
	live:run(2)
	check("the test tab does not take a donator off the board", board(live, amy).donated[1].name == "Ben" and board(live, amy).donated[1].value == 150)
	local boss, o = start(live, "Owner", OWNER)
	pay(live, boss, 7005, "o1", 5)
	live:run(2)
	ask(live, boss, "Cheat", "fresh")
	live:run(2)
	check("a new start keeps what was donated", o.profile.stats.donated == 5 and o.profile.book == "", tostring(o.profile.stats.donated))

	-- the next server reads the board from the store
	live:leave(amy)
	live:leave(ben)
	live:run(8)
	local later = server({ jobId = "server-2" })
	local cat = start(later, "Cat", 3)
	later:run(3)
	local top = board(later, cat).donated
	check("another server shows the same donators", #top >= 2 and top[1].id == 2 and top[1].value == 150 and top[2].id == 1 and top[2].value == 87, #top)

	-- ───────────── products come, change and stay away ─────────────
	market.products = nil
	local bare = server({ jobId = "server-3", stores = {} })
	local dan = start(bare, "Dan", 4)
	local owner = start(bare, "Owner", OWNER)
	check("Roblox does not answer: no button", view(bare, dan).donate == nil)
	check("only the owner sees it, with nothing to pay", view(bare, owner).donate ~= nil and #view(bare, owner).donate == 0)
	check("and no window", donate(bare, dan, 50) == "" and donate(bare, owner, 50) == "")
	market.products = products({ 5, 50 })
	table.insert(market.products, { ProductId = 1, Name = "Donation 20", PriceInRobux = 25 }) -- somebody typed the wrong price
	table.insert(market.products, { ProductId = 2, Name = "Donation 30", PriceInRobux = 0 })
	table.insert(market.products, { ProductId = 3, Name = "Donation 80" })
	table.insert(market.products, { ProductId = 4, Name = "Big Donation 100", PriceInRobux = 100 })
	bare:run(Config.Donate.look + 2)
	check("the button comes by itself when the products are there", table.concat(view(bare, dan).donate or {}, " ") == "50 5", table.concat(view(bare, dan).donate or {}, " "))
	check("and works at once", donate(bare, dan, 55) == "Dan 50" and closed(bare, dan, 50, true) == "Dan 5")
	local no = donate(bare, dan, 20)
	check("20 is paid with 5 + 5 + 5 + 5, the product with the wrong price is left alone", no == "Dan 5", no)
	check("what does not work is said", donate(bare, dan, 137) == "" and table.find(toasts(bare, dan), "This amount does not work. Try another one") ~= nil)
	market.products = nil
	bare:run(Config.Donate.look + 2)
	check("Roblox stops answering: what we know stays", #view(bare, dan).donate == 2 and donate(bare, dan, 50) == "Dan 50")
	market.products = products({ 5 })
	bare:run(Config.Donate.look + 2)
	check("a product that was taken away goes", #view(bare, dan).donate == 1)
	local old = pay(bare, dan, 7050, "f1", 50)
	bare:run(2)
	check("a payment for a product nobody knows waits", old.word == "NotProcessedYet")
	table.insert(market.products, { ProductId = 7060, Name = "Donation 60", PriceInRobux = 60 })
	local new = pay(bare, dan, 7060, "f2", 60)
	bare:run(2)
	check("one that is newer than our list counts by its name", new.word == "PurchaseGranted" and bare.People.get(dan).profile.stats.donated == 60)

	-- the switch for a running game
	bare:spawn(function()
		bare:need("ServerScriptService/Server/Systems/Flags").set("donate", false)
	end)
	bare:run(1)
	bare:need("ServerScriptService/Server/Systems/View").push(bare.People.get(dan))
	bare:run(1)
	check("switched off: no button and no window", view(bare, dan).donate == nil and donate(bare, dan, 5) == "")
	local paid = pay(bare, dan, 7005, "f3", 5)
	bare:run(2)
	check("but what is paid still counts", paid.word == "PurchaseGranted" and bare.People.get(dan).profile.stats.donated == 65)

	-- Studio pretends to pay, and may say 0 Robux
	market.products = products(SEVEN)
	local studio = server({ jobId = "server-4", studio = true, stores = {} })
	local eve, e = start(studio, "Eve", 5)
	local pretend = pay(studio, eve, 7020, "g1", 0)
	studio:run(2)
	check("a pretended payment in Studio counts with its price", pretend.word == "PurchaseGranted" and e.profile.stats.donated == 20, tostring(e.profile.stats.donated))

	for name, sim in { live = live, later = later, bare = bare, studio = studio } do
		for _, why in sim.errors do
			local text = tostring(why)
			check(`no errors ({name})`, string.find(text, "save failed") ~= nil or string.find(text, "somebody paid") ~= nil or string.find(text, "nobody can donate with it") ~= nil, string.sub(text, 1, 300))
		end
	end
end

-- the same with a real screen
local function page()
	local function screen(list, id)
		market.products = list
		local sim = server({ jobId = "server-5", stores = {} })
		local player = sim:join("Fay", id)
		sim:run(0.5)
		local get = Harness.client(sim, player)
		local Actions = get("Actions")
		Actions.chooseElement("fire")
		sim:run(1.2)
		Actions.chooseClan("pennyHares")
		sim:run(1.2)
		sim.People.get(player).profile.settings.tutorial = "done"
		sim:need("ServerScriptService/Server/Systems/View").push(sim.People.get(player))
		sim:need("StarterPlayer/StarterPlayerScripts/Client/Library").stop() -- the show of the new book
		sim:run(0.5)
		local UI = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI")
		local function find(name, class)
			for _, item in player:FindFirstChild("PlayerGui"):GetDescendants() do
				if item.Name == name and item:IsA(class or "TextButton") then
					return item
				end
			end
			return nil
		end
		-- presses the button with these words on it
		local function press(words)
			for _, item in player:FindFirstChild("PlayerGui"):GetDescendants() do
				if item.Name == "Words" and item:IsA("TextLabel") and item.Text == words and item:FindFirstAncestorOfClass("TextButton") then
					Sim.signalOf(item:FindFirstAncestorOfClass("TextButton"), "Activated"):Fire()
					sim:run(1.2)
					return windows()
				end
			end
			return `no button {words}`
		end
		return sim, player, UI, find, press
	end
	local ROBUX = utf8.char(0xE002) -- Roblox's own sign
	local sim, fay, UI, find, press = screen(products(ALL), 6)
	local stamp = find("TownDonate", "GuiObject")
	check("the donate button is on the screen in the town", stamp ~= nil and stamp.Visible)
	UI.visit("donate")
	sim:run(1)
	windows()
	for _, amount in SEVEN do
		local got = press(ROBUX .. amount)
		check(`the button {amount} opens the window for {amount}`, got == `Fay {amount}`, got)
		closed(sim, fay, amount, false)
	end
	local box = find("Amount", "TextBox")
	local function type_(text)
		box.Text = text
		box:GetPropertyChangedSignal("Text"):Fire()
		box:GetPropertyChangedSignal("Text"):Fire() -- the box writes the clean number itself, which Roblox reports as well
		sim:run(0.2)
		return find("Line", "TextLabel").Text
	end
	for text, line in {
		["137"] = "Roblox asks you 3 times: 100 + 30 + 7", ["50"] = "Roblox asks you before you pay", ["3"] = "5 Robux is the least",
		["99999"] = "10,000 Robux is the most", [""] = "Any number from 5 to 10,000", ["4x2 Robux"] = "Roblox asks you 2 times: 30 + 12",
	} do
		local got = type_(text)
		check(`typing "{text}" says "{line}"`, got == line, got)
	end
	type_("137")
	local got = press("Donate")
	check("the gold button asks for the typed number", got == "Fay 100", got)
	check("and goes on with the rest", closed(sim, fay, 100, true) == "Fay 30")
	closed(sim, fay, 30, false)
	type_("3")
	check("no window for a number that does not work", press("Donate") == "")
	pay(sim, fay, 7100, "h1", 100)
	sim:run(3)
	check("the page thanks and shows the sum", find("Given", "TextLabel").Text == `You have donated {ROBUX}100`, find("Given", "TextLabel").Text)
	check("and the place", find("Place", "TextLabel").Text == "Number 1 of the donators", find("Place", "TextLabel").Text)
	press("Top donators")
	sim:run(1)
	check("from there to the board of donators", find("Given", "TextLabel") == nil and UI.isOpen())

	local plain, gus, UI2, find2 = screen(nil, 7)
	local hidden = find2("TownDonate", "GuiObject")
	check("without products there is no donate button", hidden == nil or not hidden.Visible)
	UI2.visit("donate") -- the jar at the leaderboard still leads to the page
	plain:run(1)
	check("and the page says that it is not open yet", find2("Amount", "TextBox") == nil and find2("Line", "TextLabel") ~= nil and string.find(find2("Line", "TextLabel").Text, "open soon") ~= nil)
	for name, one in { screen = sim, plain = plain } do
		check(`no errors on the {name}`, #one.errors == 0, string.sub(tostring(one.errors[1]), 1, 300))
	end
end

if only ~= "page" then
	money()
end
if only ~= "money" then
	page()
end
done()
