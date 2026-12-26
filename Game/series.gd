extends Node3D
const Reception=preload("res://reception.gd")
const Grid=preload("res://grid.gd")
var orientation=1
var fair_requested=false
var incoming=null
var returning=false
var return_start=0.
var left_end=false
var stalled=0.
var progress=0.
var pass_kind=1
var switch_time=0.
var switch_origin=Transform3D.IDENTITY
var paired_seed=-1
var release_kind=1
const OFF=[[2,0,1,3,4],[7,5,6,8,9]]
const DEF=[[4,0,1,2,3],[9,5,8,7,6]]
const TEAMS=["MAPLE ST","SCHOOLYARD"]
const INK=[Color("64ffe1"),Color("ffc452")]
const PLAYS=["Corner post","Scissors","Buttonhook","Sweep"]
const CALLS=["Man","Two deep","Press","Blitz"]
const LANES=[
 [[5,-5],[12,-2],[24,-2],[0,0]],
 [[3,4],[10,5],[25,5],[0,0]],
 [[1,1.5],[6,1.65],[20,2],[0,0]],
 [[3,1],[7,-1],[17,-1],[0,0]]]
const ZERO=Vector3.ZERO
var turf=preload("res://field.gd").new()
var sounds=preload("res://foley.gd").new()
var cam=Camera3D.new()
var ball=Node3D.new()
var hud=preload("res://score.gd").new()
var players=[]
var shadow
var stripe
var marker
var user=0
var auto=false
var paused=false
var state="set"
var side=0
var dir=1
var score=[0,0]
var opener=0
var drive=0
var down=1
var line=-9.
var goal=0.
var play=0
var call=0
var last=[-1,-1]
var coverage=preload("res://coverage.gd").new()
var scout=preload("res://scout.gd").new()
var repeat=false
var O
var D
var qb
var held
var control
var clock=0.
var last_call=[-1,-1]
var pressure_level=0.
var route_adjust=Vector3.ZERO
var elapsed=0.
var dead=0.
var result=""
var flash=""
var ttl=0.
var turnover=false
var gain=0.
var contact
var engage=preload("res://engagement.gd").new()
var routes=[]
var nodes=[]
var blocked={}
var spent={}
var pass_to=-1
var launch=ZERO
var landing=ZERO
var air=0.
var duration=0.
var height=0.
var queued=-1
var action=0
var rng=RandomNumberGenerator.new()
var ball_from=ZERO
var grip_time=0.
var recap=[]
var show_card=-1
var start_ball=ZERO
var committed=false
var defender=-1
var intercepted=false
var ik=preload("res://contact.gd").new()
var drop_at=ZERO
var snap_source=ZERO
var fixed_read=-1
var last_target=[-1,-1]
var close_view=false
var lens=0.
var kick=preload("res://kicking.gd").new()
const TEMPO=[.66,.78,1.]
const SPEED_NAMES=["Relaxed","Game","Classic"]
var speed_index=1
var pending_time=0.
var sim_tick=0
const STEP=1./60.
var action_left=0.
var catch_grace=0.
var assignments={}
var rush_rank=[]
var queue_time=0.
var tactics=preload("res://tactics.gd").new()
var last_sweep=false
var flank=1
var sight=Vector3.ZERO
var angle_bias=0.
var target_bias=0.
var catch_rotation=Quaternion.IDENTITY
var contest_by=-1

var motion_plan=[]
func _ready():
 for i in 10:motion_plan.append([ZERO,false,ZERO,false,1.])
 Input.use_accumulated_input=false
 rng.randomize()
 var book=JSON.parse_string(FileAccess.get_file_as_string("res://Marcus-Playbook.json"))
 var roster=JSON.parse_string(FileAccess.get_file_as_string("res://Roster.json"))
 add_child(turf)
 kick.install(turf)
 add_child(sounds)
 for i in 10:
  var p=preload("res://athlete.gd").new()
  add_child(p)
  p.dress(roster[i],book,INK[i/5])
  p.tag.visible=false
  players.append(p)
 add_child(cam)
 cam.current=true
 cam.fov=41
 add_child(ball)
 var skin=SphereMesh.new()
 skin.radius=.105
 skin.height=.344
 skin.radial_segments=16
 var outer=turf.piece(skin,Vector3.ZERO,"944327")
 outer.reparent(ball,false)
 outer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for y in [-.097,.097]:
  var band=turf.round_shape(Vector3(0,y,0),.09,.017,"fff0c7")
  band.reparent(ball,false)
  band.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for y in range(-2,3):
  var lace=turf.box(Vector3(0,y*.022,.103),Vector3(.061,.013,.013),"ffebc4")
  lace.reparent(ball,false)
  lace.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 shadow=turf.round_shape(Vector3.ZERO,.146,.006,"254c36")
 stripe=turf.box(Vector3(0,.023,0),Vector3(.065,.013,Grid.W*2.),"7bcfff")
 marker=turf.box(Vector3(0,.030,0),Vector3(.146,.014,Grid.W*2.),"ffcb4b")
 var edging=turf.box(Vector3(0,.019,0),Vector3(.218,.006,Grid.W*2.),"68491f")
 edging.reparent(marker,true)
 hud.g=self
 add_child(hud)
 reset_series()
 if OS.get_cmdline_user_args().size() and OS.get_cmdline_user_args()[0] in ["baseline","candidate","native","followup"]:add_child(preload("res://trial.gd").new())

func reset_series(first_team=0):
 # Clear unkeyed joints left by manual contact and arm poses on rematch.
 for p in players:p.sk.reset_bone_poses()
 pending_time=0.
 sim_tick=0
 scout.reset()
 incoming=null
 opener=first_team
 score=[0,0]
 drive=0
 last=[-1,-1]
 last_target=[-1,-1]
 last_call=[-1,-1]
 recap.clear()
 new_drive()

func new_drive():
 side=(drive+opener)%2
 dir=(1-2*side)*orientation
 down=1
 if paired_seed>=0:rng.seed=paired_seed*100+drive
 line=-Grid.START*dir if incoming==null else float(incoming)
 incoming=null
 if drive>=4:line=(Grid.GOAL-25.*Grid.Y)*dir
 if drive>=6:
  down=4
  line=(Grid.GOAL-3.*Grid.Y)*dir
 goal=Grid.target(line,dir)
 O=OFF[side]
 D=DEF[1-side]
 qb=O[0]
 set_play()

func point(x,z):
 return Vector3(line+x*dir,0,z)
