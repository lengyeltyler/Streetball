extends RefCounted
var ik=preload("res://contact.gd").new()
# Idle and pre-snap stance profiles in skeleton space. Dampen while leaving
# the line. All reaches use the actual arm lengths of the shared skeleton.
const STANCE={
 "pony":[-.17,.1,-.06,[-.08,.756,.258],[.04,.808,.283]],
 "cap":[-.29,-.13,-.105,[-.221,.6,.126],[.219,.638,.12]],
 "crop":[-.21,.0,-.12,[.079,.719,.304],[-.076,.813,.28]],
 "specs":[-.14,.07,-.08,[-.166,.60,.174],[.198,1.046,.293]],
 "braids":[-.085,-.08,-.16,[-.17,.59,.238],[.12,.69,.276]],
 "curls":[-.21,.13,-.055,[-.052,.726,.267],[.061,.735,.29]],
 "puffs":[-.29,.1,-.07,[-.292,.975,.157],[.218,.715,.14]],
 "fade":[.01,.12,-.19,[-.24,.53,.155],[.095,.73,.235]],
 "bob":[-.13,-.11,-.18,[-.11,.68,.261],[.028,.654,.289]]}
var weight=0.
func pivot(s,key,angles):
 var id=s.find_bone(key)
 var t=s.get_bone_global_pose(id)
 t.basis=Basis.from_euler(angles)*t.basis
 s.set_bone_global_pose(id,t)
func apply(p,dt):
 var s=p.sk
 if p.act=="Quick Pass":
  var wind=sin(PI*clampf(p.age/maxf(.01,p.event),0.,1.))
  pivot(s,"Chest",Vector3(-.066,-.16,-.08)*wind)
  pivot(s,"Arm.R",Vector3(.02,-.05,-.17)*wind)
  s.force_update_all_bone_transforms()
 if p.num==0:return
 var idle=p.anim in ["Ready","Ready Defense"]
 var desired=(1. if p.anim=="Ready" else .51) if idle else 0.
 if dt==0:weight=desired
 else:weight=move_toward(weight,desired,dt*6.3)
 if weight<=.001:return
 var spec=STANCE[p.profile.style]
 var t=p.idle_time*p.breath
 var beat=sin(t*6.4 if p.num==7 else t*2.9)
 var glance=sin(t*1.79)*.08
 pivot(s,"Chest",Vector3(spec[0]+beat*.023,spec[1],beat*.027)*weight)
 pivot(s,"Neck",Vector3(-spec[0]*.55,glance,-spec[2])*weight)
 for j in 2:
  var goal=spec[j+3]
  var pos=Vector3(goal[0],goal[1]+.018*beat,goal[2])
  var side=1 if j else -1
  if p.num==4 and j:pos=pos.lerp(Vector3(.18,.7,.194),smoothstep(.15,.64,cos(t)))
  if p.num==7 and j==0:pos.y+=.062*beat
  if p.num==1 and j==0:pos.x+=.035*beat
  var suffix=".L" if j else ".R"
  ik.reach_arm(s,suffix,pos,Vector3(side*.19,-.34,-.045),weight)
  var id=s.find_bone("Hand"+suffix)
  var hand=s.get_bone_global_pose(id)
  var finger=s.get_bone_global_pose(s.find_bone("Middle.2"+suffix)).origin
  var aim=Vector3(-side,.28,.04)
  if p.num==3:aim=Vector3(-side,.14,.04)
  if p.num==2 or (p.num==7 and j):aim=Vector3(-side,-.36,.14)
  if p.num==4 and j:aim=Vector3(-.51,.86,.035)
  if p.num==7 and not j:aim=Vector3(-.19,1,.14)
  if p.num==8 and j:aim=Vector3(-.43,1.,.25)
  var shift=Quaternion((finger-hand.origin).normalized(),aim.normalized())
  hand.basis=Basis(Quaternion.IDENTITY.slerp(shift,weight).normalized())*hand.basis.orthonormalized()
  s.set_bone_global_pose(id,hand)
  s.set_bone_pose_scale(id,Vector3.ONE)
 s.force_update_all_bone_transforms()
