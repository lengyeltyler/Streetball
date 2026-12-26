extends RefCounted
# Measure actual posed reach, including jump and rig scale. Move the hands
# toward the ball, never the ball toward the player.
static func reach(g,p,point,weight):
 var closest=INF
 var local=p.sk.global_transform.affine_inverse()*point
 for side in [-1,1]:
  var suffix=".R" if side<0 else ".L"
  var goal=local+Vector3(side*.065,-.025,-.035)
  g.ik.reach_arm(p.sk,suffix,goal,Vector3(side*.32,-.24,.08),weight)
  closest=minf(closest,p.bone("Hand"+suffix).distance_to(point))
 return closest

static func classify(g,p,point):
 var offset=point-p.position
 offset.y=0.
 var gap=offset.length()
 var limit=.14+.095*p.rating("Catching")
 var miss=reach(g,p,point,1.)
 if gap>g.catch_radius(p,g.height>1.3) or miss>.255:
  return "overthrow" if offset.x*g.dir>=0. else "underthrow"
 var contest=g.space(p.position)<.82
 var facing=p.face.dot(offset.normalized())
 var strain=maxf(0.,-facing)*smoothstep(.18,.52,gap)
 if contest:limit-=.09*(1.-p.rating("Contested Catch"))
 if miss>limit-.043*strain:return "drop"
 if p.act=="Diving Catch":return "diving"
 if absf(p.position.z)>g.Grid.W-.73:return "sideline"
 if contest:return "contested"
 if p.v.dot((g.landing-g.launch).normalized())>2.4 and g.height>1.3:return "over shoulder"
 if miss>.13 or gap>.46:return "reaching"
 return "open"
