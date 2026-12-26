extends Node
var g
var frame=0
var preview=false
var seen={}
func _ready():
 g=get_parent()
 preview=OS.get_cmdline_user_args().has("inspect")
 g.rng.seed=2006
 g.paired_seed=8204
func press(code):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=true
 g._unhandled_key_input(e)
func photo(label):
 await RenderingServer.frame_post_draw
 var dir="../Verification/" if preview else "../Media/"
 get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://"+dir+label+".png"))
func _process(_dt):
 frame+=1
 if frame==18:photo("Summer")
 if frame==65:press(KEY_C)
 if frame==120:press(KEY_SPACE)
 if frame==145:photo("Formation")
 if frame==172:press(KEY_C)
 if frame==232:press(KEY_C)
 if frame==237:press(KEY_V)
 if frame==238:press(KEY_SPACE)
 if frame in [520,1090,1670,2450,3190,4050]:press(KEY_Z)
 if frame>238:
  var label=""
  if g.state=="air" and g.play!=3 and g.air/g.duration>.48:label="Pass"
  if g.state=="live" and g.held!=g.qb and g.grip_time>0 and g.play!=3:
   if not seen.has("Catch"):seen["start"]=frame
   label="Catch"
  if label=="" and g.state=="live" and g.held!=g.qb and g.players[g.held].v.length()>4:label="Run"
  if g.contact and g.dead>.31:label="Contact"
  if g.kick.active and g.kick.phase=="flight":label="Kick"
  if g.state=="dead" and g.result.begins_with("TOUCHDOWN") and g.dead>.65:label="Six"
  if label!="" and not seen.has(label):
   photo(label)
   seen[label]=true
  if frame-seen.get("start",-500) in [1,2,3]:photo("follow%d"%(frame-seen.start))
  if g.returning and not seen.has("return"):
   photo("Return")
   seen["return"]=true
  if frame>=4350 and g.state=="dead" and g.dead>1.1:get_tree().quit()
  if g.state=="final":
   if not seen.has("end"):
    seen.end=frame
    photo("Final")
   if frame-seen.end>100:
    if frame>=3700:get_tree().quit()
    else:
     press(KEY_R)
     press(KEY_V)
     press(KEY_SPACE)
     seen.erase("end")
  if preview and frame>1030:get_tree().quit()
