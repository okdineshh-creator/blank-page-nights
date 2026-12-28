--!strict
-- Every message between phones and the server. The server creates the remotes from this list,
-- checks every argument against it and limits how often each may be sent.
-- UI never touches remotes: call client/Controllers/Actions and listen to State and RunView.

local Net = {}

Net.Folder = "Net"

-- phone -> server. args: id (short word), ids:min:max (one, or a list of them), text, bool, int:min:max, unit (-1 to 1),
-- add ? if it may be missing
-- rate = how many a second are allowed, burst = how many at once
Net.Requests = {
	Ready = { args = {}, rate = 0.5, burst = 3 },
	ChooseElement = { args = { "id" }, rate = 1, burst = 2 }, -- starter book: fire water air earth
	Opening = { args = {}, rate = 1, burst = 3 }, -- the first short fight. view.opening says that it is still to come
	ChooseClan = { args = { "id" }, rate = 1, burst = 2 },
	EnterLevel = { args = { "int:1:100000" }, rate = 1, burst = 3 }, -- starts a run
	Leave = { args = {}, rate = 1, burst = 3 }, -- ends it and goes home. Safe between two rounds, giving up during a fight
	Cast = { args = { "id", "int:0:65535?" }, rate = 12, burst = 14 }, -- slot, enemy id tapped (or nothing)
	Dodge = { args = {}, rate = 2, burst = 3 },
	SetAuto = { args = { "bool" }, rate = 2, burst = 4 },
	Stay = { args = {}, rate = 0.1, burst = 2 }, -- auto-farm is on and nobody has touched anything for 18 minutes
	JoinRun = { args = { "int:1:9007199254740991" }, rate = 1, burst = 2 }, -- user id
	EquipBook = { args = { "id" }, rate = 3, burst = 5 },
	EquipBeast = { args = { "id" }, rate = 3, burst = 5 },
	EquipAlly = { args = { "int:1:5", "id?" }, rate = 3, burst = 5 }, -- slot, knight id or nothing to clear
	UpgradeBook = { args = {}, rate = 6, burst = 8 },
	Skill = { args = { "id" }, rate = 6, burst = 8 }, -- learns a spell or raises its rank: basic skill1 skill2 burst
	RollBook = { args = { "int:1:10" }, rate = 2, burst = 3 }, -- 1 or 10
	OpenVessel = { args = {}, rate = 1, burst = 2 },
	Rebirth = { args = {}, rate = 0.5, burst = 1 },
	ClaimOffline = { args = {}, rate = 1, burst = 2 },
	Buy = { args = { "id" }, rate = 1, burst = 2 }, -- opens Roblox's own payment window for a shop item
	RedeemCode = { args = { "text" }, rate = 0.1, burst = 5 },
	SetSetting = { args = { "id", "id" }, rate = 4, burst = 10 }, -- name, value as a word
	Cheat = { args = { "id", "id?" }, rate = 5, burst = 10 }, -- Studio only
}

-- server -> phone
Net.Events = {
	"State", -- (patch, gone) changed parts of the View and names of parts that are gone. First one is the whole View
	"Run", -- (list of { name, fields }) everything that happens in a fight, in order. See docs/INTERFACES.md
	"Reveal", -- (result) what the altar or vessel gave. Play the show, the result is already saved
	"Toast", -- (text, tone) small message. tone: good bad plain
	"Boards", -- ({ power = rows?, donated = rows?, time = rows?, mine = { [kind] = { rank?, value, beyond } } }), only what is new. A row is { rank, id, name, value, feat }. Rules/Titles puts feat and value into words
}
-- What others wear are attributes on the Player: Book, BookLevel, Beast, BeastStar, Aspect, Second, Clan, Rank, Power, Area, Level, Vip,
-- and from the gifting menu Title, TitleColor, Cloak, Trim, CapeSign (Systems/Gifts).
-- A Power Party is on while Workspace has the attribute PartyBy (a name); PartyEnds is the server time it stops.
Net.Unreliable = {
	"Snap", -- (buffer) enemy positions, ten times a second
	"Seen", -- (userId, attackId, x, z, face) another player's cast, for looks only
}

Net.Settings = { -- allowed values
	effects = { "auto", "light", "full" },
	flashes = { "on", "off" },
	shake = { "on", "off" },
	music = { "0", "25", "50", "75", "100" },
	sound = { "0", "25", "50", "75", "100" },
	buzz = { "on", "off" },
	guide = { "on", "off" }, -- the gold line on the ground
	tutorial = { "new", "done" }, -- the steps of the first run
	bookAuto = { "on", "off" }, -- the grimoire fights by itself
	beastAuto = { "on", "off" }, -- and so does the beast
	race = { "on", "off" }, -- far ahead of a level nobody waits at a wall, see Rules/Race
	robe = { "on", "off" }, -- the robe and cape over your own clothes
}

-- Other parts of the game bring their own requests: every file in Shared/Requests is a list like the one above.
local more = script.Parent:FindFirstChild("Requests")
for _, module in if more then more:GetChildren() else {} do
	for name, spec in (require :: any)(module) do
		assert(not (Net.Requests :: any)[name], `two requests share the name {name}`);
		(Net.Requests :: any)[name] = spec
	end
end

-- What an enemy is doing, as one byte in the snapshot.
Net.State = { idle = 0, walk = 1, windup = 2, strike = 3, stun = 4, spawn = 5, roar = 6 }

-- Enemy snapshot: 6 byte header (count, sequence, server time in milliseconds), then 9 bytes an enemy.
export type Snap = { seq: number, time: number, list: { { id: number, x: number, z: number, face: number, health: number, state: number } } }

function Net.pack(seq: number, time: number, originX: number, originZ: number, list: { any }): buffer
	local b = buffer.create(6 + #list * 9)
	buffer.writeu8(b, 0, #list)
	buffer.writeu8(b, 1, seq % 256)
	buffer.writeu32(b, 2, math.floor(time * 1000) % 4294967296)
	local o = 6
	for _, e in list do
		buffer.writeu16(b, o, e.id)
		buffer.writei16(b, o + 2, math.clamp(math.floor((e.x - originX) * 40 + 0.5), -32768, 32767))
		buffer.writei16(b, o + 4, math.clamp(math.floor((e.z - originZ) * 40 + 0.5), -32768, 32767))
		buffer.writeu8(b, o + 6, math.floor((e.face % 360) / 360 * 256) % 256)
		buffer.writeu8(b, o + 7, math.clamp(math.ceil(e.hp / e.max * 255), 0, 255))
		buffer.writeu8(b, o + 8, e.state)
		o += 9
	end
	return b
end

function Net.unpack(b: buffer, originX: number, originZ: number): Snap
	local out: Snap = { seq = buffer.readu8(b, 1), time = buffer.readu32(b, 2) / 1000, list = {} }
	local o = 6
	for i = 1, buffer.readu8(b, 0) do
		out.list[i] = {
			id = buffer.readu16(b, o),
			x = originX + buffer.readi16(b, o + 2) / 40,
			z = originZ + buffer.readi16(b, o + 4) / 40,
			face = buffer.readu8(b, o + 6) / 256 * 360,
			health = buffer.readu8(b, o + 7) / 255,
			state = buffer.readu8(b, o + 8),
		}
		o += 9
	end
	return out
end

return Net
