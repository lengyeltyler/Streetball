extends RefCounted
const Grid=preload("res://grid.gd")
const BAR=10.*Grid.Y/3.
var POST=Grid.BACK
const WIDTH=9.25*Grid.Y/3.
const RADIUS=.16 # Football plus rail
const GRAVITY=9.81
const HOLD=7.*Grid.Y
var posts={}
var active=false
var phase=""
var is_punt=false
var time=0.
var power=0.
var aim=0.
var distance=0.
var spot=Vector3.ZERO
var reach=0.
var offset=0.
var coach=false
var source=Vector3.ZERO
var kicker
var placement
var unit=[]
var defense=[]
var returner=-1
var jumped=false
var checked=false
var jump_time=0.
var finish=Vector3.ZERO
var velocity=Vector3.ZERO
var speed=0.
var slope=0.
var pressure=0.
var depth=HOLD

func install(turf):
 for side in [-1,1]:
  var start=turf.get_child_count()
  var x=POST*side
  turf.round_shape(Vector3(x,BAR,0),.06,WIDTH*2+.1,"ffcd39").rotation.x=PI*.5
  for end in [-1,1]:
   turf.round_shape(Vector3(x,BAR+3.,end*WIDTH),.056,6.08,"ffcf36")
   turf.round_shape(Vector3(x,BAR+6.,end*WIDTH),.061,.18,"ec613c")
  turf.round_shape(Vector3(x+side*.75,BAR*.5,0),.082,BAR,"ffe171")
  turf.round_shape(Vector3(x+side*.75,.8,0),.174,1.6,"204467")
  for y in [.24,1.42]:turf.round_shape(Vector3(x+side*.75,y,0),.179,.071,"ffcf36")
  turf.round_shape(Vector3(x+side*.375,BAR,0),.08,.82,"ffcf36").rotation.z=PI*.5
  posts[side]=turf.get_children().slice(start)

func reset():
 active=false
 phase=""
 is_punt=false
 for group in posts.values():
  for part in group:part.show()

static func overall(p):
 return roundi(55.*p.rating("Kick Power")+45.*p.rating("Kick Accuracy"))

func max_range(p):
 return roundi(12.+32.*p.rating("Kick Power"))*Grid.Y

func reliable(p):
 return floorf(max_range(p)/Grid.Y*(.64+.24*p.rating("Kick Accuracy")))*Grid.Y

func punt_range(p):
 return roundi(12.+29.*p.rating("Punting"))*Grid.Y

func recommended(g):
 var best=g.players[g.O[0]]
 for i in g.O:
  var p=g.players[i]
  if is_punt:
   if punt_range(p)>punt_range(best):best=p
  elif overall(p)>overall(best):best=p
 return best

func needed():
 if is_punt:return .9
 return distance/max_range(kicker)

func drift():
 if is_punt:return (depth+distance)*(.96-.28*kicker.rating("Punting"))
 var strain=smoothstep(.78,1.,power)
 return distance*(.35-.21*kicker.rating("Kick Accuracy"))*(1.+.52*strain+.38*pressure)

# Meter readings and CPU samples feed the same launch model. Pressure
# narrows timing tolerance without changing the displayed perfect limit.
func sample_timing(rng):
 var skill=kicker.rating("Punting" if is_punt else "Kick Accuracy")
 var strain=smoothstep(.60,1.,needed())
 power=clampf(maxf(.64,needed()+.12)+rng.randfn(-.09*strain,.055+.035*pressure),.35,1.)
 aim=clampf(rng.randfn(0.,.29-.16*skill+.11*strain+.05*pressure),-1.,1.)

func launch():
 power=clampf(power,0.,1.)
 aim=clampf(aim,-1.,1.)
 offset=aim*drift()
 # Solve y(x)=y0 + x*tan(theta) - g*x^2/(2*vx^2) for vx.
 # At full power the ball clears the bar by 4 cm beyond contact.
 slope=1.28 if is_punt else .94
 var target_height=.1 if is_punt else BAR+RADIUS+.04
 reach=maxf(5.,(depth+distance if is_punt else max_range(kicker))*power)
 speed=reach*sqrt(.5*GRAVITY/(spot.y+slope*reach-target_height))
 if is_punt:
  # Rotate a fixed launch velocity toward the sideline. A weak punt
  # cannot acquire extra distance from a full lateral meter reading.
  var lateral=clampf(offset/(depth+distance),-.86,.86)
  var forward=sqrt(1.-lateral*lateral)
  offset=reach*lateral
  reach*=forward
  speed*=forward
  slope/=forward

