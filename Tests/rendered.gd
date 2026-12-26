extends SceneTree
# Run from Game with -s ../Tests/rendered.gd -- normal exact 150
# or --disable-vsync -s ../Tests/rendered.gd -- uncapped retina 150.
# Keep the original RESULT/COSTS rows. Emit details only after timing ends.
const WARMUP_US = 6000000
var g
var args
var started = 0
var pre = 0
var post = 0
var first_post = 0
var launch = 0.
var wall_to_first = 0.
var focus_changes = 0
var measurements = {}
var costs = PackedFloat64Array()
var hud = PackedFloat64Array()
var calls = PackedInt32Array()
var samples = []
var outliers = []
var games = []
var stalls = {}
var frames = 0
var completed = 0

func _initialize():
 call_deferred("run")

func before_draw():
 pre = Time.get_ticks_usec()

func after_draw():
 post = Time.get_ticks_usec()
 if first_post == 0:
  first_post = post
  if launch > 0.:
   wall_to_first = (Time.get_unix_time_from_system()-launch)*1000.

func changed():
 focus_changes += 1

func record(label, ms):
 if not measurements.has(label):
  measurements[label] = PackedFloat64Array()
 measurements[label].append(ms)

func stats(values):
 var n = values.size()
 values.sort()
 return [n, values[n/2], values[int(.95*n)], values[int(.99*n)], values[n-1]]

func memory_sample(now):
 return [(now-started)*.001, OS.get_static_memory_usage(),
  int(Performance.get_monitor(Performance.OBJECT_COUNT)),
  int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
  int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))]

# Prescribed fourth-down endings. These are never part of the full-game gates.
# Keep all ten athletes and use the actual release, contact, score and rematch.
func closing_drive(index):
 g.drive = 3
 g.new_drive()
 g.down = 4
 g.score[1-g.side] = 14
 g.line = (g.Grid.GOAL-17.*g.Grid.Y)*g.dir
 g.goal = g.Grid.GOAL*g.dir
 g.play = 0
 g.call = 0
 g.flank = 1
 g.set_play(true)
 g.state = "live"
 g.elapsed = 2.5
 var r = g.players[g.O[1]]
 var axis = Vector3.RIGHT*g.dir
 if index%2 == 0:
  g.held = g.qb
  g.pass_to = r.num
  g.release_kind = 2
  g.nodes[0] = 2
  r.reset_to(g.point(18.*g.Grid.Y,-3.), axis)
  r.v = axis*3.
  g.release()
 else:
  g.held = r.num
  g.committed = true
  var p = g.players[g.D[1]]
  var h = g.players[g.D[2]]
  r.reset_to(g.point(6.,0.), axis)
  p.reset_to(r.position+axis*.54, -axis)
  h.reset_to(r.position+Vector3.FORWARD*.83, Vector3.BACK)
  r.v = axis*4.
  p.v = -axis*5.
  h.v = Vector3.BACK*4.
  g.collisions()
 g.present(0.)

