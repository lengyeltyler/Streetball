extends SceneTree
# Headless preflight, mirrors Godot 4.8's GLES3 user:// directory entry.
func _initialize():
 var folder = DirAccess.open("user://")
 if folder == null:
  printerr("CACHE_PROBE missing user root")
  quit(1)
  return
 var entry = folder.change_dir("shader_cache")
 var created = OK
 if entry != OK:
  created = folder.make_dir("shader_cache")
  if created == OK:
   entry = folder.change_dir("shader_cache")
 var valid = entry == OK and folder.get_current_dir() == "user://shader_cache"
 var writable = false
 if valid:
  var sentinel = "user://shader_cache/.pacing-%s-%s.tmp" % [OS.get_process_id(),Time.get_ticks_usec()]
  var file = FileAccess.open(sentinel, FileAccess.WRITE)
  if file != null:
   file.store_string("Streetball")
   file.close()
   writable = FileAccess.get_file_as_string(sentinel) == "Streetball"
   if folder.remove(sentinel.get_file()) != OK:
    writable = false
 print("CACHE_PROBE ",JSON.stringify({"canonical":OS.get_user_data_dir().simplify_path() == OS.get_user_data_dir(),
  "entry":entry,"creation":created,"correct_directory":valid,"writable":writable}))
 quit(int(not valid or not writable))
