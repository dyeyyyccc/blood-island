#!/bin/sh
# Usage: macos/package.sh /path/to/new.dmg
set -eu
test "$#" -eq 1 || { echo "Supply an output DMG path." >&2; exit 2; }
case "$1" in /*) output=$1 ;; *) output="$PWD/$1" ;; esac
cd "$(dirname "$0")/.."
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
volume="$stage/volume"
app="$volume/Blood Island.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build --release -o "$app/Contents/MacOS/island"
cp macos/Info.plist "$app/Contents/"
cp macos/Island.icns "$app/Contents/Resources/"
identity=${SIGNING_IDENTITY:--}
if [ "$identity" = "-" ]; then
    codesign --force --sign - --options runtime --entitlements macos/entitlements.plist "$app"
else
    codesign --force --sign "$identity" --timestamp --options runtime --entitlements macos/entitlements.plist "$app"
fi
codesign --verify --strict "$app"
ln -s /Applications "$volume/Applications"
cp 'macos/Getting Started.txt' "$volume/"
hdiutil create -quiet -volname 'Blood Island' -srcfolder "$volume" -fs HFS+ -format UDZO "$output"
