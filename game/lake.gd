extends Node3D
const Art=preload("res://art.gd")
const M=preload("res://model.gd")
const F=preload("res://fishing.gd")
const UI=preload("res://ui.gd")
var fish=F.new()
var lake=preload("res://world.gd").new()
var ui=UI.new()
var camera=Camera3D.new()
var body=Node3D.new()
var clock=0.
var travel=0.
var cruising=false
var waypoint=null
var last_saved=Vector2.INF
var saved_heading=0.
var yaw=-PI/2
var look=0.
var pitch=-.15
var anchored=true
var stick=Vector2.ZERO
var fingers={}
var rod=[]
var line=[]
var bob
var prize
var craft=preload("res://boat.gd").new()
var boat_view=false
var outside=false
var aerial=false
var az=0.
var tilt=-1.02
func overhead():
 aerial=true
 az=yaw+look
 tilt=-1.02
 ui.screen("scenic")
var grip
const FishModel=preload("res://fish_model.gd")
var creel=preload("res://creel.gd").new()
var playing_fish
var cue
var preview=Vector2.ZERO
var accessible=false
var recenter=false
var aim_angle=0.
var reel_sound
var bite_sound
var autosave=0.
var started=false
var weather_time=120.
var audio=AudioStreamPlayer.new()
var action=AudioStreamPlayer.new()
var bird=AudioStreamPlayer.new()
func _exit_tree():
 for source in [audio,action,bird]:
  source.stop()
  source.stream=null
