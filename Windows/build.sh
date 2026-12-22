#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p reports dist/BreakBuddy
. tools/env.sh
export GODOT_BIN="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT_BIN" --version | grep '^4\.7\.2\.stable'
./native/build.sh
clang++ -std=c++17 -dynamiclib native/fixture.cpp -o project/native/editor.dylib
(cd project && ./devflow test) > reports/regression.log 2>&1 || { tail -30 reports/regression.log; exit 1; }
grep 'PASS' reports/regression.log
"$GODOT_BIN" --headless --path project --export-release "Windows Desktop" "$PWD/dist/BreakBuddy/BreakBuddy.exe" > reports/export.log 2>&1
python3 tools/brand.py > reports/brand.log
python3 tools/package.py
"$GODOT_BIN" --headless --path project --main-pack "$PWD/dist/BreakBuddy/BreakBuddy.pck" --quit-after 12 --log-file "$PWD/reports/pack-start.log" -- --preview >reports/pack-check.log 2>&1
if grep 'ERROR:' reports/pack-check.log | grep -v 'Condition "ret != noErr"'; then exit 1; fi
