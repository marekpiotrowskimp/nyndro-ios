#!/usr/bin/env bash
# take_screenshots.sh
# Builds Nyndro (Debug) and captures App Store screenshots on the iPhone 15 Pro Max
# simulator (6.7", 1290x2796) in EN, PL and DE, then creates 6.5" (1284x2778) versions.
# Uses the DEBUG-only screenshot mode (in-memory demo data, real data untouched).
#
# Usage: ./release_1_02/take_screenshots.sh [simulator-name] [size-label]
#   default:            "iPhone 15 Pro Max" 6.7   -> 1290x2796 (+ 6.5 resize 1284x2778)
#   6.1"/6.3" display:  "iPhone 15 Pro" 6.1       -> 1179x2556
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$SCRIPT_DIR/.."
DEVICE_NAME="${1:-iPhone 15 Pro Max}"
SIZE="${2:-6.7}"
BUNDLE_ID="com.marek.piotrowski.nyndro"
DERIVED="${TMPDIR:-/tmp}/nyndro_screenshots_dd"
SCREENS=(onboarding practices detail counter statistics history)
LANGS=("en-US:en:en_US" "pl:pl:pl_PL" "de-DE:de:de_DE")

UDID=$(xcrun simctl list devices available | grep -E "^\s+$DEVICE_NAME \(" | head -1 | sed -E 's/.*\(([0-9A-F-]+)\).*/\1/')
[ -z "$UDID" ] && { echo "Simulator '$DEVICE_NAME' not found"; exit 1; }
echo "Using $DEVICE_NAME ($UDID)"

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override --time "9:41" --dataNetwork wifi --wifiBars 3 \
    --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100

echo "Building..."
xcodebuild -project "$ROOT/Nyndro.xcodeproj" -scheme Nyndro -configuration Debug \
    -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath "$DERIVED" build -quiet
xcrun simctl install "$UDID" "$DERIVED/Build/Products/Debug-iphonesimulator/Nyndro.app"

for entry in "${LANGS[@]}"; do
    IFS=: read -r folder lang locale <<< "$entry"
    out="$SCRIPT_DIR/screenshots/$folder/$SIZE"
    out65="$SCRIPT_DIR/screenshots/$folder/6.5"
    mkdir -p "$out"
    n=1
    for screen in "${SCREENS[@]}"; do
        name=$(printf "nyndro_%02d_%s.png" "$n" "$screen")
        xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
        xcrun simctl launch "$UDID" "$BUNDLE_ID" -screenshots -screenshotScreen "$screen" \
            -AppleLanguages "($lang)" -AppleLocale "$locale" >/dev/null
        sleep 4
        xcrun simctl io "$UDID" screenshot --type=png "$out/$name" >/dev/null 2>&1
        if [ "$SIZE" = "6.7" ]; then
            mkdir -p "$out65"
            magick "$out/$name" -alpha remove -filter Lanczos -resize 1284x2778! "$out65/$name"
        fi
        echo "  $folder: $name"
        n=$((n + 1))
    done
done

xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
xcrun simctl status_bar "$UDID" clear
echo "Done: $SCRIPT_DIR/screenshots/"