func _ready():
 Engine.max_fps=30
 get_tree().auto_accept_quit=false
 get_tree().quit_on_go_back=false
 started=fish.loaded_save
 add_child(lake)
 add_child(body)
 body.add_child(craft)
 lake.boat.material_override=craft.timber
 grip=Art.grip().node(camera)
 grip.material_override=ShaderMaterial.new()
 grip.material_override.shader=preload("res://glove.gdshader")
 grip.material_override.set_shader_parameter("hide",preload("res://materials/leather.jpg"))
 craft.add_child(creel)
 playing_fish=MeshInstance3D.new()
 playing_fish.mesh=FishModel.mesh(0)
 add_child(playing_fish)
 playing_fish.scale=Vector3.ONE*.31
 cue=sound(2)
 reel_sound=sound(3)
 bite_sound=sound(4)
 body.add_child(camera)
 camera.position=Vector3(0,1.17,.53)
 camera.far=1800
 camera.near=.035
 var m=M.new()
 m.ball(Vector3.ZERO,Vector3(.085,.13,.085),Color("fa481a"))
 m.pole(Vector3.ZERO,Vector3.UP*.36,.026,Color.WHITE)
 m.pole(Vector3.UP*.28,Vector3.UP*.39,.034,Color("ff2408"))
 bob=m.node(self)
 for i in 18:
  m=M.new()
  if i<9:
   var r=.019-i*.00168
   m.pole(Vector3.ZERO,Vector3.FORWARD,r,Color("58301f") if i==0 else Color("243234"),r-.00168,18)
   for offset in [.06,.83]:
    m.pole(Vector3.FORWARD*offset,Vector3.FORWARD*(offset+.081),r+.00035,Color("121615"),r+.00035,16)
    for edge in [offset,offset+.067]:
     m.pole(Vector3.FORWARD*edge,Vector3.FORWARD*(edge+.012),r+.00058,Color("d2a059"),r+.00058,16)
   if i%2==0:
    var center=Vector3(-r*1.96,0,-.88)
    m.pole(Vector3(0,0,-.84),center,.002,Color("443d37"))
    for j in 12:
     var dir=Vector3.RIGHT.rotated(Vector3.FORWARD,j*TAU/12)
     m.pole(center+dir*r*.89,center+dir.rotated(Vector3.FORWARD,TAU/12)*r*.89,.0014,Color("beaf92"),.0014,5)
   if i==0:
    m.pole(Vector3.BACK*.26,Vector3.FORWARD*.56,.021,Color("31251a"),.02,20)
    for k in 19:
     m.pole(Vector3.FORWARD*(k*.043-.26),Vector3.FORWARD*(k*.043-.251),.0217,Color("624632"),.0217,20)
   var section=m.node(self)
   section.mesh.surface_get_material(0).roughness=.34
   rod.append(section)
  else:
   m.pole(Vector3.ZERO,Vector3.FORWARD,.002,Color("d7e4d7"))
   line.append(m.node(self))
 audio.stream=sound(0)
 bird.stream=sound(1)
 add_child(audio)
 add_child(action)
 add_child(bird)
 if DisplayServer.get_name()!="headless":audio.play()
 if DisplayServer.get_name()!="headless":bird.play()
 add_child(ui)
 ui.game=self
 restore()
 ui.screen("home")
 if OS.has_feature("editor") and "--photo" in OS.get_cmdline_user_args():
  await get_tree().create_timer(.5).timeout
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/view.png")
  ui.screen("play")
  await get_tree().create_timer(.35).timeout
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("/tmp/play.png")
  if "--fish-shots" in OS.get_cmdline_user_args():
   set_process(false)
   ui.screen("basket")
   fish.data.basket=[]
   for n in 8:
    fish.species=n
    fish.price=212
    fish.kg=1.6
    display_catch()
    ui.screen("catch")
    _process(.03)
    for j in 2:await RenderingServer.frame_post_draw
    get_viewport().get_texture().get_image().save_png("/tmp/species%d.png"%n)
    prize.queue_free()
   for n in 12:
    if n==5:fish.data.gear=["4"]
    fish.data.basket.append([n%8,[2.7,4.8,1.72,2.,2.3,.73,.4,.94][n%8],135+n*13])
    if n in [3,4,11]:
     creel.fill(fish.data.basket,fish.capacity())
     ui.screen("basket")
     _process(.03)
     for j in 2:await RenderingServer.frame_post_draw
     get_viewport().get_texture().get_image().save_png("/tmp/creel%d.png"%n)
     if n==3:
      ui.screen("play")
      _process(.03)
      for j in 2:await RenderingServer.frame_post_draw
      get_viewport().get_texture().get_image().save_png("/tmp/bow.png")
   get_tree().quit()
   return
  if "--wetland" in OS.get_cmdline_user_args():
   set_process(false)
   for view in ["channel","above","evening","marsh"]:
    if view=="marsh":travel_to(Vector2(-2600,-13700))
    if view=="above":overhead()
    else:
     aerial=false
     ui.screen("scenic")
    ui.root.visible=false
    fish.data.hour=18.24 if view=="evening" else 10.1
    fish.data.weather=0
    look=PI if view=="evening" else 0.
    pitch=-.12
    az=-PI/2.
    _process(.033)
    for i in 4:await RenderingServer.frame_post_draw
    get_viewport().get_texture().get_image().save_png("/tmp/"+view+".png")
   get_tree().quit()
   return
  if "--atlas" in OS.get_cmdline_user_args():
   set_process(false)
   ui.screen("atlas")
   for shot in ["atlas","north","park"]:
    if shot!="atlas":
     travel_to(Vector2(-2600,-13700) if shot=="north" else Vector2(4430,3830))
     _process(.01)
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    get_viewport().get_texture().get_image().save_png("/tmp/"+shot+".png")
   travel_to(Vector2(6,13))
   return
  if "--boats" in OS.get_cmdline_user_args():
   set_process(false)
   boat_view=true
   ui.screen("scenic")
   ui.root.visible=false
   for shot in ["stern","side","stroke","inside"]:
    look={"stern":0.,"side":-1.28,"stroke":0.,"inside":0.}[shot]
    pitch={"stern":-.21,"side":-.59,"stroke":-.19,"inside":-.34}[shot]
    boat_view=shot!="inside"
    travel=3. if shot=="stroke" else 0.
    craft.effort=1. if shot=="stroke" else 0.
    craft.phase=-.38
    _process(.08)
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    get_viewport().get_texture().get_image().save_png("/tmp/"+shot+".png")
  if "--scenery" in OS.get_cmdline_user_args():
   set_process(false)
   for stage in ["sunrise","afternoon","dusk","moon","rain"]:
    ui.screen("scenic")
    ui.root.visible=false
    fish.data.hour={"sunrise":5.5,"afternoon":11.0,"dusk":18.2,"moon":23.,"rain":14.}[stage]
    fish.data.weather=2 if stage=="rain" else 0
    look={"sunrise":0.,"afternoon":-.42,"dusk":.41,"moon":0.,"rain":.3}[stage]
    _process(.1)
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    get_viewport().get_texture().get_image().save_png("/tmp/"+stage+".png")
  if "--stages" in OS.get_cmdline_user_args():
   set_process(false)
   for stage in ["aim","fight","land","night","language"]:
    match stage:
     "aim":
      press()
      _process(.89)
      _process(.001)
     "fight":
      release()
      _process(1.)
      _process(8.)
      press()
      _process(.4)
     "land":
      fish.progress=1.
      _process(.01)
     "night":
      if is_instance_valid(prize):prize.queue_free()
      fish.reset()
      fish.data.hour=22.
      ui.screen("play")
      _process(.1)
     "language":
      fish.data.lang=1
      ui.screen("play")
      _process(.1)
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    get_viewport().get_texture().get_image().save_png("/tmp/"+stage+".png")
  get_tree().quit()
