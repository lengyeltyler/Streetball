extends "keys.gd"
# Drive the same production update from synthetic render clocks. Uncapped
# follows a deterministic irregular schedule, not a GPU measurement.
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 var count=0
 var worst=0.
 for team in 2:
  for mirror in [-1,1]:
   var baseline=[]
   for speed in 3:
    for camera in [false,true]:
     for fps in [30,60,90,120,0]:
      g.speed_index=speed
      g.orientation=mirror
      g.close_view=camera
      g.paired_seed=63705
      g.reset_series(team)
      g.play=1
      g.call=0
      g.flank=1
      g.set_play(true)
      g.snap()
      var accumulator=0.
      var steps=0
      var sample=[]
      for frame in 4000:
       accumulator+=1./float(fps if fps else [142,57,192,83][frame%4])
       while accumulator+1e-9>=1./60.:
        accumulator-=1./60.
        var prior=g.sim_tick
        ticks(1)
        if g.sim_tick!=prior:
         steps+=1
         var snap=[g.state,g.held,g.pass_to,g.ball.position,g.score.duplicate(),g.result,g.gain if g.state=="dead" else 0.]
         for p in g.players:snap.append(p.position)
         sample.append(snap)
        if g.state=="dead":break
       if g.state=="dead":break
      if baseline.is_empty():baseline=sample
      var same=baseline.size()==sample.size()
      for n in mini(sample.size(),baseline.size()):
       for j in sample[n].size():
        var expected=baseline[n][j]
        var actual=sample[n][j]
        if expected is Vector3:
         var gap=expected.distance_to(actual)
         worst=maxf(worst,gap)
         if not is_finite(gap) or gap>.001:
          if same:print("DRIFT ",n," column ",j," ",expected," ",actual)
          same=false
        elif j==6:
         if not is_finite(actual) or absf(expected-actual)>.001:same=false
        elif expected!=actual:same=false
      if g.state!="dead" or not same:
       print("FAIL clock ",[team,mirror,speed,camera,fps,steps,baseline.size()])
       errors+=1
      count+=1
 print("CLOCK ",count," failures ",errors," peak position difference (m) ",worst)
 quit(errors)
