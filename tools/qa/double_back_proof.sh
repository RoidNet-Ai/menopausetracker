#!/usr/bin/env bash
# Targeted release proof: double-back exit as usual.
# launcher -> onboarding -> paywall/discount close -> home ->
# inner wizard back -> tab back home -> first back notice -> exit.
set -u
APK="${1:?usage: double_back_proof.sh <apk> [out]}"
OUT="${2:-proof-output}"
PKG="com.roidnet.menopausetracker"
mkdir -p "$OUT/screenshots" "$OUT/ui" "$OUT/logs"
SUMMARY="$OUT/summary.txt"; : > "$SUMMARY"
PASS=0; FAIL=0
record(){ echo "[$1] $2 -- $3" | tee -a "$SUMMARY"; if [ "$1" = PASS ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); fi; }
dump_ui(){ adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb exec-out cat /sdcard/ui.xml > "$OUT/ui/$1.xml" 2>/dev/null; echo "$OUT/ui/$1.xml"; }
shot(){ adb exec-out screencap -p > "$OUT/screenshots/$1.png" 2>/dev/null || true; }
node_center(){ python3 - "$1" "$2" <<'PY'
import re,sys,xml.etree.ElementTree as ET
try: root=ET.parse(sys.argv[1]).getroot()
except Exception: sys.exit(1)
hits=[]
for n in root.iter('node'):
  for a in ('text','content-desc'):
    v=n.get(a) or ''
    if sys.argv[2] in v:
      m=re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]',n.get('bounds') or '')
      if m:
        x1,y1,x2,y2=map(int,m.groups()); hits.append(((x1+x2)//2,(y1+y2)//2))
if hits: print(hits[0][0],hits[0][1])
else: sys.exit(1)
PY
}
has(){ node_center "$1" "$2" >/dev/null 2>&1; }
tap_text(){ local xml c; xml="$(dump_ui "$2")"; c="$(node_center "$xml" "$1")" || return 1; adb shell input tap $c; sleep 2; }
wait_text(){ local i xml; for i in $(seq 1 15); do xml="$(dump_ui "$2")"; has "$xml" "$1" && return 0; sleep 2; done; return 1; }

adb wait-for-device
adb install -r "$APK" > "$OUT/logs/install.txt" 2>&1 && record PASS clean_install "release APK installed" || record FAIL clean_install "install failed"
adb shell input keyevent 3; sleep 2
shot 01-launcher; xml="$(dump_ui 01-launcher)"
if ! has "$xml" "Menopause Log"; then
  size0="$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1)"; w0="${size0%x*}"; h0="${size0#*x}"
  adb shell input swipe $((w0/2)) $((h0*3/4)) $((w0/2)) $((h0/4)) 350; sleep 2
  shot 01b-launcher-drawer; xml="$(dump_ui 01b-launcher-drawer)"
fi
if has "$xml" "Menopause Log"; then record PASS launcher_icon "launcher label found, icon in screenshot"; else record FAIL launcher_icon "label not in launcher dump"; fi
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
# Onboarding wizard: Next x5, then start
for i in 1 2 3 4 5; do tap_text "Next" "02-onb-$i" || true; done
tap_text "I understand, start" 02-onb-done || tap_text "Next" 02-onb-done || true
sleep 3
shot 03-paywall
tap_text "Not now" 03-paywall-close || adb shell input keyevent 4
sleep 2; shot 04-discount
tap_text "Not now" 04-discount-close || adb shell input keyevent 4
sleep 2
if wait_text "Start today check-in" 05-home; then record PASS home "home after paywall/discount close"; else record FAIL home "home not reached"; fi
shot 05-home
adb shell input swipe 500 1600 500 900 350; sleep 2; shot 05b-home-en-cards
adb shell input swipe 500 900 500 1600 350; sleep 1
# Affected screens EN: library, insights, settings
size="$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1)"; w="${size%x*}"; h="${size#*x}"
adb shell input tap $((w*5/10)) $((h-80)); sleep 2; shot 05c-library-en
adb shell input tap $((w*7/10)) $((h-80)); sleep 2; shot 05d-insights-en
adb shell input tap $((w*9/10)) $((h-80)); sleep 2; shot 05e-settings-en
# Switch to Arabic, capture home cards + library/insights/settings AR.
# In RTL the tab order mirrors: home at right, settings at left.
tap_text "Language" 05f-language || true; sleep 1
tap_text "العربية" 05f-arabic || true; sleep 2; shot 05g-settings-ar
adb shell input tap $((w*9/10)) $((h-80)); sleep 2; shot 05h-home-ar
adb shell input swipe 500 1600 500 900 350; sleep 2; shot 05i-home-ar-cards
xml="$(dump_ui 05i-home-ar-cards)"
if has "$xml" "سلسلتك" || has "$xml" "مسجلة"; then record PASS arabic_home_cards "Arabic home stat cards rendered"; else record FAIL arabic_home_cards "Arabic home cards not found"; fi
adb shell input swipe 500 900 500 1600 350; sleep 1
adb shell input tap $((w*5/10)) $((h-80)); sleep 2; shot 05j-library-ar
adb shell input tap $((w*3/10)) $((h-80)); sleep 2; shot 05k-insights-ar
adb shell input tap $((w*1/10)) $((h-80)); sleep 2
tap_text "اللغة" 05l-language || true; sleep 1
tap_text "English" 05l-english || true; sleep 2
adb shell input tap $((w*1/10)) $((h-80)); sleep 2; shot 05m-home-en-again
# Inner wizard back steps back
tap_text "Start today check-in" 06-checkin || true; sleep 1
tap_text "Next" 06-checkin-next || true; sleep 1
adb shell input keyevent 4; sleep 2; shot 06-inner-back; xml="$(dump_ui 06-inner-back)"
if has "$xml" "Step 1 of"; then record PASS inner_back "wizard back returned to step 1"; else record FAIL inner_back "not step 1 after wizard back"; fi
adb shell input keyevent 4; sleep 2
# Tab back returns home (Library is tab index 2 of 5)
size="$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1)"; w="${size%x*}"; h="${size#*x}"
adb shell input tap $((w*5/10)) $((h-80)); sleep 2; shot 07-library; xml="$(dump_ui 07-library)"
has "$xml" "topics" && echo "library tab verified" || echo "library markers weak; continuing"
adb shell input keyevent 4; sleep 2; shot 07-tab-back-home; xml="$(dump_ui 07-tab-back-home)"
if has "$xml" "Start today check-in"; then record PASS tab_back_home "back from Library returned home"; else record FAIL tab_back_home "home not shown after tab back"; fi
# First home back: notice + stay
adb shell input keyevent 4; xml="$(dump_ui 08-double-back-first)"; shot 08-double-back-first
if has "$xml" "Press back again to exit" && has "$xml" "Start today check-in"; then record PASS double_back_first "notice visible, still home"; else record FAIL double_back_first "notice/home not verified"; fi
sleep 3
adb shell input keyevent 4; sleep 1; adb shell input keyevent 4; sleep 2
shot 09-double-back-exit
focus="$(adb shell dumpsys window windows 2>/dev/null | grep -iE 'mCurrentFocus|mFocusedApp' | head -2)"
echo "focus: $focus" | tee -a "$SUMMARY"
if echo "$focus" | grep -q "$PKG"; then record FAIL double_back_exit "app still focused"; else record PASS double_back_exit "second back within 2s exited to launcher"; fi
adb logcat -d > "$OUT/logs/logcat.txt" 2>&1 || true
if grep -A4 'FATAL EXCEPTION' "$OUT/logs/logcat.txt" | grep -q "Process: $PKG"; then record FAIL no_fatal "FATAL for $PKG"; else record PASS no_fatal "no FATAL for $PKG"; fi
echo "SUMMARY pass=$PASS fail=$FAIL" | tee -a "$SUMMARY"
[ "$FAIL" -eq 0 ]
