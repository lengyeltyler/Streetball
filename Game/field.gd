extends Node3D

const Grid=preload("res://grid.gd")
const Y=Grid.Y
const LINE=Y/9. # Four inches.
var materials={}
var rng=RandomNumberGenerator.new()
func piece(mesh,pos,c):
 var n=MeshInstance3D.new()
 if not materials.has(c):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.86
  materials[c]=m
 n.mesh=mesh
 n.material_override=materials[c]
 n.position=pos
 add_child(n)
 return n

func box(pos,size,c):
 var mesh=BoxMesh.new()
 mesh.size=size
 return piece(mesh,pos,c)

func round_shape(pos,r,h,c,top=1.0):
 var mesh=CylinderMesh.new()
 mesh.top_radius=r*top
 mesh.bottom_radius=r
 mesh.height=h
 mesh.radial_segments=10
 return piece(mesh,pos,c)

func lettering(words,pos,scale_px,c):
 var t=Label3D.new()
 t.text=words
 t.font_size=96
 t.pixel_size=scale_px
 t.modulate=Color(c)
 t.position=pos
 t.rotation.x=-PI/2
 t.outline_size=0
 add_child(t)
 return t

func branch(a,b,r):
 var rod=round_shape((a+b)*.5,r,a.distance_to(b),"704331",.55)
 rod.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

func leaves(pos,size,c):
 var shell=SphereMesh.new()
 shell.radius=1.
 shell.height=2.
 shell.radial_segments=7
 shell.rings=3
 var m=piece(shell,pos,c)
 m.scale=size
 m.rotation=Vector3(rng.randf_range(-.36,.36),rng.randf()*TAU,rng.randf_range(-.38,.38))

func tree(x,z):
 var h=rng.randf_range(3.5,5.4)
 var foot=Vector3(x,0,z)
 var fork=foot+Vector3(rng.randf_range(-.25,.25),h*.43,0)
 var pal=[["344c35","476432","668336","879938"],["354e39","43603a","63823e","94a845"],["604327","95502a","b96829","dc9333"]][rng.randi_range(0,7)%3 if rng.randf()<.22 else rng.randi_range(0,1)]
 branch(foot,fork,.185)
 for j in 6:
  var u=j*2.4
  var reach=(1.-j*.132)*h*.32
  var top=foot+Vector3(cos(u)*reach,h*(.67+j*.074),sin(u)*reach)
  var elbow=fork.lerp(top,.53)+Vector3(.2*cos(u),-.18,.17*sin(u))
  branch(fork,elbow,.104)
  branch(elbow,top,.067)
  var r=h*rng.randf_range(.206,.294)
  leaves(top,Vector3(r,r*.81,r*.94),pal[0 if j<2 else 1])
  for k in 3:
   var off=Vector3(cos(u+k*2.1),.62+rng.randf()*.46,sin(u+k*2.1))*r*.54
   leaves(top+off,Vector3(r*.68,r*.61,r*.76),pal[clampi(1+k%2+j/3,1,3)])

func stoop(x,z,h,i):
 for s in [-1,1]:
  var edge=box(Vector3(x+s*1.36,h+.47,z+2.32),Vector3(3.14,.12,.09),"fff0cb")
  edge.rotation.z=-s*.43
  for j in range(1+i%2):
   var w=Vector3(x+1.48*s,1.55+j*1.8,z+2.18)
   box(w,Vector3(.066,1.08,.048),"ffecc3")
   box(w-Vector3(0,.63,0),Vector3(1.38,.086,.22),"fff3cd")
   for k in [-1,1]:box(w+Vector3(.69*k,0,-.09),Vector3(.18,1.2,.12),"3e5656")
  box(Vector3(x+s*.64,1.21,z+2.58),Vector3(.088,2.4,.092),"f6deb5")
  for k in 3:
   leaves(Vector3(x+s*(.99+k*.54),.33,z+2.37),Vector3(.47,.41+rng.randf()*.31,.51),"57713a" if k%2 else "3e633f")
 for j in 11:
  box(Vector3(x,h+.05+j*.1,z),Vector3(4.95-j*.45,.115,4.09),"e1bf92")
 box(Vector3(x,2.36,z+2.36),Vector3(1.69,.13,1.05),"5f5051").rotation.x=.16
 box(Vector3(x,1.49,z+2.15),Vector3(.61,.51,.05),"76969a")
 box(Vector3(x+.32,.96,z+2.19),Vector3(.064,.075,.07),"f5bc43")
 box(Vector3(x,.02,z+3),Vector3(1.35,.05,1.62),"ceb696")

