extends RefCounted
const Grid=preload("res://grid.gd")
# All reads use visible field geometry. No knowledge of the opponent's call.
var next_read=0.
var rush=preload("res://rush.gd").new()
var opportunity=false
var discard=false
var thrown_away=false
var decision=""
var decided_at=-1.
var lane_axis=Vector3.ZERO
var roll_until=0.
var previous=-1
var escape=0.
var scramble=false
func reset():
 scramble=false
 next_read=.48
 opportunity=false
 discard=false
 thrown_away=false
 decision=""
 decided_at=-1.
 rush.reset()
 lane_axis=Vector3.ZERO
 roll_until=0.
 previous=-1
 escape=0.

func read(g):
 var q=g.players[g.qb]
 var best=-INF
 var pick=-1
 var outlet=-1
 var confirmed=false
 var open=false
 # Throwing brakes lateral movement. Check both the current roll and
 # the planted release point before deciding to wait another read.
 var room=rush.eta
 for i in g.D:
  if g.blocked.has(i) or g.engage.beaten.has(i):continue
  var db=g.players[i]
  var gap=q.position-db.position
  var closing=db.v.dot(gap.normalized())
  if closing>1. and (gap-db.v*clampf(gap.length()/closing,0.,.6)).length()<1.:
   room=minf(room,(gap.length()-.68)/closing)
 var urgency=1.-smoothstep(.12,.59,room)
 var sticks=(g.goal-g.line)*g.dir
 var needed=(g.goal-q.position.x)*g.dir
 var retreat=q.position.x*g.dir< -Grid.GOAL+1.5
 for j in 4:
  var i=g.O[j+1]
  if g.blocked.has(i):continue
  var r=g.players[i]
  var eta=clampf(g.pass_time(r,q.position)+.14,.36,1.31)
  var loc=g.predict(j,eta)
  loc.z=clampf(loc.z,-Grid.W+.4,Grid.W-.4)
  loc.x=clampf(loc.x,-Grid.BACK+.6,Grid.BACK-.6)
  var cushion=3.5
  var lane=2.
  var shield=0.
  var nearest=1.4
  for k in g.D:
   if g.blocked.has(k):continue
   var d=g.players[k]
   var future=d.position+d.v*eta*.77
   var gap=future.distance_to(loc)
   # A defender on the receiver's hip can turn with him. Extrapolating
   # opposite velocities through an entire route cut invents separation.
   var trail=d.position.distance_to(r.position)
   if trail<nearest:
    nearest=trail
    var inside=(d.position-r.position).normalized().dot((r.position-q.position).normalized())
    var hold=.62*r.rating("Contested Catch")+.38*r.rating("Power")
    var settling=1.-smoothstep(1.5,4.,r.v.dot((r.position-q.position).normalized()))
    shield=inside*hold*(1.-smoothstep(.65,1.4,trail))*settling
   if trail<1.65:
    var speed_edge=maxf(0.,r.sprint_speed()-d.sprint_speed())
    var tracking=trail+eta*speed_edge+.46*(1.-d.rating("Coverage"))
    gap=minf(gap,tracking)
   cushion=minf(cushion,gap)
   var cut=Geometry3D.get_closest_point_to_segment(d.position+d.v*.13,q.position,loc)
   var t=q.position.distance_to(cut)/maxf(.1,q.position.distance_to(loc))
   if t>.18 and t<.93:lane=minf(lane,(d.position+d.v*eta*t*.55).distance_to(cut))
  var yards=(loc.x-g.line)*g.dir
  # Price the arrival window and risk of a late throw before rewarding depth.
  var depth=minf(yards,maxf(4.,(g.goal-g.line)*g.dir+1.))
  var value=minf(2.68,cushion)+.56*r.rating("Catching")+.065*depth
  value-=urgency*eta*.72
  if j==3 and g.elapsed<g.protection_time() and g.pass_to<0:continue
  if yards<0.:value-=minf(1.2,-yards*.25)
  if j+1==g.fixed_read and g.repeat:value-=.38
  if cushion>1. and lane>.65:value+=.16*(r.rating("Elusiveness")-.5)
  value-=1.18*(1.-smoothstep(.24,1.03,lane))
  if (loc.x-g.goal)*g.dir>=0.:value+=1.1 if g.down>=3 else .37
  elif g.down==4:value-=1.
  if cushion<.84:
   # A receiver between the quarterback and defender can shield a
   # short catch. Never widen the actual catch or interception radius.
   value-=.88-shield*(1.+.35*urgency)
  elif shield<0.:value+=shield
  if j==previous:
   value+=.12
   # Keep the eyes on a viable throw. A safer confirmed lane beats
   # restarting a progression that cannot finish before the rush.
   if lane>1. and cushion>.75 and value>1. and (g.down<4 or yards>=sticks):outlet=j
  if value>best:
   best=value
   pick=j
   confirmed=pick==previous
   open=cushion>1. and lane>.7
 # Re-check every scan, including while rolling. An opening is not a commitment.
 next_read=g.elapsed+.212-.085*q.rating("Awareness")+.052*(1.-rush.sight)*urgency
 previous=pick
 var may_run=sticks<=q.sprint_speed()*.74 or (not open and absf(q.position.z)>1.2 and room>.3) or scramble
 var direction=Vector3.ZERO
 if may_run:
  direction=find_lane(g,q,needed)
  if direction!=Vector3.ZERO:opportunity=true
 var take=direction!=Vector3.ZERO and (scramble or not open or (g.down>=3 and needed<q.sprint_speed()*.87))
 if take and not (confirmed and open and best>3.6 and needed>q.sprint_speed()*.75):
  lane_axis=direction
  scramble=true
  return
 scramble=false
 # A hot throw still needs an identified target. Changing the read costs
 # a scan unless an open receiver is already clear of the coverage.
 var alarm=room<.25+(next_read-g.elapsed)+.05*(1.-rush.sight) or g.elapsed>1.96 or retreat
 if alarm and not confirmed and not open and outlet>=0:
  pick=outlet
  confirmed=true
 var ready=confirmed and best>lerpf(3.7,2.32,smoothstep(.68,1.68,g.elapsed))
 if pick>=0 and (ready or (alarm and (confirmed or open or g.down==4 or g.elapsed>1.))):
  if best>1.1 or pick==outlet or g.down==4:
   # Confirm a contested read through the receiver's initial break.
   if not open and g.nodes[pick]==0 and not confirmed and g.down<4:return
   decision=rush.phase
   decided_at=g.elapsed
   g.queued=pick
   g.queue_time=.28
   return
 if rush.threats>0:
  if g.elapsed>roll_until:
   escape=-1. if rush.side>0. else 1.
   if absf(q.position.z)>Grid.W-3.:escape=-signf(q.position.z)
  roll_until=g.elapsed+.25
 # Only throw past the line out of bounds from outside the pocket.
 # Use the same live windup as an ordinary pass, and do not waste fourth down.
 if alarm and pick>=0 and g.down<4 and absf(q.position.z)>3. and rush.eta>.23:
  decision=rush.phase
  decided_at=g.elapsed
  discard=true
  g.queued=pick
  g.queue_time=.28

