extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 for team in 2:
  g.user=team
  g.reset_series(team)
  g.play=2
  g.set_play(true)
  tap(KEY_RIGHT)
  var direct=g.players[g.O[3]].position
  tap(KEY_M)
  tap(KEY_M)
  check(g.play==3 and direct==g.players[g.O[3]].position,"sweep aligned after arrows")
  g.call=0
  for i in 3:
   g.scout.align(team)
   g.scout.see(1,13.,-5.,false,false,false)
  var paths=[]
  for play in [0,1,2]:
   g.play=play
   g.set_play(true)
   g.snap()
   g.state="live"
   g.held=g.qb
   g.elapsed=.38
   var paths_now=[]
   for j in g.D:paths_now.append(g.guard(j))
   if paths.is_empty():paths=paths_now
   else:check(paths_now==paths,"identical visible stems, team "+str(team))
  check(g.scout.shade>.5 and g.scout.side_bias<-.5,"repeat accumulated")
  g.scout.align(1-team)
  check(g.scout.shade==0,"opponent isolated")
  for i in 6:
   g.scout.align(team)
   g.scout.see(0,0.,5.,true,false,false)
  g.scout.align(team)
  check(g.scout.shade==0 and g.scout.side_bias>0 and g.scout.book.run>2.,"counter and decay")
 print("Failures ",errors)
 quit(errors)