func sidelines():
 var first=get_child_count()
 box(Vector3(0,.025,-12.98),Vector3(2*street,.09,.93),"cebb9d")
 box(Vector3(0,.015,-8.60),Vector3(2*street,.075,.3),"c2b39a")
 for j in range(-street/2+1,street/2):
  box(Vector3(j*2,.072,-12.98),Vector3(.025,.01,.92),"998d7e")
 for s in [-1,1]:
  for j in 3:
   var base=Vector3(s*(8.2+j*.72),.47,-7.81)
   var color=["263d58","b24436","a37536"][j]
   box(base,Vector3(.46,.19,.27),color)
   box(base+Vector3(0,.09,0),Vector3(.35,.035,.28),"f5dca6")
  var jug=Vector3(s*7.11,.31,-7.84)
  round_shape(jug,.24,.61,"e35f25")
  round_shape(jug+Vector3.UP*.31,.26,.09,"ffe4bf")
  box(jug+Vector3(0,-.14,.25),Vector3(.07,.08,.09),"f9ead1")
  for j in 4:
   var post=Vector3(s*(4.3+j*4.6),.49,-13.33)
   box(post,Vector3(.085,.98,.085),"945f48")
   box(post+Vector3.UP*.49,Vector3(.37,.25,.46),"384e5b")
   box(post+Vector3(.19,.59,.12),Vector3(.036,.21,.06),"cf4638")
 # Move the bench equipment, sidewalk and mailboxes together.
 for i in range(first,get_child_count()):
  get_child(i).position.z-=width-7.
 for j in 245:
  var x=rng.randf_range(-back-1.,back+1.)
  var z=rng.randf_range(-width-1.,width+1.)
  if absf(z)<width+.18 and absf(x)<back+.18:continue
  box(Vector3(x,.016,z),Vector3(.095,.012,.051),["a77236","e2a346","c85532","728334"][j%4]).rotation.y=rng.randf()*PI
 for x in [-back-1.4,back+2.]:
  var foot=Vector3(x,.31,-width-.86)
  round_shape(foot,.14,.64,"bc392b")
  round_shape(foot+Vector3.UP*.31,.174,.094,"d55132",.47)
  box(foot,Vector3(.46,.13,.14),"c44028")

# Bake immobile props into spatial chunks to keep draw calls down. Moving
# equipment created by practice or series is attached after field setup.
func freeze_props():
 var groups={}
 for child in get_children():
  if not child is MeshInstance3D:continue
  # Only local props go into spatial batches. The indexed paint surface
  # spans the entire field and should stay separate for culling.
  if child.mesh is ArrayMesh:continue
  var key=Vector2i(floori(child.position.x/18.),floori(child.position.z/18.))
  if not groups.has(key):
   groups[key]=SurfaceTool.new()
   groups[key].begin(Mesh.PRIMITIVE_TRIANGLES)
  var st=groups[key]
  var arr=child.mesh.surface_get_arrays(0)
  var col=child.material_override.albedo_color.srgb_to_linear()
  var xf=child.transform
  var ix=arr[12]
  var pts=arr[0]
  for i in range(0,ix.size(),3):
   var a=xf*pts[ix[i]]
   var b=xf*pts[ix[i+1]]
   var c=xf*pts[ix[i+2]]
   var normal=(c-a).cross(b-a).normalized()
   if normal.length()<.5:continue
   st.set_color(col)
   st.set_normal(normal)
   st.add_vertex(a)
   st.add_vertex(b)
   st.add_vertex(c)
  remove_child(child)
  child.free()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.roughness=.93
 for key in groups:
  var st=groups[key]
  var n=MeshInstance3D.new()
  n.mesh=st.commit()
  if abs(key.x)>3 or key.y< -2 or key.y>0:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  n.material_override=mat
  add_child(n)

