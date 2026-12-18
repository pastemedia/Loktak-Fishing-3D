extends Node3D
const MeshBuilder=preload("res://model.gd")
const BEAM=.436
const LENGTH=3.15
const SEAT=Vector3(0,.363,-.85)
const TEAL=Color("229b93")
const PLUM=Color("703a61")
const SKIN=Color("99522e")
var paddler=Node3D.new()
var torso=Node3D.new()
var paddle
var arms=[]
var hands=[]
var joints=[]
var mat
var timber
var splash=GPUParticles3D.new()
var phase=0.
var immersed=false
var tip=Vector3.ZERO

# Loft one shallow dugout through rounded cross sections. Keep the gunwale
# thickness independent of the taper towards the squared stem.
static func section(t,side):
 var z=t*LENGTH
 var width=BEAM-.105*t*t-.201*pow(t,6)
 var rail=.266+.036*t*t+.132*pow(t,8)
 var list=[]
 for p in [Vector2(.0,-.12),Vector2(.59,-.099),Vector2(.84,-.032),Vector2(.955,.096),Vector2(1.,rail-.009),Vector2(.985,rail)]:
  list.append(Vector3(p.x*width*side,p.y,z))
 list.append(Vector3((width-.034)*side,rail-.003,z))
 list.append(Vector3((width-.047)*side,.14+.08*pow(t,6),z))
 list.append(Vector3((width-.076)*side,.083,z))
 list.append(Vector3(.59*width*side,.066,z))
 list.append(Vector3(0,.06,z))
 return list

static func hull():
 var m=MeshBuilder.new()
 var grain=["352820","45342b","594133","7a5235","ae7943","c68e55","452f25","392921","34231d","594133"]
 for side in [-1,1]:
  var last=section(-1.,side)
  for j in range(1,57):
   var next=section(j/28.-1.,side)
   for k in 10:m.quad(last[k],last[k+1],next[k+1],next[k],Color(grain[k]))
   last=next
 for dir in [-1,1]:
  var edge=section(float(dir),1)
  for j in 5:
   var a=edge[j]
   var b=edge[j+1]
   m.quad(a,b,Vector3(-b.x,b.y,b.z),Vector3(-a.x,a.y,a.z),Color("986039"))
  m.box(Vector3(0,.31,dir*3.097),Vector3(.26,.235,.08),Color("704027"))
  m.box(Vector3(0,.422,dir*3.149),Vector3(.277,.054,.235),Color("bc814b"))
  for side in [-1,1]:
   m.pole(Vector3(side*.084,.448,dir*3.11),Vector3(side*.084,.457,dir*3.11),.013,Color("241e17"))
  for z in [.57,1.84,2.71]:
   var w=section(dir*z/LENGTH,1)[8].x
   m.box(Vector3(0,.085,z*dir),Vector3(2*w,.052,.082),Color("3e3029"))
 return m

static func ties():
 var m=MeshBuilder.new()
 # A painter secured around the raised bow, with the tail coiled inside.
 for j in 4:
  var z=-3.13+j*.024
  m.tube([Vector3(-.16,.395,z),Vector3(-.16,.46,z),Vector3(.16,.46,z),Vector3(.16,.395,z),Vector3(-.16,.395,z)],[.01,.01,.01,.01,.01],TEAL,8)
 var rope=[Vector3(.15,.43,-3.04),Vector3(.21,.29,-2.83),Vector3(.16,.106,-2.53)]
 var sizes=[.011,.011,.011]
 for i in 81:
  var a=i*PI/10.
  var r=.148-i*.0012
  rope.append(Vector3(r*cos(a),.082,-2.35+r*sin(a)))
  sizes.append(.01)
 m.tube(rope,sizes,TEAL,7)
 for z in [-1.34,-.87,.39,1.45]:
  for side in [-1,1]:
   for j in 4:
    var x=side*(section(z/LENGTH,1)[5].x-.039+j*.011)
    m.tube([Vector3(x,.282,z-.119),Vector3(x,.337,z-.101),Vector3(x,.34,z+.101),Vector3(x,.282,z+.119)],[.006,.006,.006,.006],Color("8d653c"),6)
 return m

