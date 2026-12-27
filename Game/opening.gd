extends "res://series.gd"

var profile_us=0
var capture=null
var lobby=false
var slot=0
var porch_time=0.
var poster
var portrait=false

func _ready():
 super()
 var args=OS.get_cmdline_user_args()
 if not args.is_empty() and args[0] not in ["compare","reel","inspect","walk","field=60","field=70","field=80","field=100"]:return
 poster=preload("res://poster.gd").new()
 poster.g=self
 add_child(poster)
 open_lobby()
 if args.has("compare"):add_child(preload("res://compare.gd").new())
 elif args.has("inspect"):add_child(preload("res://review82.gd").new())
 elif args.has("walk"):add_child(preload("res://walkthrough.gd").new())
 elif args.has("reel"):add_child(preload("res://capture.gd").new())

func open_lobby():
 lobby=true
 paused=false
 auto=false
 show_card=-1
 hud.hide()
 poster.show()
 for item in [ball,shadow,marker,stripe]:item.hide()
 stage()

func stage():
 for p in players:
  p.visible=p.num==slot+5*user
  p.ring.hide()
  if p.visible:
   p.reset_to(Vector3(3.85,0,-Grid.W+7.45),Vector3(-.33,0,.94).normalized())
   p.advance_motion(0.,ZERO,false,ZERO,false,false,1.)
 porch_camera()
 poster.queue_redraw()

func porch_camera():
 var p=players[slot+5*user]
 var depth=(1.99 if portrait else 3.48)*p.profile.height
 var center=p.position+Vector3(-.26*depth,(.938 if portrait else .55)*p.profile.height,0.)
 cam.fov=38.
 cam.position=center+Vector3(.29*sin(porch_time*.38),.055 if portrait else -.12,depth)
 cam.look_at(center)

func _physics_process(dt):
 if not lobby:
  var t=Time.get_ticks_usec()
  super(dt)
  profile_us+=Time.get_ticks_usec()-t
  if capture:capture.step(self)
  return
 porch_time+=dt
 players[slot+5*user].advance_motion(dt,ZERO,false,ZERO,false,false,1.)
 porch_camera()

func _unhandled_key_input(e):
 if not e.pressed or e.echo:return
 if not lobby:
  if e.keycode==KEY_F9 and DisplayServer.get_name()!="headless":
   if capture:
    capture.finish(self)
    capture=null
   elif state!="final":
    capture=preload("res://viewport_capture.gd").new()
    if not capture.begin(self):
     capture=null
     note("Recording unavailable")
   return
  if e.keycode==KEY_H and (paused or state=="final") and poster!=null:
   if capture:
    capture.finish(self)
    capture=null
   open_lobby()
  else:super(e)
  return
 match e.keycode:
  KEY_SPACE,KEY_ENTER,KEY_KP_ENTER:
   lobby=false
   poster.hide()
   hud.show()
   for p in players:p.show()
   for item in [ball,marker,stripe]:item.show()
   play=0
   call=0
   reset_series()
   sounds.cue("catch")
   return
  KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D:
   user=1-user
   slot=0
   stage()
  KEY_UP,KEY_W,KEY_DOWN,KEY_S:
   slot=posmod(slot+(-1 if e.keycode in [KEY_UP,KEY_W] else 1),5)
   stage()
  KEY_C:
   portrait=not portrait
   porch_camera()
  KEY_T:speed_index=(speed_index+1)%3
  KEY_N:sounds.sound_on=not sounds.sound_on
  KEY_Z:close_view=not close_view
  KEY_P,KEY_F7:
   get_tree().change_scene_to_file("res://Practice.tscn")
   return
  KEY_F8:
   if DisplayServer.get_name()!="headless":photograph()
   return
  _:return
 sounds.cue("cut")
 poster.queue_redraw()