func find_lane(g,p,needed):
 var forward=Vector3.RIGHT*g.dir
 var speed=p.sprint_speed()
 var horizon=clampf(needed/speed+.16,.36,.94)
 var high=0.
 var axis=Vector3.ZERO
 for z in [0.,-.85,.85,-1.65,1.65]:
  var path=(forward+Vector3.BACK*z).normalized()
  if absf(p.position.z+path.z*speed*horizon)>Grid.W-.4:continue
  var clear=3.
  for id in g.D:
   var db=g.players[id]
   var lock=maxf(0.,g.spent[id]-g.elapsed) if g.blocked.has(id) else 0.
   if lock>=horizon:continue
   var gap=db.position-p.position
   var relative=db.v-path*speed
   var t=clampf(-gap.dot(relative)/maxf(.001,relative.length_squared()),lock,horizon)
   var nearest=(gap+relative*t).length()
   # Account for a cut from rest, not just the final sprint speed.
   if t<.35:nearest=minf(nearest,(gap+(db.v-p.v)*t).length())
   clear=minf(clear,nearest)
  var score=clear-.23*absf(z)
  if clear>(.81 if scramble else 1.18) and score>high:
   high=score
   axis=path
 return axis

func runway(g,p,needed):
 var horizon=clampf(needed/p.sprint_speed(),.25,.8)
 for k in g.D:
  var d=g.players[k]
  if g.blocked.has(k) and g.spent[k]-g.elapsed>horizon:continue
  # Compare the closing path, including pursuit from the side or behind.
  var gap=d.position-p.position
  var relative=d.v-Vector3.RIGHT*g.dir*p.sprint_speed()
  var closest=clampf(-gap.dot(relative)/maxf(.001,relative.length_squared()),0.,horizon)
  if (gap+relative*closest).length()<1.85:return false
  if gap.x*g.dir>-.4 and gap.x*g.dir<needed+1.45 and absf(gap.z)<2.15:return false
 return true

