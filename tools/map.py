"""Build Loktak geography from region.osm, elevation and UTM-aligned WorldCover (see README)."""
import sys,json,gzip,xml.etree.ElementTree as ET
import numpy as np
from pyproj import Transformer
r=ET.parse(sys.argv[1]).getroot()
tr=Transformer.from_crs(4326,32646,always_xy=True).transform
origin=tr(93.824,24.5294216)
def local(x,y):
 a,b=tr(x,y)
 return [round(a-origin[0],2),round(origin[1]-b,2)]
n={x.get('id'):local(float(x.get('lon')),float(x.get('lat'))) for x in r.findall('node')}
def way(i):return [n[a.get('ref')] for a in r.find(f"way[@id='{i}']").findall('nd')]
from shapely.geometry import Polygon,LineString,Point,box
from shapely.ops import linemerge
rel=r.find("relation[@id='9207024']")
ways=lambda role:[way(m.get("ref")) for m in rel.findall("member") if m.get("role")==role]
outer=linemerge(ways("outer"))
from shapely import get_parts,prepare,contains_xy,constrained_delaunay_triangles
from shapely.ops import unary_union,nearest_points
from PIL import Image
import math,random
assert outer.is_ring
main=Polygon(outer,ways('inner'))
south=Polygon(way(37106437))
east=Polygon(way(666279360))
north=Polygon(way(664776019))
park=Polygon(way(666320344))
cover=np.asarray(Image.open(sys.argv[3]))
assert cover.shape==(3000,2000)
def surface(x,y):
 return int(cover[int((y+16000)/10),int((x+9000)/10)])
# Map the pools in the northern wetland. The short links are game passages.
pools=[]
for j in range(46,160,2):
 for i in range(107,216,2):
  x=i*40-9000;y=j*40-16000
  if north.contains(Point(x,y)) and surface(x,y)==80:
   pools.append(Point(x,y).buffer(80,quad_segs=3))
channel=LineString([(-1810,-9160),(-1460,-9630),(-1880,-10260),(-1340,-11950),(-2520,-12640),(-2610,-13710),(-3780,-13820)]).buffer(72)
northwater=max(get_parts(unary_union([channel,*pools]).buffer(44).buffer(-44)),key=lambda a:a.area).simplify(12)
# Keep the unsimplified mapped islands and shoreline, except at the mouths of connectors.
def link(a,b):
 p,q=nearest_points(a,b)
 return LineString([p,q]).buffer(42,quad_segs=6)
water=unary_union([main,south,east,northwater,link(main,south),link(main,east),link(main,northwater)])
# Follow the mapped waterway centre lines, allowing room for the canoe.
for code in [228035951,1523763996,1331760552]:
 river=LineString(way(code)).simplify(6).buffer(37,quad_segs=3)
 print(code,water.distance(river))
 water=unary_union([water,river,link(water,river)]).simplify(.04)
assert water.geom_type=='Polygon' and water.is_valid
prepare(water)
print("Mapped lake, extended game water (km²)",main.area/1e6,water.area/1e6,water.bounds)
def coords(ring):
 return [[round(x,2),round(y,2)] for x,y in list(ring.coords)[:-1]]
def rings(poly):return [coords(a) for a in [poly.exterior,*poly.interiors]]
# Tile both collision geometry and the minimap. Missing tiles are dry land.
tiles=[]
size=384
a,b,c,d=water.bounds
for x in range(math.floor(a/size),math.ceil(c/size)):
 for y in range(math.floor(b/size),math.ceil(d/size)):
  rect=box(x*size,y*size,(x+1)*size,(y+1)*size)
  if not water.intersects(rect):continue
  land=[]
  for poly in get_parts(rect.difference(water)):
   if poly.area<.001:continue
   if poly.interiors:
    land.extend(coords(part.exterior) for part in get_parts(constrained_delaunay_triangles(poly)))
   else:land.append(coords(poly.exterior))
  tiles.append([x,y,land])
# Give the 3D shoreline a continuous land surface with no tile seams.
ground=box(a-2200,b-2200,c+2200,d+2200).difference(water)
triangles=[coords(t.exterior) for t in get_parts(constrained_delaunay_triangles(ground))]
# Each bank segment records a direction into dry land and its local vegetation.
banks=[]
for ring in [water.exterior,*water.interiors]:
 seg=ring.segmentize(48)
 for p,q in zip(seg.coords, list(seg.coords)[1:]):
  x,y=(p[0]+q[0])*.5,(p[1]+q[1])*.5
  dx,dy=q[0]-p[0],q[1]-p[1]
  l=math.hypot(dx,dy)
  if l<.02:continue
  nx,ny=dy/l,-dx/l
  if contains_xy(water,x+nx*.05,y+ny*.05):nx,ny=-nx,-ny
  z=surface(x+nx*40,y+ny*40)
  if park.contains(Point(x,y)) or north.contains(Point(x,y)):z=90
  if abs(x)<1200 and abs(y)<900:z=50
  banks.append([round(e,2) for e in (*p,*q)]+[round(nx,4),round(ny,4),z])
# Approximate phumdi concentrations from vegetation and wetland classes.
rng=random.Random(824)
patches=[[25,30,7],[55,-8,9]]
for _ in range(8200):
 x=round(rng.uniform(a,c));y=round(rng.uniform(b,d))
 if x*x+y*y<140**2 or not contains_xy(water,x,y):continue
 z=surface(x,y)
 if rng.random()>(.19 if z==80 else .94):continue
 if rng.random()<.062 and z==80 and not park.contains(Point(x,y)):
  for j in range(26):
   u=round(x+math.cos(j*math.pi/13)*38)
   v=round(y+math.sin(j*math.pi/13)*38)
   if contains_xy(water,u,v):patches.append([u,v,4.9])
 else:patches.append([x,y,rng.randint(4,9 if z==80 else 16)])
print(len(tiles),len(triangles),len(banks),len(patches))
dem=np.frombuffer(gzip.open(sys.argv[2]).read(),dtype='>i2').reshape(3601,3601)
# Horizon lookup texture. Each azimuth has a 9 x 13 grid of viewpoints.
import base64
h=np.zeros((3,13,360,9),dtype=np.uint8)
for layer,(low,high) in enumerate([(1200,4000),(4000,11000),(11000,29000)]):
 d=np.arange(low,high,40)
 a=np.arange(360)[:,None]*np.pi/180
 dx=np.cos(a)*d
 dy=np.sin(a)*d
 for row in range(13):
  for col in range(9):
   x=np.rint((.824+(dx+2000*(col-4))/101320)*3600).astype(int)
   y=np.rint((.4705784+(dy+2000*(row-8))/110780)*3600).astype(int)
   ok=(x>=0)&(x<=3600)
   slopes=np.maximum(0,((dem[y,x.clip(0,3600)].astype(float)-768)/d*ok).max(axis=1))
   smooth=sum(np.roll(slopes,k)*(3-abs(k))/9 for k in range(-2,3))
   h[layer,row,:,col]=np.clip(np.rint(smooth*1000),0,255)
h=base64.b64encode(h.tobytes()).decode('ascii')
data=dict(tiles=tiles,ground=triangles,banks=banks,patches=patches,hills=h,
          water=rings(water),overview=rings(water.simplify(14)),park=coords(park.exterior),north=coords(north.exterior))
json.dump(data,open("game/loktak.json","w"),separators=(',',':'))
