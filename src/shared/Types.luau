--!strict
-- Shapes of everything shared between threads, server and client.
-- Content files (areas, knights, bosses, beasts, books, spells) must match these.
-- docs/INTERFACES.md explains them with examples.

local Types = {}

-- ───────────────────────── words ─────────────────────────
export type ElementId = string -- fire water air earth sound paper glass storm frost ink
export type RarityId = string -- common uncommon rare epic legendary mythic
export type Vec2 = { x: number, z: number } -- ground positions are always x and z
export type V3 = { number } -- { x, y, z }

-- The only ways anything can hit anything. The server knows these and nothing else.
-- bolt   flies at one target (count = how many, gap between them)
-- burst  circle on the target
-- fan    cone in front (angle, range)
-- ring   grows outward from the attacker, hits when it passes (range, speed, radius = thickness)
-- line   straight strip in front (range = length, radius = half width)
-- rain   circles around the target one after another (count, gap, range = spread, radius)
-- zone   circle that stays and keeps hitting (time, gap)
-- chain  jumps from target to target (count, range = jump length)
-- orbit  circles the attacker for a while (time, gap, radius)
-- sweep  a long arm that turns across the front (range = length, angle, time)
-- charge the attacker itself rushes along a line (range, radius)
-- summon calls helpers (count, summon = knight id)
-- flood  the whole fight circle is hit except a few safe spots (count = safe spots, radius = their size)
export type Shape = string

-- One attack. Used by spells, knights, bosses and beasts alike.
-- damage: for players and beasts, 1 = one second of the player's normal damage.
--         for enemies, 1 = the whole health bar of a player at the recommended power.
export type Attack = {
	id: string, -- unique in the whole game: "puddle.special", "fire.basic"
	name: string, -- shown to players, three words at most
	shape: Shape,
	damage: number,
	cooldown: number,
	warn: number?, -- seconds from start to first hit. Enemies: 0.8 or more
	linger: { radius: number, time: number, gap: number, damage: number }?, -- ground that stays hot after the last hit and hurts whoever stands on it. Wild beasts only: a player's ultimate takes it from Kit.Depth
	range: number?,
	radius: number?,
	angle: number?, -- degrees
	count: number?,
	gap: number?,
	same: boolean?, -- bolt: all its blows go into the same enemy instead of spreading
	speed: number?,
	time: number?,
	push: number?, -- studs outward, negative pulls in
	stun: number?, -- seconds
	lift: number?, -- a stunned enemy hangs this many studs in the air, moved by Kit.Ease.lift
	slow: number?, -- 0.5 = half speed for 2 seconds
	force: number?, -- how hard a body takes it (Kit/Feel), where the kind of attack alone would say something else: 3 throws it
	busy: number?, -- a beast's special: its own basics wait so many seconds, so that nothing cuts a long move off
	grip: number?, -- a beast's special: whoever stands where it will land cannot walk or strike for so many seconds, from the start of the move
	heal: number?, -- share of damage given back as health
	summon: string?,
	clip: string?, -- animation clip played by the attacker, default "attack"
	fx: string?, -- client effect, default = id
	phase: number?, -- bosses: first phase in which it is used, default 1
	weight: number?, -- bosses: how often it is picked, default 1
	turn: number?, -- ring, star: every further blow is turned by so many degrees. A ring with an angle leaves an opening that wide
	waves: number?, -- star: how often all its lines land, count = how many lines
	hunt: number?, -- bosses: so many marks one after the other, gap seconds apart, each where the player stands by then
	leap: boolean?, -- bosses: it jumps to the mark and lands with the blow
}

-- ───────────────────────── content ─────────────────────────
export type Stat = string -- damage ink gain health speed luck torn ultimate

export type Perk = { stat: Stat, amount: number, text: string }

export type Element = {
	id: ElementId,
	name: string,
	main: Color3,
	light: Color3,
	deep: Color3,
	glow: Color3,
	word: string, -- the sound word for hits: "Pop", "Splash"
}

export type Clan = {
	id: string,
	name: string,
	line: string, -- the perk in plain words
	perks: { Perk },
	cloak: Color3,
	trim: Color3,
	emblem: string, -- moth heron hare owl, drawn by Kit/Emblem
	order: number,
}

export type Knight = {
	id: string,
	name: string,
	area: string,
	role: string, -- light caster heavy
	rarity: RarityId, -- when won as an ally
	about: string, -- one short line for the collection
	health: number, -- 1 = an equal share of the wave
	speed: number, -- studs a second
	reach: number, -- starts attacking inside this distance
	attack: Attack,
	ally: Perk,
}

