#!/usr/bin/env bash
# Run both same-key migration and offline UI tests in the workflow emulator.
set -eu

evidence=build/android-evidence
mkdir -p "$evidence"

upgrade=0
python3 tool/verify_menti_identity_upgrade.py build/universe-apk/app-debug.apk \
  "$evidence" > "$evidence/upgrade.log" 2>&1 || upgrade=$?
cat "$evidence/upgrade.log"

adb -s emulator-5554 shell svc wifi disable
adb -s emulator-5554 shell svc data disable

run_native_tests() {
  adb -s emulator-5554 forward --remove-all
  python3 tool/build_menti_alive_preview.py --home --universe --platform apk \
    --output build/universe-device --device emulator-5554 \
    --integration-test integration_test/menti_universe_device_test.dart
}

test_result=0
run_native_tests > "$evidence/emulator.log" 2>&1 || test_result=$?
if [ "$test_result" -ne 0 ] && grep -Fq 'Failed to start Dart Development Service' "$evidence/emulator.log"; then
  mv "$evidence/emulator.log" "$evidence/emulator-first-attempt.log"
  adb -s emulator-5554 shell am force-stop com.example.mennyiment.review
  test_result=0
  run_native_tests > "$evidence/emulator.log" 2>&1 || test_result=$?
fi
cat "$evidence/emulator.log"
adb -s emulator-5554 exec-out screencap -p > "$evidence/emulator.png"
test "$upgrade" -eq 0 && test "$test_result" -eq 0
