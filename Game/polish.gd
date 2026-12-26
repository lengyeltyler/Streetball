extends RefCounted
# Bake only the affected tracks into private runtime copies. Never edit
# the imported library or move a catch, handoff or release event.
const TIMING={
 "High Point":[24,32,34,34],"Interception":[24,32,34,34],
 "Hand Off":[34,34,38,48],"Lateral":[34,34,38,48],
 "Snap":[26,26,28,36],"Swim Rush":[14,20,22,26]
}
static func install(ap,book):
 var lib=ap.get_animation_library("")
 if lib.has_meta("polished65"):return
 for move in book.moves:
  var key=move.name
  var prone=key in ["Dive","Goal Line Reach","Diving Tackle","Get Up"]
  var kicking=key in ["Punt","Field Goal","Kickoff"]
  if not prone and not kicking and key not in TIMING and key!="Fifth Gear":continue
  var src=lib.get_animation(key)
  var dest=src.duplicate(true)
  for track in src.get_track_count():
   var bone=String(src.track_get_path(track)).get_slice(":",1)
   if prone or kicking:
    if src.track_get_type(track)!=Animation.TYPE_POSITION_3D:continue
    if bone!="Hips" and not (bone=="Football" and (kicking or key=="Goal Line Reach")):continue
    for k in range(roundi(src.length*60)+1):
     var t=k/60.
     var pos=src.position_track_interpolate(track,t)
     var fall=src.length-t if key=="Get Up" else t
     pos.y+=(.008*exp(-pow((k-30.5)/2.4,2)) if kicking else .041*smoothstep(.55,.77,fall))
     dest.position_track_insert_key(track,t,pos)
    continue
   if key=="Fifth Gear":
    if bone!="Hips" or src.track_get_type(track)!=Animation.TYPE_POSITION_3D:continue
    for k in range(33):
     var t=k/60.
     var pos=src.position_track_interpolate(track,t)
     pos.y+=.016*exp(-pow((fposmod(k,16.)-4.)/1.75,2))
     dest.position_track_insert_key(track,t,pos)
    continue
   if src.track_get_type(track)!=Animation.TYPE_ROTATION_3D:continue
   if bone.get_slice(".",0) not in ["Arm","Forearm","Hand","Clavicle"]:continue
   var w=TIMING[key]
   # Ease into the exact receiving pose or out of the release. The
   # first and last samples match the surrounding authored animation.
   var qa=src.rotation_track_interpolate(track,w[1]/60.)
   var qb=src.rotation_track_interpolate(track,w[2]/60.)
   for k in range(w[0],w[3]+1):
    var t=k/60.
    var u=smoothstep(w[0],w[3],k)
    var q=qa.slerp(qb,u)
    if k<w[1]:q=src.rotation_track_interpolate(track,t).slerp(q,smoothstep(w[0],w[1],k))
    if k>w[2]:q=q.slerp(src.rotation_track_interpolate(track,t),smoothstep(w[2],w[3],k))
    dest.rotation_track_insert_key(track,t,q)
  lib.remove_animation(key)
  lib.add_animation(key,dest)
 lib.set_meta("polished65",true)

# A single expression target derived from V5's existing mouth polygons.
# The material, skin weights, head silhouette and imported GLB stay intact.
static var expression_mesh
static func face_mesh(sk):
 var model=sk.get_node("Wheels")
 if expression_mesh==null:
  var source=model.mesh
  var base=source.surface_get_arrays(0)
  var points=base[Mesh.ARRAY_VERTEX].duplicate()
  var local=sk.get_bone_global_rest(sk.find_bone("Head")).affine_inverse()
  var count=0
  for i in points.size():
   var v=local*points[i]
   if v.z<.15 or v.y<.025 or v.y>.12 or absf(v.x)>.13:continue
   var color=base[Mesh.ARRAY_COLOR][i].linear_to_srgb().to_html(false)
   if color not in ["0d0000","fffaee","c8a28a"]:continue
   count+=1
   var x=v.x
   var y=.069+(v.y-.069)*.46-.023*pow(absf(x)/.1,1.6)+x*.032
   if color!="0d0000":y=.069+(y-.069)*.32
   points[i]+=Vector3(-.17*x,y-v.y,.008*absf(x)/.1)
  if count!=35:
   push_error("Unexpected V5 mouth topology")
   return model
  var target=[]
  target.resize(Mesh.ARRAY_MAX)
  target[Mesh.ARRAY_VERTEX]=points
  target[Mesh.ARRAY_NORMAL]=base[Mesh.ARRAY_NORMAL]
  target[Mesh.ARRAY_TANGENT]=base[Mesh.ARRAY_TANGENT]
  expression_mesh=ArrayMesh.new()
  expression_mesh.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_NORMALIZED
  expression_mesh.add_blend_shape("Focus")
  expression_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,base,[target])
  expression_mesh.surface_set_material(0,source.surface_get_material(0))
 model.mesh=expression_mesh
 return model
