extends Node3D
const M=preload("res://model.gd")
const Art=preload("res://art.gd")
const Wet=preload("res://wetland.gd")
const TILE=384
const SPACING=112.
var pens={}
var pen_shapes=[]
var groups={}
func fisheries():
 # All simulation and draw calls use identical crest samples, even before streaming.
 for kind in 3:
  var shape=PackedVector2Array()
  for i in 81:shape.append(Wet.crest(i,kind))
  pen_shapes.append(shape)
 var scatter=RandomNumberGenerator.new()
 scatter.seed=4592
 var stops=preload("res://atlas.gd").STOPS.values()
 for x in range(-54,47):
  for y in range(-82,30):
   var key=Vector2i(x,y)
   var center=(Vector2(key)+Vector2(.5,.5))*SPACING+Vector2(scatter.randf_range(-5.,5.),scatter.randf_range(-5.,5.))
   var dense=center.distance_to(Vector2(-620,-840))<2250 or center.distance_to(Vector2(-2800,1190))<1160
   if scatter.randf()>(.71 if dense else .075) or shore(center) or refuge(center):continue
   var size=scatter.randf_range(.76,1.08)
   var radius=44.*size
   var safe=true
   for point in stops:
    if center.distance_to(point)<radius+14.:safe=false
   if not safe:continue
   for i in 16:
    var arm=Vector2.RIGHT.rotated(i*PI/8.)*radius
    if blocked(center+arm,5.) or blocked(center+arm*.62,5.):
     safe=false
     break
   if not safe:continue
   var kind=scatter.randi_range(0,2)
   var turn=scatter.randf_range(0,TAU)
   var pen=[center,size,kind,turn]
   pens[key]=pen
   var k=sector(center)
   if not groups.has(k):groups[k]=[]
   groups[k].append(pen)
func pen_hit(p,margin):
 var key=Vector2i((p/SPACING).floor())
 if not pens.has(key):return false
 var pen=pens[key]
 var q=(p-pen[0]).rotated(pen[3])/pen[1]
 if q.length_squared()>pow(41.+margin,2):return false
 var ellipse=Vector2(q.x/32.,q.y/[29.,24.,18.][pen[2]])
 var offset=wrapf(ellipse.angle(),0.,TAU)
 var index=clampi(roundi((offset-.29)*80./(TAU-.58)),0,80)
 var shape=pen_shapes[pen[2]]
 var width=1.58+margin/pen[1]
 for i in range(maxi(0,index-3),mini(80,index+3)):
  if Geometry2D.get_closest_point_to_segment(q,shape[i],shape[i+1]).distance_squared_to(q)<width*width:return true
 return false
func near_pens(p):
 var found=[]
 var cell=Vector2i((p/SPACING).floor())
 for x in range(-1,2):
  for y in range(-1,2):
   var key=cell+Vector2i(x,y)
   if pens.has(key):found.append(pens[key])
 return found
const SECTOR=256
var land={}
var park
var northern_marsh
var outlines=[]
var banks={}
var loaded={}
var focus=Vector2i(99999,99999)
var full_detail=true
func polygon(coords):
 var ring=PackedVector2Array()
 for xy in coords:ring.append(Vector2(xy[0],xy[1]))
 return ring
func sector(p):
 return Vector2i(floor(p.x/SECTOR),floor(p.y/SECTOR))
func tile(p):
 return Vector2i(floor(p.x/TILE),floor(p.y/TILE))
func refuge(p):
 return Geometry2D.is_point_in_polygon(p,park)
func land_near(p):
 var rings=[]
 var key=tile(p)
 for i in range(-1,2):
  for j in range(-1,2):
   var near=key+Vector2i(i,j)
   var corner=Vector2(near)*TILE
   if not Rect2(corner,Vector2.ONE*TILE).grow(50).has_point(p):continue
   if land.has(near):rings.append_array(land[near])
   else:rings.append(PackedVector2Array([corner,corner+Vector2.RIGHT*TILE,corner+Vector2.ONE*TILE,corner+Vector2.DOWN*TILE]))
 return rings
