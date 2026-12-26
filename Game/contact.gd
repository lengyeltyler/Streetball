extends RefCounted
# One clock for the two rigs. The result is decided by the drill, while
# this owns only the follow-through from the actual point of impact.
var runner
var defender
var time=0.
var duration=0.
var initial_lifts=[]
var initial_tucks=[]
var normal=Vector3.ZERO
var tangent=Vector3.ZERO
var momentum=Vector3.ZERO
var initial_gap=0.
var starts=[]
var poses=[]
var diving=false
var impact=0.
var trailing=0.
var side_load=0.
var wrap_pose=[]
var dive_start=0.
var wrap_start=0.

func begin(r,p,dive):
 runner=r
 defender=p
 diving=dive
 var delta=p.position-r.position
 initial_gap=delta.length()
 normal=delta.normalized() if initial_gap>.001 else -p.face
 if not r.profile.is_empty():
  var travel=r.v.normalized() if r.v.length()>.6 else r.face
  trailing=smoothstep(.24,.9,-normal.dot(travel))
  side_load=travel.cross(normal).y
  wrap_pose.resize(p.sk.get_bone_count())
 tangent=normal.cross(Vector3.UP)
 var closing=maxf(0.,(r.v-p.v).dot(normal))
 impact=smoothstep(1.,10.,closing)
 # Prefer the open shoulder and preserve lateral travel on oblique hits.
 var side=(r.v+r.face*1.5).dot(tangent)
 if absf(side)<.1:side=-1. if r.stride.support==1 else 1.
 if side<0:tangent=-tangent
 var mass_r=(.72+.56*r.rating("Power"))*r.rig.scale.x
 var mass_p=(.72+.56*p.rating("Power"))*p.rig.scale.x
 momentum=((r.v*mass_r+p.v*mass_p)/(mass_r+mass_p)).limit_length(5.)
 duration=.055*trailing+(.54 if diving else .68)-impact*.09
 if not r.profile.is_empty():duration+=.12+clampf((mass_r-mass_p)*.11,-.06,.07)
 dive_start=clampf(p.age,.25,.64)
 wrap_start=.32 if not r.profile.is_empty() else clampf(p.age,.4,.72)
 for a in [r,p]:
  initial_lifts.append(a.rig.position.y)
  initial_tucks.append(a.stride.tuck)
  starts.append(a.rotation.y)
  var pose=[]
  for j in a.sk.get_bone_count():pose.append(a.sk.get_bone_pose(j))
  poses.append(pose)
  a.driven=Vector3.ZERO
  a.lift=0.
  a.act="Down"
  a.ap.stop(true)

func sample(a,index,clip,t,mix):
 if a.anim!=clip or not a.ap.is_playing():
  a.ap.play(clip,0.)
  a.anim=clip
 a.ap.seek(t,true)
 # Blend from the exact displayed pose, including the last procedural step.
 if mix<1.:
  for j in a.sk.get_bone_count():
   a.sk.set_bone_pose(j,poses[index][j].interpolate_with(a.sk.get_bone_pose(j),mix))
 a.sk.force_update_all_bone_transforms()

