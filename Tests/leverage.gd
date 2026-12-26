extends "contact_lab.gd"
# A reaching hand cannot pull on a runner already escaping beyond reach.
# A glancing brush and a full break must have different recoveries.
var failures={}
func check(ok,label):
 if not ok:
  faults+=1
  failures[label]=failures.get(label,0)+1

func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 modern=true
 var max_grip=0.
 var max_step=0.
 var samples=0
 for i in 10:
  for j in 10:
   if i/5==j/5:continue
   for diving in [false,true]:
    setup(i,j,"rear")
    var reach=.72+.14*p.rating("Diving") if diving else .606+.094*p.rating("Tackling")
    p.position=r.position-Vector3.RIGHT*(reach+.06)
    r.v=Vector3.RIGHT*5.
    p.v=Vector3.RIGHT*3.
    if diving:p.start("Diving Tackle")
    else:g.engage.start(p)
    var prior=r.v
    g.collisions()
    check(not g.contact and g.engage.struggles.is_empty() and r.v==prior,"phantom broken tackle")
   var full=0.
   for brush in [false,true]:
    setup(i,j,"head")
    p.position=r.position+Vector3(.46,0,.32)
    g.engage.break_free(g,r,p,brush)
    if brush:
     check(g.engage.beaten[j]<full and p.act!="Shed Block","brush recovery")
    else:full=g.engage.beaten[j]
   for kind in ["head","dive"]:
    setup(i,j,kind)
    var rose=false
    for k in 137:
     var previous=r.socket()
     tick()
     if r.act!="Get Up" and r.recovering<=0:continue
     rose=true
     samples+=1
     # The tackle solver tucks with the left hand. There is no handoff in Get Up.
     max_grip=maxf(max_grip,r.socket().distance_to(r.bone("Hand.L")))
     max_step=maxf(max_step,r.socket().distance_to(previous))
    check(rose,"no recovery")
 for i in [0,5,8]:
  var j=7 if i==0 else 0
  for move in ["Spin Move","Stiff Arm","Hurdle"]:
   check(contest(i,j,move,5)==[false,false],"break before physical "+move)
  check(contest(i,j,"Spin Move",17)==[true,true],"valid spin suppressed")
 # A strong tackler wins the same contest head-on when the runner has
 # insufficient leverage. A rear chase must use the actual contact angle.
 check(not contest(5,3,"Spin Move",17)[0],"front leverage")
 check(contest(5,3,"Spin Move",17,true)[0],"rear leverage")
 # A power runner with an active move still gets only one break roll.
 contest(3,8,"Stiff Arm",18,false,true)
 check(g.rng.state==after_one_draw and g.spent.has("power_break"),"double roll")
 check(max_grip<=.18,"lost recovery grip")
 check(max_step<=.18,"recovery jump")
 print("Recovery samples ",samples," max grip ",max_grip," step ",max_step)
 print("Failures ",faults," ",failures)
 quit(1 if faults else 0)

var after_one_draw
func contest(i,j,move,frames,rear=false,power=false):
 setup(i,j,"head")
 r.start(move,1.37)
 for k in frames:r.advance_motion(dt,Vector3.RIGHT,true,Vector3.ZERO,true,false,1.)
 # Equal closure both ways. Rear pursuit has no front-side leverage.
 var normal=Vector3.LEFT if rear else Vector3.RIGHT
 p.reset_to(r.position+normal*.47,-normal)
 r.v=Vector3.RIGHT*(4.5 if power else 2.)
 p.v=r.v-normal*3.
 r.straight=.4 if power else 0.
 p.advance_motion(0.,-normal,true,Vector3.ZERO,false,true,1.)
 # Pick a draw inside the old minimum break chance so an illegal roll
 # cannot hide behind a randomly successful tackle.
 var probe=RandomNumberGenerator.new()
 probe.seed=65
 for draw in 128:
  var state_before=probe.state
  if probe.randf()<.1:
   after_one_draw=probe.state
   g.rng.state=state_before
   break
 var initial=g.rng.state
 g.collisions()
 return [g.engage.last=="break",g.rng.state!=initial]