var patches=[]
var cells={}
var shoal=Vector2(20,13)
func nearby(p):
 return cells.get(Vector2i(floor(p.x/32.),floor(p.y/32.)),[])
func relocate_school(p,heading,offset=0.):
 if refuge(p):
  shoal=Vector2(-9999,-9999)
  return
 # Pick a reachable feeding area, checking the complete cast path.
 for i in 16:
  var turn=offset+(.39 if i%2 else -.39)*ceil(i*.5)
  var aim=Vector2(-sin(heading+turn),-cos(heading+turn))
  var length=14 if i<8 else 8
  if clear_cast(p,aim,length):
   shoal=p+aim*length
   return
 shoal=Vector2(-9999,-9999)
func clear_cast(p,aim,length):
 if refuge(p) or refuge(p+aim*length):return false
 for i in range(1,ceili(length)+1):
  if blocked(p+aim*min(i,length),.15):return false
 return true
var water=ShaderMaterial.new()
var sky=ShaderMaterial.new()
var light=DirectionalLight3D.new()
var env=Environment.new()
var batch={}
var meshes={}
var rng=RandomNumberGenerator.new()
var boat
var fisher
var boat_mirror
var fisher_mirror
const MOORING=Vector2(28.,-1.8)
var flock=[]
var rain_node=GPUParticles3D.new()
var sea
var hut_surface=ShaderMaterial.new()
var mirror=ShaderMaterial.new()
var reflections=[]
func set_detail(full):
 full_detail=full
 light.shadow_enabled=full
 for root in loaded.values():
  for item in root.get_children():
   if item.material_override==mirror:item.visible=full
 for obj in reflections:obj.visible=full
 get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if full else Viewport.SCREEN_SPACE_AA_DISABLED
func reflect_object(obj,limit,root=null):
 var copy=obj.duplicate()
 if root:root.add_child(copy)
 else:add_child(copy)
 copy.transform=Transform3D(Basis.from_scale(Vector3(1,-1,1)),Vector3.ZERO)*obj.transform
 if root:copy.visible=full_detail
 else:reflections.append(copy)
 copy.material_override=mirror
 copy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 copy.visibility_range_end=limit
 return copy
func v(p,h=0.):
 return Vector3(p.x,h,p.y)
func place(kind,p,size=1.,angle=0.):
 var key=Vector3i(floor(p.x/128.),floor(p.z/128.),kind)
 if not batch.has(key):
  batch[key]=[]
 batch[key].append(Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*size),p))
func shore(p):
 var key=tile(p)
 if not land.has(key):return true
 for poly in land[key]:
  if Geometry2D.is_point_in_polygon(p,poly):
   return true
 return false
func blocked(p,margin=1.):
 if pen_hit(p,margin):return true
 if p.distance_squared_to(MOORING)<pow(3.35+margin,2):return true
 if shore(p):
  return true
 if abs(p.x)<1.5+margin and p.y<15+margin and p.y>0:
  return true
 for f in nearby(p):
  if p.distance_squared_to(Vector2(f.x,f.y))<pow(f.z+margin,2):
   return true
 return false
func habitat(p):
 if pen_hit(p,6.):return 1
 for f in nearby(p):
  if p.distance_squared_to(Vector2(f.x,f.y))<pow(f.z+9,2):
   return 1
 for d in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
  if shore(p+d*20):
   return 2
 return 0
func patch(p,r):
 if shore(p) or p.length()<17:
  return
 var disk=Vector3(p.x,p.y,r)
 patches.append(disk)
 var cell=Vector2i(floor(p.x/32.),floor(p.y/32.))
 for x in range(-1,2):
  for y in range(-1,2):
   var key=cell+Vector2i(x,y)
   if not cells.has(key):cells[key]=[]
   cells[key].append(disk)
 var key=sector(p)
 if not vegetation.has(key):vegetation[key]=[]
 vegetation[key].append(disk)
