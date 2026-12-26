extends "contact_lab.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 modern=true
 var count=0
 var largest=0.
 var smallest=10.
 var head=10.
 var ball=10.
 var duo=10.
 var joined=0
 for i in 10:
  for j in 10:
   if i/5==j/5:continue
   for side in [-1.,1.]:
    setup(i,j,"help")
    var h=g.players[helper]
    var out=Vector3(0.,0.,side)
    p.reset_to(r.position+Vector3.RIGHT*.56,Vector3.LEFT)
    h.reset_to(r.position+out*.80,-out)
    h.v=-out*3.6
    g.collisions()
    if not g.contact or g.contact.helper!=h:
     faults+=1
     continue
    count+=1
    var old=h.position
    var tight=10.
    for k in 112:
     tick()
     if h.act!="Down":h.advance_motion(dt,Vector3.ZERO,false,Vector3.ZERO,false,true,1.)
     largest=maxf(largest,old.distance_to(h.position))
     old=h.position
     smallest=minf(smallest,minf(h.position.distance_to(r.position),h.position.distance_to(p.position)))
     if k<24:
      for hand in ["Hand.R","Hand.L"]:tight=minf(tight,h.bone(hand).distance_to(r.bone("Chest")))
     var skull=h.bone("Head")
     head=minf(head,minf(skull.distance_to(r.bone("Head")),skull.distance_to(p.bone("Head"))))
     duo=minf(duo,r.bone("Head").distance_to(p.bone("Head")))
     ball=minf(ball,r.socket().distance_to(skull))
     if not h.bone("Head").is_finite():faults+=1
    if tight<.4:joined+=1
    if h.act=="Down":faults+=1
 print("Gaps helper, pair, ball ",head," ",duo," ",ball)
 print("Help ",count," joined ",joined," root step ",largest," min clearance ",smallest," faults ",faults)
 quit(1 if faults or largest>.24 or smallest<.39 or head<.33 or duo<.33 or ball<.22 or joined<90 else 0)