func house(x,z,i):
 var paint=["c97656","edc886","70989d","e6b98b","b0b8a2"][i%5]
 var h=3.0+(i%2)*1.7
 stoop(x,z,h,i)
 box(Vector3(x,h/2,z),Vector3(5,h,4),paint)
 for side in [-1,1]:
  var roof=box(Vector3(x+side*1.36,h+.48,z),Vector3(3.09,.19,4.6),"533f44")
  roof.rotation.z=-side*.43
  for floor_id in range(1+i%2):
   var w=Vector3(x+1.48*side,1.55+floor_id*1.8,z+2.05)
   box(w,Vector3(1.18,1.27,.1),"fff2cb")
   box(w+Vector3(0,0,.06),Vector3(.98,1.08,.04),"385563")
   box(w+Vector3(0,0,.1),Vector3(1,.07,.04),"ffecc3")
 box(Vector3(x,1,z+2.07),Vector3(.94,2,.12),"394c51")
 box(Vector3(x,.13,z+2.35),Vector3(1.6,.26,.82),"a19383")
 box(Vector3(x+1.62,h+.59,z-.6),Vector3(.52,1.7,.57),"934f42")

func _ready():
 rng.seed=2003
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-42,-38,0)
 sun.light_color=Color("ffe4ba")
 sun.light_energy=1.14
 sun.shadow_bias=.075
 sun.shadow_normal_bias=1.55
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=38
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 add_child(sun)
 var env=WorldEnvironment.new()
 var e=Environment.new()
 e.background_mode=Environment.BG_COLOR
 e.background_color=Color("95c6e6")
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("d3e4ff")
 e.ambient_light_energy=.64
 e.fog_enabled=true
 e.fog_light_color=Color("d5e0de")
 e.fog_density=.0021
 env.environment=e
 add_child(env)
 var script=get_parent().get_script()
 var practice=script!=null and script.resource_path=="res://practice.gd"
 if practice:
  width=7.
  back=15.
  street=35
 box(Vector3(0,-.15,0),Vector3(420,.25,320),"738d4f")
 if practice:practice_turf()
 else:game_turf()
 neighborhood(practice)
 if not practice:courtside()
 freeze_props()

var width=Grid.W
var back=Grid.BACK
var street=70

func practice_turf():
 for i in range(10):
  box(Vector3(-11.25+2.5*i,-.05,0),Vector3(2.5,.1,14),["478752","508e54"][i%2])
 for s in [-1,1]:
  box(Vector3(13.75*s,-.05,0),Vector3(2.5,.1,14),"225a52" if s<0 else "315877")
  lettering("M A P L E   S T" if s<0 else "S C H O O L Y A R D",Vector3(13.75*s,.018,0),.011,"fff3bf").rotation.y=-s*PI/2
  box(Vector3(0,.006,7*s),Vector3(30,.012,.085),"fff7cc")
  for x in [-15,15,-12.5,12.5]:
   round_shape(Vector3(x,.16,s*7.09),.108,.32,"ff7235",.44)
  for x in [-10,-7.5,-5,-2.5,0,2.5,5,7.5,10]:
   lettering(str(int(25-2*absf(x))),Vector3(x+.44,.016,s*5.8),.0065,"fff4cd")
  for i in range(-12,13):
   box(Vector3(i,.008,2.55*s),Vector3(.042,.005,.25),"f5edcb")
 for x in [-15,-12.5,-7.5,-2.5,2.5,7.5,12.5,15]:
  box(Vector3(x,.005,0),Vector3(.065,.004,14),"f3ebca")

