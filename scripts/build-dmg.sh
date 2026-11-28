#!/bin/bash
# Copyright (C) 2026 Raul Silva
# SPDX-License-Identifier: GPL-3.0-or-later
# Direct-download build (outside the Mac App Store): dist/Muview-<version>.dmg
#   - archives the Xcode project (universal, hardened runtime, not sandboxed)
#   - exports with Developer ID Application signing
#   - drag-to-Applications DMG, signed with Developer ID
#   - notarized + stapled when NOTARY_PROFILE names a notarytool keychain profile
#       NOTARY_PROFILE=observer-notary scripts/build-dmg.sh
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="$(grep -m1 'MARKETING_VERSION' project.yml | sed 's/.*: *"\(.*\)"/\1/')"
IDENTITY="Developer ID Application: Raul Silva (JCPDNB5CL5)"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"
OUT=build/direct
ARCHIVE="$OUT/Muview.xcarchive"
APP="$OUT/export/Muview.app"
DMG="dist/Muview-$VERSION.dmg"
mkdir -p "$OUT" dist

echo "==> Archiving $VERSION"
xcodegen generate >/dev/null
rm -rf "$ARCHIVE" "$OUT/export"
xcodebuild -project Muview.xcodeproj -scheme Muview -configuration Release \
    -archivePath "$ARCHIVE" -destination 'generic/platform=macOS' -allowProvisioningUpdates archive | tail -2
cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key><string>developer-id</string>
    <key>signingStyle</key><string>automatic</string>
    <key>teamID</key><string>JCPDNB5CL5</string>
</dict>
</plist>
PLIST
echo "==> Exporting with Developer ID"
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$OUT/export" \
    -exportOptionsPlist "$OUT/ExportOptions.plist" -allowProvisioningUpdates | tail -2

echo "==> Verifying app signature"
codesign --verify --deep --strict --verbose=2 "$APP"
codesign -dvv "$APP" 2>&1 | grep -E "Authority=Developer ID Application|flags=|Timestamp"
lipo -info "$APP/Contents/MacOS/Muview"

echo "==> Building DMG"
STAGE="$OUT/dmg-stage"
rm -rf "$STAGE" "$DMG"; mkdir -p "$STAGE"
ditto "$APP" "$STAGE/Muview.app"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "Muview" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG" >/dev/null
rm -rf "$STAGE"
codesign --force --sign "$IDENTITY" --timestamp "$DMG"

if [[ -n "$NOTARY_PROFILE" ]]; then
  echo "==> Notarizing (profile $NOTARY_PROFILE)"
  xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$DMG"
  xcrun stapler staple "$APP"
  xcrun stapler validate "$DMG"
  spctl -a -vv -t open --context context:primary-signature "$DMG"
  spctl -a -vv -t exec "$APP"
else
  echo "NOTARY_PROFILE not set: DMG is signed but NOT notarized."
fi
ls -l "$DMG"; shasum -a 256 "$DMG"
