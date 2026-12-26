extends Node3D
const Athlete=preload("res://athlete.gd")
const Field=preload("res://field.gd")
const HUD=preload("res://hud.gd")
const BOOK="res://Marcus-Playbook.json"
const COLORS=[Color("54ffe2"),Color("ffbb50")]
const KEYS=[[KEY_A,KEY_D,KEY_W,KEY_S,KEY_SHIFT,KEY_F,KEY_G,KEY_SPACE,KEY_E,KEY_Q],[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_J,KEY_K,KEY_L,KEY_I,KEY_O,KEY_U]]
const DRILLS=["ROUTES","OPEN FIELD","IN THE TRENCHES","PUNT RETURN","PICK SIX","SHOTGUN","FREE RUN"]
const GOALS=["Throw to your partner. Catch it and reach the right end zone.","Run right for six. The defender must time a tackle.","A protects the yellow stripe for 6 seconds. B tries to cross it.","Punt right. B fields it and returns left against A.","A throws through the lane. B intercepts and heads left.","A snaps backward. B secures the ball and runs right.","Move at your own pace. F toggles the ball. Press P for motion review."]
var book=JSON.parse_string(FileAccess.get_file_as_string(BOOK))
var players=[]
var turf=Field.new()
var hud=HUD.new()
var cam=Camera3D.new()
var ball=Node3D.new()
var shadow
var target
var stripe
var rng=RandomNumberGenerator.new()
var mode=6
var with_ball=true
var duo=false
var user=0
var focus_id=0
var held=0
var src=-1
var receiver=1
var flight=false
var loose=false
var vel=Vector3.ZERO
var aim=Vector3.ZERO
var eta=0.0
var clock=0.0
var started=false
var result=""
var notice=""
var toast=0.0
var completed=0
var reps=0
var help=false
var slow=false
var engaged=0.0
var previous=[{},{}]
var edges=[{},{}]
var snap_cam=true
var auto_catch=true
var kick=false
var caught=false
var practice_grade=0
var flight_type=""
var last_speed=0.0
var break_lock=0.0
var test_inputs=[]
var lost_time=0.0
var zoom=1.0
var gallery=null
var review=false
var review_id=0
var review_time=0.0
var review_pause=false
var step_once=false
var old_slow=false
const TAKES=["CARRY   /   FIRST STEP","SPRINT   /   NO BALL","CUT   /   90 DEGREES","BRAKE   /   REVERSE","JOG   /   SETTLE","HURDLE   /   LANDING","SPIN   /   REACCELERATE"]
var sounds=preload("res://foley.gd").new()
var end_age=0.0
var contact=null
var pending=[-1,-1]
var remaining=[0.,0.]
var ball_spin=0.0
var since_catch=1.0
var catches_at=Vector3.ZERO

func _ready():
 rng.randomize()
 add_child(turf)
 add_child(sounds)
 for i in 2:
  var p=Athlete.new()
  add_child(p)
  p.setup(i,book,COLORS[i])
  players.append(p)
 add_child(cam)
 cam.current=true
 cam.fov=42
 add_child(ball)
 var skin=SphereMesh.new()
 skin.radius=.105
 skin.height=.344
 skin.radial_segments=16
 var outer=turf.piece(skin,Vector3.ZERO,"944327")
 outer.reparent(ball,false)
 for y in [-.097,.097]:
  var band=turf.round_shape(Vector3(0,y,0),.09,.017,"fff0c7")
  band.reparent(ball,false)
 for y in range(-2,3):
  var lace=turf.box(Vector3(0,y*.022,.103),Vector3(.052,.009,.009),"ffebc4")
  lace.reparent(ball,false)
 shadow=turf.round_shape(Vector3.ZERO,.146,.006,"254c36")
 target=turf.round_shape(Vector3.ZERO,.36,.01,"f8d35b")
 stripe=turf.box(Vector3(-3,.017,0),Vector3(.09,.014,14),"ffca50")
 add_child(hud)
 reset()
 render_state(0)