func neighborhood(practice):
 var blocks=4 if practice else ceili(back/7.)+1
 var road=-width-3.6
 box(Vector3(0,-.05,road),Vector3(2*street+25,.09,3.9),"68616a")
 for x in range(-street,street,3):
  box(Vector3(x,.002,road),Vector3(1.4,.01,.066),"efd882")
 for i in range(-blocks,blocks+1):
  house(i*7,-width-10-rng.randf(),i+blocks)
  tree(i*7+3.45+sin(i*8.15)*.64,-width-6.9-absf(sin(i*2.4))*.56)
 for i in range(-blocks-4,blocks+5):
  var x=i*5.7
  var h=rng.randf_range(2.4,5.7)
  box(Vector3(x,h*.5,-width-18),Vector3(5.8,h,4),"658080")
  leaves(Vector3(x,h,-width-17),Vector3(4.6,2.1,3.6),"567754")
 for s in [-1,1]:
  # Keep taller scenery back from the end line for the kicking camera.
  var rows=4 if practice else 7
  for j in range(-rows,rows+1):
   var z=j*4.35
   if absf(z)<3 or z< -width:continue
   tree(s*(back+(5 if practice else 9)+rng.randf()*2),z)
  for j in range(-rows-2,rows+3):
   var z=j*4.3
   var h=rng.randf_range(3.9,7.8)
   var x=s*(back+rng.randf_range(19.,27.))
   box(Vector3(x,h/2,z),Vector3(5.,h,4.6),["b28e73","7c9992","d8b983"][posmod(j,3)])
   box(Vector3(x,h,z),Vector3(5.21,.35,4.85),"6a5751")
   for level in int(h/2):
    for wing in [-1,1]:
     box(Vector3(x-s*2.52,1.15+2*level,z+wing*1.18),Vector3(.12,1.1,1.19),"3e5561")
   leaves(Vector3(s*(back+17),1.56,z),Vector3(3.1,2.4,3.9),"567540")
  var fence_x=s*(back+(2 if practice else 3.8))
  var extent=ceili(width)+1
  for z in range(-extent,extent+1,2):
   box(Vector3(fence_x,.56,z),Vector3(.092,1.12,.097),"8c6845")
   if absf(z)>width*.48:
    leaves(Vector3(fence_x+.55*s,.41,z),Vector3(.68,.83,.99),"668536")
  for y in [.35,.85]:box(Vector3(fence_x,y,0),Vector3(.081,.082,extent*2.),"b89666")
 var span=ceili(back)+6
 for i in range(-span,span+1,2):
  box(Vector3(i,.52,-width-1.27),Vector3(.094,1.04,.11),"997150")
 for y in [.33,.82]:box(Vector3(0,y,-width-1.27),Vector3(span*2,.105,.08),"a68053")
 for x in range(-span+6,span,13):
  round_shape(Vector3(x,2.26,-width-1.8),.064,4.52,"39454e")
  box(Vector3(x,4.5,-width-1.4),Vector3(.09,.1,.85),"39454e")
  box(Vector3(x,4.43,-width-1),Vector3(.36,.15,.56),"fff6bb")
 for x in [-9,9]:
  box(Vector3(x,.38,-width-.8),Vector3(2.7,.1,.41),"be7743")
  for dx in [-1,1]:box(Vector3(x+dx,.19,-width-.8),Vector3(.12,.38,.3),"454053")
 for s in [-1,1]:box(Vector3(1.86*s,.97,-width-1.14),Vector3(.092,1.96,.11),"664833")
 box(Vector3(0,2.04,-width-1.06),Vector3(4.3,.88,.12),"15364a")
 lettering("MAPLE STREET   /   2003",Vector3(0,2.04,-width-.98),.003,"ffdf78").rotation.x=0
 for i in range(-span,span+1,2):
  box(Vector3(i,.43,width+2.62),Vector3(.11,.88,.11),"896442")
  if (i+span)%4==0:
   leaves(Vector3(i,.52,width+4.3),Vector3(1.7,.76,1.31),"507447")
   tree(i+.68,width+(8 if practice else 11)+rng.randf_range(0.,2.))
 for y in [.29,.71]:box(Vector3(0,y,width+2.62),Vector3(span*2,.096,.08),"bd8d5e")
 for block in range(-1,2):
  if practice and block!=0:continue
  parked(37*block-11.4,"ab4436",true)
  parked(37*block-4.9,"ceb88c",false)
  parked(37*block+8.6,"476381",true)
 sidelines()

