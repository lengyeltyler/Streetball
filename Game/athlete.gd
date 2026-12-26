extends Node3D
const MODEL=preload("res://Marcus-Reed-v5.glb")
var rig
var sk
var ap
var stats={}
var moves={}
var v=Vector3.ZERO
var face=Vector3.RIGHT
var energy=1.0
var straight=0.0
var act=""
var age=0.0
var length=0.0
var event=0.0
var fired=false
var anim=""
var cooldown=0.0
var ring
var tag
var lift=0.0
var driven=Vector3.ZERO
var num
var base
var dive_speed=0.0
var steer_rate=0.0
var plant=0.0
var strain=0.0
var idle_time=0.0
var sight=0.0
var recovering=0.0
var grounded_pose=[]
var dive_grip=Vector3.ZERO
var recovery_hand="Hand.R"
var gait_mix=1.0
var stride=preload("res://stride.gd").new()

func setup(id,book,color):
 num=id
 base=book.ratings
 stats=base.duplicate()
 rig=MODEL.instantiate()
 add_child(rig)
 ap=rig.get_node("AnimationPlayer")
 sk=rig.get_node("Marcus/Skeleton3D")
 stride.bind(sk)
 preload("res://contact.gd").cache_shoes(self)
 face_model=preload("res://polish.gd").face_mesh(sk)
 preload("res://polish.gd").install(ap,book)
 stride.swing_tracks(self)
 sk.get_node("Ball").hide()
 sk.get_node("Wheels").extra_cull_margin=3
 ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 for m in book.moves:
  moves[m.name]=m
  if m.loop:ap.get_animation(m.name).loop_mode=Animation.LOOP_LINEAR
 # Sample the V5 set position as a separate breathing hold. Keep the master clips untouched.
 var hold=ap.get_animation("Quick Pass").duplicate(true)
 for j in hold.get_track_count():
  while hold.track_get_key_count(j)>1:hold.track_remove_key(j,1)
 hold.length=1.0
 hold.loop_mode=Animation.LOOP_LINEAR
 if not ap.has_animation("Hold"):ap.get_animation_library("").add_animation("Hold",hold)
 ring=MeshInstance3D.new()
 # Cache the final stance, so a stopping foot can aim for a fixed
 # position while the torso is still transitioning out of the run.
 for stance in ["Hold","Ready","Ready Defense"]:
  ap.play(stance)
  ap.advance(0.)
  stride.stances[stance]=[]
  for leg in stride.ids:
   stride.stances[stance].append(sk.get_bone_global_pose(leg[2]))
  ap.stop()
 var tor=TorusMesh.new()
 tor.inner_radius=.39
 tor.outer_radius=.435
 ring.mesh=tor
 ring.position.y=.035
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 ring.material_override=mat
 add_child(ring)
 tag=Label3D.new()
 tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 tag.position.y=1.81
 tag.pixel_size=.0046
 tag.font_size=38
 tag.outline_size=11
 tag.modulate=color
 add_child(tag)

func rating(key):
 return float(stats[key])*.01

func reset_to(pos,dir):
 plant=0.0
 steer_rate=0.0
 strain=0.0
 grounded_pose.clear()
 recovering=0.0
 idle_time=0.0
 sight=0.0
 gait_mix=1.0
 position=pos
 v=Vector3.ZERO
 driven=v
 face=dir
 rotation.y=atan2(dir.x,dir.z)
 act=""
 anim=""
 straight=0
 cooldown=0
 energy=1
 rig.position.y=0
 ap.stop()
 stride.reset(self)

func start(clip,rate=1.0):
 if clip in ["Dive","Diving Tackle","Diving Catch","Goal Line Reach"]:
  dive_speed=clampf(v.dot(face)+.7,2.45+rating("Diving"),4.15+2.55*rating("Diving"))
 # The animation player cannot crossfade from a manually posed skeleton.
 grounded_pose.clear()
 if clip=="Get Up":
  # Contact can finish with either wrist on the ball. Carry that grip
  # through the unkeyed recovery instead of transferring across the chest.
  var at=socket()
  recovery_hand="Hand.L" if at.distance_squared_to(bone("Hand.L"))<at.distance_squared_to(bone("Hand.R")) else "Hand.R"
  dive_grip=at-(bone(recovery_hand)+face*.09+Vector3.UP*.04)
 if clip=="Get Up" and act=="Down":
  for j in sk.get_bone_count():grounded_pose.append(sk.get_bone_pose(j))
 act=clip
 age=0.0
 length=(moves[clip].end-moves[clip].start)/30.0/rate
 event=moves[clip].seconds/rate
 fired=false
 play(clip,rate)