func pocket(g,p):
 if scramble:
  var needed=(g.goal-p.position.x)*g.dir
  if lane_axis!=Vector3.ZERO or runway(g,p,needed):lane_axis=find_lane(g,p,needed)
 if scramble and lane_axis==Vector3.ZERO:
  scramble=false
  next_read=g.elapsed
  previous=-1
  lane_axis=Vector3.ZERO
  return Vector3.ZERO
 if g.elapsed>=next_read:read(g)
 if scramble:return lane_axis
 if p.position.x*g.dir< -Grid.GOAL+1.3:return Vector3(.35*g.dir,0,escape*.65)
 if g.elapsed<.36:
  # Set on the near hip of the block on a short down. A full drop
  # would erase the advantage of an otherwise open edge.
  if (g.goal-g.line)*g.dir<p.sprint_speed()*.74:
   var side=1. if g.players[g.D[3]].position.z<0. else -1.
   return Vector3(-.14*g.dir,0.,.7*side)
  return -Vector3.RIGHT*g.dir*.54
 if g.elapsed<roll_until:return Vector3(.11*g.dir,0,escape*.78)
 return Vector3.ZERO

# Deep halves carry vertical threats. The two underneath defenders pass
# crossing routes to each other instead of trailing across the whole field.
func zone(g,j,p):
 var deep=j in [1,2]
 var half=(-1 if j in [0,1] else 1)*g.flank
 var base=9.2 if deep else 2.45-.56*smoothstep(1.,2.5,g.scout.book.cross)
 var anchor=g.point(base,half*(5.5 if deep else 3.))
 # The flat defender sinks beneath a repeatedly targeted stem.
 # Leaving the flat open gives the offense a checkdown.
 if not deep and g.scout.book.cross<1. and g.scout.shade>.2 and g.scout.under()>.6 and g.scout.marked>0:
  var key=g.players[g.O[g.scout.marked]]
  if key.position.z*half>1.4:
   var sink=key.position+key.v*.34
   sink.x=g.line+g.dir*clampf((sink.x-g.line)*g.dir-.48,2.8,6.4)
   sink.z*=.9
   # Do not vacate a flat occupied by a second visible threat.
   var vacant=true
   for other in g.O:
    if other==key.num or other==g.qb or g.blocked.has(other):continue
    var spot=g.players[other].position
    if spot.z*half>1. and (spot.x-g.line)*g.dir<3.6:vacant=false
   if vacant:return g.toward((sink-p.position)*1.8)
 var target=anchor
 var high=-INF
 for k in 4:
  var i=g.O[k+1]
  if g.blocked.has(i):continue
  var r=g.players[i]
  var pos=r.position+r.v*.16
  var depth=(pos.x-g.line)*g.dir
  if pos.z*half<-.28 or depth<-.8:continue
  var value=depth if deep else -absf(depth-2.12)
  if k+1==g.scout.marked:value+=g.scout.shade*.86
  value-=absf(pos.z-anchor.z)*.21
  if value<high:continue
  high=value
  var weight=smoothstep(1.4,5.,depth) if deep else 1.-smoothstep(3.6,6.,depth)
  target=anchor.lerp(pos+Vector3.RIGHT*g.dir*(1.05 if deep else .32),weight)
 target.x=clampf(target.x,-Grid.BACK+.6,Grid.BACK-.6)
 return g.toward((target-p.position)*1.55)

# Earliest positive root of |gap + velocity*t| = speed*t. The caller
# bounds the prediction horizon because the runner can change direction.
func intercept_time(gap,velocity,speed):
 var a=velocity.length_squared()-speed*speed
 var b=gap.dot(velocity)
 var c=gap.length_squared()
 var disc=b*b-a*c
 if disc>=0.:
  var denominator=sqrt(disc)-b
  if denominator>.00001:return c/denominator
 return sqrt(c)/maxf(.01,speed)
