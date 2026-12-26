extends "contact_lab.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 modern=true
 var peak=0.
 for i in 10:
  for j in 10:
   if i/5==j/5:continue
   setup(i,j,"help")
   var h=g.players[helper]
   h.reset_to(start+Vector3(1.55,0,-2.28),Vector3.BACK)
   h.v=Vector3.BACK*4.4
   for k in 110:
    var prev=[r.bone("Head"),p.bone("Head"),h.bone("Head")]
    tick()
    if g.contact and g.contact.helper and h.act!="Down":h.advance_motion(dt,Vector3.ZERO,false,Vector3.ZERO,false,true,1.)
    for a in [r,p,h]:
     if a.act=="Get Up" and a.age<.24:peak=maxf(peak,a.bone("Head").distance_to(prev[[r,p,h].find(a)]))
 print("Recovery peak ",peak)
 quit(1 if peak>.16 or peak==0. else 0)
