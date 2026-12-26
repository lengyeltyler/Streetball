extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 var bad=0
 var total=0
 var max_step=0.
 var max_ball=0.
 var f=FileAccess.open("../Verification/contact-matrix.csv",FileAccess.WRITE)
 f.store_line("Runner,Defender,Dive,Max head step m,Max distance to closer wrist m")
 for i in 10:
  for j in 10:
   if i/5==j/5:continue
   for dive in [true,false]:
    var pair=load("res://contact.gd").new()
    var r=g.players[i]
    var p=g.players[j]
    r.reset_to(Vector3(-1.,0,0),Vector3.RIGHT)
    p.reset_to(Vector3(1.,0,.14),Vector3.LEFT)
    for k in 18:
     if k==12 and dive:p.start("Diving Tackle")
     r.advance_motion(1./60.,Vector3.RIGHT,true,Vector3.ZERO,true,false,1.)
     p.advance_motion(1./60.,Vector3.LEFT,true,Vector3.ZERO,false,true,1.)
    pair.begin(r,p,dive)
    var step=0.
    var wrist=0.
    while pair.time<pair.duration:
     var heads=[r.bone("Head"),p.bone("Head")]
     pair.step(1./60.)
     step=maxf(step,maxf(heads[0].distance_to(r.bone("Head")),heads[1].distance_to(p.bone("Head"))))
     var grip=r.socket()
     wrist=maxf(wrist,minf(grip.distance_to(r.bone("Hand.L")),grip.distance_to(r.bone("Hand.R"))))
     if not grip.is_finite() or not p.bone("Head").is_finite() or not r.bone("Head").is_finite():bad+=1
    max_step=maxf(max_step,step)
    max_ball=maxf(max_ball,wrist)
    f.store_line("%s,%s,%s,%.4f,%.4f"%[r.profile.name,p.profile.name,str(dive),step,wrist])
    total+=1
 print("Tackles ",total," non-finite samples ",bad," max head step ",max_step," wrist gap ",max_ball)
 quit(1 if bad else 0)