func set_play(redial=false):
 kick.reset()
 pass_kind=1
 release_kind=1
 returning=false
 switch_time=0.
 fair_requested=false
 stalled=0.
 progress=-INF
 stripe.show()
 marker.show()
 tactics.reset()
 scout.align(side)
 coverage.reset()
 if not redial:coverage.align(paired_seed if paired_seed>=0 else rng.seed,drive,recap.size())
 pressure_level=0.
 route_adjust=ZERO
 target_bias=0.
 contest_by=-1
 cam.fov=41.
 action_left=0.
 catch_grace=0.
 queue_time=0.
 defender=-1
 assignments.clear()
 state="set"
 result=""
 blocked.clear()
 engage.reset()
 spent.clear()
 ttl=0
 clock=0.
 elapsed=0.
 contact=null
 pass_to=-1
 queued=-1
 action=0
 turnover=false
 grip_time=0.
 committed=false
 held=O[4]
 control=qb if side==user else D[0]
 if not redial:flank=1
 if (side!=user or auto) and not redial:
  flank=-1 if rng.randf()<.5 else 1
  play=rng.randi_range(0,3)
  if play==last[side] and rng.randf()<.61:play=posmod(play+rng.randi_range(1,3),4)
  if down>=3 and absf(goal-line)>4. and play==3:play=rng.randi_range(0,2)
  elif absf(goal-line)<1.6 and rng.randf()<.55:play=3
 if not redial and (side==user or auto):
  call=rng.randi_range(0,3)
  if down>=3 and rng.randf()<.54:call=1 if absf(goal-line)>4. else rng.randi_range(2,3)
  # Use the previous snap, never the human play selection.
  if scout.book.run>1.4 and rng.randf()<.47:call=2
  elif scout.book.deep>1.35 and down<4 and rng.randf()<.31:call=1
  if last_call[side]==call and rng.randf()<.39:call=posmod(call+rng.randi_range(1,3),4)
 stripe.position.x=line
 marker.position.x=goal
 var a=[[-1.72,0],[-.28,-5],[-.36,3.3] if play==3 else [-.36,4.8],[-1.57,1.53] if play==3 else [-1.57,2],[0,0]]
 var b=[[4.6,0],[2.1,-4.75],[2.1,4.7],[1.65,1.8],[.85,0]]
 # Give each shell a readable pre-snap silhouette, including goal-line compression.
 if call==1:b=[[2.36,-1.68],[4.24,-4.1],[4.24,4.1],[2.25,1.8],[.85,0]]
 elif call==2:b=[[4.85,.22],[.91,-4.9],[.94,4.73],[1.13,2.04],[.85,0]]
 elif call==3:b=[[4.32,.1],[2.65,-4.13],[2.55,4.22],[1.07,1.64],[.85,0]]
 for j in 5:
  for k in 2:
   var v=a[j] if k==0 else b[j]
   var p=players[(O if k==0 else D)[j]]
   var spot=point(v[0],v[1]*flank*(1.38 if absf(v[1])>3. else 1.))
   if k==1 and not returning:
    spot+=coverage.front(self,j)
    if j==0:
     spot.z+=scout.side_bias*.87
     spot.x+=dir*(.73*smoothstep(1.,2.6,scout.book.deep)-.68*smoothstep(1.,2.6,scout.book.keep))
    if j in [1,2] and j==scout.marked:spot.x+=dir*scout.shade*lerpf(.52,.12,scout.under())
   spot.x=clampf(spot.x,-Grid.BACK+.6,Grid.BACK-.6)
   p.reset_to(spot,Vector3.RIGHT*dir*(1 if k==0 else -1))
   p.idle_time=p.num*.317
   p.advance_motion(0.,ZERO,false,ZERO,false,k==1,1.)
 make_routes()
 present(0.)
 var margin=score[1-side]-score[side]
 if drive>=6 or down!=4 or (side==user and not auto):return
 var reply=drive>=3 and drive%2==1
 var distance=Grid.BACK+7*Grid.Y-line*dir
 var yards=absf(goal-line)/Grid.Y
 var specialist=kick.recommended(self)
 var possible=distance<=kick.max_range(specialist)
 if reply and margin>3:return
 if possible and (reply or yards>1.45 or distance<=kick.reliable(specialist)):
  kick.select(self)
 elif not reply and drive<3 and yards>2. and Grid.GOAL-line*dir>kick.punt_range(kick.recommended(self))+2.*Grid.Y and not (drive==2 and margin>0):
  kick.select(self,true)

func make_routes():
 routes=[]
 nodes=[0,0,0,0]
 for j in 4:
  var path=[]
  for k in 3:
   var xy=LANES[j][k]
   if play==1:xy=[[[2,-5],[8,4],[18,4]],[[2,5],[8,-4],[16,-4]],[[-1,-3],[5,-5],[20,-5]],[[3,0],[9,1],[21,1]]][j][k]
   elif play==2:xy=[[[8,-5],[6,-4],[6,-4]],[[6,5],[4,4],[4,4]],[[1,2],[6,-2],[19,-3]],[[2,0],[6,1],[18,1]]][j][k]
   elif play==3:xy=[[[4,-4],[8,0],[15,2]],[[3,5],[8,5],[20,5]],[[-1,4],[4,5],[22,4]],[[2,2],[5,4],[17,5]]][j][k]
   var pos=point(xy[0]*(1.32 if play!=3 else 1.),xy[1]*flank*1.48)
   pos.x=clampf(pos.x,-Grid.BACK+.8,Grid.BACK-.8)
   path.append(pos)
  routes.append(path)

func snap():
 if kick.active:
  kick.press(self)
  return
 state="snap"
 last_call[side]=call
 last_sweep=scout.book.run>1.36
 repeat=last[side]==play
 fixed_read=last_target[side] if repeat else -1
 last_target[side]=-1
 last[side]=play
 var c=players[held]
 c.start("Snap",1.75 if held==9 else 1.36)
 players[qb].start("Receive Snap",1.12)
 clock=0.
 start_ball=ball.position
 snap_source=start_ball
 note("Backbeat" if qb==7 else PLAYS[play],.82)

func note(msg,t=1.):
 flash=msg
 ttl=t
func next_drive_index():
 var skip=returning and result.begins_with("RETURN TD") and drive<3
 if returning and drive>=4 and drive%2==0:
  skip=result.begins_with("RETURN TD") or result.begins_with("CONVERSION")
 return drive+1+int(skip)

func next():
 if turnover:
  drive=next_drive_index()
  if drive>=4 and drive%2==0 and score[0]!=score[1]:
   state="final"
   return
  new_drive()
 else:set_play()

func exchange(reason,x):
 whistle(reason,x,true)

func start_return(index,reason):
 var old_air=ball.position
 switch_origin=cam.global_transform
 switch_time=.46 if kick.active else .28
 kick.reset()
 returning=true
 sight=sight.lerp(players[index].position,.32)
 side=1-side
 dir=-dir
 var temp=O
 O=D
 D=temp
 qb=O[0] if O[0]!=index else O[1]
 play=0
 committed=true
 blocked.clear()
 engage.reset()
 assignments.clear()
 spent.clear()
 stripe.hide()
 marker.hide()
 pass_to=-1
 action=0
 queued=-1
 elapsed=0.
 stalled=0.
 progress=-INF
 return_start=players[index].position.x
 left_end=return_start*dir> -Grid.GOAL
 for a in players:
  if a.act in ["Pass Block","Drive Block","Shed Block"]:a.act=""
 ball.position=old_air
 secure(index)
 control=index if user==side else D[0]
 if user!=side:
  for i in D:
   if players[i].position.distance_to(players[index].position)<players[control].position.distance_to(players[index].position):control=i
 note(reason+"   "+("▶" if dir>0 else "◀"),1.6)
 if return_start*dir>=Grid.GOAL:whistle("RETURN TD   +6",return_start,false,6)

func whistle(reason,spot,loss=false,points=0):
 if state in ["dead","final"]:return
 if state=="live" and not returning and not kick.active and not scout.recorded:
  scout.see(0,0.,players[held].position.z,held!=qb,held==qb and committed,false)
 state="dead"
 dead=0.
 result=reason
 drop_at=ball.position
 gain=(spot-(return_start if returning else line))*dir
 turnover=returning or loss or points>0
 incoming=null
 if drive>=6 and points==6:
  points=2
  result="CONVERSION   +2"
  score[side]+=points
 elif points>0:score[side if points!=2 else 1-side]+=points
 elif not turnover:
  line=clampf(spot,-Grid.GOAL+.001,Grid.GOAL-.001)
  if (spot-goal)*dir>=-.00001 and drive<6:
   down=1
   goal=Grid.target(line,dir)
   result+="   /   FIRST DOWN"
  elif down==4:
   turnover=true
   result+="   /   ON DOWNS"
  else:down+=1
 if turnover and points==0 and drive<3:
  incoming=clampf(spot,-Grid.GOAL+.001,Grid.GOAL-.001)
 recap.append([drive,play,result,gain,side])
 if points>0:sounds.cue("score")
 elif contact==null:sounds.cue("end")
 if points==6 or reason.begins_with("TOUCHDOWN"):players[held].start("Touchdown")

