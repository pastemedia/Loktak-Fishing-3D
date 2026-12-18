extends RefCounted
const M=preload("res://model.gd")
static func hut():
 var m=M.new()
 var timber=Color("684333")
 for x in [-2,0,2]:
  for z in [-2,2]:
   m.pole(Vector3(x,-.35,z),Vector3(x,3.3,z),.09,timber)
 for j in 28:
  m.box(Vector3(j*.18-2.43,.92,0),Vector3(.17,.12,5),Color("af8154")*m.rnd(.7,1.))
 m.box(Vector3(0,2.04,-.4),Vector3(4.2,2.2,3.1),Color("c49862"))
 for i in 39:
  m.box(Vector3(i*.11-2.09,2.04,1.16),Vector3(.09,2.2,.04),Color("bd905c")*m.rnd(.7,1.15))
 for x in [-1.3,1.3,0]:
  m.box(Vector3(x,2.03,1.2),Vector3(.84,1. if x else 2.1,.06),Color("342820"))
  if x:
   m.box(Vector3(x,2.03,1.24),Vector3(.065,1.,.04),timber)
 for i in [-1,1]:
  for j in 40:
   var a=Vector3(-2.8+j*.14,4.23,0)
   var b=Vector3(0,-1.18,i*2.86)
   var u=Vector3.RIGHT*.141
   m.quad(a,a+b,a+b+u,a+u,Color("734734")*m.rnd(.72,1.18))
  for z in [1.3,1.95,2.42]:
   m.pole(Vector3(2.3*i,.92,z),Vector3(2.3*i,1.8,z),.04,timber)
  m.pole(Vector3(2.3*i,1.7,1.2),Vector3(2.3*i,1.7,2.5),.045,timber)
 return m
static func grass():
 var m=M.new()
 for j in 94:
  var a=Vector3(m.rnd(-.95,.95),0,m.rnd(-.95,.95))
  var b=Vector3(m.rnd(-.2,.2),m.rnd(.2,1.1),m.rnd(-.2,.2))
  var u=Vector3(m.rnd(-.055,.055),0,m.rnd(-.055,.055))
  m.tri(a-u,a+u,a+b,Color("a4b943").lerp(Color("365a31"),m.rnd(0,1)))
 return m
static func tree():
 var m=M.new()
 m.pole(Vector3.ZERO,Vector3.UP*4,.19,Color("523826"),.09)
 for j in 10:
  var p=Vector3(m.rnd(-1.6,1.6),m.rnd(3,6),m.rnd(-1.6,1.6))
  m.pole(Vector3.UP*2,p,.08,Color("544132"),.025)
  for k in 3:
   m.pole(p,p+Vector3(m.rnd(-1.,1.),m.rnd(.3,1.3),m.rnd(-1.,1.)),.035,Color("483a25"),.006,4)
 return m
static func crown():
 var m=M.new(29)
 for i in 112:
  var angle=i*2.39996
  var h=m.rnd(-1.,1.)
  var out=Vector3(cos(angle),0,sin(angle))
  var p=Vector3.UP*(5.1+h*2.15)+out*sqrt(1.-h*h)*m.rnd(.9,2.19)
  var right=out.cross(Vector3.UP)*m.rnd(.46,1.)
  var up=(Vector3.UP+out*m.rnd(-.9,.9)).normalized()*m.rnd(.63,1.25)
  var col=Color("e1eea4")*m.rnd(.53,1.12)
  m.st.set_color(col)
  m.st.set_normal((out+Vector3.UP*.6).normalized())
  for uv in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
   m.st.set_uv(Vector2(uv.x*.39+.028,uv.y*.64+.16))
   m.st.add_vertex(p+right*(uv.x*2.-1.)+up*(uv.y*2.-1.))
 var mesh=m.st.commit()
 var material=ShaderMaterial.new()
 material.shader=preload("res://leaves.gdshader")
 material.set_shader_parameter("leaves",preload("res://materials/leaves_diff.jpg"))
 material.set_shader_parameter("cutout",preload("res://materials/leaves_alpha.jpg"))
 mesh.surface_set_material(0,material)
 return mesh
