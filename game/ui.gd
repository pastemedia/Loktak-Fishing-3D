extends CanvasLayer
const F=preload("res://fishing.gd")
const INK=Color("09282c")
const GOLD=Color("ffcd74")
const PAPER=Color("fff7e6")
const GLASS=Color("06242be0")
var page=""
var previous="home"
var game
var f
var root
var words=JSON.parse_string(FileAccess.get_file_as_string("res://words.json"))
var tools={}
var font=FontVariation.new()
var bold=FontVariation.new()
var timeout=0.
var center=0.
func _ready():
 font.base_font=preload("res://NotoSans-Regular.ttf")
 bold.base_font=preload("res://NotoSans-Bold.ttf")
 for ff in [font,bold]:ff.fallbacks=[preload("res://NotoSansMeeteiMayek-Regular.ttf")]
func t(s):
 return words.get(s,s) if f.data.lang else s
func style(c,r=15):
 var st=StyleBoxFlat.new()
 st.bg_color=c
 st.set_corner_radius_all(r)
 return st
func put(n,x,y,w,h):
 root.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 return n
func panel(x,y,w,h,c=GLASS,r=22):
 var p=Panel.new()
 p.add_theme_stylebox_override("panel",style(c,r))
 p.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return put(p,x,y,w,h)
func label(s,x,y,w,h,sz=22,c=PAPER,heavy=false):
 var l=Label.new()
 l.text=t(s)
 l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.add_theme_font_override("font",bold if heavy else font)
 l.add_theme_font_size_override("font_size",sz)
 l.add_theme_color_override("font_color",c)
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return put(l,x,y,w,h)
func button(s,x,y,w,h,cb,primary=false,sz=22):
 var b=Button.new()
 b.text=t(s)
 b.focus_mode=Control.FOCUS_NONE
 b.add_theme_font_override("font",bold)
 b.add_theme_font_size_override("font_size",sz)
 for state in ["normal","hover","pressed","disabled"]:
  var c=GOLD if primary else Color("163c40ed")
  if state=="pressed":c=c.darkened(.22)
  if state=="hover":c=c.lightened(.08)
  var surface=style(c,18)
  surface.border_color=Color("ffffff30")
  surface.set_border_width_all(1)
  b.add_theme_stylebox_override(state,surface)
  b.add_theme_color_override("font_"+state+"_color",INK if primary else PAPER)
 b.add_theme_color_override("font_color",INK if primary else PAPER)
 if cb.is_valid():b.pressed.connect(cb)
 return put(b,x,y,w,h)
