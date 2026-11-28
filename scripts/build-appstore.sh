#!/bin/bash
# Copyright (C) 2026 Raul Silva
# SPDX-License-Identifier: GPL-3.0-or-later
# Mac App Store build: sandboxed, signed .pkg, optionally uploaded.
#   scripts/build-appstore.sh            # archive + export build/appstore/Muview.pkg
#   scripts/build-appstore.sh --upload   # archive + export + upload to App Store Connect
# Needs an App Store Connect API key in the environment:
#   ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_PATH
# Bump CURRENT_PROJECT_VERSION in project.yml before every upload.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=build/appstore
ARCHIVE="$OUT/Muview.xcarchive"
mkdir -p "$OUT"

AUTH=(-allowProvisioningUpdates)
if [[ -n "${ASC_KEY_ID:-}" ]]; then
    AUTH+=(-authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID"
           -authenticationKeyPath "$(eval echo "$ASC_KEY_PATH")")
fi

xcodegen generate >/dev/null
rm -rf "$ARCHIVE"
xcodebuild -project Muview.xcodeproj -scheme Muview -configuration Release \
    -archivePath "$ARCHIVE" -destination 'generic/platform=macOS' \
    CODE_SIGN_ENTITLEMENTS=Muview/MuviewAppStore.entitlements "${AUTH[@]}" archive | tail -2

DEST=export
[[ "${1:-}" == "--upload" ]] && DEST=upload
cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key><string>app-store-connect</string>
    <key>destination</key><string>$DEST</string>
    <key>signingStyle</key><string>automatic</string>
    <key>teamID</key><string>JCPDNB5CL5</string>
    <key>uploadSymbols</key><true/>
</dict>
</plist>
PLIST
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$OUT" \
    -exportOptionsPlist "$OUT/ExportOptions.plist" "${AUTH[@]}" | tail -3

if [[ "$DEST" == upload ]]; then
    echo "Uploaded. The build appears in App Store Connect after processing (5-30 min)."
else
    ls -l "$OUT"/*.pkg
fi
