#!/bin/sh
set -eu
export XDG_DATA_HOME=$(mktemp -d)
export LOKTAK_TEST=1
godot --headless --path game --script res://tests/run.gd
