extends Node
var g
var frame=0
var caught=false
var entered=0
var snap=0
var run=0
var report
func _ready():
 g=get_parent()
 g.rng.seed=99
 report=FileAccess.open(ProjectSettings.globalize_path("res://../Verification/window.txt"),FileAccess.WRITE)
func key(k,p=true):
 var e=InputEventKey.new()
 e.keycode=k
 e.physical_keycode=k
 e.pressed=p
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func tap(k):
 key(k)
 key(k,false)
func photo(id):
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Media/"+id+".png"))
func _physics_process(_dt):
 frame+=1
 if frame==22:photo("Title")
 if frame==40:tap(KEY_SPACE)
 if frame==44:photo("Formation")
 if frame==50:tap(KEY_M)
 if frame==58:tap(KEY_M)
 if frame==62:tap(KEY_Z)
 if frame==66:tap(KEY_ESCAPE)
 if frame==77:photo("Controls")
 if frame==90:tap(KEY_ESCAPE)
 if frame==91:tap(KEY_K)
 if frame==94:photo("Kicker")
 if frame==96:tap(KEY_K)
 if frame==99:tap(KEY_SPACE)
 if frame==140:photo("Pocket")
 if frame==154:tap(KEY_2)
 if frame==170:
  key(KEY_D)
  key(KEY_SHIFT)
 if frame>100 and frame%10==0:report.store_line(str(frame," ",g.state," ",g.held," ",g.result," ",g.score))
 if frame>155 and g.state=="live" and g.held==1 and not caught:
  caught=true
  photo("Reception")
 if frame>155 and g.state=="dead" and g.dead>.8:
  key(KEY_D,false)
  key(KEY_SHIFT,false)
  if run==0:
   run+=1
   tap(KEY_SPACE)
   tap(KEY_LEFT)
   tap(KEY_SPACE)
   snap=frame
  elif run==1:
   run+=1
   tap(KEY_SPACE)
   tap(KEY_ESCAPE)
   tap(KEY_H)
   tap(KEY_RIGHT)
   tap(KEY_SPACE)
   tap(KEY_RIGHT)
   tap(KEY_SPACE)
   entered=frame
 if run==1 and frame==snap+86:
  key(KEY_D)
  tap(KEY_Q)
 if run==2:
  if frame==entered+43:tap(KEY_TAB)
  if frame==entered+72:photo("Defense")
  if frame==entered+140:tap(KEY_F)
  if frame>entered+180:
   report.close()
   get_tree().quit()