func step(dt):
 if time>=duration:return
 var previous=time
 time=minf(time+dt,duration)
 var u=time/duration
 var follow=1.-pow(1.-u,3)
 var slide=momentum*((exp(-5.*previous)-exp(-5.*time))/5.)
 if helper and u>.08 and u<.38 and helper.position.distance_to(runner.position)<.84:
  slide-=entry*(dt*(.26+.39*helper.rating("Power"))*sin(PI*(u-.08)/.30))
 var squad=not runner.profile.is_empty()
 var size=(runner.rig.scale.x+defender.rig.scale.x)*.5
 var gap=lerpf(initial_gap,(.76 if squad else .805)*size,smoothstep(.20,.67,u))
 if squad:
  var brace=smoothstep(.0,.19,u)*(1.-smoothstep(.22,.52,u))
  gap=lerpf(gap,clampf(gap,.54*size,.6*size),brace)
 var midpoint=(runner.position+defender.position)*.5+slide
 var roll=smoothstep(.09,.90,u)
 var axis=normal.rotated(Vector3.UP,normal.signed_angle_to(tangent,Vector3.UP)*.10*roll)
 if squad:axis=axis.rotated(Vector3.UP,.32*signf(normal.cross(tangent).y)*smoothstep(.04,.42,u))
 if squad:
  axis=axis.rotated(Vector3.UP,(.21*side_load+.29*trailing*signf(normal.cross(tangent).y))*roll)
  gap+=.07*absf(side_load)*smoothstep(.15,.58,u)
 var old=runner.position
 runner.position=midpoint-axis*gap*.5
 runner.v=(runner.position-old)/maxf(.0001,dt)
 old=defender.position
 defender.position=midpoint+axis*gap*.5
 defender.v=(defender.position-old)/maxf(.0001,dt)
 var angle=atan2(tangent.x-normal.x*.25,tangent.z-normal.z*.25)
 if trailing>0.:
  angle=lerp_angle(angle,atan2(-normal.x,-normal.z),.84*trailing)
 runner.rotation.y=lerp_angle(starts[0],angle,smoothstep(.075 if squad else 0.,.72 if squad else .615,u))
 defender.rotation.y=lerp_angle(starts[1],atan2(-axis.x-tangent.x*.40,-axis.z-tangent.z*.40),follow)
 for i in 2:
  var a=runner if i==0 else defender
  a.face=a.transform.basis.z
  a.expression(dt,"Down",time)
  a.rig.position.y=initial_lifts[i]*(1.-follow)
  a.stride.tuck=initial_tucks[i]*(1.-follow)
  if time>=duration:a.v=Vector3.ZERO
 # Skip the jump in the reach clip. Close the wrap first, then follow
 # the runner down. Both stay grounded until a new rep is requested.
 var fall=smoothstep((.09+.14*runner.rating("Balance")*(1.-.55*impact)) if squad else .02,1.,u)
 sample(runner,0,"Goal Line Reach",lerpf(.36,.92,fall),smoothstep(.095 if squad else 0.,.57 if squad else .45,u))
 if diving:
  sample(defender,1,"Diving Tackle",lerpf(dive_start,.82,smoothstep(0,.94,u)),smoothstep(0,.20,u))
 else:
  sample(defender,1,"Wrap Tackle",lerpf(wrap_start,.63,smoothstep(0,.42,u)),smoothstep(0,.22,u))
  var blend=smoothstep(.24+.085*trailing,.81+.055*trailing,u)
  if blend>0:
   var wrap=wrap_pose
   if wrap.is_empty():wrap.resize(defender.sk.get_bone_count())
   for j in defender.sk.get_bone_count():wrap[j]=defender.sk.get_bone_pose(j)
   sample(defender,1,"Diving Tackle",lerpf(.53,.82,smoothstep(.24,1.,u)),1.)
   for j in wrap.size():
    defender.sk.set_bone_pose(j,wrap[j].interpolate_with(defender.sk.get_bone_pose(j),blend))
   defender.sk.force_update_all_bone_transforms()
 # Keep the outside arm tight to the ribs and the other hand free to
 # brace. Solve at the elbow so neither arm segment changes length.
 if squad:
  var settle=sin(PI*smoothstep(.13,.96,u))
  var plant=smoothstep(0.,.14,u)*(1.-smoothstep(.22,.58,u))
  var outside=signf(normal.cross(tangent).y)
  runner.posture.pivot(runner.sk,"Chest",Vector3(-.14,.12*outside,.15*outside)*plant)
  defender.posture.pivot(defender.sk,"Chest",Vector3(-.22,.15*outside,-.26*outside)*plant)
  runner.posture.pivot(runner.sk,"Chest",Vector3(-.10*trailing,.08*side_load,-.19*side_load)*settle)
  defender.posture.pivot(defender.sk,"Chest",Vector3(-.075,.12*side_load,.09*side_load)*settle)
  defender.posture.pivot(defender.sk,"Neck",Vector3(.075,.14*outside,-.19*outside)*plant)
 protect_ball(u)
 clear_ground(runner)
 clear_ground(defender)
 # Reach for the two sides of the waist, not the center of the pelvis.
 var sk=defender.sk
 var waist=sk.global_transform.affine_inverse()*(runner.bone("Hips").lerp(runner.bone("Chest"),.18) if squad else runner.bone("Hips"))
 for side in [".L",".R"]:
  var sign_side=1. if side==".L" else -1.
  var goal=waist+Vector3(sign_side*.202*(runner.profile.width if squad else 1.),.045,-.09)
  var blend=smoothstep(.0,.13,u)*(1.-smoothstep(.64,.9,u)) if squad else smoothstep(.01,.25,u)*(1.-smoothstep(.65,.96,u))
  reach_arm(sk,side,goal,Vector3(sign_side*.32,-.16,-.04),blend)

 if helper:support(dt,u,axis)
