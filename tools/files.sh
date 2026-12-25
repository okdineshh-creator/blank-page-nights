#!/bin/bash
# What is where: prints every code file with the comment it begins with. Usage: tools/files.sh [folder], for example src/server/Systems
cd "$(dirname "$0")/.." || exit 1
find "${1:-src}" -name "*.luau" | sort | while read -r f; do
	echo "$f: $(sed -n '1,6p' "$f" | grep '^--' | grep -v '^--!' | sed 's/^-- *//' | tr '\n' ' ' | cut -c1-240)"
done