func parked(x,paint,wagon):
 var root=Vector3(x,0,-width-4.63)
 box(root+Vector3.UP*.51,Vector3(3.82,.52,1.46),paint)
 box(root+Vector3.UP*.29,Vector3(3.87,.13,1.49),"41404a")
 var roof=root+Vector3(.19 if wagon else 0.,.99,0)
 var length=2.65 if wagon else 2.06
 box(roof,Vector3(length,.49,1.28),"374a5d")
 box(roof+Vector3.UP*.27,Vector3(length+.04,.1,1.32),paint)
 for a in [-1,1]:
  for b in [-1,1]:
   var axle=root+Vector3(1.23*a,.301,b*.71)
   round_shape(axle,.302,.17,"272732").rotation.x=PI*.5
   round_shape(axle,.151,.18,"a7a3a0").rotation.x=PI*.5
   box(root+Vector3(1.903*a,.61,.51*b),Vector3(.055,.155,.338),"ffe7b3" if a<0 else "b3422c")
   box(root+Vector3(.48*a,.64,.744*b),Vector3(.16,.048,.032),"c0bcb0")
  for post in [-1,0,1]:
   box(roof+Vector3(.49*length*post,0,.644*a),Vector3(.087,.5,.05),paint)
  box(root+Vector3(-.98,.83,.796*a),Vector3(.21,.11,.19),paint)
  if wagon:box(roof+Vector3(0,.365,.49*a),Vector3(2.24,.082,.082),"373b42")

# Block numerals on a four-by-six-foot grid, in four-inch units. Zero
# is drawn in two halves to leave the opening unpainted.
const DIGITS=[
 [0,2, 2,0, 6,0, 6,3, 3,3, 3,15, 6,15, 6,18, 2,18, 0,16],
 [1,3, 5,0, 8,0, 8,15, 11,15, 11,18, 1,18, 1,15, 5,15, 5,4, 1,6],
 [0,2, 2,0, 10,0, 12,2, 12,9, 10,11, 3,11, 3,15, 12,15, 12,18, 0,18, 0,10, 2,8, 9,8, 9,3, 3,3, 3,5, 0,5],
 [0,0, 10,0, 12,2, 12,7, 10,9, 12,11, 12,16, 10,18, 0,18, 0,15, 9,15, 9,10.5, 4,10.5, 4,7.5, 9,7.5, 9,3, 0,3],
 [0,0, 3,0, 3,9, 8,9, 8,0, 11,0, 11,9, 12,9, 12,12, 11,12, 11,18, 8,18, 8,12, 0,12],
 [0,0, 12,0, 12,3, 3,3, 3,7, 10,7, 12,9, 12,16, 10,18, 0,18, 0,15, 9,15, 9,10, 0,10]
]

func stencil(st,center,points,facing):
 var poly=PackedVector2Array()
 for i in range(0,points.size(),2):
  poly.append(center+Vector2(points[i]-6,points[i+1]-9)*LINE*facing)
 for i in Geometry2D.triangulate_polygon(poly):
  st.add_vertex(Vector3(poly[i].x,.009,poly[i].y))

func stroke(st,x,z,w,h):
 var a=Vector3(x-w*.5,.009,z-h*.5)
 var b=a+Vector3(w,0,0)
 var c=b+Vector3(0,0,h)
 var d=a+Vector3(0,0,h)
 for p in [a,b,c,a,c,d]:st.add_vertex(p)

