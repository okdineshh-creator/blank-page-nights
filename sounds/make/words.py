"""Creatures may name their sounds "<who>.<word>". These are the words, and the sound each one plays."""
WORDS = {
    "life.hammer": "hammer anvil smith",
    "life.bird": "bird birds duck ducks quack",
    "life.flutter": "flutter flock world.wings",
    "life.creak": "creak creaks mill hinge",
    "life.chime": "windchime chimes",
    "life.flag": "flag flags banner sail",
    "life.murmur": "murmur talk people",
    "life.cat": "cat meow",
    "foe.shout": "shout yell hello",
    "foe.hurt": "hurt ow",
    "foe.end": "end faint",
    "any.dark": "dark hush gloom",
    "any.snuff": "snuff out",
    "any.cough": "cough chuff puffs chimney",
    "any.scuttle": "scuttle skitter crawl run",
    "any.roll": "crumble roll rolling tumble barrel",
    "glass.cool": "cool cooling",
    "any.boil": "gargle boil simmer brew",
    "any.clang": "clang clank anchor helmet sword armor armour",
    "any.crash": "crash smash wreck",
    "any.heave": "heave lift pull tug grunt haul",
    "any.shut": "open shut close door fold box lid",
    "any.slide": "slide scrape drag glide skid",
    "any.breath": "inhale breath blow puff sigh sleep snore",
    "any.note": "note sing hum tone",
    "foe.step": "step steps",
    "any.tap": "tap tick click peck",
    "any.bell": "bell chime ring toll",
    "any.bell.big": "bigbell gong ultimate.eye",
    "book.open": "ultimate.open",
    "library.flare": "ultimate.dive",
    "any.fall": "fall dive drop dropping plunge",
    "any.swing": "whoosh swing sweep whirl spin tail turn ship arm",
    "any.boom": "boom drum beat hull bang",
    "any.boom.big": "bigdrum bigboom blast explode",
    "any.jump": "jump leap hop bounce spring",
    "any.stick": "plank catch stick sticks knock wood claw clack",
    "any.throw": "throw toss lob fling launch",
    "any.snip": "snip scissors pinch",
    "any.crumple": "crumple rustle leaves grass",
    "any.chain": "chain yank links rattle net rope hook hooks",
    "any.steam": "steam hiss whistle vent",
    "any.twang": "twang string strings kite thread pluck reel release loose",
    "any.wind": "wind gust gale cloud clouds sky fly",
    "any.star": "star sparkle shine twinkle glint light",
    "any.bite": "bite chomp jaw snap teeth",
    "any.dig": "dig dirt burrow sand",
    "any.bloom": "bloom flower grow seed heal",
    "any.song": "song call lullaby",
    "any.roar": "roar growl bellow rage",
    "any.cry": "cry squeak chirp bleat caw",
    "any.scream": "scream shriek screech",
    "any.horn": "horn trumpet fanfare",
    "any.charge": "charge windup gather rise ready",
    "any.stomp": "stomp land thud foot feet",
    "any.bubble": "bubble bubbles pop blub swim boot plop",
    "any.mirror": "mirror reflection lake",
    "paper.cut": "cut slash slice cuts point",
    "paper.flap": "flip page flap wing wings feather",
    "paper.skill1": "cranes pages planes",
    "paper.skill2": "unfold foldup ultimate.paper",
    "water.splash": "splash spray splatter spout",
    "water.wave": "wave waves sea tide water flood",
    "water.slam": "breach",
    "any.slam": "slam pound",
    "any.cymbal": "cymbal",
    "water.skill2": "whirlpool swirl stir",
    "earth.crack": "crack rock stone break",
    "earth.burst": "quake",
    "earth.charge": "rumble",
    "fire.skill1": "flame fire ignite burn",
    "fire.boom": "burst",
    "fire.skill2": "river furnace lava melt pour",
    "fire.cast": "candle ember coal match spark dart darts",
    "glass.break": "shatter glass shards shard",
    "glass.cast": "spire ping tinkle tink",
    "storm.zap": "zap bolt bolts shock lightning wire",
    "storm.thunder": "thunder",
    "frost.grow": "freeze ice frost hall",
    "frost.crack": "icicle icicles",
    "ink.splat": "splat ink blot",
    "ink.stroke": "stroke brush write",
    "poof": "poof vanish",
    "dash": "dash rush",
    "fire.crackle": "ground.fire burning crackle",
    "storm.static": "ground.storm static",
    "frost.hush": "ground.frost",
    "water.trickle": "ground.water trickle",
    "wind.long": "ground.air",
    "earth.thud": "thump",
    "any.tighten": "tighten taut stretch",
    "any.stab": "stab needle needles spear pierce spike spikes thrust",
    "any.arrow": "arrow arrows javelin harpoon",
    "any.lock": "lock latch ratchet clamp",
    "any.wheel": "wheel wheels gear gears vane",
    "any.lunge": "lunge fence rapier",
    "storm.rain": "rain wall curtain torrent downpour",
    "frost.skate": "skate skating carve",
    "frost.spray": "snow powder flurry",
    "frost.aurora": "aurora shimmer ribbon ribbons",
    "frost.slam": "iceslam glacier berg",
    "frost.pane": "pane panes window",
    "frost.shatter": "icebreak apart collapse",
    "frost.deep": "deepfreeze freezing harden",
    "me.cloth": "cloth robe",
    "me.cape": "cape cloak",
    "devil.doom": "doom omen dread",
    "devil.choir": "choir chant",
    "devil.plate": "plate plates",
    "devil.turn": "transform transformation",
    "devil.risen": "risen adult unleash",
    "devil.back": "revert shrink",
    "devil.aura": "aura",
    "tollwing.knell": "knell",
    "shardtail.sting": "sting stinger",
    "shardtail.prism": "prism",
    "drownlight.sonar": "sonar",
    "drownlight.jaws": "jaws",
    "drownlight.lure": "lure",
    "drownlight.flood": "deluge",
    "hollowstag.antler": "antler antlers",
    "hollowstag.ghosts": "ghost ghosts spirits",
    "hollowstag.winter": "winter",
    "cairnhorn.quake": "earthquake",
    "cairnhorn.ram": "ram headbutt",
    "cairnhorn.stones": "stones pillars",
    "gatewarden.fist": "fist fists",
    "gatewarden.gate": "gates portcullis",
    "gatewarden.grind": "grind",
    "duskwyrm.breath": "inkbreath",
    "duskwyrm.tail": "tailwhip",
    "duskwyrm.dusk": "dusk",
    "duskwyrm.claw": "talon talons",
    "imp.kid": "kid whisper",
    "devil.wings": "unfurl overlord.wings naberius.wings adramelech.wings astaroth.wings naamah.wings andras.wings mammon.wings",
    "devil.wingbeat": "wingbeat imp.wings gargoyle.wings",
    "devil.step": "hoof hooves stride overlord.step naberius.step adramelech.step astaroth.step naamah.step andras.step mammon.step beelzebub.step lilith.step hivecrown.step",
    "andras.howl": "howl",
    "andras.gallop": "gallop",
    "andras.blade": "blade greatsword",
    "andras.blades": "blades",
    "beelzebub.swarm": "swarm flies hivecrown.swarm",
    "beelzebub.buzz": "buzz hivecrown.buzz",
    "beelzebub.rot": "rot decay hivecrown.rot",
    "beelzebub.cry": "hivecrown.cry",
    "beelzebub.roar": "hivecrown.roar",
    "beelzebub.growl": "hivecrown.growl",
    "beelzebub.wings": "hivecrown.wings",
    "beelzebub.burst": "hivecrown.burst",
    "lilith.feathers": "feathers",
    "lilith.night": "night eclipse",
    "lilith.hoot": "hoot owl",
    "astaroth.venom": "venom poison acid",
    "astaroth.coil": "coil scales",
    "astaroth.nest": "nest vipers snakes",
    "astaroth.strike": "viper",
    "naamah.harp": "harp lyre",
    "naamah.wail": "wail",
    "naamah.chord": "chord",
    "naamah.string": "wirestring",
    "mammon.coins": "coins treasure hoard",
    "mammon.coin": "bigcoin",
    "mammon.melt": "molten",
    "mammon.cry": "laugh chuckle",
    "adramelech.sun": "sun",
    "adramelech.flare": "flare sunburst",
    "adramelech.fan": "fan",
    "imp.cry": "cackle",
    "gargoyle.wake": "wake awaken",
}

