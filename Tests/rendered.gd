extends SceneTree
var g
var frame=0
var stamp=0
var times=[]
var costs=[]
var calls=[]
var args
var started=0
var first=0
var prev=0
var states={}
func _initialize():call_deferred("run")
func run():
 args=OS.get_cmdline_user_args()
 if args[1]=="exact":
  root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
  root.content_scale_size=Vector2i(1920,1080)
 g=load("res://Opening.tscn").instantiate()
 root.add_child(g)
 if args[1]=="exact":g.hud.scale=Vector2.ONE*1.5
 g.rng.seed=2003
 g.auto=true
 g.paired_seed=8200
 g.reset_series(1)
 print("SETTINGS ",args," ",root.size," ",root.get_texture().get_size()," vsync ",DisplayServer.window_get_vsync_mode()," fps limit ",Engine.max_fps," seed ",g.paired_seed," speed ",g.speed_index," camera ",g.close_view)
 var last_us=0
 var hud=[]
 var memory=[]
 started=Time.get_ticks_usec()
 while true:
  await process_frame
  var now=Time.get_ticks_usec()
  if g.state=="final":g.paired_seed+=1;g.reset_series(0)
  if now-started<6000000:continue
  if stamp:
   costs.append((g.profile_us-last_us)*.001)
   hud.append(g.hud.draw_us*.001)
   if times.size()%600==0:memory.append(OS.get_static_memory_usage())
   times.append((now-stamp)*.001)
   calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
   if now-stamp>50000:states[g.state]=states.get(g.state,0)+1
  else:
   first=now
   prev=OS.get_static_memory_usage()
  last_us=g.profile_us
  stamp=now
  if now-first>=int(args[2])*1000000:break
 var worst=times.find(times.max())
 print("WORST frame / physics / last HUD ms ",[times[worst],costs[worst],hud[worst]])
 costs.sort()
 hud.sort()
 print("COSTS ",JSON.stringify([costs[costs.size()/2],costs[int(.99*costs.size())],costs.back(),hud[int(.99*hud.size())],memory]))
 times.sort()
 calls.sort()
 var n=times.size()
 print("RESULT ",JSON.stringify([args,n,n*1000000./(stamp-first),times[n/2],times[int(.95*n)],times[int(.99*n)],times.back(),states,calls[n/2],prev,OS.get_static_memory_usage(),g.recap.size()]))
 quit()
