extends RefCounted
# All additions use the bind space of the V5 mesh. Dimensions are radii in mm.
var verts:PackedVector3Array
var target:PackedVector3Array
var colors:PackedColorArray
var normals:PackedVector3Array
var ids:PackedInt32Array
var weights:PackedFloat32Array
var indices=PackedInt32Array()
var joint=4
var jaw=1.
var skin
var hair
var shirt
var sleeve
var trim
var shorts
var style
func triangle(a,b,c,col):
 var n=(c-a).cross(b-a).normalized()
 if n.length()<.8:return
 var ink=col.srgb_to_linear()
 for v in [a,b,c]:
  indices.append(verts.size())
  verts.append(v)
  target.append(v)
  normals.append(n)
  colors.append(ink)
  ids.append_array(PackedInt32Array([joint,0,0,0]))
  weights.append_array(PackedFloat32Array([1.,0.,0.,0.]))

func shape(x,y,z,w,h,d,col,angle=0.,n=7,rings=null,tilt=0.):
 if rings==null:rings=[[-1,.36],[-.44,.93],[.34,1],[.88,.64],[1,.23]]
 var rot=Basis.from_euler(Vector3(tilt,0,angle))
 var prev=[]
 for r in rings:
  var row=[]
  for i in n:
   var u=TAU*(i+.5)/n
   var p=Vector3(x,y,z)+rot*Vector3(sin(u)*w*r[1],h*r[0],cos(u)*d*r[1])
   if joint==4:p.x*=jaw
   row.append(p*.001)
  if prev:
   for i in n:
    triangle(prev[i-1],row[i-1],row[i],col)
    triangle(prev[i-1],row[i],prev[i],col)
  else:
   for i in range(2,n):triangle(row[0],row[i-1],row[i],col)
  prev=row
 for i in range(2,n):triangle(prev[0],prev[i],prev[i-1],col)

func bar(x,y,z,w,h,d,col,angle=0.,tilt=0.):
 shape(x,y,z,w*1.414,h,d*1.414,col,angle,4,[[-1,1],[1,1]],tilt)
func cap(x,y,z,w,h,d,col,angle=0.):
 shape(x,y,z,w,h,d,col,angle,12,[[-1,.97],[1,1]])
func lock(x,y,z,w,h,d,a,k=0):
 shape(x,y,z,w,h,d,hair.lightened(.046*k),a,5,[[-1,.05],[-.21,1],[.58,.82],[1,.22]])