var vegetation={}
func make_patch(p,r):
 place(3,v(p,-.032),r)
 for j in range(0,int(r*2.7)):
  var edge=p+Vector2.RIGHT.rotated(j*2.39996)*(r*rng.randf_range(.92,1.19))
  place(7,v(edge),rng.randf_range(.57,1.44),j*.8)
 if int(abs(hash(p)))%4==0 or p==Vector2(55,-8):
  place(8,v(p+Vector2(0,r*.78)),1.,.24)
 # Use existing blocked mats so the landing never obstructs a clear channel.
 var landmark=p==Vector2(55,-8)
 var shelter=landmark or (r>=10 and not refuge(p) and not Geometry2D.is_point_in_polygon(p,northern_marsh) and abs(hash(p))%13==0)
 var angle=atan2(-p.x,-p.y) if landmark else float(abs(hash(p))%628)*.01
 if shelter:place(6,v(p,.04),1.,angle)
 var density=.66 if refuge(p) else .48
 for i in int(r*r*density):
  var t=p+Vector2.RIGHT.rotated(rng.randf()*TAU)*sqrt(rng.randf())*r
  if shelter and t.distance_to(p)<5.2:continue
  var band=sin(t.x*.84+t.y*.33)*cos(t.y*.92)
  var height=(1.04+band*.49)*rng.randf_range(.58,1.48)
  place(0,v(t,.08),height,rng.randf()*TAU)
 if rng.randf()<.25:place(4,v(p-Vector2(r+.32,0)),1.,rng.randf()*TAU)
var meadow=ShaderMaterial.new()
func load_shore(data):
 park=polygon(data.park)
 northern_marsh=polygon(data.north)
 for ring in data.overview:outlines.append(polygon(ring))
 for entry in data.tiles:
  var rings=[]
  for coords in entry[2]:rings.append(polygon(coords))
  land[Vector2i(entry[0],entry[1])]=rings
 var terrain=M.new()
 for face in data.ground:
  var a=polygon(face)
  terrain.tri(v(a[0],.62),v(a[1],.62),v(a[2],.62),Color("627944"))
 for line in data.banks:
  var a=Vector2(line[0],line[1])
  var b=Vector2(line[2],line[3])
  var key=sector((a+b)*.5)
  if not banks.has(key):banks[key]=[]
  banks[key].append([a,b,Vector2(line[4],line[5]),int(line[6])])
  terrain.quad(v(a,-1),v(b,-1),v(b,.62),v(a,.62),Color("604628"))
 var ground=terrain.node(self)
 ground.material_override=meadow
 reflect_object(ground,350)
 for disk in data.patches:patch(Vector2(disk[0],disk[1]),disk[2])
