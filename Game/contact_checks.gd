extends SceneTree
var g
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1
func _initialize():call_deferred("run")
func cmd(axis=Vector3.ZERO,key=-1):
 var c=[axis,true,false,false,false,false,false,false]
 if key>=0:c[key]=true
 return c
func tick(a,b=cmd()):
 g.test_inputs=[a,b]
 g._physics_process(1./60.)
func run():
 g=load("res://Practice.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 var a=g.players[0]
 var b=g.players[1]
 for dive in [false,true]:
  g.mode=1
  g.duo=dive
  g.reset()
  g.rng.seed=123
  for k in 120:
   tick(cmd(Vector3.RIGHT),cmd(Vector3.LEFT,5 if k==24 else -1))
   if g.contact!=null:break
  check(g.contact!=null and g.contact.diving==dive,"entry dive="+str(dive))
  if g.contact==null:continue
  var old=g.ball.position
  var start=a.position
  var min_head=10.
  var max_move=0.
  var max_grip=0.
  var min_gap=10.
  var reach=10.
  var floor_y=10.
  for j in 100:
   tick(cmd(Vector3.LEFT))
   max_move=maxf(max_move,old.distance_to(g.ball.position))
   old=g.ball.position
   max_grip=maxf(max_grip,minf(old.distance_to(a.bone("Hand.L")),old.distance_to(a.bone("Hand.R"))))
   min_head=minf(min_head,a.bone("Head").distance_to(b.bone("Head")))
   min_gap=minf(min_gap,a.position.distance_to(b.position))
   floor_y=minf(floor_y,old.y)
   for side in ["Hand.L","Hand.R"]:
    reach=minf(reach,a.bone("Hips").distance_to(b.bone(side)))
  print("head ",min_head," gap ",min_gap," grip ",max_grip," ball step ",max_move," hand to hip ",reach," ball height ",floor_y," travel ",a.position-start)
  check(min_head>.42 and min_gap>.65,"separate heads and roots")
  check(max_grip<.235 and max_move<.18 and floor_y>.09,"continuous possession")
  check(reach<.32,"defender reaches carrier")
  check(a.bone("Hips").y<.26 and b.bone("Hips").y<.26 and a.v.is_zero_approx() and b.v.is_zero_approx(),"both stay down")
  g.reset()
  check(g.contact==null and a.act=="" and b.act=="" and a.bone("Head").y>.8,"reset releases pair")
 g.mode=6
 g.duo=false
 g.reset()
 tick(cmd(Vector3.RIGHT,3))
 var fired=false
 for j in 85:
  var late=not fired and a.length-a.age<.08
  tick(cmd(Vector3.RIGHT,4 if late else -1))
  fired=fired or late
 check(a.act=="Hurdle" and g.pending[0]==-1,"late jump after spin fires once")
 g.reset()
 tick(cmd(Vector3.RIGHT,3))
 for j in 85:tick(cmd(Vector3.RIGHT,4 if j==8 else -1))
 check(a.act=="","early press expires")
 g.reset()
 tick(cmd(Vector3.RIGHT,3))
 while a.act=="Spin Move" and a.length-a.age>.07:tick(cmd(Vector3.RIGHT))
 tick(cmd(Vector3.RIGHT,2))
 for frame in 12:tick(cmd(Vector3.RIGHT))
 check(g.held==-1 and not g.ball.visible and g.pending[0]==-1,"late Free Run toggle fires once")
 g.with_ball=true
 # Same contact geometry on both sidelines and at the slow-motion step.
 for sign_x in [-1.,1.]:
  var end=[]
  for scale in [1.,.38]:
   g.mode=1
   g.reset()
   var dir=Vector3.RIGHT*sign_x
   a.reset_to(Vector3.ZERO,dir)
   b.reset_to(dir*.985,-dir)
   a.advance_motion(0,Vector3.ZERO,false,Vector3.ZERO,true,false,1.)
   b.advance_motion(0,Vector3.ZERO,false,Vector3.ZERO,false,true,1.)
   b.start("Wrap Tackle")
   b.ap.seek(.53,true)
   b.age=.53
   a.v=dir*5.+Vector3.BACK*2.2
   b.v=-dir*2.
   g.collide(1./60.)
   check(g.contact!=null,"oblique wrap "+str(sign_x)+" at "+str(scale))
   if g.contact==null:continue
   var worst=0.
   var min_head=10.
   for j in 140:
    g.contact.step(scale/60.)
    worst=maxf(worst,minf(a.socket().distance_to(a.bone("Hand.L")),a.socket().distance_to(a.bone("Hand.R"))))
    min_head=minf(min_head,a.bone("Head").distance_to(b.bone("Head")))
   print("oblique head ",min_head," grip ",worst)
   check(worst<.235 and min_head>.42 and a.position.z>.05,"oblique grip, clearance and lateral momentum")
   end.append(a.position)
  check(end.size()==2 and end[0].distance_to(end[1])<.001,"slow motion preserves travel")
 g.mode=1
 g.reset()
 b.position=a.position+Vector3.RIGHT*.97
 b.start("Wrap Tackle")
 b.age=b.event
 a.start("Spin Move")
 a.age=a.event
 g.collide(.016)
 check(g.result=="" and a.act=="Break Tackle" and g.break_lock>0. and b.driven.x>0,"timed spin sheds the wrap")
 g.reset()
 b.position=a.position+Vector3.RIGHT*.97
 b.start("Wrap Tackle")
 b.age=b.event
 b.face=Vector3.RIGHT
 g.collide(.016)
 check(g.contact==null and g.break_lock<=0,"facing away cannot tackle")
 var event=InputEventKey.new()
 event.physical_keycode=KEY_Q
 event.pressed=true
 g._input(event)
 event.pressed=false
 g._input(event)
 check(g.read_keys(0)[6] and not g.read_keys(0)[6],"between-tick tap captured exactly once")
 print("Contact failures ",failures)
 quit(failures)
