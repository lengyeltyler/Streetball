extends RefCounted
# Interactive inspection of the 51 authored clips, separate from the
# seven live motion takes and the game simulation.
var index=0
var view=0
var clock=0.
var paused=false
var move
var duration=0.
var actor
var original_slow=false

func enter(g):
 original_slow=g.slow
 g.slow=false
 g.help=false
 g.reset()
 actor=g.players[0]
 actor.reset_to(Vector3.ZERO,Vector3.BACK)
 actor.ring.hide()
 actor.tag.hide()
 g.players[1].hide()
 g.stripe.hide()
 select_clip(g,0)

func select_clip(g,i):
 index=posmod(i,g.book.moves.size())
 move=g.book.moves[index]
 duration=actor.ap.get_animation(move.name).length
 actor.ap.speed_scale=1.
 actor.ap.play(move.name,0.)
 clock=0.
 paint(g)

func key(g,k):
 match k:
  KEY_RIGHT,KEY_LEFT:select_clip(g,index+(1 if k==KEY_RIGHT else -1))
  KEY_SPACE:paused=not paused
  KEY_T:g.slow=not g.slow
  KEY_V:view=(view+1)%3
  KEY_R:clock=0.
  KEY_PERIOD,KEY_COMMA:
   paused=true
   clock=clampf(clock+(1./60. if k==KEY_PERIOD else -1./60.),0.,duration)
 paint(g)

func tick(g,dt):
 if paused:return
 clock+=dt*(.38 if g.slow else 1.)
 if clock>duration+(.0 if move.loop else .36):clock=0.
 paint(g)

func paint(g):
 var t=minf(duration-.00001,clock)
 actor.ap.seek(t,true)
 actor.expression(0.,move.name,t,true)
 var b=actor.bone("Football")
 g.ball.visible=b.length()>.015
 g.shadow.visible=g.ball.visible
 g.ball.position=b
 g.ball.rotation=Vector3(PI*.5,0.,0.)
 g.shadow.position=g.flat(b)+Vector3.UP*.022
 var aim=Vector3.UP*.87
 var offset=Vector3(-1.36,.61,3.74)
 if view==1:offset=Vector3(3.94,.68,.12)
 if view==2:
  aim=actor.bone("Head")+Vector3.UP*.12
  offset=Vector3(0,.13,1.48)
 g.cam.position=aim+offset
 g.cam.look_at(aim)
 g.hud.paint(g)

func leave(g):
 g.slow=original_slow
 g.reset()
 g.render_state(0)