func game_turf():
 var paint=SurfaceTool.new()
 paint.begin(Mesh.PRIMITIVE_TRIANGLES)
 paint.set_normal(Vector3.UP)
 for i in range(-Grid.MID/5,Grid.MID/5):
  box(Vector3((i+.5)*5*Y,-.05,0),Vector3(5*Y,.1,2*width),["478752","508e54"][posmod(i,2)])
 for s in [-1,1]:
  var end=(Grid.GOAL+5*Y)*s
  box(Vector3(end,-.05,0),Vector3(10*Y,.1,2*width),"225a52" if s<0 else "315877")
  lettering("M A P L E   S T" if s<0 else "S C H O O L Y A R D",Vector3(end,.018,0),minf(.04,width*.00212),"fff3bf").rotation.y=-s*PI/2
  stroke(paint,0,(width+LINE)*s,2*back+4*LINE,2*LINE)
  stroke(paint,(back+LINE)*s,0,2*LINE,2*width)
  stroke(paint,(Grid.GOAL+LINE)*s,0,2*LINE,2*width)
  for x in [-back,-Grid.GOAL,Grid.GOAL,back]:
   box(Vector3(x,.23,s*(width+.06)),Vector3(.105,.46,.105),"ff7235")
 for yard in range(1-Grid.MID,Grid.MID):
  var x=yard*Y
  if yard%5==0:
   stroke(paint,x,0,LINE,2*width)
  for s in [-1,1]:
   if yard%5!=0:
    # High school hash marks divide the field into equal thirds.
    for z in [width/3.,width-2*Y/3.]:stroke(paint,x,s*z,LINE,2*Y/3.)
   if yard not in Grid.LABELS:continue
   var center=Vector2(x,s*(width-minf(8*Y,width*.29)))
   var offset=Vector2(8*LINE*s,0)
   stencil(paint,center-offset,DIGITS[(Grid.MID-absi(yard))/10],s)
   stencil(paint,center+offset,DIGITS[(Grid.MID-absi(yard))%10],s)
   stencil(paint,center+offset,DIGITS[(Grid.MID-absi(yard))%10],-s)
   if yard!=0:
    stencil(paint,center+Vector2(signi(yard)*19*LINE,0),[3,6, 9,9, 3,12],signi(yard))
 paint.index()
 var markings=piece(paint.commit(),Vector3.ZERO,"fff4d5")
 markings.name="FieldMarkings"
 markings.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Static details on the strip of concrete behind the sideline.
func tubing(a,b,r,color):
 var m=round_shape((a+b)*.5,r,a.distance_to(b),color)
 m.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

func bike(x,c):
 var base=Vector3(x,.295,-width-.99)
 for d in [-1,1]:
  var axle=base+Vector3(.505*d,0,0)
  for j in 16:
   var t=j*TAU/16
   var a=axle+Vector3(cos(t),sin(t),0)*.275
   var b=axle+Vector3(cos(t+TAU/16),sin(t+TAU/16),0)*.275
   tubing(a,b,.021,"263240")
   if j%4==0:tubing(a,axle,.006,"d5dbd4")
 var seat=base+Vector3(-.18,.47,.01)
 var pedal=base+Vector3(-.09,-.04,.01)
 var stem=base+Vector3(.32,.43,.01)
 for pair in [[base-Vector3.RIGHT*.505,seat],[seat,pedal],[pedal,base-Vector3.RIGHT*.505],[seat,stem],[stem,pedal],[base+Vector3.RIGHT*.505,stem],[stem,stem+Vector3.UP*.17]]:
  tubing(pair[0],pair[1],.022,c)
 box(seat+Vector3.UP*.04,Vector3(.21,.065,.114),"252839")
 box(stem+Vector3.UP*.18,Vector3(.04,.033,.42),"323548")

func courtside():
 bike(6.1,"ffe258")
 bike(-6.3,"e44533")
 for i in [-1,1]:
  var foot=Vector3(i*22.,0,-width-6.28)
  box(foot+Vector3.UP*1.41,Vector3(.12,2.82,.12),"394054")
  box(foot+Vector3(0,2.97,.14),Vector3(1.42,.87,.084),"f3eada")
  for x in [-.27,.27]:box(foot+Vector3(x,2.84,.19),Vector3(.036,.38,.015),"c95638")
  for y in [2.65,3.03]:box(foot+Vector3(0,y,.19),Vector3(.58,.036,.015),"c95638")
  for j in 12:
   var a=j*TAU/12
   var rim=foot+Vector3(0,2.66,.431)
   var offset=Vector3(cos(a),0,sin(a))*.218
   tubing(rim+offset,rim+Vector3(cos(a+TAU/12),0,sin(a+TAU/12))*.218,.021,"ec5828")
   if j%2==0:tubing(rim+offset,rim+offset*.61-Vector3.UP*.29,.009,"fbf1d3")