func height_at(x):
 return spot.y+slope*x-.5*GRAVITY*pow(x/speed,2)

func result():
 var h=height_at(distance)
 if distance>max_range(kicker)+.0001 or h<BAR-RADIUS:return "SHORT"
 if absf(offset)>WIDTH+RADIUS:return "WIDE LEFT" if offset<0 else "WIDE RIGHT"
 if h<=BAR+RADIUS:return "CROSSBAR"
 if absf(offset)>=WIDTH-RADIUS:return "LEFT POST" if offset<0 else "RIGHT POST"
 return "FIELD GOAL   +3"

func select(g,punt=false):
 active=true
 is_punt=punt
 for part in posts[-g.dir]:part.hide()
 coach=g.user!=g.side or g.auto
 g.fair_requested=false
 kicker=recommended(g)
 arrange(g)

func cycle(g,step):
 if not active or phase!="ready" or coach:return
 kicker=g.players[g.O[posmod(g.O.find(kicker.num)+step,g.O.size())]]
 arrange(g)

func arrange(g):
 phase="ready"
 time=0.
 aim=0.
 power=0.
 jumped=false
 checked=false
 velocity=Vector3.ZERO
 # Swap assignments locally, leaving ordinary play personnel intact.
 unit=g.O.duplicate()
 unit[unit.find(kicker.num)]=unit[0]
 unit[0]=kicker.num
 placement=g.players[unit[3]]
 defense=g.D.duplicate()
 returner=defense[4]
 for i in defense.slice(1):
  if g.players[i].rating("Returning")>g.players[returner].rating("Returning"):returner=i
 defense[defense.find(returner)]=defense[4]
 defense[4]=returner
 depth=minf(9.*Grid.Y,POST+g.line*g.dir-1.) if is_punt else HOLD
 spot=g.point(-depth,0)+Vector3.UP*(.68 if is_punt else .15)
 distance=punt_range(kicker) if is_punt else POST-spot.x*g.dir
 pressure=clampf(.5+g.players[defense[0]].rating("Pass Rush")-.5*(g.players[unit[1]].rating("Pass Blocking")+g.players[unit[2]].rating("Pass Blocking")),0.,1.)
 g.control=defense[0] if g.user!=g.side else kicker.num
 var deep=minf(distance,Grid.GOAL-g.line*g.dir-.7)
 var off=[[-depth-.46,-.12],[-.38,-1.15],[-.38,1.15],[-depth,.65],[0.,0.]]
 if is_punt:off[3]=[-.65,3.]
 var def=[[.7,-2.35],[.72,-1.21],[.72,1.21],[1.68,2.38],[deep if is_punt else 2.6,0.]]
 for j in 5:
  for k in 2:
   var p=g.players[(unit if k==0 else defense)[j]]
   var pos=(off if k==0 else def)[j]
   var facing=Vector3.RIGHT*g.dir*(1 if k==0 else -1)
   if k==0 and j==3 and not is_punt:facing=Vector3.FORWARD*g.dir
   p.reset_to(g.point(pos[0],pos[1]*g.dir),facing)
   p.advance_motion(0.,Vector3.ZERO,false,Vector3.ZERO,false,k==1,1.)
 g.present(0.)

func press(g):
 if phase=="ready" and not is_punt and distance>max_range(kicker)+.00001:return
 if coach:
  if phase=="ready":cpu(g)
  return
 match phase:
  "ready":
   phase="power"
   time=0.
  "power":
   phase="aim"
   time=0.
   aim=-1.
  "aim":begin(g)

func cpu(g):
 sample_timing(g.rng)
 begin(g)

