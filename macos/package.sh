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
cp macos/Island.icns macos/drip.bin "$app/Contents/Resources/"
cp LICENSE "$app/Contents/Resources/"
# The app contains the Blood runtime, whose licenses ask for these notices.
blood_dir="${BLOOD_HOME:-$HOME/.blood}/default"
cp "$blood_dir/LICENSE" "$app/Contents/Resources/Blood-LICENSE"
cp "$blood_dir/THIRD-PARTY-NOTICES.md" "$blood_dir/UNICODE-LICENSE.txt" "$app/Contents/Resources/"
identity=${SIGNING_IDENTITY:--}
helper="$app/Contents/Helpers/Blood Island Setup.app"
mkdir -p "$helper/Contents/MacOS" "$helper/Contents/Resources"
swift build --package-path macos/Setup -c release --disable-automatic-resolution
cp macos/Setup/.build/release/Setup "$helper/Contents/MacOS/"
cp macos/Setup/Info.plist "$helper/Contents/"
cp macos/Island.icns "$helper/Contents/Resources/"
cp macos/Setup/.build/checkouts/SwiftTerm/LICENSE "$helper/Contents/Resources/SwiftTerm-LICENSE"
codesign --force --sign "$identity" --options runtime "$helper"
if [ "$identity" = "-" ]; then
    codesign --force --sign - --options runtime --entitlements macos/entitlements.plist "$app"
else
    codesign --force --sign "$identity" --timestamp --options runtime --entitlements macos/entitlements.plist "$app"
fi
codesign --verify --deep --strict "$app"
ln -s /Applications "$volume/Applications"
cp 'macos/Getting Started.txt' "$volume/"
hdiutil create -quiet -volname 'Blood Island' -srcfolder "$volume" -fs HFS+ -format UDZO "$output"
