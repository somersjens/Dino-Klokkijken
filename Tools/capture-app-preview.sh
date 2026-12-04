#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")/.."

if (( $# < 2 || $# > 4 )); then
    print -u2 'Usage: zsh Tools/capture-app-preview.sh SIMULATOR_UDID LOCALE [OUTPUT.mp4] [app-preview|search-results]'
    exit 2
fi

device="$1"
locale="$2"
format="${4:-app-preview}"
capture_build_options=()
case "$format" in
    app-preview) filename='Dino-Time-App-Preview.mp4' ;;
    search-results)
        filename='Dino-Time-Search-Results.mp4'
        capture_build_options=(
            INFOPLIST_KEY_UIRequiresFullScreen=YES
            INFOPLIST_KEY_UISupportedInterfaceOrientations=UIInterfaceOrientationLandscapeRight
            INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad=UIInterfaceOrientationLandscapeRight
        )
        ;;
    *) print -u2 "Unknown video format: $format"; exit 2 ;;
esac
if [[ ! "$locale" =~ ^[A-Za-z0-9]+(-[A-Za-z0-9]+)*$ ]]; then
    print -u2 "Invalid game locale: $locale"
    exit 2
fi
profile="Tools/AppPreviewProfiles/$locale.json"
if [[ ! -s "$profile" ]]; then
    print -u2 "No preview profile for $locale. Expected $profile."
    exit 2
fi
profile_json=$(<"$profile")
output="${3:-Screenshots/AppPreviews/$locale/$filename}"
if [[ -e "$output" ]]; then
    print -u2 "Output already exists: $output"
    exit 2
fi

# Keep the capture build installed under a separate ID from the regular game.
bundle="Hakketjak.Dino-Klokkijken.Preview"
work="${DINO_PREVIEW_WORK_DIR:-$(mktemp -d /tmp/dino-app-preview.XXXXXX)}"
mkdir -p "$work" "$(dirname "$output")"
recording_pid=''
stop_recording() {
    if [[ -n "$recording_pid" ]]; then
        kill -INT "$recording_pid" 2>/dev/null || true
        wait "$recording_pid" || true
        recording_pid=''
    fi
}
trap stop_recording EXIT
trap 'exit 130' INT TERM
print "Capture files: $work"

xcodebuild -project 'Dino Klokkijken.xcodeproj' -scheme 'Dino Klokkijken' \
    -configuration Debug -sdk iphonesimulator -destination "id=$device" \
    -derivedDataPath "$work/build" CODE_SIGNING_ALLOWED=NO ASSETCATALOG_COMPILER_APPICON_NAME= \
    PRODUCT_BUNDLE_IDENTIFIER="$bundle" ONLY_ACTIVE_ARCH=YES "${capture_build_options[@]}" build > "$work/build.log" 2>&1 || {
        tail -n 40 "$work/build.log" >&2
        exit 1
    }
swiftc -parse-as-library -suppress-warnings -module-cache-path "$work/swift-cache" \
    Tools/export-app-preview.swift -o "$work/export-app-preview"

xcrun simctl install "$device" "$work/build/Build/Products/Debug-iphonesimulator/Dino Time.app"
container=$(xcrun simctl get_app_container "$device" "$bundle" data)
xcrun simctl terminate "$device" "$bundle" 2>/dev/null || true
rm -f "$container/tmp/preview-cues.json" "$container/tmp/preview-success.wav" \
    "$container/tmp/preview-ready" "$container/tmp/preview-start" "$container/tmp/preview-error"
SIMCTL_CHILD_DINO_APP_PREVIEW="$locale" SIMCTL_CHILD_DINO_APP_PREVIEW_FORMAT="$format" \
    SIMCTL_CHILD_DINO_APP_PREVIEW_PROFILE="$profile_json" \
    SIMCTL_CHILD_DINO_APP_PREVIEW_WAIT_FOR_RECORDING=1 xcrun simctl launch "$device" "$bundle"
for attempt in {1..300}; do
    if [[ -s "$container/tmp/preview-error" ]]; then
        cat "$container/tmp/preview-error" >&2
        print -u2 ''
        xcrun simctl terminate "$device" "$bundle" 2>/dev/null || true
        exit 1
    fi
    if [[ -f "$container/tmp/preview-ready" ]]; then break; fi
    sleep 0.2
done
if [[ ! -f "$container/tmp/preview-ready" ]]; then
    print -u2 'The preview app did not become ready in time.'
    exit 1
fi

xcrun simctl io "$device" recordVideo --codec=h264 --mask=ignored --force "$work/recording.mov" > "$work/recording.log" 2>&1 &
recording_pid=$!
for attempt in {1..60}; do
    kill -0 "$recording_pid" 2>/dev/null || { cat "$work/recording.log" >&2; exit 1; }
    if rg -q 'Recording started' "$work/recording.log"; then break; fi
    sleep 0.1
done
touch "$container/tmp/preview-start"
for attempt in {1..350}; do
    if [[ -s "$container/tmp/preview-cues.json" ]]; then break; fi
    kill -0 "$recording_pid" 2>/dev/null || { cat "$work/recording.log" >&2; exit 1; }
    sleep 0.2
done
if [[ ! -s "$container/tmp/preview-cues.json" ]]; then
    print -u2 'The preview app did not finish in time.'
    exit 1
fi
sleep 0.6
stop_recording

cp "$container/tmp/preview-cues.json" "$container/tmp/preview-success.wav" "$work/"
xcrun simctl terminate "$device" "$bundle"
export_dir=$(mktemp -d "$work/export.XXXXXX")
"$work/export-app-preview" "$work/recording.mov" "$work/preview-cues.json" \
    Dino/Resources/Sounds/select-menu.m4a "$work/preview-success.wav" "$export_dir/preview.mp4" "$format"
mv "$export_dir/preview.mp4" "$output"
rmdir "$export_dir"
print "Saved $output"