func load_sector(key):
 rng.seed=hash(key)^824
 var root=Node3D.new()
 add_child(root)
 loaded[key]=root
 # Short drifts break up the open water without adding collision barriers.
 var vegetation_rng=RandomNumberGenerator.new()
 vegetation_rng.seed=hash(key)^917
 for i in 20:
  var pt=Vector2(key)*SECTOR+Vector2(vegetation_rng.randf(),vegetation_rng.randf())*SECTOR
  if shore(pt) or pt.length()<24:continue
  var wet=refuge(pt) or Geometry2D.is_point_in_polygon(pt,northern_marsh)
  var orientation=sin(pt.y*.017)+.41
  for j in (10 if wet else 5):
   var offset=Vector2(j*vegetation_rng.randf_range(1.4,3.2),vegetation_rng.randf_range(-1.6,1.6)).rotated(-orientation)
   var size=vegetation_rng.randf_range(.53,3.1 if wet else 2.32)
   place(16,v(pt+offset),size,orientation)
   if j%3==0:place(7,v(pt+offset),.7,orientation)
 for pen in groups.get(key,[]):
  place(9+pen[2],v(pen[0]),pen[1],pen[3])
  for j in range(0,81,2):
   var pt=pen[0]+pen_shapes[pen[2]][j].rotated(-pen[3])*pen[1]
   place(0,v(pt,.16),rng.randf_range(.36,.78),j)
   if j%8==0:place(7,v(pt.lerp(pen[0],.066)),1.1,j)
 # Raise connected wooded land behind flat village banks.
 for dx in [64,192]:
  for dy in [64,192]:
   var c=Vector2(key)*SECTOR+Vector2(dx,dy)
   if c.length()>4400 or not shore(c) or refuge(c):continue
   for r in [104.,71.,43.,24.]:
    var inland=true
    for j in 16:
     if not shore(c+Vector2.RIGHT.rotated(j*PI/8.)*r):
      inland=false
      break
    if inland:
     place(15,v(c,.55),r,rng.randf()*TAU)
     break
 for line in banks.get(key,[]):
  var a=line[0]
  var b=line[1]
  var n=line[2]
  var cover=line[3]
  var d=(b-a).normalized()
  for j in range(0,ceili(a.distance_to(b)),2):
   var p=a+d*j
   var reeds=1.42+.39*sin(p.y*.36)+.29*sin(p.x*.87)
   place(0,v(p,.37),reeds*rng.randf_range(.69,1.42),rng.randf()*TAU)
   if cover==90 and j%6==0:
    place(0,v(p+n*1.6,.46),reeds*1.41,rng.randf()*TAU)
    if j%24==0:place(4,v(p-n*1.95),.84,rng.randf()*TAU)
   if j%8==0 and cover!=90:
    var t=p+n*rng.randf_range(10,39)
    if not shore(t):continue
    var zoom=rng.randf_range(.9,2.5)
    var heading=rng.randf()*TAU
    place(1,v(t,.5),zoom,heading)
    place(5,v(t,.5),zoom,heading)
   if j%20==0 and cover==50 and rng.randf()<.6 and shore(p+n*5) and not refuge(p):
    if rng.randf()<.35:place(2,v(p+n*5,.36),rng.randf_range(.9,1.32),atan2(-n.x,-n.y))
    else:place(12+rng.randi_range(0,2),v(p+n*6,.6),rng.randf_range(.79,1.12),atan2(-n.x,-n.y))
 for disk in vegetation.get(key,[]):make_patch(Vector2(disk.x,disk.y),disk.z)
 for pos in [Vector2(10,16.7),Vector2(12,18.9),Vector2(14,6),Vector2(17,5),Vector2(20,22)]:
  if sector(pos)==key:place(4,v(pos),1.,rng.randf()*TAU)
 for origin in [Vector2(-2600,-13700),Vector2(-1800,-8790),Vector2(4430,3830),Vector2(6,13)]:
  for i in range(7):
   var pt=origin+Vector2(14.+i*5.,(-1. if i%2 else 1.)*(6.+i*1.6))
   if sector(pt)==key and not shore(pt):
    for j in 6:
     var at=pt+Vector2(j*.84,cos(j*.92))
     place(16,v(at),1.3+i*.13,i*.57)
     place(7,v(at),.86,i)
    if i%3==0:place(4,v(pt),.88,i*.4)
 for point in [Vector2(12,9),Vector2(15,8),Vector2(13,17),Vector2(20,18),Vector2(24,19),Vector2(30,21),Vector2(39,3)]:
  if sector(point)==key:
   for i in 5:place(7,v(point+Vector2(i*.51,sin(i*3.8)*.48)),.6+i*.09,i)
 flush(root)
func stream(p):
 var next=sector(p)
 if next==focus:return
 focus=next
 for key in loaded.keys():
  var offset=(key-next).abs()
  if maxi(offset.x,offset.y)>2:
   loaded[key].queue_free()
   loaded.erase(key)
 for x in range(-2,3):
  for y in range(-2,3):
   var key=next+Vector2i(x,y)
   if not loaded.has(key):load_sector(key)
func flush(root):
 for key in batch:
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=meshes[key.z]
  mm.instance_count=batch[key].size()
  for i in mm.instance_count:
   mm.set_instance_transform(i,batch[key][i])
  var inst=MultiMeshInstance3D.new()
  inst.multimesh=mm
  inst.visibility_range_end=[126,380,510,530,92,390,440,58,230,525,525,525,490,490,490,680,395][key.z]
  root.add_child(inst)
  if key.z in [1,2,3,6,8,9,10,11,12,13,14,15]:reflect_object(inst,310 if key.z>=9 else 180,root)
  if key.z in [0,4,5,7,9,10,11,15,16]:inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 batch.clear()
