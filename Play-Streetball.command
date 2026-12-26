#!/bin/zsh
set -eu
cd "${0:A:h}/Game"
for godot in "$HOME/Downloads/Godot.app/Contents/MacOS/Godot" "/Applications/Godot.app/Contents/MacOS/Godot"; do
 if [[ -x "$godot" ]]; then
  export HOME="${PWD:h}/Runtime"
  mkdir -p "$HOME/Library/Application Support/Streetball83/shader_cache"
  if [[ ! -d .godot/imported ]] || [[ -z "$(find .godot/imported -name 'Marcus-Reed-v5*.scn' -print -quit)" ]]; then
   "$godot" --headless --path "$PWD" --import
  fi
  exec "$godot" --path "$PWD" "$@"
 fi
done
echo "Open Game/project.godot with Godot 4.8 and press Run Project."
exit 1
