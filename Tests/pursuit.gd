extends "contact_lab.gd"
func check(condition,what):
 if not condition:
  faults+=1
  if faults<8:print("FAIL ",r.num," ",p.num," ",what)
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
   for diving in [false,true]:
    setup(i,j,"rear")
    var reach=.72+.14*p.rating("Diving") if diving else .606+.094*p.rating("Tackling")
    p.position=r.position-Vector3.RIGHT*(reach+.08)
    p.v=Vector3.RIGHT*4.8
    r.v=Vector3.RIGHT*4.
    if diving:p.start("Diving Tackle")
    else:g.engage.start(p)
    for k in 9:
     g.engage.before(g,dt)
     r.position+=r.v*dt
     p.position+=p.v*dt
     g.collisions()
     if g.contact or g.engage.last!="":break
    check(g.contact!=null,"slow chase "+str(diving))
   for brush in [true,false]:
    setup(i,j,"head")
    p.position=r.position+Vector3(.46,0,.32 if brush else -.32)
    var v=r.v.x
    g.engage.start(p)
    g.engage.break_free(g,r,p,brush)
    check(r.v.x<v and p.v.x>-5.8 and g.engage.beaten.has(j),"initial impulse")
    check(g.engage.struggles.back().out.dot(p.position-r.position)>0.,"outward peel")
    check(not g.engage.reaching.has(j),"double owner")
    for k in 22:
     g.engage.before(g,dt)
     r.advance_motion(dt,Vector3.RIGHT,true,Vector3.ZERO,true,false,1.)
     p.advance_motion(dt,Vector3.ZERO,false,Vector3.ZERO,false,true,1.)
     g.engage.overlay(g,dt)
     g.collisions()
    check(g.engage.struggles.is_empty() and not g.contact,"release")
    for k in 70:g.engage.before(g,dt)
    check(not g.engage.beaten.has(j),"recovery")
   for end in [true,false]:
    setup(i,j,"head")
    if end:r.position.x=g.Grid.GOAL+.01
    else:r.position.z=g.Grid.W+.01
    p.position=r.position-Vector3.RIGHT*.42
    g.collisions()
    check(not g.contact and g.state=="dead" and g.result.begins_with("TOUCHDOWN" if end else "OUT"),"boundary first "+g.result)
 print("50 pairs, 100 boundary-first, 100 slow pursuits, 100 forced escapes. Failures ",faults)
 quit(1 if faults else 0)
