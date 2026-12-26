extends Node
var fx={}
var sound_on=true:
 set(value):
  sound_on=value
  if not value:
   for player in fx.values():player.stop()
var dice=RandomNumberGenerator.new()
var foot=0.
var birds=4.
func _ready():
 var gen=RandomNumberGenerator.new()
 gen.seed=35
 for spec in [["step",.095,128,.49],["block",.18,133,.39],["select",.066,680,.12],["kick",.27,130,.28],["score",1.44,210,.85],["bird",.52,2870,.12],["pass",.19,390,.84],["catch",.13,164,.32],["hit",.28,92,.48],["end",.32,1710,.02],["cut",.1,105,.82]]:
  var stream=AudioStreamWAV.new()
  stream.mix_rate=22050
  stream.format=AudioStreamWAV.FORMAT_16_BITS
  var frames=int(spec[1]*22050)
  var bytes=PackedByteArray()
  bytes.resize(frames*2)
  var hiss=0.
  for i in frames:
   var t=float(i)/frames
   var phase=TAU*spec[2]*spec[1]*t*(1.0-.27*t)
   var wave=lerpf(sin(phase),gen.randf_range(-1,1),spec[3])
   var env=pow(1-t,3)*minf(t*50,1)
   if spec[0]=="end":
    wave=.28*sin(TAU*spec[2]*spec[1]*t+sin(t*39)*1.6)
    env=sin(PI*t)
   hiss=lerpf(hiss,gen.randf_range(-1.,1.),.21)
   if spec[0]=="score":
    wave=1.21*hiss+.08*sin(phase*2.+sin(t*55))+.054*sin(phase*3.52)
    env=pow(1.-t,1.5)*smoothstep(0.,.11,t)
   if spec[0]=="bird":
    wave=.14*sin(phase+22.*sin(t*14.))
    env=pow(maxf(0.,sin(t*PI*5.)),2.)*(1.-t)
   if spec[0]=="pass":
    env=sin(PI*t)
    wave=hiss*1.34
   bytes.encode_s16(i*2,int(19000*env*wave))
  stream.data=bytes
  var n=AudioStreamPlayer2D.new()
  n.stream=stream
  n.max_distance=1700.
  n.volume_db=4.+{"step":-19,"bird":-23,"score":-7,"block":-13,"end":-15,"select":-17}.get(spec[0],-9)
  add_child(n)
  fx[spec[0]]=n
var audio_us=0
func cue(id,x=0.):
 if not sound_on:return
 var t=Time.get_ticks_usec()
 var player=fx[id]
 player.position=Vector2(640.+clampf(x*44.,-570.,570.),360.)
 player.pitch_scale=dice.randf_range(.91,1.09)
 player.play()
 audio_us+=Time.get_ticks_usec()-t
func step(p,dt,center):
 foot+=dt*p.v.length()
 if foot>=1.38 and p.act=="":
  foot=0.
  cue("step",p.position.x-center)
func _process(dt):
 birds-=dt
 if birds<0:
  birds=dice.randf_range(13.,29.)
  cue("bird",dice.randf_range(-11.,11.))