func begin(g):
 phase="snap"
 g.state="kick"
 time=0.
 source=g.ball.position
 launch()
 g.players[unit[4]].start("Snap",1.27)
 if not is_punt:placement.start("Kneel",.68)
 jump_time=.36+g.rng.randfn(0.,.24-.11*g.players[defense[0]].rating("Awareness"))
 for j in [1,2]:
  g.players[unit[j]].start("Pass Block",.79)
  g.players[defense[j]].start("Shed Block",.82)

func jump(g):
 if phase=="strike" and not jumped:
  jumped=true
  g.players[defense[0]].start("Jump",1.1)

func decide(g,reason,x):
 finish=g.ball.position
 phase="done"
 if reason.begins_with("FIELD GOAL"):g.whistle(reason,g.line,true,3)
 elif x*g.dir<=-Grid.GOAL and (is_punt or reason=="BLOCKED"):
  g.whistle("SAFETY   +2",x,true,2)
 else:
  if reason.contains("POST"):velocity.z*=-1.
  if reason.contains("POST") or reason=="CROSSBAR":velocity.x*=-.25
  g.exchange(reason,x)

func move_players(g,dt):
 for i in 10:
  var p=g.players[i]
  var axis=Vector3.ZERO
  if i==defense[0] and phase in ["snap","strike","flight"] and not checked:
   var gap=(p.position.x-spot.x)*g.dir
   axis=Vector3(-g.dir,0,g.dir*clampf(-p.position.z*g.dir/maxf(.3,gap-2.),-1.,1.)).normalized()
   if gap<2.:axis=Vector3.ZERO
  elif is_punt and phase=="flight":
   var dest=spot+Vector3(g.dir*reach,-spot.y,g.dir*offset)
   if i!=returner:
    dest.x-=g.dir*(1.5 if i in unit else 5.)
    dest.z+=(i%5-2)*1.65
   dest.z=clampf(dest.z,-Grid.W+.5,Grid.W-.5)
   axis=(dest-p.position).limit_length(1.)
  p.advance_motion(dt,axis,true,Vector3.ZERO,false,i in defense,1.)
 if phase in ["snap","strike","flight"] and not checked:
  var rush=g.players[defense[0]]
  var launch_gap=1.52 if is_punt else 2.15
  if (rush.position.x-spot.x)*g.dir<launch_gap:
   rush.position.x=spot.x+launch_gap*g.dir
   rush.v.x=0.
 if phase in ["snap","strike"]:
  for j in [1,2]:
   var b=g.players[unit[j]]
   var d=g.players[defense[j]]
   b.position.x=minf((g.line-.31*g.dir)*g.dir,b.position.x*g.dir)*g.dir
   d.position.x=maxf((g.line+.54*g.dir)*g.dir,d.position.x*g.dir)*g.dir

func flight(g):
 var span=reach if is_punt else distance
 var x=minf(span,time*speed)
 if absf(offset)>Grid.W:x=minf(x,Grid.W*span/absf(offset))
 var z=offset*x/span
 g.ball.position=spot+Vector3(x*g.dir,height_at(x)-spot.y,z*g.dir)
 velocity=Vector3(speed*g.dir,slope*speed-GRAVITY*x/speed,offset*g.dir*speed/span)
 var twenty=(Grid.GOAL-20.*Grid.Y)*g.dir
 var rusher=g.players[defense[0]]
 var gap=(rusher.position.x-spot.x)*g.dir
 if not checked and x>=gap-.42:
  checked=true
  # Sample the ball at entry into the rusher's reach. A punt can
  # climb above the hands between physics ticks.
  var entry=clampf(gap-.42,0.,x)
  var apex=absf(rusher.age-(x-entry)/speed-rusher.event)
  var top=2.12+.55*rusher.rating("Jumping")
  if jumped and rusher.act=="Jump" and apex<.055 and absf(offset*entry*g.dir/span-rusher.position.z)<.75 and height_at(entry)<top:
   g.ball.position=spot+Vector3(entry*g.dir,height_at(entry)-spot.y,offset*entry*g.dir/span)
   velocity=Vector3(-g.dir*2.,1.,1.)
   g.sounds.cue("block")
   decide(g,"BLOCKED PUNT" if is_punt else "BLOCKED",spot.x)
   return
 if absf(z)>=Grid.W-.0001:
  if not is_punt:decide(g,result(),minf(spot.x*g.dir,twenty*g.dir)*g.dir)
  elif g.ball.position.x*g.dir>=Grid.GOAL:decide(g,"TOUCHBACK",twenty)
  else:decide(g,"PUNT OUT OF BOUNDS",g.ball.position.x)
  return
 if not is_punt:
  if x>=distance or g.ball.position.y<=.1:
   decide(g,result(),minf(spot.x*g.dir,twenty*g.dir)*g.dir)
  return
 if velocity.y>=0. or g.ball.position.y>1.1:return
 var receiver=g.players[returner]
 var pos=g.ball.position
 pos.y=0.
 if pos.x*g.dir>=Grid.GOAL:
  decide(g,"PUNT TOUCHBACK",twenty)
 elif receiver.position.distance_to(pos)<1.25 and receiver.position.x*g.dir<Grid.GOAL:
  var fair=g.fair_requested
  if g.auto or g.side==g.user:
   for i in unit:
    if g.players[i].position.distance_to(pos)<3.:fair=true
  if fair:
   g.sounds.cue("catch")
   decide(g,"FAIR CATCH",receiver.position.x)
  else:
   g.start_return(returner,"PUNT RETURN")
 elif x>=reach:decide(g,"PUNT DOWNED",pos.x)

