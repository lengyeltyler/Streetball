extends SceneTree
var failures=0
var g
var a
func _initialize():call_deferred("test")
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1
func key(k):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=true
 g._unhandled_key_input(e)
func frame(axis=Vector3.ZERO,action=-1):
 var cmd=[axis,true,false,false,false,false,false,false]
 if action>=0:cmd[action]=true
 g.test_inputs=[cmd,cmd.duplicate()]
 g._physics_process(1./60.)
func test():
 g=load("res://Practice.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 a=g.players[0]
 check(g.mode==6 and not g.players[1].visible and g.held==0,"Free Run opens with ball and one visible player")
 frame(Vector3.ZERO,2)
 check(g.held==-1 and not g.ball.visible,"F removes the ball")
 frame(Vector3.ZERO,2)
 check(g.held==0 and g.ball.visible,"F restores the ball")
 for input_id in [4,3,5]:
  key(KEY_R)
  var max_gap=0.
  var seen=""
  var height=0.
  for j in 170:
   frame(Vector3.RIGHT if j<100 else Vector3.ZERO,input_id if j==35 else -1)
   if j==35:seen=a.act
   if j>36 and a.act==seen:
    var gap=minf(g.ball.position.distance_to(a.bone("Hand.L")),g.ball.position.distance_to(a.bone("Hand.R")))
    max_gap=maxf(max_gap,gap)
    height=maxf(height,g.ball.position.y)
  print(seen,"   highest ball ",snappedf(height,.001)," m   max center to nearer wrist ",snappedf(max_gap,.001)," m")
  check(seen=={4:"Hurdle",3:"Spin Move",5:"Goal Line Reach"}[input_id] and max_gap<.235 and a.act=="" and a.v.length()<.01 and g.result=="", "action and recovery")
 key(KEY_P)
 key(KEY_LEFT)
 check(g.review and g.review_id==6,"last review is spin")
 key(KEY_ESCAPE)
 check(g.mode==6 and not g.players[1].visible,"exit review to single player")
 var drift=0.
 var bend=0.
 var neck=a.sk.find_bone("Neck")
 for j in 1560:
  frame(Vector3.RIGHT)
  drift=maxf(drift,a.sk.get_bone_pose_position(neck).distance_to(a.sk.get_bone_rest(neck).origin))
  bend=maxf(bend,a.sk.get_bone_pose_rotation(neck).angle_to(Quaternion.IDENTITY))
 check(drift<.0001 and bend<.1,"neck length and rotation stay bounded through run and idle")
 check(g.result=="" and g.clock>24 and a.position.x<15 and a.v.length()<.1,"no rep limit and boundary stop")
 key(KEY_1)
 check(g.mode==0 and g.players[1].visible and not g.review,"partner available on routes")
 key(KEY_7)
 check(g.mode==6 and not g.players[1].visible,"return to Free Run")
 print("Failures ",failures)
 quit(failures)