static func blade():
 var m=MeshBuilder.new()
 var wood=Color("855133")
 m.pole(Vector3(0,.59,0),Vector3(0,-1.34,0),.022,wood,.026,16)
 var last=[]
 for p in [Vector2(1.22,.024),Vector2(1.31,.046),Vector2(1.44,.09),Vector2(1.82,.106),Vector2(1.91,.095),Vector2(1.944,.068),Vector2(1.96,.012),Vector2(1.961,0)]:
  var next=[]
  for i in 16:
   var a=TAU*i/16
   next.append(Vector3(p.y*cos(a),-p.x,(.014 if p.x<1.82 else .009)*sin(a)))
  if last:
   for i in 16:m.quad(last[i-1],last[i],next[i],next[i-1],wood)
  last=next
 return m

static func sitter():
 var m=MeshBuilder.new()
 for i in [-1,1]:
  var hip=Vector3(.105*i,.105,0)
  var knee=Vector3(.15*i,.132,-.39)
  var ankle=Vector3(.102*i,-.207,-.613)
  m.tube([hip,knee,ankle],[.105,.082,.043],Color("22242b"))
  m.ball(ankle+Vector3(0,-.04,-.048),Vector3(.044,.037,.116),Color("272223"))
 m.ball(Vector3(0,.078,0),Vector3(.203,.095,.187),Color("27232a"),16)
 return m

static func shirt_hat():
 var m=MeshBuilder.new()
 var path=[]
 var radii=[]
 for step in [Vector2(.105,.156),Vector2(.14,.212),Vector2(.186,.216),Vector2(.205,.195),Vector2(.24,.204),Vector2(.27,.184),Vector2(.44,.194),Vector2(.568,.228),Vector2(.608,.193),Vector2(.66,.083)]:
  path.append(Vector3(0,step.x,-step.x*.075))
  radii.append(step.y)
 m.tube(path,radii,PLUM,24,.72)
 m.pole(Vector3(0,.62,-.04),Vector3(0,.73,-.064),.078,SKIN,.07,16)
 m.ball(Vector3(0,.76,-.062),Vector3(.107,.145,.125),SKIN,16)
 m.ball(Vector3(0,.80,-.025),Vector3(.113,.103,.11),Color("241916"),16)
 for side in [-1,1]:
  m.ball(Vector3(.044*side,.754,-.179),Vector3(.013,.005,.005),Color("251817"))
  m.ball(Vector3(.103*side,.745,-.05),Vector3(.02,.032,.021),SKIN)
 m.ball(Vector3(.0,.724,-.181),Vector3(.015,.025,.018),SKIN)
 m.pole(Vector3(-.026,.685,-.17),Vector3(.026,.685,-.17),.004,Color("5d3022"))
 var center=Vector3(0,.742,-.058)
 var crown=center+Vector3.UP*.231
 m.pole(center,crown,.331,Color("e2af58"),.018,56)
 var reed=Color("995422")
 for j in 39:
  var t=j/39.
  var r=lerp(.331,.018,t)
  var a=center.lerp(crown,t)
  m.pole(a,a+Vector3.UP*.003,r+.002,Color("8c541f")*m.rnd(.87,1.52),r+.001,48)
 for i in 32:
  var v=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/32)
  m.pole(center+v*.332,crown+v*.017,.0038,reed,.0019,5)
 for i in 32:
  for sign_dir in [-1,1]:
   var a=center+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/32)*.335
   for k in range(1,11):
    var b=center.lerp(crown,k*.08)+Vector3.RIGHT.rotated(Vector3.UP,(i+sign_dir*k*.59)*TAU/32)*(.335-.025*k)
    m.pole(a,b,.0025,Color("c2873b"),.0025,4)
    a=b
 m.pole(center-Vector3.UP*.008,center,.334,Color("703d19"),.334,56)
 m.pole(crown,crown+Vector3.UP*.014,.025,reed)
 return m

