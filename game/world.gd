extends Node3D
const M=preload("res://model.gd")
const Art=preload("res://art.gd")
const TILE=384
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
 place(3,v(p,-.11),r)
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
  place(0,v(t,.045),height,rng.randf()*TAU)
 if rng.randf()<.25:place(4,v(p-Vector2(r+.32,0)),1.,rng.randf()*TAU)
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
 reflect_object(terrain.node(self),350)
 for disk in data.patches:patch(Vector2(disk[0],disk[1]),disk[2])
func load_sector(key):
 rng.seed=hash(key)^824
 var root=Node3D.new()
 add_child(root)
 loaded[key]=root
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
    place(2,v(p+n*5,.36),rng.randf_range(.9,1.32),atan2(-n.x,-n.y))
 for disk in vegetation.get(key,[]):make_patch(Vector2(disk.x,disk.y),disk.z)
 for pos in [Vector2(10,16.7),Vector2(12,18.9),Vector2(14,6),Vector2(17,5),Vector2(20,22)]:
  if sector(pos)==key:place(4,v(pos),1.,rng.randf()*TAU)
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
  inst.visibility_range_end=[126,380,390,430,92,390,350][key.z]
  root.add_child(inst)
  if key.z in [1,2,3,6]:reflect_object(inst,180,root)
  if key.z in [0,4,5]:inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
 mat.ball(Vector3.ZERO,Vector3(1,.066,1),Color("51492a"),14)
 meshes=[Art.grass().mesh(),Art.tree().mesh(),Art.hut().mesh(),mat.mesh(),Art.lotus().mesh(),Art.crown(),Art.phum_shelter().mesh()]
 meshes[2].surface_set_material(0,hut_surface)
 var grass=ShaderMaterial.new()
 grass.shader=preload("res://reeds.gdshader")
 meshes[0].surface_set_material(0,grass)
 load_shore(data)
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
func update_view(p,time,hour,weather):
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
 env.fog_density=[.00087,.004,.0025][weather]
 light.position=p+Vector3(sun.x,max(.34,sun.y),.2)
 light.look_at(p)
 light.light_energy=day*(.35 if weather==2 else 1.14)
 light.light_color=Color("ffcd89").lerp(Color.WHITE,noon)
 env.ambient_light_energy=.27+.34*day