static func fish(id):
 var m=M.new(79+id)
 var scales=Color(["a6b9a4","92a1ac","c9b68c","d59b48","847846","999257","9fa955","686b6c"][id])
 var fin=Color(["cd6038","59576b","d47b43","bb562a","513c2a","865436","c78132","584352"][id])
 var h=[.24,.32,.215,.3,.145,.164,.27,.19][id]
 var girth=[.154,.186,.142,.18,.127,.123,.16,.156][id]
 # Cross sections along the spine form a narrow tail root, a full belly and a tapered snout.
 var points=[]
 for k in 39:
  var u=k/38.
  var x=lerp(-.79,.91,u)
  var depth=.2*(1.-u)+pow(sin(PI*u),.78)*(.69+.43*u)
  var section=[]
  for j in 24:
   var angle=j*TAU/24
   var v=sin(angle)
   var y=h*depth*v+sin(PI*u)*.016
   var z=cos(angle)*girth*depth
   section.append(Vector3(x,y,z))
  points.append(section)
 for k in 38:
  for j in 24:
   var next=(j+1)%24
   var v=sin((j+.5)*TAU/24)
   var shade=scales.lerp(Color("f7efda"),smoothstep(.15,.93,-v)*.91)
   shade=shade.lerp(Color("122e34"),smoothstep(-.04,1.,v)*.79)
   if abs(v)<.095:shade=shade.darkened(.19)
   if id in [4,5,6] and k%6<2 and v>.05:shade=shade.darkened(.34)
   m.quad(points[k][j],points[k+1][j],points[k+1][next],points[k][next],shade)
 # Individual rays in the forked caudal fin and along the dorsal fin.
 for j in 24:
  var s=(j-12.)/12
  var b=s+1./12
  var color=fin*(.73 if j%2 else 1.)
  m.quad(Vector3(-.74,h*.27*s,0),Vector3(-.95-.21*s*s,s*.29,0),Vector3(-.95-.21*b*b,b*.29,0),Vector3(-.74,h*.27*b,0),color)
  var x=-.53+j*.027
  var y=h*(.66+.37*sin((x+.53)*2.7))
  var tip=Vector3(x-.09,y+.165*pow((j+1.)/25,.85),0)
  m.quad(Vector3(x,y-.08,0),tip,tip+Vector3(.028,.005,0),Vector3(x+.028,y-.08,0),color)
 for i in [-1,1]:
  for j in 10:
   var a=Vector3(.35,-h*.24,i*girth*.9)
   var b=Vector3(.014+j*.013,-h*(.39+j*.082),i*girth*1.38)
   m.tri(a,b,b+Vector3(.014,-h*.09,0),fin*(.69 if j%2 else .95))
  var eye=Vector3(.648,h*.24,i*girth*.61)
  m.ball(eye,Vector3(.055,.055,.025),Color("e8b65c"),12)
  m.ball(eye+Vector3(0,0,i*.018),Vector3(.036,.036,.017),Color("0c1319"),12)
  m.ball(eye+Vector3(.012,.013,i*.034),Vector3.ONE*.009,Color.WHITE)
  for j in 11:
   var a=(j-5.5)*.17
   var b=a+.17
   var p=Vector3(.389-.045*cos(a),h*sin(a),i*girth*.94*cos(a))
   var q=Vector3(.389-.045*cos(b),h*sin(b),i*girth*.94*cos(b))
   m.pole(p,q,.008,scales.darkened(.57),.008,4)
  m.pole(Vector3(.905,-.006,0),Vector3(.754,-.019,i*girth*.43),.008,Color("54362b"))
  if id==7:m.pole(Vector3(.82,-.01,i*.044),Vector3(.48,-.22,i*.25),.006,Color("463529"),.002)
 return m