func sound(kind):
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=16000
 var bytes=PackedByteArray()
 var length=[64000,128000,8000,2400,9800][kind]
 bytes.resize(length*2)
 var a=0.
 var b=0.
 for i in length:
  var t=i/16000.
  a=lerp(a,randf_range(-1.,1.),.076)
  b=lerp(b,a,.077)
  var sample=(a-b)*(.31+.17*sin(TAU*t*.75))
  if kind==1:
   var x=fmod(t,.23)
   sample=.042*sin(TAU*(2220*x+1200*x*x))*sin(PI*x/.23) if t<.69 else 0.
  if kind==2:sample=(a-b)*exp(-7*t)
  if kind==3:sample=.16*(a-b+sin(TAU*980*t))*exp(-240*fmod(t,.05))
  if kind==4:sample=.11*sin(TAU*t*(650+280*t))*exp(-17*fmod(t,.18))
  bytes.encode_s16(i*2,int(sample*30000))
 s.data=bytes
 if kind in [0,1,3]:
  s.loop_mode=AudioStreamWAV.LOOP_FORWARD
  s.loop_end=length
 return s
func display_catch():
 prize=MeshInstance3D.new()
 prize.mesh=FishModel.mesh(fish.species)
 prize.position=Vector3(-.66,.01,-1.54)
 prize.scale=Vector3.ONE*.705
 prize.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 camera.add_child(prize)
func restore():
 creel.fill(fish.data.basket,fish.capacity())
 cruising=false
 waypoint=null
 recenter=false
 var d=fish.data
 boat_view=d.get("boat_view",false)
 var mark=d.get("waypoint",[])
 if mark is Array and mark.size()==2:waypoint=Vector2(mark[0],mark[1])
 body.position=Vector3(d.x,0,d.z)
 yaw=d.yaw
 travel=0.
 craft.stop()
 anchored=true
 look=d.get("look",0.)
 pitch=d.get("pitch",-.15)
 if not boat_fits(pos(),yaw):recover_position()
 lake.stream(pos())
 lake.relocate_school(pos(),yaw)
 settings()
