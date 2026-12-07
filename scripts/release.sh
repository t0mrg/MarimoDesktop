#!/bin/bash
# Produces a notarised build/MarimoDesktop.zip ready to attach to a GitHub release.
#
#   scripts/release.sh             build, sign, notarise, staple, zip, verify
#   scripts/release.sh --dry-run   build and zip only (ad-hoc signed; do not publish)
#
# Needs a "Developer ID Application" certificate in the keychain and a notarytool
# keychain profile (default "marimo-notary"). No secrets are stored in this script.
# Overrides: SIGN_IDENTITY, NOTARY_PROFILE.
set -euo pipefail
cd "$(dirname "$0")/.."

APP="build/MarimoDesktop.app"
ZIP="build/MarimoDesktop.zip"
PROFILE="${NOTARY_PROFILE:-marimo-notary}"
DRY_RUN=false
case "${1:-}" in
  "") ;;
  --dry-run) DRY_RUN=true ;;
  *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

fail() { echo "release: $*" >&2; exit 1; }

# Check credentials before spending time on a build.
if ! $DRY_RUN; then
  IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning \
    | awk -F'"' '/Developer ID Application/ {print $2; exit}')}"
  [ -n "$IDENTITY" ] || fail "no valid 'Developer ID Application' identity in the keychain."
  xcrun notarytool history --keychain-profile "$PROFILE" >/dev/null 2>&1 \
    || fail "notary profile '$PROFILE' is missing or rejected. Run: xcrun notarytool store-credentials $PROFILE"
fi

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)"
echo "Releasing version $VERSION"
scripts/build_app.sh
rm -f "$ZIP"

if $DRY_RUN; then
  ditto -c -k --keepParent "$APP" "$ZIP"
  echo "Dry run: $ZIP is ad-hoc signed and NOT notarised. Do not publish it."
  exit 0
fi

codesign --force --options runtime --timestamp \
  --entitlements Resources/MarimoDesktop.entitlements --sign "$IDENTITY" "$APP"
codesign --verify --strict "$APP"

ditto -c -k --keepParent "$APP" "$ZIP"
RESULT="$(xcrun notarytool submit "$ZIP" --keychain-profile "$PROFILE" --wait 2>&1)" || true
echo "$RESULT"
grep -q "status: Accepted" <<<"$RESULT" \
  || fail "notarisation was not accepted. See: xcrun notarytool log <id> --keychain-profile $PROFILE"

xcrun stapler staple "$APP"
xcrun stapler validate "$APP"
spctl -a -vv "$APP"

# Re-zip so the download carries the stapled ticket.
rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"

echo
echo "Ready: $ZIP"
echo "Tag:    v$VERSION"
echo "sha256: $(shasum -a 256 "$ZIP" | awk '{print $1}')"
