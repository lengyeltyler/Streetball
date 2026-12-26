extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 var original=[]
 for p in g.players:original.append(p.stats)
 var mirrored={}
 var opportunities=[0,0]
 var varied=[0,0]
 for variant in ["base","passer","center","defense","equal","qb_stats","rush","front1","front2","front3","front4"]:
  for team in 2:
   for mirror in [-1,1]:
    for concept in 3:
     for shell in 4:
      g.orientation=mirror
      g.speed_index=2
      g.paired_seed=47001+concept*4+shell
      if variant.begins_with("front"):g.paired_seed+=100*int(variant[-1])
      g.reset_series(team)
      # Keep the original 336 fixed alignments as personnel controls,
      # then verify four independent families of natural pre-snap looks.
      if not variant.begins_with("front"):
       g.coverage.edge=0.
       g.coverage.shade=0.
       g.coverage.cushion=0.
      g.O=g.OFF[team].duplicate()
      g.D=g.DEF[1-team].duplicate()
      if variant=="passer":
       var other=g.OFF[1-team][0]
       g.D[g.D.find(other)]=g.qb
       g.O[0]=other
       g.qb=other
      if variant=="center":
       var other=g.OFF[1-team][4]
       g.D[g.D.find(other)]=g.O[4]
       g.O[4]=other
      for p in g.players:p.stats=original[0 if variant=="equal" else p.num]
      if variant=="defense":
       for j in 5:g.players[g.D[j]].stats=original[g.DEF[team][j]]
      if variant=="qb_stats":g.players[g.qb].stats=original[g.OFF[1-team][0]]
      if variant=="rush":
       for j in [3,4]:g.players[g.D[j]].stats=original[g.DEF[team][j]]
      g.call=shell
      g.flank=1
      g.play=concept
      g.set_play(true)
      g.snap()
      var pressure=-1.
      var chip=0.
      var min_gap=99.
      var wind=-1.
      var free=false
      var linked={}
      for k in 400:
       ticks(1)
       if g.state=="snap":continue
       if g.blocked.has(g.O[4]):chip+=1./60.
       for id in g.D:
        if g.blocked.has(id):linked[id]=true
       if g.pass_to>=0 and wind<0.:wind=g.elapsed
       var gap=g.space(g.players[g.qb].position)
       min_gap=minf(min_gap,gap)
       if gap<2. and pressure<0.:
        pressure=g.elapsed
        for id in g.D:
         if not linked.has(id) and g.players[id].position.distance_to(g.players[g.qb].position)<2.:free=true
       if g.state in ["air","dead"] or g.committed:break
      var pair=[variant,team,concept,shell]
      var fate=[g.state,g.result,wind,g.elapsed,pressure]
      if mirror==-1:mirrored[pair]=fate
      elif mirrored[pair]!=fate:
       print("ASYMMETRY ",pair," ",mirrored[pair]," ",fate)
       errors+=1
      if variant=="base" and g.result.begins_with("SACK"):opportunities[team]+=1
      if variant.begins_with("front") and g.result.begins_with("SACK"):varied[team]+=1
      print("POCKET ",JSON.stringify([variant,team,mirror,concept,shell,pressure,wind,g.elapsed,chip,min_gap,g.state,g.result,free]))
 for team in 2:check(opportunities[team]>0 and opportunities[team]<24,"open and protected pockets")
 for team in 2:check(varied[team]>0 and varied[team]<96,"sacks and releases across seeded fronts")
 print("Failures ",errors)
 quit(errors)