func recover_position():
 # Try another heading or the closest safe water before falling back to the jetty.
 var original=pos()
 for radius in [0.,.5,1.,2.,4.,8.,16.,32.,64.,128.]:
  for i in (1 if radius==0. else 24):
   var point=original+Vector2.RIGHT.rotated(TAU*i/24.)*radius
   for change in [0.,PI/4.,-PI/4.,PI/2.]:
    if boat_fits(point,yaw+change):
     body.position=lake.v(point)
     yaw+=change
     return
 dock()
func halt():
 cruising=false
 anchored=true
 travel=0.
 stick=Vector2.ZERO
 craft.stop()
func cruise():
 if fish.state!=F.IDLE:return
 if cruising:
  halt()
  save()
 else:
  anchored=false
  cruising=true
  recenter=false
  ui.notice("Steer left or right · Pull back to brake")
func settings():
 get_viewport().scaling_3d_scale=fish.data.scale
 lake.set_detail(fish.data.scale>.8)
 AudioServer.set_bus_mute(0,not fish.data.sound)
func pos():
 return Vector2(body.position.x,body.position.z)
func travel_to(p):
 if fish.state!=F.IDLE or not boat_fits(p,-PI/2):return
 waypoint=null
 cruising=false
 recenter=false
 body.position=lake.v(p)
 yaw=-PI/2
 look=0.
 travel=0.
 craft.stop()
 anchored=true
 pitch=-.21 if boat_view else -.15
 lake.stream(p)
 lake.relocate_school(p,yaw)
 play()
func dock():
 waypoint=null
 cruising=false
 recenter=false
 body.position=Vector3(6,0,13)
 yaw=-PI/2
 look=0.
 travel=0.
 craft.stop()
 anchored=true
 pitch=-.15
 lake.relocate_school(pos(),yaw)
 fish.reset()
func save():
 if not started:return
 creel.fill(fish.data.basket,fish.capacity())
 fish.data.x=body.position.x
 fish.data.z=body.position.z
 fish.data.yaw=yaw
 fish.data.boat_view=boat_view
 fish.data.look=look
 fish.data.pitch=pitch
 fish.data.waypoint=[] if waypoint==null else [waypoint.x,waypoint.y]
 if fish.save():
  last_saved=pos()
  saved_heading=yaw
  autosave=0.
 else:ui.notice("Save failed")
func play():
 started=true
 ui.screen("play")
 save()
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and started and is_node_ready():
  if ui.page=="play":ui.screen("pause")
  else:save()
 if what==NOTIFICATION_WM_CLOSE_REQUEST:
  save()
  get_tree().quit()
 if what==NOTIFICATION_WM_GO_BACK_REQUEST:back()
func back():
 match ui.page:
  "home":
   save()
   get_tree().quit()
  "play","scenic":ui.screen("pause")
  "pause","market","atlas","basket":play()
  "catch":pass
  _:ui.screen(ui.previous)
func _input(e):
 # Release a paddle or camera drag even when the finger ends over a button.
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1):
  if not e.pressed:
   var id=e.index if e is InputEventScreenTouch else -1
   if fingers.has(id):
    if ui.page=="scenic" and fingers[id][1].distance_to(e.position)<10:
     ui.screen("pause")
     get_viewport().set_input_as_handled()
     return
    if fingers[id][0]:stick=Vector2.ZERO
    fingers.erase(id)
