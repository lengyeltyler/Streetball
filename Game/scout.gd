extends RefCounted
# Per-offense evidence. No current call, receiver selection or future waypoint.
var books=[]
var book
var marked=0
var shade=0.
var recorded=false
var side_bias=0.
var carry=Vector3.ZERO
var rethink=0.
func reset():
 books.clear()
 for k in 2:books.append({"targets":[0.,0.,0.,0.,0.],"quick":[0.,0.,0.,0.,0.],"deep":0.,"run":0.,"cross":0.,"edge":0.,"keep":0.,"mark":0,"timed_slot":0,"late_reads":0})
func align(team):
 book=books[team]
 recorded=false
 var top=book.mark
 for j in range(1,5):
  if book.targets[j]>book.targets[top]+.24:top=j
 book.mark=top
 marked=top
 shade=smoothstep(1.1,2.65,book.targets[top])
 side_bias=signf(book.edge)*smoothstep(1.,2.55,absf(book.edge))
 carry=Vector3.ZERO
 rethink=0.
# Recognize a repeated developing read only after the pass is visible.
# A sack supplies no new target. A quick answer or run invalidates the read.
func pressure_answer():
 return book.late_reads>=2 and marked==book.timed_slot and shade>0.

func see(slot,depth,z,run,keeper,crossed,release_time=0.):
 if recorded:return
 recorded=true
 if slot>0 and release_time>.95:
  book.late_reads=book.late_reads+1 if slot==book.timed_slot else 1
  book.timed_slot=slot
 elif slot>0 or run or keeper:
  book.late_reads=0
  book.timed_slot=0
 for k in ["deep","run","edge","keep","cross"]:book[k]*=.74
 for j in 5:
  book.targets[j]*=.74
  book.quick[j]*=.74
 if keeper:book.keep+=1.
 elif run:book.run+=1.
 elif slot>0:
  book.targets[slot]+=1.
  if depth<8.:book.quick[slot]+=1.
  if depth>7.:book.deep+=1.
  if crossed and depth<8.:book.cross+=1.
 if absf(z)>2.3:book.edge+=signf(z)
func under():
 return smoothstep(1.,1.75,book.quick[marked])
func lane(g,p):
 if g.elapsed<rethink:return carry
 rethink=g.elapsed+.105+.055*(1.-p.rating("Awareness"))
 var best=-INF
 var choice=Vector3.RIGHT*g.dir
 var width=p.position.z*g.flank
 for turn in [-.88,-.36,0.,.45,.95,1.72]:
  var axis=Vector3(g.dir,0,turn*g.flank).normalized()
  var score=axis.x*g.dir*.72+.38*axis.dot(carry)
  if width<3.4:score+=axis.z*g.flank*.92
  var out=p.position+axis*3.1
  score-=smoothstep(g.Grid.W-2.,g.Grid.W,absf(out.z))*2.4
  var space=3.5
  for j in g.D:
   var foe=g.players[j]
   if g.engage.beaten.has(j):continue
   var delta=foe.position-p.position
   if delta.length_squared()>64.:continue
   var rel=axis*maxf(4.,p.v.length())-foe.v*.68
   var time=clampf(delta.dot(rel)/maxf(.1,rel.length_squared()),.09,.56)
   var gap=(delta-rel*time).length()
   if g.blocked.has(j):
    score+=.23*(1.-smoothstep(.78,2.2,gap))-.65*(1.-smoothstep(.48,.95,gap))
   else:space=minf(space,gap)
  score+=1.45*smoothstep(.32,1.82,space)
  if score>best:
   best=score
   choice=axis
 carry=choice
 return choice