static func grip():
 var m=M.new()
 var hide=Color("43372c")
 var trim=Color("986239")
 var palm=Color("392f26")
 var textile=Color("234048")
 # All sections in metres, local y follows the rod shaft.
 m.tube([Vector3(.126,-.127,.034),Vector3(.081,-.078,.031),Vector3(.055,-.042,.016),Vector3(.044,-.01,.004),Vector3(.041,.023,-.002),Vector3(.034,.043,0),Vector3(.03,.051,0)],[.043,.041,.037,.036,.034,.021,.003],hide,22,.88)
 for j in 4:
  var y=.035-j*.024
  var r=.0128-j*.00044
  var points=[Vector3(.049,y-.008,-.006),Vector3(.03,y,-.022),Vector3(.001,y,-.032),Vector3(-.022,y,-.024),Vector3(-.032,y,-.009),Vector3(-.031,y,.011),Vector3(-.019,y,.026),Vector3(-.007,y,.03),Vector3(-.003,y,.031)]
  m.tube(points,[r*1.35,r*1.33,r*1.23,r*1.12,r*1.1,r,r*.96,r*.75,.001],palm.lightened(.019*j),14)
  m.tube([points[4]+Vector3(-r,.001,0),points[5]+Vector3(-r,.001,0),points[6]+Vector3(-r*.5,0,r*.83)],[.0007,.0007,.0007],trim,6)
 m.tube([Vector3(.069,-.05,.016),Vector3(.049,-.019,.031),Vector3(.036,.009,.036),Vector3(.015,.024,.036),Vector3(-.002,.04,.033),Vector3(-.01,.045,.03),Vector3(-.014,.046,.029)],[.022,.023,.019,.017,.015,.012,.002],hide.lightened(.05),22)
 m.tube([Vector3(.059,-.02,.053),Vector3(.039,.01,.053),Vector3(.019,.025,.052),Vector3(.004,.04,.047),Vector3(-.007,.049,.039)],[.001,.001,.001,.001,.0006],trim,8)
 var a=Vector3(.077,-.068,.032)
 var dir=Vector3(.83,-1,.7).normalized()
 m.tube([a-dir*.012,a,a+dir*.009,a+dir*.021,a+dir*.033],[.042,.047,.046,.046,.041],Color("172628"),20)
 m.tube([a,a+dir*.003],[.0474,.0474],trim,20)
 m.tube([a+dir*.024,a+dir*.033,a+dir*.04,a+dir*.048,a+dir*.058,a+dir*.14,a+dir*.26],[.04,.052,.055,.052,.056,.066,.074],textile,20)
 return m
static func lotus():
 var m=M.new(907)
 for j in 16:
  var p=Vector3(m.rnd(-1.6,1.6),.027+j*.001,m.rnd(-1.5,1.5))
  var leaf=Color("21563c").lerp(Color("8ba93e"),m.rnd(0,1))
  var radius=m.rnd(.14,.32)
  var turn=m.rnd(0,TAU)
  var rise=m.rnd(.014,.061)
  for k in range(1,24):
   var a=Vector3.RIGHT.rotated(Vector3.UP,turn+k*TAU/24)
   var b=a.rotated(Vector3.UP,TAU/24)
   var rim1=p+a*radius+Vector3.UP*(rise+.013*sin(k*TAU/6))
   var rim2=p+b*radius+Vector3.UP*(rise+.013*sin((k+1)*TAU/6))
   m.tri(p,rim1,rim2,leaf*m.rnd(.83,1.04))
   if k%2==1:
    m.tri(p+Vector3.UP*.002,rim1.lerp(p,.1)+Vector3.UP*.002,rim1.lerp(rim2,.09).lerp(p,.1)+Vector3.UP*.002,leaf.lightened(.13))
  if j%4==0:
   var bud=p+Vector3.UP*m.rnd(.105,.24)
   m.pole(p,bud,.008,Color("426936"))
   for k in 18:
    var d=Vector3.RIGHT.rotated(Vector3.UP,k*2.39996)
    var w=d.cross(Vector3.UP)*.041
    var prev=bud
    var old=Vector3.ZERO
    var u=k/18.
    for q in range(1,6):
     var f=q/5.
     var mid=bud+d*(.155-.12*u)*sin(f*1.55)+Vector3.UP*(.074+.094*u)*f*f
     var side=w*pow(sin(f*PI*.999),.68)
     var tint=Color("fff0ca").lerp(Color("f55683"),f*f)
     m.quad(prev-old,mid-side,mid+side,prev+old,tint)
     old=side
     prev=mid
   m.ball(bud+Vector3.UP*.064,Vector3(.032,.042,.032),Color("ffcf38"),8)
 return m