func _unhandled_key_input(e):
 if not e.pressed or e.echo:return
 var key=e.keycode
 hud.queue_redraw()
 if key==KEY_F8 and not DisplayServer.get_name()=="headless":photograph()
 if key==KEY_Z:close_view=not close_view
 if key==KEY_N:sounds.sound_on=not sounds.sound_on
 if key==KEY_F7 and state in ["set","final"]:get_tree().change_scene_to_file("res://Practice.tscn")
 if key==KEY_R and state=="final":
  auto=false
  show_card=-1
  reset_series(1-opener)
  return
 if key==KEY_C and not (kick.active and kick.is_punt and user!=side):
  show_card=control if show_card<0 else -1
  return
 if show_card>=0:
  if key==KEY_ESCAPE:show_card=-1
  if key in [KEY_RIGHT,KEY_LEFT]:show_card=posmod(show_card+(1 if key==KEY_RIGHT else -1),10)
  return
 if key==KEY_ESCAPE and state!="final":
  paused=not paused
  action=0
  queued=-1
 if paused:return
 if key in [KEY_LEFT,KEY_RIGHT,KEY_M,KEY_K,KEY_SPACE,KEY_TAB,KEY_T] and state=="set":sounds.cue("select")
 if key==KEY_V:
  action=0
  queued=-1
  auto=not auto
  if not auto and side==user and state=="live":control=held
  if kick.active:
   kick.coach=auto or user!=side
   if auto and state=="set" and not kick.is_punt and kick.needed()>1.00001:set_play(true)
  return
 if key==KEY_T and state=="set":speed_index=(speed_index+1)%3
 if kick.active and kick.is_punt and user!=side and key==KEY_C:
  fair_requested=true
  return
 if state=="kick":
  if key in [KEY_F,KEY_SPACE] and user!=side:kick.jump(self)
  return
 if state=="dead":
  if key==KEY_SPACE and dead>.65:next()
  return
 if state=="set":
  if key in [KEY_K,KEY_P] and drive<6 and user==side and not auto:
   if kick.active:
    var change=kick.is_punt!=(key==KEY_P)
    set_play(true)
    if change:kick.select(self,key==KEY_P)
   else:kick.select(self,key==KEY_P)
   return
  if kick.active:
   if key in [KEY_RIGHT,KEY_LEFT] and not auto and user==side and kick.phase=="ready":kick.cycle(self,1 if key==KEY_RIGHT else -1)
   if key==KEY_SPACE:kick.press(self)
   return
  if key==KEY_M and user==side and not auto:
   flank=-flank
   set_play(true)
   return
  if key==KEY_TAB and recap.is_empty():
   user=1-user
   set_play()
  if key in [KEY_LEFT,KEY_RIGHT]:
   var change=1 if key==KEY_RIGHT else -1
   if user==side:
    play=posmod(play+change,4)
    set_play(true)
   else:
    call=posmod(call+change,4)
    set_play(true)
  if key==KEY_SPACE:snap()
  return
 if state=="final" or auto:return
 if side!=user and key==KEY_TAB:
  var best=INF
  var pick=control
  var goal_pos=landing if state=="air" else players[held].position
  for i in D:
   var player=players[i]
   var aim=goal_pos if state=="air" else goal_pos+players[held].v*.24
   var d=(player.position+player.v*.14).distance_to(aim)
   d+=.46*(1.-player.face.dot((aim-player.position).normalized()))
   if player.cooldown>.65 or engage.beaten.has(i):d+=2.4
   if i!=control and d<best and not blocked.has(i) and players[i].act not in ["Diving Tackle","Get Up"]:
    pick=i
    best=d
  if control!=pick:
   action=0
   action_left=0.
  control=pick
 if user==side and key>=KEY_1 and key<=KEY_4 and state in ["snap","live"] and play!=3:
  if held!=qb and state=="live":return
  pass_kind=2 if Input.is_key_pressed(KEY_L) else (0 if Input.is_key_pressed(KEY_B) else 1)
  queued=key-KEY_1
  queue_time=.38
 if key in [KEY_Q,KEY_E,KEY_F,KEY_SPACE] and state in ["live","air","snap"]:
  action=key
  action_left=.24 if state=="air" and side==user else .19

func toward(delta):
 return Vector3(delta.x,0,delta.z).limit_length(1.)
func route(j):
 var p=players[O[j+1]]
 if nodes[j]<2 and p.position.distance_to(routes[j][nodes[j]])<.82:nodes[j]+=1
 return toward((routes[j][nodes[j]]-p.position)*2.)
func space(pos):
 var near=99.
 for i in D:
  if blocked.has(i):continue
  near=minf(near,players[i].position.distance_to(pos))
 return near
func predict(j,eta):
 var r=players[O[j+1]]
 var waypoint=routes[j][nodes[j]]
 var lead=r.v*eta*.79
 if waypoint.distance_to(r.position)<lead.length()+.4:
  var left=maxf(0.,lead.length()-r.position.distance_to(waypoint))
  lead=waypoint-r.position+toward(routes[j][mini(2,nodes[j]+1)]-waypoint)*left
 return r.position+lead

func open_lane(p):
 var escape=Vector3.RIGHT*dir
 for i in D:
  if blocked.has(i):continue
  var delta=players[i].position-p.position
  if delta.x*dir<-.2 or delta.length()>4.1:continue
  var s=signf(-delta.z)
  if absf(delta.z)<.16:s=1 if p.position.z<0 else -1
  escape.z+=s*(1.-smoothstep(0.,3.9,delta.length()))*1.8
 escape.z-=signf(p.position.z)*smoothstep(Grid.W-4.,Grid.W-.7,absf(p.position.z))*2.
 return escape.normalized()

func protection_time():
 # Check then release. A center can still be targeted to abort the chip.
 return .70

func attack(i):
 var p=players[i]
 if held==i:
  if play==3 and held==O[3] and elapsed<1.77 and not returning:
   if elapsed>.75 and space(p.position)<1.28 and not spent.has("cpu") and p.act=="" and p.rating("Elusiveness")>.78 and absf(p.v.z)>1.75:
    spent.cpu=true
    p.start("Spin Move",1.37)
   # Finish the exchange behind the lead blocker before committing to a cut.
   var stretch=Vector3(dir,0,flank*lerpf(1.36,.05,smoothstep(2.5,4.4,p.position.z*flank))).normalized()
   var read=smoothstep(.53,1.08,elapsed)*(.53+.32*p.rating("Awareness"))
   return stretch.lerp(scout.lane(self,p),read).normalized()
  if i==qb and pass_to>=0:return ZERO
  if i==qb and pass_to<0 and play!=3 and not committed:
   return tactics.pocket(self,p)
  if space(p.position)<1.62 and not spent.has("cpu"):
   spent.cpu=true
   if i!=3 and p.act=="":
    var move="Spin Move" if i==8 or (p.rating("Elusiveness")>.83 and p.rating("Power")<.65) else "Stiff Arm"
    p.start(move,1.37)
  return open_lane(p)
 if play==3 and i==O[3] and held==qb and state!="air":
  return toward(point(-1.55,1.04*flank)-p.position)*.74 if elapsed<.11 else Vector3(.22*dir,0,.98*flank)
 if play==3 and held==qb and i==O[2]:
  return toward(point(1.14,2.84*flank)-p.position)
 if held==qb and play==3 and i==O[4]:
  return toward(players[D[4]].position-p.position)
 if held!=qb or committed:
  if assignments.has(i):
   var mark=players[assignments[i]]
   var leverage=(players[held].position-mark.position).normalized()
   return toward((mark.position+mark.v*.11+leverage*.46-p.position)*2.)
  if i==qb and not returning:return ZERO
  var run=players[held]
  var lane=O.find(i)
  var aim=run.position+Vector3(dir*(1.4+lane*.57),0,[-1.,-3.1,3.1,-1.65,1.65][lane])
  aim.z=clampf(aim.z,-Grid.W+.35,Grid.W-.35)
  return toward(aim-p.position)
 if i==qb:return ZERO
 if i==O[4] and i!=pass_to and state!="air" and elapsed<protection_time():
  return toward(players[D[4]].position-p.position)*.48
 return route(O.find(i)-1)

func pace_for(p):
 if state=="live" and held!=qb and (p.position.x-players[held].position.x)*dir<0.:return 1.
 return .86+.11*p.rating("Defense")

