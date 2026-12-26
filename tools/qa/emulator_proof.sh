#!/usr/bin/env bash
# Emulator proof for the migrainediary release APK.
# Usage: tools/qa/emulator_proof.sh <apk-path> [output-dir]
set -u
APK="$1"; OUT="${2:-proof-output}"; PKG="com.roidnet.migrainediary"
mkdir -p "$OUT"
SUMMARY="$OUT/summary.txt"; : > "$SUMMARY"
note(){ echo "$1" | tee -a "$SUMMARY"; }
shot() { local f="$OUT/$1.png"; for i in 1 2; do adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
dump(){ adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb exec-out cat /sdcard/ui.xml > "$OUT/$1.xml" 2>/dev/null || true; }
tap_text(){
  dump tapdump
  python3 - "$OUT/tapdump.xml" "$1" <<'PY' > /tmp/tap_xy.txt
import re,sys
xml=open(sys.argv[1],encoding="utf-8",errors="replace").read()
for m in re.finditer(r'text="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',xml):
    if sys.argv[2].lower() in m.group(1).lower():
        print((int(m.group(2))+int(m.group(4)))//2,(int(m.group(3))+int(m.group(5)))//2); break
PY
  if [ -s /tmp/tap_xy.txt ]; then read -r X Y < /tmp/tap_xy.txt; adb shell input tap "$X" "$Y"; sleep 2; return 0; fi
  return 1
}
adb wait-for-device
adb install -r "$APK" | tee -a "$SUMMARY"
# Launcher icon proof
adb shell input keyevent HOME; sleep 2; shot 00_launcher
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
shot 01_first_launch; dump 01_first_launch
# Onboarding: tap Start/Skip/Next as present
# Flutter semantics may not expose text to uiautomator; coordinate fallback
# taps Skip (top corner) then Next (bottom button) through onboarding.
adb shell input tap 125 215; sleep 2
for i in 1 2 3 4; do
  tap_text "Skip" || tap_text "Next" || tap_text "Start" || adb shell input tap 540 2220
  sleep 2
done
shot 02_home; dump 02_home
# Scroll home: native ad + rewarded entry
adb shell input swipe 540 1600 540 700 400; sleep 3; shot 03_home_scroll; dump 03_home_scroll
adb shell input swipe 540 1600 540 700 400; sleep 3; shot 04_home_scroll2
# Settings via bottom bar label
tap_text "Settings" || adb shell input tap 945 2280; sleep 3; shot 05_settings; dump 05_settings
adb shell input swipe 540 1600 540 700 400; sleep 2; shot 06_settings_scroll
# Paywall from settings, close -> discount, close -> home
tap_text "Remove ads" || true; sleep 3; shot 07_paywall; dump 07_paywall
adb shell input keyevent BACK; sleep 2; shot 08_after_paywall_back; dump 08_after_paywall_back
# Background / resume for app-open
adb shell input keyevent HOME; sleep 8
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
shot 09_resume; dump 09_resume
# Second launch (repeated launch proof)
adb shell am force-stop "$PKG"; sleep 1
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
shot 10_relaunch; dump 10_relaunch

# Dark mode + language + menstrual proof (2026-12-21 feedback fixes).
# Best-effort taps; screenshots are the evidence, inspected by a human.
adb shell cmd uimode night yes; sleep 2
adb shell am force-stop "$PKG"; sleep 1
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
shot 11_dark_home_en; dump 11_dark_home_en; note "NOTE dark home EN shot 11"
adb shell input tap 945 2280; sleep 3; shot 12_dark_settings_en; dump 12_dark_settings_en
adb shell input tap 300 660; sleep 3; shot 13_dark_settings_ar; dump 13_dark_settings_ar
adb shell input tap 1000 200; sleep 3; shot 14_dark_home_ar; dump 14_dark_home_ar; note "NOTE dark home AR shot 14"
adb shell input tap 135 2280; sleep 3; shot 14b_dark_settings_ar2
adb shell input tap 780 800; sleep 3; shot 15_settings_en_again; dump 15_settings_en_again
adb shell input tap 80 200; sleep 2
adb shell cmd uimode night no; sleep 2
adb shell am force-stop "$PKG"; sleep 1
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
shot 16_light_home_en; dump 16_light_home_en; note "NOTE light home EN shot 16"
adb shell input tap 340 850; sleep 4; shot 16b_entry_top
adb shell input swipe 540 1800 540 600 400; sleep 2
adb shell input swipe 540 1800 540 600 400; sleep 2
adb shell input swipe 540 1800 540 600 400; sleep 2
shot 17_entry_menstrual_en; dump 17_entry_menstrual_en; note "NOTE entry menstrual shot 17"
adb shell input keyevent BACK; sleep 2
adb logcat -d > "$OUT/logcat.txt" 2>/dev/null || true
grep -E "Ads: (banner|interstitial|native|rewarded|appopen) (loaded|shown|failed|earned)|AdsInit:" "$OUT/logcat.txt" | tail -n 40 | tee -a "$SUMMARY" || true
if grep -q "FATAL EXCEPTION" "$OUT/logcat.txt"; then note "FAIL fatal exception in logcat"; else note "PASS no FATAL EXCEPTION"; fi
for f in banner native rewarded appopen interstitial; do
  if grep -q "Ads: $f loaded" "$OUT/logcat.txt"; then note "PASS $f loaded"; else note "NOTE $f not loaded (see logcat)"; fi
  if grep -q "Ads: $f shown" "$OUT/logcat.txt"; then note "PASS $f shown"; else note "NOTE $f not shown (see logcat)"; fi
done
note "PROOF_DONE"