func reset():
 contact=null
 edges=[{},{}]
 pending=[-1,-1]
 remaining=[0.,0.]
 held=-1 if mode==2 or (mode==6 and not with_ball) else 0
 players[1].visible=mode!=6 and not review
 players[1].tag.show()
 players[1].ring.show()
 players[0].tag.visible=mode!=6 and not review
 players[0].ring.visible=mode!=6 and not review
 focus_id=user
 clock=0
 started=false
 result=""
 end_age=0
 notice=""
 toast=0
 flight=false
 loose=false
 caught=false
 kick=false
 engaged=0
 break_lock=0
 lost_time=0
 src=-1
 flight_type=""
 since_catch=1.0
 ball_spin=0
 target.hide()
 stripe.visible=mode==2
 var starts=[[-5.0,2.0,1.0,-1.0],[-6.0,5.0,0.0,0.0],[-1.5,1.5,0.0,0.0],[-8.0,6.0,0.0,0.0],[-6.0,2.0,0.0,0.0],[.0,-4.5,0.0,0.0],[-5.,0.,0.,0.]][mode]
 for i in 2:
  var p=players[i]
  p.reset_to(Vector3(starts[i],0,starts[i+2]),Vector3.RIGHT if i==0 or mode==5 else Vector3.LEFT)
  p.advance_motion(0,Vector3.ZERO,false,Vector3.ZERO,held==i,mode in [1,2] and i==1,1)
 ball.visible=held>=0
 shadow.visible=ball.visible
 if held>=0:update_ball(0)
 snap_cam=true

# Preserve a tap even if both events arrive between physics ticks.
func _input(e):
 if not (e is InputEventKey) or not e.pressed or e.echo or help or review or gallery!=null:return
 for i in 2:
  var key=e.physical_keycode
  if KEYS[i].find(key)>=5:edges[i][key]=true

func _unhandled_key_input(e):
 if e.pressed and e.keycode==KEY_F7:
  get_tree().change_scene_to_file("res://Opening.tscn")
  return
 if not e.pressed or e.echo:return
 if gallery!=null:
  if e.keycode in [KEY_X,KEY_ESCAPE]:
   var old=gallery
   gallery=null
   old.leave(self)
  else:gallery.key(self,e.keycode)
  return
 if e.keycode==KEY_X and not review:
  gallery=preload("res://clip_view.gd").new()
  gallery.enter(self)
  return
 if e.keycode==KEY_P or (review and e.keycode==KEY_ESCAPE):
  review=not review
  help=false
  players[1].visible=not review
  players[0].tag.visible=not review
  players[0].ring.visible=not review
  if review:
   old_slow=slow
   slow=false
   review_id=0
   review_pause=false
   new_take()
  else:
   slow=old_slow
   reset()
   render_state(0)
  return
 if review:
  match e.keycode:
   KEY_SPACE:review_pause=not review_pause
   KEY_T:slow=not slow
   KEY_PERIOD:
    review_pause=true
    step_once=true
   KEY_RIGHT,KEY_LEFT:
    review_id=posmod(review_id+(1 if e.keycode==KEY_RIGHT else -1),TAKES.size())
    new_take()
   KEY_R:new_take()
  return
 if e.keycode in [KEY_H,KEY_ESCAPE]:
  help=not help
  pending=[-1,-1]
  edges=[{},{}]
 elif e.keycode>=KEY_1 and e.keycode<=KEY_7:
  mode=e.keycode-KEY_1
  help=false
  reset()
 elif e.keycode==KEY_R:reset()
 elif e.keycode==KEY_M and mode!=6:
  duo=not duo
  reset()
 elif e.keycode==KEY_TAB and not duo and mode!=6:
  user=1-user
  reset()
 elif e.keycode==KEY_N:sounds.sound_on=not sounds.sound_on
 elif e.keycode==KEY_C:auto_catch=not auto_catch
 elif e.keycode==KEY_T:slow=not slow
 elif e.keycode==KEY_V:
  zoom=1.0 if zoom>1 else 1.38
 elif e.keycode==KEY_B:
  practice_grade=(practice_grade+1)%3
  for key in book.ratings:
   players[0].stats[key]=[book.ratings[key],35,90][practice_grade]
  reset()
 elif e.keycode==KEY_ENTER:
  if result!="":reset()
  started=true