# Names that play the pieces of another sound, with settings of their own: no new file is needed for them.
LENT = {
    # the small ink creatures that pour in: up out of a puddle, one of them chatters, the jump, the bite, and the pop of a burst one
    "blot.come": ("any.bubble", {"volume": 0.8, "most": 4, "gap": 0.099, "chain": 0.5}),
    "blot.chirp": ("imp.kid", {"pitch": 1.6, "volume": 1.1, "most": 1, "gap": 1.2}),
    "blot.jump": ("imp.dart", {"pitch": 1.4, "volume": 0.5, "most": 2, "gap": 0.099}),
    "blot.bite": ("any.bite", {"pitch": 1.5, "volume": 0.6, "most": 2, "gap": 0.099}),
    "blot.wet": ("ink.splat", {"pitch": 1.3, "volume": 0.6, "most": 2, "gap": 0.13}),
    "blot.pop": ("glass.bubble", {"volume": 1.15, "climb": True, "most": 5, "gap": 0.066, "chain": 0.5, "weight": 2}),
    # ground that goes on burning after a great ultimate, for the elements that have no long sound of their own
    "ground.earth": ("forge.strain", {"pitch": 0.78, "volume": 0.9, "most": 1, "weight": 3, "long": True, "spare": "seal.hum"}),
    "ground.ink": ("forge.boil", {"pitch": 0.72, "volume": 0.7, "most": 1, "weight": 3, "long": True, "spare": "water.trickle"}),
    "ground.glass": ("frost.hush", {"pitch": 1.3, "volume": 0.9, "most": 1, "long": True}),
    "ground.sound": ("seal.hum", {"pitch": 0.75, "volume": 1.1, "most": 1, "long": True}),
    "ground.paper": ("fire.crackle", {"pitch": 1.35, "volume": 0.6, "most": 1, "long": True}),
}

