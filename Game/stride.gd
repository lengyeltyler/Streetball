extends RefCounted
# World-space ankle targets for Marcus V5. A step starts at foot strike.
# Even steps land on the right. Phase is shared with the arm swing.
const UP=Vector3.UP
const FLAT=Vector3(1,0,1)
const RIGHT=Vector3.RIGHT
const FWD=Vector3.BACK
var ids=[]
var rest=[]
var phase=0.0
var cadence=0.0
var active=false
var previous=Vector3.ZERO
var last_v=Vector3.ZERO
var heading=FWD
var load_dir=Vector3.ZERO
var support=0
var plants=[Vector3.ZERO,Vector3.ZERO]
var feet=[Vector3.ZERO,Vector3.ZERO]
var yaw=[0.0,0.0]
var pitch=[0.0,0.0]
var down=[false,false]
var release=[Vector3.ZERO,Vector3.ZERO]
var off=[0.0,0.0]
var crouch=0.0
var first=false
var rest_time=0.0
var drive_time=0.0
var last_yaw=0.0
var landing=0.0
var settle=[]
var stances={}
var upper=.30
var lower=.23
var hip=-1
var footfall=false
var pivot=0.0
var facing=0.0

func bind(sk):
 hip=sk.find_bone("Hips")
 for suffix in [".R",".L"]:
  var leg=[]
  var bind_poses=[]
  for part in ["Thigh","Shin","Foot"]:
   var j=sk.find_bone(part+suffix)
   leg.append(j)
   bind_poses.append(sk.get_bone_global_rest(j).basis)
  ids.append(leg)
  rest.append(bind_poses)
 upper=sk.get_bone_rest(ids[0][1]).origin.length()
 lower=sk.get_bone_rest(ids[0][2]).origin.length()

func reset(p):
 pivot=0.0
 facing=p.rotation.y
 tuck=0
 active=false
 last_v=Vector3.ZERO
 previous=p.position
 last_yaw=p.rotation.y
 heading=p.face
 load_dir=Vector3.ZERO
 crouch=0
 landing=0
 phase=0
 cadence=0
 footfall=false

func save_pose(p):
 for i in 2:
  var b=p.sk.global_transform*p.sk.get_bone_global_pose(ids[i][2])
  feet[i]=b.origin
  yaw[i]=(b.basis*rest[i][2].inverse()).get_euler().y
  pitch[i]=0.0

func begin(p):
 active=true
 drive_time=0.0
 first=true
 rest_time=0
 var dir=p.v.normalized()
 if dir.length()<.5:dir=p.face
 heading=dir
 # Push off the shoe already furthest along the line of travel.
 support=1 if (feet[1]-feet[0]).dot(dir)>0 else 0
 phase=float(support)
 for i in 2:
  plants[i]=feet[i]*FLAT+UP*.08
  down[i]=i==support
  if not down[i]:
   release[i]=feet[i]-previous
   off[i]=1.0

