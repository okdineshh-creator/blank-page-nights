#!/bin/bash
# Fetches what is new on the shared master and keeps your own changes. Usage: get.sh [folder]   (default ~/bpn)
# If you and somebody else changed the same file, both changes are put together, or you are told. See sync.py next to it.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
TO="${1:-$HOME/bpn}"
mkdir -p "$TO"
python3 "$HERE/sync.py" get "$TO"
chmod +x "$TO"/tools/*.sh "$TO"/tools/*/*.sh "$TO"/tests/*.sh "$TO"/tools/bin/* 2>/dev/null || true
