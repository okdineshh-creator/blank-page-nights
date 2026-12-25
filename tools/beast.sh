#!/bin/bash
# Everything that can be checked about one finished beast or devil, a few checks at a time. Build of the game first, by itself.
#   tools/beast.sh deadweight            all of it: 7 to 10 minutes
#   tools/beast.sh deadweight quick      a first look: errors, a full wave, what stays behind: 3 minutes
# The full answers land in out/beast/<id>. Ends with "all passed", or with the names of the checks that failed.
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
ID="${1:?which beast?}"; QUICK="$2"
OUT="out/beast/$ID"
rm -rf "$OUT"; mkdir -p dist "$OUT"
rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
DEVIL=$([ -f "src/shared/Looks/Kids/$ID.luau" ] && echo yes)
# the longest first
CHECKS=("after full home" "after low home" "after full stay" "after low stay" "fight full" "fight low" "pieces low")
[ -z "$QUICK" ] && CHECKS=("books leave" "after full home" "books blows" "books camera" "after full stay" "after low home" "after low stay" "fight full" "fight low" "after full race" "after low race" "pieces full" "pieces low")
[ -n "$DEVIL" ] && CHECKS+=("crowd full" "fall full")
[ -n "$DEVIL" ] && [ -z "$QUICK" ] && CHECKS+=("crowd low" "fall low")
run() {
  local name="${1// /-}"; set -- $1
  case "$1" in
    after) lune run tests/beast/after "$ID" "$2" "$3";;
    fight) lune run tests/beast/fight "$ID" "$2" 20;;
    pieces) lune run tests/beast/pieces "$ID" "$2";;
    crowd|fall) lune run tests/beast/crowd "$1" "$2" "$ID";;
    books) lune run tests/books "$2" "$ID";;
  esac >"$OUT/$name.log" 2>&1
  echo $? >"$OUT/$name.code"
}
for one in "${CHECKS[@]}"; do
  run "$one" &
  [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ] && wait -n
done
wait
BAD=""
for one in "${CHECKS[@]}"; do
  name="${one// /-}"
  echo "$name: $(grep "checks passed\|^errors" "$OUT/$name.log" | tail -1 | cut -c1-120)"
  grep "FAIL" "$OUT/$name.log" | head -4 | cut -c1-300
  grep "enemies at once\|slowest picture\|made of\|changes:\|attacks:" "$OUT/$name.log" | head -4 | cut -c1-160
  [ "$(cat "$OUT/$name.code")" = 0 ] || BAD="$BAD $name"
done
grep -h "all " "$OUT"/pieces-*.log | sort -t l -k3 | awk '{print FILENAME" "$0}' | cut -c1-150 | head -12
[ -z "$BAD" ] && echo "all passed" || { echo "FAILED:$BAD (see $OUT)"; exit 1; }