func _unhandled_input(e):
 if e.is_action_pressed("ui_cancel"):back()
 if ui.page=="scenic":
  if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1):
   if e.pressed:fingers[e.index if e is InputEventScreenTouch else -1]=[false,e.position]
  if e is InputEventScreenDrag or e is InputEventMouseMotion:
   var index=e.index if e is InputEventScreenDrag else -1
   if fingers.has(index):
    if aerial:
     az=wrapf(az-e.relative.x*.003,-PI,PI)
     tilt=clamp(tilt-e.relative.y*.0025,-1.5,-.95)
    else:
     look=wrapf(look-e.relative.x*.003,-PI,PI)
     pitch=clamp(pitch-e.relative.y*.0025,-.94,1.25)
  return
 if ui.page!="play":return
 if e is InputEventKey and not e.echo and e.keycode==KEY_SPACE:
  if e.pressed:press()
  else:release()
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1):
  var id=e.index if e is InputEventScreenTouch else -1
  if e.pressed:
   if fish.state==F.IDLE and e.position.distance_to(Vector2(123,122))<84:
    aim_school()
    return
   var left=fish.state==F.IDLE and e.position.x<get_viewport().get_visible_rect().size.x*.35
   fingers[id]=[left,e.position]
   if left and fish.state==F.IDLE:
    anchored=false
    recenter=false
 if e is InputEventScreenDrag or e is InputEventMouseMotion:
  var id=e.index if e is InputEventScreenDrag else -1
  if fingers.has(id):
   if fingers[id][0]:
    stick=((e.position-fingers[id][1])/73.).limit_length()
   else:
    recenter=false
    look=wrapf(look-e.relative.x*.004,-PI,PI)
    pitch=clamp(pitch-e.relative.y*.003,-.94,.78)
func aim_school():
 var delta=lake.shoal-pos()
 if fish.state!=F.IDLE or delta.length()>32.:return
 if not lake.clear_cast(pos(),delta.normalized(),delta.length()):
  lake.relocate_school(pos(),yaw)
  delta=lake.shoal-pos()
 aim_angle=wrapf(atan2(-delta.x,-delta.y)-yaw,-PI,PI)
 recenter=true
func swap_view():
 if fish.state!=F.IDLE:return
 boat_view=not boat_view
 pitch=-.21 if boat_view else -.15
 recenter=false
 look=0.
func press():
 if lake.refuge(pos()):return
 if ui.page!="play":return
 if fish.state==F.IDLE:
  anchored=true
  travel=0.
  stick=Vector2.ZERO
  pitch=-.23
  if recenter:look=aim_angle
  recenter=false
 fish.press()
func release():
 if fish.state==F.POWER:
  fish.cast(pos(),Vector2(-sin(yaw+look),-cos(yaw+look)),lake)
  if fish.reason:ui.notice(fish.reason)
 fish.reeling=false