func tell(msg,seconds=1.0):
 notice=msg
 toast=seconds

func finish(msg):
 if result!="":return
 result=msg
 sounds.cue("hit" if "TACKLE" in msg else "end")
 reps+=1
 if msg.contains("TOUCHDOWN"):
  players[held].start("Touchdown")
 if contact==null:
  for p in players:p.v=Vector3.ZERO
 target.hide()

func read_keys(index):
 var k=KEYS[index]
 var pressed=[]
 var down=[]
 for key in k:
  var state=Input.is_physical_key_pressed(key)
  pressed.append(edges[index].has(key) or (state and not previous[index].get(key,false)))
  down.append(state)
  previous[index][key]=state
 edges[index].clear()
 var axis=Vector3(int(down[1])-int(down[0]),0,int(down[3])-int(down[2])).normalized()
 return [axis,down[4],pressed[5],pressed[6],pressed[7],pressed[8],pressed[9],down[5]]

func ai(i):
 var p=players[i]
 var other=players[1-i]
 var delta_p=other.position-p.position
 var dist=delta_p.length()
 var c=[Vector3.ZERO,false,false,false,false,false,false,false]
 var dest=p.position
 if loose:dest=flat(ball.position)
 elif flight:
  if receiver==i:
   dest=flat(aim)
   c[7]=true
  else:dest=other.position
 elif mode==2:
  dest=other.position if i==0 else Vector3(-4,0,clampf(other.position.z,-3,3))
  c[2]=dist<2.35
  c[1]=true
 elif held==i:
  if mode in [0,4,5] and not caught or mode==3 and not kick:
   c[2]=clock>.85+.6*(1-p.rating("Awareness"))
  else:
   var sign_x=-1 if mode in [3,4] and i==1 else 1
   dest=Vector3(14*sign_x,0,0)
   if mode not in [0,5] and dist<5 and delta_p.x*sign_x>0:
    dest=p.position+Vector3(sign_x*3,0,(1 if p.position.z<=0 else -1)*p.rating("Vision")*3)
   c[1]=true
   c[6]=mode not in [0,5] and dist<2.2
 elif mode==0:
  if not caught:
   dest=Vector3(4.8,0,-1.65)
   c[7]=true
  else:dest=other.position-Vector3(2,0,0)
 elif mode in [4,5] and not caught:
  dest=p.position
  c[7]=true
 elif mode==3 and not kick:
  dest=Vector3(6,0,0)
 else:
  dest=other.position+other.v*(.03+.16*p.rating("Play Recognition"))
  c[1]=true
  # Start gathering earlier against an oncoming sprinter. Avoid
  # spending the wrap wind-up sliding against the other body.
  var approach=(p.v-other.v).dot(delta_p.normalized())
  var lead=clampf((approach-3.)*.145,0.,1.51)
  c[2]=dist<1.75+1.7*p.rating("Pursuit")+lead and clock>.25
  c[5]=dist>3.1 and dist<3.5 and other.v.dot(delta_p)>1
 var gap=dest-p.position
 if gap.length()>.16:c[0]=gap.normalized()
 if flight and receiver==i:c[1]=gap.length()>1
 return c

func flat(v):
 return Vector3(v.x,0,v.z)

func strength(p,deep):
 return (8.0 if deep else 10.0)+p.rating("Arm Strength")*(7 if deep else 5)+p.rating("Throwing")*2

func error_span(p,d,deep):
 var skill=p.rating("Deep Accuracy" if deep else "Short Accuracy")*.68+p.rating("Throwing")*.32
 return (.055+d*(.056 if deep else .043))*(1-skill)+p.v.length()*.087*(1-p.rating("Throw on Run"))

func catch_radius(p):
 return .16+.32*p.rating("Catching")+.12*p.rating("Ball Tracking")+.07*p.rating("Awareness")

