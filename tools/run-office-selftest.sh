#!/usr/bin/env bash
# Runs only on a disposable Android emulator, never clears an owner's app data.
set -Eeuo pipefail
APK="$1"
EVIDENCE="$2"
PACKAGE=com.unishelf.app
mkdir -p "$EVIDENCE"
APP_UID=""
collect() {
  local rc=$?
  trap - EXIT
  adb logcat -d > "$EVIDENCE/logcat.txt" 2>&1 || true
  adb shell dumpsys activity activities > "$EVIDENCE/activities.txt" 2>&1 || true
  adb exec-out screencap -p > "$EVIDENCE/screen.png" 2>/dev/null || true
  if [[ -n "$APP_UID" ]]; then
    adb shell iptables -L OUTPUT -n -v > "$EVIDENCE/offline-ipv4.txt" 2>&1 || true
    adb shell ip6tables -L OUTPUT -n -v > "$EVIDENCE/offline-ipv6.txt" 2>&1 || true
  fi
  printf '%s\n' "$rc" > "$EVIDENCE/exit-code.txt"
  exit "$rc"
}
trap collect EXIT
adb wait-for-device
[[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" == "1" ]] || {
  echo "This test changes connectivity and requires a disposable emulator." >&2
  exit 1
}
adb root
adb wait-for-device
{
  printf 'host=%s\n' "$(uname -m)"
  for prop in ro.build.version.sdk ro.product.cpu.abi ro.product.cpu.abilist ro.dalvik.vm.native.bridge; do
    printf '%s=%s\n' "$prop" "$(adb shell getprop "$prop" | tr -d '\r')"
  done
  printf 'pageSize=%s\n' "$(adb shell getconf PAGESIZE | tr -d '\r')"
  printf 'execution=Android emulator; ARM64 translation when host is x86_64\n'
} > "$EVIDENCE/environment.txt"
cat "$EVIDENCE/environment.txt"
ABI_LIST="$(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
[[ ",$ABI_LIST," == *",arm64-v8a,"* ]] || {
  echo "Android image does not advertise ARM64 support; cannot test this APK." >&2
  exit 1
}
adb install -r "$APK"
adb shell am force-stop "$PACKAGE"
# This is a fresh disposable AVD. Remove only previous test results, not user data.
adb shell run-as "$PACKAGE" rm -f files/selftest-result.txt
adb shell rm -f "/sdcard/Android/data/$PACKAGE/files/selftest-result.txt"
APP_UID="$(adb shell cmd package list packages -U "$PACKAGE" | tr -d '\r' | sed -n "s/^package:$PACKAGE uid:\([0-9]*\)$/\1/p")"
[[ "$APP_UID" =~ ^[0-9]+$ ]]
# Enforce offline operation for this package, including emulator Ethernet.
# Airplane mode alone would not block all virtual network interfaces.
adb shell iptables -I OUTPUT -m owner --uid-owner "$APP_UID" -j REJECT
adb shell ip6tables -I OUTPUT -m owner --uid-owner "$APP_UID" -j REJECT
adb shell iptables -C OUTPUT -m owner --uid-owner "$APP_UID" -j REJECT
adb shell ip6tables -C OUTPUT -m owner --uid-owner "$APP_UID" -j REJECT
adb shell svc wifi disable
adb shell svc data disable
adb logcat -c
adb shell am start -W -n "$PACKAGE/org.unishelf.office.OfficeActivity" --ez UNISHELF_SELFTEST true
for attempt in $(seq 1 120); do
  if adb shell run-as "$PACKAGE" test -s files/selftest-result.txt; then
    break
  fi
  sleep 3
done
adb exec-out run-as "$PACKAGE" cat files/selftest-result.txt > "$EVIDENCE/selftest-result.txt"
cat "$EVIDENCE/selftest-result.txt"
grep -qx 'result=PASS' "$EVIDENCE/selftest-result.txt"
for name in selftest-out.docx selftest-out.pdf; do
  adb exec-out cat "/sdcard/Android/data/$PACKAGE/files/$name" > "$EVIDENCE/$name"
done
python3 tools/verify-office-output.py "$EVIDENCE"