func guard(i):
 var p=players[i]
 var r=players[held]
 var j=D.find(i)
 var rush=j==4 or (call==3 and j==3)
 if state=="air":
  var lane=rush_rank.find(i)
  var read_delay=.06+.21*(1.-p.rating("Awareness"))
  if j in [1,2,3] and j==scout.marked:read_delay*=1.-.54*scout.shade*scout.under()
  var reacting=air>read_delay
  if not reacting:return toward(p.v)
  if play==3:return toward(p.v)
  var read=coverage.track(self,p)
  # If underneath help can arrive, the safety keeps outside leverage
  # even when he is a few inches closer to the ball.
  var help=false
  if j==0 and lane==0 and rush_rank.size()>1:
   var next_db=players[rush_rank[1]]
   help=next_db.position.distance_to(read)<.85+maxf(0.,duration-air)*next_db.sprint_speed()
  if j==0 and (lane>0 or help) and p.position.distance_to(read)>1.48:
   return toward(read+Vector3(3.65*dir,0,-read.z*.085)-p.position)
  # The closest chaser plays the ball. The next fits outside the catch.
  if lane==0 or p.position.distance_to(read)<1.3:return toward((read-p.position)*2.)
  if lane==1:return toward(read+Vector3(2.1*dir,0,clampf(p.position.z-read.z,-.78,.78))-p.position)
  var span=2.45 if lane%2==0 else -2.45
  return toward(read+Vector3(dir*2.1,0,span)-p.position)
 if held!=qb or committed or rush:
  if held==qb and rush and not committed:
   # React to the snap. A shed blocker no longer sends the rusher
   # backwards to a staging point while an artificial delay expires.
   var reaction=.10+.22*(1.-p.rating("Awareness"))
   if elapsed<reaction:return ZERO
   if j==4 and call!=3 and not spent.has(Vector2i(mini(i,O[4]),maxi(i,O[4]))):
    var center=players[O[4]]
    if (p.position.x-center.position.x)*dir>0. and absf(p.position.z-center.position.z)<.85:
     return toward(center.position-p.position)
  var dist=r.position.distance_to(p.position)
  var lead_time=minf(1.24,dist*.134)*p.rating("Pursuit")
  if held!=qb and dist>2.65:
   var meet=tactics.intercept_time(r.position-p.position,r.v,p.sprint_speed()*pace_for(p))
   lead_time=lerpf(lead_time,minf(1.24,meet),p.rating("Pursuit"))
  var aim=r.position+r.v*lead_time
  aim.z=clampf(aim.z,-Grid.W+.2,Grid.W-.2)
  var rank_id=rush_rank.find(i)
  if held!=qb and rank_id==1 and dist>2.45 and (p.position.x-r.position.x)*dir>1.:
   # Keep inside leverage on the second wave. A turning runner can
   # otherwise pull both nearest defenders past the same shoulder.
   var over=coverage.contain(self,p,r)
   if over!=null:return over
  if held!=qb and rank_id==1 and dist>2.45 and (p.position.x-r.position.x)*dir>.55 and absf(r.v.z)>2.6:
   var edge=r.position+Vector3(dir*clampf(r.v.x*dir*.4+.9,.95,3.4),0.,r.v.z*.35+signf(r.v.z)*.42)
   edge.z=clampf(edge.z,-Grid.W+.35,Grid.W-.35)
   return toward(edge-p.position)
  if (j==0 or (returning and j==4)) and rank_id>0 and dist>3.3 and (p.position.x-r.position.x)*dir>1.25:
   var pursuit=clampf(dist*.128,.35,1.0)
   var cut=r.position+r.v*pursuit
   cut.x+=dir*(1.23+minf(1.85,maxf(0.,r.v.x*dir)*.25))
   cut.z=clampf(cut.z,-Grid.W+.35,Grid.W-.35)
   return toward(cut-p.position)
  if scout.book.keep>1.4 and held==qb and committed and rank_id==1:
   aim.z+=signf(r.position.z+.001)*.88
  if last_sweep and held==O[3] and elapsed<1.6 and j==0 and rank_id>0 and dist>3.5:
   return toward(r.position+Vector3(2.65*dir,0,flank*clampf(4.4-r.position.z*flank,0.,2.5))-p.position)
  if held==O[3] and elapsed<1.22 and j==3:
   aim.z+=flank*(1.68 if last_sweep else 1.22)
   aim.x+=dir*.44
  if rank_id==0 and dist<2.65:
   # Track the near hip instead of running past a change of direction.
   aim=r.position+r.v*clampf((dist-.68)*.095,0.,.18)
  if rank_id>0 and dist>1.65:
   aim.x+=dir*minf(2.3,.25*dist)
   var trail=clampf((p.position.z-r.position.z)*.46,-1.85,1.85)
   if rank_id>=2:trail=lerpf(trail,1.64 if rank_id%2==0 else -1.64,.55)
   aim.z+=trail
  return toward((aim-p.position)*2.)
 if call==1:return tactics.zone(self,j,p)
 if j==0:
  # The middle safety keeps depth. History can shade an observed stem,
  # but must never erase a more urgent vertical threat.
  var middle=point(minf(9,4+elapsed*2.6),r.position.z*.55+scout.side_bias*.8)
  if call==3:
   # With two rushers the safety is the only inside coverage. The
   # back is live even while the center is locked in protection.
   var slot=players[O[3]]
   var seam=players[O[4]]
   var target=slot.position+slot.v*.21
   if not blocked.has(O[4]) and seam.v.x*dir>1.:
    var center=seam.position+seam.v*.21
    var deepest=center if (center.x-target.x)*dir>0 else target
    target=deepest.lerp((center+target)*.5,.34)
   target.x=clampf(target.x+dir*1.04,-Grid.BACK+.45,Grid.BACK-.45)
   return toward((target-p.position)*1.8)
  var carry=coverage.seam_fit(self,p)
  if carry!=null:return carry
  var deepest=2.2
  var vertical=0.
  for receiver in O.slice(1):
   if blocked.has(receiver):continue
   var threat=players[receiver]
   var depth=(threat.position.x-line)*dir
   var projection=depth+maxf(0.,threat.v.x*dir)*.29
   vertical=maxf(vertical,projection)
   var risk=projection-absf(threat.position.z)*.18+(.56 if receiver==O[4] else 0.)
   if risk>deepest:
    deepest=risk
    middle=threat.position+threat.v*.18+Vector3.RIGHT*dir*1.68
    middle.z*=.75
  if scout.shade>.05 and elapsed<1.66 and not blocked.has(O[scout.marked]):
   var mark_now=players[O[scout.marked]]
   var stem=mark_now.position+mark_now.v*.29
   if (stem.x-line)*dir>=vertical-.25:
    middle.z=lerpf(middle.z,stem.z,.35*scout.shade)
  middle.x=clampf(middle.x,-Grid.BACK+.45,Grid.BACK-.45)
  return toward(middle-p.position)
 var mark=players[O[j]]
 if call!=3 and j==3 and r.act=="Hand Off" and held==qb:
  return toward(point(1.4,mark.position.z+signf(mark.position.z)*1.1)-p.position)
 var cushion=.24 if call==2 else (.42 if call==3 else .87)
 # Stay above an accelerating mismatch. Use visible velocity and the
 # defender's own closing speed, never a future waypoint.
 var deficit=maxf(0.,mark.v.x*dir-p.sprint_speed())
 cushion+=deficit*clampf((Grid.GOAL-mark.position.x*dir)/p.sprint_speed(),0.,1.25)
 if j==scout.marked:
  # Close underneath an observed quick stem. A double move can beat this.
  var squat=scout.under()*(1.-smoothstep(7.6,9.8,(mark.position.x-line)*dir))
  cushion+=scout.shade*lerpf(.4 if mark.v.x*dir>2. else -.18,-.25,squat)
 var anticipate=.09+.15*p.rating("Coverage")
 return toward((mark.position+mark.v*anticipate+Vector3.RIGHT*dir*cushion-p.position)*1.9)

func input_axis():
 return Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()

func handle_pass():
 if held!=qb or state!="live" or pass_to>=0:return
 var q=players[qb]
 if q.act in ["Get Up","Dive","Goal Line Reach","Hurdle"]:return
 if play==3:
  if elapsed>.05:
   pass_to=O[3]
   q.start("Hand Off",1.65)
  return
 if queued<0:return
 if committed:
  note("Across the line")
  queued=-1
  return
 var target=O[queued+1]
 if blocked.has(target):
  if queue_time<=0.:
   queued=-1
   note("Still blocking")
  return
 queued=-1
 pass_to=target
 release_kind=pass_kind if side==user and not auto else (2 if target==O[1] and elapsed>1. else 1)
 if (auto or side!=user) and q.position.distance_to(players[target].position)<8. and space(q.position)<2.4:
  release_kind=0
 q.start("Quick Pass",1.42+.58*q.rating("Throwing")+.10*(1-release_kind))
