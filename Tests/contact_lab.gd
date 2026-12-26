extends SceneTree
# Run from the Game directory. Isolated prescribed trajectories use the game's
# athlete update, collision resolution, grapple, ball socket and fall solver.
var g
var r
var p
var helper
var modern
var mode
var frame=0
var dt=1./60.
var direction=Vector3.RIGHT
var path=Vector3.LEFT
var sequence=["head","side","rear","dive","glance","fast","still","spin","stiff","power","help","line","goal","miss"]
var show=["head","power","miss","dive","rear","glance","help","spin"]
var faults=0
var outfile
var start
func _initialize():call_deferred("run")
func setup(i,j,kind):
 mode=kind
 g.rng.seed=421
 g.reset_series(i/5)
 g.rng.seed=101+i*43+j
 g.state="live"
 g.held=i
 g.control=i
 g.committed=true
 g.catch_grace=0.
 g.grip_time=0.
 g.pass_to=-1
 g.dir=1
 g.play=0
 g.elapsed=2.
 g.O=[i]
 helper=5*(j/5)+(j+1)%5
 g.D=[j,helper] if mode=="help" else [j]
 g.speed_index=g.TEMPO.find(1.)
 r=g.players[i]
 p=g.players[j]
 for a in g.players:
  a.visible=a.num==i or a.num in g.D
  a.ring.hide()
  a.reset_to(Vector3(-25.,0,a.num*1.5),Vector3.RIGHT)
 direction=Vector3.RIGHT
 start=Vector3(-1.5,0.,.7)
 var off=Vector3(3.2,0,.14)
 path=Vector3.LEFT
 if mode=="fast":off.x=4.2
 if mode=="side" or mode=="spin":off=Vector3(1.55,0,-1.9);path=Vector3.BACK
 if mode=="rear":off=Vector3(-1.38,0,.05);path=Vector3.RIGHT
 if mode=="still":direction=Vector3.ZERO;off.x=2.1
 if mode=="glance":off.z=.69
 if mode=="miss":off.z=1.12
 if mode=="line":start.z=g.Grid.W-.43;direction=Vector3(1,0,.275).normalized()
 if mode=="goal":start.x=g.Grid.GOAL-1.42
 r.reset_to(start,Vector3.RIGHT)
 p.reset_to(start+off,path)
 if mode=="help":g.players[helper].reset_to(start+Vector3(2.2,0,-1.7),Vector3(-.6,0,.8))
 r.v=direction*(6.7 if mode=="fast" else (2. if mode=="rear" else 5.2))
 p.v=path*(6.7 if mode=="fast" else 5.8)
 for a in [r,p]:
  a.advance_motion(0.,a.face,true,Vector3.ZERO,a==r,a==p,1.)
 frame=0