func screen(name):
 if page=="play" and name!="play":
  game.halt()
  game.save()
 if name in ["settings","journal","confirm"] and name!=page:previous=page
 if name!="scenic":game.aerial=false
 page=name
 game.stick=Vector2.ZERO
 game.fingers.clear()
 f=game.fish
 f.reeling=false
 if name=="pause" and f.state==F.POWER:f.reset()
 tools.clear()
 if root:
  remove_child(root)
  root.queue_free()
 root=Control.new()
 add_child(root)
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.mouse_filter=Control.MOUSE_FILTER_IGNORE
 center=get_viewport().get_visible_rect().size.x/2.
 var x=center-220
 var d=f.data
 match name:
  "atlas":
   tools.chart=put(preload("res://atlas.gd").new(),center-610,26,730,668)
   tools.chart.setup(self)
  "home":
   panel(52,66,446,576,Color("082529e8"),32)
   label("THANGA   /   MANIPUR",72,95,406,44,19,GOLD,true)
   label("LOKTAK",68,132,414,123,87,PAPER,true)
   panel(227,267,96,3,GOLD,1)
   button("Continue" if game.started else "Begin journey",96,313,358,72,game.play,true,25)
   button("Journal",96,401,171,63,screen.bind("journal"))
   button("Settings",279,401,175,63,screen.bind("settings"))
   button("English    /    ꯃꯤꯇꯩ ꯃꯌꯦꯛ",96,481,358,60,language)
   if game.started:button("New game",96,553,358,58,screen.bind("confirm"),false,18)
   panel(2*center-367,657,345,40,GLASS)
   label("© OpenStreetMap contributors  ·  ODbL",2*center-367,657,345,40,15)
  "play":hud()
  "pause":
   panel(x-20,38,480,644)
   label("Menu",x,83,440,80,36,GOLD,true)
   button("Continue",x+30,175,380,76,game.play,true)
   button("Journal",x+30,267,380,68,screen.bind("journal"))
   button("Settings",x+30,348,380,68,screen.bind("settings"))
   button("Return to jetty",x+30,429,380,68,return_home)
   button("Lake view",x+30,510,235,68,screen.bind("scenic")).disabled=f.state!=F.IDLE
   button("Aerial",x+276,510,134,68,game.overhead,false,19).disabled=f.state!=F.IDLE
   button("Save and exit",x+30,591,380,68,exit_menu)
  "scenic":
   game.anchored=true
   game.travel=0.
   game.recenter=false
   var help=panel(center-245,600,490,54)
   var tip=label("Swipe to look · Tap to return",center-245,600,490,54,20)
   var fade=help.create_tween().set_parallel()
   for control in [tip,help]:fade.tween_property(control,"modulate:a",0.,.45).set_delay(2.1)
  "confirm":
   panel(x-20,200,480,300)
   label("Replace saved game?",x,220,440,70,26)
   button("New game",x+25,300,390,70,restart,true)
   button("Back",x+25,390,390,70,game.back)
  "settings":
   panel(x-20,104,480,514)
   label("Settings",x,128,440,63,34,GOLD,true)
   button("English    /    ꯃꯤꯇꯩ ꯃꯌꯦꯛ",x+25,212,390,70,language)
   button(t("Sound")+"    "+t("On" if d.sound else "Off"),x+25,300,390,70,toggle_sound)
   button(t("Graphics")+"    %d%%"%roundi(d.scale*100),x+25,388,390,70,toggle_scale)
   button("Back",x+25,490,390,70,game.back,true)
  "journal":
   panel(center-420,29,840,662)
   label("Journal",x,51,440,53,34,GOLD,true)
   for i in 8:
    var row=f.stock.fish[i]
    var y=119+i*53
    if i%2==0:panel(center-394,y,788,51,Color("ffffff0e"))
    label(row[d.lang],center-396,y,283,51,20,PAPER,true)
    label(["Open water","Phumdi","Shore"][int(row[2])],center-105,y,163,51,19)
    label(["Worm","Dough","Minnow"][int(row[3])],center+60,y,144,51,19)
    label("%.2f kg"%d.best[str(i)] if str(i) in d.best else "—",center+206,y,173,51,20,GOLD,true)
   label(t("Daily catch")+"    %d / 3     + ₹80"%min(3,d.count),x,552,440,42)
   button("Back",x+60,604,320,63,game.back,true)
  "market":
   panel(center-455,30,910,658)
   label("Market",center-430,65,330,66,38,GOLD,true)
   label("₹%d"%d.money,center-430,140,330,60,39,PAPER,true)
   label(t("Basket")+"    %d / %d"%[d.basket.size(),f.capacity()],center-430,226,330,56)
   button(t("Sell all")+"    ₹%d"%f.value(),center-417,302,304,80,sell,true)
   button("Back",center-417,574,304,71,game.play)
   for i in 7:
    var row=f.stock.gear[i]
    var b=button(row[d.lang]+"      "+(t("Owned") if f.owns(i) else "₹%d"%row[2]),center-62,66+i*84,479,72,buy.bind(i),false,21)
    b.disabled=f.owns(i) or row[2]>d.money
    if b.disabled:b.add_theme_color_override("font_disabled_color",Color("a2bab5"))
  "basket":
   var left=center+116
   panel(left,30,482,657,Color("082529f8"))
   label("Fish basket",left,47,482,50,32,GOLD,true)
   var weight=0.
   for entry in d.basket:weight+=entry[1]
   label("%d / %d    ·    %.2f kg    ·    ₹%d"%[d.basket.size(),f.capacity(),weight,f.value()],left,101,482,46,22,PAPER,true)
   if d.basket.is_empty():
    label("Keep a catch to store it here",left,305,482,60,21,PAPER,true)
   for i in d.basket.size():
    var entry=d.basket[i]
    var y=155+34*i
    if i%2==0:panel(left+19,y,444,34,Color("ffffff0d"),5)
    label(f.stock.fish[int(entry[0])][d.lang],left+30,y,200,34,17,PAPER,true).horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
    label("%.2f kg"%entry[1],left+244,y,106,34,17)
    label("₹%d"%int(entry[2]),left+353,y,100,34,17,GOLD,true)
   label("Sell your catch at the jetty",left,562,482,36,17)
   button("Back",left+48,602,386,63,game.play,true)
  "catch":
   var a=center+86
   panel(a,138,476,444)
   label(f.stock.fish[f.species][d.lang],a,178,476,62,31,GOLD,true)
   label("%.2f kg     ·     ₹%d"%[f.kg,f.price],a,254,476,60,28)
   var reward=[]
   if f.record:reward.append(t("New record"))
   if f.on_school:reward.append("+25%")
   if d.count==3:reward.append("+ ₹80")
   label("   ·   ".join(reward),a,307,476,32,18,GOLD,true)
   var full=d.basket.size()>=f.capacity()
   button("Full" if full else "Keep",a+41,348,394,78,finish.bind(true),true).disabled=full
   button("Release",a+41,446,394,78,finish.bind(false))
