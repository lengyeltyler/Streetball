extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 for team in 2:
  for mirror in [-1,1]:
   var reference=[]
   for speed in 3:
    g.speed_index=speed
    g.orientation=mirror
    g.paired_seed=17100
    g.reset_series(team)
    g.play=0
    g.call=0
    g.set_play(true)
    g.snap()
    for n in 420:
     ticks(1)
     if g.state in ["air","dead"]:break
    var sample=[g.state,g.elapsed,g.pass_to,g.players[g.qb].position,g.landing]
    if speed==0:reference=sample
    check(sample==reference,"same decision and release across tempos")
    g.set_play(true)
    g.state="live"
    g.held=g.qb
    g.queued=0
    g.handle_pass()
    var q=g.players[g.qb]
    q.age=q.event-.001
    var d=g.players[g.D[4]]
    d.reset_to(q.position+Vector3.RIGHT*g.dir*.42,-Vector3.RIGHT*g.dir)
    ticks(2)
    check(g.state=="dead" and g.result.begins_with("SACK"),"contact on release tick wins")
  g.set_play(true)
  g.state="air"
  g.pass_to=g.O[2]
  g.held=g.qb
  g.height=1.54
  g.landing=Vector3.ZERO
  g.launch=Vector3(-9,1,0)
  g.duration=1.
  g.air=.99
  g.players[g.pass_to].reset_to(Vector3(1.43,0,0),Vector3.RIGHT)
  g.flight(.02)
  check(g.state=="dead" and g.result.begins_with("INCOMPLETE") and not g.returning,"unreachable high pass")
  g.set_play(true)
  g.state="air"
  g.held=g.qb
  g.launch=Vector3(-7,1,0)
  g.air=.4
  var db=g.players[g.D[1]]
  db.reset_to(Vector3.ZERO,Vector3.LEFT)
  check(g.coverage.cut_lane(g,Vector3(-.3,1.4,0),Vector3(.3,1.4,0)) and g.returning,"square chest-high interception")
 print("Failures ",errors)
 quit(errors)
