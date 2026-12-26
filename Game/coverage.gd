extends RefCounted
var style=""
var decision=""
var challenge=-1
var clean=false
var security=0.
func reset():
 style=""
 decision=""
 challenge=-1
 clean=false
 security=0.

# Apex above the chord for a timed ballistic pass.
func arc(g):
 return 1.22625*g.duration*g.duration*[.78,1.,1.42][g.release_kind]

# A read from the flight of a released pass. Initial tracking error fades.
func track(g,p):
 var lag=1.-p.rating("Awareness")
 var drift=(.22+lag*1.45)*(1.-smoothstep(.14,.79,g.air/g.duration))
 var aim=g.landing+Vector3(g.dir*sin(p.num*3.+g.launch.z),0,cos(p.num+g.launch.x*g.dir))*drift
 var along=g.launch.lerp(g.landing,.69)
 var u=.69
 var high=lerpf(g.launch.y,g.height,u)+4.*u*(1.-u)*arc(g)
 along.y=0.
 var until=g.duration*u-g.air
 if high<1.68 and until>.05 and p.position.distance_to(along)<until*p.sprint_speed()*.8+.36 and p.position.distance_to(aim)>1.6:
  return along
 return aim

# Rank reachable catch windows by body position, head start and leverage.
func compete(g,r,high):
 challenge=-1
 clean=false
 security=0.
 var best=-INF
 var remaining=maxf(0.,g.duration-g.air)
 var inside=false
 if remaining<.075:return
 for i in g.D:
  if g.blocked.has(i) or i==g.contest_by:continue
  var p=g.players[i]
  if p.act in ["Get Up","Diving Tackle","Shed Block"]:continue
  if g.air<.05+.135*(1.-p.rating("Awareness")):continue
  var future=p.position+p.v*remaining*.62
  var gap=future.distance_to(g.landing)
  var reach=.48+.38*p.rating("Coverage")+.12*p.rating("Jumping")
  if high:reach-=.22*(1.4-p.rating("Jumping"))
  if gap>reach:continue
  var incoming=(g.launch-p.position).normalized()
  var seen=p.face.dot(incoming)
  var rival=r.position+r.v*remaining*.62
  var ahead=(future-rival).dot(incoming)
  var runner_gap=rival.distance_to(g.landing)
  var value=reach-gap+.23*clampf(ahead,-1.,1.)+.21*seen+.16*p.rating("Awareness")
  # A covered receiver can shield a defender trailing from behind.
  if ahead<-.23 and runner_gap<gap+.18:continue
  if seen<-.26 and gap>.24:continue
  if value<=best:continue
  best=value
  challenge=i
  clean=runner_gap>gap+.36 and ahead>-.08
  inside=ahead>.025 and seen>.28 and gap<.46
  security=.45*p.rating("Interception")+.26*p.rating("Catching")+.16*seen+.27*(reach-gap)+.12*clampf(ahead,-1.,1.)
  if not clean:security-=.25*r.rating("Contested Catch")
  if high:security-=.16*(1.-p.rating("Jumping"))
  if seen<-.18 or ahead<-.24:security=-1.
 if challenge<0:return
 var db=g.players[challenge]
 var beating=best+.33*db.rating("Coverage")-.34*r.rating("Contested Catch")
 if not clean and beating<.67:return
 g.defender=challenge
 g.intercepted=(inside and security>.57) or (clean and security>.37)
 if not g.auto and db.num==g.control and db.act=="Interception":
  if db.age>=.32:
   g.defender=-1
   g.intercepted=false
   return
  g.intercepted=true
  return
 db.start("Interception" if g.intercepted else "Pass Swat",1.9)
func resolve(g):
 var db=g.players[g.defender]
 var gap=db.position.distance_to(g.landing)
 if g.intercepted:
  var hold=security+.34*(.47-gap)+(.08 if clean else 0.)
  if hold>=g.rng.randf_range(.32,.85):
   decision="clean pick" if clean else "contested pick"
   g.start_return(g.defender,"PICK")
   return
  decision="dropped pick"
  g.whistle("BROKEN UP   /   DROPPED PICK",g.line)
 else:
  decision="swat"
  g.whistle("BROKEN UP",g.line)

