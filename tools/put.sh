#!/bin/bash
# Copies the files you own back to the master project. Usage: tools/put.sh <owner>   (names are in tools/owners.txt)
cd "$(dirname "$0")/.." || exit 1
MASTER=/mnt/project-files/blank-page-nights
LINE=$(grep "^$1: " tools/owners.txt) || { echo "unknown owner '$1'. Known: $(grep -o '^[a-z]*:' tools/owners.txt | tr -d ':' | tr '\n' ' ')"; exit 1; }
KEEP=(); SKIP=()
for p in ${LINE#*: }; do case "$p" in !*) SKIP+=("${p#!}");; *) KEEP+=("$p");; esac; done
n=0
for p in "${KEEP[@]}"; do
  [ -e "$p" ] || continue
  while IFS= read -r f; do
    for s in "${SKIP[@]}"; do case "$f" in "$s"*) continue 2;; esac; done
    if ! cmp -s "$f" "$MASTER/$f"; then mkdir -p "$MASTER/$(dirname "$f")" && cp "$f" "$MASTER/$f" && n=$((n+1)); fi
  done < <(find "$p" -type f)
done
echo "$n files copied back for $1"