func language():
 f.data.lang=1-f.data.lang
 game.save()
 screen(page)
func toggle_sound():
 f.data.sound=not f.data.sound
 game.settings()
 game.save()
 screen(page)
func toggle_scale():
 f.data.scale=.75 if f.data.scale==1. else 1.
 game.settings()
 game.save()
 screen(page)
func restart():
 var lang=f.data.lang
 f.fresh()
 f.data.lang=lang
 game.restore()
 game.play()
func exit_menu():
 f.reset()
 game.save()
 screen("home")
func return_home():
 game.dock()
 game.save()
 screen("market")
func sell():
 f.sell()
 game.save()
 screen("market")
func buy(i):
 f.buy(i)
 game.save()
 screen("market")
func finish(keep):
 f.finish(keep)
 game.prize.queue_free()
 game.play()
 if keep:notice("Stored in basket · Tap basket to view")
func anchor():
 if not game.anchored:
  game.halt()
  game.save()
  return
 game.anchored=false
 if not game.anchored:notice("Drag left to paddle   ·   Swipe right side to look")
func bait():
 f.data.bait=(f.data.bait+1)%3
func center_view():
 game.aim_angle=0.
 game.recenter=true
func cancel_cast():
 f.reset()
 timeout=0.
func hud():
 var right=center*2
 button("Menu",231,33,116,62,screen.bind("pause"))
 panel(362,33,280,62)
 tools.info=label("",362,33,280,62,20,PAPER,true)
 tools.wallet=button("",right-325,33,286,62,screen.bind("basket"),false,20)
 tools.wallet.add_theme_color_override("font_color",GOLD)
 tools.market=button("Market",right-201,109,162,62,screen.bind("market"))
 tools.atlas=button("Lake map",41,297,167,60,screen.bind("atlas"),false,19)
 tools.view=button("Boat view",41,227,167,60,game.swap_view,false,19)
 tools.cruise=button("",right-230,316,187,66,game.cruise,false,19)
 tools.distance=label("",right-280,192,238,54,20,GOLD,true)
 tools.distance.add_theme_stylebox_override("normal",style(GLASS))
 tools.anchor=button("",50,608,174,72,anchor)
 tools.bait=button("",right-230,398,187,66,bait)
 tools.center=button("Look ahead",241,608,175,72,center_view,false,20)
 tools.cast=button("",right-221,501,148,148,Callable(),true)
 for state in ["normal","hover","pressed","disabled"]:
  tools.cast.get_theme_stylebox(state).set_corner_radius_all(74)
 tools.cast.button_down.connect(game.press)
 tools.cast.button_up.connect(game.release)
 tools.cancel=button("Cancel",48,608,170,72,cancel_cast)
 tools.msg=panel(center-284,119,568,52)
 tools.text=label("",center-284,119,568,52,19,PAPER,true)
 tools.guide=preload("res://guide.gd").new()
 root.add_child(tools.guide)
 tools.guide.setup(self)
 if game.lake.refuge(game.pos()):notice("No fishing")
 elif game.clock<15:notice("Cast at the fish marker for a bonus")
 elif not game.anchored:notice("Tap the map to face the fish")
 refresh()