func protect_ball(u):
 var s=runner.sk
 var weight=smoothstep(.0,.37,u)
 var hips=s.get_bone_global_pose(s.find_bone("Hips")).origin
 var target=hips+Vector3(.29,lerpf(.095,-.028,smoothstep(.24,.69,u)),.28)
 var hand=reach_arm(s,".L",target,Vector3(.17,.04,-.22),weight)
 var id=s.find_bone("Football")
 var ball=s.get_bone_global_pose(id)
 ball.origin=ball.origin.lerp(hand+Vector3(-.035,.044,-.08),weight)
 s.set_bone_global_pose(id,ball)
 s.force_update_all_bone_transforms()

func reach_arm(s,side,target,pole_dir,weight):
 var shoulder=s.find_bone("Arm"+side)
 var elbow=s.find_bone("Forearm"+side)
 var wrist=s.find_bone("Hand"+side)
 var a=s.get_bone_global_pose(shoulder)
 var b=s.get_bone_global_pose(elbow)
 var c=s.get_bone_global_pose(wrist)
 var upper=a.origin.distance_to(b.origin)
 var lower=b.origin.distance_to(c.origin)
 var reach=c.origin.lerp(target,weight)
 var line=(reach-a.origin).normalized()
 var d=clampf(a.origin.distance_to(reach),absf(upper-lower)+.003,upper+lower-.001)
 var pole=(b.origin-a.origin).lerp(pole_dir,weight)
 var across=(pole-line*line.dot(pole)).normalized()
 var along=(upper*upper-lower*lower+d*d)/(2*d)
 var joint=a.origin+line*along+across*sqrt(maxf(0.,upper*upper-along*along))
 var hand=a.origin+line*d
 var first=Basis(Quaternion((b.origin-a.origin).normalized(),(joint-a.origin).normalized()))
 var second=Basis(Quaternion((c.origin-b.origin).normalized(),(hand-joint).normalized()))
 s.set_bone_global_pose(shoulder,Transform3D(first*a.basis,a.origin))
 s.set_bone_global_pose(elbow,Transform3D(second*b.basis,joint))
 s.set_bone_pose_scale(shoulder,Vector3.ONE)
 s.set_bone_pose_scale(elbow,Vector3.ONE)
 return hand

# During a crossfade, the ankle arcs below both endpoint poses.
# Reconstruct the knee in its original bend plane without stretching.
static var sole={}
static func cache_shoes(a):
 var s=a.sk
 for i in 2:
  var leg=a.stride.ids[i]
  if not sole.has(i):
   var model=s.get_node("Wheels")
   var arr=model.mesh.surface_get_arrays(0)
   var points={}
   for k in arr[0].size():
    if arr[11][k*4]<.999:continue
    var bind=arr[10][k*4]
    if model.skin.get_bind_name(bind)==s.get_bone_name(leg[2]):
     points[(model.skin.get_bind_pose(bind)*arr[0][k]).snapped(Vector3.ONE*.001)]=true
   sole[i]=points.keys()

func clear_ground(a):
 var s=a.sk
 for i in 2:
  var leg=a.stride.ids[i]
  var foot=s.get_bone_global_pose(leg[2])
  var low=foot.origin.y
  var up=foot.basis.transposed()*Vector3.UP
  for pt in sole[i]:low=minf(low,foot.origin.y+up.dot(pt))
  if low>=0.:continue
  var thigh=s.get_bone_global_pose(leg[0])
  var shin=s.get_bone_global_pose(leg[1])
  var ray=foot.origin+Vector3.UP*(-low)-thigh.origin
  var line=ray.normalized()
  var upper=a.stride.upper
  var lower=a.stride.lower
  var d=clampf(ray.length(),absf(upper-lower)+.001,upper+lower-.001)
  var pole=shin.origin-thigh.origin
  var bend=(pole-line*line.dot(pole)).normalized()
  var along=(upper*upper-lower*lower+d*d)/(2.*d)
  var knee=thigh.origin+line*along+bend*sqrt(maxf(0.,upper*upper-along*along))
  var target=thigh.origin+line*d
  var first=Basis(Quaternion(pole.normalized(),(knee-thigh.origin).normalized()))
  var second=Basis(Quaternion((foot.origin-shin.origin).normalized(),(target-knee).normalized()))
  s.set_bone_global_pose(leg[0],Transform3D(first*thigh.basis,thigh.origin))
  s.set_bone_global_pose(leg[1],Transform3D(second*shin.basis,knee))
  s.set_bone_global_pose(leg[2],Transform3D(foot.basis,target))

