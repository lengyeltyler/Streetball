extends RefCounted
const Grid=preload("res://grid.gd")
# All reads use visible field geometry. No knowledge of the opponent's call.
var next_read=0.
var window=0.
var previous=-1
var escape=0.
var scramble=false
func reset():
 scramble=false
 next_read=.48
 window=0.
 previous=-1
 escape=0.

func read(g):
 var q=g.players[g.qb]
 var best=-INF
 var pick=-1
 var pressure=4.
 var current=INF
 var side=0.
 for i in g.D:
  if g.blocked.has(i):continue
  var d=g.players[i]
  current=minf(current,d.position.distance_to(q.position))
  var offset=d.position+d.v*.16-q.position
  if offset.length()<pressure:
   pressure=offset.length()
   side=offset.z
 if pressure<2.6 and escape==0.:escape=-1. if side>.0 else 1.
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
  for k in g.D:
   if g.blocked.has(k):continue
   var d=g.players[k]
   var future=d.position+d.v*eta*.56
   cushion=minf(cushion,future.distance_to(loc))
   var cut=Geometry3D.get_closest_point_to_segment(d.position+d.v*.13,q.position,loc)
   var t=q.position.distance_to(cut)/maxf(.1,q.position.distance_to(loc))
   if t>.18 and t<.93:lane=minf(lane,(d.position+d.v*eta*t*.55).distance_to(cut))
  var yards=(loc.x-g.line)*g.dir
  # Price the arrival window and risk of a late throw before rewarding depth.
  var depth=minf(yards,maxf(4.,(g.goal-g.line)*g.dir+1.))
  var urgency=1.-smoothstep(1.55,3.15,pressure)
  var value=minf(2.68,cushion)+.56*r.rating("Catching")+.065*depth
  value-=urgency*eta*.72
  if j==3 and g.elapsed<g.protection_time():value-=.67
  if j==3 and yards>0. and cushion>1.3:value+=.35+.32*urgency
  if j+1==g.fixed_read and g.repeat:value-=.38
  if cushion>1. and lane>.65:value+=.16*(r.rating("Elusiveness")-.5)
  value-=1.18*(1.-smoothstep(.24,1.03,lane))
  if (loc.x-g.goal)*g.dir>=0.:value+=1.1 if g.down>=3 else .37
  elif g.down==4:value-=1.
  if cushion<.84:value-=.88
  if j==previous:value+=.12
  if value>best:
   best=value
   pick=j
 # Take the sticks on a short down when the middle actually opens.
 var needed=(g.goal-q.position.x)*g.dir
 if g.elapsed>.91 and pressure>1.5 and needed<4.8 and needed>0. and best<3.65:
  if runway(g,q,needed):
   scramble=true
   return
 # A defender arriving outside the passer's field of view costs a scan.
 var sight=0.
 for k in g.D:
  if g.blocked.has(k):continue
  var d=g.players[k]
  if (d.position+d.v*.16).distance_to(q.position)<pressure+.12:
   sight=maxf(sight,q.face.dot((d.position-q.position).normalized()))
 var alarm=1.50+.17*q.rating("Awareness")+.22*sight
 # Anticipation helps with footwork and a confirmed read. Switching
 # targets still costs the passer a scan under a closing rush.
 var must=(pressure if previous==pick else current)<alarm or g.elapsed>1.96
 if pick>=0 and (must or (pick==previous and best>lerpf(3.7,2.32,smoothstep(.68,1.68,g.elapsed)))):
  if best>1.1 or g.down==4:
   g.queued=pick
   g.queue_time=.28
 previous=pick
 next_read=g.elapsed+.045*(1.-sight)*smoothstep(.5,1.9,absf(side))+.212-.085*q.rating("Awareness")+.034*absf(side)/maxf(1.,pressure)
 window=pressure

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
 if scramble and not runway(g,p,(g.goal-p.position.x)*g.dir):
  scramble=false
  next_read=g.elapsed
 if not scramble and g.elapsed>=next_read:read(g)
 if scramble:return g.open_lane(p)
 var backing=p.position.x*g.dir< -Grid.GOAL+1.3
 if backing and window>0 and window<2.65:return Vector3(.35*g.dir,0,escape*.65)
 if backing:return Vector3.RIGHT*g.dir*.16
 if g.elapsed<.36:return -Vector3.RIGHT*g.dir*.54
 if window>0 and window<2.65 and absf(p.position.z)<3.6:
  return Vector3(-.15*g.dir,0,escape*.72)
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