func contact_score(p,r,diving):
 return .42*p.rating("Tackling")+.2*p.rating("Power")+.2*p.rating("Defense")+.18*p.rating("Pursuit")+.15-.18*r.rating("Balance")-.34*r.rating("Break Tackle")-.14*r.rating("Power")-.09*r.rating("Elusiveness")-(.095 if diving else 0.0)

func push_score(a,b):
 var technique=a.rating("Pass Blocking" if a.act=="Pass Block" else "Run Blocking")
 return .32*a.rating("Blocking")+.36*technique+.32*a.rating("Power")-.32*b.rating("Pass Rush")-.42*b.rating("Block Shedding")-.26*b.rating("Power")

func launch(i):
 var p=players[i]
 var r=players[1-i]
 kick=p.act=="Punt"
 var deep=p.act=="Deep Pass"
 var pos=p.socket()

 var d=pos.distance_to(r.position)
 var t=clampf(d/strength(p,deep)+(.39 if deep else 0.0),.39,2.25)
 var predict=(.55+.45*r.rating("Route Running"))
 var to=r.position+r.v*t*predict
 if not duo and focus_id==i and mode==0 and not caught:
  to=Vector3(4.8,0,-1.65)
 if mode==5:
  t=.64-.14*p.rating("Snapping")
  to=p.position+Vector3(-4.5,0,rng.randf_range(-.84,.84)*(1-p.rating("Snapping")))
 elif mode==4:
  to=Vector3(2,0,rng.randf_range(-.62,.62)*(1-p.rating("Throwing")))
  t=.96 if deep else .69
 elif kick:
  t=1.15+p.rating("Punting")*.68
  to=p.position+Vector3(10+5*p.rating("Kick Power")+3*p.rating("Punting"),0,rng.randf_range(-1,1)*(1-p.rating("Kick Accuracy"))*3)
 else:
  var span=error_span(p,d,deep)
  to.z+=rng.randf_range(-span,span)
  to.x+=rng.randf_range(-span,span)
  to=pos+(to-pos).limit_length(strength(p,deep)*(1.65 if deep else 1.04))
 to.y=.97
 to.z=clampf(to.z,-7.8,7.8)
 aim=to
 eta=t
 vel=(to-pos)/t+Vector3.UP*(4.905*t)
 last_speed=vel.length()
 ball.position=pos
 src=i
 receiver=1-i
 held=-1
 flight=true
 flight_type=p.act
 sounds.cue("pass")
 target.position=flat(to)+Vector3.UP*.025
 target.show()
 tell(flight_type.to_upper(),.5)

# Keep a single late press through the end of an action. AI holds
# commands continuously, so only buffer edges from a human controller.
func buffered(i,c,dt):
 var p=players[i]
 remaining[i]-=dt
 if remaining[i]<=0:pending[i]=-1
 if result!="" or not started or (mode!=6 and not duo and i!=focus_id):
  pending[i]=-1
  return c
 for key in [5,4,6,3,2]:
  if not c[key]:continue
  pending[i]=-1
  if p.act!="" and p.length-p.age<=.115:
   pending[i]=key
   remaining[i]=.14
  return c
 if p.act=="" and p.cooldown<=0 and pending[i]>=0:
  c=c.duplicate()
  c[pending[i]]=true
  pending[i]=-1
 return c