func _process(dt):
 clock+=dt
 var d=fish.data
 if ui.page=="play":
  d.hour+=dt/150.
  if d.hour>=24:
   d.hour-=24
   d.day+=1
   d.count=0
  weather_time-=dt
  if weather_time<=0:
   weather_time=randf_range(120,300)
   d.weather=[0,0,1,2].pick_random()
  autosave+=dt
  move(dt)
  var moved=pos().distance_to(last_saved)>.05 or abs(yaw-saved_heading)>.005
  if autosave>=20. or (moved and autosave>=2.):save()
  if recenter:
   look=lerp_angle(look,aim_angle,min(1.,dt*9))
   pitch=lerp(pitch,-.15,min(1.,dt*9))
   if abs(wrapf(look-aim_angle,-PI,PI))<.01:
    look=aim_angle
    recenter=false
  if lake.refuge(pos()):lake.shoal=Vector2(-9999,-9999)
  elif fish.state==F.IDLE and (pos().distance_to(lake.shoal)>(32 if fish.owns(2) else 22) or pos().distance_to(lake.shoal)<4.):
   lake.relocate_school(pos(),yaw)
  var prior=fish.state
  fish.tick(dt,lake)
  if fish.state==F.POWER:
   var direction=Vector2(-sin(yaw+look),-cos(yaw+look))
   preview=pos()+direction*fish.range_m()
   accessible=lake.clear_cast(pos(),direction,fish.range_m())
  if prior!=fish.state:
   match fish.state:
    F.STRIKE:
     if OS.get_name()=="Android":Input.vibrate_handheld(240)
     playing_fish.mesh=FishModel.mesh(fish.species)
     playing_fish.scale=Vector3.ONE*clampf(.195*pow(fish.kg,.31),.115,.38)
     action.stream=bite_sound
     action.play()
    F.IDLE:ui.notice(fish.reason)
    F.WAIT:
     action.stream=cue
     action.play()
    F.LANDED:
     lake.relocate_school(pos(),yaw+look,randf_range(-.74,.74))
     display_catch()
     ui.screen("catch")
  if ui.page=="play":ui.refresh()
 if fish.state==F.FIGHT and fish.reeling and ui.page=="play":
  if action.stream!=reel_sound:
   action.stream=reel_sound
   action.play()
  action.pitch_scale=.9+fish.tension*.7
 elif action.stream==reel_sound:
  action.stop()
  action.stream=cue
  action.pitch_scale=1.
 audio.volume_db=-2+abs(travel)*1.1+float(d.weather==2)*5
 body.rotation=Vector3(.008*sin(clock*1.43),yaw,.013*sin(clock*1.18)+.023*craft.lean)
 body.position.y=.025*sin(clock*1.72)
 outside=fish.state==F.IDLE and (aerial or boat_view or ui.page=="home")
 craft.stroke(outside)
 if ui.page=="basket":
  camera.position=creel.position+Vector3(.305,.80,.119)
  camera.rotation=Vector3(-1.38,0,0)
 elif aerial:
  camera.rotation=Vector3(tilt,az-yaw,0)
  camera.position=Vector3.UP*95.+camera.basis.z*46.
 elif outside:
  var orbit=clamp(pitch,-.88,-.074)
  camera.rotation=Vector3(orbit,look,0)
  var wide=smoothstep(.23,1.28,abs(wrapf(look,-PI,PI)))
  var center=Vector3(0,1.003,-.85).lerp(Vector3(0,.38,0),wide)
  camera.position=center+camera.basis*Vector3(-.32*(1.-wide),.09,lerp(1.64,4.45,wide))
 else:
  camera.position=Vector3(0,1.134,.53)
  camera.rotation=Vector3(pitch,look,0)
 lake.update_view(body.position,clock,d.hour,d.weather,aerial)
 tackle()
 if is_instance_valid(prize):prize.rotation=Vector3(.11*sin(clock*1.4),.29*sin(clock*1.3),.034*sin(clock*2.2))
func boat_fits(center,heading):
 # Sample the keel and taper the clearance at the stems.
 var forward=Vector2(-sin(heading),-cos(heading))
 for j in range(-5,6):
  var t=j/5.
  var width=craft.BEAM-.105*t*t-.201*pow(t,6)
  var point=center+forward*(craft.LENGTH*t)
  if lake.blocked(point,width+.04):return false
  var edge=forward.orthogonal()*width
  if lake.shore(point-edge) or lake.shore(point+edge):return false
 return true
func move(dt):
 var key=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 if key.length()>0:anchored=false
 var axis=key if key.length()>0 else stick
 if fish.state!=F.IDLE:anchored=true
 if cruising and axis.y>.22:
  halt()
  save()
  return
 if cruising:axis=Vector2(axis.x,-1.)
 if anchored:
  cruising=false
  travel=0.
  craft.stop()
  return
 var strength=axis.length()
 if strength<.09:axis=Vector2.ZERO
 else:axis=axis.normalized()*minf(1.,(strength-.09)/.91)
 craft.advance(dt,-axis.y,axis.x)
 var turn=yaw-craft.sweep*dt*(.57+1.28*craft.drive)
 if turn!=yaw and boat_fits(pos(),turn):yaw=turn
 var limit=(5.5 if fish.owns(5) else 4.)*(.65 if axis.y>0 else 1.)
 if abs(axis.y)>.01:
  var force=abs(axis.y)*(.12+craft.drive*3.3)
  travel=move_toward(travel,-sign(axis.y)*limit,dt*force*3.4)
 travel*=exp(-dt*(.16 if abs(axis.y)>.01 else .87))
 if abs(travel)<.015 and axis.y==0.:travel=0.
 var velocity=Vector2(-sin(yaw),-cos(yaw))*travel+Vector2(.11,sin(clock*.21)*.13)
 var p=pos()+velocity*dt
 if not boat_fits(p,yaw):
  if cruising:
   halt()
   save()
   ui.notice("Shore ahead · Turn or paddle back")
  travel=0.
  return
 body.position.x=p.x
 body.position.z=p.y
 if waypoint!=null and pos().distance_to(waypoint)<5.:
  waypoint=null
  halt()
  save()
  ui.notice("Arrived")
