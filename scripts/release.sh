#!/bin/sh
# Archive Lyricar for App Store Connect, export an IPA, and optionally upload.
#
#   scripts/release.sh [--dry-run] [--upload] [--skip-archive]
#
# Default is a dry run: print the plan, check tools and env var names, change nothing
# that talks to Apple. Pass --upload only after the paid team exists and the owner
# asked to send a build. This script never uploads unless --upload is set.
#
# Required for a signed archive (not for --dry-run):
#   DEVELOPMENT_TEAM                 paid team ID, or Config/Local.xcconfig
#   LYRICAR_BUNDLE_PREFIX            reverse DNS prefix, e.g. dev.adatepe
#   SPOTIFY_CLIENT_ID                Spotify app client ID
#
# Required for --upload (App Store Connect API key, never committed):
#   APP_STORE_CONNECT_API_KEY_ID     key ID
#   APP_STORE_CONNECT_ISSUER_ID      issuer UUID
#   APP_STORE_CONNECT_API_KEY_PATH   path to AuthKey_XXXXXX.p8
#
# Optional:
#   LYRICAR_BUILD_NUMBER             overrides CURRENT_PROJECT_VERSION
set -eu
cd "$(dirname "$0")/.."
. scripts/config.sh

DRY=1
UPLOAD=0
SKIP_ARCHIVE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --upload) UPLOAD=1; DRY=0 ;;
    --archive) DRY=0 ;;
    --skip-archive) SKIP_ARCHIVE=1 ;;
    -h|--help) sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option $arg" >&2; exit 2 ;;
  esac
done

TEAM="${DEVELOPMENT_TEAM:-$(lyricar_setting DEVELOPMENT_TEAM)}"
PREFIX="${LYRICAR_BUNDLE_PREFIX:-$(lyricar_setting LYRICAR_BUNDLE_PREFIX)}"
CLIENT="${SPOTIFY_CLIENT_ID:-$(lyricar_setting SPOTIFY_CLIENT_ID)}"
BUILD="${LYRICAR_BUILD_NUMBER:-}"
ARCHIVE=build/Lyricar.xcarchive
EXPORT=build/export
IPA="$EXPORT/Lyricar.ipa"

echo "Lyricar release"
echo "  team: ${TEAM:-<missing>}"
echo "  bundle prefix: ${PREFIX:-<missing>}"
echo "  Spotify client ID: $([ -n "$CLIENT" ] && echo set || echo missing)"
echo "  archive: $ARCHIVE"
echo "  export: $EXPORT"
echo "  upload: $([ "$UPLOAD" = 1 ] && echo yes || echo no)"

need() {
  command -v "$1" >/dev/null || { echo "$1 not found" >&2; exit 1; }
}
need xcodebuild
need xcodegen
need xcrun

if [ "$DRY" = 1 ]; then
  echo "Dry run: no archive, no export, no upload."
  echo "Would run: xcodegen generate"
  echo "Would run: xcodebuild archive -project Lyricar.xcodeproj -scheme Lyricar -configuration Release -destination generic/platform=iOS -archivePath $ARCHIVE"
  echo "Would run: xcodebuild -exportArchive -archivePath $ARCHIVE -exportPath $EXPORT -exportOptionsPlist Config/ExportOptions.plist"
  if [ "$UPLOAD" = 1 ]; then
    echo "Would upload with altool using APP_STORE_CONNECT_API_KEY_ID, APP_STORE_CONNECT_ISSUER_ID, APP_STORE_CONNECT_API_KEY_PATH"
  fi
  [ -f Config/ExportOptions.plist ] || { echo "Config/ExportOptions.plist missing" >&2; exit 1; }
  /usr/libexec/PlistBuddy -c 'Print :method' Config/ExportOptions.plist | grep -qx 'app-store-connect'
  echo "ExportOptions.plist method is app-store-connect."
  if [ -z "${APP_STORE_CONNECT_API_KEY_ID:-}" ] || [ -z "${APP_STORE_CONNECT_ISSUER_ID:-}" ] || [ -z "${APP_STORE_CONNECT_API_KEY_PATH:-}" ]; then
    echo "Upload env vars are unset (expected until enrollment). Dry run still succeeds."
  else
    echo "Upload env vars are present. Key path is not printed."
    [ -f "$APP_STORE_CONNECT_API_KEY_PATH" ] || echo "Warning: APP_STORE_CONNECT_API_KEY_PATH does not point at a file."
  fi
  exit 0
fi

[ -n "$TEAM" ] || { echo "DEVELOPMENT_TEAM missing. Run scripts/switch-to-paid-team.sh first." >&2; exit 1; }
[ -n "$PREFIX" ] && [ "$PREFIX" != "com.example" ] || { echo "Set LYRICAR_BUNDLE_PREFIX to the App Store bundle prefix (dev.adatepe)." >&2; exit 1; }
[ -n "$CLIENT" ] || { echo "SPOTIFY_CLIENT_ID missing." >&2; exit 1; }

xcodegen generate >/dev/null
mkdir -p build

ARCHIVE_ARGS=""
[ -n "$BUILD" ] && ARCHIVE_ARGS="CURRENT_PROJECT_VERSION=$BUILD"

if [ "$SKIP_ARCHIVE" = 0 ]; then
  # shellcheck disable=SC2086
  xcodebuild archive \
    -project Lyricar.xcodeproj \
    -scheme Lyricar \
    -configuration Release \
    -destination 'generic/platform=iOS' \
    -archivePath "$ARCHIVE" \
    -allowProvisioningUpdates \
    DEVELOPMENT_TEAM="$TEAM" \
    $ARCHIVE_ARGS
fi

rm -rf "$EXPORT"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportPath "$EXPORT" \
  -exportOptionsPlist Config/ExportOptions.plist \
  -allowProvisioningUpdates

[ -f "$IPA" ] || IPA="$(find "$EXPORT" -name '*.ipa' | head -1)"
[ -n "$IPA" ] && [ -f "$IPA" ] || { echo "Export produced no IPA." >&2; exit 1; }
echo "Exported $IPA"

if [ "$UPLOAD" = 0 ]; then
  echo "Skipping upload. Re-run with --upload when App Store Connect should receive the build."
  exit 0
fi

[ -n "${APP_STORE_CONNECT_API_KEY_ID:-}" ] || { echo "APP_STORE_CONNECT_API_KEY_ID missing" >&2; exit 1; }
[ -n "${APP_STORE_CONNECT_ISSUER_ID:-}" ] || { echo "APP_STORE_CONNECT_ISSUER_ID missing" >&2; exit 1; }
[ -n "${APP_STORE_CONNECT_API_KEY_PATH:-}" ] || { echo "APP_STORE_CONNECT_API_KEY_PATH missing" >&2; exit 1; }
[ -f "$APP_STORE_CONNECT_API_KEY_PATH" ] || { echo "API key file missing" >&2; exit 1; }

xcrun altool --upload-app \
  --type ios \
  --file "$IPA" \
  --apiKey "$APP_STORE_CONNECT_API_KEY_ID" \
  --apiIssuer "$APP_STORE_CONNECT_ISSUER_ID" \
  --p8-file-path "$APP_STORE_CONNECT_API_KEY_PATH"
echo "Upload finished."