func drive(i,c,dt):
 if mode!=6:c=buffered(i,c,dt)
 var p=players[i]
 var rival=players[1-i]
 var axis=c[0]
 var facing=Vector3.ZERO
 var opp=rival.position-p.position
 var guarding=mode==2 or ((mode==1 or mode==3 and kick or mode==4 and caught) and held==1-i)
 var bonus=1.0
 if guarding:
  bonus=.89+.12*p.rating("Coverage")+.07*p.rating("Pursuit")
  if opp.length()<4:facing=opp.normalized()
 if mode==0 and held!=i and not caught and clock<.65:bonus=.82+p.rating("Release")*.25
 if mode==3 and held==1 and i==1:bonus=.85+.2*p.rating("Returning")
 if flight and receiver==i:facing=flat(ball.position-p.position).normalized()
 if started and result=="" and p.act=="" and p.v.length()>5 and axis.length()>.1 and p.v.normalized().dot(axis)<.4:
  sounds.cue("cut")
 if not started or result!="":
  axis=Vector3.ZERO
  c=[axis,false,false,false,false,false,false,false]
  facing=Vector3.ZERO
 elif p.act=="" and p.cooldown<=0:
  if c[5]:
   if axis.length()>.1:
    p.face=p.face.rotated(Vector3.UP,clampf(angle_difference(p.rotation.y,atan2(axis.x,axis.z)),-.5,.5))
    p.rotation.y=atan2(p.face.x,p.face.z)
   p.start("Goal Line Reach" if held==i else ("Diving Catch" if flight else ("Diving Tackle" if guarding and mode!=2 else "Dive")))
  elif c[4]:
   if axis.length()>.1 and p.v.length()<1:p.v=axis*(1.3+1.4*p.rating("Jumping"))
   p.start("Hurdle" if held==i else ("Jump Catch" if flight else "Jump"),1.25-.33*p.rating("Jumping"))
  elif c[6] and held==i:
   p.start("Pump Fake" if mode==0 else "Stiff Arm")
  elif mode==2 and (c[2] or c[3]):
   p.start(("Pass Block" if c[3] else "Drive Block") if i==0 else ("Shed Block" if c[3] else "Swim Rush"))
  elif held==i and c[2] and mode==5 and not caught:
   p.start("Snap")
  elif held==i and (c[2] or c[3]) and (mode==0 or (mode==4 and not caught) or (mode==3 and i==0 and not kick)):
   p.start("Punt" if mode==3 else ("Deep Pass" if c[3] else "Quick Pass"))
  elif guarding and c[2]:p.start("Wrap Tackle")
  elif held==i and c[3]:
   p.start("Spin Move")
  elif flight and receiver==i and (c[7] or auto_catch) and eta<.43 and eta>-.09:
   var clip="Interception" if mode==4 else ("Receive Snap" if mode==5 else "Chest Catch")
   p.start(clip,clampf(p.moves[clip].seconds/maxf(.12,eta),.9,1.75))
 if p.act in ["Quick Pass","Deep Pass","Punt","Pump Fake"] or (mode==0 and held==i and not caught and axis==Vector3.ZERO):
  facing=opp.normalized()
 if p.act=="Pump Fake":bonus*=.7+.3*p.rating("Play Action")
 if p.act in ["Wrap Tackle","Drive Block","Pass Block","Swim Rush","Shed Block"]:facing=opp.normalized()
 if p.act in ["Chest Catch","Jump Catch","Interception","Receive Snap"] and flight and eta<.18:
  facing=flat(players[src].position-p.position).normalized()
 if p.act=="Chest Catch" and flight and axis.length()>.1:bonus*=1.2
 var anchor=p.position
 p.advance_motion(dt,axis,c[1],facing,held==i,guarding,bonus)
 if result!="":
  p.position=anchor
  p.v=Vector3.ZERO
 if p.act!="" and not p.fired and p.age>=p.event:
  p.fired=true
  if held==i and p.act in ["Quick Pass","Deep Pass","Punt","Snap"]:launch(i)