# The eight beasts that follow a player home after a boss fight. None of them has a recording of its own: each one borrows a
# whole family of voices, mostly from devils that are not in the game yet, at a pitch that fits its size.
# id: (pitch, loudness, { its word: the sound })
BORROWED = {
    "cinderhound": (1.26, 0.9, {w: f"emberhound.{w}" for w in ("cry", "roar", "growl", "bark", "run", "bite", "leap", "flare")} | {"gallop": "andras.gallop", "howl": "andras.howl", "step": "cairnhorn.step"}),
    "ashimp": (1.14, 0.9, {w: f"imp.{w}" for w in ("cry", "roar", "growl", "dart", "spit")} | {"laugh": "imp.cry", "scratch": "imp.dart", "sneeze": "imp.spit", "chatter": "imp.kid", "step": "foe.step"}),
    "bonecrawler": (1.0, 0.95, {w: f"gargoyle.{w}" for w in ("cry", "roar", "growl", "wake")} | {"ram": "cairnhorn.ram", "charge": "cairnhorn.charge", "step": "cairnhorn.step", "bones": "shardtail.skitter", "bone": "shardtail.skitter", "ribs": "cairnhorn.stones", "skull": "cairnhorn.ram"}),
    "gloombat": (1.24, 0.9, {w: f"tollwing.{w}" for w in ("cry", "roar", "growl", "wings", "screech")} | {"flap": "tollwing.wings", "flutter": "tollwing.wings", "shriek": "tollwing.screech", "slash": "lilith.claw", "night": "lilith.night", "dark": "lilith.night", "step": "foe.step"}),
    "hellmaw": (0.92, 1.0, {w: f"astaroth.{w}" for w in ("cry", "roar", "growl", "hiss", "strike", "venom", "coil", "nest")} | {"bite": "astaroth.strike", "jaws": "drownlight.jaws", "jaw": "drownlight.jaws", "slither": "astaroth.coil", "swallow": "drownlight.dive"}),
    "veilstalker": (0.88, 1.0, {w: f"lilith.{w}" for w in ("cry", "roar", "growl", "hoot", "night", "claw")} | {"breath": "hollowstag.breath", "mist": "hollowstag.breath", "ghosts": "hollowstag.ghosts", "antler": "hollowstag.antler", "antlers": "hollowstag.antler", "step": "hollowstag.step"}),
    "archdrake": (0.9, 1.0, {w: f"adramelech.{w}" for w in ("cry", "roar", "growl", "flare", "fan", "sun")} | {"wings": "duskwyrm.wings", "claw": "duskwyrm.claw", "tail": "duskwyrm.tail", "step": "duskwyrm.step", "breath": "overlord.breath", "sky": "adramelech.sun"}),
    "colossus": (0.84, 1.05, {w: f"mammon.{w}" for w in ("cry", "roar", "growl", "melt")} | {"step": "gatewarden.step", "fist": "gatewarden.fist", "grind": "gatewarden.grind", "chain": "emberhound.chain", "chains": "emberhound.chain", "quake": "cairnhorn.quake", "stones": "cairnhorn.stones", "rumble": "overlord.rumble"}),
}
# the speed run: one bowl for every wave, higher and higher, and the wind of the run
LENT["race.wave"] = ("emblem.link", {"skip": 0.125, "most": 3, "gap": 0.05, "weight": 6, "tune": True, "volume": 2.6})
LENT["race.wind"] = ("wind.long", {"most": 2, "long": True, "weight": 2, "pitch": 1.1, "volume": 1.1})