func prepare(p,dt,free):
 # The V5 spin turns at the pelvis. Follow that rotation with the knee poles and steps.
 pivot=0.
 if p.act=="Spin Move":
  var u=clampf((p.age/p.length-.10)/.78,0,1)
  pivot=TAU*smoothstep(0,1,u)
 facing=p.rotation.y+pivot
 footfall=false
 var speed=p.v.length()
 var spin=absf(angle_difference(last_yaw,facing))
 var moving=speed>.035 or spin>.015 or p.driven.length()>.08
 if not free:
  if p.act in ["Jump","Jump Catch","Hurdle"]:landing=.18
  active=false
 elif not active and moving and dt>0:
  begin(p)
 if active:
  drive_time+=dt
  var accel=(p.v-last_v)/maxf(.001,dt)
  load_dir=load_dir.lerp(accel.limit_length(17)/17,1-exp(-17*dt))
  var fast=smoothstep(.6,6.6,speed)
  var hz=2.65+1.99*fast+.30*smoothstep(6.55,7.6,speed)
  if first:hz=maxf(hz,lerpf(4.15,4.75,fast))
  if spin>.08:hz=maxf(hz,4.65)
  if p.act=="Spin Move":hz=5.35
  if speed>.1:
   # Linear blending of opposite unit vectors used to get stuck facing backwards.
   var delta=angle_difference(atan2(heading.x,heading.z),atan2(p.v.x,p.v.z))
   heading=heading.rotated(UP,clampf(delta,-dt*21,dt*21)).normalized()
  hz*=p.tempo
  cadence=hz
  if moving:
   if rest_time>0:begin(p)
   rest_time=0
   phase+=dt*hz
   if int(phase)%2!=support:
    support=1-support
    first=false
    footfall=true
    var sign_leg=2*support-1
    var lead=(.125+.063*fast)*minf(speed/1.2,1)-speed*fposmod(phase,1.0)/hz
    var side=Basis(UP,facing).x*sign_leg
    var step_axis=heading
    if p.v.length()>.15:step_axis=p.v.normalized()
    var spacing=lerpf(.129,.096,fast)+.026*p.plant
    # Widen stance at the plant. Avoid crossing feet when shuffling laterally.
    var placement=step_axis*lead+side*(spacing+.04*load_dir.length())
    if placement.dot(side)<.082:placement+=side*(.082-placement.dot(side))
    # At fractional strikes, keep the position reached by a shoe that already touched down.
    if feet[support].y<=.10 and ((feet[support]-p.position)*FLAT).length()<.275:
     plants[support]=feet[support]*FLAT+UP*.08
    else:
     plants[support]=p.position+placement+UP*.08
     yaw[support]=facing+.049*sign_leg
    pitch[support]=0.0
    down[support]=true
  else:
   if rest_time==0:
    settle=feet.duplicate()
   rest_time+=dt
  crouch=lerpf(crouch,load_dir.length(),1-exp(-dt*19))
 previous=p.position
 last_v=p.v
 last_yaw=facing

func swing(p,i,t,fast,dt):
 var side=Basis(UP,facing).x*(2*i-1)
 var ankle=p.position+side*.103
 var rel=plants[i]-ankle
 if down[i]:
  if (rel*FLAT).length()<=.236 and t<.98 and absf(angle_difference(yaw[i],facing))<.88:
   feet[i]=plants[i]
   return
  # Blend off the planted shoe using its position partway through
  # this tick, so the ankle rolls forward instead of stopping in midair.
  release[i]=feet[i]-p.position+p.v*dt*.45
  off[i]=minf(.99,t-cadence*dt)
  down[i]=false
 var u=clampf((t-off[i])/(2.0-off[i]),0,1)
 var trail=heading*(-.19-.132*fast)+side*.104
 var front=heading*(.16+.105*fast)+side*.105
 var land_axis=p.v.normalized() if p.v.length()>.15 else heading
 var goal=side*(.129-.033*fast+.04*load_dir.length()+.026*p.plant)+land_axis*((.125+.063*fast)*minf(p.v.length()/1.2,1))
 if goal.dot(side)<.082:goal+=side*(.082-goal.dot(side))
 # Brake the shoe relative to the ground before strike.
 var remaining=(2.0-t)/maxf(cadence,1.0)
 # Approach a stationary world target with a bounded reach. Taper the
 # forward extension before heel strike instead of snapping at 25 ms.
 goal+=p.v*remaining*exp(-remaining*24.)
 var pos=release[i]*FLAT
 if not first or i==support:
  pos=pos.lerp(trail,smoothstep(0,.31,u))
 pos=pos.lerp(front,smoothstep(.21,.80,u)).lerp(goal,smoothstep(.66,.94,u))
 var out=pos.dot(side)
 if out<.082:pos+=side*(.082-out)
 # Shorten the reaching foot during a pivot so its heel can stay over the base.
 pos=pos.limit_length(lerpf(.38,.236,smoothstep(.18,.64,absf(p.strain))))
 var rise=sin(PI*pow(u,.91))
 var h=.08+rise*(.105+.201*fast)
 var roll=(.36+.61*fast)*sin(PI*smoothstep(.0,.72,u))-.15*sin(PI*smoothstep(.64,1,u))
 if first and i!=support:
  h=.08+sin(PI*u)*.155
  roll*=.38
 if u>.82 and feet[i].y<.095 and h<.095 and ((feet[i]-p.position)*FLAT).length()<.275:
  feet[i].y=h
  pitch[i]=0.0
  return
 pitch[i]=roll
 yaw[i]=lerp_angle(yaw[i],facing+.049*(2*i-1),clampf(19*dt,0,1))
 feet[i]=p.position+pos+UP*h