func _ready():
 mirror.shader=preload("res://reflection.gdshader")
 rng.seed=824
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://loktak.json"))
 var noise=NoiseTexture2D.new()
 noise.noise=FastNoiseLite.new()
 noise.noise.frequency=.055
 noise.seamless=true
 sky.shader=preload("res://sky.gdshader")
 water.shader=preload("res://water.gdshader")
 for material in [sky,water]:
  material.set_shader_parameter("sunrise",preload("res://materials/dawn.hdr"))
  material.set_shader_parameter("midday",preload("res://materials/day.hdr"))
 hut_surface.shader=preload("res://hut.gdshader")
 hut_surface.set_shader_parameter("bamboo",preload("res://materials/bamboo_wall_02.jpg"))
 hut_surface.set_shader_parameter("iron",preload("res://materials/tin.jpg"))
 hut_surface.set_shader_parameter("wood",preload("res://materials/rough_wood.jpg"))
 water.set_shader_parameter("noise_tex",noise)
 water.set_shader_parameter("bob",Vector2(-9000,-9000))
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=sky
 env.sky.radiance_size=Sky.RADIANCE_SIZE_32
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("cdd6ee")
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.fog_enabled=true
 env.fog_sky_affect=.015
 env.fog_density=.0028
 var we=WorldEnvironment.new()
 we.environment=env
 add_child(we)
 add_child(light)
 light.shadow_enabled=true
 light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 light.directional_shadow_max_distance=32.
 light.shadow_opacity=.67
 sea=MeshInstance3D.new()
 sea.mesh=PlaneMesh.new()
 sea.mesh.size=Vector2(4400,4400)
 sea.mesh.subdivide_depth=64
 sea.mesh.subdivide_width=64
 sea.material_override=water
 add_child(sea)
 var mat=M.new()
 mat.ball(Vector3.ZERO,Vector3(1,.066,1),Color("5b7927"),14)
 meshes=[Art.grass().mesh(),Art.tree().mesh(),Art.hut().mesh(),mat.mesh(),Art.lotus().mesh(),Art.crown(),Art.phum_shelter().mesh()]
 meshes.append(Wet.hyacinth())
 meshes.append(Wet.stakes())
 for i in 3:meshes.append(Wet.enclosure(i))
 for i in 3:meshes.append(Wet.house(i))
 meshes.append(Wet.knoll())
 meshes.append(Wet.drift())
 meadow.shader=preload("res://ground.gdshader")
 meadow.set_shader_parameter("noise_tex",noise)
 meshes[15].surface_set_material(0,meadow)
 meshes[2].surface_set_material(0,hut_surface)
 var grass=ShaderMaterial.new()
 grass.shader=preload("res://reeds.gdshader")
 meshes[0].surface_set_material(0,grass)
 load_shore(data)
 fisheries()
 var dock=M.new()
 for j in 52:
  dock.box(Vector3(0,.49,j*.29),Vector3(2.7,.13,.278),Color("b48452")*rng.randf_range(.63,1.))
  if j%10==0:
   for x in [-1.23,1.23]:
    dock.pole(Vector3(x,-.6,j*.29),Vector3(x,1.2,j*.29),.094,Color("694631"))
 reflect_object(dock.node(self),64)
 place(2,Vector3(0,.28,3))
 var hut=Art.landing().node(self,Vector3(23,0,28))
 hut.rotation.y=-2.24
 hut.material_override=hut_surface
 reflect_object(hut,120)
 flush(self)
 stream(Vector2.ZERO)
 var hills=M.new()
 for j in 3:
  var r=410.+j*275
  for i in 720:
   var a=v(Vector2.RIGHT.rotated((i-1)*TAU/720)*r)
   var b=v(Vector2.RIGHT.rotated(i*TAU/720)*r)
   hills.quad(a-Vector3.UP*4,b-Vector3.UP*4,b+Vector3.UP*r*.3,a+Vector3.UP*r*.3,Color(["193943","305465","486679"][j]))
 var backdrop=hills.node(self)
 backdrop.material_override=ShaderMaterial.new()
 backdrop.material_override.shader=preload("res://hills.gdshader")
 backdrop.material_override.set_shader_parameter("noise_tex",noise)
 var profiles=Image.create_from_data(3240,39,false,Image.FORMAT_R8,Marshalls.base64_to_raw(data.hills))
 backdrop.material_override.set_shader_parameter("profiles",ImageTexture.create_from_image(profiles))
 backdrop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 backdrop.name="Hills"
 boat=preload("res://boat.gd").hull().node(self)
 fisher=Art.angler().node(self)
 boat_mirror=reflect_object(boat,115)
 fisher_mirror=reflect_object(fisher,115)
 var bird=M.new()
 for s in [-1,1]:
  bird.tri(Vector3.ZERO,Vector3(s,.24,.14),Vector3(0,0,.26),Color("252732"))
 var mesh=bird.mesh()
 for j in 12:
  var f=MeshInstance3D.new()
  f.mesh=mesh
  add_child(f)
  flock.append(f)
 var pm=ParticleProcessMaterial.new()
 pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
 pm.emission_box_extents=Vector3(9,1,9)
 pm.gravity=Vector3(1,-28,0)
 rain_node.process_material=pm
 rain_node.amount=850
 rain_node.lifetime=.8
 rain_node.draw_pass_1=BoxMesh.new()
 rain_node.draw_pass_1.size=Vector3(.007,.19,.007)
 rain_node.visibility_aabb=AABB(Vector3(-12,-12,-12),Vector3.ONE*24)
 add_child(rain_node)
