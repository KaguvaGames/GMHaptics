#!/bin/bash
# Runs the autotest APK, then the demo APK, on an Android emulator that runs already, and writes down what Android's own vibrator
# service was asked for (dumpsys vibrator_manager).   bash tools/mac/ghp_emu.sh <autotest.apk> <demo.apk> <output folder>
# - instead of an APK leaves that part out. DEVICE=emulator-5554. Refuses anything that isn't an emulator
set -u
D="${DEVICE:-emulator-5554}"; A="${ANDROID_HOME:?}/platform-tools/adb -s $D"; P=com.kaguva.gmhaptics; O="$3"
[[ $D == emulator-* ]] || { echo "only emulators"; exit 1; }
mkdir -p "$O"; rm -f "$O"/*.txt "$O"/*.png
begin() {
    $A shell am force-stop $P; $A install -r -g "$1" 2>&1 | tail -1
    $A logcat -c; $A shell monkey -p $P -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
}
dump() { $A shell dumpsys vibrator_manager > "$O/$1.txt"; }
$A shell settings get system haptic_feedback_enabled | sed 's/^/touch feedback setting: /'

if [ "$1" != - ]; then
echo "== autotest"
begin "$1"
for i in $(seq 1 60); do
    sleep 2
    $A logcat -d > "$O/log.txt"
    grep -q "the real motor:" "$O/log.txt" && [ ! -f "$O/dump_autotest.txt" ] && dump dump_autotest
    grep -q "RESULT=" "$O/log.txt" && break
    $A shell pidof $P > /dev/null || { echo "the app is gone"; break; }
done
grep -oE "GHP: .*" "$O/log.txt" | grep -v "shot"
grep -E "FATAL|AndroidRuntime|UnsatisfiedLink|GMHaptics *:" "$O/log.txt" | head -8
fi

if [ "$2" != - ]; then
echo "== demo"
begin "$2"; sleep 9
$A exec-out screencap -p > "$O/demo.png"
# the screen is wider than the picture of 1280 x 720, which stands in the middle
read -r W H <<< "$($A shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | tr x ' ')"; [ "$W" -lt "$H" ] && { T=$W; W=$H; H=$T; }
press() { # name, x, y in the demo's picture, [how long in ms]
    local x=$(( W / 2 + ($2 - 640) * H / 720 )) y=$(( $3 * H / 720 ))
    $A shell input swipe $x $y $x $y "${4:-200}"; sleep 0.25; dump "press_$1"
    echo "-- $1"; awk '/[Cc]urrent [Vv]ibration|mCurrentVibration/,0' "$O/press_$1.txt" | head -2 | cut -c1-600
}
press tap 123 95; sleep 0.5; press doubletap 741 95; sleep 0.5; press explosion 535 161; sleep 1; press laser 947 161; sleep 1
press feedback_success 1168 390; sleep 0.5; press engine 123 293; sleep 0.5; $A exec-out screencap -p > "$O/engine.png"
# over the running engine: Android must not ignore them, and the engine must come back
press hit_over_engine 329 161; $A exec-out screencap -p > "$O/hit.png"; sleep 1.5; press feedback_over_engine 1168 390; sleep 1.5; dump engine_again
$A shell input keyevent KEYCODE_HOME; sleep 0.7; dump left
grep -h "$P" "$O/left.txt" | grep -oE "ignored_[a-z_]+" | sort | uniq -c
# the self-test, in the same app
begin "$2"; sleep 9; press tests 1066 28
for i in $(seq 1 40); do sleep 2; $A logcat -d > "$O/log_demo.txt"; grep -q "GHP: shutdown:" "$O/log_demo.txt" && break; done
grep -oE "GHP: .*" "$O/log_demo.txt" | grep -E "FAILED| checks, " | awk '{print} /checks/{n+=$(NF-5); f+=$(NF-3)} END{print n " checks, " f " failed"}'
$A exec-out screencap -p > "$O/tests.png"; dump tests
grep -h "$P" "$O/tests.txt" | grep -oE "ignored_[a-z_]+" | sort | uniq -c
fi
$A shell am force-stop $P; $A uninstall $P > /dev/null
echo "output: $O"
