extends "res://walkthrough.gd"
var contact_frame=0
var count=0
func _ready():
 g=get_parent()
 g.rng.seed=2003
func _physics_process(_dt):
 frame+=1
 if frame==3:tap(KEY_SPACE)
 if frame==5:
  g.hud.hide()
  g.cam.position=Vector3(0,62,36)
  g.cam.look_at(Vector3.ZERO)
  g.cam.fov=44.
 if frame==6:
  g.set_physics_process(false)
  g.cam.position=Vector3(0,62,36)
  g.cam.look_at(Vector3.ZERO)
  g.cam.fov=44.
 if frame==9:photo("FullField")
 if frame==12:
  g.hud.show()
  g.cam.fov=41.
  g.set_physics_process(true)
  tap(KEY_C)
 if frame>=14 and frame<54 and frame%4==2:
  photo("Card%02d"%(g.show_card+1))
 if frame>=16 and frame<53 and frame%4==0:tap(KEY_RIGHT)
 if frame==54:tap(KEY_C)
 if frame==57:
  g.line=g.Grid.GOAL-15.*g.Grid.Y
  g.goal=g.Grid.target(g.line,g.dir)
  g.down=4
  g.set_play(true)
  tap(KEY_K)
 if frame==60:photo("Range")
 if frame==62:tap(KEY_SPACE)
 if frame==115:photo("Power")
 if frame==118:tap(KEY_SPACE)
 if frame==150:photo("Aim")
 if frame==153:tap(KEY_SPACE)
 if g.state=="kick" and g.kick.phase=="flight" and g.kick.time>.5 and not caught:
  photo("Flight")
  caught=true
 if frame==440:
  g.auto=true
  g.paired_seed=8200
  g.reset_series()
 if frame>440:
  if g.state=="dead" and g.contact:
   contact_frame+=1
   if contact_frame<=46:
    photo("Wrap%d-%02d"%[count,contact_frame])
   if contact_frame==47 and count==1:get_tree().quit()
  elif contact_frame>0:
   count+=1
   contact_frame=0
   g.close_view=true
