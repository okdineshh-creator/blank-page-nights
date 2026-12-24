#!/bin/bash
# Copies the files you own and changed back to the shared master. Usage: tools/put.sh <owner>   (names are in tools/owners.txt)
# A file that somebody else changed on the master since your last get.sh is not touched, you are told instead.
# After you have worked a conflict in by hand: tools/put.sh solved path/of/the/file
cd "$(dirname "$0")/.." || exit 1
python3 tools/sync.py put . "$@"
