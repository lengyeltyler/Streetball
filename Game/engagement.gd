extends RefCounted
# Reach is a locomotion overlay. Only a live collision can own the pair.
var reaching={}
var beaten={}
var struggles=[]
var last=""
var serial=0
# Lives through the whistle, cleared by set_play rather than the fall.
var contacts=[]
var age=0.

func reset():
 reaching.clear()
 beaten.clear()
 struggles.clear()
 last=""
 age=0.

func start(p):
 if not reaching.has(p.num) and not beaten.has(p.num):
  reaching[p.num]=0.
  p.cooldown=.37

# Estimate time to tackle from observable motion. A fixed distance makes
# fast encounters start the spin after the defender has already arrived.
func anticipate(g,r,move):
 var lead=r.moves[move].seconds/1.37
 for i in g.D:
  if g.blocked.has(i) or beaten.has(i):continue
  var p=g.players[i]
  if p.act=="Get Up":continue
  var gap=p.position-r.position
  var closing=r.v-p.v
  var speed=closing.dot(gap.normalized())
  if speed<=0.:continue
  var eta=maxf(0.,gap.length()-.65)/speed
  if eta>lead*.75:continue
  var closest=clampf(gap.dot(closing)/maxf(.01,closing.length_squared()),0.,lead)
  if (gap-closing*closest).length()<1.12:return true
 return false

func active_move(r,p):
 # Resolve against the displayed pose, independently of playback speed.
 if r.act=="Spin Move":
  var shoulders=(r.bone("Arm.L")-r.bone("Arm.R")).normalized()
  return shoulders.dot(r.transform.basis.x)<.86
 if r.act=="Stiff Arm":
  var hand=r.bone("Hand.L")
  var body=Geometry3D.get_closest_point_to_segment(hand,p.bone("Hips"),p.bone("Chest"))
  return (hand-r.position).dot(r.face)>.32 and hand.distance_to(body)<.32
 if r.act=="Hurdle":
  return r.bone("Hips").y>p.bone("Hips").y+.25
 return false

func escape(g,r,p,axis,square,dive):
 var outcome=contest(g,r,p,axis,square,dive)
 var ahead=0
 for k in g.D:
  if k!=p.num and not g.blocked.has(k) and not beaten.has(k) and (g.players[k].position.x-r.position.x)*g.dir>0.:ahead+=1
 contacts.append([r.num,p.num,outcome!="",ahead,g.elapsed])
 return outcome

func contest(g,r,p,axis,square,dive):
 # A clean stop requires the defender to be across the path. A chaser
 # facing the back of a jersey has no front-side leverage.
 var planted=not dive and square>.76 and p.v.dot(axis)>-.28 and r.v.dot(axis)<.1 and p.v.slide(axis).length()<p.sprint_speed()*.55
 var impact=clampf((p.v-r.v).dot(axis)/9.,0.,1.)
 var train=r.signature=="Freight Train" and r.straight>.24 and r.v.length()>4. and not g.spent.has("train")
 if g.spent.has("slip") or g.spent.has("power_break"):return ""
 # One collision gets one contest. Power and evasion never roll twice.
 var chance=0.
 if train:
  g.spent.train=true
  var force=r.rating("Power")+.16*r.rating("Balance")
  var stop=p.rating("Tackling")+.19*p.rating("Power")+.11*impact
  chance=clampf((.59 if planted else .82)+.51*(force-stop)-.12*impact,.28,.94)
 elif active_move(r,p):
  var leverage=r.rating("Elusiveness")+.06
  if r.act=="Stiff Arm":leverage=.64*r.rating("Power")+.36*r.rating("Balance")+.12
  if r.act=="Hurdle":leverage+=.23 if dive else -.32
  if planted:leverage-=.26
  leverage+=.24*(r.rating("Power")-p.rating("Power"))-.11*impact+.06*r.rating("Balance")
  if r.signature=="Vanishing Act" and r.act=="Spin Move":leverage+=.07
  var advantage=leverage-p.rating("Tackling")
  if advantage>0.:
   chance=clampf(.28+.44*advantage+.18*(1.-square)-.14*impact-(.16 if planted else 0.),.18,.79)
 if chance<=0. or g.rng.randf()>=chance:return ""
 r.v*=clampf(.83+.12*r.rating("Balance")-.14*impact,.68,.96)
 if train:
  g.spent.power_break=true
  r.start("Break Tackle",1.55)
 else:g.spent.slip=true
 return r.signature if train or r.signature=="Vanishing Act" else "Missed tackle"