func solve(p,i,goal,shoe):
 var s=p.sk
 var bones=ids[i]
 var start=s.get_bone_global_pose(bones[0]).origin
 var ray=goal-start
 var d=clampf(ray.length(),absf(upper-lower)+.003,upper+lower-.0002)
 var line=ray.normalized()
 var pole=Basis(UP,pivot)*Vector3(.085*(2*i-1),0,1)
 var perpendicular=(pole-line*pole.dot(line)).normalized()
 var a=(upper*upper-lower*lower+d*d)/(2*d)
 var knee=start+line*a+perpendicular*sqrt(maxf(0,upper*upper-a*a))
 var end=start+line*d
 var thigh=Basis(Quaternion(Vector3.DOWN,(knee-start).normalized()))*Basis(UP,pivot)*rest[i][0]
 var shin=Basis(Quaternion(Vector3.DOWN,(end-knee).normalized()))*Basis(UP,pivot)*rest[i][1]
 s.set_bone_global_pose(bones[0],Transform3D(thigh,start))
 s.set_bone_global_pose(bones[1],Transform3D(shin,knee))
 s.set_bone_global_pose(bones[2],Transform3D(shoe*rest[i][2],end))

func apply(p,dt):
 var s=p.sk
 if not active:
  tuck=move_toward(tuck,0.,dt*10)
  save_pose(p)
  return
 var fast=smoothstep(.6,6.6,p.v.length())
 var t=fposmod(phase,1.0)
 var hips=s.get_bone_global_pose(hip)
 var original=hips
 var authored=[]
 if p.gait_mix<1.0:
  for leg in ids:
   for j in leg:authored.append(s.get_bone_pose(j))
 var inv=s.global_transform.affine_inverse()
 var shift=1.0-smoothstep(0,.24,rest_time)
 if rest_time>0:
  for i in 2:
   var delay=.105 if i==support else 0.0
   var u=smoothstep(delay,delay+(.135 if i==support else .14),rest_time)
   var b=s.global_transform*s.get_bone_global_pose(ids[i][2])
   if p.anim in stances:b=s.global_transform*stances[p.anim][i]
   var goal=b.origin
   goal.y=maxf(.08,goal.y)
   feet[i]=settle[i].lerp(goal,smoothstep(0,1,u))+UP*.053*sin(PI*u)
   pitch[i]*=1-u
   yaw[i]=lerp_angle(yaw[i],(b.basis*rest[i][2].inverse()).get_euler().y,u)
  if rest_time>=.24:
   active=false
   save_pose(p)
   return
 else:
  for i in 2:
   swing(p,i,t if i==support else 1.+t,fast,dt)
 # Compress over the supporting leg and extend in flight.
 var h=.563+.010*fast-(.016+.010*fast)*cos(TAU*(t-.19))-.027*crouch-.033*p.plant
 if p.act=="Spin Move":h-=.041*smoothstep(0,.11,p.age)*smoothstep(0,.13,p.length-p.age)
 if first:h-=.026*(1-t)
 if p.act in ["Pass Block","Drive Block","Wrap Tackle","Swim Rush","Shed Block"]:h=minf(h,.497)
 h-=.052*sin(PI*clampf(landing/.18,0,1))
 landing=maxf(0,landing-dt)
 hips.origin.y=lerpf(hips.origin.y,h,shift*smoothstep(0,.09,drive_time))
 var local_load=p.transform.basis.inverse()*load_dir
 # Shoulder leads the inside of the cut. Add a small counter-rotation on each drive.
 var tilt=Vector3(local_load.z*.139+.035*fast,.037*sin(PI*phase)*fast,-local_load.x*.145-.073*p.strain*fast)*shift
 if p.act=="":hips.basis=Basis.from_euler(tilt)*hips.basis
 var goals=[inv*feet[0],inv*feet[1]]
 # Lower the pelvis before reaching a shoe, never stretch the shin.
 for i in 2:
  var joint=hips*s.get_bone_rest(ids[i][0]).origin
  # Only ground contact can pull the body down. Keep the airborne
  # ankle inside its reach sphere by bending the knee during recovery.
  if not down[i] and rest_time==0 and goals[i].y>.095:
   var span=(goals[i]-joint)*FLAT
   var clearance=sqrt(maxf(0.,pow(upper+lower-.009,2)-span.length_squared()))
   goals[i].y=maxf(goals[i].y,joint.y-clearance)
   continue
  var lateral=((goals[i]-joint)*FLAT).length_squared()
  var max_y=goals[i].y+sqrt(maxf(.12,pow(upper+lower-.002,2)-lateral))
  hips.origin.y-=maxf(0,joint.y-max_y)
 s.set_bone_global_pose(hip,hips)
 var change=hips*original.affine_inverse()
 # Rotate the shoulders ahead of the planted hips, keeping the separate
 # ball bone in exactly the same space as the hand.
 if p.act=="":
  var spine=s.find_bone("Chest")
  var chest=s.get_bone_global_pose(spine)
  var bank=Basis.from_euler(Vector3(.042*p.plant,.19*p.sight,-.065*p.strain*fast)*shift)
  var lean=Transform3D(bank,chest.origin-bank*chest.origin)
  s.set_bone_global_pose(spine,lean*chest)
  change=lean*change
 carry_pose(p,dt,change)
 for i in 2:
  var shoe=inv.basis.orthonormalized()*Basis(UP,yaw[i])*Basis(RIGHT,pitch[i])
  solve(p,i,goals[i],shoe)
 if p.gait_mix<1.:
  var mix=p.gait_mix
  var post=s.get_bone_global_pose(hip)
  var mixed=original.interpolate_with(post,mix)
  s.set_bone_global_pose(hip,mixed)
  var k=0
  for leg in ids:
   for j in leg:
    s.set_bone_pose(j,authored[k].interpolate_with(s.get_bone_pose(j),mix))
    k+=1
  var football=s.find_bone("Football")
  var b=s.get_bone_global_pose(football)
  if b.origin.y>.10 and b.origin.length()<1.45:
   s.set_bone_global_pose(football,mixed*post.affine_inverse()*b)
 s.force_update_all_bone_transforms()

