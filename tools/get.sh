#!/bin/bash
# Copies the master project to your disk, or updates your copy. Usage: get.sh [folder]   (default ~/bpn)
set -e
MASTER=/mnt/project-files/blank-page-nights
TO="${1:-$HOME/bpn}"
mkdir -p "$TO"
rsync -a --update --exclude out --exclude dist --exclude sourcemap.json "$MASTER/" "$TO/" 2>/dev/null || cp -ru "$MASTER/." "$TO/"
chmod +x "$TO"/tools/*.sh "$TO"/tools/*/*.sh "$TO"/tests/*.sh "$TO"/tools/bin/* 2>/dev/null || true
echo "copied to $TO"
