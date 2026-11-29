#!/usr/bin/env bash
set -euo pipefail

app="${1:?Pass the path to the unsigned device .app}"
output="${2:?Pass the artifact directory}"
app_name="$(basename "$app")"
extension="$app/PlugIns/ShiguangWidgets.appex"
plist=/usr/libexec/PlistBuddy
test -d "$extension"
test -f "$app/Info.plist"
test "$(lipo -archs "$app/$("$plist" -c 'Print CFBundleExecutable' "$app/Info.plist")")" = arm64
test "$("$plist" -c 'Print :ScheduleAppGroup' "$app/Info.plist")" = \
    "$("$plist" -c 'Print :ScheduleAppGroup' "$extension/Info.plist")"
test "$("$plist" -c 'Print :MinimumOSVersion' "$app/Info.plist")" = \
    "$("$plist" -c 'Print :MinimumOSVersion' "$extension/Info.plist")"
test "$("$plist" -c 'Print :CFBundleIdentifier' "$app/Info.plist").widgets" = \
    "$("$plist" -c 'Print :CFBundleIdentifier' "$extension/Info.plist")"

mkdir -p "$output"
output="$(cd "$output" && pwd)"
pack="$(mktemp -d)"
trap 'rm -rf "$pack"' EXIT

mkdir -p "$pack/full/Payload" "$pack/free/Payload"
ditto "$app" "$pack/full/Payload/$app_name"
(
    cd "$pack/full"
    ditto -c -k --keepParent Payload "$output/schedule-full-unsigned.ipa"
)

# This separate app-only package can be signed by tools that do not preserve
# matching App Group entitlements in both the containing app and extension.
ditto "$app" "$pack/free/Payload/$app_name"
free_app="$pack/free/Payload/$app_name"
rm -r "$free_app/PlugIns"
"$plist" -c 'Delete :ScheduleAppGroup' "$free_app/Info.plist"
(
    cd "$pack/free"
    ditto -c -k --keepParent Payload "$output/schedule-sideloadly-free-unsigned.ipa"
)

unzip -tq "$output/schedule-full-unsigned.ipa"
unzip -tq "$output/schedule-sideloadly-free-unsigned.ipa"
