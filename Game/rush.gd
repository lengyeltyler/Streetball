extends RefCounted
# Estimate first contact with a moving body, not closest approach to a point.
# Only observed velocities and the state of an existing block enter this read.
const REACH=.68
var eta=INF
var side=0.
var sight=0.
var danger=0.
var threats=0
var phase="clear"
var source=-1
var kinds={}
var phases={}
var first=-1.
func reset():
 phases.clear()
 first=-1.
 kinds.clear()
 phase="clear"
 danger=0.
 eta=INF
 threats=0
 side=0.
 sight=0.
 source=-1

func scan(g,q):
 eta=INF
 side=0.
 sight=0.
 threats=0
 source=-1
 kinds.clear()
 for i in g.D:
  var p=g.players[i]
  var gap=p.position-q.position
  var range2=gap.length_squared()
  if g.blocked.has(i):
   kinds[i]="shedding" if g.spent[i]-g.elapsed<=.22 or p.position.distance_to(g.players[g.blocked[i]].position)>.81 else "blocked"
   continue
  if g.engage.beaten.has(i) or p.act=="Get Up" or p.cooldown>1.:continue
  if range2<4.:kinds[i]="nearby"
  var dv=p.v-q.v
  var dot=gap.dot(dv)
  var c=range2-REACH*REACH
  var disc=dot*dot-dv.length_squared()*c
  if c>0. and dot>=0.:continue
  var t=0.
  if c>0. and disc>=0.:t=c/(sqrt(disc)-dot)
  elif c>0.:
   # A closing defender can bend a pursuit path. Allow only lateral
   # displacement achievable after reacting to the passer's step.
   var closest=-dot/dv.length_squared()
   var miss=(gap+dv*closest).length()-REACH
   if miss>minf(.8,6.*pow(maxf(0.,closest-.06),2.)):continue
   t=closest
  if t>.65:continue
  kinds[i]="immediate" if t<=.25 else "approach"
  threats+=1
  if t>=eta:continue
  eta=t
  source=i
  sight=maxf(0.,q.face.dot(gap.normalized()))
  side=gap.z
 danger=1.-smoothstep(.09,.58,eta)
 phase="collapse" if threats>1 else (kinds[source] if source>=0 else "clear")
 if threats==0:
  for kind in ["nearby","shedding","blocked"]:
   if kinds.values().has(kind):
    phase=kind
    break
 if threats and first<0.:first=g.elapsed
 if not phases.has(phase):phases[phase]=g.elapsed
