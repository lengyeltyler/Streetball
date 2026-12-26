extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://Series.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.sounds.sound_on=false
 g.auto=true
 var attempts=0
 var redirects=0
 for side in 2:
  for play in 4:
   var yards=[0.,0.]
   for flank in [-1,1]:
    for call in 4:
     g.reset_series(side)
     var read=-1
     for rep in 2:
      g.rng.seed=1009+call+7*side+13*play+21*flank
      g.drive=side
      g.new_drive()
      g.flank=flank
      g.play=play
      g.call=call
      g.last[side]=play if rep else -1
      g.last_target[side]=read
      g.set_play(true)
      g.snap()
      var picked=-1
      for k in 3000:
       g._physics_process(1./60.)
       if g.state=="air" and picked<0:picked=g.O.find(g.pass_to)
       if g.state=="dead":break
      if g.state!="dead" or not is_finite(g.gain) or g.repeat!=bool(rep):
       print("FAIL repeat")
       quit(1)
       return
      if rep==0:read=picked
      elif play!=3 and read>=0:
       attempts+=1
       if picked!=read:redirects+=1
      yards[rep]+=g.gain/g.Grid.Y/8.
   print(side," ",g.PLAYS[play]," first / repeat ",yards)
 print("Changed read or went without a pass ",redirects,"/",attempts)
 quit()
