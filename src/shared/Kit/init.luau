--!strict
-- Everything a look or effect file needs: local Kit = require(ReplicatedStorage.Shared.Kit)
local Avatar = require(script.Avatar)
local Sheet = require(script.Sheet)
local Draw = require(script.Draw)
local Cutscene = require(script.Cutscene)
local Depth = require(script.Depth)

export type Body = Avatar.Body
export type Builder = Sheet.Builder
export type Sheet = Sheet.Sheet
export type Draw = Draw.Draw
export type Line = Cutscene.Line
export type Depth = Depth.Depth

return {
	Ease = require(script.Ease),
	Sheet = Sheet,
	Pose = require(script.Pose),
	Draw = Draw,
	Aura = require(script.Aura),
	Water = require(script.Water),
	Feel = require(script.Feel),
	Floor = require(script.Floor),
	Generic = require(script.Generic),
	Cloth = require(script.Cloth),
	Avatar = Avatar,
	Stroll = require(script.Stroll),
	Legs = require(script.Legs),
	Cutscene = Cutscene,
	Depth = Depth,
	Realm = require(script.Realm),
	After = require(script.After),
	Blaze = require(script.Blaze),
	Emits = require(script.Emits),
	Change = require(script.Change),
}
