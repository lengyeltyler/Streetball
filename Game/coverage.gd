extends RefCounted
var decision=""
var challenge=-1
var clean=false
var security=0.
func reset():
 decision=""
 challenge=-1
 clean=false
 security=0.

# A read from the flight of a released pass. Initial tracking error fades.
func track(g,p):
 var lag=1.-p.rating("Awareness")
 var drift=(.22+lag*1.45)*(1.-smoothstep(.14,.79,g.air/g.duration))
 var aim=g.landing+Vector3(sin(p.num*3.+g.launch.z),0,cos(p.num+g.launch.x))*drift
 var along=g.launch.lerp(g.landing,.69)
 var u=.69
 var high=lerpf(g.launch.y,g.height,u)+4.*u*(1.-u)*g.duration*[.86,1.48,2.07][g.release_kind]
 along.y=0.
 var until=g.duration*u-g.air
 if high<1.48 and until>.05 and p.position.distance_to(along)<until*p.sprint_speed()*.8+.36 and p.position.distance_to(aim)>1.6:
  return along
 return aim

# Rank reachable catch windows by body position, head start and leverage.
func compete(g,r,high):
 var best=-INF
 var remaining=g.duration-g.air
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
  clean=runner_gap>gap+.43 and ahead>-.08
  security=.45*p.rating("Interception")+.26*p.rating("Catching")+.16*seen+.27*(reach-gap)+.12*clampf(ahead,-1.,1.)
  if not clean:security-=.25*r.rating("Contested Catch")
  if high:security-=.16*(1.-p.rating("Jumping"))
  if seen<-.18 or ahead<-.24:security=-1.
 if challenge<0:return
 var db=g.players[challenge]
 var beating=best+.33*db.rating("Coverage")-.34*r.rating("Contested Catch")
 if not clean and beating<.67:return
 g.defender=challenge
 g.intercepted=security>.69 or (clean and security>.37)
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
