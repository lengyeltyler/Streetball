extends "contact_lab.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 g.hud.hide()
 g.marker.hide()
 g.stripe.hide()
 g.shadow.hide()
 modern=true
 var dest=OS.get_cmdline_user_args()[-1]
 var updated="scout" in g
 for shot in ["help","reverse","cut","throw","escape"]:
  var group=shot in ["help","reverse"]
  var assist=false
  setup(3 if shot=="escape" else 0,5 if shot=="escape" else 6,"help" if group else ("power" if shot=="escape" else "head"))
  var h=g.players[helper]
  if group:
   h.reset_to(start+Vector3(1.55,0,-2.28),Vector3.BACK)
   h.v=Vector3.BACK*4.4
  if shot in ["cut","throw"]:
   p.hide()
   r.reset_to(start,Vector3.RIGHT)
  for k in 150:
   if group or shot=="escape":
    tick()
    if group and g.contact and updated and g.contact.helper:
     assist=true
     if h.act!="Down":h.advance_motion(dt,Vector3.ZERO,false,Vector3.ZERO,false,true,1.)
   else:
    if k==57 and shot=="throw":r.start("Quick Pass",1.75)
    var axis=Vector3.RIGHT if k<72 or shot=="throw" else Vector3(.23,0,-1.).normalized()
    r.advance_motion(dt,axis if k>12 and k<129 else Vector3.ZERO,k>38,Vector3.ZERO,true,false,1.)
    if shot=="throw" and k==57+int(r.event*60.):g.ball.position=r.socket()
    if shot=="throw" and k>57+int(r.event*60.):g.ball.position+=Vector3(.22,.03,0)
    else:g.ball.position=r.socket()
   var look=r.position+Vector3(0.,.78,0.)
   if g.contact:look=(r.position+p.position)*.5+Vector3.UP*.67
   g.cam.position=look+(Vector3(2.9,2.9,-3.7) if shot=="reverse" else Vector3(-1.85,1.45,4.2))
   g.cam.fov=32.
   g.cam.look_at(look)
   await RenderingServer.frame_post_draw
   var img=root.get_texture().get_image()
   img.resize(800,450)
   if img.save_jpg(dest+"/%s-%03d.jpg"%[shot,k],.95)!=OK:quit(2);return
  print("SHOT ",shot," ",assist)
 quit()
