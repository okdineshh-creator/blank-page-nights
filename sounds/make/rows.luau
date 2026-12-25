--!nocheck
-- run from the project folder: lune run sounds/make/rows [file]   writes the sound table as JSON, /tmp/rows.json, for weigh.py
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Sounds = require("../../src/shared/Content/Sounds")
local rows = {}
local spare = {}
for name, row in Sounds.list do rows[name] = row end
fs.writeFile(require("@lune/process").args[1] or "/tmp/rows.json", serde.encode("json", { rows = rows, words = Sounds.words, late = Sounds.late }))
print("written")
