extends "keys.gd"
func run():
 g=load("res://Opening.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.rng.seed=8425
 await process_frame
 tap(KEY_SPACE)
 for team in 2:
  if g.user!=team:tap(KEY_TAB)
  var plays=0
  var age=0
  var selected=0
  var last=""
  var pressed=[]
  for step in 54000:
   if g.state=="final":break
   if g.state!=last:
    last=g.state
    age=0
   age+=1
   var held=[]
   if g.state=="set":
    if age==1:
     plays+=1
     selected=plays%7
     var desired=[0,3,2,1,0,3,1][selected] if g.user==g.side else [3,1,2,0][plays%4]
     if not g.kick.active:
      for k in 4:
       if (g.play if g.user==g.side else g.call)==desired:break
       tap(KEY_RIGHT)
      if plays%2:tap(KEY_M)
      tap(KEY_SPACE)
     elif g.kick.coach:tap(KEY_SPACE)
   elif g.state=="dead" and g.dead>.76:tap(KEY_SPACE)
   elif g.state=="live":
    if g.user==g.side:
     if g.held==g.qb and g.play!=3 and selected!=4:
      if age==[54,48,30,60,50,40,35][selected]:tap([KEY_1,KEY_3,KEY_4,KEY_2,KEY_1,KEY_2,KEY_1][selected])
     else:
      held=[KEY_SHIFT,KEY_D if g.dir==1 else KEY_A]
      if age<50:held.append(KEY_W if plays%2 else KEY_S)
      if age==48:tap([KEY_Q,KEY_F,KEY_SPACE,KEY_E][plays%4])
    else:
     if age==4:tap(KEY_TAB)
     var delta=g.players[g.held].position-g.players[g.control].position
     held=[KEY_SHIFT]
     if absf(delta.x)>.24:held.append(KEY_D if delta.x>0 else KEY_A)
     if absf(delta.z)>.24:held.append(KEY_S if delta.z>0 else KEY_W)
     if delta.length()<1. and age%5==0:tap(KEY_E if plays%3==0 else KEY_F)
   elif g.state=="air" and g.user!=g.side:
    if age==2:tap(KEY_TAB)
    if age==12:tap(KEY_F)
   for k in pressed:
    if k not in held:key(k,false)
   for k in held:
    if k not in pressed:key(k)
   pressed=held
   ticks(1)
  for k in pressed:key(k,false)
  check(g.user==team and g.state=="final" and not g.auto,"keyboard game "+str(team)+" "+str(g.score)+" calls "+str(plays)+" "+g.state)
  if g.state!="final":break
  tap(KEY_R)
 print("Failures ",errors)
 quit(errors)
