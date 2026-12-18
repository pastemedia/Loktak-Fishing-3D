extends Control
const F=preload("res://fishing.gd")
const INK=Color("092730")
const PAPER=Color("fffae9")
const GOLD=Color("ffcf77")
const MINT=Color("5bedd7")
const CORAL=Color("ff7558")
var ui
var g
var f
var cached_center=Vector2.INF
var islands=[]
var disks=[]
var radius=77.
var scale_m=1.65
func setup(layer):
 ui=layer
 g=ui.game
 f=g.fish
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func text_at(s,p,sz=19,col=PAPER):
 var w=ui.bold.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
 draw_string(ui.bold,p+Vector2(-w*.5,sz*.35),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func ring(p,r,c,w=2.):
 draw_arc(p,r,0.,TAU,72,c,w,true)
func map_at(center):
 # Keep north up. Only reclip land after the boat travels a metre.
 if cached_center.distance_to(g.pos())>1.:
  cached_center=g.pos()
  var circle=PackedVector2Array()
  for i in 64:circle.append(cached_center+Vector2.RIGHT.rotated(TAU*i/64)*(radius/scale_m))
  islands.clear()
  for poly in g.lake.land_near(cached_center):
   for island in Geometry2D.intersect_polygons(circle,poly):
    var points=PackedVector2Array()
    for x in island:points.append(center+(x-cached_center)*scale_m)
    islands.append(points)
  disks.clear()
  for disk in g.lake.patches:
   var delta=(Vector2(disk.x,disk.y)-cached_center)*scale_m
   if delta.length()<radius:
    disks.append(Vector3(delta.x,delta.y,min(radius-delta.length(),disk.z*scale_m)))
  for pen in g.lake.near_pens(cached_center):
   for point in g.lake.pen_shapes[pen[2]]:
    var q=(pen[0]+point.rotated(-pen[3])*pen[1]-cached_center)*scale_m
    if q.length()<radius-2:disks.append(Vector3(q.x,q.y,2.7))
 draw_circle(center,radius+6,Color("05232ccb"),true,-1,true)
 draw_circle(center,radius,Color("19606a"),true,-1,true)
 for island in islands:
  draw_colored_polygon(island,Color("8b9e65"))
  draw_polyline(island,Color("cee09d"),1.5,true)
 for d in disks:draw_circle(center+Vector2(d.x,d.y),d.z,Color("7db564"))
 for i in [25,50]:ring(center,i,Color("ffffff25"),1.)
 var craft=(g.lake.MOORING-g.pos())*scale_m
 if craft.length()<radius-6:
  draw_line(center+craft-Vector2(1,5),center+craft+Vector2(1,5),Color("dfa883"),3.,true)
 var dock=(Vector2(0,13)-g.pos())*scale_m
 var station=center+dock.limit_length(radius-8.)
 draw_rect(Rect2(station-Vector2.ONE*4,Vector2.ONE*8),GOLD)
 if g.waypoint!=null:
  var mark=center+((g.waypoint-g.pos())*scale_m).limit_length(radius-9.)
  draw_circle(mark,8,INK)
  draw_circle(mark,6,GOLD)
  draw_circle(mark,2,INK)
 var goal=center+((g.lake.shoal-g.pos())*scale_m).limit_length(radius-6)
 if g.lake.shoal.x>-9000:
  draw_circle(goal,3.8,MINT)
  ring(goal,6.+2.*sin(g.clock*4),MINT,1.3)
 var dir=Vector2(-sin(g.yaw+g.look),-cos(g.yaw+g.look))
 var facing=Vector2(-sin(g.yaw),-cos(g.yaw))
 draw_colored_polygon(PackedVector2Array([center,center+dir.rotated(-.51)*56,center+dir.rotated(.51)*56]),Color("fffce338"))
 draw_colored_polygon(PackedVector2Array([center+facing*12,center+facing.rotated(2.45)*10,center-facing*3,center+facing.rotated(-2.45)*10]),PAPER)
 ring(center,radius,Color("fff5daaa"),1.5)
 text_at("N",center+Vector2(0,-64),14)
func fish_symbol(p,c):
 var form=PackedVector2Array()
 for i in 30:
  form.append(p+Vector2(cos(TAU*i/30)*12,sin(TAU*i/30)*6))
 draw_colored_polygon(form,c)
 draw_colored_polygon(PackedVector2Array([p+Vector2(-8,0),p+Vector2(-17,7),p+Vector2(-17,-7)]),c)
 draw_circle(p+Vector2(6,-1),1.6,INK)
func pill(p,s,c=PAPER):
 var w=ui.bold.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+32
 var b=ui.style(INK,17)
 draw_style_box(b,Rect2(p-Vector2(w*.5,18),Vector2(w,36)))
 text_at(s,p,18,c)
func _draw():
 if not g or ui.page!="play":return
 var x=ui.center
 var t=g.clock
 var idle=f.state==F.IDLE
 if idle:
  map_at(Vector2(123,122))
  var pad=Vector2(138,508)
  draw_circle(pad,86,Color("082a364e"),true,-1,true)
  ring(pad,85,Color("fff7e681"))
  for i in 4:
   var a=Vector2.UP.rotated(i*PI*.5)
   draw_polyline(PackedVector2Array([pad+a*63+a.orthogonal()*7,pad+a*70,pad+a*63-a.orthogonal()*7]),PAPER,2.5,true)
  var knob=pad+(Vector2(g.stick.x,-1).normalized() if g.cruising else g.stick)*48
  draw_circle(knob,31,Color("fff6dcbd"),true,-1,true)
  ring(knob,35,Color("fff6dc70"))
  var point=g.lake.v(g.lake.shoal,.1)
  if g.lake.shoal.x>-9000 and g.camera.is_position_in_frustum(point):
   var h=g.camera.unproject_position(point)
   if h.y>140 and h.y<520 and h.x>190 and h.x<2*x-190:
    var tag=h-Vector2(0,53+3*sin(t*3))
    draw_line(tag,h,Color("ffffffab"),1.4,true)
    draw_circle(h,3,MINT)
    draw_circle(tag,24,INK,true,-1,true)
    ring(tag,22,MINT)
    fish_symbol(tag,MINT)
 if f.state==F.POWER:
  var school=g.lake.v(g.lake.shoal,.04)
  if g.lake.shoal.x>-9000 and g.camera.is_position_in_frustum(school):
   var target=g.camera.unproject_position(school)
   ring(target,34,INK,4)
   ring(target,34,MINT,2)
 if f.state in [F.POWER,F.WAIT,F.STRIKE,F.FIGHT]:
  var aim=f.state==F.POWER
  var world=g.lake.v(g.preview,.04) if aim else g.bob.position
  if g.camera.is_position_in_frustum(world):
   var p=g.camera.unproject_position(world)
   var radius_px=22.+sin(t*5.)*3
   var col=MINT if f.on_school else PAPER
   if aim:
    col=CORAL if not g.accessible else (MINT if f.near_school(g.preview,g.lake) else PAPER)
    var dist=roundi(f.range_m())
    var s="%d m"%dist
    if not g.accessible:s=ui.t("Blocked")
    elif f.near_school(g.preview,g.lake):s+="   +25%"
    pill(p-Vector2(0,58),s,col)
   if f.state==F.STRIKE:col=GOLD
   for i in 4:
    draw_arc(p,radius_px,i*PI*.5-.47,i*PI*.5+.47,14,INK,5,true)
    draw_arc(p,radius_px,i*PI*.5-.47,i*PI*.5+.47,14,col,2.5,true)
   if f.state==F.STRIKE:draw_arc(p,32,-PI/2,TAU*f.timer/f.strike_window-PI/2,64,GOLD,5,true)
 if f.state in [F.POWER,F.FIGHT]:
  var fight=f.state==F.FIGHT
  var base=Vector2(x-198,609)
  draw_style_box(ui.style(INK,24),Rect2(base-Vector2(20,55),Vector2(436,99)))
  var value=f.tension if fight else f.power
  var lo=.26
  var hi=.72
  draw_line(base,base+Vector2(396,0),Color("52757b"),14)
  if fight:
   draw_line(base,base+Vector2(65,0),CORAL,14)
   draw_line(base+Vector2(332,0),base+Vector2(396,0),CORAL,14)
  else:
   # Intersect the cast direction with the feeding circle, including glancing casts.
   var delta=g.lake.shoal-g.pos()
   var dir=Vector2(-sin(g.yaw+g.look),-cos(g.yaw+g.look))
   var along=delta.dot(dir)
   var half=sqrt(max(0.,2.35*2.35-pow(delta.cross(dir),2)))
   var span=28 if f.owns(2) else 17
   lo=clamp((along-half-5.)/span,0.,1.)
   hi=clamp((along+half-5.)/span,0.,1.)
  if hi>lo:draw_line(base+Vector2(lo*396,0),base+Vector2(hi*396,0),MINT,14)
  draw_circle(base+Vector2(value*396,0),13,INK,true,-1,true)
  draw_circle(base+Vector2(value*396,0),10,PAPER,true,-1,true)
  var title=ui.t("Tension") if fight else ui.t("Cast")
  text_at(title+"    %d%%"%roundi(value*100),base+Vector2(198,-30),20)
  if fight:
   draw_line(base+Vector2(0,25),base+Vector2(396,25),Color("42636b"),5)
   draw_line(base+Vector2(0,25),base+Vector2(396*f.progress,25),GOLD,5)
 if ui.tools.cast.visible:
  var c=ui.tools.cast.position+ui.tools.cast.size*.5
  ring(c,79,Color("fff6ddba"),2)
  if f.state==F.STRIKE:ring(c,86+4.*sin(t*10.),GOLD,4)
  var o=c-Vector2(0,20)
  draw_arc(o,13,0,PI,32,INK,4,true)
  draw_line(o+Vector2(13,1),o+Vector2(13,-24),INK,4,true)
  ring(o+Vector2(13,-28),4,INK,3)
  draw_colored_polygon(PackedVector2Array([o+Vector2(-17,2),o+Vector2(-13,-11),o+Vector2(-7,2)]),INK)
  var caption=ui.tools.cast.get_meta("caption")
  var width=ui.bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
  text_at(caption,c+Vector2(0,25),mini(20,int(2480/max(1.,width))),INK)