func play(clip,rate):
 if anim!=clip or not ap.is_playing():
  var fade=.105
  if clip in ["Walk","Sprint","Secure Run","Fifth Gear","Backpedal"]:fade=.14
  if clip in ["Ready","Ready Defense"]:fade=.21
  if clip=="Hold":fade=.18
  if clip=="Secure Run" and anim in ["Chest Catch","Interception","Break Tackle"]:fade=.105
  if clip in ["Quick Pass","Spin Move","Stiff Arm"]:fade=.074
  if clip=="Get Up":fade=.21 if grounded_pose.is_empty() else 0.
  if clip in ["Dive","Goal Line Reach","Diving Tackle","Diving Catch"]:fade=.075
  # Godot scales the crossfade clock with speed_scale as well as the
  # clip. Preserve the launch blend even at high first-step cadence.
  if clip in ["Walk","Sprint"] and anim in ["Ready","Ready Defense"]:fade=.19
  ap.play(clip,fade*rate if anim!="" else 0.0)
  anim=clip
 ap.speed_scale=rate

var lookup={}
func bone(key):
 if not lookup.has(key):lookup[key]=sk.find_bone(key)
 return sk.global_transform*sk.get_bone_global_pose(lookup[key]).origin

func socket():
 var b=bone("Football")
 # The drop is part of the punt. Do not pull it back to the throwing hand.
 if act in ["Punt","Snap"]:return b
 # A high grip is legitimate. Ignore the authored flight only after it leaves the hands.
 # No ball track in Get Up. Keep the grip on the reaching hand until
 # the running clip has blended back in, even when the track goes to zero.
 if act=="Get Up" or recovering>0:
  var grip=bone(recovery_hand)+face*.09+Vector3.UP*.04
  if act=="Get Up":return grip+dive_grip*(1.-smoothstep(0,.12,age))
  # The clip's unkeyed ball track starts near the root. Let it take
  # over only as it returns to the carrying hand.
  var wrist=bone(recovery_hand)
  var socket_offset=(b-wrist).limit_length(.16)
  return grip.lerp(wrist+socket_offset,smoothstep(.02,.14,.14-recovering))
 if anim=="Secure Run" and b.y>.1:return b
 if act in ["Chest Catch","Interception","Receive Snap","Jump Catch","Diving Catch"] and age<event:
  var hands=(bone("Hand.L")+bone("Hand.R"))*.5
  return hands+face*.064+Vector3.UP*.032
 if anim in ["Stiff Arm","Touchdown","Hold","Break Tackle"] and b.y>.1 and b.distance_to(position)<1.6:return b
 var closest=minf(b.distance_to(bone("Hand.L")),b.distance_to(bone("Hand.R")))
 if b.y>.055 and closest<.234:return b
 return bone("Hand.R")+face*.09+Vector3.UP*.04

func sprint_speed():
 return (3.93+2.74*rating("Speed"))*(.73+.27*energy)