func _ready():
 timber=ShaderMaterial.new()
 timber.shader=preload("res://timber.gdshader")
 timber.set_shader_parameter("boards",preload("res://materials/rough_wood.jpg"))
 timber.set_shader_parameter("bumps",preload("res://materials/wood_normal.jpg"))
 var boat=hull().node(self)
 boat.name="Dugout"
 boat.material_override=timber
 var seats=MeshBuilder.new()
 for z in [-1.34,-.87,.39,1.45]:
  seats.box(Vector3(0,.302,z),Vector3(section(z/LENGTH,1)[5].x*2+.044,.056,.212),Color("d29d62"))
 seats.node(self).material_override=timber
 ties().node(self)
 var cloth=MeshBuilder.new()
 cloth.box(Vector3.ZERO,Vector3(.561,.041,.612),Color.WHITE)
 mat=cloth.node(self,SEAT-Vector3.UP*.012+Vector3.FORWARD*.13)
 mat.material_override=ShaderMaterial.new()
 mat.material_override.shader=preload("res://mat.gdshader")
 add_child(paddler)
 paddler.position=SEAT
 sitter().node(paddler)
 paddler.add_child(torso)
 var fabric=ShaderMaterial.new()
 fabric.shader=preload("res://cloth.gdshader")
 fabric.set_shader_parameter("weave",preload("res://materials/leather.jpg"))
 shirt_hat().node(torso).material_override=fabric
 paddle=blade().node(self)
 paddle.material_override=timber
 for side in [-1,1]:
  for i in 2:
   var sleeve=MeshBuilder.new()
   sleeve.pole(Vector3.ZERO,Vector3.FORWARD,.075 if not i else .067,PLUM,.066 if not i else .046,16)
   arms.append(sleeve.node(paddler))
   arms.back().material_override=fabric
  var elbow=MeshBuilder.new()
  elbow.ball(Vector3.ZERO,Vector3.ONE*.069,PLUM,12)
  joints.append(elbow.node(paddler))
  joints.back().material_override=fabric
  var hand=MeshBuilder.new()
  hand.ball(Vector3.ZERO,Vector3(.041,.057,.04),SKIN,12)
  hands.append(hand.node(paddler))
 var pm=ParticleProcessMaterial.new()
 pm.direction=Vector3.UP
 pm.spread=48.
 pm.gravity=Vector3(0,-7,0)
 pm.initial_velocity_min=.4
 pm.initial_velocity_max=1.35
 splash.process_material=pm
 splash.amount=37
 splash.local_coords=false
 splash.lifetime=.32
 splash.draw_pass_1=SphereMesh.new()
 splash.draw_pass_1.radius=.011
 splash.draw_pass_1.height=.036
 splash.draw_pass_1.radial_segments=5
 splash.draw_pass_1.rings=2
 splash.emitting=false
 add_child(splash)

func limb(o,a,b):
 o.position=a
 o.basis=Basis(Quaternion(Vector3.FORWARD,(b-a).normalized())).scaled_local(Vector3(1,1,a.distance_to(b)))

var drive=0.
var effort=0.
var direction_sign=1.
var sweep=0.
var lean=0.

func stop():
 effort=0.
 drive=0.
 sweep=0.
 lean=0.
 phase=-1.15

# The catch starts forward. Only a submerged blade produces thrust.
func advance(dt,throttle,steer):
 var demand=maxf(abs(throttle),abs(steer)*.74)
 sweep=move_toward(sweep,steer,dt*4.5)
 effort=move_toward(effort,demand,dt*(3.7 if demand>effort else 2.6))
 if abs(throttle)>.04:direction_sign=sign(throttle)
 elif demand>.05:direction_sign=1.
 if effort>.01:
  phase=wrapf(phase+dt*direction_sign*(2.65+2.35*effort),-PI,PI)
 else:phase=-1.15
 drive=smoothstep(.12,.84,cos(phase))*effort
 lean=lerpf(lean,drive,1.-exp(-dt*7.))

func stroke(behind):
 var moving=effort>.01
 paddler.visible=behind
 paddle.visible=moving or behind
 var s=sin(phase)
 var c=cos(phase)
 var plunge=smoothstep(-.23,.76,c)*smoothstep(0.,.35,effort)
 torso.rotation=Vector3(.125*s*effort,-.29*s*effort,.085*lean)
 var upper=SEAT+Vector3(.33-.135*plunge,.663+.123*plunge,-.29+.155*s)
 var direction=Vector3(-1.,-.31-.72*plunge,.54*s+.31*sweep*plunge).normalized()
 paddle.position=upper
 paddle.basis=Basis(Quaternion(Vector3.DOWN,direction))*Basis(Vector3.UP,(1.-plunge)*1.16)
 tip=upper+direction*1.96
 immersed=moving and tip.y<0.
 splash.position=Vector3(tip.x,.034,tip.z)
 splash.emitting=immersed
 for i in 2:
  var target=upper-SEAT+direction*(.68 if i==0 else 0.)
  var shoulder=torso.basis*Vector3(-.18 if i==0 else .18,.552,-.04)
  var span=target-shoulder
  var outward=Vector3(-.85 if i==0 else .91,-.85,.52).slide(span.normalized()).normalized()
  var elbow=shoulder+span*.5+outward*sqrt(max(.001,.321*.321-.25*span.length_squared()))
  limb(arms[2*i],shoulder,elbow)
  limb(arms[2*i+1],elbow,target)
  joints[i].position=elbow
  hands[i].position=target
  hands[i].basis=paddle.basis
