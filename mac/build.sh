#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
destination=$(mktemp -d "$PWD/build/shushu.XXXXXX")
ditto -x -k Shushu-Mac-5.1.zip "$destination"
app="$destination/鼠鼠原帧讲解版.app"
binary="$app/Contents/MacOS/Shushu"
xcrun swiftc -swift-version 5 -O -target arm64-apple-macosx13.0 src/main.swift src/Talk.swift src/Dance.swift -o "$binary"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
"$binary" --check
printf '%s\n' "$app"
