#!/bin/bash
#
# TouchPro installer: downloads the latest release, checks its SHA-256, installs it in /Applications and
# opens the Accessibility settings. Read it before you run it:
#   curl -fsSL https://raw.githubusercontent.com/fva-lb/TouchPro/main/install.sh -o install.sh
#   less install.sh
#   bash install.sh
# or in one go (it asks before installing):
#   curl -fsSL https://raw.githubusercontent.com/fva-lb/TouchPro/main/install.sh | bash
#
# Options: -y (do not ask for confirmation).
# For testing: TOUCHPRO_BASE_URL (where the zip and its .sha256 are), TOUCHPRO_DEST (install folder),
# TOUCHPRO_NO_OPEN=1 (do not launch the app or open System Settings).

set -euo pipefail

BASE_URL="${TOUCHPRO_BASE_URL:-https://github.com/fva-lb/TouchPro/releases/latest/download}"
DEST="${TOUCHPRO_DEST:-/Applications}"
ZIP_NAME="TouchPro-macOS-unsigned.zip"
ASSUME_YES=0
[ "${1:-}" = "-y" ] && ASSUME_YES=1

say() { printf '%s\n' "$*"; }
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || die "TouchPro is for macOS."
if [ "$(uname -m)" != "arm64" ]; then
    say "Warning: the ready-made build is for Apple silicon; this Mac is $(uname -m). Build from source instead (see the README)."
fi

say "TouchPro installer"
say "  Downloads:  $BASE_URL/$ZIP_NAME"
say "  Installs:   $DEST/TouchPro.app (an older copy is replaced; your settings are kept)"
say "  Note:       the app is not signed or notarized by Apple. This script removes the quarantine flag so it opens."
if [ "$ASSUME_YES" -eq 0 ]; then
    if [ -r /dev/tty ]; then
        printf 'Continue? [y/N] ' > /dev/tty
        read -r answer < /dev/tty
    else
        die "No terminal to ask for confirmation. Run it with -y if you trust it."
    fi
    case "$answer" in y|Y|s|S|yes|sim) ;; *) say "Cancelled."; exit 0 ;; esac
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

say "Downloading..."
curl -fL --progress-bar -o "$WORK/$ZIP_NAME" "$BASE_URL/$ZIP_NAME" || die "Could not download the app (is the repository public and a release published?)."
curl -fsSL -o "$WORK/$ZIP_NAME.sha256" "$BASE_URL/$ZIP_NAME.sha256" || die "Could not download the checksum."

say "Checking the SHA-256..."
EXPECTED="$(awk '{print $1}' "$WORK/$ZIP_NAME.sha256")"
ACTUAL="$(shasum -a 256 "$WORK/$ZIP_NAME" | awk '{print $1}')"
[ -n "$EXPECTED" ] && [ "$EXPECTED" = "$ACTUAL" ] || die "The checksum does not match. Nothing was installed."

say "Unpacking..."
ditto -x -k "$WORK/$ZIP_NAME" "$WORK/unpacked"
[ -d "$WORK/unpacked/TouchPro.app" ] || die "TouchPro.app is not in the zip."
VERSION="$(defaults read "$WORK/unpacked/TouchPro.app/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo "?")"

if pgrep -x TouchPro > /dev/null 2>&1; then
    say "Closing the running TouchPro..."
    osascript -e 'tell application "TouchPro" to quit' > /dev/null 2>&1 || pkill -x TouchPro || true
    sleep 1
fi

say "Installing TouchPro $VERSION in $DEST..."
install_app() {
    rm -rf "$DEST/TouchPro.app" && ditto "$WORK/unpacked/TouchPro.app" "$DEST/TouchPro.app" && xattr -dr com.apple.quarantine "$DEST/TouchPro.app"
}
if ! install_app 2> /dev/null; then
    say "Needs administrator rights, asking for your password..."
    sudo bash -c "rm -rf '$DEST/TouchPro.app' && ditto '$WORK/unpacked/TouchPro.app' '$DEST/TouchPro.app' && xattr -dr com.apple.quarantine '$DEST/TouchPro.app'"
fi

say "TouchPro $VERSION is installed."
if [ "${TOUCHPRO_NO_OPEN:-0}" != "1" ]; then
    open "$DEST/TouchPro.app"
    say "Last step, only you can do it: turn TouchPro on in System Settings > Privacy & Security > Accessibility"
    say "(and Input Monitoring, if the app asks). Opening it now..."
    open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
fi