func pass_time(r,origin):
 var q=players[qb]
 var d=origin.distance_to(r.position)
 var velocity=(11.+6.*q.rating("Arm Strength"))*[1.25,1.,.77][release_kind]
 if qb==2 and q.v.length()<.5:velocity+=3.
 # Arm strength already separates deep throws. Taper long passes gradually.
 velocity*=1.-.09*smoothstep(7.,15.,d)*(1.-q.rating("Deep Accuracy"))
 var projected=r.position+r.v*clampf(d/velocity,.23,.78)*.72
 return clampf(origin.distance_to(projected)/velocity,.24,2.45)

func release():
 last_target[side]=O.find(pass_to) if play!=3 else -1
 var q=players[qb]
 var r=players[pass_to]
 launch=q.socket()
 var d=launch.distance_to(r.position)
 duration=pass_time(r,launch)
 if play==3:duration=.156
 var j=O.find(pass_to)-1
 landing=predict(j,duration)
 if play==3:landing=r.position+r.v*minf(.20,duration)
 landing.x=clampf(landing.x,-Grid.BACK+.45,Grid.BACK-.45)
 landing.z=clampf(landing.z,-Grid.W+.35,Grid.W-.35)
 height=1.02
 if play!=3:
  var accuracy=lerpf(q.rating("Short Accuracy"),q.rating("Deep Accuracy"),smoothstep(6.*Grid.Y,21.*Grid.Y,d))
  var error=(1.-accuracy)*d*.21+q.v.length()*.16*(1.-q.rating("Throw on Run"))
  var hurry=tactics.rush.danger
  error+=hurry*(.19+d*.034)*(1.3-.6*q.rating("Awareness"))
  landing.z+=rng.randf_range(-error,error)
  landing.x+=rng.randf_range(-.55,.55)*error
  var limit=Grid.Y*(12.+24.*q.rating("Arm Strength"))*[.76,.93,1.][release_kind]
  var origin=Vector3(launch.x,0,launch.z)
  landing=origin+(landing-origin).limit_length(limit)
  if tactics.discard:
   var sideline=Vector3(line+dir*.65,0.,signf(q.position.z)*(Grid.W+.65))
   if origin.distance_to(sideline)<=limit:
    tactics.thrown_away=true
    last_target[side]=-1
    landing=sideline
    duration=clampf(origin.distance_to(landing)/(11.+6.*q.rating("Arm Strength")),.24,2.45)
  if tactics.thrown_away:scout.see(0,0.,0.,false,false,false)
  else:scout.see(O.find(pass_to),(landing.x-line)*dir,landing.z,false,false,r.position.z*landing.z<0. or r.v.z*signf(r.position.z)<-2.)
  if q.v.length()>2.4 and qb==2 or (d>7 and space(landing)<1.6):height=1.54
 defender=-1
 intercepted=false
 air=0.
 ball.position=launch
 state="air"
 sounds.cue("pass")
func secure(i):
 held=i
 if i!=qb:
  catch_grace=.12 if play!=3 else .09
  if side==user and not auto and input_axis().length()>.1:
   var runner=players[i]
   runner.v=runner.v.lerp(input_axis()*minf(3.4,runner.v.length()),.46)
 if side==user:control=held
 state="live"
 catch_rotation=ball.quaternion
 grip_time=.13
 ball_from=ball.position
 pass_to=-1
 sounds.cue("catch")
func catch_radius(receiver,high):
 var radius=.56+.53*receiver.rating("Catching")
 if high:radius*=.65+.35*receiver.rating("Jumping")
 return radius

func flight(dt):
 air+=dt
 var t=minf(1.,air/duration)
 var r=players[pass_to]
 var high=height>1.3
 var clip="Jump Catch" if high else "Chest Catch"
 var prior_ball=ball.position
 if play!=3 and defender<0 and duration-air<.188 and air>.085:
  # An early miss cannot reserve the catch point. Stop once someone
  # commits. Final reach and possession still resolve at arrival.
  coverage.compete(self,r,high)
 if contest_by>=0 and duration-air<.245 and defender<0:
  var challenger=players[contest_by]
  var gap=(challenger.position+challenger.v*(duration-air)*.52).distance_to(landing)
  if gap<(.64 if high else .90) and challenger.act=="Pass Swat":
   defender=contest_by
   intercepted=false
 if play!=3 and not high and .13<duration-air and duration-air<.205 and r.act in ["","Chest Catch"]:
  var offset=landing-r.position
  if offset.length()>1.04 and r.face.dot(offset.normalized())>.82 and r.v.dot(r.face)>2. and offset.length()>r.v.length()*(duration-air)+.52:
   r.start("Diving Catch",1.45)
 # Plant before takeoff if current momentum would carry the receiver
 # beyond the ball. Airborne acceleration remains limited by the rig.
 var left=duration-air
 var plant=high and left>r.moves[clip].seconds/2.25 and (r.position+r.v*left).distance_to(landing)>.26
 if play!=3 and not tactics.thrown_away and not plant and r.act not in [clip,"Diving Catch"] and left<r.moves[clip].seconds*.77:
  r.start(clip,clampf(r.moves[clip].seconds/maxf(.13,duration-air),1.,2.25))
 var end=landing+Vector3.UP*height
 var arc=coverage.arc(self)
 ball.position=launch.lerp(end,t)+Vector3.UP*(4*t*(1-t)*arc)
 if play!=3 and air>.075 and t<.94 and coverage.cut_lane(self,prior_ball,ball.position):return
 var line_v=end-launch
 ball.rotation=Vector3(PI*.5-atan2(line_v.y+4.*arc*(1.-2*t),Vector2(line_v.x,line_v.z).length()),atan2(line_v.x,line_v.z),air*22)
 if play!=3 and not tactics.thrown_away and t<1 and duration-air<.14:
  Reception.reach(self,r,end,smoothstep(0.,.14,.14-duration+air))
 if t<1:return
 if absf(landing.z)>Grid.W or absf(landing.x)>Grid.BACK:
  coverage.decision="incomplete"
  coverage.style="out"
  whistle("INCOMPLETE",line)
  return
 if defender>=0 and (blocked.has(defender) or players[defender].position.distance_to(landing)>.92 or Reception.reach(self,players[defender],end,1.)>.235):
  players[defender].act=""
  defender=-1
 if defender>=0:
  coverage.resolve(self)
  return
 if play!=3:coverage.style=Reception.classify(self,r,end)
 if (play==3 and r.position.distance_to(landing)>catch_radius(r,false)) or coverage.style in ["overthrow","underthrow","drop"]:
  coverage.decision="incomplete"
  whistle("INCOMPLETE",line)
  return
 coverage.decision="catch" if play!=3 else "exchange"
 secure(pass_to)
 if high and held==1:note("Garage Grab")
 else:note(r.profile.name,.66)
 if r.act=="Diving Catch":return
 if not high:
  # Tuck on the moving body rather than freezing the reach in world space.
  r.act=""
 else:
  r.v*=.46 if held==1 else .78
  r.length=minf(r.length,r.age+(.19 if held==1 else .12))

func command(p,def):
 if action==0 or p.cooldown>0 or p.act in ["Get Up","Diving Tackle","Goal Line Reach","Hurdle"]:return
 if not def and (state!="live" or pass_to>=0 or (play==3 and held==qb)):return
 if not def and (held!=control or p.act in ["Spin Move","Stiff Arm","Break Tackle"]):return
 if def and action not in [KEY_E,KEY_F]:return
 if def:
  if state=="air" and play!=3 and action==KEY_F:
   if duration-air<=.38 and defender<0:
    contest_by=control
    p.start("Pass Swat",1.82)
    p.cooldown=.45
    action=0
   return
  if action==KEY_F and state=="live":engage.start(p)
  if action==KEY_E and state=="air" and play!=3:
   p.start("Interception",1.9)
   p.cooldown=.51
   action=0
   return
  if action==KEY_E:p.start("Diving Tackle")
 elif held==control and pass_to<0 and state=="live" and p.act not in ["Get Up","Goal Line Reach","Hurdle"]:
  if action==KEY_Q:
   if held==8 and spent.has("spin"):p.energy=.18
   spent.spin=true
   p.start("Spin Move",1.32)
  if action==KEY_F:p.start("Stiff Arm",1.35)
  if action==KEY_E:p.start("Goal Line Reach")
  if action==KEY_SPACE:p.start("Hurdle")
 p.cooldown=.51
 action=0
