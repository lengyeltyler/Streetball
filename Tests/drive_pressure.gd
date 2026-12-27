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
 var variants=args.has("variants")
 if sets<1 or drives<1:
  quit(2)
  return
 for strategy in (5 if variants else 2):
  var side=[0,1,0,1,1][strategy]
  var play=[1,2,2,0,2][strategy]
  var slot=[4,1,2,1,1][strategy]
  var label=["center","outside","quick-hook","quick-post","alternate"][strategy]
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
     g.play=play
     g.flank=1
     g.set_play(true)
     var shell=g.call
     var need=absf(g.line-g.goal)/g.Grid.Y
     var delay=.60 if strategy in [2,3] else .90
     if uneven:delay=[.77,.96,.83,1.01,.89][(j+drive+snap)%5]
     elif args.size()>2 and args[2].is_valid_float():delay=float(args[2])
     var target=3 if strategy==4 and snap%2 else slot
     tap(KEY_SPACE)
     var fired=false
     var moved=false
     var release=-1.
     var space=-1.
     var open=-1.
     for k in 1500:
      if g.state=="dead":break
      if g.state=="live" and g.held==g.qb and not g.returning and not fired and g.elapsed>=delay:
       tap(KEY_1+target-1)
       fired=true
      if g.state=="air" and release<0.:
       if g.pass_to!=g.O[target]:
        print("FAIL wrong receiver")
        quit(2)
        return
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
  print("DRIVES ",JSON.stringify([side,sets*drives,scores,count,thrown,catches,label]))
  check(thrown>0,"real release "+label)
  if args.is_empty():
   # Seed 55000. Replay all three drives, including the response after
   # the initial score. One lucky stop cannot clear this fixture.
   check(drives-scores>=2,"two verified stops "+label)
  if sets*drives>=3 and scores*4>=sets*drives*3:
   print("REVIEW repeat TDs ",label," ",scores,"/",sets*drives)
  if thrown>=10 and catches==thrown:
   print("REVIEW every throw caught ",label," ",catches)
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
