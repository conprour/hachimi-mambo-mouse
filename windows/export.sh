#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
destination=$(mktemp -d "$PWD/build/resources.XXXXXX")
ditto -x -k ../mac/Shushu-Mac-5.1.zip "$destination"
# Reuse Pet and its rendering extensions without starting the Mac event loop.
sed '/^let app = NSApplication.shared/,$d' ../mac/src/main.swift > build/main.swift
cat src/export.swift >> build/main.swift
xcrun swiftc -swift-version 5 -O build/main.swift ../mac/src/{Dance,Talk}.swift -o build/export
build/export "$destination/鼠鼠原帧讲解版.app/Contents/Resources" "$PWD/build"
sips -z 256 236 build/idle.png --out build/icon.png >/dev/null
sips --padToHeightWidth 256 256 build/icon.png --out build/square.png >/dev/null