var tuck=0.0
var pump=[]
# Sample the existing non-carry sprint for contralateral arm drive.
func swing_tracks(p):
 var anim=p.ap.get_animation("Sprint")
 for i in anim.get_track_count():
  if anim.track_get_type(i)!=Animation.TYPE_ROTATION_3D:continue
  var key=String(anim.track_get_path(i)).get_slice(":",1)
  if key in ["Clavicle.R","Arm.R","Forearm.R","Hand.R"] or (key.ends_with(".R") and key.count(".")==2):
   pump.append([p.sk.find_bone(key),i])

func carry_pose(p,dt,change):
 var s=p.sk
 var target=0.0
 if p.anim=="Secure Run" and p.act=="":target=smoothstep(1.1,4.2,p.v.length())
 tuck=move_toward(tuck,target,dt*(4.8 if target>tuck else 9.5))
 var amount=smoothstep(0,1,tuck)
 if amount>0.001:
  var sprint=p.ap.get_animation("Sprint")
  var moment=fposmod(phase+.03,2)*.5*sprint.length
  for pair in pump:
   var q=sprint.rotation_track_interpolate(pair[1],moment)
   s.set_bone_pose_rotation(pair[0],s.get_bone_pose_rotation(pair[0]).slerp(q,amount))
  var arm=s.find_bone("Arm.L")
  var elbow=s.find_bone("Forearm.L")
  var shoulder=s.get_bone_global_pose(arm)
  var sweep=Basis(RIGHT,.56*amount)
  var around_shoulder=Transform3D(sweep,shoulder.origin-sweep*shoulder.origin)
  s.set_bone_global_pose(arm,around_shoulder*shoulder)
  var fore=s.get_bone_global_pose(elbow)
  var wrap=Basis(UP,.68*amount)*sweep.inverse()
  var around_elbow=Transform3D(wrap,fore.origin-wrap*fore.origin)
  s.set_bone_global_pose(elbow,around_elbow*fore)
  change=around_elbow*around_shoulder*change
 # Football is a sibling of Hips, so propagate the exact same offset.
 var football=s.find_bone("Football")
 var origin=s.get_bone_global_pose(football)
 if origin.origin.y>.10 and origin.origin.length()<1.45:
  s.set_bone_global_pose(football,change*origin)
