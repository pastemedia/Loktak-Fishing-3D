extends RefCounted
var st=SurfaceTool.new()
var rng=RandomNumberGenerator.new()
func _init(seed_value=3):
 rng.seed=seed_value
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
func rnd(a,b):
 return rng.randf_range(a,b)
func tri(a,b,c,col):
 var normal=(c-a).cross(b-a).normalized()
 st.set_normal(normal)
 st.set_color(col)
 for v in [a,b,c]:
  st.add_vertex(v)
func quad(a,b,c,d,col):
 tri(a,b,c,col)
 tri(c,d,a,col)
func box(p,s,c):
 var a=Vector3(s.x*.5,0,0)
 var b=Vector3(0,s.y*.5,0)
 var d=Vector3(0,0,s.z*.5)
 for i in [-1,1]:
  var x=a*i
  var y=b*i
  var z=d*i
  quad(p+x+y-z,p+x-y-z,p+x-y+z,p+x+y+z,c)
  quad(p+y-x+z,p+y-x-z,p+y+x-z,p+y+x+z,c)
  quad(p+z+x-y,p+z-x-y,p+z-x+y,p+z+x+y,c)
func pole(a,b,r,c,end=-1.,sides=6):
 var w=(b-a).normalized()
 var u=w.cross(Vector3.RIGHT if abs(w.x)<.9 else Vector3.UP).normalized()
 var v=w.cross(u)
 var e=r if end<0 else end
 for i in sides:
  var x=u.rotated(w,TAU*i/sides)
  var y=u.rotated(w,TAU*(i+1)/sides)
  quad(a+x*r,b+x*e,b+y*e,a+y*r,c)
  tri(b,b+x*e,b+y*e,c)
func ball(p,s,c,count=8):
 for i in count:
  var u=Vector3(cos(i*TAU/count),0,sin(i*TAU/count))
  var v=u.rotated(Vector3.UP,-TAU/count)
  for j in 5:
   var a=-PI/2+j*PI/5
   var b=a+PI/5
   quad(p+(u*cos(a)+Vector3.UP*sin(a))*s,p+(v*cos(a)+Vector3.UP*sin(a))*s,p+(v*cos(b)+Vector3.UP*sin(b))*s,p+(u*cos(b)+Vector3.UP*sin(b))*s,c)
func mesh():
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.roughness=.86
 st.set_material(m)
 return st.commit()
func node(parent,p=Vector3.ZERO):
 var o=MeshInstance3D.new()
 o.mesh=mesh()
 parent.add_child(o)
 o.position=p
 return o

# Round, smoothly shaded sections for the foreground glove and cord.
func tube(path,radii,col,steps=12,flatten=1.):
 var previous=[]
 var normals=[]
 var u=Vector3.RIGHT
 for k in path.size():
  var axis=(path[min(k+1,path.size()-1)]-path[max(0,k-1)]).normalized()
  if abs(axis.dot(u))>.98:u=Vector3.UP
  u=(u-axis*axis.dot(u)).normalized()
  var v=axis.cross(u)
  var next=[]
  var shade=[]
  for i in steps:
   var a=TAU*i/steps
   next.append(path[k]+(u*cos(a)+v*sin(a)*flatten)*radii[k])
   shade.append((u*cos(a)+v*sin(a)/flatten).normalized())
  if k>0:
   st.set_color(col)
   for i in steps:
    var j=(i+1)%steps
    for idx in [i,i+steps,j,j,i+steps,j+steps]:
     st.set_normal(normals[idx] if idx<steps else shade[idx-steps])
     st.add_vertex(previous[idx] if idx<steps else next[idx-steps])
  previous=next
  normals=shade