func tick():
 frame+=1
 if g.state=="dead":
  if g.contact:
   g.contact.step(dt)
   if modern:
    g.contact.recover(dt)
    for a in [r,p]:
     if a.act!="Down":a.advance_motion(dt,Vector3.ZERO,false,Vector3.ZERO,a==r,a==p,1.)
  else:
   for a in [r,p]:a.advance_motion(dt,Vector3.ZERO,false,Vector3.ZERO,a==r,a==p,1.)
 else:
  g.elapsed+=dt
  if modern:g.engage.before(g,dt)
  if frame==6 and mode in ["spin","stiff"]:r.start("Spin Move" if mode=="spin" else "Stiff Arm",1.35)
  if frame==10 and mode=="dive":p.start("Diving Tackle")
  if frame==9 and mode in ["miss","glance"]:
   if modern:g.engage.start(p)
   else:p.start("Wrap Tackle",1.48)
  if mode=="power" and frame==1:r.straight=.7
  var gap=r.position-p.position
  if p.act=="" and p.cooldown<=0 and mode not in ["miss","glance","dive"]:
   if modern:
    if g.engage.approach(p,r):g.engage.start(p)
   elif gap.length()<1.12 and p.face.dot(gap.normalized())>.62:p.start("Wrap Tackle",1.48)
  r.advance_motion(dt,direction,mode!="rear",Vector3.ZERO,true,false,1.)
  p.advance_motion(dt,path,true,Vector3.ZERO,false,true,1.)
  if mode=="help":
   var h=g.players[helper]
   h.advance_motion(dt,(r.position-h.position).normalized(),true,Vector3.ZERO,false,true,1.)
  if modern:g.engage.overlay(g,dt)
  g.collisions()
 if g.contact and mode=="help" and (not modern or not ("helper" in g.contact) or not g.contact.helper):
  var h=g.players[helper]
  var away=h.position-(p.position+r.position)*.5
  if away.length()<1.17:h.position+=away.normalized()*dt*1.18
 g.ball.position=r.socket()
 g.ball.rotation=Vector3(PI*.5,r.rotation.y,0.)
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 modern="engage" in g
 var args=OS.get_cmdline_user_args()
 if args.has("film"):
  g.hud.hide()
  g.marker.hide()
  g.stripe.hide()
  g.shadow.hide()
  for shot in show:
   setup(3 if shot=="power" else (8 if shot=="spin" else 0),0 if shot=="spin" else (5 if shot=="power" else 6),shot)
   for k in 120:
    tick()
    var look=start+Vector3(1.5,.67,0.)
    look.x+=maxf(-.4,(r.position.x-look.x)*.90)
    g.cam.position=look+Vector3(-1.3,1.17,4.35)
    g.cam.fov=30.
    g.cam.look_at(look)
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.resize(800,450)
    var dir=OS.get_cmdline_user_args()[-1]
    if img.save_jpg(dir+"/%s-%02d.jpg"%[shot,k],.96)!=OK:quit(2);return
   print("FILM ",shot," ",g.result," ",g.engage.last if modern else g.spent)
  quit()
  return
 var path_out=args[0] if args.size() else "../Verification/contact.csv"
 outfile=FileAccess.open(path_out,FileAccess.WRITE)
 if not outfile:quit(2);return
 outfile.store_line("runner,defender,case,outcome,step_m,head_step_m,dv_mps,overlap_m,grip_frames,near_frames,max_gap_m,wrist_ball_m")
 for i in 10:
  for j in 10:
   if i/5==j/5:continue
   for kind in sequence:
    setup(i,j,kind)
    measure()
  print("Finished runner ",i," faults ",faults)
 outfile.close()
 quit(1 if faults else 0)
func measure():
 var step=0.
 var head=0.
 var dv=0.
 var overlap=0.
 var grip=0
 var near=0
 var worst=0.
 var ball=0.
 for k in 120:
  var x=r.position
  var y=p.position
  var a=r.bone("Head")
  var b=p.bone("Head")
  var v=r.v
  tick()
  step=maxf(step,maxf(r.position.distance_to(x),p.position.distance_to(y)))
  head=maxf(head,maxf(r.bone("Head").distance_to(a),p.bone("Head").distance_to(b)))
  dv=maxf(dv,(r.v-v).length())
  if not r.socket().is_finite() or not p.position.is_finite() or not r.position.is_finite():faults+=1
  overlap=maxf(overlap,.36-r.bone("Hips").distance_to(p.bone("Hips")))
  if g.contact and g.contact.time>=.15*g.contact.duration and g.contact.time<=.56*g.contact.duration:
   var who=g.contact.defender
   var dist=INF
   for side in [".L",".R"]:
    var hand=who.bone("Hand"+side)
    dist=minf(dist,hand.distance_to(Geometry3D.get_closest_point_to_segment(hand,r.bone("Hips"),r.bone("Chest"))))
   var free=maxf(0.,dist-.21*r.profile.width)
   worst=maxf(worst,free)
   grip+=1
   if free<=.08:near+=1
   ball=maxf(ball,minf(r.socket().distance_to(r.bone("Hand.L")),r.socket().distance_to(r.bone("Hand.R"))))
 var outcome="wrap" if g.contact else (g.engage.last if modern else ("break" if g.spent.has("power_break") or g.spent.has("slip") else ""))
 if outcome=="":outcome=g.result.get_slice(" ",0) if g.result!="" else "clear"
 if modern:
  if grip!=near or (outcome=="wrap" and grip==0):faults+=1
  if mode in ["glance","miss"] and outcome!=mode:faults+=1
 if step>.25 or head>.42 or ball>.32:faults+=1
 outfile.store_line("%d,%d,%s,%s,%.4f,%.4f,%.4f,%.4f,%d,%d,%.4f,%.4f"%[r.num,p.num,mode,outcome,step,head,dv,overlap,grip,near,worst,ball])
