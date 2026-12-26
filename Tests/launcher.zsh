#!/bin/zsh
# Exercise the normal launcher with a recording stub, without invoking the GUI.
set -eu
project="${0:A:h:h}"
trial="$(mktemp -d "${TMPDIR:-/tmp}/streetball-launch.XXXXXXXX")"
trap 'rm -rf -- "$trial"' EXIT
export HOME="$trial/fake"
export TRIAL_LOG="$trial/launches"
bin="$HOME/Downloads/Godot.app/Contents/MacOS"
mkdir -p "$bin" "$trial/Game/cards" "$trial/Game/.godot/imported"
cp "$project/Play-Streetball.command" "$trial/"
cat > "$bin/Godot" <<'STUB'
#!/bin/zsh
set -eu
[[ -d "$HOME/Library/Application Support/Streetball86/shader_cache" ]]
[[ "$HOME" == "$(cd -P ../Runtime && pwd -P)" ]]
if [[ "$1" == --headless ]]; then echo import; else echo play; fi >> "$TRIAL_LOG"
STUB
chmod +x "$bin/Godot"
cd "$trial/Game"
for file in Marcus-Reed-v5.glb cards/{01..10}.png; do
 cp "$project/Game/$file.import" "$file.import"
 echo asset > "$file"
 touch -t 200307041700 "$file"
 output=$(sed -n 's|^path="res://\(.*\)"$|\1|p' "$file.import")
 [[ "$output" == .godot/imported/* && "$output" != *..* ]]
 echo cached > "$output"
done
launch() {
 : > "$TRIAL_LOG"
 ../Play-Streetball.command
 [[ "$(paste -sd, "$TRIAL_LOG")" == "$1" ]] || { echo "FAIL launcher expected $1"; exit 1; }
}
launch play
touch -t 203707041700 cards/10.png
launch import,play
touch -t 200307041700 cards/10.png
: > "$output"
launch import,play
echo cached > "$output"
rm cards/01.png.import
launch import,play
echo "PASS canonical runtime, complete, stale, empty and missing import"