static func landing():
 var m=hut()
 var bamboo=Color("bb854b")
 for side in [-1,1]:
  var z=side*2.87
  m.pole(Vector3(-2.84,3.05,z),Vector3(2.84,3.05,z),.065,bamboo)
  var x=side*2.11
  m.tri(Vector3(x,3,z),Vector3(x,3,-z),Vector3(x,4.18,0),Color("794226"))
  m.pole(Vector3(x,.9,2.5),Vector3(-x,2,2.5),.04,bamboo)
 for j in 7:
  var x=-2.2+j*.71
  var y=2.83-.27*sin(j*PI/6.)
  var p=Vector3(x,y,2.68)
  m.tri(p,p+Vector3(.31,-.5,.08),p+Vector3.RIGHT*.59,Color(["e14927","ffd976","318f94"][j%3]))
 for x in [-2.4,2.4]:
  m.pole(Vector3(x,-.4,3.5),Vector3(x,1.7,3.5),.073,bamboo)
  m.pole(Vector3(x,1.65,3.5),Vector3(x,1.72,2),.031,bamboo)
 return m

# A seated angler. Model origin is level with the canoe floor at the seat.
static func angler():
 var m=M.new()
 m.box(Vector3(0,.294,.37),Vector3(.695,.058,.28),Color("ad8255"))
 var indigo=Color("263442")
 var shirt=Color("af5540")
 var skin=Color("804832")
 var straw=Color("d5b175")
 var up=Vector3.UP
 for i in [-1,1]:
  var hip=Vector3(i*.107,.425,.37)
  var knee=Vector3(i*.145,.445,-.04)
  var ankle=Vector3(i*.116,.128,-.237)
  m.tube([hip,knee,ankle],[.105,.088,.054],indigo)
  m.ball(ankle+Vector3(0,-.036,-.06),Vector3(.063,.048,.13),Color("342621"))
  var shoulder=Vector3(.193*i,.874,.24)
  var elbow=Vector3(.23*i,.65,.05)
  var hand=Vector3(-.08+.145*i,.715+i*.037,-.22-i*.064)
  m.tube([shoulder+Vector3(0,-.013,0),elbow,hand],[.084,.067,.041],shirt,14)
  m.ball(shoulder,Vector3(.087,.088,.085),shirt,12)
  m.ball(hand,Vector3(.047,.054,.059),skin,10)
 m.tube([Vector3(0,.35,.38),Vector3(0,.51,.33),Vector3(0,.74,.29),Vector3(0,.886,.238),Vector3(0,.96,.224)],[.181,.175,.207,.208,.098],shirt,18,.76)
 m.pole(Vector3(0,.87,.23),Vector3(0,1.067,.208),.073,skin)
 m.ball(Vector3(0,1.078,.189),Vector3(.108,.149,.12),skin,16)
 m.ball(Vector3(0,1.13,.224),Vector3(.117,.106,.115),Color("221c16"),16)
 var hat=Vector3(0,1.136,.184)
 m.pole(hat,hat+up*.161,.279,straw,.03,32)
 m.pole(hat-up*.011,hat,.281,Color("71482b"),.281,32)
 for i in 7:
  m.pole(hat+up*(.023*i),hat+up*(.023*i+.004),.282-.035*i,Color("ae8646"),.279-.035*i,32)
 var handle=Vector3(-.38,.638,-.10)
 var tip=Vector3(3.31,1.56,-1.74)
 m.pole(handle,tip,.018,Color("9e723e"),.004,10)
 m.pole(tip,Vector3(3.66,.02,-1.79),.003,Color("ddddcb"))
 for i in 19:
  var p=Vector3(0,.044+i*.025,1.28)
  m.pole(p,p+up*.026,.222+i*.003,Color("93633a")*m.rnd(.64,1.15),.23+i*.003,18)
 m.pole(Vector3(0,.52,1.28),Vector3(0,.526,1.28),.261,Color("2c2215"),.261,20)
 return m

