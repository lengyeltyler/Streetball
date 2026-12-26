extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 for team in 2:
  for direction in [-1,1]:
   g.orientation=direction
   g.reset_series(team)
   g.play=2
   g.call=1
   g.set_play(true)
   g.held=g.qb
   g.pass_to=g.O[2]
   g.state="air"
   g.air=.28
   g.duration=.78
   g.height=1.54
   g.release_kind=1
   g.launch=g.point(-2.,0.)+Vector3.UP
   g.landing=g.point(6.,0.)
   g.ball.position=g.launch.lerp(g.landing+Vector3.UP,.36)
   var f=Vector3.RIGHT*g.dir
   var r=g.players[g.pass_to]
   r.reset_to(g.landing-f*1.42,f)
   r.v=f*5.2
   for id in g.D:g.players[id].reset_to(g.point(16.,10.),-f)
   for k in 40:
    g.simulate(1./60.)
    if g.state!="air":break
   check(absf(r.position.x-g.landing.x)<.42,"brake before jumping through an in-stride target")
   check(g.coverage.decision=="catch" and g.held==r.num,"secure reachable uncontested jump")
   g.defender=-1
   g.air=g.duration-.002
   var p=g.players[g.D[1]]
   p.reset_to(g.landing,-f)
   g.coverage.compete(g,r,false)
   check(g.defender==-1,"no new swat animation two milliseconds before arrival")
 print("Failures ",errors)
 quit(errors)
