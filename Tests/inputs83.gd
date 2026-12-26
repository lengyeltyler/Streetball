extends "keys.gd"
func run():
 g=load("res://Opening.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.paired_seed=8282
 await process_frame
 tap(KEY_SPACE)
 for team in 2:
  g.user=team
  g.reset_series(team)
  tap(KEY_K)
  tap(KEY_SPACE)
  check(g.kick.phase=="ready" and g.kick.needed()>1. and absf(g.kick.distance/g.Grid.Y-(g.Grid.LENGTH+2.))<.001,"disabled %d-yard kick"%(g.Grid.LENGTH+2))
  tap(KEY_P)
  check(g.kick.is_punt,"switch to punt")
  tap(KEY_P)
  check(not g.kick.active,"cancel")
  g.line=(g.Grid.GOAL-15*g.Grid.Y)*g.dir
  g.set_play(true)
  tap(KEY_K)
  var recommended=g.kick.kicker.num
  tap(KEY_RIGHT)
  check(g.kick.kicker.num!=recommended,"changed kicker")
  tap(KEY_LEFT)
  check(g.kick.kicker.num==recommended,"restored kicker")
  tap(KEY_SPACE)
  ticks(58)
  tap(KEY_SPACE)
  ticks(35)
  tap(KEY_SPACE)
  ticks(300)
  check(g.state=="dead" and g.score[team]==3,"manual field goal")
  g.reset_series(team)
  for slot in 4:
   g.play=0
   g.set_play(true)
   tap(KEY_SPACE)
   ticks(52)
   tap(KEY_1+(slot+1)%4)
   tap(KEY_1+slot)
   ticks(3)
   check(g.pass_to==g.O[slot+1] or (g.blocked.has(g.O[slot+1]) and g.queued==slot),"last target %d"%slot)
  for k in [KEY_B,KEY_L]:
   g.set_play(true)
   tap(KEY_SPACE)
   ticks(54)
   key(k)
   tap(KEY_1)
   ticks(5)
   key(k,false)
   check(g.release_kind==(0 if k==KEY_B else 2),"throw kind")
  g.state="final"
  tap(KEY_R)
  check(g.opener==1-team and g.score==[0,0],"rematch")
 print("Failures ",errors)
 quit(errors)
