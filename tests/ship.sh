#!/bin/bash
# Builds the place file people can open in Studio, with the finished areas and their land inside. Usage: tests/ship.sh v2
# docs/SHIPPING.md tells what comes before it
set -o pipefail
cd "$(dirname "$0")/.." || exit 1
NAME="BlankPageNights-${1:?give it a version, such as v2}.rbxl"
HOME_FOLDER="/mnt/project-files/blank-page-nights-play"
[ -d /mnt/project-files ] || HOME_FOLDER="play" # a plain clone has no shared folder, there it is the folder play/
mkdir -p dist "$HOME_FOLDER"
[ ! -e "$HOME_FOLDER/$NAME" ] || { echo "$NAME already exists. Use a new version."; exit 1; }
tools/bin/rojo build default.project.json -o dist/ship.rbxl >/dev/null || exit 1
tools/bin/lune run tools/world/bake dist/ship.rbxl | tail -1 || exit 1
tools/bin/lune run tools/world/first dist/ship.rbxl || exit 1
cp dist/ship.rbxl "$HOME_FOLDER/$NAME" && ls -la "$HOME_FOLDER"