# The bass line under an aura that has grown for minutes (Fx/Common/Bass.luau plays it, in the key and in the time of the
# town's song): the great drum on a low D, a short one an octave above it, and the bowls of the walls an octave down.
LENT["aura.bass"] = ("any.boom.big", {"pitch": 0.913, "volume": 0.85, "most": 2, "gap": 0.1, "weight": 2, "tune": True})
LENT["aura.tap"] = ("any.boom", {"pitch": 0.99, "volume": 0.72, "most": 2, "gap": 0.1, "weight": 2, "tune": True})
LENT["aura.hum"] = ("seal.hum", {"pitch": 0.5, "volume": 2.1, "most": 1, "long": True, "tune": True})
LENT["aura.step"] = ("library.hush", {"pitch": 1.92, "volume": 0.8, "most": 2, "weight": 3, "tune": True, "also": [
    {"at": 0.52, "name": "any.boom.big", "pitch": 0.913, "volume": 0.7}, {"at": 0.52, "name": "library.down", "pitch": 1, "volume": 0.6}]})
LENT["aura.full"] = ("library.hush", {"volume": 1.0, "most": 1, "weight": 6, "tune": True, "also": [
    {"at": 1, "name": "any.boom.big", "pitch": 0.913, "volume": 0.9}, {"at": 1, "name": "library.down", "pitch": 0.75, "volume": 0.9}, {"at": 1.02, "name": "any.bell.big", "volume": 0.6}]})
