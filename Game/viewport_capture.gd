extends RefCounted
# Explicit, bounded playtest recording. Only the game viewport is read.
# Stop at the final score or 4,500 JPEGs. Never enable for pacing tests.
const LIMIT=4500
const INTERVAL=66667
var last_title=""
var original=""
var directory=""
var log_file
var frame=0
var next_time=0
var prior=""
var busy=false

func begin(g):
 directory=ProjectSettings.globalize_path("res://../Verification/Field-%d-%d"%[int(Time.get_unix_time_from_system()),Time.get_ticks_msec()])
 if DirAccess.make_dir_recursive_absolute(directory)!=OK:return false
 log_file=FileAccess.open(directory+"/frames.csv",FileAccess.WRITE)
 if not log_file:return false
 log_file.store_csv_line(["frame","microseconds","state","user","side","drive","down","score","call","result"])
 original=g.get_window().title
 return true

func finish(g):
 if log_file:log_file.close()
 log_file=null
 g.get_window().title=original

func step(g):
 if busy:return
 var now=Time.get_ticks_usec()
 var label="kick" if g.kick.active and g.state=="set" else g.state
 var call=g.PLAYS[g.play] if g.user==g.side else g.CALLS[g.call]
 var status="Streetball REC | %s | %s | %s | %s | %s | %s"%[label,g.TEAMS[g.user],"offense" if g.user==g.side else "defense",call,str(g.score),g.result]
 if status!=last_title:
  g.get_window().title=status
  last_title=status
 if (((g.state=="set" and g.clock>1.) or (g.state=="dead" and g.dead>1.15)) and prior==status) or (now<next_time and prior==status):return
 next_time=now+INTERVAL
 prior=status
 busy=true
 await RenderingServer.frame_post_draw
 if not log_file:return
 var image=g.get_viewport().get_texture().get_image()
 if image.get_width()>1280:image.resize(1280,roundi(image.get_height()*1280./image.get_width()),Image.INTERPOLATE_BILINEAR)
 var ok=image.save_jpg(directory+"/%05d.jpg"%frame,.91)==OK
 if ok:
  log_file.store_csv_line([str(frame),str(now),label,str(g.user),str(g.side),str(g.drive),str(g.down),str(g.score),call,g.result])
  if frame%15==0:log_file.flush()
 frame+=1
 busy=false
 if not ok or frame>=LIMIT or g.state=="final":
  finish(g)
  g.capture=null