func advance_motion(dt,axis,run,focus,carrying,defending,bonus):
 cooldown=maxf(0,cooldown-dt)
 age+=dt
 if act!="" and age>=length:
  if act in ["Dive","Diving Tackle","Diving Catch","Goal Line Reach"]:
   start("Get Up",.8+.45*rating("Recovery"))
  else:
   if act=="Get Up" and carrying:recovering=.14
   act=""
 recovering=maxf(0.,recovering-dt)
 idle_time+=dt
 var prev=v
 var turn=axis.dot(v.normalized())
 if turn<.82 or not run:straight=0
 elif v.length()>4:straight+=dt
 var boost=signature=="Fifth Gear" and straight>1.5 and energy>.24
 var top=(sprint_speed() if run else 2.78)*bonus*(1.11 if boost else 1)
 var accel=6+10*rating("Acceleration")
 # A shallow adjustment should not brake like a reversal. Load the
 # outside leg as the requested direction departs from current travel.
 var moving=smoothstep(1.,5.8,v.length())
 var cut=moving*(1.-smoothstep(.05,.90,turn))
 var load=cut if act=="" else 0.
 if axis.length()<.1:load*=.63
 plant=lerpf(plant,load,1.-exp(-dt*(21. if load>plant else 10.)))
 if v.length()>1.:
  accel=lerpf(accel,10.+19.*rating("Agility"),1.-smoothstep(.24,.83,turn))
 var air=act in ["Jump","Jump Catch","Hurdle"]
 var prone=act in ["Dive","Diving Catch","Diving Tackle","Goal Line Reach"]
 if prone:
  v=face*dive_speed*(1-smoothstep(.43,.88,age/length))
 elif act=="Get Up" or act=="Touchdown":v=Vector3.ZERO
 elif air:
  v=v.move_toward(axis*top,dt*3)
 elif act in ["Drive Block","Pass Block","Wrap Tackle","Swim Rush","Shed Block"]:
  # Decelerate into contact instead of erasing approach velocity.
  var closing=lerpf(1.85,.28,smoothstep(event-.11,event+.12,age))
  v=v.move_toward(face*closing,dt*(24.+6.*rating("Balance")))
 else:
  if act=="Spin Move":top*=.49
  elif act!="":top*=.45 if act.contains("Pass") or act=="Punt" else .72
  var target=axis*top
  var braking=axis.length()<=.1
  var force=17.6+3.2*rating("Balance") if braking else accel
  # Ease only the last few frames into cruise or rest. Keep the initial
  # response and braking distance predictable on quick button taps.
  var gap=v.distance_to(target)
  if act=="" and gap<1.05:
   force*=lerpf(.34,1.,smoothstep(0,1.05,gap))
  if response>1. and act=="" and not braking:
   force*=1.+.16*(1.-smoothstep(.05,1.85,v.length()))
  v=v.move_toward(target,dt*force*response)
 if run and v.length()>4:
  energy=maxf(0,energy-dt*(.28-.16*rating("Stamina")))
 else:energy=minf(1,energy+dt*.19)
 position+=((prev+v)*.5+driven)*dt
 driven=driven.move_toward(Vector3.ZERO,dt*11)
 var aim=focus if focus.length()>.1 else axis
 if focus.length()<.1 and v.length()>.5 and axis.length()>.1:
  aim=v.normalized().lerp(axis,.24).normalized()
  # Start looking into a reversal before all forward momentum is gone.
  if turn<-.82 and v.length()<2.1:aim=axis
 # Turn the head before the shoulders. Under a hard reversal brake first, then pivot.
 var yaw0=rotation.y
 var wanted=0.0
 if aim.length()>.1 and not prone and not air and act!="Get Up":
  var diff=angle_difference(rotation.y,atan2(aim.x,aim.z))
  var cap=(7+8*rating("Agility"))*response
  if act=="" and focus.length()<.1:
   var wanted_rate=clampf(diff*15,-cap,cap)
   steer_rate=move_toward(steer_rate,wanted_rate,dt*101*response*response)
   if steer_rate*diff<0:steer_rate=0
   rotation.y+=clampf(steer_rate*dt,-absf(diff),absf(diff))
   wanted=clampf(diff*.45,-.54,.54)
  else:
   steer_rate=0
   rotation.y=rotate_toward(rotation.y,atan2(aim.x,aim.z),dt*cap)
  face=transform.basis.z
 else:
  steer_rate=0
 sight=lerpf(sight,wanted,1-exp(-dt*17))
 strain=lerpf(strain,clampf(angle_difference(yaw0,rotation.y)/maxf(dt,.001)*.09,-1,1),1-exp(-dt*11))
 var ground=not air and not prone and act not in ["Get Up","Touchdown","Punt","Fumble Recovery","Snap"]
 # Keep the stance leg through push-off and resume the stride before the jump clip ends.
 gait_mix=1.
 if air or prone:
  var alpha=age/length
  gait_mix=1.-smoothstep(.04,.22 if air else .17,alpha)
  if air:
   gait_mix+=smoothstep(.72,.90,alpha)
  ground=gait_mix>.001
 stride.prepare(self,dt,ground)
 if act=="":
  var speed=v.length()
  var clip="Ready Defense" if defending else "Ready"
  var rate=1.0
  if carrying:
   clip="Secure Run" if speed>.03 else "Hold"
   rate=clampf(speed/6.6,.55,1.4) if speed>.03 else 1.0
  elif speed>.03:
   # Avoid playing a fraction of Walk on the way into or out of a sprint.
   var running=speed>=2.01 or (run and axis.length()>.5) or (anim in ["Sprint","Fifth Gear"] and axis.length()<.1)
   clip=("Fifth Gear" if boost else "Sprint") if running else "Walk"
   if defending:
    var side_speed=v.dot(transform.basis.x)
    if absf(side_speed)>maxf(.6,absf(v.dot(face))*1.2):
     clip="Shuffle Left" if side_speed>0 else "Shuffle Right"
    elif v.dot(face)<-1:clip="Backpedal"
   rate=clampf(speed/(2.4 if clip=="Walk" else 6.7),.63,1.45)
  if speed>.03:
   var duration=ap.get_animation(clip).length
   rate=stride.cadence*duration*.5
   var change=anim!=clip
   play(clip,rate)
   if change:
    var offset=1.0 if clip=="Secure Run" else 0.0
    ap.seek(fposmod((stride.phase+offset)*.5*duration-rate*dt,duration),false)
  else:play(clip,rate)
 # The clip already contains takeoff. Layer just the rating-dependent height.
 lift=0.0
 if air:
  var u=clampf((age/length-.12)/.76,0,1)
  lift=4*u*(1-u)*.22*rating("Jumping")*(1.-gait_mix)
 rig.position.y=lift
 # The GLB has no tracks on Neck. Start from its rest transform each tick.
 sk.reset_bone_pose(sk.find_bone("Neck"))
 if not profile.is_empty() and num!=0:
  for joint in ["Hand.R","Hand.L"]:
   sk.reset_bone_pose(sk.find_bone(joint))
 ap.advance(dt)
 if not profile.is_empty():
  # Global IK transforms must never compound scale on unkeyed joints.
  for j in [1,2,3,4,11,12,13,14,30,31,32,33]:
   sk.set_bone_pose_scale(j,Vector3.ONE)
 stride.apply(self,dt)
 # Calm the head during weight transfer, without changing either hand.
 if act=="":
  var neck=sk.find_bone("Neck")
  var settle=1.-smoothstep(.03,1.5,v.length())
  var breath_wave=sin(idle_time*3.42*breath)*settle
  var head=sk.get_bone_global_pose(neck)
  head.basis=Basis.from_euler(Vector3(.018*breath_wave,sight,.078*strain-.036*plant*strain))*head.basis
  sk.set_bone_global_pose(neck,head)
 if not profile.is_empty():posture.apply(self,dt)
 if not grounded_pose.is_empty():
  var rising=smoothstep(0.,.175,age)
  if rising>=1.:grounded_pose.clear()
  else:
   for j in grounded_pose.size():
    sk.set_bone_pose(j,grounded_pose[j].interpolate_with(sk.get_bone_pose(j),rising))
 expression(dt,anim,idle_time,dt==0.)
 if tag.visible:tag.position.y=maxf(1.72,bone("Head").y+.79)