func plan_lanes():
 for actor in range(10):
  if not blocked.has(actor) and spent.has(actor) and elapsed>spent[actor]:spent.erase(actor)
 # Assign one lead blocker per threat and keep secondary defenders in pursuit lanes.
 var previous_marks=assignments
 assignments={} if not assignments.is_empty() else assignments
 rush_rank.clear()
 if held==qb and not committed and state!="air":return
 var focus=players[pass_to] if state=="air" else players[held]
 var ahead=landing if state=="air" else focus.position+focus.v*.21
 for i in D:
  if not blocked.has(i) and players[i].act!="Get Up" and not engage.beaten.has(i) and not (players[i].act=="Diving Tackle" and players[i].age>=.61):rush_rank.append(i)
 rush_rank.sort_custom(func(a,b):return (players[a].position+players[a].v*.12).distance_squared_to(ahead)<(players[b].position+players[b].v*.12).distance_squared_to(ahead))
 if state=="air":return
 for i in rush_rank:
  if spent.has(i) or (players[i].position.x-focus.position.x)*dir<-.65:continue
  var best=7.4
  var pick=-1
  for b in O:
   if b==held or assignments.has(b) or spent.has(b) or (b==qb and play!=3 and not returning):continue
   if spent.has(Vector2i(mini(i,b),maxi(i,b))):continue
   var dist=players[b].position.distance_to(players[i].position)
   dist+=maxf(0.,(focus.position.x-players[b].position.x)*dir)*.38
   if previous_marks.get(b,-1)==i:dist-=.95
   if dist<best:
    best=dist
    pick=b
  if pick>=0:assignments[pick]=i

func move_all(dt):
 engage.before(self,dt)
 plan_lanes()
 # Evaluate every assignment against the same pre-movement positions.
 var moves=motion_plan
 for i in O+D:
  var p=players[i]
  var def=i in D
  p.response=1.
  var human=control==i and not auto
  var axis=ZERO
  var focus=ZERO
  var run=true
  var pace=1.
  if blocked.has(i):
   focus=(players[blocked[i]].position-p.position).normalized()
  elif human and not (state=="air" and i==qb):
   axis=input_axis()
   run=Input.is_key_pressed(KEY_SHIFT)
   command(p,def)
   p.response=1.
  else:
   axis=guard(i) if def else attack(i)
   if def:pace=pace_for(p)
   if def and state=="air":pace*=1.+.055*p.rating("Awareness")
   if i==9 and not def and elapsed<.7:pace=1.14
  if def and not human and not blocked.has(i):
   if state=="air" and play!=3 and air>.06+.21*(1.-p.rating("Awareness")) and p.position.distance_to(landing)<2.12:
    focus=toward(ball.position.lerp(launch,.38)-p.position)
   elif state=="live" and held!=qb and p.position.distance_to(players[held].position)<1.85:
    focus=toward(players[held].position-p.position)
  if def and not human and state=="live" and (held!=qb or committed or (i==D[4] or (call==3 and i==D[3])) and elapsed>.59) and catch_grace<=0. and p.act=="" and p.cooldown<=0. and not blocked.has(i) and (rush_rank.find(i)==0 or (held==qb and not committed)):
   var runner=players[held]
   var gap=runner.position-p.position
   var cos_angle=p.face.dot(gap.normalized())
   if engage.approach(p,runner):
    engage.start(p)
   elif gap.length()<1.62 and cos_angle>.84 and (runner.v-p.v).dot(gap.normalized())>.55 and p.rating("Diving")>.59:
    p.start("Diving Tackle")
    p.cooldown=.94
  if def and held==qb and state=="live" and not committed and not blocked.has(i) and not human and (axis.length()<.9 or (call==1 and i!=D[4])):focus=(players[qb].position-p.position).normalized()
  if blocked.has(i):axis=ZERO
  if state=="air" and i==defender and not human:
   axis=toward((landing-p.position)*1.4)
   focus=toward(launch-p.position)
  if state=="air" and i==pass_to and not tactics.thrown_away:
   # Only a small adjustment is possible. The throw remains ballistic.
   var target=landing
   if side==user and not auto and play!=3:
    var nudge=input_axis()*minf(.41,catch_radius(p,height>1.3)*.4)*smoothstep(.04,.24,air)
    route_adjust=route_adjust.move_toward(nudge,dt*2.7)
    target+=route_adjust
    target.z=clampf(target.z,-Grid.W+.35,Grid.W-.35)
   var tracking=.08+.22*(1.-p.rating("Ball Tracking"))
   if play!=3 and air<tracking:
    axis=route(O.find(i)-1)
   else:
    axis=toward((target-p.position)/maxf(.045,(duration-air)*p.sprint_speed()))
   focus=toward(launch-p.position)
   if height>1.3 and p.v.x*dir>3. and (target.x-p.position.x)*dir>.4:
    focus=toward(p.v+focus*1.2)
   if play==3:focus=Vector3(.7*dir,0,.7*flank)
  if i==qb and i==held and state=="live" and not committed:focus=Vector3.RIGHT*dir
  if i==qb and play==3 and held==qb:axis=Vector3(0,0,.41*flank) if state=="live" and elapsed<.28 else ZERO
  if i==qb and play==3 and held!=qb and elapsed<1.06:
   axis=Vector3(-.23*dir,0,-.52*flank)
   focus=Vector3.RIGHT*dir
  if i==qb and pass_to>=0 and state=="live":focus=toward(players[pass_to].position-p.position)
  if p.act=="Spin Move" and i==8 and p.energy>.3:pace=1.08+.23*smoothstep(.18,.44,p.age)
  if def and p.act=="Diving Tackle" and p.age>=.61 and not engage.beaten.has(i):
   engage.beaten[i]=maxf(.24,p.length-p.age)
  if engage.reaching.has(i):
   var runner=players[held]
   var to=runner.position-p.position
   var lead=to+runner.v*.072
   if engage.reaching[i]<.14:
    focus=to.normalized()
    if p.face.dot(focus)>.25:
     axis=lead.normalized()
     run=true
     p.plant=maxf(p.plant,.62*smoothstep(.02,.11,engage.reaching[i]))
   else:axis=p.v.normalized()*.37
  elif engage.beaten.has(i) and p.act=="":
   axis=p.v.normalized()*.31
  var intent=moves[i]
  intent[0]=axis
  intent[1]=run
  intent[2]=focus
  intent[3]=def
  intent[4]=pace
 for i in 10:
  var p=players[i]
  var move=moves[i]
  p.advance_motion(dt,move[0],move[1],move[2],i==held and state!="air",move[3],move[4])
  if i!=held:
   p.position.z=clampf(p.position.z,-Grid.W+.35,Grid.W-.35)
   p.position.x=clampf(p.position.x,-Grid.BACK+.45,Grid.BACK-.45)
 engage.overlay(self,dt)
 action_left-=dt
 if action_left<=0:action=0