# A small fishing shelter and raised watch platform on a floating island.
static func phum_shelter():
 var m=M.new()
 var cane=Color("996338")
 var reed=Color("b28d55")
 var shadow=Color("473121")
 for i in [-1,1]:
  for z in [-1.36,1.36]:
   m.pole(Vector3(i*2.3,-.31,z),Vector3(i*2.3,2.28,z),.071,cane,.048,7)
  m.box(Vector3(i*2.26,1.19,0),Vector3(.09,2.,2.7),reed)
  m.tri(Vector3(2.26*i,2.17,-1.36),Vector3(2.26*i,2.17,1.36),Vector3(2.26*i,3.31,0),reed)
  for j in 36:
   var x=-2.78+j*.155
   var base=Vector3(x,3.39,0)
   var edge=Vector3(x,m.rnd(1.94,2.09),i*m.rnd(1.89,2.))
   var step=Vector3.RIGHT*.167
   m.quad(base,edge,edge+step,base+step,Color("765334")*m.rnd(.74,1.2))
   m.pole(edge,edge+Vector3(i*.015,-.105,i*.037),.044,reed,.025,4)
  m.pole(Vector3(-2.74,2.61,i*1.19),Vector3(2.76,2.61,i*1.19),.032,cane)
 m.box(Vector3(0,.17,.33),Vector3(4.92,.17,3.9),shadow)
 m.box(Vector3(0,1.19,-1.33),Vector3(4.5,2.,.07),reed)
 for j in 33:
  var x=-2.17+j*.136
  if abs(x+.61)<.44:continue
  m.box(Vector3(x,1.19,1.33),Vector3(.135,2.,.08),reed*m.rnd(.68,1.05))
 m.box(Vector3(-.61,1.14,1.12),Vector3(.97,1.88,.06),Color("201c16"))
 for y in [.39,1.13,1.98]:
  m.pole(Vector3(-.13,y,1.39),Vector3(2.29,y,1.39),.022,cane)
 var tower=Vector3(3.85,0,-.39)
 for i in [-1,1]:
  for k in [-1,1]:
   m.pole(tower+Vector3(i*.8,-.22,k*.8),tower+Vector3(i*.56,4.41,k*.56),.054,cane,.037,6)
   m.pole(tower+Vector3(i*.8,.18,k*.8),tower+Vector3(-i*.63,2.83,k*.63),.032,cane,.03,5)
   if i!=1:continue
   var a=tower+Vector3(i*.97,4.28,k*.97)
   m.tri(a,tower+Vector3(-i*.97,4.28,k*.97),tower+Vector3.UP*5.05,shadow)
   m.tri(tower+Vector3(k*.97,4.28,.97),tower+Vector3(k*.97,4.28,-.97),tower+Vector3.UP*5.05,shadow)
  m.pole(tower+Vector3(i*.28,.05,2.16),tower+Vector3(i*.28,3.2,.48),.032,cane)
  m.pole(tower+Vector3(i*.61,3.63,-.61),tower+Vector3(i*.61,3.63,.61),.032,cane)
 m.box(tower+Vector3.UP*2.9,Vector3(1.57,.13,1.57),cane)
 for j in 10:
  var p=tower+Vector3(0,.27+j*.284,2.04-j*.151)
  m.pole(p-Vector3.RIGHT*.31,p+Vector3.RIGHT*.31,.025,reed)
 return m
