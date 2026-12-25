--!strict
-- A square stick from a to b on one bone: bones, matches, the pieces of a horn.
local Kit = require(script.Parent.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Grim)

return function(s: Kit.Builder, bone: string, a: { number }, b: { number }, thick: number, colour: string, o: any?)
	local p, q = Vector3.new(a[1], a[2], a[3]), Vector3.new(b[1], b[2], b[3])
	local mid = (p + q) / 2
	local opts = table.clone(o or {})
	opts.rot = Grim.lay(q - p)
	s:box(bone, { thick, (q - p).Magnitude, thick }, { mid.X, mid.Y, mid.Z }, colour, opts)
end
