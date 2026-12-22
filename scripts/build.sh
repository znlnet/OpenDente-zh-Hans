#!/bin/bash
set -euo pipefail
python3 scripts/check.py
xcodegen generate
common=(-project OpenDente.xcodeproj -scheme OpenDente -derivedDataPath "$PWD/build" CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=)
xcodebuild "${common[@]}" -configuration Debug -destination 'platform=macOS' test
xcodebuild "${common[@]}" -configuration Release -destination 'generic/platform=macOS' ARCHS=arm64 ONLY_ACTIVE_ARCH=NO build
app=build/Build/Products/Release/OpenDente.app
helper="$app/Contents/Library/HelperTools/com.opendente.helper"
test -x "$helper"
file "$app/Contents/MacOS/OpenDente" | grep -q arm64
file "$helper" | grep -q arm64
plutil -lint "$app/Contents/Library/LaunchDaemons/com.opendente.helper.plist"
codesign --verify --strict "$helper"
codesign --verify --deep --strict "$app"
mkdir -p dist
ditto -c -k --keepParent "$app" dist/OpenDente-zh-Hans-arm64.zip
cp LICENSE dist/
(cd dist && shasum -a 256 *.zip > SHA256SUMS.txt)
