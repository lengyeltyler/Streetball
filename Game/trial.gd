extends Node
var g
var saved=false
var elapsed=0.
var last=0
var timings=[]
var calls=[]
var memory=[]
var mode=""
var directory=""
var count=0
var spikes={}
var longest=0.
var events=[]
var samples=[]
var where=""
func _ready():
 g=get_parent()
 mode=OS.get_cmdline_user_args()[0]
 directory=ProjectSettings.globalize_path("res://../Verification/")
 DirAccess.make_dir_recursive_absolute(directory)
 if mode=="native":
  get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
  get_window().content_scale_size=Vector2i(1920,1080)
  g.hud.scale=Vector2.ONE*1.5
 g.rng.seed=2003
 g.auto=true
 g.paired_seed=8200
 g.reset_series(1)
 print("TRIAL ",mode," ",OS.get_processor_name())
func _process(dt):
 elapsed+=dt
 if mode=="native" and OS.get_cmdline_user_args().has("photo") and elapsed>12. and not saved:
  saved=true
  get_viewport().get_texture().get_image().save_png(directory+"viewport.png")
  last=0
 var t=Time.get_ticks_usec()
 if elapsed>2. and last:
  timings.append((t-last)*.001)
  if timings.back()>25.:spikes[g.state]=spikes.get(g.state,0)+1
  var physics=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.
  var frame_ms=Performance.get_monitor(Performance.TIME_PROCESS)*1000.
  var draw=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
  samples.append([timings.back(),physics,frame_ms,draw,g.profile_us,g.hud.draw_us,g.sounds.audio_us])
  if timings.back()>25.:
   events.append(str(elapsed," ",g.state," ",g.result," ",samples.back()," ",OS.get_static_memory_usage()," ",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)))
  if timings.back()>longest:
   longest=timings.back()
   where=str(g.state," ",g.elapsed," ",g.result)
  calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
  memory.append(OS.get_static_memory_usage()/1048576.)
 g.profile_us=0
 g.sounds.audio_us=0
 g.hud.draw_us=0
 last=t
 if g.state=="final":
  count+=1
  print("COMPLETED ",count," ",elapsed," ",g.score," ",g.recap.size())
  g.paired_seed+=1
  g.reset_series((count+1)%2)
 if (elapsed>182. and count>=2) or elapsed>362. or (mode=="native" and elapsed>200.) or (mode=="followup" and elapsed>52.):
  var f=FileAccess.open(directory+mode+".txt",FileAccess.WRITE)
  f.store_line(str(OS.get_processor_name()," ",RenderingServer.get_video_adapter_name()," ",get_window().size," viewport ",get_viewport().get_texture().get_size()," scale ",get_viewport().scaling_3d_scale))
  f.store_line(str("samples ",timings.size()," fps ",timings.size()*1000./timings.reduce(func(a,b):return a+b)," games ",count," plays in progress ",g.recap.size()))
  f.store_line(str("MB first last ",memory.front()," ",memory.back()))
  for data in [timings,calls,memory]:
   data.sort()
   f.store_line(str("median p95 p99 max ",data[data.size()/2]," ",data[int(data.size()*.95)]," ",data[int(data.size()*.99)]," ",data.back()))
  f.store_line(str("frames >25ms ",spikes," longest ",where," VRAM estimate MB ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.))
  f.close()
  var report=FileAccess.open(directory+mode+"-profile.txt",FileAccess.WRITE)
  report.store_line("sec state result [wall_ms,engine_physics_ms,engine_process_ms,calls,script_tick_us,draw_commands_us,cue_us] bytes resources")
  for event in events:report.store_line(event)
  for i in 7:
   var data=[]
   for row in samples:data.append(row[i])
   data.sort()
   report.store_line(str(i," p50 p95 p99 max ",data[data.size()/2]," ",data[int(data.size()*.95)]," ",data[int(data.size()*.99)]," ",data.back()))
  report.close()
  get_tree().quit()
