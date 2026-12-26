extends "keys.gd"
# At reduced tempo, a physics callback need not advance football.
# All input must be applied on the first complete step (at most 2 callbacks).
func step_input():
 var prior=g.sim_tick
 ticks(1)
 if prior==g.sim_tick:ticks(1)
 check(g.sim_tick==prior+1,"one simulation tick")

func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 await process_frame
 for team in 2:
  for speed in 3:
   g.speed_index=speed
   g.user=team
   g.reset_series(team)
   g.play=0
   g.set_play(true)
   tap(KEY_SPACE)
   for t in 100:
    if g.state=="live":break
    ticks(1)
   var p=g.players[g.qb]
   var initial=p.position
   key(KEY_W)
   step_input()
   check(p.position.z<initial.z,"first tick movement")
   key(KEY_SHIFT)
   ticks(7)
   var first=p.v.z
   key(KEY_W,false)
   key(KEY_S)
   step_input()
   check(p.v.z>first,"cut deceleration")
   key(KEY_S,false)
   key(KEY_SHIFT,false)
   tap(KEY_2)
   step_input()
   check(p.act=="Quick Pass","first tick throw")
   var release=1
   while g.state=="live" and release<70:
    ticks(1)
    release+=1
   print("Release ticks ",team," ",speed," ",release)
   check(g.state=="air","ball in flight")
   g.reset_series(team)
   g.play=3
   g.set_play(true)
   tap(KEY_SPACE)
   for k in 140:
    if g.state=="air":break
    ticks(1)
   tap(KEY_Q)
   for k in 40:
    ticks(1)
    if g.state=="live":break
   step_input()
   check(g.players[g.O[3]].act=="Spin Move","buffered spin")
   g.user=1-team
   g.reset_series(team)
   tap(KEY_SPACE)
   var old=g.control
   tap(KEY_TAB)
   check(g.control!=old,"instant switch")
   for k in 120:
    if g.state=="live":break
    ticks(1)
   tap(KEY_F)
   step_input()
   check(g.engage.reaching.has(g.control),"first tick reach")
 print("Failures ",errors)
 quit(errors)