# Allow the bodies to settle before the two recovery clips start. The player
# can still skip the aftermath with Space. No movement changes the ruled spot.
var rest=0.
func recover(dt):
 if time<duration:return
 rest+=dt
 for a in [defender,runner,helper]:
  if not a:continue
  if a.act!="Down" or rest<.10+(.09 if a==runner else 0.)+.09*(1.-a.rating("Recovery")):continue
  a.dive_grip=a.socket()-(a.bone("Hand.R")+a.face*.09+Vector3.UP*.04)
  a.start("Get Up",1.02+.43*a.rating("Recovery"))

# A second shoulder may join the existing tackle on the open side.
# Preserve the primary pair's contact point and the whistle spot.
var helper
var captured=[]
var entry=Vector3.ZERO
var support_yaw=0.
func invite(g):
 var score=.0
 for i in g.D:
  var a=g.players[i]
  if a==defender or g.blocked.has(i) or g.engage.beaten.has(i) or a.act in ["Get Up","Diving Tackle"]:continue
  var offset=a.position-runner.position
  var d=offset.length()
  if d<.44 or d>1.24 or offset.normalized().dot(normal)>.28:continue
  var approach=-a.v.dot(offset.normalized())
  if -a.face.dot(offset.normalized())<.35 or d>.79+clampf(approach*.09,0.,.45):continue
  var rank=1.3-d+approach*.06
  if rank>score:
   score=rank
   helper=a
 if helper==null:return
 entry=(helper.position-runner.position).normalized()
 support_yaw=helper.rotation.y
 var pose=[]
 for j in helper.sk.get_bone_count():pose.append(helper.sk.get_bone_pose(j))
 poses.append(pose)
 captured.resize(pose.size())
 helper.act="Down"
 helper.ap.stop(true)
 helper.driven=Vector3.ZERO
func support(dt,u,axis):
 var a=helper
 if not a:return
 var weight=smoothstep(.02,.27,u)
 var approach=(runner.position-a.position).normalized()
 var lateral=entry-axis*maxf(0.,entry.dot(axis))
 var target=runner.position+lateral.normalized()*lerpf(.72,1.43,smoothstep(.21,.78,u))
 var old=a.position
 var velocity=a.v.limit_length(4.)*(1.-weight)
 a.position=(old+velocity*dt).move_toward(target,dt*lerpf(1.55,4.,weight))
 for other in [runner,defender]:
  var delta=a.position-other.position
  if delta.length()<.60:a.position+=delta.normalized()*minf(dt*1.9,.60-delta.length())
 a.v=(a.position-old)/maxf(.0001,dt)
 if u>=1.:a.v=Vector3.ZERO
 a.rotation.y=lerp_angle(support_yaw,atan2(approach.x,approach.z)+.56*signf(entry.cross(normal).y)*smoothstep(.24,.79,u),weight)
 a.face=a.transform.basis.z
 sample(a,2,"Wrap Tackle",lerpf(.29,.61,weight),weight)
 var fall=smoothstep(.30,.97,u)
 if fall>0.:
  for j in captured.size():captured[j]=a.sk.get_bone_pose(j)
  sample(a,2,"Diving Tackle",lerpf(.48,.77,fall),1.)
  for j in captured.size():a.sk.set_bone_pose(j,captured[j].interpolate_with(a.sk.get_bone_pose(j),fall))
 var strength=weight*(1.-smoothstep(.48,.81,u))*(1.-smoothstep(.72,1.,a.position.distance_to(runner.position)))
 if strength>.001:
  var anchor=a.sk.global_transform.affine_inverse()*runner.bone("Chest")
  for k in [-1,1]:
   reach_arm(a.sk,".L" if k==1 else ".R",anchor+Vector3(.17*k,-.06,-.15),Vector3(.22*k,-.21,.04),strength)
 clear_ground(a)
