extends "keys.gd"
# Exercise learned coverage through multiple sets of downs, using public keys.
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 await process_frame
 var args=OS.get_cmdline_user_args()
 var sets=int(args[0]) if args.size() else 1
 var drives=int(args[1]) if args.size()>1 else 3
 var uneven=args.has("vary")
 for side in 2:
  g.user=side
  tendency(side)
  g.speed_index=1 if uneven else 2
  var count=0
  var scores=0
  var thrown=0
  var catches=0
  for j in sets:
   var seed=55000+1000*(j/3)+j%3
   g.orientation=-1 if uneven and j%2 else 1
   g.rng.seed=seed
   g.reset_series(side)
   for drive in drives:
    if drive>0:
     g.drive=0
     g.incoming=null
     g.new_drive()
    var stops=false
    for snap in 40:
     g.play=1+side
     g.flank=1
     g.set_play(true)
     var shell=g.call
     var need=absf(g.line-g.goal)/g.Grid.Y
     var delay=(float(args[2]) if args.size()>2 else .9) if not uneven else [.77,.96,.83,1.01,.89][(j+drive+snap)%5]
     tap(KEY_SPACE)
     var fired=false
     var moved=false
     var release=-1.
     var space=-1.
     var open=-1.
     for k in 1500:
      if g.state=="dead":break
      if g.state=="live" and g.held==g.qb and not g.returning and not fired and g.elapsed>=delay:
       tap(KEY_4 if side==0 else KEY_1)
       fired=true
      if g.state=="air" and release<0.:
       release=g.elapsed
       space=g.space(g.players[g.pass_to].position)
       thrown+=1
      if g.state=="live" and g.held!=g.qb and not g.returning and not moved:
       open=g.space(g.players[g.held].position)
       key(KEY_D if g.dir==1 else KEY_A)
       key(KEY_SHIFT)
       moved=true
      ticks(1)
     for b in [KEY_A,KEY_D,KEY_SHIFT]:key(b,false)
     if g.state!="dead":quit(2);return
     if g.coverage.decision=="catch":catches+=1
     count+=1
     print("SNAP ",JSON.stringify([side,seed,drive,snap,shell,need,g.scout.shade,release,space,open,g.gain/g.Grid.Y,g.result]))
     if g.turnover:
      if g.result.begins_with("TOUCHDOWN"):scores+=1
      stops=true
      break
     g.next()
    if not stops:quit(3);return
  print("DRIVES ",JSON.stringify([side,sets*drives,scores,count,thrown,catches]))
  check(thrown>0 and scores<sets*drives,"defense can stop repeated drive "+str(side))
 print("Failures ",errors)
 quit(errors)

func tendency(team):
 # First teach the defense using completed observations, then show
 # disappearing evidence and a fast answer to the extra rush.
 g.scout.reset()
 for attempt in 2:
  g.scout.align(team)
  g.scout.see(4,3.,0.,false,false,false,1.15)
 g.scout.align(team)
 check(g.scout.pressure_answer(),"learn slow repeat")
 for empty in 4:
  g.scout.see(0,0.,0.,false,false,false)
  g.scout.align(team)
 check(not g.scout.pressure_answer(),"pressure call expires without fresh evidence")
 for attempt in 2:
  g.scout.see(4,3.,0.,false,false,false,1.15)
  g.scout.align(team)
 g.scout.see(4,3.,0.,false,false,false,.55)
 g.scout.align(team)
 check(not g.scout.pressure_answer(),"hot throw invalidates rush read")