func segment(o,a,b):
 o.position=a
 if a.distance_to(b)<.0001:return
 o.look_at(b,Vector3.RIGHT if abs((b-a).normalized().y)>.99 else Vector3.UP)
 o.scale.z=a.distance_to(b)
func tackle():
 var active=fish.state in [F.FLY,F.WAIT,F.STRIKE,F.FIGHT]
 var contact=body.to_global(craft.tip)
 lake.water.set_shader_parameter("blade",Vector3(contact.x,contact.z,1. if craft.immersed else 0.))
 for o in rod:o.visible=ui.page=="play" and not outside and not craft.paddle.visible
 for o in line:o.visible=active
 bob.visible=active
 var local_tip=Vector3(.224,-.285,-.486)
 var tip=camera.to_global(local_tip)
 var shaft=Vector3(.038,.107+fish.power*.12,-.31).normalized()
 grip.position=local_tip+shaft*.078
 grip.basis=Basis(Quaternion(Vector3.UP,shaft))
 grip.visible=rod[0].visible
 var bend=fish.tension if fish.state==F.FIGHT else 0.
 for i in rod.size():
  var next=tip+camera.global_basis*Vector3(.038,.107+fish.power*.12-bend*i*.026,-.31)
  segment(rod[i],tip,next)
  tip=next
 var end=lake.v(fish.target,.085+.034*sin(clock*4))
 if fish.state==F.FLY:
  var u=1.-fish.timer/.82
  end=tip.lerp(end,u)+Vector3.UP*3*sin(PI*u)
 if fish.state==F.WAIT and fish.timer<.95:end.y+=.062*sin(clock*15)
 if fish.state==F.STRIKE:end.y+=.2*sin(clock*17)
 if fish.state==F.FIGHT:
  end=end.lerp(body.position,fish.progress*.82)+camera.global_basis.x*sin(clock*4)*.46
 var jump=fmod(clock+2.,8.)
 playing_fish.visible=fish.state==F.FIGHT or (jump<1.1 and lake.shoal.x>-9000 and fish.state==F.IDLE and ui.page=="play")
 if fish.state==F.FIGHT:
  playing_fish.position=end+Vector3.DOWN*(.12+.19*sin(clock*5))
  playing_fish.rotation=Vector3(.1,yaw+look+sin(clock*3)*.63,.16*sin(clock*5))
 elif playing_fish.visible:
  playing_fish.position=lake.v(lake.shoal,sin(jump*PI/1.1)*.92-.19)+body.global_basis.x*(jump*2-1.1)
  playing_fish.rotation=Vector3(0,yaw,cos(jump*PI/1.1)*.73)
 bob.position=end
 var ripple=end if active else playing_fish.position
 lake.water.set_shader_parameter("bob",Vector2(ripple.x,ripple.z) if active or playing_fish.visible else Vector2(-9000,-9000))
 lake.water.set_shader_parameter("wake",Vector4(body.position.x,body.position.z,yaw+(PI if travel<0 else 0.),abs(travel)))
 if active:
  var prev=tip
  for i in line.size():
   var u=(i+1)/9.
   var next=tip.lerp(end,u)-Vector3.UP*.17*sin(PI*u)
   segment(line[i],prev,next)
   prev=next