func collisions():
 for i in O:
  if i==held or i==pass_to or (i==qb and play!=3 and not returning) or spent.has(i):continue
  if held==qb and not committed and play!=3 and (i!=O[4] or elapsed>protection_time()):continue
  var b=players[i]
  for j in D:
   if blocked.has(j) or spent.has(j) or engage.reaching.has(j) or engage.beaten.has(j):continue
   if spent.has(Vector2i(mini(i,j),maxi(i,j))):continue
   var p=players[j]
   if p.act in ["Diving Tackle","Get Up","Wrap Tackle","Interception","Pass Swat"]:continue
   var contact_axis=toward((p.position-b.position)*2.)
   if b.face.dot(contact_axis)<-.12 or (b.v-p.v).dot(contact_axis)<-1.2:continue
   if returning and j==D[0] and (p.position.x-players[held].position.x)*dir>6.:continue
   if held!=qb and assignments.has(i) and assignments[i]!=j:continue
   if b.position.distance_to(p.position)>(.65+.065*b.rig.scale.x):continue
   # Carry a fraction of the net drive into a shared contact, without teleporting either root.
   var axis=(p.position-b.position).normalized()
   var shove=clampf((b.v+p.v).dot(axis)*.21+.62*(b.rating("Power")-p.rating("Power")),-1.22,1.22)
   b.driven=axis*shove
   p.driven=b.driven
   b.v=b.v.lerp(axis*shove,.64)
   p.v=p.v.lerp(axis*shove,.64)
   sounds.cue("block",b.position.x-sight.x)
   blocked[i]=j
   blocked[j]=i
   spent[i]=elapsed+.30+.13*maxf(0.,b.face.dot(axis))+.45*b.rating("Blocking")+.32*b.rating("Pass Blocking" if held==qb else "Run Blocking")-.34*p.rating("Block Shedding")+(.5 if i==6 else 0.)
   spent[j]=spent[i]
   b.start("Pass Block" if held==qb else "Drive Block")
   p.start("Shed Block")
   if play==3 and held==qb:
    spent[j]+=.44
    spent[i]=spent[j]
   break
 for i in blocked.keys():
  if not auto and i==control and i in D and action==KEY_F and not spent.has("shed"):
   spent.shed=true
   var foe=blocked[i]
   var shed=.14+.19*players[i].rating("Block Shedding")
   spent[i]-=shed
   spent[foe]=spent[i]
   action=0
   note("Shed block",.45)
 for i in blocked.keys():
  if blocked.has(i) and (elapsed>=spent[i] or players[i].position.distance_to(players[blocked[i]].position)>.87):
   var partner=blocked[i]
   spent[i]=elapsed+.49
   spent[partner]=elapsed+.49
   spent[Vector2i(mini(i,partner),maxi(i,partner))]=true
   blocked.erase(partner)
   blocked.erase(i)
   players[i].act=""
   players[partner].act=""
 for i in blocked:
  var actor=players[i]
  var other=players[blocked[i]]
  if i in O:
   var n=(other.position-actor.position).normalized()
   var drive=clampf((actor.rating("Power")-other.rating("Power"))*1.2+.25*actor.face.dot(n),-.85,.85)
   var lateral=n.cross(Vector3.UP)*.31*signf(other.face.cross(n).y)*other.rating("Block Shedding")
   actor.v=n*drive+lateral*.32
   other.v=n*drive+lateral
  var brace=smoothstep(.02,.15,actor.age)*(.78+.36*actor.rating("Power"))
  actor.posture.pivot(actor.sk,"Chest",Vector3(-.29,.12 if i in O else -.12,0.)*brace)
  actor.posture.pivot(actor.sk,"Neck",Vector3(.085,0.,0.)*brace)
  var local=actor.sk.global_transform.affine_inverse()
  var target=local*(other.bone("Chest")+Vector3.UP*.18)
  var weight=smoothstep(0,.09,actor.age)
  for s in [-1,1]:
   var height_offset=(.034 if i in O else -.069)+s*.039*signf(actor.face.z+.01)
   ik.reach_arm(actor.sk,".L" if s>0 else ".R",target+Vector3(s*.139,height_offset,-.17),Vector3(s*.23,-.25,.11),weight)
  actor.sk.force_update_all_bone_transforms()
 if state=="live":
  var r=players[held]
  if returning and r.position.x*dir> -Grid.GOAL:left_end=true
  if r.position.x*dir>=Grid.GOAL and absf(r.position.z)<=Grid.W:
   whistle("RETURN TD   +6" if returning else "TOUCHDOWN   +6",r.position.x,false,6)
   return
  if absf(r.position.z)>Grid.W or r.position.x*dir<= -Grid.BACK or stalled>11.:
   stop_run("OUT" if stalled<=11. else "STALLED")
   return
  for i in D:
   var p=players[i]
   if blocked.has(i) or p.act=="Get Up" or p.cooldown>1. or engage.beaten.has(i):continue
   var gap=r.position-p.position
   var dive=p.act=="Diving Tackle" and p.age<.61
   var wrap=engage.reaching.has(i) and engage.reaching[i]<.185
   var square=p.face.dot(gap.normalized())
   var reach=.49+.16*p.rating("Tackling")
   if square<-.16:reach*=.78
   if catch_grace>0 and not (wrap or dive):continue
   if dive and square<.27:continue
   if (dive or wrap) and square>.18:
    reach=(.72+.14*p.rating("Diving") if dive else .606+.094*p.rating("Tackling"))
    var closing=(p.v-r.v).dot(gap.normalized())
    if gap.length()>reach and gap.length()<reach+.085 and closing<=0.:
     engage.break_free(self,r,p,true)
     continue
   if wrap and absf(square)<=.28 and gap.length()<=.72:
    engage.break_free(self,r,p,true)
    continue
   if not dive and (square<-.25 or (square<.35 and (p.v-r.v).dot(gap.normalized())<-.1)):
    if gap.length()<.54:engage.break_free(self,r,p,true)
    continue
   if not dive and not wrap:
    var closing=(p.v-r.v).dot(gap.normalized())
    if closing<-.8 and square<.32:reach*=.64
   if gap.length()>reach or (p.act=="Diving Tackle" and not dive):continue
   var train=held==3 and r.straight>.24 and not spent.has("train")
   var timing=r.age>.055 and r.age<.52
   var planted=square>.76 and not dive and p.v.dot(gap.normalized())>-.28
   var leverage=r.rating("Elusiveness")+.06
   if r.act=="Stiff Arm":leverage=.64*r.rating("Power")+.36*r.rating("Balance")+.12
   if r.act=="Hurdle" and not dive:leverage-=.32
   if planted:leverage-=.26
   var impact=clampf((p.v-r.v).dot(gap.normalized())/9.,0.,1.)
   leverage+=.24*(r.rating("Power")-p.rating("Power"))-.11*impact+.06*r.rating("Balance")
   if held==8 and r.act=="Spin Move":leverage+=.07
   if dive and r.act=="Hurdle" and timing:leverage+=.23
   var slip=r.act in ["Spin Move","Stiff Arm","Hurdle"] and timing and not spent.has("slip") and leverage>p.rating("Tackling")
   # A clean wrap can still hold against a better runner. Glancing hits
   # give the same athlete a larger chance to escape without a team bonus.
   if slip:
    var advantage=leverage-p.rating("Tackling")
    var chance=clampf(.28+.44*advantage+.18*(1.-square)-.14*impact-(.16 if planted else 0.),.18,.79)
    slip=rng.randf()<chance
   if train:
    # A square, planted defender can stop a power runner. A glancing hit
    # favors Freight Train at full stride.
    var force=r.rating("Power")+.16*r.rating("Balance")
    var stop=p.rating("Tackling")+.19*p.rating("Power")+.11*impact
    train=rng.randf()<clampf((.59 if planted else .82)+.51*(force-stop)-.12*impact,.28,.94)
    if not train:spent.train=true
   if train or slip:
    r.v*=clampf(.83+.12*r.rating("Balance")-.14*impact,.68,.96)
    spent["train" if train else "slip"]=true
    if train:
     spent.power_break=true
     r.start("Break Tackle",1.55)
    note(r.profile.ability if train or held==8 else "Missed tackle")
    engage.break_free(self,r,p,false)
    continue
   contact=preload("res://contact.gd").new()
   contact.begin(r,p,dive)
   contact.invite(self)
   engage.reset()
   engage.last="wrap"
   engage.serial+=1
   # View the wrap across the line of impact rather than along it.
   target_bias=clampf(-contact.normal.z*signf(contact.normal.x+.001)*.59,-.59,.59)
   sounds.cue("hit")
   stop_run("SACK" if held==qb and (r.position.x-line)*dir<0 else "TACKLE")
   return
 # Resolve small overlaps without snapping the actor's heading.
 for i in 10:
  for j in range(i):
   var a=players[i]
   var b=players[j]
   var diff=a.position-b.position
   var d2=diff.length_squared()
   if d2>=.385:continue
   var gap=sqrt(d2)
   var separation=.565
   if blocked.get(i,-1)==j:separation=.62
   elif a.act in ["Pass Block","Shed Block"] or b.act in ["Pass Block","Shed Block"]:separation=.61
   if gap<separation and gap>.0001:
    var push=(diff/gap)*minf(.045,(separation-gap)*.5)
    a.position+=push
    b.position-=push
func stop_run(why):
 var x=players[held].position.x
 if returning and not left_end and x*dir<=-Grid.GOAL:
  exchange("TOUCHBACK",(20.*Grid.Y-Grid.GOAL)*dir)
 elif x*dir<=-Grid.GOAL:whistle("SAFETY   +2",x,false,2)
 else:whistle(why,x)

