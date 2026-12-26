extends "keys.gd"
# Exercise production flight, including actual arc, possession and input.
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 for team in 2:
  for mode in ["timed","edge","early","high","out","blocked","unreachable","open"]:
   g.paired_seed=20193
   g.user=1-team
   g.reset_series(team)
   g.play=0
   g.set_play(true)
   g.state="air"
   g.held=g.qb
   g.pass_to=g.O[1]
   g.control=g.D[1]
   var db=g.players[g.control]
   var target=g.players[g.pass_to]
   var axis=Vector3.RIGHT*g.dir
   g.launch=-axis*3.+Vector3.UP
   g.landing=axis*3.
   g.height=1.02
   g.duration=.46 if mode=="edge" else .45
   g.air=0.
   g.ball.position=g.launch
   g.release_kind=0
   for i in g.D:g.players[i].reset_to(Vector3.FORWARD*8.,axis)
   if mode in ["timed","edge","early","high","blocked"]:db.reset_to(Vector3.ZERO,-axis)
   if mode=="high":
    g.release_kind=2
    g.duration=1.25
   if mode=="blocked":g.blocked[db.num]=g.O[4]
   if mode=="out":g.landing.z=g.Grid.W+.1
   target.reset_to(g.landing-axis*.22,-axis)
   target.advance_motion(0.,Vector3.ZERO,false,-axis,false,false,1.)
   if mode=="unreachable":target.position+=Vector3.BACK*1.42
   if mode in ["timed","edge","early","high"]:
    g.action=KEY_E
    g.command(db,true)
    check(db.act=="Interception","manual play on ball")
    if mode=="early":db.age=.34
   for k in 100:
    if g.state!="air":break
    db.advance_motion(1./60.,Vector3.ZERO,false,-axis,false,true,1.)
    g.flight(1./60.)
   if mode=="edge":
    check(g.coverage.decision==("lane swat" if team==1 else "lane pick"),"edge of two-hand reach")
   elif mode=="timed":
    check(g.returning and g.coverage.decision=="lane pick" and g.held==db.num and g.side!=team,"manual lane pick and transfer")
   elif mode in ["out","unreachable"]:
    check(g.result.begins_with("INCOMPLETE") and g.score==[0,0],"no phantom possession "+mode)
   else:
    check(not g.returning and g.coverage.decision=="catch" and g.held==target.num,"receiver possession "+mode)
 print("Failures ",errors)
 quit(errors)
