#!/bin/sh
set -eu
cd "$(dirname "$0")/../Game"
mkdir -p ../Verification
engine="${GODOT:-godot}"
python3 -B ../Tests/test_pace_review.py
python3 -B ../Tests/test_evidence.py
if [ "$(uname -s)" = Darwin ]; then zsh ../Tests/launcher.zsh; fi
"$engine" --headless --import
"$engine" --headless --check-only -s opening.gd
run_case() {
  log="../Verification/$1${2:-}.log"
  test_id="$1"
  shift
  code=0
  "$engine" --headless --quit-after 600 -s "../Tests/$test_id.gd" "$@" >"$log" 2>&1 || code=$?
  cat "$log"
  if [ "$code" -ne 0 ] || grep -Eq 'SCRIPT ERROR|^FAIL( |ED)|^Failures [1-9]' "$log"; then exit 1; fi
}
for test in rules83 inputs83 special83 edge83 reads86 pressure help plant rematch fronts scoreboard integrity angles windows matrix ballskills reads responses matchups blocking pursuit leverage assist recovery counter pocket abuse drive_pressure repeat contact_lab drives keyboard; do
  echo "Testing $test"
  run_case "$test"
done
run_case drives -- close
