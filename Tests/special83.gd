extends SceneTree
const Grid=preload("res://grid.gd")
var g
var errors=0

func _initialize():call_deferred("run")

func check(ok,label):
 if not ok:
  errors+=1
  print("FAILED ",label)

func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 await process_frame
 for side in 2:
  g.user=side
  g.auto=false
  g.reset_series(side)
  for punt_selection in [false,true]:
   g.kick.select(g,punt_selection)
   var initial=g.kick.kicker.num
   var players={}
   for i in 5:
    players[g.kick.kicker.num]=true
    g.kick.cycle(g,1)
   check(players.size()==5 and g.kick.kicker.num==initial,"cycle")
   g.set_play(true)
  for kind in ["good","short","wide left","wide right","post","bar","limit","fair","live","out","touchback","safety","block","punt block"]:
   var punt=kind in ["fair","live","out","touchback","safety","punt block"]
   g.user=1-side
   g.auto=false
   g.reset_series(side)
   g.rng.seed=8282
   var d=g.dir
   var yards=70 if kind=="limit" else 25
   g.line=(Grid.MID+17.-yards)*Grid.Y*d
   if punt and kind!="touchback":g.line=-25.*Grid.Y*d
   if kind=="touchback":g.line=(Grid.MID-20)*Grid.Y*d
   if kind=="safety":g.line=(1-Grid.MID)*Grid.Y*d
   g.goal=Grid.target(g.line,d)
   g.set_play(true)
   var k=g.kick
   k.select(g,punt)
   if not punt:check(absf(k.distance/Grid.Y-yards)<.001,"hold")
   k.power=.3 if kind=="short" else 1.
   if kind=="safety":k.power=.04
   if kind=="wide left":k.aim=-1.
   if kind in ["out","wide right"]:k.aim=1.
   if kind=="post":k.aim=k.WIDTH/k.drift()
   if kind=="bar":k.power=k.needed()-.004
   if kind=="fair":g.fair_requested=true
   k.begin(g)
   for tick in 720:
    if kind.ends_with("block") and k.phase=="strike" and k.time>.135:k.jump(g)
    var oldcheck=k.checked
    g._physics_process(1./60.)
    if k.checked and not oldcheck and kind.ends_with("block"):
     var r=g.players[k.defense[0]]
     print("rusher ",r.position," age ",r.age," ball ",g.ball.position)
    if g.state!="kick":break
   print(side," ",kind," ",g.state," ",g.result," spot=",g.incoming)
   if kind=="live":
    check(g.state=="live" and g.returning and g.side==1-side and g.held==k.returner and absf(g.return_start-g.players[g.held].position.x)<.01,"live")
    g.auto=true
    for t in 1500:
     if g.state=="dead":break
     g._physics_process(1./60.)
    print("return finish ",g.result)
   check(g.state=="dead" and g.turnover,"dead "+kind)
   check(g.score[side]==(3 if kind=="good" else 0),"score "+kind)
   match kind:
    "short","limit":check(g.result=="SHORT","short")
    "wide left","wide right":check(g.result==kind.to_upper(),kind)
    "bar":check(g.result=="CROSSBAR","bar")
    "post":check(g.result=="RIGHT POST","post")
    "safety":check(g.score[1-side]==2 and g.result.begins_with("SAFETY"),"safety")
    "out":check(g.result.contains("OUT"),"out")
    "touchback":check(g.result.contains("TOUCHBACK") and absf(g.incoming-(Grid.MID-20)*Grid.Y*d)<.01,"touchback")
    "fair":check(g.result=="FAIR CATCH" and absf(g.incoming-g.players[k.returner].position.x)<.01,"fair")
    "block","punt block":check(g.result.begins_with("BLOCKED"),kind)
   var incoming=g.incoming
   g.next()
   check(g.side==1-side and g.state=="set" and (incoming==null or absf(g.line-incoming)<.001),"next "+kind)
 print("Failures ",errors)
 quit(errors)