# A boss: the wind that rises until the blow (Heard.luau fits its length), and the moment when it is out of breath.
LENT["boss.rise"] = ("library.hush", {"volume": 0.75, "most": 2, "gap": 0.2, "weight": 3, "tune": True})
# It changes phase: something in it breaks, and a second later it roars at the whole place.
LENT["boss.break"] = ("devil.doom", {"pitch": 1.3, "volume": 0.75, "most": 1, "gap": 0.5, "weight": 7})
LENT["boss.rage"] = ("overlord.wave", {"pitch": 0.8, "volume": 0.95, "most": 1, "gap": 0.5, "weight": 8, "also": [{"at": 0, "name": "any.boom.big", "pitch": 0.8, "volume": 0.9}]})
# The wind of a ring or an arm that goes past you.
LENT["boss.pass"] = ("any.wind", {"pitch": 0.85, "volume": 1.3, "most": 3, "gap": 0.2, "weight": 4})
LENT["boss.open"] = ("any.bell.big", {"pitch": 1.5, "volume": 0.8, "most": 1, "gap": 0.5, "weight": 4, "tune": True, "also": [{"at": 0.12, "name": "any.heave", "pitch": 0.7, "volume": 1.4}]})
# A barrier that is about to burst.
# the numbers that jump out of a training station: one note each, several at once run up the scale. And their tick on the stone
LENT["train.pop"] = ("train.gain", {"volume": 1.15, "climb": True, "most": 6, "gap": 0.075, "chain": 0.55, "also": [{"at": 0, "name": "glass.bubble", "pitch": 1.25, "volume": 0.4}]})
LENT["train.hop"] = ("coin.get", {"pitch": 1.5, "volume": 0.35, "most": 2, "gap": 0.09})
LENT["barrier.strain"] = ("any.tighten", {"pitch": 1, "volume": 1.1, "most": 1, "gap": 0.4, "weight": 2})
# How each of the ten devils changes from small to great, out of its own sounds. The change plays them 1.28 times as fast:
# (own sound, how long it runs up to its peak), what shuts at 1.0, the shell bursts at 1.25, what it bursts with.
CHANGES = {
    "deadweight": (("pull", 2.03), ("shut", 0.9), ("burst", 1.12)),
    "halfpast": (("dial", 2.53), ("tock", 0.8), ("strike", 1)),
    "strikethrough": (("cuts", 1.83), ("draw", 1.3), ("strike", 1)),
    "quillflock": (("swarm", 2.18), ("wings", 1), ("burst", 1)),
    "bottomwell": (("rise", 1.2), ("puddle", 0.8), ("burst", 1)),
    "rimejaw": (("ice", 1.45), ("crunch", 0.85), ("shatter", 1)),
    "snuffwick": (("dark", 1.53), ("out", 0.8), ("burst", 1)),
    "blockquote": (("tiles", 1.85), ("cube", 0.8), ("burst", 1)),
    "proofglare": (("bind", 1.48), ("shut", 1), ("burst", 1.05)),
    "lastword": (("letters", 2.53), ("word", 0.8), ("stamp", 1)),
}
for _id, (_up, _shut, _out) in CHANGES.items():
    LENT[f"{_id}.transform"] = (f"{_id}.{_up[0]}", {"pitch": round(_up[1] / 1.25 / 1.28, 3), "volume": 1, "most": 1, "weight": 8, "tune": True, "spare": "devil.turn",
                                                    "also": [{"at": 1, "name": f"{_id}.{_shut[0]}", "pitch": round(_shut[1] / 1.28, 3), "volume": 0.8}]})
    LENT[f"{_id}.risen"] = (f"{_id}.{_out[0]}", {"pitch": _out[1], "volume": 0.9, "most": 1, "weight": 10, "tune": True, "spare": "devil.risen",
                                                 "also": [{"at": 0.03, "name": "devil.risen", "volume": 0.55}]})
# The second blow of Deadweight's crush is the greater one.
LENT["deadweight.crush.big"] = ("deadweight.crush", {"pitch": 0.84, "volume": 1.15, "most": 1, "weight": 9, "spare": "old.deadweight.crush",
                                                     "also": [{"at": 0.02, "name": "deadweight.shut", "pitch": 0.75, "volume": 0.9}]})
# Slow motion while somebody learns something (Sound.lesson): the world sinks away, and later rushes on again.
LENT["slow.in"] = ("any.dark", {"pitch": 0.8, "volume": 1.6, "most": 1, "gap": 0.5, "weight": 3, "also": [{"at": 0, "name": "library.down", "pitch": 1.3, "volume": 0.35}]})
LENT["slow.out"] = ("library.hush", {"pitch": 2.4, "volume": 0.8, "most": 1, "gap": 0.5, "weight": 3})
# The proud walk (Controllers/Stroll.luau): a slow breath in and a dark swell, calm steps with weight, a hum that grows with the power.
LENT["stroll.on"] = ("any.breath", {"pitch": 0.62, "volume": 1.2, "most": 1, "gap": 0.3, "weight": 2, "tune": True, "also": [{"at": 0.2, "name": "any.dark", "pitch": 0.6, "volume": 0.9}]})
LENT["stroll.step"] = ("devil.step", {"pitch": 0.94, "volume": 0.6, "most": 2, "gap": 0.1})
LENT["stroll.hum"] = ("seal.hum", {"pitch": 0.5, "volume": 1.0, "most": 1, "long": True, "tune": True})
def _blow(name, source, pitch, volume, most, weight, layers=(), skip=0, **more):
    """A blow built out of several recordings. layers: (sound, seconds later, pitch, loudness). skip: the run-up that is left out."""
    LENT[name] = (source, ({"skip": skip} if skip else {}) | {"pitch": pitch, "volume": volume, "most": most, "weight": weight} | more
                  | ({"also": [{"at": at, "name": n, "pitch": p, "volume": v} for n, at, p, v in layers]} if layers else {}))


