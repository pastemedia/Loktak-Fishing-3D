extends Control
const STOPS={
 "North marsh":Vector2(-2600,-13700),"Yangoi":Vector2(-1800,-8790),
 "West lake":Vector2(-5260,-2900),"Karang":Vector2(200,-2050),
 "Sendra":Vector2(-3400,1000),"Thanga":Vector2(6,13),
 "Keibul Lamjao":Vector2(4430,3830),"Khordak":Vector2(2982,8044)}
const LAND=Color("183e38")
const WATER=Color("287f97")
const HOME=Vector2(-330,-3000)
var ui
var game
var target
var title
var info
var go
var pin
var zoom=1.
var origin=HOME
var press
var start
var hits={}
func setup(owner):
 ui=owner
 game=ui.game
 clip_contents=true
 var x=ui.center+140
 ui.panel(x,26,470,668,Color("082529f8"))
 ui.label("Loktak Lake",x,41,470,60,36,ui.PAPER,true)
 ui.label("Tap blue water or choose a stop",x,103,470,38,19)
 var i=0
 for stop in STOPS:
  ui.button(stop,x+23+218*(i%2),157+71*floori(i/2.),206,60,select.bind(stop),false,19)
  i+=1
 title=ui.label("",x,452,470,44,26,ui.GOLD,true)
 info=ui.label("",x,496,470,42,18)
 ui.button("Back",x+16,569,105,76,game.play,false,18)
 pin=ui.button("Mark",x+130,569,141,76,mark,true,19)
 go=ui.button("Travel",x+280,569,174,76,depart,false,19)
 ui.button("+",position.x+16,47,58,58,magnify.bind(2.),false,30)
 ui.button("−",position.x+16,113,58,58,magnify.bind(.5),false,30)
 if game.waypoint!=null:choose(game.waypoint,"Goal")
 else:choose(game.pos(),"Your boat")
func magnify(factor):
 zoom=clampf(zoom*factor,1.,16.)
 if zoom==1.:origin=HOME
 elif factor>1 and target!=null:origin=target
 queue_redraw()
func select(stop):
 choose(STOPS[stop],stop)
 if zoom>1.:origin=STOPS[stop]
func choose(p,label):
 target=null
 for i in 49:
  var dest=p+Vector2.RIGHT.rotated(i*2.4)*sqrt(i)*20./zoom
  if game.boat_fits(dest,-PI/2):
   target=dest
   break
 go.disabled=target==null or target.distance_to(game.pos())<3.
 var clear=game.waypoint!=null and target==game.waypoint
 pin.text=ui.t("Clear goal" if clear else "Mark")
 pin.disabled=go.disabled and not clear
 pin.modulate=Color("86a4a8") if pin.disabled else Color.WHITE
 go.modulate=Color("86a4a8") if go.disabled else Color.WHITE
 title.text=ui.t(label if target!=null else "Choose open water")
 info.text=""
 if target!=null:
  info.text="%.2f km"%[target.distance_to(game.pos())*.001]
  if game.lake.refuge(target):info.text+="   ·   "+ui.t("No fishing")
 queue_redraw()
func mark():
 if pin.disabled:return
 game.waypoint=null if target==game.waypoint else target
 game.play()
 if game.waypoint!=null:ui.notice("Follow the gold pin · Steer around land")
func depart():
 if not go.disabled:game.travel_to(target)
func project(p):
 return size*.5+(p-origin)*(.026*zoom)
func _gui_input(e):
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1):
  if e.pressed:
   press=e.position
   start=origin
  elif press!=null:
   if press.distance_to(e.position)<10.:
    for stop in hits:
     if hits[stop].has_point(e.position):
      select(stop)
      press=null
      return
    choose(origin+(e.position-size*.5)/(.026*zoom),"Open water")
   press=null
 elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and press!=null and zoom>1:
  origin=(start+(press-e.position)/(.026*zoom)).clamp(Vector2(-6200,-14300),Vector2(5500,8100))
  queue_redraw()
func shape(ring,color,edge):
 var pts=PackedVector2Array()
 for p in ring:pts.append(project(p))
 draw_colored_polygon(pts,color)
 pts.append(pts[0])
 draw_polyline(pts,edge,1.4,true)
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),LAND)
 shape(game.lake.northern_marsh,Color("345b47"),Color("618064"))
 for i in game.lake.outlines.size():
  shape(game.lake.outlines[i],WATER if i==0 else LAND,Color("81c0bd"))
 shape(game.lake.park,Color("a5bc494d"),Color("c1ce78"))
 for i in range(-8,6):
  var p=project(Vector2.ONE*i*2000)
  draw_line(Vector2(p.x,0),Vector2(p.x,size.y),Color("ffffff15"))
  draw_line(Vector2(0,p.y),Vector2(size.x,p.y),Color("ffffff15"))
 draw_string(ui.bold,Vector2(674,43),"N",0,-1,18,ui.PAPER)
 draw_colored_polygon(PackedVector2Array([Vector2(682,50),Vector2(672,84),Vector2(682,77),Vector2(692,84)]),ui.PAPER)
 draw_line(Vector2(24,631),Vector2(24+52*min(zoom,2.),631),ui.PAPER,3)
 draw_string(ui.font,Vector2(24,617),str(2*min(zoom,2.)/zoom)+" km",0,-1,17,ui.PAPER)
 draw_string(ui.font,Vector2(18,656),"© OpenStreetMap contributors  ·  ESA WorldCover 2021",0,-1,14,Color("bfdbcf"))
 hits.clear()
 for stop in STOPS:
  var p=project(STOPS[stop])
  if not Rect2(Vector2.ZERO,size).has_point(p):continue
  var left=stop in ["West lake","Sendra","North marsh","Khordak"]
  var q=p+Vector2(-174 if left else 174,0)
  q.x=clampf(q.x,92,size.x-92)
  if q.x<180 and q.y<175:q.x=176
  var color=ui.GOLD if target==STOPS[stop] else ui.PAPER
  draw_line(p,q,color,1,true)
  draw_circle(p,7,ui.INK)
  draw_circle(p,4,color)
  var rect=Rect2(q-Vector2(84,18),Vector2(168,36))
  hits[stop]=rect
  draw_style_box(ui.style(ui.INK,12),rect)
  draw_string(ui.bold,q+Vector2(-84,7),ui.t(stop),HORIZONTAL_ALIGNMENT_CENTER,168,18,color)
 if game.waypoint!=null:draw_circle(project(game.waypoint),6,ui.GOLD)
 if target!=null:draw_arc(project(target),12,0,TAU,36,ui.GOLD,3,true)
 var here=project(game.pos())
 var dir=Vector2(-sin(game.yaw),-cos(game.yaw))
 draw_colored_polygon(PackedVector2Array([here+dir*11,here+dir.rotated(2.45)*9,here+dir.rotated(-2.45)*9]),Color.WHITE)
