extends RefCounted
const M=preload("res://model.gd")
const DEPTH=[.248,.334,.205,.315,.147,.171,.263,.155]
const WIDTH=[.156,.194,.142,.196,.133,.128,.153,.171]
const BASE=["b4c4b9","aebac7","c6c7ac","c89142","948c5c","af985c","99a552","867b72"]
const BACK=["233e43","253341","435045","493622","373529","40392b","31452f","292831"]
const FINS=["c6512c","565b6b","b86839","bf5228","564530","71482d","b66b25","564349"]
static var cache={}

# Mesh geometry is shared. Storage fish use a stationary material and fewer rings.
static func mesh(id,stored=false):
 var key=id+int(stored)*8
 if cache.has(key):return cache[key]
 var shape=build(id,stored).mesh()
 var material=ShaderMaterial.new()
 material.shader=preload("res://swim.gdshader")
 material.set_shader_parameter("species",int(id))
 material.set_shader_parameter("motion",0. if stored else 1.)
 shape.surface_set_material(0,material)
 cache[key]=shape
 return shape

static func profile(id,u):
 var long_body=id in [4,5,7]
 var taper=pow(maxf(0.,sin(PI*u)),.62 if long_body else .75)
 var rise=smoothstep(0.,.65,u)
 var head=smoothstep(.64,1.,u)
 var height=taper*(.64+.41*rise)+.235*(1.-u)+.174*head
 var width=taper*(.58+.46*rise)+.115*(1.-u)+.174*head
 if long_body:
  width+=.3*smoothstep(.56,.85,u)*(1.-smoothstep(.9,1.,u))
  height*=1.-.15*head
 if id==1:height+=.12*exp(-pow(abs(u-.67)*7.,2.))
 var line=.022*taper+([-.016,.055,-.044,-.061,.013,.008,-.013,-.021][id])*head
 return Vector3(height*DEPTH[id],width*WIDTH[id],line)

static func surface(id,u,a):
 var r=profile(id,u)
 return Vector3(-.755+1.655*u,r.z+r.x*sin(a),r.y*cos(a))

static func build(id,stored):
 var m=M.new(79+id)
 var h=DEPTH[id]
 var flank=Color(BASE[id])
 var fin=Color(FINS[id])
 var back=Color(BACK[id])
 var steps=22 if stored else 48
 var sides=14 if stored else 32
 var prior=[]
 # Smooth longitudinal contours with a silvery belly and darker shoulder.
 for k in range(steps+1):
  var row=[]
  var u=float(k)/steps
  for j in sides:
   var a=j*TAU/sides
   var p=surface(id,u,a)
   var tangent=surface(id,minf(1.,u+.003),a)-surface(id,maxf(0.,u-.003),a)
   var normal=tangent.cross(surface(id,u,a+.01)-surface(id,u,a-.01)).normalized()
   var col=flank.lerp(back,smoothstep(.02,.96,sin(a))*.96)
   col=col.lerp(Color("fff1d7"),smoothstep(.11,.91,-sin(a))*.95)
   col=col.lerp(back,.27*smoothstep(.7,.98,u))
   row.append([p,normal,col])
  if k>0:
   for j in sides:
    var n=(j+1)%sides
    for v in [prior[j],prior[n],row[j],row[j],prior[n],row[n]]:
     m.st.set_color(v[2])
     m.st.set_normal(v[1])
     m.st.add_vertex(v[0])
  prior=row
 var rounded=id in [4,5,6,7]
 var n_rays=16 if stored else 32
 var previous=[]
 for i in range(n_rays+1):
  var s=2.*i/n_rays-1.
  var length=.118+.282*sqrt(maxf(0.,1.-s*s)) if rounded else .225+.161*pow(abs(s),1.65)
  length+=.006*sin(i*2.27)
  var end=Vector3(-.731-length,s*(.198 if rounded else .288),sin(s*5.)*.018)
  var root=Vector3(-.704,s*h*.24,0)
  var mid=root.lerp(end,.54)+Vector3(0,0,.012)
  if i>0:
   m.quad(previous[0],root,mid,previous[1],fin*.76)
   m.quad(previous[1],mid,end,previous[2],fin.lightened(.048))
   if not stored:m.pole(root,end,.0038,fin.darkened(.28),.0012,4)
  previous=[root,mid,end]
 for sign_y in [1,-1]:
  var edge=[]
  for j in range(25):
   var t=j/24.
   var u=lerp(.046 if rounded else (.145 if id==3 else .29),.69 if rounded or id in [3,6] else .585,t)
   if sign_y<0:u=lerp(.105,.46 if id in [4,5,7] else .239,t)
   var r=profile(id,u)
   var base=Vector3(-.755+1.655*u,r.z+sign_y*r.x*.91,0)
   var rise=(.069 if rounded else .144)*(.28+.84*t)+.034*sin(PI*t)
   if sign_y<0:rise*=.75
   rise+=.005*sin(j*2.12)
   if id==6:rise+=.038*(j%2)
   var top=base+Vector3(-.128,sign_y*rise,.008*sin(t*6.))
   if j>0:
    m.quad(edge[0],base,top,edge[1],fin*(.82 if j%2 else .97))
    if not stored:m.pole(base,top,.0035,fin.darkened(.4),.001,4)
   edge=[base,top]
 for side in [-1,1]:
  var z=Vector3.BACK*side
  var eye=surface(id,.847,.38)
  eye.z*=side
  var radius=.028 if id==7 else .046
  for layer in [[0.,1.14,"231e16"],[.007,1.,"e3ae52"],[.014,.68,"090e16"],[.024,.19,"ffffef"]]:
   var offset=Vector3(.011,.013,0) if layer[1]<.3 else Vector3.ZERO
   m.ball(eye+z*layer[0]+offset,Vector3(radius,radius,.015)*layer[1],Color(layer[2]),8 if stored else 16)
  var arc=[]
  var sizes=[]
  for j in 15:
   var a=(j-7.)*.148
   var point=surface(id,.739-.067*cos(a),a)
   point.z=(point.z+.003)*side
   arc.append(point)
   sizes.append(.005)
  m.tube(arc,sizes,back,5)
  for j in arc.size():arc[j]+=Vector3(.013,0,side*.001)
  m.tube(arc,sizes,flank.lightened(.29),5)
  for pelvic in [false,true]:
   var base=surface(id,.43 if pelvic else .677,-1.1 if pelvic else -.26)
   base.z*=side
   var prev=base
   for j in 13:
    var t=j/12.
    var tip=base+Vector3(-.304+.17*t*t,-.037-.137*t,side*(.048+.064*sin(t*PI)))*(.73 if pelvic else 1.)
    if j:m.tri(base,prev,tip,fin*(.72 if j%2 else 1.))
    prev=tip
  var lip=profile(id,1.).z
  m.tube([Vector3(.921,lip,0),Vector3(.874,lip-.012,side*.046),Vector3(.765,lip-.027,side*.074)],[.007,.007,.002],Color("3c241d"),6)
  if id in [3,7]:
   for j in (3 if id==7 else 1):
    var reach=(.46-j*.11) if id==7 else .117
    var start=Vector3(.833,lip-.02,side*.062)
    m.tube([start,start+Vector3(-.056,-.019,side*reach*.27),start+Vector3(-reach*.52,-.089,side*reach*.52),start+Vector3(-reach,-.17,side*reach*.66)],[.009,.007,.004,.001],back,6)
 for s in [-1,1]:
  m.ball(Vector3(.897,profile(id,1.).z+s*.014,0),Vector3(.031,.016,.041),flank.darkened(.24))
 return m
