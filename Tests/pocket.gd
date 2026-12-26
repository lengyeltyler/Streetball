extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 var original=[]
 for p in g.players:original.append(p.stats)
 for variant in ["base","passer","center","defense","equal","qb_stats","rush"]:
  for team in 2:
   for mirror in [-1,1]:
    for concept in 3:
     for shell in 4:
      g.orientation=mirror
      g.speed_index=2
      g.paired_seed=47001+concept*4+shell
      g.reset_series(team)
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
      if variant=="defense":
       g.D=g.DEF[team].duplicate()
       g.O=g.OFF[1-team].duplicate()
       g.qb=g.O[0]
       g.O[0]=g.OFF[team][0]
       g.D[g.D.find(g.O[0])]=g.qb
       g.qb=g.O[0]
      for p in g.players:p.stats=original[0 if variant=="equal" else p.num]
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
      for k in 400:
       ticks(1)
       if g.state=="snap":continue
       if g.blocked.has(g.O[4]):chip+=1./60.
       if g.pass_to>=0 and wind<0.:wind=g.elapsed
       var gap=g.space(g.players[g.qb].position)
       min_gap=minf(min_gap,gap)
       if gap<2. and pressure<0.:
        pressure=g.elapsed
        free=not g.spent.has(g.D[3]) and shell==3 or not g.spent.has(g.D[4])
       if g.state in ["air","dead"] or g.committed:break
      print("POCKET ",JSON.stringify([variant,team,mirror,concept,shell,pressure,wind,g.elapsed,chip,min_gap,g.state,g.result,free]))
 quit()