# Sweep the visible flight segment. A near miss does not consume a play.
func cut_lane(g,prior,current):
 var best=-INF
 var winner=null
 var take=false
 var contact_point=current
 var step=current-prior
 step.y=0.
 var length2=maxf(.000001,step.length_squared())
 for i in g.D:
  var db=g.players[i]
  var manual=not g.auto and g.control==i and db.act=="Interception" and db.age<.32
  if g.blocked.has(i) or (db.act!="" and not manual):continue
  if not manual and g.air<.06+.21*(1.-db.rating("Awareness")):continue
  var u=clampf((db.position-prior).dot(step)/length2,0.,1.)
  var here=prior.lerp(current,u)-db.position
  if here.y>1.82 or here.y<.22:continue
  var gap=Vector2(here.x,here.z).length()
  if gap>.45:continue
  var view=db.face.dot((g.launch-db.position).normalized())
  if view<.1 and not manual:continue
  var reach=1.31+.38*db.rating("Jumping")
  var pick=(manual or view>.38) and gap<.25+.18*db.rating("Interception") and here.y<=reach and db.rating("Interception")+.24*view+(.18 if manual else 0.)>gap+.46
  if not pick and gap>=.22+.25*db.rating("Coverage"):continue
  var rank=(1. if pick else 0.)+.2*view-gap
  if rank>best and g.Reception.reach(g,db,prior.lerp(current,u),1.)<.24:
   best=rank
   contact_point=prior.lerp(current,u)
   winner=db
   take=pick
 if winner==null:return false
 g.ball.position=contact_point
 winner.start("Interception" if take else "Pass Swat",1.9)
 decision="lane pick" if take else "lane swat"
 if take:g.start_return(winner.num,"PICK")
 else:
  g.landing=winner.position
  g.whistle("BROKEN UP",g.line)
 return true

# In single-high man coverage the fourth eligible is a delayed release.
# Protect a beaten outside defender before closing down on the seam.
func seam_fit(g,p):
 var c=g.players[g.O[4]]
 if g.blocked.has(c.num) or (c.position.x-g.line)*g.dir<.25 or c.v.x*g.dir<.65:return null
 var point=c.position+c.v*.24
 for slot in [1,2,3]:
  var r=g.players[g.O[slot]]
  var db=g.players[g.D[slot]]
  var stem=r.position+r.v*.25
  if (stem.x-point.x)*g.dir<1.2:continue
  var marker=db.position+db.v*.25
  if (stem.x-marker.x)*g.dir>.52 or stem.distance_to(marker)>1.65 or g.blocked.has(db.num):return null
 point.x=clampf(point.x+g.dir*1.05,-g.Grid.BACK+.5,g.Grid.BACK-.5)
 return g.toward((point-p.position)*1.8)

func contain(g,p,r):
 var first=g.players[g.rush_rank[0]]
 if not g.engage.beaten.has(first.num) and first.position.distance_to(r.position)>1.75 and first.act!="Diving Tackle":return null
 var gap=r.position-p.position
 var eta=g.tactics.intercept_time(gap,r.v,p.sprint_speed()*g.pace_for(p))
 var meet=r.position+r.v*clampf(eta,.15,.75)
 var ahead=(p.position.x-r.position.x)*g.dir
 meet.x=r.position.x+g.dir*clampf((meet.x-r.position.x)*g.dir+.42,.55,ahead-.42)
 meet.z=clampf(meet.z,-g.Grid.W+.3,g.Grid.W-.3)
 return g.toward(meet-p.position)

# Choose leverage once per down. Separate random stream from the offensive
# dial and ball accuracy. Redialing never gives the defense a new look.
var shade=0.
var cushion=0.
var edge=0.
func align(seed_value,drive,snap):
 var choices=RandomNumberGenerator.new()
 choices.seed=hash([seed_value,drive,snap])
 shade=choices.randf_range(-.48,.48)
 cushion=choices.randf_range(-.38,.48)
 edge=choices.randf_range(-.45,.75)

func front(g,slot):
 # The nose can line up head-on or shade a shoulder. This changes
 # approach and first contact, never a post-snap timer or rating.
 if slot==4:
  return Vector3(maxf(-.085,cushion*.70)*g.dir,0.,edge*.85*g.flank)
 if slot in [1,2]:
  var outside=(1. if slot==2 else -1.)*g.flank
  var depth=cushion*(.5 if g.call==2 else 1.)
  return Vector3(depth*g.dir,0.,outside*shade)
 if slot==3:
  if g.call==3:return Vector3(maxf(-.2,edge*.45)*g.dir,0.,edge*g.flank)
  return Vector3(.4*cushion*g.dir,0.,-shade*g.flank)
 return Vector3.ZERO
