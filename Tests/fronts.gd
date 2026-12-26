extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.speed_index=2
 for team in 2:
  g.user=team
  g.paired_seed=-1
  g.rng.seed=23412
  g.reset_series(team)
  var original=[g.coverage.shade,g.coverage.edge]
  g.reset_series(1-team)
  check([g.coverage.shade,g.coverage.edge]!=original,"unseeded rematch varies front")
  var times={}
  for look in 8:
   g.paired_seed=7730+look
   g.reset_series(team)
   g.call=look%3
   g.play=1
   g.set_play(true)
   var nose=g.players[g.D[4]].position
   g.play=2
   g.set_play(true)
   check(g.players[g.D[4]].position==nose,"redial keeps leverage")
   tap(KEY_SPACE)
   for k in 480:
    ticks(1)
    if g.state=="dead":break
   if g.result.begins_with("SACK"):times[roundi(g.elapsed*60.)]=true
  print("SACK TICKS ",team," ",times.keys())
  check(times.size()>1,"observed front changes stationary protection time")
 print("Failures ",errors)
 quit(errors)
