extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.speed_index=2
 for team in 2:
  g.user=team
  g.paired_seed=12345
  g.reset_series(team)
  g.play=0
  g.call=0
  g.set_play(true)
  tap(KEY_SPACE)
  tap(KEY_4)
  var overlap=false
  var released=false
  for k in 120:
   ticks(1)
   if g.state=="air":released=true
   if (g.pass_to==g.O[4] or (g.held==g.O[4] and g.state=="live")) and g.blocked.has(g.O[4]):overlap=true
   if g.state=="dead":break
  check(released and not overlap,"snap target never becomes a blocker")
  g.reset_series(team)
  g.state="live"
  g.held=g.qb
  g.elapsed=1.25
  g.goal=g.line+g.dir*2.*g.Grid.Y
  var q=g.players[g.qb]
  for id in g.D:g.players[id].reset_to(q.position+Vector3.BACK*11.,Vector3.LEFT)
  var needed=(g.goal-q.position.x)*g.dir
  check(g.tactics.runway(g,q,needed),"clear lane without side rush")
  g.tactics.scramble=true
  var d=g.players[g.D[3]]
  d.position=q.position+Vector3.BACK*2.3
  d.v=Vector3.BACK*4.8
  check(g.tactics.runway(g,q,needed),"outward rusher cannot close")
  d.v=Vector3.FORWARD*4.8
  check(not g.tactics.runway(g,q,needed),"inward rusher alone closes lane")
  g.tactics.pocket(g,q)
  check(not g.tactics.scramble,"reopen reads on closing lateral rush")
 print("Failures ",errors)
 quit(errors)