func approach(p,r):
 var gap=r.position-p.position
 var dv=r.v-p.v
 var lead=clampf(-gap.dot(dv)/maxf(dv.length_squared(),.001),0.,.155)
 return gap.length()<=1.12 and gap.normalized().dot(p.face)>.57 and (gap+dv*lead).length()<.72

func reach(g,p,r,weight,close):
 if weight<=.001:return
 var s=p.sk
 var local=s.global_transform.affine_inverse()
 var center=r.bone("Hips").lerp(r.bone("Chest"),.28)
 var to_body=(r.position-p.position).normalized()
 # An open hand leads the runner, but never crosses behind the shoulder.
 var t=local*(center+to_body*lerpf(-.095,.018,close))
 t.z=maxf(.18,t.z)
 for sign_side in [-1,1]:
  var goal=t+Vector3(sign_side*lerpf(.31,.18*r.profile.width,close),sign_side*.023,0)
  g.ik.reach_arm(s,".L" if sign_side>0 else ".R",goal,Vector3(sign_side*.34,-.17,.01),weight)
 s.force_update_all_bone_transforms()

func before(g,dt):
 age+=dt
 for i in beaten.keys():
  beaten[i]-=dt
  if beaten[i]<=0.:beaten.erase(i)
 for i in reaching.keys():
  reaching[i]+=dt
  if g.state!="live" or g.blocked.has(i):
   reaching.erase(i)
   continue
  if reaching[i]>.225:
   reaching.erase(i)
   var p=g.players[i]
   p.driven=p.v.limit_length(3.)*.55
   p.cooldown=.32
   beaten[i]=.28
   last="miss"
   serial+=1

func overlay(g,dt):
 if g.state!="live":return
 var r=g.players[g.held]
 for i in reaching:
  var p=g.players[i]
  var t=reaching[i]
  var w=smoothstep(0.,.078,t)*(1.-smoothstep(.135,.222,t))
  p.posture.pivot(p.sk,"Chest",Vector3(-.22,0.,0.)*w)
  reach(g,p,r,w,0.)
 for j in range(struggles.size()-1,-1,-1):
  var e=struggles[j]
  var p=g.players[e.id]
  e.t+=dt
  var u=e.t/e.duration
  if e.owner!=g.held or u>=1.:
   struggles.remove_at(j)
   continue
  var load=sin(u*PI)
  var grip=smoothstep(.0,.22,u)*(1.-smoothstep(.32,.83,u))
  var distance=p.position.distance_to(r.position)
  var force=grip*(1.-smoothstep(.65,.94,distance))
  var scale=e.strength
  r.posture.pivot(r.sk,"Chest",Vector3(-.19,e.side*.38,e.side*.21)*load*scale)
  p.posture.pivot(p.sk,"Chest",Vector3(-.19,-e.side*.24,0)*load)
  reach(g,p,r,force,scale)
  # Resist the runner's stride, then shed to the outside. Roots are never snapped together.
  r.v=r.v.move_toward(e.flow,dt*scale*16.*force)
  p.v=p.v.move_toward(e.flow,dt*27.*force)
  if u>.36:p.driven=e.out*load*1.95
  if u<.55 and not e.brush and distance>.76:e.t=maxf(e.t,e.duration*.55)

func break_free(g,r,p,brush):
 var n=(p.position-r.position).normalized()
 var side=signf(r.face.cross(n).y)
 if side==0.:side=1.
 var flow=(r.v*.66+p.v*.34).limit_length(4.6)
 var out=(n*.46+Vector3.UP.cross(r.face)*side).normalized()
 var strength=.38 if brush else 1.
 # A shoulder brush leaves the feet under the defender. Full contact
 # commits the defender to the shed animation. A dive still has to land.
 var fatigue=1.-p.rating("Recovery")
 p.cooldown=.26+.25*fatigue if brush else .72+.39*fatigue
 beaten[p.num]=p.cooldown
 reaching.erase(p.num)
 p.v=p.v.lerp(flow,.63)
 r.v=r.v.lerp(flow,.65*strength)
 if not brush and p.act!="Diving Tackle":p.start("Shed Block",1.26)
 struggles.append({"owner":r.num,"id":p.num,"flow":flow,"out":out,"side":side,"strength":strength,"duration":.16 if brush else .31,"brush":brush,"t":0.})
 last="glance" if brush else "break"
 serial+=1
 g.sounds.cue("block")
