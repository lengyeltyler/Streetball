extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.rng.seed=2003
 g.auto=true
 var errors=0
 var plays=0
 var misses=0
 var worst=0.
 var visible=0
 var targets={}
 var clips={}
 for side in 2:
  for flank in [-1,1]:
   for play in 4:
    for call in 4:
     g.drive=side
     g.new_drive()
     g.flank=flank
     g.play=play
     g.call=call
     g.set_play(true)
     g.close_view=OS.get_cmdline_user_args().has("close")
     g.present(0.)
     g.snap()
     var release=0.
     var target=-1
     for k in 3000:
      var previous=g.cam.position
      g._physics_process(1./60.)
      if g.state=="air" and target<0:
       target=g.pass_to
       targets[target]=targets.get(target,0)+1
       release=g.elapsed
      if g.state=="dead":break
      var pt=g.cam.unproject_position(g.ball.position)
      visible+=1
      if not Rect2(10,60,1260,578).has_point(pt):
       misses+=1
       clips[g.state]=clips.get(g.state,0)+1
      worst=maxf(worst,previous.distance_to(g.cam.position))
      for i in g.blocked:
       if g.blocked.get(g.blocked[i],-1)!=i:errors+=1
     if g.state!="dead" or not g.ball.position.is_finite():errors+=1
     if play==3 and target!=g.O[3]:errors+=1
     print("PLAY ",side," ",flank," ",play," ",call," ",target," %.2f "%release,g.result," %.1f"%(g.gain/g.Grid.Y))
     plays+=1
 print("Drives ",plays," errors ",errors," ball clipped ",misses,"/",visible," ",clips," peak camera step ",worst," targets ",targets)
 quit(errors)
