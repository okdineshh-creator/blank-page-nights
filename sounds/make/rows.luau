--!nocheck
-- writes the sound table as JSON: /tmp/rows.json
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Sounds = require("../../bpn/src/shared/Content/Sounds")
local rows = {}
local spare = {}
for name, row in Sounds.list do rows[name] = row end
fs.writeFile("/tmp/rows.json", serde.encode("json", { rows = rows, words = Sounds.words, late = Sounds.late }))
print("written")
