extends "keys.gd"
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 await process_frame
 var cases=["outside","short","alternate","deep","sweep","instant","scramble","sideline","spin"]
 for team in 2:
  g.user=team
  g.speed_index=2
  for kind in cases:
   var launches=0
   var max_depth=0.
   for shell in 4:
    g.paired_seed=35000+shell
    g.reset_series(team)
    var scores=0
    var total=0.
    for rep in 4:
     g.drive=0
     g.incoming=null
     g.new_drive()
     g.call=shell
     g.flank=1
     g.play=3 if kind in ["sweep","spin"] else (2 if kind in ["short","alternate"] else 0)
     g.set_play(true)
     tap(KEY_SPACE)
     var fired=false
     var released=false
     var slot=3 if kind=="short" or (kind=="alternate" and rep%2==1) else 1
     var delay=.84 if kind=="deep" else (.32 if kind=="short" else .68)
     if kind=="instant":
      tap(KEY_1)
      fired=true
     for k in 900:
      if g.state=="air" and g.play!=3 and not released:
       released=true
       launches+=1
       max_depth=maxf(max_depth,(g.landing.x-g.line)*g.dir/g.Grid.Y)
       if kind=="deep":check(g.release_kind==2,"actual lob")
      if g.state=="dead":break
      if g.state=="live" and not g.returning:
       if g.held==g.qb and kind!="scramble" and g.play!=3 and not fired and g.elapsed>=delay:
        if kind=="deep":key(KEY_L)
        tap(KEY_1+slot-1)
        key(KEY_L,false)
        fired=true
       if g.held!=g.qb or kind=="scramble":
        key(KEY_A if team else KEY_D)
        key(KEY_SHIFT)
        if kind=="sideline":key(KEY_W)
        if kind=="spin" and k%8==0:tap(KEY_Q)
      ticks(1)
     for button in [KEY_A,KEY_D,KEY_SHIFT,KEY_W]:key(button,false)
     if g.state!="dead" or not g.ball.position.is_finite():quit(2);return
     if g.result.begins_with("TOUCHDOWN"):scores+=1
     total+=g.gain/g.Grid.Y if not g.returning else 0.
    print("ATTACK ",JSON.stringify([team,kind,shell,scores,total/4.]))
    check(scores<4,"four consecutive touchdowns "+str([team,kind,shell]))
   if kind=="deep":
    print("LOB ",team," ",launches," depth ",max_depth)
    check(launches>0 and max_depth>=10.,"deep attack exercised downfield air ball")
 print("Failures ",errors)
 quit(errors)
