extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 var rush=g.tactics.rush
 for team in 2:
  for sign_x in [-1,1]:
   g.orientation=sign_x
   g.paired_seed=6371
   g.reset_series(team)
   g.call=3
   g.play=0
   g.set_play(true)
   g.state="live"
   g.held=g.qb
   g.elapsed=1.1
   var q=g.players[g.qb]
   var f=Vector3.RIGHT*g.dir
   var d=g.players[g.D[3]]
   for id in g.D:g.players[id].reset_to(q.position+Vector3.BACK*12.,-f)
   d.position=q.position+f*1.5
   d.v=f*3.
   rush.scan(g,q)
   check(rush.phase=="nearby" and rush.danger==0.,"retreating defender")
   d.v=-f*5.
   g.blocked[d.num]=g.O[4]
   g.players[g.O[4]].position=d.position-.6*f
   g.spent[d.num]=2.
   rush.scan(g,q)
   check(rush.phase=="blocked" and rush.danger==0.,"secure chip")
   g.spent[d.num]=1.2
   rush.scan(g,q)
   check(rush.phase=="shedding" and rush.danger==0.,"shedding is not free")
   g.blocked.clear()
   rush.scan(g,q)
   check(rush.phase=="immediate" and absf(rush.eta-.164)<.001,"closing hit")
   d.position=q.position+f*3.
   rush.scan(g,q)
   check(rush.phase=="approach","closing lane")
   var db=g.players[g.D[4]]
   db.position=q.position+Vector3.BACK*2.
   db.v=Vector3.FORWARD*6.
   rush.scan(g,q)
   check(rush.phase=="collapse" and rush.source==db.num,"two free threats")
   g.elapsed=.76
   g.down=3
   g.goal=g.line+f.x*1.5
   for j in 4:
    var r=g.players[g.O[j+1]]
    r.position=q.position+Vector3.BACK*(6.+j)
    g.players[g.D[j]].reset_to(r.position,-f)
   db.reset_to(q.position-6.*f,f)
   rush.scan(g,q)
   g.tactics.pocket(g,q)
   check(g.tactics.scramble,"take open short yardage with receivers blanketed")
   g.elapsed=1.2
   db.position=q.position+2.6*f
   db.v=-f*2.
   rush.scan(g,q)
   g.tactics.pocket(g,q)
   check(not g.tactics.scramble or absf(g.tactics.lane_axis.z)>.3,"no stale center lane")
   db.position=q.position+.89*f
   db.v=-f*3.
   rush.scan(g,q)
   g.tactics.pocket(g,q)
   check(not g.tactics.scramble,"return to read when cut off")
   g.elapsed=.46
   g.players[g.O[3]].position=g.point(0.,3.)
   g.players[g.O[3]].v=f*3.
   g.players[g.O[4]].position=g.point(0.,0.)
   g.blocked[g.O[4]]=db.num
   var safety=g.players[g.D[0]]
   safety.reset_to(g.point(3.,0.),-f)
   check(g.guard(safety.num).z>.35,"blitz safety rotates to uncovered back")
   g.reset_series(team)
   g.down=3
   g.goal=g.line+1.5*g.dir
   g.call=0
   g.play=1
   g.flank=1
   g.set_play(true)
   check(g.tactics.rush.first<0. and g.tactics.rush.phase=="clear","clear on reset")
   g.snap()
   for step in 200:
    g.simulate(1./60.)
    if g.committed or g.state in ["dead","air"]:break
   check(g.committed and g.held==g.qb and g.tactics.scramble,"convert read into real escape")
   g.set_play(true)
   q.position=g.point(-2.,4.)
   g.held=g.qb
   g.pass_to=g.O[1]
   g.tactics.discard=true
   g.release()
   check(g.tactics.thrown_away and g.last_target[team]==-1 and absf(g.landing.z)>g.Grid.W,"discard beyond sideline without target")
 print("Failures ",errors)
 quit(errors)
