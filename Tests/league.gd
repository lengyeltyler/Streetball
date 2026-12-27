extends SceneTree
var athletes=[]
func add(i,event,amount=1):
 athletes[i][event]=athletes[i].get(event,0)+amount
func _initialize():call_deferred("run")
func run():
 var args=OS.get_cmdline_user_args()
 var g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 for game in range(int(args[0]),int(args[1])):
  g.paired_seed=(int(args[2]) if args.size()>2 and args[2].is_valid_int() else 8200)+(game if args.has("unique") else game/4)
  g.speed_index=(game/4)%3
  g.orientation=1 if game%4<2 else -1
  g.close_view=(game/4)%2==1 if args.has("unique") else game%2==1
  g.reset_series(game%2)
  athletes.clear()
  for i in 10:athletes.append({})
  var plays=0
  var counters=[{},{}]
  while g.state!="final" and plays<200:
   var team=g.side
   var stat=counters[team]
   var attempt=false
   var caught=false
   var pressure=false
   var prior=g.drive
   var start_down=g.down
   var longest=0.
   for idx in g.O:longest=maxf(longest,g.kick.max_range(g.players[idx])/g.Grid.Y)
   var faced=g.line*g.dir
   var yards_to_goal=(g.Grid.GOAL-faced)/g.Grid.Y
   var angle=g.dir
   var tag="PUNT" if g.kick.active and g.kick.is_punt else ("KICK" if g.kick.active else str(g.play))
   var frame=0
   var links={}
   var lost={}
   var carried=-1
   var row={"game":game,"seed":g.paired_seed,"team":team,"first":g.opener,"dir":angle,"speed":g.speed_index,"close_view":g.close_view,"play":tag,"call":g.call,"down":start_down,"need":absf(g.goal-g.line)/g.Grid.Y,"pressure":-1.,"release":-1.,"wind":-1.,"target":-1,"chip":0.,"free":false,"yac":0.,"defense":g.D.duplicate(),"tackler":-1}
   var catch_x=null
   row["try"]=prior>=6
   row.nearest=99.
   row.ahead=0
   row.under_pressure=false
   row.engagement={}
   row.ran=false
   row.threat=-1.
   row.discard=false
   row.decision=""
   row.opportunity=false
   row.phases={}
   row.hit=false
   var before=g.score.duplicate()
   if not g.kick.active:g.snap()
   while g.state!="dead" and frame<3600:
    var prior_tick=g.get("sim_tick")
    g._physics_process(1./60.)
    frame+=1
    if prior_tick!=null and prior_tick==g.sim_tick:continue
    if g.state=="live" and g.held==g.qb and not g.returning:
     if g.tactics.scramble:row.ran=true
     if g.pass_to>=0 and row.wind<0.:row.wind=g.elapsed
     if g.blocked.has(g.O[4]):row.chip+=1./60.*(g.TEMPO[g.speed_index] if not "sim_tick" in g else 1.)
     for d in g.D:
      if not g.blocked.has(d) and g.players[d].position.distance_to(g.players[g.qb].position)<2. and row.pressure<0.:
       row.pressure=g.elapsed
       row.free=not links.values().has(d)
    if attempt and catch_x==null and g.coverage.decision=="catch":
     var pos=g.players[g.held].position
     catch_x=pos.x
     row.nearest=g.space(pos)
     for id in g.D:
      if not g.blocked.has(id) and (g.players[id].position.x-pos.x)*angle>0.:row.ahead+=1
    if g.state=="live" and not g.returning and g.held!=g.qb:carried=g.held
    for i in g.blocked:
     if i in g.O:
      row.engagement[i]=row.engagement.get(i,0.)+1./60.
     if i in g.O and not links.has(i):
      links[i]=g.blocked[i]
      add(i,"blocks")
    for i in g.engage.beaten:
     if not lost.has(i):
      lost[i]=true
      add(i,"misses")
    if g.state=="air" and tag in ["0","1","2"] and not attempt:
     attempt=true
     row.release=g.elapsed
     row.under_pressure=g.space(g.players[g.qb].position)<2.
     row.target=g.pass_to
     row.depth=(g.landing.x*angle-faced)/g.Grid.Y
     row.separation=g.space(g.players[g.pass_to].position)
     row.flight=g.duration
     row.height=g.height
     row.discard=g.tactics.thrown_away
     row.release_phase=g.tactics.rush.phase
     if row.discard:row.target=-1
     else:
      add(g.pass_to,"targets")
      var key="target"+str(g.pass_to)
      stat[key]=stat.get(key,0)+1
    if g.state=="live" and not g.returning:
     if attempt and g.held!=g.qb:caught=true
     if not pressure and g.held==g.qb and not g.committed and tag in ["0","1","2"]:
      for d in g.D:
       if not g.blocked.has(d) and g.players[d].position.distance_squared_to(g.players[g.qb].position)<4.:pressure=true
    if not g.ball.position.is_finite():quit(2);return
   if frame>=3600 or g.down not in [1,2,3,4] or g.score[team]-before[team] not in [0,2,3,6] or g.score[1-team]-before[1-team] not in [0,2,6]:
    print("INVALID ",game," ",g.state)
    quit(1)
    return
   # A catch on the scoring tick goes directly from air to dead.
   if attempt and g.coverage.decision=="catch":
    caught=true
    carried=g.held
   var drop=tag in ["0","1","2"]
   var scrim=drop or tag=="3"
   row.threat=g.tactics.rush.first
   row.phases=g.tactics.rush.phases
   row.decision=g.tactics.decision
   row.decided_at=g.tactics.decided_at
   row.opportunity=g.tactics.opportunity
   var net=g.gain/g.Grid.Y if not g.returning else (g.return_start*angle-faced)/g.Grid.Y
   if g.returning and drop:net=0.
   var td=g.result.begins_with("TOUCHDOWN") or g.result.begins_with("RETURN TD")
   if g.coverage.decision!="":
    var event=g.coverage.decision
    stat[event]=stat.get(event,0)+1
   if g.returning and drop:add(g.held,"picks")
   if td:add(g.held,"td")
   if caught and carried>=0:
    add(carried,"rec")
    add(carried,"receiving",net)
   elif scrim and not attempt and not g.returning and not g.result.begins_with("SACK") and not (drop and g.result.begins_with("SAFETY") and row.wind>=0.):
    add(g.held,"carries")
    add(g.held,"rushing",net)
   if g.contact:
    row.hit=drop and g.held==g.qb and not g.returning and not g.committed
    var db=g.contact.defender.num
    row.tackler=db
    add(db,"tackles")
    if net<=0 and not g.returning:add(db,"stops")
    if g.contact.helper:add(g.contact.helper.num,"assists")
   if args.has("rows"):
    row.contacts=g.engage.contacts
    row.helper=g.contact.helper.num if g.contact and g.contact.helper else -1
    if catch_x!=null:row.yac=net-(catch_x*angle-faced)/g.Grid.Y
    row.merge({"result":g.result,"event":g.coverage.decision,"yards":net,"carrier":g.held,"return":g.returning,"return_yd":g.gain/g.Grid.Y if g.returning else 0.,"misses":lost.keys(),"blocks":links,"broke":g.spent.has("power_break") or g.spent.has("slip"),"scramble":g.tactics.scramble,"finish":g.elapsed,"escape":g.committed and not g.returning,"type":g.coverage.style if "style" in g.coverage else ""})
    print("ROW ",JSON.stringify(row))
   var events={"drive"+str(prior):1,"ticks":frame,"drop":int(drop),"pressure":int(pressure),"attempt":int(attempt),"complete":int(caught),"scrim":int(scrim),"net":net if scrim else 0.,"rush":net if scrim and not attempt else 0.,"sweepY":net if tag=="3" else 0.,"longTD":int(td and net>=25. and not g.returning),"tackle":int(g.contact!=null),"sack":int(drop and g.result.begins_with("SACK")),"opportunity":int(start_down==4 and prior<6 and yards_to_goal+17.<=longest)}
   for key in events:stat[key]=stat.get(key,0)+events[key]
   if g.spent.has("power_break"):counters[g.side]["power"]=counters[g.side].get("power",0)+1
   var outcome=g.result.get_slice(" ",0)
   counters[g.side][outcome]=counters[g.side].get(outcome,0)+1
   if g.returning:
    var label="punt_return" if tag=="PUNT" else "interception"
    counters[g.side][label]=counters[g.side].get(label,0)+1
   if g.spent.has("slip"):counters[g.side]["escape"]=counters[g.side].get("escape",0)+1
   if td:
    var who="TD"+str(g.held)
    counters[g.side][who]=counters[g.side].get(who,0)+1
   for k in [tag,"call"+str(g.call)]:
    counters[team][k]=counters[team].get(k,0)+1
   if args.has("trace"):print("play ",g.drive," ",team," ",tag," ",g.result," ",snappedf(g.gain/g.Grid.Y,.1)," ",g.down," ",g.line/g.Grid.Y)
   plays+=1
   g.next()
  if g.state!="final" or g.score[0]==g.score[1]:print("INVALID");quit(1);return
  print("GAME ",JSON.stringify([game,g.score,plays,g.drive,counters,int(OS.get_static_memory_usage()/1048576),athletes]))
 quit()
