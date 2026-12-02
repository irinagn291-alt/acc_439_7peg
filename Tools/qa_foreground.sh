#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
: "${GF_SIMULATOR_UDID:?Run the complete script under the factory simulator pool}"
qz_tag="${QA_TAG:-iPhone}"
qz_dir="$(mktemp -d "$PWD/QA/Workshop-$qz_tag.XXXXXX")"
echo "QA evidence: $qz_dir"
xcrun simctl boot "$GF_SIMULATOR_UDID"
python3 Tools/run_capped.py 180 xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b > "$qz_dir/boot.log" 2>&1
xcrun simctl status_bar "$GF_SIMULATOR_UDID" override --time '9:41' --dataNetwork wifi --wifiMode active --wifiBars 3 --batteryState charged --batteryLevel 100
qz_recorder=""
stop_recording() {
 if [ -n "$qz_recorder" ]; then
  kill -INT "$qz_recorder" 2>/dev/null || true
  wait "$qz_recorder" || true
  qz_recorder=""
 fi
}
trap stop_recording EXIT
if [ "${QA_RECORD:-0}" = "1" ]; then
 date +%s > "$qz_dir/RecordingStarted.txt"
 xcrun simctl io "$GF_SIMULATOR_UDID" recordVideo --codec=h264 --force "$qz_dir/Recording.mp4" > "$qz_dir/record.log" 2>&1 &
 qz_recorder=$!
fi
# All UI test launches pass --silent-qa. Cue events are saved without playing any audio.
qz_result=0
python3 Tools/run_capped.py 900 xcodebuild -project PegPuzzle.xcodeproj -scheme LilacArc -configuration QzDevelopment \
 -destination "id=$GF_SIMULATOR_UDID" -parallel-testing-enabled NO -test-timeouts-enabled YES \
 -default-test-execution-time-allowance 180 -maximum-test-execution-time-allowance 300 \
 -derivedDataPath "Build/WorkshopSimulator" -resultBundlePath "$qz_dir/Tests.xcresult" \
 CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- ONLY_ACTIVE_ARCH=YES ARCHS=arm64 "$@" test > "$qz_dir/test.log" 2>&1 || qz_result=$?
stop_recording
if qz_container="$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.pegpuzzle.app data 2>/dev/null)" &&
   [ -s "$qz_container/Documents/BenchSoundEvents.jsonl" ]; then
 cp "$qz_container/Documents/BenchSoundEvents.jsonl" "$qz_dir/BenchSoundEvents.jsonl"
fi
if [ -d "$qz_dir/Tests.xcresult" ]; then
 xcrun xcresulttool get test-results summary --path "$qz_dir/Tests.xcresult" > "$qz_dir/Summary.json" || true
 xcrun xcresulttool export attachments --path "$qz_dir/Tests.xcresult" --output-path "$qz_dir/Attachments" > "$qz_dir/export.log" 2>&1 || true
fi
exit "$qz_result"
