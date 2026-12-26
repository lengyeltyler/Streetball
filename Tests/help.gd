extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 for team in 2:
  for direction in [-1,1]:
   g.paired_seed=21009
   g.orientation=direction
   g.reset_series(team)
   g.play=2
   g.call=0
   g.set_play(true)
   g.held=g.qb
   g.state="live"
   g.elapsed=.94
   var f=Vector3.RIGHT*g.dir
   var safety=g.players[g.D[0]]
   var c=g.players[g.O[4]]
   safety.reset_to(g.point(4.,0.),-f)
   c.position=g.point(.7,1.)
   c.v=f*2.8
   for shell in [0,2]:
    g.call=shell
    var move=g.guard(safety.num)
    check(move.dot(f)<-.3 and move.z>.15,"carry the eligible center at release")
    g.blocked[c.num]=g.D[4]
    check(g.guard(safety.num).dot(f)>=0.,"hold depth on a real block")
    g.blocked.clear()
   var deep=g.players[g.O[1]]
   deep.position=g.point(6.,-4.)
   deep.v=f*5.
   check(g.guard(safety.num).dot(f)>0.,"contain an uncovered vertical first")
   g.call=3
   g.held=g.O[3]
   var r=g.players[g.held]
   r.reset_to(g.point(5.,4.),f)
   r.v=5.*f
   var high=g.players[g.D[1]]
   high.reset_to(g.point(10.,6.),-f)
   g.rush_rank=[g.D[2],high.num]
   g.engage.beaten[g.D[2]]=.4
   var path=g.guard(high.num)
   check(path.z<-.2 and path.dot(f)<0.,"last defender closes inside without running away")
   g.engage.beaten.clear()
   # A trailing defender turns into the ball during the final approach.
   g.state="air"
   g.duration=.75
   g.air=.57
   g.launch=g.point(-3.,0.)+Vector3.UP
   g.landing=g.point(2.,0.)
   g.height=1.02
   g.pass_to=c.num
   g.held=g.qb
   g.ball.position=g.launch.lerp(g.landing+Vector3.UP,.75)
   c.reset_to(g.landing+f*.65,-f)
   for id in g.D:g.players[id].reset_to(g.point(6.,6.),-f)
   g.flight(.01)
   check(g.defender<0,"no remote challenge")
   high.reset_to(g.landing,-f)
   g.flight(.065)
   check(g.defender==high.num,"late arrival can play the ball")
   g.flight(.11)
   check(g.coverage.decision!="" and (g.returning or g.coverage.decision=="dropped pick" or g.coverage.decision=="swat"),"reachable late challenge resolves")
   g.auto=false
   g.user=1-team
   g.reset_series(team)
   g.play=1
   g.set_play(true)
   g.held=g.qb
   g.state="air"
   g.air=.5
   g.duration=.67
   g.landing=g.point(3.,0.)
   g.launch=g.point(-3.,0.)+Vector3.UP
   g.control=g.D[1]
   for id in g.D:g.players[id].reset_to(g.point(11.,10.),-f)
   var user=g.players[g.control]
   user.reset_to(g.landing,-f)
   g.action=KEY_E
   g.command(user,true)
   user.age=.1
   c.reset_to(g.landing+f*.17,-f)
   g.coverage.compete(g,c,false)
   check(user.act=="Interception" and user.age==.1,"do not replace or restart a timed E")
   g.auto=true
   # A hook with a defender outside the receiver's back shoulder
   # is a different window from an equally tight inside defender.
   g.set_play(true)
   g.elapsed=1.3
   g.held=g.qb
   g.state="live"
   var q=g.players[g.qb]
   for i in g.D:g.players[i].reset_to(g.point(12.,9.),-f)
   for i in [3,4]:g.blocked[g.O[i]]=g.D[i]
   for slot in [1,2]:
    var rc=g.players[g.O[slot]]
    rc.reset_to(q.position+f*9.+Vector3.BACK*(1. if slot==1 else -1.),-f)
    var man=g.players[g.D[slot]]
    man.reset_to(rc.position+f*(-.55 if slot==1 else .55),-f)
   g.tactics.read(g)
   check(g.tactics.previous==1,"prefer a shielded hook over inside coverage")
 var fronts=[]
 for seed_id in range(54137,54145):
  g.paired_seed=seed_id
  g.reset_series(0)
  g.call=3
  g.flank=1
  g.play=0
  g.set_play(true)
  var spot=g.players[g.D[3]].position
  if not fronts.has(spot):fronts.append(spot)
  g.play=1
  g.set_play(true)
  check(g.players[g.D[3]].position==spot,"offensive call cannot reroll the front")
 check(fronts.size()>1,"defense can show more than one edge under identical calls")
 print("Failures ",errors)
 quit(errors)
