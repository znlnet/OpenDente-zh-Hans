#!/bin/bash
set -euo pipefail
python3 scripts/check.py
xcodegen generate
args=(-project OpenDente.xcodeproj -scheme OpenDente -destination 'platform=macOS,arch=arm64' -derivedDataPath "$PWD/build" CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=)
xcodebuild "${args[@]}" -configuration Debug test
xcodebuild "${args[@]}" -configuration Release build
app=build/Build/Products/Release/OpenDente.app
helper="$app/Contents/Library/HelperTools/com.opendente.helper"
test -x "$helper"
plutil -lint "$app/Contents/Library/LaunchDaemons/com.opendente.helper.plist"
codesign --verify --strict "$helper"
codesign --verify --deep --strict "$app"
mkdir -p dist
ditto -c -k --keepParent "$app" dist/OpenDente-zh-Hans-arm64.zip
cp LICENSE dist/
(cd dist && shasum -a 256 *.zip > SHA256SUMS.txt)