func fit(m,p):
 var a=m.mesh.surface_get_arrays(0)
 verts=a[0]
 target=m.mesh.surface_get_blend_shape_arrays(0)[0][0]
 normals=a[1]
 colors=a[3]
 ids=a[10]
 weights=a[11]
 jaw=p.jaw
 style=p.style
 skin=Color(p.palette[0])
 hair=Color(p.palette[1])
 shirt=Color(p.palette[2])
 sleeve=Color(p.palette[3])
 trim=Color(p.palette[4])
 shorts=Color(p.palette[5])
 # Adjust both expression endpoints so the jaw does not change size mid-blend.
 var smile={"pony":[.76,.62,.12],"cap":[.8,.43,-.11],"crop":[1.06,1.21,.02],"specs":[.69,.31,.06],"braids":[.7,.42,-.12],"curls":[1.,.95,-.03],"puffs":[.89,1.2,.065],"fade":[.92,.72,.125],"bob":[.74,.35,0.]}[style]
 var old=a[12]
 for j in range(0,old.size(),3):
  var k=old[j]
  var col=colors[k].linear_to_srgb().to_html(false)
  if col in ["3d1616","2a0d0d","2a160d","38160d","220d0d","cd7e00"]:continue
  if col=="ffcb00" and verts[k].y>1.:continue
  if col=="1c0d0d" and maxf(verts[k].y,maxf(verts[old[j+1]].y,verts[old[j+2]].y))>1.26:continue
  for u in 3:indices.append(old[j+u])
 var dyes={"163b0d":shirt.darkened(.29),"32630d":shirt,"e2be7f":trim,"a45326":skin,"22225a":shorts,"773216":skin.darkened(.23),"ffcb00":trim,"e7dac8":trim,"3d3d77":shorts.lightened(.16),"454280":trim,"d07800":shirt,"ba5c2a":skin.lightened(.11),"ca7c53":skin,"c8a28a":skin.darkened(.14)}
 for i in verts.size():
  var v=verts[i]
  var key=colors[i].linear_to_srgb().to_html(false)
  var dye=dyes.get(key,colors[i].linear_to_srgb())
  if key=="fffaee" and v.y>.69 and v.y<1.02:dye=sleeve
  if key=="fffaee" and v.y<.13 and style in ["cap","bob","braids","curls"]:dye=shirt.darkened(.2)
  if style=="pony" and v.y<.49 and v.y>.29 and absf(v.x)>.15 and key in ["a45326","ca7c53"]:dye=Color("ef6718")
  if style=="pony" and key in ["22225a","3d3d77","454280"]:
   v.y-=.064*(1.-smoothstep(.35,.59,v.y))
  if style in ["crop","curls"]:
   if v.y<.12 or (v.y<.49 and absf(v.x)>.145):
    v.z*=1.12
    var local=.1 if v.y<.12 else .2
    v.x+=(v.x-signf(v.x)*local)*.14
  if v.y>1.02:
   v.x*=jaw
   if v.z>.15 and v.y<1.15 and key in ["0d0000","fffaee","c8a28a"]:
    var delta=target[i]-verts[i]
    v.z+=.004*(1.-smile[0])
    v.y=1.099+(v.y-1.099)*smile[1]+v.x*smile[2]
    v.x*=smile[0]
    target[i]=verts[i]+Vector3(delta.x*smile[0],delta.y*minf(smile[1],1.),delta.z)
   if key=="0d0000" and v.y>1.235:v.y+=(p.breath-.95)*.04
   if ids[i*4] in [5,6,7,8,9,10]:
    var tilt={"pony":.09,"cap":.03,"crop":.13,"specs":.11,"braids":-.045,"curls":.18,"puffs":.14,"fade":-.05,"bob":.05}[style]
    v.y-=(absf(v.x)-.068)*tilt
    if ids[i*4] in [7,10]:v.y+=tilt*.052
   if style in ["pony","bob","braids","puffs"] and v.y<1.16 and key=="a45326":
    v.x*=lerpf(.88,1.,smoothstep(1.03,1.16,v.y))
  elif v.y>.24:
   var width=lerpf(1,p.width,smoothstep(.24,.59,v.y))
   if ids[4*i] in [1,2,3] or key in ["22225a","454280","3d3d77"]:
    v.x*=width
    v.z*=width
   elif v.y>.54:
    v.x+=signf(v.x)*.085*(width-1.)
    v.z*=width
  colors[i]=dye.srgb_to_linear()
  target[i]+=v-verts[i]
  verts[i]=v
 head()
 kit(p.width)
 var out=[]
 out.resize(Mesh.ARRAY_MAX)
 out[0]=verts
 out[1]=normals
 out[3]=colors
 out[10]=ids
 out[11]=weights
 out[12]=indices
 var morph=[]
 morph.resize(Mesh.ARRAY_MAX)
 morph[0]=target
 morph[1]=normals
 var mesh=ArrayMesh.new()
 mesh.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_NORMALIZED
 mesh.add_blend_shape("Focus")
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,out,[morph])
 mesh.surface_set_material(0,m.mesh.surface_get_material(0))
 m.mesh=mesh