func notice(s):
 if page=="play":
  tools.text.text=t(s)
  timeout=game.clock+5
func refresh():
 var d=f.data
 var idle=f.state==F.IDLE
 var fight=f.state==F.FIGHT
 var dir=wrapf(-game.yaw-game.look,0,TAU)
 var compass=["N","NE","E","SE","S","SW","W","NW"][roundi(dir*4/PI)%8]
 tools.info.text="%02d:%02d   ·   %s   ·   %s"%[int(d.hour),int(d.hour*60)%60,compass,t(["Clear","Mist","Rain"][d.weather])]
 tools.wallet.text="₹%d    ·    %s  %d/%d"%[d.money,t("Basket"),d.basket.size(),f.capacity()]
 tools.wallet.disabled=not idle
 tools.market.visible=idle and game.pos().distance_to(Vector2(0,13))<21.
 tools.cruise.visible=idle
 tools.cruise.text=t("Stop" if game.cruising else "Auto paddle")
 tools.distance.visible=idle and game.waypoint!=null
 if tools.distance.visible:
  var dist=game.pos().distance_to(game.waypoint)
  tools.distance.text=t("Goal")+"  ·  "+("%.2f km"%(dist/1000.) if dist>=1000 else "%d m"%roundi(dist))
 tools.view.visible=idle
 tools.atlas.visible=idle
 tools.view.text=t("First person" if game.boat_view else "Boat view")
 tools.anchor.visible=idle
 tools.center.visible=idle and abs(wrapf(game.look,-PI,PI))>.25
 tools.guide.queue_redraw()
 tools.anchor.text=t("Paddle" if game.anchored else "Anchor")
 tools.bait.visible=idle
 tools.bait.text=t("Bait")+"  ·  "+t(["Worm","Dough","Minnow"][d.bait])
 tools.cast.set_meta("caption",t(["Hold to cast","Release","Cast","Cast","Hook!","Reel",""][f.state]))
 if idle and game.lake.refuge(game.pos()):
  tools.cast.set_meta("caption",t("No fishing"))
  tools.text.text=t("Keibul Lamjao")+"   ·   "+t("No fishing")
  timeout=game.clock+.1
 tools.cast.visible=f.state not in [F.FLY,F.WAIT]
 tools.cancel.visible=not idle and f.state!=F.POWER
 tools.msg.visible=(idle and game.clock<timeout) or f.state in [F.POWER,F.WAIT,F.STRIKE,F.FIGHT]
 tools.text.visible=tools.msg.visible
 if fight:
  var advice="Ease off!" if f.tension>.71 else "Hold to reel"
  tools.text.text=t(advice)+"     ·     "+t("Reel")+"  %d%%"%roundi(f.progress*100)
 elif f.state==F.POWER:
  var delta=game.lake.shoal-game.pos()
  var aim=Vector2(-sin(game.yaw+game.look),-cos(game.yaw+game.look))
  var aligned=delta.dot(aim)>0 and abs(delta.cross(aim))<2.35
  tools.text.text=t("Release in the green zone" if aligned else "Aim for the ripples")
  if not game.accessible:tools.text.text=t("Aim at open water")
 elif f.state==F.STRIKE:tools.text.text=t("Hook!")+"   %.1f s"%f.timer
 elif f.state==F.WAIT:tools.text.text=t("Watch the float")+("   ·   +25%" if f.on_school else "")
