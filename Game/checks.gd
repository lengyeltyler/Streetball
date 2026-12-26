extends SceneTree
var g
var buttons=[]
var fails=0
var tick=1.0/60
func _initialize():
 call_deferred("test")
func check(cond,label):
 print("PASS " if cond else "FAIL ",label)
 if not cond:fails+=1
func cmd(axis=Vector3.ZERO,run=false,f=false,alt=false,jump=false,dive=false,skill=false,grab=false):
 return [axis,run,f,alt,jump,dive,skill,grab]
func setup(m,two=false,role=0):
 g.mode=m
 g.duo=two
 g.user=role
 g.reset()
 g.started=true
 g.rng.seed=123
func step(a,b=cmd()):
 g.test_inputs=[a,b]
 g._physics_process(tick)
func test():
 if "--wide" in OS.get_cmdline_user_args():root.size=Vector2i(1280,720)
 g=load("res://Practice.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 print("Viewport ",root.get_visible_rect().size)
 var a=g.players[0]
 var b=g.players[1]
 var base=a.stats.duplicate()
 check(g.book.ratings.size()==41 and a.ap.get_animation_list().size()>=51 and a.sk!=b.sk,"two rigs, 41 attributes and clip library")
 for m in g.book.moves:
  if not a.ap.has_animation(m.name) or abs(a.ap.get_animation(m.name).length-(m.end-m.start)/30)>.002:check(false,m.name)
 for i in [0,0,1,2,3,4,5]:
  setup(i)
  var deep=i==0 and g.reps==1
  var high=0.0
  var kicked=false
  var block=false
  var visible=true
  for k in 420:
   step(cmd(Vector3.RIGHT if i==1 or g.caught and i in [0,5] else Vector3.ZERO,true,k==1 and not deep or i==2 and k%75==0,deep and k==1))
   if g.flight:high=maxf(high,g.ball.position.y)
   if g.notice.contains("BLOCK"):block=true
   for p in [a,b]:
    if visible and not g.cam.is_position_in_frustum(p.position+Vector3.UP):print("frame ",k," ",p.position," ",g.cam.position," ",g.cam.unproject_position(p.position+Vector3.UP), " ",root.get_visible_rect())
    visible=visible and g.cam.is_position_in_frustum(p.position+Vector3.UP) and p.position.is_finite()
   if g.result!="":break
  print("  ",g.DRILLS[i]," / ",g.flight_type," / ",g.result," / apex ",snappedf(high,.01)," m")
  check(visible,"camera contains both player centers")
  if i==1:check(g.result.contains("TACKLE"),"pursuit and wrap")
  elif i==2:check(g.result.contains("HELD") and block,"two-body block, six-second stand")
  else:check(g.caught and g.result=="TOUCHDOWN" and g.held==1 and high>1.0,"release, flight, catch, score")
  if deep:check(g.flight_type=="Deep Pass" and high>2,"lofted throw")
 for assist in [false,true]:
  setup(0,true)
  g.auto_catch=false
  for k in 155:
   step(cmd(Vector3.ZERO,false,k==0),cmd(Vector3.ZERO,false,false,false,false,false,false,assist))
  check(g.caught==assist and (assist or g.result=="INCOMPLETE"),"manual catch held = "+str(assist))
 g.auto_catch=true
 setup(3,false,1)
 for k in 250:
  var move=Vector3.ZERO
  if g.flight and b.position.distance_to(g.flat(g.aim))>.12:move=b.position.direction_to(g.flat(g.aim))
  step(cmd(move))
  if g.caught:break
 check(g.caught and g.held==1,"human returner moves to the punt marker")
 setup(1,true)
 for k in 80:step(cmd(Vector3.RIGHT,true,false,false,k==0))
 check(a.act=="" and a.lift==0 and a.position.x>-3,"jump, travel and land")
 setup(0,true)
 for k in 145:step(cmd(),cmd(Vector3.LEFT,false,false,false,false,k==0))
 check(b.act=="" and b.position.x<0,"dive and recover")
 setup(1,true)
 for k in 150:
  step(cmd(Vector3.BACK,true))
  if g.result!="":break
 check(g.result=="OUT OF BOUNDS","sideline")
 setup(1,true)
 g.held=-1
 g.loose=true
 g.ball.position=b.position+Vector3.UP*.6
 g.vel=Vector3.ZERO
 for k in 40:step(cmd(),cmd())
 check(g.held==1 and not g.loose,"loose-ball pickup")
 var low=[]
 var high=[]
 for score in [35,90]:
  for key in a.stats:a.stats[key]=score
  setup(1,true)
  for k in 60:step(cmd(Vector3.RIGHT,true))
  var measures=[a.position.x+6,a.v.length(),a.energy,g.strength(a,true),g.error_span(a,10,true),g.catch_radius(a),g.contact_score(a,b,false),g.push_score(a,b)]
  for k in 12:step(cmd(Vector3.LEFT,true))
  measures.append(a.v.x)
  print("  ",score," / 1s distance, velocity, energy, deep velocity parameter, on-run spread, reach, tackle margin, block margin, velocity after reverse")
  print("  ",measures.map(func(x):return snappedf(x,.001)))
  if score==35:low=measures
  else:high=measures
 for i in 8:check(high[i]<low[i] if i==4 else high[i]>low[i],["acceleration","speed","stamina","power of pass","throwing dispersion","catch envelope","tackling","blocking"][i])
 a.stats=base.duplicate()
 var brakes=[]
 for agility in [35,90]:
  setup(1,true)
  a.stats.Agility=agility
  a.v=Vector3.RIGHT*6
  for k in 12:step(cmd(Vector3.LEFT,true))
  brakes.append(a.v.x)
 check(brakes[1]<brakes[0],"higher agility brakes sooner at equal entry speed")
 a.stats=base.duplicate()
 setup(2,true)
 for k in 130:step(cmd(),cmd(Vector3.LEFT,true))
 check(g.result.contains("BREAKTHROUGH"),"unblocked rusher crosses line")
 setup(1,true)
 for k in 60:
  step(cmd(Vector3.RIGHT,true),cmd(Vector3.LEFT,true,false,false,false,k==24))
  if g.result!="":break
 check(g.result.contains("TACKLE"),"diving tackle")
 setup(0,true)
 g.test_inputs=[]
 for key in [KEY_W,KEY_RIGHT,KEY_J]:
  var e=InputEventKey.new()
  e.pressed=true
  e.keycode=key
  e.physical_keycode=key
  Input.parse_input_event(e)
 Input.flush_buffered_events()
 for j in 15:g._physics_process(tick)
 check(a.position.z<1 and b.position.x>2,"independent physical keyboard inputs")
 for key in [KEY_W,KEY_RIGHT,KEY_J]:
  var e=InputEventKey.new()
  e.pressed=false
  e.keycode=key
  e.physical_keycode=key
  Input.parse_input_event(e)
 Input.flush_buffered_events()
 for key in [KEY_M,KEY_TAB,KEY_6,KEY_B,KEY_B,KEY_B,KEY_H]:
  var e=InputEventKey.new()
  e.pressed=true
  e.keycode=key
  g._unhandled_key_input(e)
 check(not g.duo and g.focus_id==1 and g.mode==5 and g.help and a.stats==base,"switch, reset and restore V5 without mutating ratings")
 print("Failures: ",fails)
 quit(fails)