func collide(dt):
 var a=players[0]
 var b=players[1]
 var d=b.position-a.position
 var dist=d.length()
 var n=d.normalized() if dist>.0001 else Vector3.RIGHT
 var separation=.88 if mode==2 else .79
 if a.act in ["Wrap Tackle","Diving Tackle"] or b.act in ["Wrap Tackle","Diving Tackle"]:separation=.91
 if dist<separation:
  a.position-=n*(separation-dist)*.5
  b.position+=n*(separation-dist)*.5
 if mode==2:
  if dist<1.21 and engaged<=0:
   var active=a.act in ["Drive Block","Pass Block"] and abs(a.age-a.event)<.24
   var rush=b.act in ["Swim Rush","Shed Block"] and abs(b.age-b.event)<.24
   if active or rush:
    var q=push_score(a,b)+(.30 if active else 0.0)-(.22 if rush else 0.0)
    engaged=.48
    sounds.cue("hit")
    if q>=0:
     b.driven=n*(3.3+q*3)
     a.driven=n*1.1
     tell("BLOCK  /  SEALED")
    else:
     a.driven=-n*(3.9-q*3)
     b.driven=Vector3(-2,0,1.8)
     tell("SHED  /  THROUGH")
  if b.position.x<=-3:finish("B   /   BREAKTHROUGH")
  elif clock>=6:finish("A   /   LINE HELD")
 elif (mode in [1,3] or mode==4 and caught) and held>=0 and break_lock<=0 and not (mode==3 and not kick):
  var p=players[1-held]
  var r=players[held]
  var dive=p.act=="Diving Tackle"
  if p.act!="Wrap Tackle" and not dive:return
  if p.age<p.event-.21 or p.age>p.event+.17 or dist>(1.15 if dive else 1.02):return
  var line=(r.position-p.position).normalized()
  var square=p.face.dot(line)
  if square<.24:return
  var across=absf(r.v.dot(line.cross(Vector3.UP)))
  var q=contact_score(p,r,dive)
  # A glancing grab against a runner crossing at speed is easier to shed.
  q-=.23*(1.-smoothstep(.24,.88,square))+.14*smoothstep(2.,6.,across)
  q+=.045*clampf(p.v.dot(line)/5.,0.,1.)
  if r.act in ["Stiff Arm","Spin Move"] and abs(r.age-r.event)<.31:q-=.35
  if r.act=="Hurdle" and abs(r.age-r.event)<.22:q-=.42
  if q>=0:
   if q>.31 and rng.randf()>(.42+.56*r.rating("Ball Security")):
    held=-1
    loose=true
    vel=line*2.7+r.v*.23+Vector3.UP*2.6
    lost_time=0
    tell("FUMBLE")
   else:
    contact=preload("res://contact.gd").new()
    contact.begin(r,p,dive)
    finish("TACKLE   /   DOWN")
  else:
   # Redirect a missed wrap off the ball-side shoulder.
   var away=(p.position-r.position).normalized()
   var shoulder=away.cross(Vector3.UP)
   if shoulder.dot(r.v)<0:shoulder=-shoulder
   p.driven=away*2.55-shoulder*1.35
   r.driven=shoulder*(.9+r.rating("Balance"))-away*.4
   sounds.cue("hit")
   r.start("Break Tackle",1.5)
   break_lock=.85
   tell("BROKEN TACKLE")

func update_ball(dt):
 if held>=0:
  var p=players[held]
  since_catch+=dt
  # Decelerate into the moving grip instead of pausing at the first
  # catchable point and accelerating back into the receiver.
  var u=clampf(since_catch/.085,0.,1.)
  var grip=p.socket()
  ball.position=catches_at.lerp(grip,1.-pow(1.-u,2))
  ball.rotation=Vector3(PI*.5-.25*p.stride.tuck,p.rotation.y-.28*p.stride.tuck,0)
 elif flight or loose:
  var g=Vector3.DOWN*9.81
  ball.position+=vel*dt+g*(.5*dt*dt)
  vel+=g*dt
  eta-=dt
  ball.rotation=Vector3(acos(clampf(vel.normalized().y,-1,1)),atan2(vel.x,vel.z),0)
  ball_spin+=dt*24
  ball.rotate_object_local(Vector3.UP,ball_spin)
  if flight:
   var p=players[receiver]
   var hands=(p.bone("Hand.L")+p.bone("Hand.R"))*.5
   var reach=catch_radius(p)
   if p.act=="Diving Catch":reach+=.24*p.rating("Diving")
   if p.act=="Jump Catch":reach+=.19*p.rating("Jumping")
   if players[src].position.distance_to(p.position)<2:reach*=.65+.37*p.rating("Contested Catch")
   if mode==4:reach*=.6+.55*p.rating("Interception")
   var ready=p.act in ["Chest Catch","Diving Catch","Jump Catch","Interception","Receive Snap"] and abs(p.age-p.event)<.11+.14*p.rating("Catching")
   if ready and eta<.24 and ball.position.distance_to(hands)<reach:
    catches_at=ball.position
    since_catch=0
    sounds.cue("catch")
    held=receiver
    caught=true
    completed+=1
    flight=false
    target.hide()
    if not duo and mode in [0,5]:focus_id=held
    tell("FIELDING   /   RETURN LEFT" if kick or mode==4 else "COMPLETE   /   RUN RIGHT",1.3)
    return
  if ball.position.y<=.104 and vel.y<0:
   ball.position.y=.104
   vel.y=0.0 if abs(vel.y)<.42 else -vel.y*.37
   vel.x*=.67
   vel.z=vel.z*.6+rng.randf_range(-.5,.5)*vel.y
   if flight:
    flight=false
    loose=true
    lost_time=0
    target.hide()
    if not kick:finish("INCOMPLETE")
  if loose and result=="":
   lost_time+=dt
   for p in players:
    if lost_time>.19 and p.position.distance_to(ball.position)<.55+.34*p.rating("Recovery"):
     held=p.num
     catches_at=ball.position
     since_catch=0.
     loose=false
     p.start("Fumble Recovery",1.3)
     if not duo and mode in [0,5]:focus_id=held
     tell("RECOVERED")
     break

