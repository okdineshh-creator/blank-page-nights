--!strict
-- The ten devils in black and white. What stands around each of them when it comes out of the forge is told by its sign, and
-- every sign has a file of its own: its eyes, its hands, the torn floor, what hangs behind its back and what flies through the
-- air. Black, grey and white only, and red in the few places the person named (Look.red). Devil.luau asks here for every look
-- with `ink`. No instances here.
local Ranks = require(script.Parent.Ranks)
local Common = require(script.Common)

export type Place = Common.Place
export type Hand = Common.Hand
export type Own = Common.Own

local Signs: { [string]: Own } = {
	weight = require(script.Weight),
	clock = require(script.Clock),
	cut = require(script.Cut),
	raven = require(script.Raven),
	well = require(script.Well),
	ice = require(script.Ice),
	wick = require(script.Wick),
	cube = require(script.Cube),
	gaze = require(script.Gaze),
	letter = require(script.Letter),
}

local Ten = {}
function Ten.of(look: Ranks.Look): Own
	return Signs[look.sign] or Signs.weight
end
return Ten
