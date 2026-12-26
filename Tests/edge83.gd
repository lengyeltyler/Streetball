extends "keys.gd"
func run():
 g=load("res://Opening.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.rng.seed=81
 await process_frame
 check(g.lobby,"title")
 for team in 2:
  for slot in 5:
   check(g.players[team*5+slot].visible,"portrait "+str(team*5+slot))
   tap(KEY_C)
   tap(KEY_DOWN)
  tap(KEY_RIGHT)
 tap(KEY_SPACE)
 check(not g.lobby and g.state=="set","start")
 for team in 2:
  g.user=team
  g.score=[0,0]
  g.drive=team
  for slot in 4:
   g.new_drive()
   g.play=0
   g.set_play(true)
   tap(KEY_SPACE)
   ticks(59)
   tap(KEY_1+(slot+1)%4)
   tap(KEY_1+slot)
   step_input()
   if slot==3 and g.blocked.has(g.O[4]):
    check(g.queued==3 and g.pass_to<0,"no pass to engaged blocker")
    while g.blocked.has(g.O[4]) and g.state=="live":ticks(1)
    tap(KEY_4)
    step_input()
   check(g.pass_to==g.O[slot+1],"last key target %d team %d"%[slot,team])
   g.players[g.qb].position.x=g.line+g.dir*.12
   step_input()
   check(g.pass_to<0 and g.committed,"no throw across line")
  for k in [KEY_F,KEY_SPACE,KEY_Q,KEY_E]:
   g.new_drive()
   tap(KEY_SPACE)
   ticks(47)
   tap(k)
   step_input()
   check(g.players[g.qb].act in ["Spin Move","Stiff Arm","Goal Line Reach","Hurdle"],"move "+str(k))
  g.new_drive()
  g.state="live"
  g.held=g.qb
  g.players[g.qb].position.x=-(g.Grid.MID+1)*g.Grid.Y*g.dir
  g.stop_run("OUT")
  check(g.score[1-team]==2 and g.turnover,"safety")
  g.score=[0,0]
  g.drive=team+6
  g.new_drive()
  tap(KEY_K)
  check(not g.kick.active and g.down==4,"conversion only")
  g.held=g.qb
  g.whistle("TOUCHDOWN   +6",(g.Grid.MID+1)*g.Grid.Y*g.dir,false,6)
  check(g.score[team]==2 and g.turnover,"conversion")
  g.score=[0,0]
  g.drive=team
  g.new_drive()
  g.kick.select(g)
  g.kick.power=.8
  var normal=g.kick.drift()
  g.kick.power=1.
  check(g.kick.drift()>normal,"power tradeoff")
  var blocks=0
  for tick in range(4,35,2):
   g.new_drive()
   g.user=1-team
   g.line=(g.Grid.GOAL-15*g.Grid.Y)*g.dir
   g.set_play(true)
   g.kick.select(g)
   g.kick.power=1.
   g.kick.aim=0.
   g.kick.begin(g)
   for frame in 550:
    if g.kick.phase=="strike" and g.kick.time>tick*.013:tap(KEY_F)
    ticks(1)
    if g.state=="dead":break
   if g.result=="BLOCKED":blocks+=1
  print("Full power blocks ",team," ",blocks,"/16")
  check(blocks>0 and blocks<16,"timing matters")
 g.reset_series()
 tap(KEY_ESCAPE)
 tap(KEY_H)
 check(g.lobby,"home")
 g.queue_free()
 await process_frame
 g=load("res://Practice.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 await process_frame
 for j in 7:
  tap(KEY_1+j)
  ticks(10)
  check(g.mode==j,"practice "+str(j+1))
 print("Failures ",errors)
 quit(errors)