func new_take():
 reset()
 step_once=false
 review_time=0
 var a=players[0]
 held=-1 if review_id in [1,4] else 0
 var dir=Vector3.LEFT if held==0 else Vector3.RIGHT
 a.reset_to(-dir*5+Vector3.FORWARD,dir)
 a.advance_motion(0,Vector3.ZERO,false,Vector3.ZERO,held==0,false,1)
 ball.visible=held==0
 shadow.visible=held==0
 stripe.hide()
 target.hide()
 review_camera()

func review_camera():
 var a=players[0]
 if held==0:
  update_ball(0)
  shadow.position=flat(ball.position)+Vector3.UP*.022
 var center=a.position+Vector3.UP*.81
 var offset=Vector3(-1.55,.86,3.45) if held==0 else Vector3(0,.73,3.7)
 if review_id==5:offset=Vector3(-1.0,1.12,4.63)
 if review_id==2:offset=Vector3(-1.6,1.3,3.82)
 cam.position=center+offset
 cam.look_at(center)
 hud.paint(self)

func watch(delta):
 var a=players[0]
 var dt=delta*(.38 if slow else 1.)
 if step_once:dt=1./60.
 if not review_pause or step_once:
  var axis=Vector3.ZERO
  if review_time>=.25 and review_time<2.17:
   axis=Vector3.LEFT if held==0 else Vector3.RIGHT
   if review_time>=1.05:
    if review_id==2:axis=Vector3.BACK
    if review_id==3:axis=Vector3.RIGHT
  if review_id in [5,6] and review_time<.85 and review_time+dt>=.85:
   a.start("Hurdle" if review_id==5 else "Spin Move")
  a.advance_motion(dt,axis,review_id!=4,Vector3.ZERO,held==0,false,1)
  review_time+=dt
  step_once=false
  if review_time>=3.0:
   review_id=(review_id+1)%TAKES.size()
   new_take()
 review_camera()