func head():
 var dark=hair.darkened(.28)
 var gold=Color("ffbb39")
 var pink=Color("fb448d")
 var black=Color("161322")
 var white=Color("fff4db")
 shape(0,1354,-16,212,107,224,hair,0,10)
 shape(0,1246,-96,204,148,119,dark)
 match style:
  "pony":
   shape(-112,1435,-125,94,82,85,trim)
   lock(-216,1352,-167,138,206,119,-.45,1)
   lock(-288,1240,-186,79,161,82,-.25)
   lock(-62,1338,161,88,106,62,-.87,2)
   lock(83,1337,158,90,108,58,.94,1)
   for s in [-1,1]:
    lock(s*173,1237,126,36,123,44,.12*s,1)
    for i in 3:shape(s*(94+i*18),1155+(i%2)*9,175-i*7,6,5,7,Color("924225"))
  "cap":
   for s in [-1,1]:
    for i in 3:lock(s*(169-i*17),1234-i*20,94-i*109,48,77,53,s*(.42+i*.24),i%2)
   shape(-6,1404,-11,252,150,258,shirt,-.077,10,[[-1,1],[.23,.97],[.86,.61],[1,.22]])
   cap(0,1295,-14,265,29,273,shirt.darkened(.27),-.077)
   shape(0,1280,-243,217,22,186,shirt,-.072,10)
   bar(0,1315,259,94,26,8,black,-.077)
   bar(0,1308,270,92,14,6,shirt.lightened(.14),-.077)
   for i in range(-2,3):shape(i*30,1308-i*2,277,6,6,4,black)
   shape(-18,1556,-10,27,12,27,shirt)
   lock(-104,1264,191,35,73,27,-.45)
  "crop","fade":
   for i in range(-3,4):
    lock(i*51,1394-6*i*i,111,64,95 if style=="crop" else 65,78,2.77 if style=="crop" else -2.81,i%3)
   if style=="fade":
    for s in [-1,1]:bar(s*197,1268,36,5,6,65,Color("f9d593"),0,.3)
  "specs":
   for i in 11:
    var u=i*TAU/11
    lock(190*sin(u),1264+190*cos(u),10,102,126,144,PI-u+.26,i%3)
   lock(4,1371,167,91,103,63,.41,1)
   for s in [-1,1]:
    for j in [-1,1]:
     bar(s*81,1202+j*46,216,75,8,11,black,-.04*s)
     bar(s*81+j*68,1202,216,8,48,11,black,-.04*s)
    bar(s*165,1224,139,9,8,80,black)
    bar(s*115,1226,223,12,3,3,white,.72)
   bar(0,1215,222,19,7,8,black)
  "braids":
   for s in [-1,1]:
    for i in 6:
     shape(s*(169+11*sin(i*.81)),1284-i*60,-133+i*24,55-i*2,58,63,hair.lightened(.05*(i%2)),s*.24,6)
    cap(s*161,957,-10,43,16,46,gold)
    shape(s*188,1129,76,18,34,17,gold)
   cap(0,1316,10,217,48,217,shirt,.068)
   cap(0,1358,10,218,6,215,shirt.lightened(.28),.068)
   for i in 7:shape((i-3)*55,1432-8*(i-3)**2,-19,78,77,147,hair.lightened(.026*(i%3)))
  "curls":
   for i in 15:
    var u=i*TAU/15
    shape(188*sin(u),1320+138*cos(u),-61,83,84,123,hair.lightened(.037*(i%3)),u,6)
   for i in range(-3,4):shape(i*56,1380-9*i*i,131,58,62,68,hair.lightened(.043*(i%3)),i*.61,6)
  "puffs":
   for s in [-1,1]:
    for i in 8:
     var u=i*TAU/8
     shape(s*(233+61*cos(u)),1390+68*sin(u),-50,93,91,126,hair.lightened(.038*(i%3)),u,6)
    shape(s*171,1400,96,39,43,43,shirt)
    shape(s*194,1126,63,19,30,16,gold)
   cap(0,1330,8,221,21,228,shirt,-.05)
  "bob":
   for s in [-1,1]:
    for i in 4:shape(s*(188-i*12),1203,90-i*84,58+i*8,176,76,hair.lightened(.029*i),s*.12,6)
   for i in range(-3,4):bar(i*46,1348-3*i*i,184-i*i*4,24,69+(i%2)*12,32,hair.lightened(.027*(i%3)),.1)
   for i in 2:bar(-159,1300+i*41,154,45,10,16,pink,-.27)
   shape(39,1096,245,75,74,74,pink)
   shape(14,1123,309,16,9,5,Color("ffcce9"),.5)

func kit(width):
 var white=Color("fff1d7")
 var black=Color("211829")
 for s in [-1,1]:
  joint=12 if s<0 else 31
  var x=s*(200+85*(width-1))
  for j in 2 if style in ["crop","cap"] else 1:
   cap(x,794+j*40,0,90+27*(width-1),11,94*width,trim)
  if style in ["bob","pony","puffs","braids","cap"]:
   joint+=1
   cap(s*200,506,0,67,26,66,black if style=="pony" else trim)
   if style=="bob" and s==1:shape(s*200,505,62,35,35,15,black)
 joint=2
 var front=129*width
 match style:
  "cap":
   bar(0,901,front,63,17,5,trim)
   bar(14,827,front+1,19,85,5,trim,-.38)
   bar(0,900,-front-1,62,16,7,trim)
   bar(-12,821,-front-2,19,84,7,trim,.36)
   joint=1
   for s in [-1,1]:bar(s*144,584,0,26,41,80,shorts.lightened(.09))
  "fade":
   for i in 2:bar(0,810+i*42,front+4,132,11,8,trim)
  "specs","curls":
   for s in [-1,1]:
    bar(s*91*width,813,front-10,55*width,153,20,shirt)
    bar(s*37*width,814,front+11,6,152,4,trim)
    if style=="curls":
     for j in 4:bar(s*91*width,708+j*70,front+11,55*width,5,3,trim.darkened(.3))
     bar(s*88*width,815,front+12,7,152,4,trim.darkened(.38))
  "braids":
   for s in [-1,1]:bar(s*68,831,front,86,22,9,white,s*.54)
  "puffs":
   bar(0,803,front+4,6,133,8,white)
   for s in [-1,1]:
    shape(s*102,937,115,62,64,45,black)
    shape(s*102,937,144,43,44,26,Color("9293a7"))
    bar(s*140,822,front-7,7,115,5,white)
