extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.auto=true
 g.sounds.sound_on=false
 var baseline={}
 var errors=0
 var count=0
 for cap in [30,60,90,120,0]:
  Engine.max_fps=cap
  var started=Time.get_ticks_usec()
  var frames=0
  for team in 2:
   for orientation in [-1,1]:
    # Rotate camera and pace across the paired display trials.
    g.close_view=(team==0) != (cap in [30,90])
    g.speed_index=(team+[30,60,90,120,0].find(cap))%3
    g.orientation=orientation
    g.paired_seed=63705
    g.reset_series(team)
    g.play=1
    g.call=0
    g.flank=1
    g.set_play(true)
    g.snap()
    while g.state!="dead":
     await process_frame
     frames+=1
     if g.sim_tick>1200:quit(2);return
    var key=Vector2i(team,orientation)
    var result=[g.result,g.held,g.gain,g.elapsed,g.score.duplicate(),g.coverage.decision]
    if not baseline.has(key):baseline[key]=result
    if baseline[key]!=result:
     errors+=1
     print("FAIL ",key," ",result," expected ",baseline[key])
    count+=1
  print("DISPLAY ",cap," measured ",frames*1000000./(Time.get_ticks_usec()-started)," failures ",errors)
 print("RENDERED ",count," failures ",errors)
 quit(errors)
