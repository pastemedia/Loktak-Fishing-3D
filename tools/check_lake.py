"""Check continuous paddling clearance using the bundled full-detail shoreline."""
import json, sys
from shapely.geometry import LineString
from shapely.geometry import Polygon, Point, box
from shapely import union_all, get_parts
from pathlib import Path

data = json.loads(Path("game/loktak.json").read_text())
outline, *holes = data["water"]
water = Polygon(outline, holes).buffer(0)
hazards = [Point(x, y).buffer(r, quad_segs=12) for x, y, r in data["patches"]]
hazards += [box(-1.5, 0, 1.5, 15), Point(28, -1.8).buffer(3.35)]
if "--pens" in sys.argv:
    pens = json.loads(Path("/tmp/loktak-pens.json").read_text())
    hazards.extend(LineString(path).buffer(1.8, quad_segs=3) for path in pens)
open_water = water.difference(union_all(hazards))
stops = {"Thanga":(6,13), "North marsh":(-2600,-13700), "Yangoi":(-1800,-8790),
         "West lake":(-5260,-2900), "Karang":(200,-2050), "Sendra":(-3400,1000),
         "Keibul Lamjao":(4430,3830), "Khordak":(2982,8044)}
# A 3.4 m radius includes the entire rotating 6.3 m canoe and both rails.
for radius in (3.4, 1.0, 0.5):
    parts = sorted(get_parts(open_water.buffer(-radius)), key=lambda p:p.area, reverse=True)
    main = parts[0]
    missing = [name for name, xy in stops.items() if not main.covers(Point(xy))]
    print("Clearance", radius, "connected km2", round(main.area/1e6,2), "unreachable", missing, flush=True)
    if radius == 3.4:
        blocked = missing
        for part in parts[1:]:
            if part.area > 100000:
                from shapely.ops import nearest_points
                print("Gap",part.bounds,nearest_points(main,part))
assert not blocked, blocked
