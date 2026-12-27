extends "keys.gd"
# Same fixture after a different contact, reversed direction and camera.
func snapshot(team):
 g.paired_seed=773512
 g.orientation=1
 g.speed_index=1
 g.close_view=false
 g.reset_series(team)
 g.play=2
 g.call=3
 g.flank=-1
 g.set_play(true)
 g.snap()
 var history=[]
 for k in 960:
  g._physics_process(1./60.)
  if k%5==0:
   var positions=[g.held,g.state,g.ball.position,g.ball.quaternion,g.result]
   for p in g.players:
    positions.append(p.position)
    positions.append(p.bone("Hand.R"))
   history.append(positions)
  if g.state=="dead":break
 check(g.state=="dead","fixture reached whistle")
 return history
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.auto=true
 g.sounds.sound_on=false
 for team in 2:
  var first=snapshot(team)
  for retry in 2:
   g.paired_seed=75018+retry
   g.orientation=-1
   g.speed_index=retry*2
   g.close_view=true
   g.reset_series(1-team)
   g.play=3
   g.call=2
   g.set_play(true)
   g.snap()
   for k in 1200:
    g._physics_process(1./60.)
    if g.state=="dead" and g.dead>.75:break
   var second=snapshot(team)
   check(first.size()==second.size(),"same play length after rematch")
   var error=0.
   for k in mini(first.size(),second.size()):
    for i in first[k].size():
     var a=first[k][i]
     var b=second[k][i]
     if a is Vector3:error=maxf(error,a.distance_to(b))
     elif a is Quaternion:error=maxf(error,1.-absf(a.dot(b)))
     elif a!=b:error=INF
   check(error<.0001,"no rematch drift: "+str(error))
 print("Failures ",errors)
 quit(errors)
