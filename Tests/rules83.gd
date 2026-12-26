extends "keys.gd"
const Grid=preload("res://grid.gd")
func place(x,d=1):
 g.line=x*Grid.Y*g.dir
 g.goal=Grid.target(g.line,g.dir)
 g.down=d
 g.set_play(true)
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 await process_frame
 for team in 2:
  for orientation in [-1,1]:
   g.orientation=orientation
   g.user=team
   g.reset_series(team)
   var d=g.dir
   check(d==orientation*(1-2*team),"orientation")
   place(-4)
   g.whistle("TACKLE",-8.*Grid.Y*d)
   check(g.down==2 and absf(absf(g.line-g.goal)/Grid.Y-14.)<.0001,"loss")
   g.next()
   g.whistle("TACKLE",6.*Grid.Y*d)
   check(g.down==1 and absf(g.goal*d/Grid.Y-16.)<.0001,"across midfield")
   place(Grid.MID-11)
   g.whistle("TACKLE",(Grid.MID-1)*Grid.Y*d)
   check(g.down==1 and g.goal*d==Grid.GOAL,"goal to go")
   place(Grid.MID-9,4)
   g.whistle("TACKLE",(Grid.MID-2)*Grid.Y*d)
   g.next()
   check(g.side!=team and absf(g.line*d/Grid.Y-(Grid.MID-2))<.001 and g.down==1,"fourth-down spot")
   for yard in [15-Grid.MID,-10,0,Grid.MID-30,Grid.MID-25,Grid.MID-20,Grid.MID-15,Grid.MID-10,Grid.MID-5]:
    g.reset_series(team)
    place(yard)
    g.kick.select(g)
    check(absf(g.kick.distance/Grid.Y-(Grid.MID+17.-yard))<.0001,"hold %d"%yard)
    if yard==15-Grid.MID:
     g.kick.power=1.
     g.kick.aim=0.
     g.kick.launch()
     check(g.kick.result()=="SHORT","opening kick impossible")
   for yard in [-Grid.MID-1,3-Grid.MID,0,Grid.MID-3,Grid.MID+2]:
    g.reset_series(team)
    var i=g.D[1]
    g.user=1-team
    g.players[i].position=Vector3(yard*d*Grid.Y,0,0)
    g.start_return(i,"PICK")
    check(g.side==1-team and g.dir==-d and g.control==i and i in g.O,"live control")
    if yard< -Grid.MID:check(g.score[1-team]==6 and g.turnover,"pick six")
    else:
     g.stop_run("TACKLE")
     g.next()
     check(g.side==1-team and absf(g.line*d/Grid.Y-(Grid.MID-20 if yard>=Grid.MID else yard))<.001,"pick spot %d"%yard)
   g.reset_series(team)
   g.drive=4
   g.new_drive()
   g.players[g.D[1]].position.x=-(Grid.MID+1)*d*Grid.Y
   g.start_return(g.D[1],"PICK")
   g.next()
   check(g.state=="final" and g.score[1-team]==6,"OT pick-six ends series")
   g.reset_series(team)
   g.start_return(g.D[2],"PICK")
   g.players[g.held].position.x=-(Grid.MID+1)*g.dir*Grid.Y
   g.stop_run("TACKLE")
   check(g.score[team]==2,"return safety")
   g.reset_series(team)
   g.play=0
   for kind in 3:
    place(-28)
    var r=g.players[g.O[1]]
    r.position=g.point(68,2)
    g.held=g.qb
    g.pass_to=g.O[1]
    g.release_kind=kind
    g.release()
    check(g.launch.distance_to(g.landing)<37*Grid.Y,"throw cap")
   place(5-Grid.MID)
   check(g.release_kind==1,"no lob carried")
   g.held=g.O[1]
   g.elapsed=17.
   g.state="live"
   g.players[g.held].position=Vector3((Grid.MID-2)*d*Grid.Y,0,2.)
   g.collisions()
   check(g.state=="live","long run survives")
   g.players[g.held].position.x=(Grid.MID+1)*d*Grid.Y
   g.collisions()
   check(g.score[team]==6,"long TD")
   g.reset_series(team)
   g.held=g.O[2]
   g.state="live"
   g.players[g.held].position=Vector3(0,0,Grid.W+.01)
   g.collisions()
   check(g.state=="dead" and g.result.begins_with("OUT"),"sideline")
 print("Failures ",errors)
 quit(errors)
