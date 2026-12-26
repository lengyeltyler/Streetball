extends SceneTree
# Matched sweep probe, both flanks and all four calls. Diagnostic only.
# Run from Game with --headless -s ../Tests/sweep_breaks.gd
func _initialize():call_deferred("run")
func run():
 var g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 for side in 2:
  var tally={"plays":0,"breaks":0,"long":0,"long_after_break":0,"miss":0,"glance":0,"spin_min_s":INF,"spin_max_s":0.}
  for flank in [-1,1]:
   for call in 4:
    for rep in 8:
     g.reset_series(side)
     g.rng.seed=200329+rep+call*8
     g.drive=0
     g.new_drive()
     assert(g.side==side)
     g.flank=flank
     g.play=3
     g.call=call
     g.set_play(true)
     g.snap()
     var after=0.
     var escaped=false
     var help_ahead=5
     var missed=false
     var glance=false
     var who=-1
     for k in 3000:
      g._physics_process(1./60.)
      if g.state=="dead":break
      if g.engage.last=="miss":missed=true
      if g.engage.last=="glance":glance=true
      if not escaped and g.engage.last=="break":
       escaped=true
       var runner=g.players[g.held]
       if runner.act=="Spin Move":
        tally.spin_min_s=minf(tally.spin_min_s,runner.age)
        tally.spin_max_s=maxf(tally.spin_max_s,runner.age)
       after=g.players[g.held].position.x
       who=g.engage.struggles[-1].id
       help_ahead=0
       for n in g.D:
        if n!=who and (g.players[n].position.x-after)*g.dir>0. and not g.blocked.has(n):help_ahead+=1
     if g.state!="dead":quit(1);return
     var yards=g.gain/g.Grid.Y
     var td=g.result.begins_with("TOUCHDOWN") and yards>=25
     tally.plays+=1
     tally.breaks+=int(escaped)
     tally.long+=int(td)
     tally.long_after_break+=int(td and escaped)
     tally.glance+=int(glance)
     tally.miss+=int(missed)
     if td and escaped:
      var key="help_ahead_"+str(help_ahead)
      tally[key]=tally.get(key,0)+1
     tally["yards"]=tally.get("yards",0.)+yards
     if escaped:
      tally["after_yd"]=tally.get("after_yd",0.)+(g.players[g.held].position.x-after)*g.dir/g.Grid.Y
      tally["vs"+str(who)]=tally.get("vs"+str(who),0)+1
  if tally.spin_max_s==0.:tally.erase("spin_min_s");tally.erase("spin_max_s")
  print("Sweep ",side," ",tally)
 quit()
