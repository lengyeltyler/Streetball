#!/bin/sh
set -eu
cd "$(dirname "$0")/../Game"
engine="${GODOT:-godot}"
mkdir -p ../Verification
python3 -B ../Tests/test_pace_review.py
python3 -B ../Tests/test_evidence.py
"$engine" --headless --import >../Verification/ci-import.log 2>&1
for name in rules83 reads reads86 pressure help plant rematch fronts scoreboard drive_pressure integrity angles windows ballskills; do
  log="../Verification/ci-$name.log"
  "$engine" --headless --quit-after 600 -s "../Tests/$name.gd" >"$log" 2>&1 || { cat "$log"; exit 1; }
  cat "$log"
  if grep -Eq 'SCRIPT ERROR|^FAIL( |ED)' "$log"; then exit 1; fi
  grep -q '^Failures 0' "$log"
done
