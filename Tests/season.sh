#!/bin/bash
# Use a separate output directory so archived validation sets remain immutable.
set -euo pipefail
cd "$(dirname "$0")/../Game"
engine="${GODOT:-godot}"
seed="${1:-7136501}"
[[ "$seed" =~ ^[1-9][0-9]{0,12}$ ]] || { echo "Specify a positive integer seed (up to 13 digits)"; exit 2; }
mkdir -p ../Verification
output=$(mktemp -d "../Verification/league.${seed}.XXXXXXXX")
echo "Season starts at $seed, saving to $output relative to Game"
"$engine" --headless --import > "$output/import.log" 2>&1
ids=()
for i in 0 250; do
 "$engine" --headless -s ../Tests/league.gd -- "$i" "$((i+250))" "$seed" rows unique >"$output/final$i.log" 2>&1 &
 ids+=("$!")
done
rc=0
for child in "${ids[@]}"; do wait "$child" || rc=1; done
if [[ $rc != 0 ]]; then echo "One or more games failed, inspect $output"; exit 1; fi
files=("$output"/final[0-9]*.log)
python3 -B ../Tests/report.py "$output" "${files[@]}"
python3 -B ../Tests/matchup_report.py "$output" "${files[@]}" | tee "$output/warnings.txt"
python3 -B ../Tests/contact_report.py "$output/Contacts.csv" "${files[@]}"
python3 -B ../Tests/formations.py "$output/Formations.csv" "${files[@]}"
python3 -B ../Tests/decisions.py "$output/Decisions.csv" "${files[@]}"
python3 -B ../Tests/validate_season.py "$seed" 500 "${files[@]}"