func tick(g,dt):
 time+=dt
 if g.auto and g.state=="set" and (time>.95 or phase!="ready"):cpu(g)
 if phase=="power":power=pingpong(time/.98,1.)
 if phase=="aim":aim=pingpong(time*1.69,2.)-1.
 if phase=="strike" and (g.user==g.side or g.auto) and time>jump_time and not jumped:jump(g)
 move_players(g,dt)
 if phase=="snap":
  var c=g.players[unit[4]]
  var arrival=c.event+depth/16.
  if time<=c.event:source=g.start_ball.lerp(c.socket(),smoothstep(.05,c.event,time))
  var target=spot+Vector3.UP*.54 if is_punt else spot
  g.ball.position=source.lerp(target,smoothstep(c.event,arrival,time))
  if time>=arrival:
   phase="strike"
   time=0.
   kicker.start("Punt" if is_punt else "Field Goal")
 elif phase=="strike":
  g.ball.position=spot
  if is_punt:g.ball.position.y+=.54*(1.-smoothstep(.18,kicker.event,time))
  if time>=kicker.event:
   phase="flight"
   time=0.
   g.sounds.cue("kick")
 elif phase=="flight":flight(g)
 if not is_punt and phase in ["snap","strike"]:
  var s=placement.sk
  var at=s.global_transform.affine_inverse()*(spot+Vector3.UP*.14)
  g.ik.reach_arm(s,".R",at,Vector3(-.27,-.1,.18),1.-smoothstep(.34,.53,time) if phase=="strike" else smoothstep(.28,.57,time))

func camera(g):
 if g.state=="set":
  g.ball.position=g.point(.27,0)+Vector3.UP*.15
  g.start_ball=g.ball.position
 elif phase=="done":
  var t=minf(g.dead,.56)
  g.ball.position=finish+velocity*t-Vector3.UP*4.905*t*t
  g.ball.position.y=maxf(.11,g.ball.position.y)
 if phase not in ["flight","done"]:g.ball.rotation=Vector3.ZERO
 var x=maxf(0.,(g.ball.position.x-spot.x)*g.dir) if phase in ["flight","done"] else 0.
 g.cam.fov=49.
 var eye=spot+Vector3(g.dir*(x*.8-9.),3.3,g.ball.position.z*.8)
 var target=Vector3(spot.x+g.dir*(x+4.),.68+maxf(0.,g.ball.position.y-.4)*.82,g.ball.position.z)
 g.cam.position=eye
 g.cam.look_at(target)
 if phase=="flight":g.ball.rotation.z=time*12.*g.dir
 g.shadow.visible=phase=="flight"
 g.shadow.position=Vector3(g.ball.position.x,.03,g.ball.position.z)
 for p in g.players:p.ring.visible=p.num==g.control and not g.auto
 g.hud.queue_redraw()
