#!/bin/zsh
# macOS. Run in the foreground with no editor, recorder or league jobs competing.
set -eu
set -o pipefail
zmodload zsh/datetime
tools="${0:A:h}"
root="${tools:h}"
if [[ "${root:t}" == Verification ]]; then root="${root:h}"; fi
cd -P "$root/Game"
root="${PWD:h}"
engine="${GODOT:-$HOME/Downloads/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine=/Applications/Godot.app/Contents/MacOS/Godot; fi
if [[ ! -x "$engine" ]]; then
 echo "Set GODOT to an executable Godot 4.8 path."
 exit 2
fi
mkdir -p "$root/Verification"
trial=$(mktemp -d "$root/Verification/pacing.XXXXXXXX")
mkdir -p "$trial/Runtime"
export HOME="$(cd -P "$trial/Runtime" && pwd -P)"
echo "Saving results to $trial"
if [[ ! -d .godot/imported ]] || [[ -z "$(find .godot/imported -name 'Marcus-Reed-v5*.scn' -print -quit)" ]]; then
 "$engine" --headless --import > "$trial/import.log" 2>&1
fi
"$engine" --headless -s "$tools/cache_probe.gd" 2>&1 | tee "$trial/preflight.log"
cache_inventory() {
 local -a files
 files=("$HOME"/Library/Application\ Support/*/shader_cache/**/*.cache(N.))
 local bytes=0 file
 for file in "${files[@]}"; do
  bytes=$((bytes+$(stat -f %z "$file")))
 done
 echo "CACHE $1 ${#files[@]} $bytes"
}
run_profile() {
 local name="$1" sync="$2" viewport="$3" seconds="$4"
 local logfile="$trial/$name.log"
 local -a flags extra
 flags=()
 extra=()
 if [[ $sync == uncapped ]]; then flags+=(--disable-vsync); fi
 if [[ $viewport == exact ]]; then flags+=(--resolution 1920x1080); else flags+=(--maximized); fi
 if [[ $name == dummy ]]; then flags+=(--audio-driver Dummy); fi
 if [[ $name == camera ]]; then extra+=(camera drill); fi
 echo "Running $name, $seconds seconds plus startup"
 cache_inventory before > "$logfile"
 (pmset -g therm || true) >> "$logfile" 2>&1
 echo "LAUNCH $EPOCHREALTIME" >> "$logfile"
 STREETBALL_LAUNCHED="$EPOCHREALTIME" /usr/bin/caffeinate -di "$engine" "${flags[@]}" -s "$tools/rendered.gd" -- "$sync" "$viewport" "$seconds" "${extra[@]}" >> "$logfile" 2>&1
 cache_inventory after >> "$logfile"
 (pmset -g therm || true) >> "$logfile" 2>&1
 if grep -q 'SCRIPT ERROR' "$logfile" || ! grep -q '^RESULT ' "$logfile"; then
  echo "Invalid run. Check $logfile"
  exit 1
 fi
 grep -E '^(CACHE |DEVICE |STARTUP |RESULT |WARNING|ERROR)' "$logfile"
}
case "${1:-full}" in
 preflight) cache_inventory before; exit 0 ;;
 native) run_profile native uncapped native 25; exit 0 ;;
 smoke) run_profile smoke normal exact 3; exit 0 ;;
 reverse)
  run_profile uncapped uncapped exact 215
  run_profile normal normal exact 215
  ;;
 gates|full)
  run_profile normal normal exact 215
  run_profile warm normal exact 20
  run_profile uncapped uncapped exact 215
  ;;
 diagnostics) run_profile warm normal exact 20 ;;
 *) echo "Choose full, gates, reverse, diagnostics, preflight, native or smoke"; exit 2 ;;
esac
if [[ "${1:-full}" == full || "${1:-full}" == diagnostics ]]; then
 run_profile dummy uncapped exact 25
 run_profile retina uncapped retina 25
 run_profile native uncapped native 25
 run_profile camera uncapped exact 25
fi
echo "Results saved to $trial"
if [[ -e "$trial/normal.log" ]]; then
 if [[ -e "$tools/pace_review.py" ]]; then
  PYTHONPATH="$root/Tests" python3 -B "$tools/pace_review.py" "$trial" > "$trial/summary.txt" || {
   echo "Performance review required. See $trial/summary.txt"
   exit 1
  }
  echo "Detailed timings in $trial/summary.txt"
 else
  python3 "$root/Tests/pacing.py" "$trial/normal.log" "$trial/uncapped.log"
 fi
fi