export type Boss = {
	id: string,
	name: string,
	title: string, -- under the name on the boss card
	area: string,
	kind: string, -- mid captain
	element: ElementId,
	speed: number,
	reach: number,
	phases: { number }, -- health shares that start phase 2, 3: { 0.66, 0.33 }
	attacks: { Attack },
	rows: { { string } }, -- how it puts them together in each phase, read by Systems/Bosses
	lines: { intro: string, fall: string },
	book: string?, -- captain's own grimoire
}

export type Beast = {
	id: string,
	name: string,
	title: string,
	element: ElementId,
	rarity: RarityId,
	area: string,
	about: string,
	basic: Attack,
	special: Attack,
	ultimate: Attack,
	wild: { speed: number, reach: number, attacks: { Attack } }, -- how it fights you
	fromLoop: number?, -- shows itself in the wild only from this tier on (tier 2 = the second time through the areas)
}

export type Grimoire = {
	id: string,
	name: string,
	element: ElementId,
	rarity: RarityId,
	about: string,
	starter: boolean?,
	area: string?, -- whose captain drops it
	spells: { basic: string, skill1: string, skill2: string, burst: string }?, -- default: the element's own
}

export type SpellSet = { basic: Attack, skill1: Attack, skill2: Attack, burst: Attack }

export type Round = {
	kind: string, -- wave mid captain wild
	knights: { [string]: number }?, -- wave: knight id -> how many
	boss: string?, -- mid and captain
}

export type Area = {
	id: string,
	order: number,
	name: string,
	line: string, -- one short line on the area card
	element: ElementId,
	open: boolean, -- false = sealed door
	sealedText: string?,
	origin: Vec2, -- world centre of the area. Areas are 1500 studs apart
	arrive: { x: number, y: number, z: number, face: number }, -- from origin, face in degrees
	barrier: { x: number, z: number, width: number, height: number, face: number },
	rings: { Vec2 }, -- fight circles, from origin. Four of them
	ringRadius: number,
	base: number, -- recommended power at step 1.0
	rounds: { Round },
	wild: { string }, -- beast ids that can appear here
}

-- ───────────────────────── saved profile ─────────────────────────
export type OwnedBook = { n: number } -- how many times found
export type OwnedBeast = { star: number, aspect: string } -- aspect: bright burning
export type OwnedAlly = { star: number }
export type AreaSave = {
	open: boolean, -- barrier broken
	colour: number, -- 0 to 100
	captain: number, -- captain falls
	depth: number, -- highest tier reached
	bookPity: number, -- captain falls since its book last dropped
}

-- Something in the Robux shop. The list is Content.shop, in order.
export type ShopItem = {
	id: string, kind: string, name: string, line: string, detail: string, icon: string, group: string, order: number,
	productId: number, price: number, seconds: number?, minutes: number?, limit: number?, from: number?,
	times: { [string]: number }?, gives: { string }?, random: boolean?,
}

export type Profile = {
	version: number,
	clan: string,
	clanSwaps: number,
	might: number, -- the trained part of power. 1,000 for a new player and after a rebirth
	back: number, -- after a rebirth: the might that stands for the old power. Up to there power comes back faster
	cleared: number, -- the highest level whose captain was beaten
	place: number, -- the level chosen last
	skills: { [string]: number }, -- rank of basic skill1 skill2 burst, 0 = not learned
	ink: number,
	inkEver: number,
	torn: number,
	rebirths: number,
	bookLevel: number,
	bookFeed: number,
	books: { [string]: OwnedBook },
	book: string,
	beasts: { [string]: OwnedBeast },
	beast: string,
	allies: { [string]: OwnedAlly },
	squad: { string },
	wild: { [string]: number },
	vessels: number,
	beastPity: number,
	bookPity: { [string]: number },
	areas: { [string]: AreaSave },
	area: string,
	waves: number,
	powerBest: number,
	seen: { [string]: boolean },
	codes: { [string]: boolean },
	settings: { [string]: any },
	farm: { ink: number, power: number, at: number }, -- pay per second, measured while playing
	stats: { [string]: number },
	owned: { [string]: boolean }, -- shop passes
	timers: { [string]: number }, -- seconds left of each bought boost
	bought: { [string]: number }, -- how often each shop item was bought
	receipts: { [string]: number }, -- purchases already handed out, never sent to phones
	firstJoin: number,
	lastSeen: number,
}

-- What the client gets: the profile plus worked-out numbers.
export type View = Profile & {
	power: number,
	bookPower: number,
	health: number,
	level: number, -- the highest level this player may enter
	powerNext: number, -- recommended power of the first wave of the next level
	rebirthAt: number, -- the level at which the next rebirth waits
	rank: string,
	bookPrice: number,
	rollPrice: number,
	canRebirth: boolean,
	goal: { text: string, share: number, go: string },
	offline: { seconds: number, ink: number, power: number }?,
	boosts: { [string]: number },
	sale: { [string]: boolean }, -- shop items this player can buy right now
}

return Types
