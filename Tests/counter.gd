extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 await process_frame
 var args=OS.get_cmdline_user_args()
 var film=args.has("film")
 var n=0
 for team in ([1] if film else [0,1]):
  for play in ([2] if film else [0,1,2,3]):
   for shell in ([1] if film else [0,1,2,3]):
    g.user=team
    g.reset_series(team)
    for step in 4:
     g.rng.seed=1996+shell*100+team*10
     g.drive=0
     g.incoming=null
     g.new_drive()
     g.call=shell
     g.flank=1
     g.play=play
     g.set_play(true)
     var shade=g.scout.shade
     if step>=2 and play!=3:check(shade>.3,"observed repeat")
     if step<2 or play==3:check(shade==0.,"no early shade")
     var slot=3 if step==3 or play==3 else 1
     if film:
      for before in 25:
       ticks(1)
       await save(args[-1],n)
       n+=1
     tap(KEY_SPACE)
     var sent=false
     for k in 1200:
      if not sent and g.state=="live" and g.elapsed>(.45 if shell==3 else .75) and play!=3:
       tap(KEY_1+slot-1)
       sent=true
      if g.state=="live" and g.held!=g.qb:
       key(KEY_A if team else KEY_D)
       key(KEY_SHIFT)
      ticks(1)
      if film and k%2==0:
       await save(args[-1],n)
       n+=1
      if g.state=="dead" and (not film or g.dead>.78):break
     key(KEY_A,false)
     key(KEY_D,false)
     key(KEY_SHIFT,false)
     check(g.state=="dead","play finished")
     if team==1 and shell==1 and play==2 and step==3:
      check(not g.result.begins_with("TOUCHDOWN"),"8.5 bait and switch contained")
     print("PROBE ",JSON.stringify([team,play,shell,step,slot,shade,g.gain/g.Grid.Y,g.result,g.coverage.decision,n]))
 print("Failures ",errors)
 quit(errors)
func save(dir,n):
 await RenderingServer.frame_post_draw
 var pic=root.get_texture().get_image()
 pic.resize(1280,720)
 if pic.save_jpg(dir+"/%04d.jpg"%n,.96)!=OK:quit(2)
