extends "contact_lab.gd"
func check(condition,label):
 if condition:return
 faults+=1
 if faults<6:print("FAIL ",r.num," ",p.num," ",label)
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 modern=true
 for i in 10:
  for j in 10:
   if i/5==j/5:continue
   setup(i,j,"head")
   g.held=i/5*5+(i+1)%5
   g.players[g.held].position=Vector3(-6,0,1)
   g.play=3
   g.assignments.clear()
   var axis=Vector3.RIGHT if i<5 else Vector3.LEFT
   r.reset_to(Vector3.ZERO,axis)
   p.reset_to(axis*.92,-axis)
   g.collisions()
   check(g.blocked.is_empty(),"phantom block")
   p.position=axis*.66
   r.face=-axis
   g.collisions()
   check(g.blocked.is_empty(),"back-facing block")
   r.face=axis
   r.v=axis*3.
   p.v=-axis*2.
   g.collisions()
   check(g.blocked.get(i)==j and g.blocked.get(j)==i,"ownership")
   check(r.position.distance_to(p.position)>.61 and r.driven==p.driven,"impulse")
   for k in 10:
    g.elapsed+=dt
    r.advance_motion(dt,Vector3.ZERO,false,axis,false,false,1.)
    p.advance_motion(dt,Vector3.ZERO,false,-axis,false,true,1.)
    g.collisions()
    check(r.position.distance_to(p.position)>.52 and r.bone("Hand.R").is_finite(),"overlap")
   p.position=r.position+axis*.95
   g.collisions()
   check(g.blocked.is_empty(),"separation")
   g.elapsed+=1.
   g.plan_lanes()
   p.position=r.position+axis*.63
   g.collisions()
   check(g.blocked.is_empty(),"repeat lock")
 print("50 blocking pairs, failures ",faults)
 quit(1 if faults else 0)
