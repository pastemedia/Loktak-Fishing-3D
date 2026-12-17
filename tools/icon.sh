#!/bin/sh
# Godot 4.7.2 copies themed_icon.xml to icon.xml while leaving a second resource reference.
# Restore the second file for Android tools that validate all mipmap configurations.
set -eu
B="$ANDROID_HOME/build-tools/36.0.0"
WORK=$(mktemp -d)
cp Loktak.apk "$WORK/game.apk"
python3 - "$WORK/game.apk" <<'PY'
from zipfile import ZipFile
import sys
with ZipFile(sys.argv[1],"a") as archive:
    name="res/mipmap-anydpi-v26/themed_icon.xml"
    if name not in archive.namelist():
        archive.writestr(name,archive.read("res/mipmap-anydpi-v26/icon.xml"))
PY
"$B/zipalign" -f -P 16 4 "$WORK/game.apk" "$WORK/align.apk"
"$B/apksigner" sign --ks "$XDG_DATA_HOME/godot/keystores/debug.keystore" --ks-pass pass:android --out "$WORK/final.apk" "$WORK/align.apk"
"$B/apksigner" verify --verbose "$WORK/final.apk"
"$B/zipalign" -c -P 16 4 "$WORK/final.apk"
"$B/aapt2" dump badging "$WORK/final.apk" | head -5
cp "$WORK/final.apk" Loktak.apk
cp "$WORK/final.apk.idsig" Loktak.apk.idsig