func _physics_process(dt):
 if paused or show_card>=0 or state=="final":return
 # Godot supplies fixed physics callbacks. Tempo controls the number of
 # complete football steps, never the duration of a read or a collision.
 pending_time+=dt*(TEMPO[speed_index] if state in ["live","air","snap","kick"] else 1.)
 while pending_time+1e-9>=STEP:
  pending_time-=STEP
  simulate(STEP)

func simulate(dt):
 sim_tick+=1
 clock+=dt
 ttl-=dt
 if kick.active and state in ["set","kick"]:
  kick.tick(self,dt)
  present(dt)
  return
 match state:
  "set","snap":
   for i in 10:
    players[i].advance_motion(dt,ZERO,false,ZERO,false,i in D,1.)
   if state=="snap":
    if clock>=players[held].event+.14:
     secure(qb)
     players[qb].act=""
     players[O[4]].act=""
   elif auto and clock>1.:snap()
  "live","air":
   elapsed+=dt
   if state=="live":
    if players[held].position.x*dir>progress+.5:
     progress=players[held].position.x*dir
     stalled=0.
    else:stalled+=dt
   sounds.step(players[control],dt,sight.x)
   queue_time-=dt
   catch_grace-=dt
   if held==qb and state=="live" and not committed and play!=3:
    tactics.rush.scan(self,players[qb])
    var danger=tactics.rush.danger
    pressure_level=move_toward(pressure_level,danger,dt*6.)
   handle_pass()
   move_all(dt)
   if held==qb and state=="live" and (players[qb].position.x-line)*dir>.05:
    committed=true
    if pass_to>=0 and play!=3:
     pass_to=-1
     queued=-1
     players[qb].act=""
     note("Across the line  /  Run")
   if state=="air":
    flight(dt)
    if state!="dead":collisions()
   else:
    # A queued pass still belongs to the quarterback until separation.
    collisions()
    if state=="live" and held==qb and pass_to>=0 and players[qb].age>=players[qb].event:release()
  "dead":
   dead+=dt
   if contact:
    contact.step(dt)
    contact.recover(dt)
    var center=(contact.runner.position+contact.defender.position)*.5
    for bystander in players:
     if bystander==contact.runner or bystander==contact.defender or bystander==contact.helper:continue
     var gap=bystander.position-center
     var clear=1.17+.36*absf(gap.normalized().dot(contact.normal))
     if gap.length()<clear:
      bystander.position+=gap.normalized()*minf(clear-gap.length(),dt*1.18)
      bystander.v=bystander.v.move_toward(Vector3.ZERO,dt*20.)
   for p in players:
    if p.act!="Down":p.advance_motion(dt,ZERO,false,ZERO,p.num==held,p.num in D,1.)
   if auto and dead>1.6:next()
 present(dt)

func present(dt):
 if kick.active:
  kick.camera(self)
  return
 var r=players[held]
 if state=="set":ball.position=players[O[4]].position+Vector3.UP*.15+Vector3.RIGHT*.29*dir
 elif state=="snap":
  var u=clampf((clock-r.event)/.14,0,1)
  if clock<=r.event:
   snap_source=start_ball.lerp(r.socket(),smoothstep(.06,r.event,clock))
  ball.position=snap_source.lerp(players[qb].socket(),u)
 elif state!="air":
  grip_time=maxf(0.,grip_time-dt)
  var dest=r.socket()
  if state=="dead" and (result.begins_with("INCOMPLETE") or result.begins_with("BROKEN UP")):
   var u=clampf(dead/.39,0.,1.)
   dest=drop_at.lerp(landing+Vector3.UP*.11,u)+Vector3.UP*.23*sin(PI*u)
  var tuck=clampf(1.-grip_time/.13,0.,1.)
  var from=ball_from
  if state=="live" and held!=qb and grip_time>0. and play!=3:
   var hands=(r.bone("Hand.L")+r.bone("Hand.R"))*.5
   var socket=hands+r.face*.071+Vector3.UP*.032
   from=ball_from.lerp(socket,smoothstep(0.,.25,tuck))
  ball.position=from.lerp(dest,smoothstep(0.,1.,tuck))
 if state!="air":
  var ball_pose=Quaternion.from_euler(Vector3(PI*.5-.25*r.stride.tuck,r.rotation.y-.28*r.stride.tuck,0))
  ball.quaternion=catch_rotation.slerp(ball_pose,smoothstep(0.,.13,.13-grip_time)) if grip_time>0 else ball_pose
 shadow.visible=state=="air" and ball.position.y>1.2
 shadow.position=Vector3(ball.position.x,.033,ball.position.z)
 var highlighted=display_control()
 for p in players:p.ring.visible=p.num==highlighted and not auto
 broadcast(dt)
 if switch_time>0.:
  switch_time=maxf(0.,switch_time-dt)
  cam.global_transform=cam.global_transform.interpolate_with(switch_origin,smoothstep(0.,.46,switch_time))
 hud.queue_redraw()

# During a forward pass steering acts on the target before ownership changes.
func display_control():
 if not auto and side==user and state=="air" and play!=3 and pass_to>=0:
  return pass_to
 return control

# Local playtest photography. Capture only this game's viewport.
func photograph():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../Verification"))
 await RenderingServer.frame_post_draw
 var frame=get_viewport().get_texture().get_image()
 frame.save_png(ProjectSettings.globalize_path("res://../Verification/field-%d.png"%Time.get_ticks_msec()))


func broadcast(dt):
 # Follow the player root rather than the swinging hand. Widen on the read
 # and follow the flight path without cutting straight to the destination.
 var pocket=held==qb and not committed and state=="live"
 var center=players[held].position
 var lead=2.6
 if state in ["set","snap"] or pocket:
  center=Vector3(line,0,0)
  lead=3.15
  if pocket:
   center.z=players[qb].position.z*.35
   center.x+=clampf((players[qb].position.x-line)*.4,-2.4,.2)
   lead+=smoothstep(.5,1.95,elapsed)*2.6
 elif state=="air":
  center=launch.lerp(landing,smoothstep(0.,1.,minf(1.,(air+.085)/duration)))
  lead=lerpf(3.,1.4,air/duration)
 elif state=="dead":
  center=players[held].position if contact else ball.position
  lead=0.
 else:
  center+=players[held].v*.13
 var focus=Vector3(clampf(center.x+lead*dir,-Grid.BACK+.45,Grid.BACK-.45),0,clampf(center.z,-Grid.W+.35,Grid.W-.35))
 var close=1. if close_view else 0.
 if state=="dead":close=lerpf(.46,1.,smoothstep(.06,.74,dead)) if not close_view else 1.
 elif pocket or state in ["set","snap"]:close=.19 if close_view else .115
 elif state=="air":close=lerpf(.19 if close_view else .115,.78 if close_view else .35,smoothstep(.1,1.,air/duration))
 elif state=="live" and not pocket:close=maxf(close,.46)
 var instant=dt<=0.
 var lens_target=lerpf(lens,close,1.-exp(-dt*(8. if state=="dead" else 5.)))
 lens=close if instant else move_toward(lens,lens_target,(2.65 if state=="dead" else 1.54)*dt)
 var rate=14. if state=="air" else 5.4
 sight=focus if instant else sight.move_toward(focus,minf(29.*dt,sight.distance_to(focus)*(1.-exp(-dt*rate))))
 var target=Vector3(sight.x,.22,1.15+sight.z).lerp(Vector3(sight.x,.73,sight.z),lens)
 var offset=Vector3(0,19.6,16.4).lerp(Vector3(0,5.65,8.45),lens)
 if state=="dead" and contact:
  var framing=smoothstep(0.,.86,dead)
  target=target.lerp((contact.runner.position+contact.defender.position)*.5+Vector3.UP*.59,framing)
  offset=offset.lerp(Vector3(0,4.67,6.27) if contact.helper else Vector3(0,3.98,5.62),framing)
 angle_bias=target_bias if instant else lerpf(angle_bias,target_bias,1.-exp(-dt*3.))
 offset=offset.rotated(Vector3.UP,angle_bias*lens)
 cam.position=target+offset
 cam.look_at(target)
 # Cut away only an upright between the camera and the action.
 for s in [-1,1]:
  var goal_x=kick.POST*s
  var obstructs=(cam.position.x-goal_x)*s>0. and (target.x-goal_x)*s<0.
  if kick.posts[s][0].visible==obstructs:
   for part in kick.posts[s]:part.visible=not obstructs