# The twelve bosses: each has blows of its own, with weight below 150 Hz. What sounds is measured with weigh.py.
_blow("blow.slam", "any.slam", 1, 1, 4, 3)  # layers under other sounds have names of their own, so that a plain any.slam in the same moment is heard too
_blow("blow.thud", "earth.thud", 1, 1, 5, 2)
_blow("blow.stab", "any.stab", 1, 1, 5, 2, skip=0.07)
_blow("blow.wind", "any.wind", 0.8, 1.2, 4, 2, skip=0.28)
_blow("blow.wave", "water.wave", 0.8, 1, 3, 2, skip=0.5)
# Dob, a drum: his sticks drum on him, and the great ones have the cymbal
_blow("dob.tap", "any.boom", 1.3, 0.75, 5, 2)
_blow("dob.stick", "any.stick", 0.8, 1.3, 5, 3, [("dob.tap", 0, 1, 1)])
_blow("dob.boom", "any.boom", 0.95, 1.1, 3, 4, [("blow.thud", 0, 0.8, 0.7)])
_blow("dob.boom.big", "any.boom.big", 0.85, 1.15, 2, 7, [("blow.slam", 0, 0.7, 0.8), ("any.cymbal", 0, 0.8, 0.6)])
# Crackbell: a cracked bell, two notes that rub against each other
_blow("crackbell.bell", "any.bell", 0.75, 1.15, 5, 4, [("blow.thud", 0, 1, 0.7)], tune=True)
_blow("crackbell.bell.big", "any.bell.big", 0.667, 1.05, 2, 7, [("blow.slam", 0, 0.75, 1), ("any.bell", 0, 0.69, 0.7), ("any.clang", 0, 0.5, 0.6)], tune=True)
_blow("crackbell.fall", "any.fall", 1.26, 1.2, 2, 2)  # its thump comes half a second later, on the blow
_blow("crackbell.scream", "any.scream", 0.75, 1.3, 1, 6, [("sound.burst", 0, 0.9, 0.7)], skip=0.06)
_blow("crackbell.swing", "any.swing", 0.6, 1.5, 2, 4, [("blow.wind", 0, 0.8, 1)], skip=0.2)
# Edgewise: blades of paper. Grandmother Crease: the same paper, as big as a house
_blow("edgewise.cut", "paper.cut", 0.8, 1.6, 5, 4, [("blow.stab", 0, 1.1, 0.85)], skip=0.03)
_blow("edgewise.cut.big", "paper.burst", 0.8, 1, 2, 7, [("blow.slam", 0, 0.8, 0.8)])
_blow("edgewise.page", "paper.skill2", 0.8, 1.2, 3, 4, [("blow.wind", 0, 1, 0.9)], skip=0.13)
_blow("crease.unfold", "paper.skill2", 0.72, 1.5, 3, 5, [("blow.slam", 0, 0.85, 0.9), ("any.crumple", 0, 0.7, 1)], skip=0.13)
_blow("crease.crumple", "any.crumple", 0.6, 1.8, 2, 6, [("blow.slam", 0, 0.8, 1), ("paper.burst", 0, 0.9, 0.8)], skip=0.09)
_blow("crease.slam", "paper.burst", 0.8, 0.9, 3, 5, [("any.crash", 0, 0.75, 0.7)])
_blow("crease.burst", "paper.burst", 1.2, 0.75, 5, 3, [("any.stomp", 0, 1, 0.9)])
# Puff Cullet: bubbles of glass. Kilnjaw: the furnace itself
_blow("puffCullet.burst", "glass.break", 0.8, 1.3, 5, 4, [("any.stomp", 0, 1, 1), ("any.bubble", 0, 0.6, 1.2)])
_blow("puffCullet.breath", "any.breath", 0.7, 2, 2, 4, [("fire.skill1", 0, 0.9, 0.9), ("blow.wind", 0, 1.2, 0.8)], skip=0.19)
_blow("puffCullet.land", "any.slam", 1.05, 0.95, 4, 4, [("any.bubble", 0, 0.7, 1.3)])
_blow("puffCullet.pop", "glass.burst", 0.8, 1.05, 2, 6, [("glass.bubble", 0, 0.5, 1.6)])
_blow("kilnjaw.spire", "glass.break", 0.7, 1.3, 5, 4, [("blow.thud", 0, 1.1, 0.8)])
_blow("kilnjaw.roar", "any.roar", 0.8, 1.2, 1, 7, [("fire.burst", 0, 0.9, 0.9)], skip=0.14)
_blow("kilnjaw.river", "fire.skill2", 0.85, 1.2, 2, 5, [("fire.boom", 0, 0.8, 0.9)], skip=0.098)
# Chain Sal: a ship on a chain. The Tidewright: the anchor and the sea
_blow("chainSal.swing", "any.swing", 0.55, 1.6, 2, 5, [("any.chain", 0, 0.7, 1.3), ("any.crash", 0, 0.65, 0.5)], skip=0.2)
_blow("chainSal.hook", "any.chain", 0.9, 1.3, 3, 4, [("blow.stab", 0, 0.9, 1)])
_blow("chainSal.drop", "any.crash", 0.7, 1.1, 4, 5, [("blow.slam", 0, 0.75, 0.9), ("water.splash", 0.05, 0.75, 1.2)])
_blow("tidewright.tide", "water.burst", 0.8, 1.2, 1, 9, [("any.boom.big", 0, 0.8, 1), ("water.slam", 0.02, 0.7, 1), ("blow.wave", 0.15, 0.9, 1)])
_blow("tidewright.rise", "water.charge", 1.17, 1.5, 3, 3, [("any.charge", 0, 1.2, 0.8)])  # highest after 0.8 s
_blow("tidewright.stir", "water.skill2", 0.75, 1.5, 2, 4, [("porthole.whirl", 0, 0.8, 0.7)], skip=0.15)
_blow("tidewright.wave", "water.slam", 0.8, 1, 3, 5, [("any.stomp", 0, 0.8, 0.8), ("blow.wave", 0, 1, 0.8)])
_blow("tidewright.anchor", "any.clang", 0.55, 1.4, 2, 6, [("blow.slam", 0, 0.8, 1)])
# Weathervane Rook: the gale. The Kite Duke: lightning that falls
_blow("weathervaneRook.gust", "air.burst", 1.1, 0.85, 2, 5)
_blow("kiteDuke.bolt", "storm.zap", 0.85, 1.5, 6, 3, [("any.stomp", 0, 1.1, 0.8)])
_blow("kiteDuke.tighten", "any.tighten", 1, 1.1, 2, 2, skip=0.25)
_blow("kiteDuke.fall", "any.fall", 1.1, 1.2, 1, 3, skip=0.3)
_blow("kiteDuke.crash", "any.crash", 0.75, 1.15, 2, 6, [("blow.slam", 0, 0.7, 1), ("storm.thunder", 0.05, 1.15, 0.5)])
# Rime the Skater: blades on ice. Lady Frostpane: windows of ice that burst, and a cold that ends in a blow
_blow("rimeSkater.whoosh", "any.swing", 1.1, 1, 3, 2, [("frost.skate", 0, 1.35, 1.2)])
_blow("rimeSkater.gust", "frost.spray", 0.85, 1.7, 3, 4, [("blow.wind", 0, 1.3, 1)], skip=0.03)
_blow("rimeSkater.icicle", "frost.crack", 0.9, 1.3, 4, 4, [("any.stomp", 0, 1, 0.8)])
_blow("rimeSkater.icebreak", "frost.slam", 0.85, 1.1, 2, 8, [("frost.shatter", 0, 1.15, 0.6)])
_blow("ladyFrostpane.gust", "frost.spray", 0.75, 1.8, 3, 4, [("blow.wind", 0, 1.1, 1.1)], skip=0.03)
_blow("ladyFrostpane.icebreak", "frost.shatter", 0.95, 1, 4, 8, [("blow.slam", 0, 0.85, 0.9)], gap=0.3)
_blow("ladyFrostpane.deepfreeze", "frost.deep", 1.013, 1.15, 1, 8, [("frost.burst", 2.3, 0.85, 1), ("any.boom.big", 2.3, 0.8, 1)])
for _who, (_pitch, _loud, _family) in BORROWED.items():
    for _word, _source in _family.items():
        LENT[f"{_who}.{_word}"] = (_source, {"like": True, "pitch": _pitch, "volume": _loud})
from ten import TEN  # noqa: E402  the ten devils of 25 December, on borrowed sounds
for _who, _family in TEN.items():
    for _word, (_source, _pitch, _loud) in _family.items():
        LENT[f"{_who}.{_word}"] = (_source, {"like": True, "pitch": _pitch, "volume": _loud})
