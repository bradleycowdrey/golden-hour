#!/usr/bin/env bash
# Archives the Mac app and uploads it to App Store Connect, after the script of the same name in Two Degrees.
#
# Signing is automatic through the App Store Connect API key, as for the iPhone app: the archive is signed for
# development, then the export signs it again for the Mac App Store, makes the installer package and uploads it.
# Xcode makes or fetches the certificates and the profile itself. The runner's Mac is never registered as a device.
# ARCHIVE_SIGNING=local is the fallback if development signing fails: the archive is signed ad hoc (entitlements
# kept) and only the export uses Apple's certificates.
#
# Env: ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8, TEAM_ID, VERSION, BUILD, and optionally ARCHIVE_SIGNING (development,
# the default, or local). Runs on macOS with Xcode and XcodeGen. Used by .github/workflows/mac-appstore.yml.
set -euo pipefail
cd "$(dirname "$0")/../mac"
: "${ASC_KEY_ID:?}" "${ASC_ISSUER_ID:?}" "${ASC_KEY_P8:?}" "${TEAM_ID:?}" "${VERSION:?}" "${BUILD:?}"
ARCHIVE_SIGNING="${ARCHIVE_SIGNING:-development}"
TMP="${RUNNER_TEMP:-$(mktemp -d)}"
ARCHIVE="$TMP/GoldenHourMac.xcarchive"

# Prints the errors in a log as annotations, then its tail, and fails.
fail_with_log() {
  grep -E "${2:-(error|fatal):}" "$1" | sort -u | head -25 | sed 's/^/::error::/' || true
  tail -40 "$1"
  exit 1
}

KEY="$TMP/AuthKey_$ASC_KEY_ID.p8"
trap 'rm -f "$KEY"' EXIT
printf '%s\n' "$ASC_KEY_P8" > "$KEY"
AUTH=(-allowProvisioningUpdates -authenticationKeyPath "$KEY" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")
case "$ARCHIVE_SIGNING" in
  development) SIGNING=(CODE_SIGN_STYLE=Automatic CODE_SIGN_IDENTITY="Apple Development" "${AUTH[@]}") ;;
  local) SIGNING=(CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="-" PROVISIONING_PROFILE_SPECIFIER="") ;;
  *) echo "::error::ARCHIVE_SIGNING must be development or local, not $ARCHIVE_SIGNING."; exit 1 ;;
esac

xcodegen generate --quiet
LOG="$TMP/mac-archive.log"
xcodebuild -project GoldenHourMac.xcodeproj -scheme GoldenHourMac -configuration Release \
  -destination "generic/platform=macOS" -archivePath "$ARCHIVE" ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO \
  MARKETING_VERSION="$VERSION" CURRENT_PROJECT_VERSION="$BUILD" DEVELOPMENT_TEAM="$TEAM_ID" \
  "${SIGNING[@]}" archive > "$LOG" 2>&1 || fail_with_log "$LOG"

# Check the archive before anything is uploaded: sandboxed, with an icon, and without the workflow's self-test.
APP="$ARCHIVE/Products/Applications/GoldenHour.app"
[[ -d "$APP" ]] || { echo "::error::The archive has no GoldenHour.app."; exit 1; }
ENTITLEMENTS="$(codesign -d --entitlements - --xml "$APP" 2>/dev/null || true)"
grep -q "com.apple.security.app-sandbox" <<< "$ENTITLEMENTS" || { echo "::error::The archived app isn't sandboxed."; exit 1; }
[[ -f "$APP/Contents/Resources/Assets.car" && -f "$APP/Contents/Resources/bridge.js" ]] || { echo "::error::The archived app has no icon or no bridge.js."; exit 1; }
if grep -q "SELFTEST passed" "$APP/Contents/MacOS/GoldenHour"; then echo "::error::The archived app contains the self-test."; exit 1; fi
echo "archive checked: $(lipo -archs "$APP/Contents/MacOS/GoldenHour"), sandboxed, icon present"

cat > "$TMP/mac-export.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>upload</string>
  <key>signingStyle</key><string>automatic</string>
  <key>teamID</key><string>$TEAM_ID</string>
</dict></plist>
PLIST
LOG="$TMP/mac-export.log"
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$TMP/mac-export.plist" \
  -exportPath "$TMP/mac-export" "${AUTH[@]}" > "$LOG" 2>&1 || fail_with_log "$LOG" "[Ee]rror"
echo "::notice::Uploaded Golden Hour for Mac $VERSION (build $BUILD) to App Store Connect. It shows under macOS once Apple finishes processing it."
