extends SceneTree
const F=preload("res://fishing.gd")
var g
var f
var ui
var failures=0
func _initialize():
 call_deferred("run")
func check(condition,label):
 if not condition:
  failures+=1
  printerr("FAIL ",label)
 else:print("OK ",label)
func touch(p,down):
 var e=InputEventScreenTouch.new()
 e.position=p
 e.pressed=down
 root.push_input(e,true)
func tap(p):
 touch(p,true)
 touch(p,false)
func run():
 if not OS.get_environment("LOKTAK_TEST")=="1":
  printerr("Use a temporary XDG_DATA_HOME and LOKTAK_TEST=1")
  quit(1)
  return
 g=load("res://Lake.tscn").instantiate()
 root.add_child(g)
 f=g.fish
 ui=g.ui
 f.fresh()
 g.restore()
 await process_frame
 await process_frame
 tap(Vector2(237,345))
 check(ui.page=="play","touch start")
 tap(Vector2(124,324))
 check(ui.page=="atlas","touch opens lake map")
 var chart=ui.tools.chart
 var point=Vector2(-3300,-4900)
 tap(chart.position+chart.project(point))
 check(chart.target!=null and chart.target.distance_to(point)<2,"touch selects open water")
 tap(Vector2(71,73))
 check(chart.zoom==2 and chart.origin.distance_to(point)<2,"zoom to selection")
 tap(Vector2(71,142))
 check(chart.zoom==1,"restore map extent")
 chart.choose(Vector2(8900,6700),"Open water")
 check(chart.go.disabled,"dry land rejected")
 var funds=f.data.money
 for stop in chart.STOPS:
  chart=ui.tools.chart
  chart.select(stop)
  var dest=chart.STOPS[stop]
  check(chart.target==dest and not chart.go.disabled,"safe stop "+stop)
  tap(Vector2(1140,607))
  g._process(.03)
  check(ui.page=="play" and g.pos().distance_to(dest)<1 and g.anchored and g.lake.loaded.size()<=25,"travel "+stop)
  if stop=="Keibul Lamjao":
   g.press()
   check(f.state==F.IDLE and not g.lake.clear_cast(g.pos(),Vector2.RIGHT,10),"wildlife refuge")
   f.reset()
  if stop=="North marsh":
   var saved=F.new()
   check(saved.data.z < -13000,"save northern coordinates")
  tap(Vector2(124,324))
 check(f.data.money==funds,"free travel")
 var before=g.pos()
 ui.tools.chart.select("North marsh")
 tap(Vector2(984,604))
 check(ui.page=="play" and g.pos()==before and g.waypoint==Vector2(-2600,-13700),"mark northern destination without jumping")
 tap(Vector2(124,324))
 tap(Vector2(984,604))
 check(g.waypoint==null,"clear waypoint")
 tap(Vector2(124,324))
 ui.tools.chart.select("Thanga")
 ui.tools.chart.depart()
 tap(Vector2(290,62))
 tap(Vector2(645,545))
 g._process(.05)
 check(ui.page=="scenic" and not g.grip.visible and not g.rod[0].visible and g.anchored,"scenic mode removes tackle and holds canoe")
 var old_look=g.look
 touch(Vector2(640,290),true)
 var swipe=InputEventScreenDrag.new()
 swipe.position=Vector2(750,315)
 swipe.relative=Vector2(110,25)
 root.push_input(swipe,true)
 touch(swipe.position,false)
 check(g.look!=old_look and ui.page=="scenic","scenic swipe rotates camera")
 tap(Vector2(671,277))
 check(ui.page=="pause","scenic tap exits")
 tap(Vector2(765,545))
 g._process(.033)
 check(g.aerial and g.camera.position.y>100. and ui.page=="scenic","aerial lake view")
 tap(Vector2(671,277))
 g._process(.033)
 check(not g.aerial and g.camera.position.y<4.,"return to water level")
 var paths=[]
 var aligned=true
 for pen in g.lake.pens.values():
  var path=[]
  for q in g.lake.pen_shapes[pen[2]]:
   var at=pen[0]+q.rotated(-pen[3])*pen[1]
   path.append([at.x,at.y])
   if not g.lake.pen_hit(at,.1):aligned=false
  paths.append(path)
 check(paths.size()>30 and aligned,"enclosure geometry matches collision")
 var geometry=FileAccess.open("/tmp/loktak-pens.json",FileAccess.WRITE)
 geometry.store_string(JSON.stringify(paths))
 geometry.close()
 print("Enclosures ",paths.size())
 g.play()
 g._process(.04)
 check(g.grip.visible and g.rod[0].visible,"return restores tackle")
 g.dock()
 check(g.boat_fits(g.pos(),g.yaw) and not g.boat_fits(Vector2(4.,13.),g.yaw),"stern stops before jetty")
 tap(Vector2(114,252))
 g._process(.033)
 check(g.outside and g.craft.paddler.visible and not g.grip.visible,"rear camera and seated paddler")
 check(g.craft.has_node("Dugout") and g.craft.SEAT.x==0.,"single centered dugout")
 var wet=false
 var dry=false
 var clears=true
 for i in 64:
  g.craft.advance(.033,1.,0.)
  g.craft.stroke(true)
  if g.craft.immersed:
   wet=true
   clears=clears and g.craft.tip.x<-.8
  else:dry=true
 check(wet and dry and clears,"blade dips outboard and leaves water")
 g.press()
 g._process(.033)
 check(not g.outside and g.grip.visible and not g.craft.paddler.visible,"casting returns to first person")
 f.reset()
 g._process(.033)
 check(g.outside,"boat view resumes after cast")
 tap(Vector2(114,252))
 g._process(.033)
 check(not g.outside and not g.boat_view,"first person view toggle")
 check(g.lake.shore(Vector2(0,-50)) and not g.lake.blocked(g.pos()),"shore and dock")
 touch(Vector2(150,464),true)
 var drag=InputEventScreenDrag.new()
 drag.position=Vector2(150,380)
 drag.relative=Vector2(0,-84)
 root.push_input(drag,true)
 for j in 50:g.move(.033)
 touch(Vector2(150,380),false)
 check(g.pos().x>8 and g.stick==Vector2.ZERO,"paddle and stop")
 var glide=g.travel
 g.move(.1)
 check(g.travel>0 and g.travel<glide,"releasing the stick coasts")
 g.anchored=true
 g.move(.1)
 check(g.travel==0 and g.craft.effort==0,"anchor stops the stroke")
 g.dock()
 g.anchored=false
 g.stick=Vector2.RIGHT
 for j in 18:g.move(.033)
 check(g.yaw<-PI/2 and g.craft.effort>.5,"turn with a sweep stroke")
 g.stick=Vector2.DOWN
 for j in 32:g.move(.033)
 check(g.travel<0,"reverse paddle")
 g.stick=Vector2.ZERO
 g.dock()
 for heading in [0.,1.4,-1.6,PI]:
  g.yaw=heading
  tap(Vector2(119,127))
  for i in 22:g._process(.033)
  var facing=Vector2(-sin(g.yaw+g.look),-cos(g.yaw+g.look))
  check(facing.dot((g.lake.shoal-g.pos()).normalized())>.999,"map aim at heading "+str(heading))
 g.dock()
 g.press()
 f.tick(1.85,g.lake)
 check(f.power==1.,"full charge hold")
 f.tick(1.2,g.lake)
 check(f.power<.6,"charge cycles for second attempt")
 f.reset()
 ui.toggle_scale()
 check(not g.lake.light.shadow_enabled and not g.lake.reflections[0].visible,"reduced graphics")
 ui.toggle_scale()
 check(g.lake.light.shadow_enabled and g.lake.reflections[0].visible,"full graphics")
 var p=Vector2(1133,575)
 touch(p,true)
 g._process(.895)
 check(g.accessible and f.near_school(g.preview,g.lake),"cast guide predicts school")
 touch(p,false)
 check(f.state==F.FLY and f.on_school and f.target.distance_to(g.preview)<.01,"cast matches preview")
 g._process(1.)
 check(f.state==F.WAIT and f.timer<=2.6,"fast bite at school")
 var remaining=f.timer
 ui.screen("pause")
 g._process(4.)
 check(f.timer==remaining,"pause freezes bite timer")
 g.play()
 g._process(15.)
 check(f.state==F.STRIKE,"bite")
 f.kg=2.
 f.price=200
 tap(p)
 check(f.state==F.FIGHT,"hook tap")
 for i in 900:
  if f.state!=F.FIGHT:break
  if f.tension<.4 and not f.reeling:touch(p,true)
  elif f.tension>.7 and f.reeling:touch(p,false)
  g._process(.033)
 check(ui.page=="catch","catch by managing tension")
 check(f.record and f.catch_bonus==50,"new record and bonus")
 check(g.lake.shoal.distance_to(g.pos())>=7.9,"next feeding spot in range")
 touch(p,false)
 ui.finish(true)
 check(f.value()==250,"keep")
 check(g.creel.get_parent()==g.craft and g.creel.cargo.get_child_count()==1,"kept fish in canoe")
 var entry=f.data.basket[0].duplicate()
 check(g.creel.cargo.get_child(0).mesh==g.FishModel.mesh(int(entry[0]),true),"correct stored species")
 tap(Vector2(1115,65))
 g._process(.033)
 check(ui.page=="basket" and g.anchored and not g.grip.visible and g.camera.rotation.x < -1.2,"tap basket for overhead inspection")
 g.back()
 check(ui.page=="play","leave basket")
 f.data=F.new().data
 g.restore()
 check(g.creel.cargo.get_child_count()==1 and f.data.basket[0][2]==250,"restore basket from save")
 f.state=F.LANDED
 f.finish(false)
 g.save()
 check(g.creel.cargo.get_child_count()==1,"released fish not stored")
 check(g.lake.habitat(Vector2(20,22))==1 and g.lake.blocked(Vector2(25,30)) and not g.lake.blocked(Vector2(20,13)),"phumdi edge is fishable and center blocks canoe")
 ui.return_home()
 ui.sell()
 check(g.creel.cargo.get_child_count()==0 and F.new().value()==0,"sell clears canoe and save")
 ui.buy(0)
 ui.buy(0)
 ui.buy(6)
 check(f.owns(0) and f.data.money==150 and not f.owns(6),"sale, upgrade, reject duplicate and overspend")
 ui.language()
 var saved=F.new()
 check(saved.data.lang==1 and saved.owns(0) and saved.data.money==150,"persistent progress")
 f.state=F.LANDED
 f.finish(false)
 check(f.value()==0,"release")
 g.play()
 g.dock()
 g.press()
 g.release()
 check(not f.on_school and f.state==F.FLY,"short cast outside feeding spot")
 f.tick(1.,g.lake)
 check(f.timer>=3.2 and f.timer<=8.,"ordinary bite timing")
 f.tick(10.,g.lake)
 f.press()
 f.reeling=false
 f.tick(.6,g.lake)
 check(f.state==F.FIGHT and f.tension>.35,"hook grace period")
 f.price=200
 f.progress=.999
 f.reeling=true
 f.tick(.1,g.lake)
 check(f.state==F.LANDED and f.price==200 and f.catch_bonus==0,"ordinary price")
 f.finish(false)
 f.reset()
 f.press()
 f.cast(g.pos(),Vector2.LEFT,g.lake)
 check(f.reason=="Aim at open water" and f.state==F.IDLE,"invalid cast returns control")
 var old=FileAccess.open(F.SAVE,FileAccess.WRITE)
 old.store_string('{"bait":0,"basket":[[1,1.5,174]],"best":{"1":1.5},"count":1,"day":2,"gear":["0"],"hour":10.5,"lang":0,"money":140,"scale":1.0,"sound":true,"version":1.0,"weather":0,"x":6.0,"yaw":-1.5707963267949,"z":13.0}')
 old.close()
 var prior=F.new()
 check(prior.data.money==140 and prior.data.day==2 and prior.value()==174 and prior.owns(0),"v0.1 save loads")
 f.save()
 f.state=F.STRIKE
 f.timer=.1
 f.tick(.2,g.lake)
 check(f.state==F.IDLE,"late strike")
 f.state=F.FIGHT
 f.tension=.99
 f.reeling=true
 f.tick(.5,g.lake)
 check(f.reason=="Line broke","excess tension")
 f.press()
 f.cast(Vector2(6,13),Vector2.LEFT,g.lake)
 check(f.state==F.IDLE,"jetty obstruction")
 for j in 5:
  f.state=F.LANDED
  f.finish(true)
 f.state=F.LANDED
 f.finish(true)
 check(f.state==F.LANDED and f.data.basket.size()==5,"basket limit")
 f.finish(false)
 f.save()
 var file=FileAccess.open(F.SAVE,FileAccess.WRITE)
 file.store_string("{}")
 file.close()
 check(F.new().owns(0),"backup recovery")
 g.save()
 check(g.creel.cargo.get_child_count()==5,"five fish in standard basket")
 f.data.gear.append("4")
 for i in range(5,12):
  f.state=F.LANDED
  f.species=i%8
  f.kg=1.5
  f.finish(true)
 g.save()
 check(g.creel.cargo.get_child_count()==12 and g.creel.capacity==12,"twelve fish in large basket")
 for id in 8:
  var detail=g.FishModel.mesh(id)
  var packed=g.FishModel.mesh(id,true)
  check(detail.get_aabb().size.x>1.8 and detail.surface_get_array_len(0)>packed.surface_get_array_len(0) and packed.surface_get_material(0).get_shader_parameter("motion")==0.,"fish detail and stationary storage "+str(id))
 # Exercise the real movement integrator across a streaming boundary.
 f.reset()
 g.play()
 var start=Vector2.ZERO
 var course=0.
 for origin in [Vector2(-3300,-4900),Vector2(-1800,-6500),Vector2(-1300,-4500),Vector2(200,-2050)]:
  for i in 16:
   var heading=i*TAU/16.
   var clear=true
   for j in range(0,430,3):
    if not g.boat_fits(origin+Vector2(-sin(heading),-cos(heading))*j,heading):
     clear=false
     break
   if clear:
    start=origin
    course=heading
    break
  if start!=Vector2.ZERO:break
 check(start!=Vector2.ZERO,"find open cruising reach")
 g.body.position=g.lake.v(start)
 g.yaw=course
 g.lake.stream(start)
 var initial=g.lake.focus
 tap(Vector2(1140,350))
 check(g.cruising and not g.anchored,"auto paddle starts by touch")
 for i in 1000:
  g.move(.1)
  g.lake.stream(g.pos())
  if g.pos().distance_to(start)>380:break
 check(g.pos().distance_to(start)>350 and g.lake.focus!=initial,"paddle across sectors without using travel")
 g.waypoint=Vector2(-2600,-13700)
 g.boat_view=true
 g.look=.38
 g.pitch=-.33
 g.autosave=2.
 g._process(.033)
 var live=F.new()
 check(Vector2(live.data.x,live.data.z).distance_to(g.pos())<.01,"moving checkpoint")
 g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 var end=g.pos()
 var final_yaw=g.yaw
 check(ui.page=="pause" and not g.cruising,"background stops paddling")
 g.dock()
 f.data=F.new().data
 g.restore()
 check(g.pos().distance_to(end)<.01 and abs(g.yaw-final_yaw)<.001 and g.anchored,"reopen at exact mid-lake location and heading")
 check(g.boat_view and abs(g.look-.38)<.001 and abs(g.pitch+.33)<.001 and g.waypoint==Vector2(-2600,-13700),"resume camera and destination")
 g.play()
 g.cruise()
 g.stick=Vector2.DOWN
 g.move(.033)
 check(g.anchored and not g.cruising and g.travel==0,"pull back to brake")
 for page in ["home","settings","journal","market","pause","play"]:
  ui.screen(page)
  await process_frame
 print("Failures: ",failures)
 quit(failures)
