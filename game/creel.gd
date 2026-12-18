extends Node3D
const M=preload("res://model.gd")
const Fish=preload("res://fish_model.gd")
var cargo=Node3D.new()
var previous=[]
var capacity=0
var frame

func _ready():
 position=Vector3(0,.132,-1.858)
 add_child(cargo)

func build(large):
 if frame:frame.queue_free()
 var m=M.new(31)
 var rim=.254 if large else .18
 var cane=Color("b5864a")
 var dark=Color("59351d")
 m.box(Vector3(0,-.009,0),Vector3(.55,.022,.717),dark)
 for i in 28:
  m.box(Vector3(0,.005,i*.0245-.331),Vector3(.513,.009,.024),cane*m.rnd(.45,.7))
 for side in [-1,1]:
  var outer=.268*side
  var end=.351*side
  for row in (17 if large else 12):
   var y=.007+row*.0149
   var col=cane*m.rnd(.78,1.12)
   m.box(Vector3(outer,y,0),Vector3(.018,.0145,.71),col)
   m.box(Vector3(0,y,end),Vector3(.53,.0145,.018),col)
  for i in range(-8,9):
   var x=i*.029
   m.box(Vector3(x,rim*.5,end),Vector3(.009,rim,.021),dark)
  for i in range(-10,11):
   m.box(Vector3(outer,rim*.5,i*.032),Vector3(.022,rim,.011),dark)
  var a=Vector3(outer,rim,end)
  m.pole(a,Vector3(-outer,rim,end),.014,cane,.014,10)
  m.pole(a,Vector3(outer,rim,-end),.014,cane,.014,10)
  for k in [-1,1]:
   for j in range(4):
    var p=Vector3(outer,rim,k*(.314-.008*j))
    m.pole(p,p+Vector3.BACK*k*.006,.016,Color("205a53"),.016,8)
   m.pole(Vector3(outer,0,k*.35),Vector3(outer,rim,k*.35),.015,dark)
 frame=m.node(self)
 frame.name="Bamboo"
 frame.material_override=ShaderMaterial.new()
 frame.material_override.shader=preload("res://cane.gdshader")

func fill(items,limit):
 if limit!=capacity:
  capacity=limit
  build(limit>5)
 elif items==previous:return
 previous=items.duplicate(true)
 for child in cargo.get_children():
  cargo.remove_child(child)
  child.queue_free()
 for i in items.size():
  var entry=items[i]
  var id=int(entry[0])
  var length_m=clampf(.354*pow(maxf(.05,entry[1]),.31),.224,.478)
  var fish=MeshInstance3D.new()
  fish.mesh=Fish.mesh(id,true)
  var s=length_m/2.096
  var side=1. if i%2==0 else -1.
  var row=i%4
  var layer=floori(i/4.)
  var height=s*Fish.WIDTH[id]
  fish.position=Vector3(side*.109*s+sin(i*3.4)*.007,.014+height+layer*.078,(row-1.5)*.166+.007*sin(i*3.))
  fish.basis=Basis(Vector3.UP,(PI if side<0 else 0.)+.087*sin(2.*i+.9))*Basis(Vector3.RIGHT,-PI*.5+.09*cos(i))*Basis.from_scale(Vector3.ONE*s)
  cargo.add_child(fish)
