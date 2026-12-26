#!/bin/zsh
set -eu
imports_ready() {
 local asset record line output
 for asset in Marcus-Reed-v5.glb cards/{01..10}.png; do
  record="$asset.import"
  [[ -f "$asset" && -f "$record" ]] || return 1
  output=""
  while IFS= read -r line; do
   if [[ "$line" == path=* ]]; then
    output="${line#*res://}"
    output="${output%\"}"
    break
   fi
  done < "$record"
  [[ -s "$output" && ! "$asset" -nt "$output" ]] || return 1
 done
 return 0
}
cd -P "${0:A:h}/Game"
for godot in "$HOME/Downloads/Godot.app/Contents/MacOS/Godot" "/Applications/Godot.app/Contents/MacOS/Godot"; do
 if [[ -x "$godot" ]]; then
  mkdir -p "${PWD:h}/Runtime"
  export HOME="$(cd -P "${PWD:h}/Runtime" && pwd -P)"
  mkdir -p "$HOME/Library/Application Support/Streetball86/shader_cache"
  if ! imports_ready; then
   "$godot" --headless --path "$PWD" --import
  fi
  exec "$godot" --path "$PWD" "$@"
 fi
done
echo "Open Game/project.godot with Godot 4.8 and press Run Project."
exit 1
