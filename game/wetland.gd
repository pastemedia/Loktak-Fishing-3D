extends RefCounted
const M=preload("res://model.gd")

# Point on the crest of an athaphum. Leave a boat entrance between the ends.
static func crest(i,kind):
 var a=.29+(TAU-.58)*i/80.
 var d=Vector2(cos(a),sin(a))
 var r=1./pow(pow(abs(d.x),4.)+pow(abs(d.y),4.),.25) if kind==1 else 1.
 var jitter=1.+.032*sin(5*a+kind)+.019*sin(9*a)
 return d*Vector2(32.,[29.,24.,18.][kind])*r*jitter

static func enclosure(kind):
 var m=M.new(621+kind)
 var last=[]
 for i in 81:
  var v=crest(i,kind)
  var normal=(crest(i+1,kind)-crest(i-1,kind)).orthogonal().normalized()
  var p=Vector3(v.x,0,v.y)
  var n=Vector3(normal.x,0,normal.y)
  var w=1.39+.28*sin(i*.39)+m.rnd(-.17,.17)
  var h=.24+m.rnd(-.046,.08)
  var up=Vector3.UP*h
  var row=[p-n*w-Vector3.UP*.16,p-n*w*.82+up*.65,p+up,p+n*w*.85+up*.6,p+n*w-Vector3.UP*.16]
  if i>0:
   for k in 4:
    var col=Color(["38472a","719630","89a732","465820"][k])*m.rnd(.73,1.07)
    m.quad(last[k],last[k+1],row[k+1],row[k],col)
  last=row
  if i%13==0:
   m.pole(p-Vector3.UP*.25,p+Vector3(m.rnd(-.23,.23),m.rnd(1.1,2.8),.08),.041,Color("785636"),.022,5)
  for j in 10:
   var root=p+n*m.rnd(-1.,1.)+up*.52
   var b=Vector3(m.rnd(-.18,.18),m.rnd(.18,.61),m.rnd(-.17,.17))
   var side=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*.123
   m.tri(root-side,root+side,root+b,Color("96b434")*m.rnd(.5,1.03))
 return m.mesh()

# Hyacinth rosettes with folded blades and a lavender flower spike.
static func hyacinth():
 var m=M.new(29)
 for j in 9:
  var p=Vector3(m.rnd(-.63,.63),.012,m.rnd(-.51,.51))
  for i in 7:
   var dir=Vector3.RIGHT.rotated(Vector3.UP,2.4*i+j)
   var root=p+dir*.032
   var center=p+dir*m.rnd(.07,.155)+Vector3.UP*m.rnd(.05,.14)
   var tip=center+dir*.073+Vector3.UP*.041
   var side=dir.cross(Vector3.UP)*.068
   var col=Color("44761c").lerp(Color("b2cf42"),m.rnd(0.,1.))
   for sign_dir in [-1,1]:
    var edge=center+side*sign_dir+Vector3.UP*.026
    m.tri(root,center,edge,col*.77)
    m.tri(center,tip,edge,col)
  if j%4==0:
   m.pole(p,p+Vector3.UP*.31,.006,Color("5b8723"),.004,4)
   for k in 10:
    var a=p+Vector3.UP*(.19+k*.014)
    var d=Vector3.RIGHT.rotated(Vector3.UP,k*2.4)
    var tip=a+d*.044+Vector3.UP*.035
    var w=d.cross(Vector3.UP)*.024
    m.tri(a,tip-w,tip+w,Color("cc9ee6"))
    m.tri(a,tip,tip+w+Vector3.UP*.015,Color("f4dffe"))
 return m.mesh()

static func stakes():
 var m=M.new(334)
 for j in 5:
  var p=Vector3(j*.78-1.56,-.32,m.rnd(-.3,.3))
  var top=p+Vector3(m.rnd(-.27,.27),m.rnd(1.31,3.42),.15)
  m.pole(p,top,.045,Color("80552d"),.024,6)
  for h in [.32,.62,.81]:
   m.pole(p.lerp(top,h),p.lerp(top,h+.014),.044,Color("b58d59"),.044,5)
 return m.mesh()

static func house(kind):
 var m=M.new(311+kind)
 var roof=Color(["35806b","b55238","b4c3cc"][kind])
 m.box(Vector3(0,1.41,0),Vector3(7.4,3.05,4.68),Color("e2d2af"))
 m.box(Vector3(0,.18,0),Vector3(7.6,.5,4.85),Color("645141"))
 for i in [-1,1]:
  m.tri(Vector3(i*3.7,2.93,2.34),Vector3(i*3.7,2.93,-2.34),Vector3(i*3.7,4.18,0),Color("e1be93"))
  for j in 24:
   var a=Vector3(-4.12+j*.344,4.21,0)
   var side=Vector3.RIGHT*.345
   var run=Vector3(0,-1.54,i*2.94)
   m.quad(a,a+side,a+side+run,a+run,roof*m.rnd(.78,1.08))
  for j in [-1,1]:
   m.box(Vector3(j*2.31,1.62,i*2.35),Vector3(1.45,1.16,.08),Color("29404a"))
   m.box(Vector3(j*2.31,1.62,i*2.4),Vector3(.067,1.19,.05),Color("d0c4a3"))
 m.box(Vector3(0,1.39,2.35),Vector3(1.14,2.23,.09),Color("53392a"))
 return m.mesh()

# Low wooded knolls. The footprint is checked against the mapped shore.
static func knoll():
 var m=M.new(488)
 var last=[]
 for j in 10:
  var r=1.-j*.109
  var row=[]
  for i in 33:
   var a=i*TAU/32
   var d=Vector3(cos(a),0,sin(a))
   var h=.34*pow(1.-r*r,1.55)*(1.+r*(.28*sin(a*3.)+.1*sin(8.*a)))
   var p=d*r+Vector3.UP*(h-.009)
   row.append(p)
   if j>0 and i>0:
    var col=Color("38572b").lerp(Color("8d9e45"),m.rnd(0.,.75))
    if j<=3 and sin(a*4.)>.64:col=Color("ad7946")
    m.quad(last[i-1],last[i],p,row[i-1],col)
   if i<32 and j>1 and m.rnd(0.,1.)<r*1.3:
    var size=m.rnd(.033,.083)
    var col=Color("17432e").lerp(Color("79933a"),m.rnd(.0,1.))
    if j==2 and i%9==1:col=Color("c65329")
    m.ball(p+Vector3.UP*size*.58,Vector3(size,size*m.rnd(.93,1.82),size),col,5)
  last=row
 return m.mesh()

# Small interlocking patches of free-floating plants. Canoes can push through them.
static func drift():
 var m=M.new(221)
 for j in 35:
  var angle=j*2.39996
  var spread=sqrt(float(j)/35.)
  var center=Vector3(sin(angle)*spread,.029+m.rnd(0.,.02),cos(angle)*spread*.47)
  var radius=m.rnd(.06,.21)
  var c=Color("345b20").lerp(Color("9eb331"),m.rnd(.0,.86))
  for k in 6:
   var a=Vector3.RIGHT.rotated(Vector3.UP,k*PI/3.)
   var b=a.rotated(Vector3.UP,PI/3.)
   m.tri(center+Vector3.UP*.043,center+a*radius,center+b*radius,c*m.rnd(.67,1.16))
 return m.mesh()
