extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 for team in 2:
  g.reset_series(team)
  g.drive=3
  g.new_drive()
  var before=g.side
  g.start_return(g.D[1],"PICK")
  g.whistle("RETURN TD   +6",g.return_start+g.dir*20.*g.Grid.Y,false,6)
  g.next()
  check(g.state=="final" and g.hud.stage_name()=="FINAL","regulation final label")
  check(g.hud.totals(before)==[1,0,0],"intercepted pass is an offensive snap")
  check(g.hud.totals(1-before)==[0,0,1],"return touchdown without offensive yards")
  g.reset_series(team)
  g.drive=4
  g.new_drive()
  check(g.hud.stage_name()=="OVERTIME","real overtime")
  g.whistle("TOUCHDOWN   +6",g.line+g.dir*25.*g.Grid.Y,false,6)
  check(g.hud.totals(team)==[1,25,1],"normal offensive touchdown")
 print("Failures ",errors)
 quit(errors)