func _physics_process(delta):
 if gallery!=null:
  gallery.tick(self,delta)
  return
 var inputs=[read_keys(0),read_keys(1)]
 if review:
  watch(delta)
  return
 if help:
  hud.paint(self)
  return
 if test_inputs.size()>0:inputs=test_inputs.duplicate(true)
 if mode==6:
  free_run(inputs[0],delta*(.38 if slow else 1.))
  return
 var dt=delta*(.38 if slow else 1.0)
 for i in (2 if duo else 1):
  if inputs[i][0].length()>.1 or inputs[i].slice(2).has(true):started=true
 if started and result=="":clock+=dt
 if result!="":end_age+=dt
 if contact!=null:
  contact.step(dt)
  update_ball(dt)
  render_state(dt)
  return
 toast-=dt
 engaged-=dt
 break_lock-=dt
 for i in 2:
  var c=inputs[i] if duo else (inputs[0] if focus_id==i else ai(i))
  drive(i,c,dt)
 if started and result=="":collide(dt)
 update_ball(dt)
 for p in players:
  var x=p.position.x
  var z=p.position.z
  if p.num==held and result=="":
   if abs(z)>7 or abs(x)>15:finish("OUT OF BOUNDS")
   elif (x>=12.5 and (mode==1 or mode in [0,5] and caught or mode in [3,4] and held==0 and (kick or caught))) or (mode in [3,4] and held==1 and x<=-12.5):finish("TOUCHDOWN")
   elif p.act=="Goal Line Reach" and p.age>.76:finish("DOWN   /   DIVE")
  p.position.x=clampf(x,-14.9,14.9)
  p.position.z=clampf(z,-6.98,6.98)
 if (flight or loose) and (abs(ball.position.z)>7.4 or abs(ball.position.x)>15.4):
  finish("BALL OUT")
  flight=false
  loose=false
 if clock>24:finish("REP COMPLETE")
 render_state(dt)

func free_run(c,dt):
 var a=players[0]
 if c[0].length()>.1 or c.slice(2).has(true):started=true
 if started:clock+=dt
 toast-=dt
 c=buffered(0,c,dt)
 if c[2] and a.act=="":
  with_ball=not with_ball
  held=0 if with_ball else -1
  ball.visible=with_ball
  shadow.visible=with_ball
  tell("BALL ON" if with_ball else "HANDS FREE",.6)
 # Slow into the boundary before it would drag a planted shoe.
 for k in [0,2]:
  var edge=14.6 if k==0 else 6.65
  if signf(a.position[k])==signf(c[0][k]):
   c[0][k]*=smoothstep(.08,1.48,edge-absf(a.position[k]))
 drive(0,c,dt)
 a.position.x=clampf(a.position.x,-14.7,14.7)
 a.position.z=clampf(a.position.z,-6.7,6.7)
 if absf(a.position.x)>=14.69:a.v.x=0
 if absf(a.position.z)>=6.69:a.v.z=0
 update_ball(dt)
 render_state(dt)

func render_state(dt):
 shadow.position=flat(ball.position)+Vector3.UP*.022
 var a=players[0]
 var b=players[1]
 if mode==6 and not review:
  var radius=5.65 if zoom==1.0 else 4.25
  var center=a.position+Vector3.UP*(.85+a.lift*.58)+a.v*.09
  var offset=Vector3(0,.347,.938)*radius
  cam.position=cam.position.lerp(center+offset,1 if snap_cam else 1-exp(-dt*11.0))
  cam.rotation=Vector3(-.354,0,0)
  snap_cam=false
  hud.paint(self)
  return
 var mid=(a.position+b.position)*.5
 var width=abs(a.position.x-b.position.x)
 var depth=abs(a.position.z-b.position.z)
 var radius=maxf(7.25,maxf(width*.89+3.8,depth*1.25+5))/zoom
 var aspect=get_viewport().get_visible_rect().size.aspect()
 radius=maxf(radius,((width*.5+1.7)/(.355*aspect)+depth*.43)/zoom)
 if flight:
  radius=maxf(radius,ball.position.y*2.5+2.8)
  mid.y=ball.position.y*.3
 var eye=mid+Vector3(0,radius*.56+.95,radius*.84)
 cam.position=cam.position.lerp(eye,1 if snap_cam else 1-exp(-dt*6))
 cam.rotation=Vector3(-.589,0,0)
 snap_cam=false
 for i in 2:
  var p=players[i]
  p.tag.visible=contact==null
  p.ring.visible=contact==null
  p.tag.text=("A" if i==0 else "B")+("  •  CPU" if not duo and focus_id!=i else ("  •  P2" if duo and i==1 else "  •  P1"))
  p.ring.scale=Vector3.ONE*(1.24 if held==i else 1.0)
 hud.paint(self)
