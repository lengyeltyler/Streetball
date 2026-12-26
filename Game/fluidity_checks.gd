extends SceneTree
# Fixed 60 Hz second differences in mm per tick squared. This catches
# one-frame discontinuities even when the planted shoe itself stays still.
# Each column is RMS / peak @ tick. The socket is unused in sprint.
func _initialize():call_deferred("run")
func run():
 var g=load("res://Practice.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 var a=g.players[0]
 var bad=0
 for trial in ["carry","sprint","reverse","cut","jog","Hurdle","Spin Move","Stiff Arm","Goal Line Reach","shuttle"]:
  a.reset_to(Vector3.ZERO,Vector3.RIGHT)
  var carry=trial!="sprint"
  a.advance_motion(0,Vector3.ZERO,false,Vector3.ZERO,carry,false,1.)
  var old={}
  var vel={}
  var peaks={}
  var sums={}
  var ticks={}
  for j in 210:
   var dir=Vector3.RIGHT if j>=10 and j<155 else Vector3.ZERO
   if j>=65 and j<155:
    if trial=="reverse":dir=Vector3.LEFT
    if trial=="cut":dir=Vector3.BACK
    if trial=="shuttle":dir=[Vector3.LEFT,Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK][int((j-65)/12)%4]
   if j==60 and trial in a.moves:a.start(trial)
   a.advance_motion(1./60.,dir,trial!="jog",Vector3.ZERO,carry,false,1.)
   for key in ["Head","Hips","Hand.R","Football","Foot.L","Foot.R"]:
    var pos=a.bone(key) if key!="Football" else a.socket()
    if not pos.is_finite():bad+=1
    var v=pos-old.get(key,pos)
    var change=(v-vel.get(key,v)).length()*1000
    sums[key]=sums.get(key,0.)+change*change
    if change>peaks.get(key,-1.):
     peaks[key]=change
     ticks[key]=j
    old[key]=pos
    vel[key]=v
  var line=trial
  for key in peaks:line+=" %s %.1f/%.1f@%d"%[key,sqrt(sums[key]/208),peaks[key],ticks[key]]
  print(line)
  if trial in ["carry","sprint","reverse","cut","jog","shuttle"]:
   if peaks.Hips>20 or peaks.Head>50 or peaks["Foot.L"]>125 or peaks["Foot.R"]>125:bad+=1
  if trial in ["Goal Line Reach","Stiff Arm"] and peaks.Football>120:bad+=1
  if trial=="Spin Move" and peaks.Hips>25:bad+=1
  if a.v.length()>.01 or a.act!="":bad+=1
 print("Fluidity failures ",bad)
 quit(bad)
