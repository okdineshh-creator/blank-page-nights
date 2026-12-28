--!strict
-- Opens the book at the right page and keeps track of where the player is. The forge is no page but a place of its own.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Developer = require(Shared:WaitForChild("Developer"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Signal = require(Shared:WaitForChild("Util"):WaitForChild("Signal"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Ready = require(Parts.Ready)
local Spread = require(Parts.Spread)
local Forge = require(script.Parent.Forge)

local Menu = { changed = Signal.new() } -- fires with true when the book opens and false when it closes

-- every chapter of the book has a colour of its own, on its tab and on its pages
local MAGIC = Content.element
local TABS: { Spread.Tab } = {
	{ id = "home", word = "You", icon = "you", color = MAGIC.storm.main },
	{ id = "map", word = "Map", icon = "map", color = MAGIC.air.main },
	{ id = "loot", word = "Market", icon = "chest", color = MAGIC.fire.main },
	{ id = "book", word = "Book", icon = "book", color = MAGIC.paper.deep },
	{ id = "team", word = "Team", icon = "beast", color = MAGIC.water.main },
	{ id = "shop", word = "Shop", icon = "crown", color = MAGIC.glass.main },
	{ id = "more", word = "More", icon = "settings", color = MAGIC.earth.main },
}
-- which file draws a page, which tab it belongs to, and the page a tab opens
local PAGES: { [string]: { file: string, tab: string } } = {
	home = { file = "Home", tab = "home" }, rebirth = { file = "Rebirth", tab = "home" }, welcome = { file = "Welcome", tab = "home" },
	map = { file = "Map", tab = "map" },
	loot = { file = "Sell", tab = "loot" }, enhance = { file = "Enhance", tab = "loot" }, forge = { file = "", tab = "loot" }, pages = { file = "ForgeBook", tab = "loot" }, power = { file = "Upgrades", tab = "loot" },
	book = { file = "Grimoire", tab = "book" }, skills = { file = "Spells", tab = "book" }, altar = { file = "Altar", tab = "book" }, library = { file = "Vessel", tab = "book" },
	chances = { file = "Chances", tab = "book" },
	beasts = { file = "Beasts", tab = "team" }, train = { file = "Train", tab = "team" }, allies = { file = "Allies", tab = "team" },
	shop = { file = "Shop", tab = "shop" },
	settings = { file = "Settings", tab = "more" }, boards = { file = "Boards", tab = "more" }, collection = { file = "Collection", tab = "more" }, gifts = { file = "Gifts", tab = "more" }, -- gifts: only for the owner
	donate = { file = "Donate", tab = "more" },
}
local FIRST = { home = "home", map = "map", loot = "loot", book = "book", team = "beasts", shop = "shop", more = "boards" }
local ORDER = { "home", "rebirth", "map", "loot", "enhance", "power", "forge", "pages", "book", "skills", "altar", "library", "chances", "beasts", "train", "allies", "shop", "boards", "donate", "collection", "settings", "gifts" }

local spread: Spread.Spread? = nil
local letGo: { () -> () } = {} -- gives the controller back when the book closes
local clean = Clean.new()
local current: string? = nil
local detail: any = nil

local function release()
	for _, fn in letGo do
		fn()
	end
	letGo = {}
end

-- the chapters of the book. The shop only when it has something to sell
local function chapters(): { Spread.Tab }
	local list = {}
	for _, tab in TABS do
		if tab.id ~= "shop" or Ready.shop(Link.State and Link.State.view) then
			table.insert(list, tab)
		end
	end
	return list
end
-- the chapter of a page. The long list of chances belongs to the page that opened it
local function tabOf(name: string?, more: any?): string
	local from = if name == "chances" and type(more) == "string" then PAGES[more] else nil
	local page = from or PAGES[name or ""]
	return if page then page.tab else ""
end

-- the chapter before or after the open one
local function step(api: any, by: number)
	local open, list = tabOf(current, detail), chapters()
	for i, tab in list do
		if tab.id == open then
			Menu.open(api, (FIRST :: any)[list[(i - 1 + by) % #list + 1].id])
			return
		end
	end
end

local function marks()
	if not spread then
		return
	end
	local r = Ready.of(Link.State and Link.State.view)
	spread:mark("home", r.rebirth == true)
	spread:mark("loot", r.forge or r.power or false)
	spread:mark("book", r.book or r.skills or r.library or false)
	spread:mark("team", r.allies or r.beasts or false)
end

local function draw(api: any)
	clean:clean()
	local page = PAGES[current :: string]
	local module = script.Parent:FindFirstChild(page.file)
	if not module or not spread then
		warn(`UI: there is no page called {page.file} yet`)
		return
	end
	local ok, problem = pcall(function()
		(require :: any)(module).build(spread, clean, api, detail)
	end)
	if not ok then
		warn(`UI: {page.file} could not be drawn: {problem}`)
	end
	if Link.State then
		clean:add(Link.State.on("*", marks))
	end
	marks()
end

function Menu.isOpen(): boolean
	return spread ~= nil or Forge.isOpen()
end
function Menu.current(): string?
	return current
end

-- puts the book away without telling anybody. True when it was open
local function shut(): boolean
	local s = spread
	Menu.last, Menu.lastAt = current, os.clock()
	spread, current, detail = nil, nil, nil
	release()
	clean:clean()
	if s then
		s:close()
	end
	return s ~= nil
end

-- a show begins: no page stays in front of it
function Menu.away()
	shut()
	Forge.aside(true)
end

function Menu.close()
	local open = shut()
	if open and Forge.isOpen() then
		Forge.aside(false) -- it waited below the book
	elseif open then
		Menu.changed:fire(false)
	else
		Forge.close(function()
			if not Menu.isOpen() then
				Menu.changed:fire(false)
			end
		end)
	end
end

function Menu.open(api: any, name: string, more: any?)
	local page = PAGES[name]
	if not page or Link.showing() then
		return
	end
	if name == "gifts" and not Developer.is(Players.LocalPlayer) then
		return
	end
	if name == "shop" and not Ready.shop(Link.State and Link.State.view) then
		api.toast("Nothing is for sale yet", "plain")
		return
	end
	if name == "forge" then
		local open = shut()
		if Forge.isOpen() then
			Forge.aside(false)
		else
			Forge.open(api)
			if Forge.isOpen() ~= open then
				Menu.changed:fire(not open)
			end
		end
		return
	end
	detail = more
	local before = current
	current = name
	if not spread then
		local book = Spread.open(chapters(), tabOf(name, more), function(tab)
			Menu.open(api, (FIRST :: any)[tab])
		end, Menu.close)
		spread = book
		letGo = {
			Keys.walk(book.gui),
			Keys.hold(function(by)
				step(api, by)
			end, Menu.close),
		}
		if Forge.isOpen() then
			Forge.aside(true)
		else
			Menu.changed:fire(true)
		end
	elseif before ~= name then
		local back = (table.find(ORDER, before or "") or 0) > (table.find(ORDER, name) or 0)
		spread:turn(tabOf(name, more), back)
	else
		return
	end
	draw(api)
end

-- the screen changed size: build the same page again
function Menu.again(api: any)
	local name, more = current, detail
	Forge.again(api)
	if name and spread then
		clean:clean()
		release()
		spread:close()
		spread = nil
		Menu.open(api, name, more)
	end
end

Menu.pages = PAGES
Menu.compact = function(): boolean
	return Fit.kind == "phone"
end

return Menu