func run():
 launch = float(OS.get_environment("STREETBALL_LAUNCHED"))
 args = OS.get_cmdline_user_args()
 if args.size() < 3 or args[0] not in ["normal", "uncapped"] or args[1] not in ["exact", "retina", "native"] or int(args[2]) < 1:
  printerr("Pass normal|uncapped exact|retina|native SECONDS [camera] [drill]")
  quit(2)
  return
 if args[1] == "exact":
  root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
  root.content_scale_size = Vector2i(1920, 1080)
 elif args[1] == "native":
  root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
  root.content_scale_size = DisplayServer.screen_get_size(root.current_screen)
 var load_begin = Time.get_ticks_usec()
 var scene = load("res://Opening.tscn")
 var instantiate_begin = Time.get_ticks_usec()
 g = scene.instantiate()
 var ready_begin = Time.get_ticks_usec()
 root.add_child(g)
 if args[1] == "exact":
  g.hud.scale = Vector2.ONE * 1.5
 elif args[1] == "native":
  g.hud.scale = Vector2.ONE * minf(root.content_scale_size.x/1280.,root.content_scale_size.y/720.)
 g.rng.seed = 2003
 g.auto = true
 g.paired_seed = 8200
 g.reset_series(1)
 var drill = args.has("drill")
 if drill:
  closing_drive(0)
 var ready_end = Time.get_ticks_usec()
 root.focus_entered.connect(changed)
 root.focus_exited.connect(changed)
 root.size_changed.connect(changed)
 RenderingServer.frame_pre_draw.connect(before_draw)
 RenderingServer.frame_post_draw.connect(after_draw)
 print("SETTINGS ",args," ",root.size," ",root.get_texture().get_size()," vsync ",DisplayServer.window_get_vsync_mode()," fps limit ",Engine.max_fps," seed ",g.paired_seed," speed ",g.speed_index," camera ",g.close_view)
 print("DEVICE ", JSON.stringify({"godot":Engine.get_version_info().string,
   "os":OS.get_name(), "version":OS.get_version(), "display":DisplayServer.get_name(),
   "screen":str(DisplayServer.screen_get_size(root.current_screen)),
   "scale":DisplayServer.screen_get_scale(root.current_screen),
   "hz":DisplayServer.screen_get_refresh_rate(root.current_screen),
   "audio":AudioServer.get_driver_name(), "gpu":RenderingServer.get_video_adapter_name(),
   "renderer":RenderingServer.get_current_rendering_method(),
   "window":str(root.size), "viewport":str(root.get_texture().get_size()),
   "vsync":DisplayServer.window_get_vsync_mode(), "cap":Engine.max_fps}))
 var first = 0
 var stamp = 0
 var before = 0
 var last_us = 0
 var last_tick = 0
 var last_audio = 0
 var last_change = 0
 var last_state = ""
 var next_sample = 0
 var next_camera = 3000000
 var camera_at = -1000000
 var game_start = 0
 var prior_plays = 0
 var prior_long = false
 var prior_group = false
 var prior_reset = false
 var last_size = root.get_texture().get_size()
 var resized = 0
 var max_ms = 0.
 var worst = []
 var close_test = args.has("camera")
 var duration = int(args[2])*1000000
 started = Time.get_ticks_usec()
 game_start = started
 while true:
  await process_frame
  var now = Time.get_ticks_usec()
  if stamp:
   var ms = (now-stamp)*.001
   var physics = (g.profile_us-last_us)*.001
   var cue = (g.sounds.audio_us-last_audio)*.001
   var valid_draw = stamp <= pre and pre <= post and post <= now
   var prep = (pre-stamp)*.001 if valid_draw else -1.
   var draw = (post-pre)*.001 if valid_draw else -1.
   var tail = (now-post)*.001 if valid_draw else -1.
   var draws = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
   var hud_ms = g.hud.draw_us*.001
   if first:
    record("measured", ms)
    record(("ending_%d" if drill else "game_%d") % (completed+1), ms)
    if now-first <= 20000000:
     record("first_20s", ms)
    if cue > 0.:
     record("cue_cpu", cue)
    if valid_draw:
     record("process_to_pre_draw", prep)
     record("pre_to_post_draw", draw)
     record("post_draw_to_process", tail)
    if prior_group:
     record("assisted_tackle", ms)
    if prior_long:
     record("pass_15yd_plus", ms)
    if now-camera_at <= 500000:
     record("camera_toggle_500ms", ms)
    if prior_reset:
     record("rematch_frame", ms)
    if ms > max_ms:
     max_ms = ms
     worst = [ms, physics, hud_ms]
    if root.get_texture().get_size() != last_size:
     resized += 1
     last_size = root.get_texture().get_size()
    costs.append(physics)
    hud.append(hud_ms)
    calls.append(draws)
    if ms > 50:
     stalls[last_state] = stalls.get(last_state, 0)+1
   else:
    record("startup", ms)
   if ms > 50:
    outliers.append({"startup":first==0, "frame":frames, "since_start_ms":(now-started)*.001,
     "interval_ms":ms, "process_to_pre_ms":prep, "pre_to_post_ms":draw, "post_to_process_ms":tail,
     "physics_ms":physics, "cue_cpu_ms":cue, "last_hud_ms":hud_ms, "draws":draws, "ticks":g.sim_tick-last_tick,
     "from":last_state, "to":g.state, "seed":g.paired_seed, "reset":prior_reset, "close":g.close_view,
     "focus":root.has_focus(), "focus_or_resize_event":focus_changes!=last_change,
     "assisted_tackle":prior_group, "deep_pass":prior_long})
  if not first and now-started >= WARMUP_US:
   first = now
   before = OS.get_static_memory_usage()
  if now >= next_sample:
   samples.append(memory_sample(now))
   if samples.size()%6==1:
    print("PROGRESS ", (now-started)/1000000, " s, frames ",frames," state ",g.state," seed ",g.paired_seed)
   next_sample = now+5000000
  stamp = now
  frames += 1
  if first and now-first >= duration:
   break
  prior_reset = g.state == "final"
  if prior_reset:
   games.append([g.paired_seed, g.recap.size(), (now-game_start)*.001])
   completed += 1
   prior_plays += g.recap.size()
   g.paired_seed += 1
   var begin_reset = Time.get_ticks_usec()
   g.reset_series(1-g.opener)
   if first:
    record("reset_series_cpu", (Time.get_ticks_usec()-begin_reset)*.001)
   if drill:
    closing_drive(completed)
   game_start = now
  if first and close_test and now-first >= next_camera:
   g.close_view = not g.close_view
   next_camera += 3000000
   camera_at = now
  last_state = g.state
  last_tick = g.sim_tick
  last_audio = g.sounds.audio_us
  last_us = g.profile_us
  last_change = focus_changes
  prior_long = g.state == "air" and g.play != 3 and absf(g.landing.x-g.launch.x) >= 15.*g.Grid.Y
  prior_group = g.contact != null and "helper" in g.contact and g.contact.helper != null
 var after = OS.get_static_memory_usage()
 samples.append(memory_sample(stamp))
 print("STARTUP ", JSON.stringify({"launch_to_first_post_draw_ms":wall_to_first,"engine_to_script_ms":load_begin*.001,
  "load_ms":(instantiate_begin-load_begin)*.001,"instantiate_ms":(ready_begin-instantiate_begin)*.001,
  "ready_and_reset_ms":(ready_end-ready_begin)*.001,"engine_to_first_post_draw_ms":first_post*.001}))
 print("SESSION ",JSON.stringify({"prescribed_endings":drill,"complete":games,"last_seed":g.paired_seed,"last_plays":g.recap.size(),
  "focus_or_resize_events":focus_changes,"viewport_changes":resized,"last_viewport":str(last_size)}))
 print("WORST frame / physics / last HUD ms ", worst)
 var memory = []
 for sample in samples:
  memory.append(sample[1])
 print("MEMORY ", JSON.stringify(samples))
 var c = stats(costs)
 var h = stats(hud)
 var d = stats(calls)
 print("COSTS ",JSON.stringify([c[1],c[3],c[4],h[3],memory]))
 var windows = {}
 for k in measurements:
  windows[k] = stats(measurements[k])
 print("WINDOWS ", JSON.stringify(windows))
 for row in outliers:
  print("OUTLIER ",JSON.stringify(row))
 var t = windows.measured
 print("RESULT ",JSON.stringify([args,t[0],t[0]*1000000./(stamp-first),t[1],t[2],t[3],t[4],stalls,d[1],before,after,prior_plays+g.recap.size()]))
 quit()
