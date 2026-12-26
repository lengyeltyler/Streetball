extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 for team in 2:
  g.reset_series(team)
  g.play=0
  g.set_play(true)
  var r=g.players[g.O[1]]
  var first=g.players[g.D[0]]
  var near=g.players[g.D[1]]
  for p in g.players:p.reset_to(Vector3(-10.,0.,9.),Vector3.LEFT)
  g.launch=Vector3(-7.,1.,0.)
  g.landing=Vector3.ZERO
  g.duration=.7
  g.air=.55
  r.position=Vector3(.83,0,0)
  first.position=Vector3(.45,0,.18)
  near.position=Vector3(-.04,0,0)
  for reverse in 2:
   g.defender=-1
   first.act=""
   near.act=""
   g.coverage.reset()
   g.coverage.compete(g,r,false)
   check(g.defender==near.num and g.intercepted and g.coverage.clean,"best angle independent of order")
   g.D=g.D.duplicate()
   g.D.reverse()
  g.coverage.reset()
  g.defender=-1
  near.position=Vector3(1.16,0,0)
  first.position=Vector3(1.2,0,0)
  g.coverage.compete(g,r,true)
  check(g.defender<0,"high ball beyond reach")
  near.position=Vector3.ZERO
  near.act=""
  near.face=Vector3.LEFT
  g.state="air"
  g.held=g.qb
  check(not g.coverage.cut_lane(g,Vector3(-1,1,0),Vector3(-.46,1,0)),"outside lane")
  check(g.coverage.cut_lane(g,Vector3(-.46,1,0),Vector3(.46,1,0)) and g.coverage.decision=="lane pick","crossing between samples")
 print("Failures ",errors)
 quit(errors)
