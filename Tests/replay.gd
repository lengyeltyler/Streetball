extends "keys.gd"
func run():
 var dest=OS.get_cmdline_user_args()[-1]
 root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
 root.content_scale_size=Vector2i(1280,720)
 g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 g.speed_index=2
 var frame=0
 for config in [[0,0,2],[1,0,3],[0,3,1],[1,2,0],[0,1,1],[1,3,3]]:
  g.paired_seed=47001+config[1]*4+config[2]
  g.reset_series(config[0])
  g.close_view=true
  g.play=config[1]
  g.call=config[2]
  g.flank=1
  g.set_play(true)
  g.snap()
  for i in 540:
   ticks(1)
   if i%2==0:
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    if img.save_jpg(dest+"/%05d.jpg"%frame,.96)!=OK:quit(2);return
    frame+=1
   if g.state=="dead" and g.dead>1.05:break
  print("SHOT ",config," ",frame," ",g.result," ",g.coverage.decision)
 quit()
