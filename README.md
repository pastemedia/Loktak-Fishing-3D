# Loktak · Fish basket 0.9

[Previous v0.5 APK](https://github.com/pastemedia/Loktak-Fishing-3D/releases/download/v0.5/Loktak-0.5.apk) · [Release notes](https://github.com/pastemedia/Loktak-Fishing-3D/releases/tag/v0.5)

An offline, landscape fishing prototype for ARM64 Android. The included APK is a debug-signed test build. Android 10 or later with Vulkan is recommended. The stock export template declares API 24 as its installation minimum. No Play Store or production signing credentials are included.

## Storing fish in the canoe

Choose Keep after landing a fish. Tap the gold Basket counter at the upper right when the rod is idle to anchor and look into the woven bamboo basket ahead of your seat. The list shows the species, weight and sale price of each catch, with total weight and value. Use Back to resume fishing. At the jetty, Sell all empties the basket and credits the proceeds. The Large basket upgrade raises capacity from five fish to twelve.

The eight species have different body profiles, markings, eyes and fins. The models in the basket use fewer triangles than those on the catch screen. Stored fish are scaled by weight within the dimensions of the basket and stacked in layers. Lengths are illustrative.

The locally built APK uses the original v0.5 package and debug certificate. It cannot read the separate saves of the v0.6 through v0.8 preview apps.

## Android preview and scenery

Download the Loktak-Creel-Android artifact from the [single-canoe build](https://github.com/pastemedia/Loktak-Fishing-3D/actions/workflows/canoe.yml). Extract the APK and install it on ARM64 Android. This debug preview uses its own application ID and save, separate from Voyage and the v0.5 release.

From the pause menu, select Aerial to survey the fishing enclosures or Lake view to look around at water level. Swipe to turn or tilt the view. Tap to return. The canoe remains anchored. The opening time for a new game is 09:09. Daylight, dusk, mist and rain change the reflected sky and appearance of the water.

The photos informed 3D vegetation, bamboo stakes, village architecture, hill shapes, water colour and the arrangement of circular, oval and rounded rectangular athaphums. These features are modeled interpretations. The original photographs are not packaged in the game. Each new fishing enclosure has a break in the rim. Use the minimap to find its entrance. The placement is deterministic so the same enclosures reload as you travel.

## Play

Use the same app ID and signing certificate when installing an update to keep progress. Uninstalling deletes the save. Android may ask for permission to install this file. Under Settings, switch languages, mute sound or use 75% graphics to lower the 3D rendering resolution and turn off nearby mirrored geometry, anti-aliasing and directional shadows.

1. Choose Begin journey or Continue. Drag upward on the left to paddle and sideways to turn. Swipe the right side to look around. Look ahead restores the forward view. Tap Anchor to stop. On desktop, arrow keys steer, mouse drag changes direction and Space operates the rod.
2. The north-up map shows the canoe in white, the jetty in gold and feeding fish in turquoise. Tap the map to turn the camera toward the feeding spot. Paddle to explore or fish from your starting point.
3. Tap Bait to cycle between worms, dough and minnows. The journal lists habitat, preferred bait and personal records. Matching bait shortens the wait. Fishing outside a feeding spot still works.
4. Hold the gold hook button. The projected landing ring shows range, and a red warning indicates an obstruction. Release when the marker crosses the mint band. If you miss it, keep holding for another pass. A cast within 2.35 metres of feeding fish gets a quicker bite and 25% more value. The feeding spot changes after landing a fish.
5. At the bite signal, tap Hook before the countdown expires. Hold Reel to increase tension, then ease off and press again before tension drops too far. The mint zone speeds up reeling. The thin gold bar tracks progress. Avoid both red ends.
6. Keep or release the fish. The third catch each game day earns ₹80. Sell the basket at the jetty market and purchase equipment. Upgrades apply automatically. Menu → Return to jetty instantly returns to the market and cancels a pending cast.
7. The game saves on purchases, catch decisions, backgrounding and every two seconds while moving and every 20 seconds while stationary. A backup is kept. Unfinished casts are discarded on reopening. An in-game day lasts 60 minutes of active play.

## Explore Loktak in 0.5

While the rod is idle, tap Lake map. Choose one of eight stops or tap water and press Travel. Travel is free, anchors the boat facing east and keeps your catch and equipment. Selecting a point near land can move the destination to nearby clear water. Use + to zoom around your selection, drag to pan and use − to zoom out. Back resumes play in place. At Thanga you can sell fish as usual. Keibul Lamjao is a sightseeing refuge with fishing disabled in the game.

The world spans about 11.6 km east to west and 22.3 km north to south, including land. Approximately 86 km² of water is modeled before adding floating vegetation. There are no loading screens between basins. The game maintains a five-by-five grid of nearby scenery sectors and interpolates elevation profiles from 117 viewpoints.

## Paddle and resume in the Voyage preview

Use the left stick to paddle and steer anywhere on connected water. For longer crossings tap Auto paddle and steer with horizontal drags. Pull back, tap Stop or anchor to stop. Select a destination in Lake map and tap Mark to show its bearing and distance. The gold dot shows direction only. You steer through the channels yourself. The canoe stops within five metres of the goal. Travel remains a separate instant jump.

Continue restores the canoe position, heading, camera and waypoint, with the boat anchored. Moving checkpoints occur every two seconds. Anchor, menus and Android backgrounding also save. If the saved position is obstructed, the game searches nearby water first. This independently signed Voyage preview installs alongside earlier builds and starts with its own save.

## Single canoe preview

The player sits on the centreline of one narrow wooden canoe. Drag forward to paddle and pull back to reverse. A sideways drag makes a sweep turn. Reduce the drag for gentler strokes. Release to glide and tap Anchor to stop. A single wake follows the hull. The raised fishing shelter and bamboo lookout near Thanga are artistic interpretations of the supplied lake photos.

The GitHub Actions preview uses a separate application ID and an independent save. The v0.5 release linked above still uses the paired hulls.

Tap Boat view under the map to follow the seated paddler. Swipe on the right to orbit the boat. Tap First person to return to the fishing seat. Casting temporarily brings the camera forward. After fishing, the previous view resumes. Boat view can also be combined with Menu → Lake view to inspect the hulls without the controls. The camera preference persists between sessions.

The paddle follows a stroke cycle with a water entry, pull, lift and recovery. Movement and steering check the keel and both edges of the tapered hull. The jetty is the fallback if no safe nearby position exists.

## Graphics in 0.3

Open Menu → Lake view while the line is out of the water. The canoe anchors and the touch controls disappear. Swipe to look around. The hint fades after two seconds. Tap once or press Back to return to the menu. Lake view holds game time steady while the water and surrounding scene animate.

Dawn and daytime use two HDR sky panoramas and the same lighting data for rippled reflections. The scene adds textured timber, woven bamboo and corrugated roofing, leafy trees, wind in the reeds, curved lotus petals, a moored angler, finer fishing tackle, a leather glove and coiled cord. The high resolution textures increase download size and memory use. Switch to 75% graphics if needed on older phones.

The photographic skies and material textures come from Poly Haven under CC0. The skies are lighting references from other locations. The lake geography still comes from map and elevation data. See game/NOTICES.txt for the asset URLs. The archive contains the runtime textures so the game works offline.

## Changes in 0.2

Rippled water reflections, lotus beds, a stilt hut, layered hills, moving clouds, shadows, stars, new fish geometry and scale shading. The bite and reel have distinct sounds. Nearby vegetation is indexed in 32-metre cells for collision and casting checks.

## Source and testing

Open game/project.godot in Godot 4.7.2. All meshes and sounds are generated locally in GDScript. No game server or runtime download is needed. The native Linux test runner expects a POSIX shell and Godot in PATH. From the source root run

    godot --headless --path game --import
    sh tools/test.sh
    python3 tools/check_lake.py --pens  # Shapely 2.1+ after the Linux test run
    godot --path game

Use Godot's matching Android export templates, an Android SDK with platform tools and build tools 36, and a configured JDK and debug keystore. Run

    godot --headless --path game --export-debug Android ../Loktak.apk

The test runner creates an isolated save directory. It exercises the scene and injects touch input. Real device checks remain necessary for frame pacing, audio, haptics, safe areas, Android lifecycle behaviour and sustained thermal load.

## Reference data and limits

Coordinates are metres east and south from 93.824° E, 24.5294216° N projected in WGS 84 / UTM zone 46N. The complete mapped Loktak relation 9207024 includes about 73 km² of water. The larger 266 km² Ramsar site (https://rsis.ramsar.org/ris/463) includes wetlands. The game extends the lake with adjacent basins, northern pools inferred from satellite land cover, and waterways including Khordak. Channel widths and links between disconnected water bodies are modeled. The overview simplifies the shore for readability. Water levels, settlements, floating vegetation, wildlife and landing points are approximations. No field validation was performed. This game is unsuitable for navigation or identifying legal fishing areas. Species, names, habitats, prices and Meitei Mayek text require local review. Audio is synthesized.

- Map data © OpenStreetMap contributors, https://www.openstreetmap.org/copyright. Derived land and water coordinates in game/loktak.json are available under ODbL 1.0, https://opendatacommons.org/licenses/odbl/1-0/. Source https://api.openstreetmap.org/api/0.6/map?bbox=93.73,24.397,93.91,24.66
- Land cover © ESA WorldCover project 2021. Contains modified Copernicus Sentinel data (2021) processed by ESA WorldCover consortium. WorldCover 2021 v200 https://doi.org/10.5281/zenodo.7254221 (CC BY 4.0, https://creativecommons.org/licenses/by/4.0/). Cropped, reprojected and adapted from https://esa-worldcover.s3.eu-central-1.amazonaws.com/v200/2021/map/ESA_WorldCover_10m_2021_v200_N24E093_Map.tif
- Terrain profiles from publicly available AWS Terrain Tiles, Mapzen, SRTM / NASA. See https://registry.opendata.aws/terrain-tiles/ and https://s3.amazonaws.com/elevation-tiles-prod/skadi/N24/N24E093.hgt.gz
- Noto fonts are packaged with their copyright and license in game/FONT-LICENSE.txt. Godot is distributed under the MIT license, https://godotengine.org/license/.

The supplied APK also runs through sh tools/icon.sh from the source root to restore an optional themed icon resource reference, align the archive and re-sign with the same debug key. This optional helper expects ANDROID_HOME, XDG_DATA_HOME, Python 3 and the default Godot debug keystore.

## Regenerate geography

Save the three downloads above as region.osm, world.tif and N24E093.hgt.gz. Install GDAL, numpy, pyproj, Pillow and Shapely 2.1+ with GEOS 3.10+. Changes to OSM may require updating way IDs. From the source root run

    gdal_translate -projwin 93.72 24.68 93.94 24.38 world.tif manipur.tif
    gdalwarp -t_srs EPSG:32646 -tr 10 10 -te 574465.395 2699092.093 594465.395 2729092.093 -ot Byte manipur.tif utm.tif
    python tools/map.py region.osm N24E093.hgt.gz utm.tif
