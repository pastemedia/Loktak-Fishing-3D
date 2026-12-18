extends RefCounted
enum {IDLE,POWER,FLY,WAIT,STRIKE,FIGHT,LANDED}
var stock=JSON.parse_string(FileAccess.get_file_as_string("res://stock.json"))
var state=IDLE
var data={}
var timer=0.
var power=0.
var target=Vector2.ZERO
var tension=0.
var progress=0.
var reeling=false
var species=0
var kg=0.
var price=0
var reason=""
var on_school=false
var record=false
var catch_bonus=0
var charge_time=0.
var strike_window=0.
var grace=0.
func range_m():
 return 5+power*(28 if owns(2) else 17)
func near_school(end,lake):
 return end.distance_to(lake.shoal)<=2.35
func sweet():
 return tension>=.26 and tension<=.72
const SAVE="user://loktak.json"
var loaded_save=false
var recovered=false
func fresh():
 data={"version":1,"money":0,"basket":[],"gear":[],"best":{},"hour":9.15,"x":6.,"z":13.,"yaw":-PI/2,"bait":0,"lang":0,"sound":true,"scale":1.,"day":1,"count":0,"weather":0}
 reset()
func _init():
 fresh()
 for path in [SAVE,SAVE+".new",SAVE+".bak"]:
  if not FileAccess.file_exists(path):continue
  var d=JSON.parse_string(FileAccess.get_file_as_string(path))
  if d is Dictionary and d.get("version")==1 and d.has_all(data.keys()):
   loaded_save=true
   recovered=path!=SAVE
   data=d
   data.lang=int(data.lang)
   data.bait=int(data.bait)
   data.weather=int(data.weather)
   return
func save():
 var file=FileAccess.open(SAVE+".new",FileAccess.WRITE)
 if not file:return false
 file.store_string(JSON.stringify(data,"",true,true))
 file.flush()
 var written=file.get_error()==OK
 file.close()
 if not written:return false
 var dir=DirAccess.open("user://")
 if not recovered and dir.file_exists("loktak.json"):
  if dir.rename("loktak.json","loktak.json.bak")!=OK:return false
 if dir.rename("loktak.json.new","loktak.json")!=OK:return false
 recovered=false
 loaded_save=true
 return true
func owns(i):
 return str(i) in data.gear
func capacity():
 return 12 if owns(4) else 5
func value():
 var amount=0
 for fish in data.basket:amount+=int(fish[2])
 return amount
func sell():
 data.money+=value()
 data.basket.clear()
func buy(i):
 var cost=stock.gear[i][2]
 if data.money>=cost and not owns(i):
  data.money-=cost
  data.gear.append(str(i))
func reset(msg=""):
 reason=msg
 state=IDLE
 power=0.
 reeling=false
 timer=0.
func press():
 match state:
  IDLE:
   reason=""
   charge_time=0.
   state=POWER
  STRIKE:
   state=FIGHT
   grace=.7
   tension=.4
   progress=.08
   timer=0.
   reeling=true
  FIGHT:reeling=true
func cast(p,dir,lake):
 reeling=false
 if state!=POWER:return
 var dist=range_m()
 target=p+dir*dist
 if not lake.clear_cast(p,dir,dist):
  reset("Aim at open water")
  return
 on_school=near_school(target,lake)
 power=0.
 state=FLY
 timer=.82
func select_fish(zone):
 var weights=PackedFloat32Array()
 for f in stock.fish:
  var dt=abs(data.hour-f[4])
  weights.append((6. if f[2]==zone else .35)*(3 if data.bait==f[3] else 1)*(2 if min(dt,24-dt)<3 else 1))
 species=RandomNumberGenerator.new().rand_weighted(weights)
 var f=stock.fish[species]
 kg=snapped(randf_range(f[5],f[6]),.01)
 price=roundi(kg*f[7])
func tick(dt,lake):
 match state:
  POWER:
   charge_time+=dt
   # Keep casts retriable without lifting the finger, even with the longer rod.
   power=clamp(pingpong(charge_time*.59,1.13),0.,1.)
  FLY:
   timer-=dt
   if timer<=0:
    state=WAIT
    select_fish(lake.habitat(target))
    timer=randf_range(1.3,2.6) if on_school else randf_range(4,8)
    if data.bait==stock.fish[species][3]:timer*=.8
  WAIT:
   timer-=dt
   if timer<=0:
    state=STRIKE
    strike_window=5.2 if owns(0) else 4.
    timer=strike_window
  STRIKE:
   timer-=dt
   if timer<=0:reset("Missed bite")
  FIGHT:
   timer+=dt
   grace=max(0.,grace-dt)
   var pull=(1.+sin(timer*(2.+species*.18)))*.061+kg*.026
   if reeling:
    tension+=dt*(pull+.16)*(.72 if owns(1) else 1.)
   elif grace<=0.:
    tension-=dt*max(.18,.39-pull)
   var rate=(.31 if owns(3) else .225)/(1.+kg*.145)
   progress+=dt*(rate*(1.35 if sweet() else .83) if reeling else -.017)
   if owns(6):tension=lerp(tension,.5,dt*.53)
   if tension>=1.:reset("Line broke")
   elif tension<0. or progress<0.:reset("Fish escaped")
   elif progress>=1.:
    state=LANDED
    reeling=false
    var key=str(species)
    record=kg>data.best.get(key,0.)
    catch_bonus=roundi(price*.25) if on_school else 0
    price+=catch_bonus
    data.best[key]=max(data.best.get(key,0.),kg)
    data.count+=1
    if data.count==3:data.money+=80
func finish(keep):
 if state!=LANDED:return
 if keep and data.basket.size()>=capacity():return
 if keep:data.basket.append([species,kg,price])
 reset()
