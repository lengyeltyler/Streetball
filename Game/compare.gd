extends "res://walkthrough.gd"
var label=""
func _ready():
 g=get_parent()
 g.rng.seed=903
 label=str(g.Grid.LENGTH)
func _physics_process(_dt):
 frame+=1
 if frame==2:tap(KEY_SPACE)
 if frame==4:
  g.set_physics_process(false)
  g.hud.hide()
 if frame>=4 and frame<10:
  g.cam.position=Vector3(0,79,48)
  g.cam.look_at(Vector3.ZERO)
  g.cam.fov=44.
 if frame==8:photo("Field"+label)
 if frame==11:
  g.hud.show()
  g.set_physics_process(true)
  g.set_play(true)
 if frame==19:photo("Set"+label)
 if frame==26:tap(KEY_SPACE)
 if frame==85:tap(KEY_2)
 if frame==110:photo("Throw"+label)
 if frame==148:tap(KEY_Z)
 if frame==174:photo("Follow"+label)
 if frame==260:get_tree().quit()