func update_view(p,time,hour,weather,aerial=false):
 $Hills.visible=not aerial
 water.set_shader_parameter("aerial",float(aerial))
 water.set_shader_parameter("shoal",shoal)
 sea.position=Vector3(p.x,0,p.z)
 stream(Vector2(p.x,p.z))
 $Hills.position=p
 boat.position=v(MOORING,.026*sin(time*1.63))
 boat.rotation=Vector3(.011*sin(time*1.45),.21+.07*sin(time*.22),.018*sin(time*1.71))
 fisher.transform=boat.transform
 var flip=Transform3D(Basis.from_scale(Vector3(1,-1,1)),Vector3.ZERO)
 boat_mirror.transform=flip*boat.transform
 fisher_mirror.transform=flip*fisher.transform
 for j in flock.size():
  flock[j].position=Vector3(100+sin(time*.08)*80,13+sin(time+j)+j*.55,cos(time*.08)*80+j*2)
  flock[j].rotation.z=sin(time*3+j)*.3
 rain_node.position=p+Vector3.UP*7
 rain_node.emitting=weather==2
 var angle=(hour-5.1)*PI/13.6
 var day=smoothstep(-.15,.12,sin(angle))
 var noon=smoothstep(.08,.52,sin(angle))
 var sun=Vector3(cos(angle),max(.068,sin(angle)),.13).normalized()
 var top=Color("132443").lerp(Color("28648e"),day)
 var horizon=Color("435577").lerp(Color("eab498").lerp(Color("d0eceb"),noon),day)
 if weather==2:
  horizon=horizon.lerp(Color("87989c"),.69)
  top=top.lerp(Color("4b5b66"),.7)
  sun=Vector3.DOWN
 if day<.5 and weather!=2:
  sun=Vector3(-cos(angle),max(.14,-sin(angle)*.55),.24).normalized()
 for shader in [sky,water]:
  shader.set_shader_parameter("noon",noon)
  shader.set_shader_parameter("azimuth",atan2(.13,cos(angle)))
  shader.set_shader_parameter("rain",float(weather==2))
  shader.set_shader_parameter("day",day)
  shader.set_shader_parameter("top",top)
  shader.set_shader_parameter("horizon",horizon)
  shader.set_shader_parameter("sun",sun)
 $Hills.material_override.set_shader_parameter("day",day)
 env.fog_light_color=horizon
 env.fog_density=[.00049,.0031,.0022][weather]*(.29 if aerial else 1.)
 light.position=p+Vector3(sun.x,max(.34,sun.y),.2)
 light.look_at(p)
 light.light_energy=day*(.35 if weather==2 else 1.14)
 light.light_color=Color("ffcd89").lerp(Color.WHITE,noon)
 env.ambient_light_energy=.18+.26*day