var face_model
var effort=0.
func expression(dt,clip,clock,snap=false):
 var goal=.44
 if clip in ["Sprint","Fifth Gear","Secure Run","Plant Left","Plant Right","Juke Left","Juke Right","Backpedal","Shuffle Left","Shuffle Right"]:goal=.72
 elif clip in ["Ready","Walk","Signal"]:goal=.16
 elif clip=="Touchdown":goal=0.
 elif clip not in ["Hold","Ready Defense","Backfield Read","Kneel"]:goal=.91
 if not profile.is_empty() and clip in ["Ready","Ready Defense"]:
  goal=[goal,.49,.23,.08,.64,.86,.24,.0,.22,.62][num]
 goal=minf(1.,goal+plant*.22)
 effort=goal if snap else lerpf(effort,goal,1.-exp(-dt*13.))
 face_model.set_blend_shape_value(0,effort)
 # Hold is a static cut from Quick Pass. Its face needs its own idle clock.
 if clip=="Hold":
  var t=fposmod(clock+num*.69,3.86)
  var close=smoothstep(2.28,2.35,t)*(1.-smoothstep(2.36,2.46,t))
  for side in [".R",".L"]:
   var eye=sk.find_bone("Eye"+side)
   sk.set_bone_pose_scale(eye,Vector3(1.,1.-.93*close,1.))
   var gaze=sk.find_bone("Gaze"+side)
   sk.set_bone_pose_position(gaze,Vector3(.006*sin(t*TAU/3.86),.001,0.))

var posture=preload("res://posture.gd").new()
var response=1.
var signature="Fifth Gear"
var tempo=1.
var breath=1.
var profile={}
func dress(data,book,team_color):
 profile=data
 signature=data.ability
 tempo=data.tempo
 breath=data.breath
 setup(int(data.id)-1,{"ratings":data.ratings,"moves":book.moves},team_color)
 rig.scale=Vector3.ONE*data.height
 if data.style!="crest":preload("res://tailor.gd").new().fit(face_model,data)
