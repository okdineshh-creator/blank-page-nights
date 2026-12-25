"""The ten devils of 25 December (Deadweight to Lastword).
One word for every great moment of their videos. Until they have their own recordings
each word borrows a sound that is already in the uploaded files: word: (source, pitch, loudness)."""

TEN = {
    # gravity: rubble, a pebble as heavy as a house, a black hole in the hand
    "deadweight": {
        "kid": ("gargoyle.kid", 1.0, 1.0), "cry": ("gargoyle.cry", 0.92, 1.0), "growl": ("gargoyle.growl", 0.78, 1.0), "roar": ("gargoyle.roar", 0.72, 1.05),
        "rubble": ("cairnhorn.stones", 0.9, 0.7), "pebble": ("gatewarden.step", 1.0, 1.0), "claw": ("overlord.claw", 0.8, 1.0), "pull": ("overlord.rumble", 0.75, 1.0),
        "crush": ("overlord.slam", 0.75, 1.0), "hole": ("porthole.whirl", 0.55, 1.0), "tear": ("cairnhorn.quake", 1.0, 0.9), "shut": ("library.grip", 0.7, 1.0), "burst": ("overlord.boom", 0.85, 1.0),
        "orb": ("lilith.night", 0.8, 0.8), "laugh": ("gargoyle.wake", 0.8, 1.0),
    },
    # time: ticking, clock hands as blades, a dial as large as the floor
    "halfpast": {
        "kid": ("adramelech.kid", 1.15, 1.0), "cry": ("adramelech.cry", 1.2, 1.0), "growl": ("adramelech.growl", 1.1, 1.0), "roar": ("adramelech.roar", 1.12, 1.0),
        "tick": ("clock.tick", 1.0, 1.0), "tock": ("clock.tick", 0.8, 1.0), "stop": ("library.snap", 0.8, 1.0), "hand": ("andras.blade", 1.2, 1.0),
        "freeze": ("frost.pane", 0.9, 1.0), "dial": ("gatewarden.grind", 1.25, 1.0), "stick": ("any.stab", 0.85, 1.0), "strike": ("tollwing.knell", 0.9, 1.0), "break": ("frost.shatter", 0.8, 1.0),
    },
    # the sword: thin cuts, one great blade, a line through everything
    "strikethrough": {
        "kid": ("andras.kid", 1.0, 1.0), "cry": ("andras.cry", 0.95, 1.0), "growl": ("andras.growl", 0.92, 1.0), "roar": ("andras.roar", 0.92, 1.0),
        "draw": ("any.slide", 1.2, 1.0), "cut": ("paper.cut", 0.9, 1.0), "slash": ("andras.blade", 0.8, 1.0), "strike": ("library.split", 0.85, 1.0),
        "swords": ("andras.blades", 0.9, 1.0), "cuts": ("andras.blades", 1.15, 1.0), "line": ("overlord.blast", 0.95, 1.0),
    },
    # ravens: feathers, talons, quills, a flock that becomes one bird
    "quillflock": {
        "kid": ("lilith.kid", 1.15, 1.0), "cry": ("lilith.cry", 1.2, 1.0), "growl": ("lilith.growl", 1.15, 1.0), "roar": ("lilith.roar", 1.14, 1.0),
        "caw": ("weathervaneRook.voice", 1.1, 0.9), "feathers": ("lilith.feathers", 1.1, 1.0), "talons": ("lilith.claw", 1.05, 1.0), "quills": ("any.arrow", 1.1, 1.0),
        "swarm": ("beelzebub.swarm", 0.8, 0.9), "wings": ("lilith.wings", 0.9, 1.0), "moon": ("lilith.night", 0.85, 1.0), "burst": ("air.burst", 0.8, 1.0),
    },
    # ink: puddles, a whip of coils, spikes out of the deep
    "bottomwell": {
        "kid": ("astaroth.kid", 0.95, 1.0), "cry": ("astaroth.cry", 0.9, 1.0), "growl": ("astaroth.growl", 0.8, 1.0), "roar": ("astaroth.roar", 0.78, 1.0),
        "puddle": ("drownlight.dive", 1.2, 0.8), "rise": ("ink.charge", 0.8, 1.0), "coil": ("astaroth.coil", 0.9, 1.0), "spikes": ("ink.skill2", 0.75, 1.0),
        "deep": ("drownlight.flood", 0.7, 1.0), "ring": ("porthole.pull", 0.7, 1.0), "burst": ("ink.burst", 0.7, 1.0),
    },
    # ice: a crunchy breakfast, a hammer, black ice, two jaws
    "rimejaw": {
        "kid": ("naberius.kid", 0.95, 1.0), "cry": ("naberius.cry", 0.85, 1.0), "growl": ("naberius.growl", 0.85, 1.0), "roar": ("naberius.roar", 0.84, 1.0),
        "crunch": ("frost.crack", 0.8, 1.0), "hammer": ("frost.slam", 0.85, 1.0), "ice": ("frost.burst", 0.85, 1.0), "blizzard": ("hollowstag.winter", 0.85, 1.0),
        "jaws": ("drownlight.jaws", 0.9, 1.0), "shatter": ("frost.shatter", 0.8, 1.0),
    },
    # black fire: the wick goes out, a staff with a bell, the bell that falls over everyone
    "snuffwick": {
        "kid": ("beelzebub.kid", 1.15, 1.0), "cry": ("beelzebub.cry", 1.2, 1.0), "growl": ("beelzebub.growl", 1.1, 1.0), "roar": ("beelzebub.roar", 1.1, 1.0),
        "out": ("any.snuff", 0.8, 1.0), "light": ("fire.cast", 0.8, 1.0), "staff": ("any.swing", 0.8, 1.0), "bell": ("tollwing.ring", 0.9, 1.0), "vortex": ("adramelech.flare", 0.8, 1.0),
        "dark": ("library.dark", 0.8, 1.0), "ember": ("library.heart", 0.9, 1.0), "drop": ("tollwing.toll", 0.8, 1.0), "crack": ("forge.crack", 0.8, 1.0), "burst": ("fire.burst", 0.75, 1.0),
    },
    # space: cubes, fists that fly, a piece of the world pressed into a box
    "blockquote": {
        "kid": ("mammon.kid", 1.1, 1.0), "cry": ("mammon.cry", 1.1, 1.0), "growl": ("mammon.growl", 1.1, 1.0), "roar": ("mammon.roar", 1.06, 1.0),
        "cube": ("any.lock", 1.2, 0.8), "over": ("library.hush", 1.2, 1.0), "fist": ("gatewarden.fist", 1.15, 1.0), "sever": ("library.split", 0.75, 1.0),
        "frame": ("any.tighten", 0.9, 1.0), "tiles": ("earth.crack", 1.1, 1.0), "press": ("library.crush", 0.7, 1.0), "burst": ("glass.burst", 0.7, 1.0),
    },
    # eyes: a blink, a stare, ribbons that bind, a sky that looks back
    "proofglare": {
        "kid": ("naamah.kid", 1.05, 1.0), "cry": ("naamah.cry", 1.05, 1.0), "growl": ("naamah.growl", 1.0, 1.0), "roar": ("naamah.roar", 1.0, 1.0),
        "blink": ("library.snap", 1.3, 0.7), "caught": ("library.eyes", 1.0, 1.0), "stare": ("naamah.string", 0.8, 1.0), "ribbon": ("any.twang", 0.9, 1.0), "bind": ("any.tighten", 0.7, 1.0),
        "open": ("library.flare", 0.7, 1.0), "sky": ("naamah.wail", 0.9, 1.0), "shut": ("any.shut", 0.7, 1.0), "burst": ("naamah.chord", 0.8, 1.0),
    },
    # words: whispers, one word like a blow, a scream, a letter that stamps down
    "lastword": {
        "kid": ("imp.kid", 0.8, 1.0), "cry": ("imp.cry", 0.7, 1.0), "growl": ("imp.growl", 0.65, 1.0), "roar": ("imp.roar", 0.55, 1.05),
        "whisper": ("life.murmur", 1.2, 1.0), "word": ("any.cough", 0.7, 1.0), "shock": ("sound.burst", 0.8, 1.0), "rip": ("library.rip", 0.9, 1.0), "scream": ("any.scream", 0.75, 1.0),
        "letters": ("overlord.write", 0.8, 1.0), "stamp": ("library.slam", 0.8, 1.0), "sew": ("any.tighten", 1.3, 0.9),
    },
}
for _who in TEN:  # every grown devil walks with the same heavy step
    TEN[_who]["step"] = ("devil.step", 1.0, 1.0)
for _who, _pitch in (("deadweight", 0.7), ("halfpast", 1.3), ("strikethrough", 1.5), ("quillflock", 1.2), ("bottomwell", 0.6), ("rimejaw", 1.1), ("snuffwick", 0.85), ("blockquote", 1.0), ("proofglare", 1.6), ("lastword", 1.35)):
    TEN[_who]["aura"] = ("devil.aura", _pitch, 1.0)  # what burns around the small one
