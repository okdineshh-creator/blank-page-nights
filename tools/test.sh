#!/bin/bash
# Builds the place and runs every test, a few at a time. Usage: tools/test.sh [names, such as "phone save"]
# The full answers land in out/tests. Ends with "all passed", or with the names of the tests that failed.
cd "$(dirname "$0")/.." || exit 1
mkdir -p dist out/tests
tools/bin/rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
TESTS="${*:-hours guests rules save shop boards loot heat tiers yard bond forms marks cloth pieces live checkup forging first land phone race devil deep long weeks grind crowd hostile shutdown daily books ten bosses lessons stroll gifts donate access powerboard update17 rejoin returning}"
JOBS="${TEST_JOBS:-$(nproc 2>/dev/null || echo 4)}"
[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || { echo "TEST_JOBS must be a positive integer"; exit 1; }
for name in $TESTS; do
  [ -f "tests/$name.luau" ] || { echo "Missing test: $name"; exit 1; }
done
run() {
  tools/bin/lune run "tests/$1" >"out/tests/$1.log" 2>&1
  echo $? >"out/tests/$1.code"
}
for name in $TESTS; do
  run "$name" &
  if [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; then
    # macOS ships Bash 3.2, which can only wait for a whole batch.
    if (( BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 3) )); then
      wait -n
    else
      wait
    fi
  fi
done
wait
BAD=""
for name in $TESTS; do
  echo "$name: $(grep -v "^  OK\|^$" "out/tests/$name.log" | tail -1 | cut -c1-160)"
  [ "$(cat "out/tests/$name.code")" = 0 ] || BAD="$BAD $name"
done
[ -z "$BAD" ] && echo "all passed" || { echo "FAILED:$BAD (see out/tests)"; exit 1; }
