extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func check(ok,s):
 print("PASS " if ok else "FAIL ",s)
 if not ok:errors+=1
func key(k,down=true):
 var e=InputEventKey.new()
 e.keycode=k
 e.physical_keycode=k
 e.pressed=down
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func tap(k):
 key(k)
 key(k,false)
func ticks(n):
 for t in n:g._physics_process(1./60.)
func run():
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.rng.seed=99
 await process_frame
 tap(KEY_TAB)
 check(g.user==1,"choose Schoolyard")
 tap(KEY_RIGHT)
 check(g.call>=0,"defense dial")
 tap(KEY_SPACE)
 ticks(45)
 var old=g.control
 tap(KEY_TAB)
 check(g.control!=old and g.control in g.D,"pursuit switch")
 tap(KEY_E)
 print("Dive pressed by ",g.control," ",g.action," ",g.players[g.control].act," ",g.blocked)
 ticks(2)
 print("Dive advanced ",g.players[g.control].act," ",g.blocked)
 check(g.players[g.control].act=="Diving Tackle","dive")
 ticks(360)
 check(g.state=="dead","end CPU drive play")
 tap(KEY_SPACE)
 check(g.state=="set","advance down")
 g.user=0
 g.reset_series()
 g.play=0
 g.make_routes()
 tap(KEY_C)
 tap(KEY_RIGHT)
 check(g.show_card==3,"roster cards")
 tap(KEY_C)
 tap(KEY_ESCAPE)
 var at=g.clock
 ticks(30)
 check(g.clock==at,"pause")
 tap(KEY_ESCAPE)
 tap(KEY_RIGHT)
 check(g.play==1,"change route")
 tap(KEY_SPACE)
 ticks(39)
 check(g.state=="live" and g.held==2,"live snap to Benny")
 key(KEY_A)
 ticks(11)
 key(KEY_A,false)
 check(g.players[2].v.x<0,"back up using A")
 tap(KEY_1)
 ticks(20)
 check(g.state=="air" and g.pass_to==0,"throw to Marcus")
 check(g.display_control()==0 and g.players[0].ring.visible and not g.players[2].ring.visible,"receiver highlighted in flight")
 for i in 100:
  if g.state!="air":break
  ticks(1)
 check(g.control==0 or (g.state=="dead" and ((g.turnover and g.held in g.D) or g.result.begins_with("BROKEN UP"))),"contested ball correctly awarded")
 g.play=0
 g.set_play()
 g.call=1
 g.set_play(true)
 tap(KEY_SPACE)
 ticks(55)
 tap(KEY_2)
 ticks(20)
 for i in 100:
  if g.state!="air":break
  ticks(1)
 check(g.control==1 and g.held==1,"transfer to Sarah on open pass")
 print("Result ",g.state," ",g.result)
 g.play=3
 g.set_play()
 tap(KEY_SPACE)
 key(KEY_D)
 key(KEY_SHIFT)
 ticks(85)
 check(g.held==3 and g.control==3,"sweep handoff Tommy")
 tap(KEY_Q)
 ticks(1)
 check(g.players[3].act=="Spin Move","spin after handoff")
 ticks(40)
 key(KEY_SHIFT,false)
 key(KEY_D,false)
 tap(KEY_V)
 check(g.auto,"spectate mode")
 for i in 18000:
  if g.state=="final":break
  ticks(1)
 check(g.state=="final","complete series "+str(g.score))
 tap(KEY_R)
 check(g.state=="set" and g.score==[0,0],"rematch")
 print("Failures ",errors)
 quit(errors)

# At reduced tempo, a physics callback need not advance football.
# All input must be applied on the first complete step (at most 2 callbacks).
func step_input():
 var prior=g.sim_tick
 ticks(1)
 if prior==g.sim_tick:ticks(1)
 check(g.sim_tick==prior+1,"one simulation tick")
