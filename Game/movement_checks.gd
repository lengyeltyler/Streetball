extends SceneTree
# Run from an imported project with godot --headless -s movement_checks.gd
const TRIALS=["Sprint","Carry","Cut","Reverse","Catch pose into stride","Jog"]
func _initialize():call_deferred("run")
func press(g,k):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=true
 g._unhandled_key_input(e)

func run():
 var g=load("res://Practice.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 var a=g.players[0]
 var failures=0
 print("60 Hz   /   heel, midsole and toe probes   /   horizontal movement in millimeters")
 for case in 6:
  a.reset_to(Vector3.ZERO,Vector3.RIGHT)
  var carry=case in [1,2,3,4]
  a.advance_motion(0,Vector3.ZERO,false,Vector3.ZERO,carry,false,1.)
  var samples=[]
  var prev={}
  var start=[]
  for j in range(180):
   var direction=Vector3.RIGHT if j>=10 and j<130 else Vector3.ZERO
   if j>=65 and j<130:
    if case==2:direction=Vector3.BACK
    if case==3:direction=Vector3.LEFT
   if case==4 and j==10:a.start("Chest Catch",1.3)
   a.advance_motion(1./60.,direction,case!=5,Vector3.ZERO,carry,false,1.)
   for side in ["L","R"]:
    var i=a.sk.find_bone("Foot."+side)
    var pose=a.sk.global_transform*a.sk.get_bone_global_pose(i)
    var basis=pose.basis*a.sk.get_bone_global_rest(i).basis.inverse()
    for z in [-.066,.0,.141]:
     var key=side+str(z)
     var p=pose.origin+basis*Vector3(0,-.08,z)
     if not p.is_finite():failures+=1
     if j>10 and j<155 and prev[key].y<.012 and p.y<.012:
      var d=(p-prev[key])*Vector3(1,0,1)
      samples.append(1000*d.length())
      if j<32:start.append(1000*d.length())
     prev[key]=p
  if samples.size()<60 or start.size()<5:
   failures+=1
   continue
  var mean=samples.reduce(func(x,y):return x+y,0.)/samples.size()
  var initial=start.reduce(func(x,y):return x+y,0.)/start.size()
  print("%s   samples %d   mean %.3f   max %.3f   start mean %.3f" % [TRIALS[case],samples.size(),mean,samples.max(),initial])
  if mean>3 or initial>3 or samples.max()>20:failures+=1
 if "--baseline" not in OS.get_cmdline_user_args():
  press(g,KEY_1)
  press(g,KEY_P)
  var seen={}
  for j in range(185*g.TAKES.size()):
   g._physics_process(1./60.)
   seen[g.review_id]=true
  press(g,KEY_SPACE)
  var t=g.review_time
  g._physics_process(1./60.)
  if seen.size()!=g.TAKES.size() or g.review_time!=t:failures+=1
  press(g,KEY_PERIOD)
  g._physics_process(1./60.)
  if abs(g.review_time-t-1./60.)>.00001:failures+=1
  press(g,KEY_ESCAPE)
  g._physics_process(1./60.)
  if g.review or not g.players[1].visible or abs(g.cam.rotation.y)>.0001:failures+=1
 print("Threshold or review failures ",failures)
 quit(failures)
