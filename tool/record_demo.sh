#!/usr/bin/env bash
# Records docs/screenshots/recording.mp4: runs integration_test/demo_test.dart on a booted iOS
# simulator and records its screen from the moment the test connects until it ends (the build
# and install are not in it). `flutter drive` does not pass the app's prints through on iOS, so
# the driver's own "Connected" line is the start marker.
#
#   tool/record_demo.sh <simulator id>      (xcrun simctl list devices booted)
set -euo pipefail

device="${1:?usage: tool/record_demo.sh <simulator id>}"
out="docs/screenshots/recording.mp4"
log="$(mktemp)"

fvm flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/demo_test.dart \
  -d "$device" >"$log" 2>&1 &
drive=$!

until grep -q "Connected to Flutter application" "$log"; do
  if ! kill -0 "$drive" 2>/dev/null; then cat "$log"; exit 1; fi
  sleep 0.2
done
xcrun simctl io "$device" recordVideo --codec=h264 --force "$out" &
recorder=$!

status=0
wait "$drive" || status=$?
kill -INT "$recorder"
wait "$recorder" || true
grep -E "All tests passed|Some tests failed" "$log" || true
echo "Saved $out"
exit "$status"
