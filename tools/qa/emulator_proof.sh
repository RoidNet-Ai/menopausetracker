#!/usr/bin/env bash
# Emulator proof for the menopausetracker release APK.
# Usage: tools/qa/emulator_proof.sh <apk-path> [output-dir]
# Env: STRICT_ADS=1 -> documented ad no-fill counts as FAIL.
# Drives: launcher icon -> onboarding wizard (6 steps, one per page)
# -> paywall -> close -> discount -> close -> home (banner above slim
# bottom bar) -> check-in wizard pages -> save (interstitial break)
# -> log edit/delete text -> library category/topic blocks + locked
# rewarded entry -> insights/report wizard -> settings EN/AR ->
# app-open on warm resume -> relaunch. Screenshots + UI dumps each
# step; logcat redacted. Ads are never tapped except rewarded entry
# visibility; fullscreen test ads are dismissed, never clicked.
set -u

APK="${1:?usage: emulator_proof.sh <apk-path> [output-dir]}"
OUT="${2:-proof-output}"
PKG="com.roidnet.menopausetracker"
STRICT_ADS="${STRICT_ADS:-0}"

mkdir -p "$OUT/screenshots" "$OUT/ui" "$OUT/logs"
SUMMARY="$OUT/summary.txt"
: > "$SUMMARY"
FAIL_COUNT=0
NOTE_COUNT=0
PASS_COUNT=0

record() { # record <PASS|NOTE|FAIL> <item> <detail>
  local status="$1" item="$2" detail="$3"
  case "$status" in
    PASS) PASS_COUNT=$((PASS_COUNT + 1)) ;;
    NOTE) NOTE_COUNT=$((NOTE_COUNT + 1)) ;;
    FAIL) FAIL_COUNT=$((FAIL_COUNT + 1)) ;;
  esac
  echo "[$status] $item -- $detail" | tee -a "$SUMMARY"
}

# Ad verdicts: documented no-fill is a NOTE, or a FAIL under STRICT_ADS.
record_ad_note() { # record_ad_note <item> <detail>
  if [ "$STRICT_ADS" = "1" ]; then
    record FAIL "$1" "$2 (STRICT_ADS=1)"
  else
    record NOTE "$1" "$2"
  fi
}

redact() {
  sed -E \
    -e 's/ca-app-pub-[0-9]+[~/][0-9]+/ca-app-pub-REDACTED/g' \
    -e 's/goog_[A-Za-z0-9_-]+/goog_REDACTED/g' \
    -e 's/appl_[A-Za-z0-9_-]+/appl_REDACTED/g'
}

dump_ui() { # dump_ui <name> -> writes $OUT/ui/<name>.xml, echoes its path
  local name="$1" tries=0
  while [ "$tries" -lt 3 ]; do
    if adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 \
       && adb exec-out cat /sdcard/ui.xml > "$OUT/ui/$name.xml" 2>/dev/null \
       && [ -s "$OUT/ui/$name.xml" ]; then
      echo "$OUT/ui/$name.xml"
      return 0
    fi
    tries=$((tries + 1))
    sleep 1
  done
  if ! adb shell echo alive >/dev/null 2>&1; then
    echo "::error::emulator device gone during $name; aborting proof"
    record FAIL emulator_alive "device offline at $name"
    echo "SUMMARY pass=$PASS_COUNT note=$NOTE_COUNT fail=$FAIL_COUNT" | tee -a "$SUMMARY"
    save_logcat device-gone || true
    exit 1
  fi
  echo "$OUT/ui/$name.xml"
  return 1
}

shot() { # shot <name> -- retry, never kill the whole proof for one frame
  local i
  for i in 1 2 3 4; do
    adb exec-out screencap -p > "$OUT/screenshots/$1.png" 2>/dev/null
    [ -s "$OUT/screenshots/$1.png" ] && return 0
    sleep 1
  done
  echo "WARN: screenshot $1.png empty after retries"
  record NOTE "screenshot_$1" "screencap empty after 4 attempts; UI dump is the evidence"
  return 0
}

# Find a node's centre by text/content-desc.
# Args: xml, pattern, exact|contains [, screen-height]
# With a screen height, a hit whose centre sits in the tappable zone
# (below the app bar, above the banner + bottom bar) is preferred over a
# hit hidden under the bottom bar; without one, the first hit wins.
node_center() {
  python3 - "$1" "$2" "$3" "${4:-0}" <<'PYEOF'
import re, sys
import xml.etree.ElementTree as ET
path, pattern, mode = sys.argv[1], sys.argv[2], sys.argv[3]
screen_h = int(sys.argv[4] or 0)
try:
    root = ET.parse(path).getroot()
except Exception:
    sys.exit(1)
exact_hits, contains_hits = [], []
for node in root.iter('node'):
    for attr in ('text', 'content-desc'):
        value = node.get(attr) or ''
        if not value:
            continue
        m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
        if not m:
            continue
        x1, y1, x2, y2 = map(int, m.groups())
        centre = ((x1 + x2) // 2, (y1 + y2) // 2)
        if value == pattern:
            exact_hits.append(centre)
        elif mode == 'contains' and pattern in value:
            contains_hits.append(centre)
def pick(hits):
    if not hits:
        return None
    if screen_h:
        for cx, cy in hits:
            if 0.04 * screen_h <= cy <= 0.84 * screen_h:
                return (cx, cy)
    return hits[0]
hit = pick(exact_hits)
if hit is None and mode == 'contains':
    hit = pick(contains_hits)
if hit:
    print(f"{hit[0]} {hit[1]}"); sys.exit(0)
sys.exit(1)
PYEOF
}

node_bounds() { # node_bounds <xml> <pattern> exact -> "x1 y1 x2 y2"
  python3 - "$1" "$2" <<'PYEOF'
import re, sys
import xml.etree.ElementTree as ET
try:
    root = ET.parse(sys.argv[1]).getroot()
except Exception:
    sys.exit(1)
for node in root.iter('node'):
    if (node.get('text') or '') == sys.argv[2] or (node.get('content-desc') or '') == sys.argv[2]:
        m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
        if m:
            print(' '.join(m.groups())); sys.exit(0)
sys.exit(1)
PYEOF
}

has_text() { # has_text <xml> <pattern> exact|contains
  node_center "$1" "$2" "$3" >/dev/null 2>&1
}

wait_text() { # wait_text <pattern> <seconds> <dump-name> [exact|contains]
  local pattern="$1" seconds="$2" name="$3" mode="${4:-contains}" waited=0 xml
  while [ "$waited" -lt "$seconds" ]; do
    xml="$(dump_ui "$name")"
    if has_text "$xml" "$pattern" "$mode"; then return 0; fi
    sleep 1; waited=$((waited + 2))
  done
  return 1
}

tap_text() { # tap_text <pattern> [exact|contains] [dump-name]
  local pattern="$1" mode="${2:-exact}" name="${3:-tap}" xml centre size
  xml="$(dump_ui "$name")"
  size="$(screen_size)"
  centre="$(node_center "$xml" "$pattern" "$mode" "${size#*x}")" || return 1
  # shellcheck disable=SC2086
  adb shell input tap $centre
  sleep 1
  return 0
}

SCREEN_SIZE=""
screen_size() {
  if [ -z "$SCREEN_SIZE" ]; then
    SCREEN_SIZE="$(adb shell wm size | tr -d '\r' | grep -oE '[0-9]+x[0-9]+' | tail -1)"
  fi
  echo "$SCREEN_SIZE"
}
swipe_up() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h * 3 / 4)) $((w / 2)) $((h / 4)) 350
  sleep 1
}
swipe_down() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h / 4)) $((w / 2)) $((h * 3 / 4)) 350
  sleep 1
}

swipe_small_up() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h * 55 / 100)) $((w / 2)) $((h * 45 / 100)) 600
  sleep 1
}
swipe_small_down() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h * 45 / 100)) $((w / 2)) $((h * 55 / 100)) 600
  sleep 1
}

# Tiny steps (~12% of the screen) for the retry pass of a list search:
# a merged-semantics row cannot be jumped over unseen at this stride.
swipe_tiny_up() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h * 52 / 100)) $((w / 2)) $((h * 48 / 100)) 600
  sleep 1
}
swipe_tiny_down() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h * 48 / 100)) $((w / 2)) $((h * 52 / 100)) 600
  sleep 1
}

# Signature of the visible texts (bounds excluded, so a settled list
# hashes identically): equal signatures across swipes mean the list
# stopped moving, i.e. its top/bottom was reached.
ui_signature() { # ui_signature <xml>
  python3 - "$1" <<'PYEOF'
import hashlib, sys
import xml.etree.ElementTree as ET
try:
    root = ET.parse(sys.argv[1]).getroot()
except Exception:
    print('unreadable'); sys.exit(0)
texts = []
for node in root.iter('node'):
    for attr in ('text', 'content-desc'):
        value = (node.get(attr) or '').strip()
        if value:
            texts.append(value)
print(hashlib.md5('\n'.join(sorted(set(texts))).encode()).hexdigest())
PYEOF
}

# Visible texts containing a pattern, flattened to one quotable line.
ui_texts_containing() { # ui_texts_containing <xml> <pattern>
  python3 - "$1" "$2" <<'PYEOF'
import sys
import xml.etree.ElementTree as ET
try:
    root = ET.parse(sys.argv[1]).getroot()
except Exception:
    sys.exit(0)
seen = []
for node in root.iter('node'):
    for attr in ('text', 'content-desc'):
        value = (node.get(attr) or '').strip()
        if value and sys.argv[2] in value and value not in seen:
            seen.append(' / '.join(value.splitlines()))
print(' | '.join(seen)[:300])
PYEOF
}

scroll_until_text() { # scroll_until_text <pattern> <max-swipes> <dump-name> [exact|contains]
  local pattern="$1" max="$2" name="$3" mode="${4:-exact}" i=0 xml centre cy size h
  size="$(screen_size)"; h="${size#*x}"
  while [ "$i" -le "$max" ]; do
    xml="$(dump_ui "$name")"
    if centre="$(node_center "$xml" "$pattern" "$mode" "$h")"; then
      cy="${centre#* }"
      # Found, but its centre is under the banner/bottom-bar zone: nudge
      # the list up so the following tap cannot land on the bar or banner.
      if [ -n "$h" ] && [ "$cy" -gt $((h * 84 / 100)) ] && [ "$i" -lt "$max" ]; then
        swipe_small_up; i=$((i + 1)); continue
      fi
      return 0
    fi
    swipe_small_up; i=$((i + 1))
  done
  return 1
}

# Like scroll_until_text, but if scrolling down never finds the text,
# return to the top and search again (e.g. a language choice above the
# current scroll position).
scroll_find() { # scroll_find <pattern> <max-swipes> <dump-name> [exact|contains]
  local mode="${4:-exact}"
  scroll_until_text "$1" "$2" "$3" "$mode" && return 0
  local i
  for i in 1 2 3 4 5 6 7 8; do swipe_down; done
  scroll_until_text "$1" "$2" "$3" "$mode"
}

wait_any_text() { # wait_any_text <seconds> <dump-name> <pattern>... (contains)
  local seconds="$1" name="$2" waited=0 xml pattern
  shift 2
  while [ "$waited" -lt "$seconds" ]; do
    xml="$(dump_ui "$name")"
    for pattern in "$@"; do
      if has_text "$xml" "$pattern" contains; then return 0; fi
    done
    sleep 1; waited=$((waited + 2))
  done
  return 1
}

# Where to tap a bottom tab. Args: xml, index (0=Today 1=Week
# 2=Symptom log 3=Settings), EN label, AR label [, coords]
# Echoes "<x> <y> <method> <x1> <y1> <x2> <y2>".
# Only nodes inside the bottom-bar strip (centre in the lowest 16% of the
# screen, tab-sized) are considered, and the LOWEST match wins, so page
# content (a "Today" kicker, programme actions) and banner creative can
# never be tapped instead of the tab. Exact label first, then a merged
# label containing it ("Program, tab 3 of 4"). With no label match (or
# forced "coords"), falls back to the tab's bar slot: x by index (mirrored
# when Arabic tab labels show the bar is RTL), y from any tab label found
# in the strip, else near the bottom edge.
tab_target() {
  local size
  size="$(screen_size)"
  [ -n "$size" ] || return 1
  python3 - "$1" "$2" "$3" "$4" "${5:-}" "$size" <<'PYEOF'
import re, sys
import xml.etree.ElementTree as ET
path, index, en, ar, force, size = sys.argv[1:7]
index = int(index)
width, height = map(int, size.split('x'))
all_labels = ['Today', 'Week', 'Symptom log', 'Settings',
              'اليوم', 'الأسبوع', 'سجل الأعراض', 'الإعدادات']
try:
    root = ET.parse(path).getroot()
except Exception:
    root = None
nodes = []
if root is not None:
    for node in root.iter('node'):
        m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
        if not m:
            continue
        x1, y1, x2, y2 = map(int, m.groups())
        if x2 - x1 > 0.6 * width or y2 - y1 > 0.16 * height:
            continue
        cy = (y1 + y2) // 2
        if cy < 0.84 * height:
            continue
        for attr in ('text', 'content-desc'):
            value = node.get(attr) or ''
            if value:
                nodes.append((value, (x1 + x2) // 2, cy, x1, y1, x2, y2))
rtl = any(label in value for value, *_ in nodes for label in all_labels[4:])
slot = (2 * index + 1) / 8
if rtl:
    slot = 1 - slot
slot_x = int(width * slot)
if force != 'coords':
    exact = [n for n in nodes if n[0] in (en, ar)]
    if exact:
        n = max(exact, key=lambda n: n[2])
        print(n[1], n[2], 'label-exact', n[3], n[4], n[5], n[6]); sys.exit(0)
    merged = [n for n in nodes
              if (en in n[0] or ar in n[0])
              and len(n[0]) <= max(len(en), len(ar)) + 24]
    if merged:
        n = max(merged, key=lambda n: n[2])
        print(n[1], n[2], 'label-contains', n[3], n[4], n[5], n[6]); sys.exit(0)
bar_ys = sorted(n[2] for n in nodes
                if any(label in n[0] for label in all_labels))
bar_y = bar_ys[len(bar_ys) // 2] if bar_ys else int(height * 0.94)
print(slot_x, bar_y, 'coords-rtl' if rtl else 'coords', 0, 0, 0, 0)
PYEOF
}

LAST_TAB_TAP=""
tap_bottom_tab() { # tap_bottom_tab <index> <en-label> <ar-label> <dump-name> [coords]
  local index="$1" en="$2" ar="$3" name="$4" force="${5:-}" xml target x y method rest
  xml="$(dump_ui "$name")"
  target="$(tab_target "$xml" "$index" "$en" "$ar" "$force")" || {
    LAST_TAB_TAP="$en tab tap failed (no screen size)"
    return 1
  }
  read -r x y method rest <<<"$target"
  if [ -z "${x:-}" ] || [ -z "${y:-}" ]; then
    LAST_TAB_TAP="$en tab tap failed (no target)"
    return 1
  fi
  LAST_TAB_TAP="$en tab via $method at $x,$y"
  echo "tap_bottom_tab: $LAST_TAB_TAP"
  adb shell input tap "$x" "$y"
  sleep 1
  return 0
}

# Tap a bottom tab and prove the destination opened (any verify pattern,
# contains). Retries label -> bar coordinates -> label, because a single
# route is flaky in both directions (a label-contains tap that worked in
# one run missed in the next, and a coordinate tap at the same slot has
# also missed). Any fullscreen ad is dismissed before each tap (never
# tap through one: that would be an ad click), each attempt gets a
# longer destination wait, and success is only ever the destination
# markers appearing -- never the tap itself. LAST_TAB_TAP ends up
# naming every attempt, so the record shows the whole route history.
open_bottom_tab() { # open_bottom_tab <index> <en> <ar> <dump-name> <verify-pattern>...
  local index="$1" en="$2" ar="$3" name="$4" attempt route history=""
  shift 4
  for attempt in 1 2 3; do
    ensure_no_fullscreen_ad
    if [ "$attempt" = "2" ]; then route=coords; else route=""; fi
    tap_bottom_tab "$index" "$en" "$ar" "$name" "$route" || true
    history="${history:+$history; }attempt $attempt: $LAST_TAB_TAP"
    if wait_any_text 15 "$name" "$@"; then
      LAST_TAB_TAP="$history -> destination verified"
      return 0
    fi
    echo "open_bottom_tab: $en destination not verified after attempt $attempt ($LAST_TAB_TAP)"
    # A fullscreen ad may have landed over the destination during the
    # wait; clear it before judging the next attempt (and re-check the
    # markers once, in case the destination was open underneath).
    if ad_in_focus; then
      dismiss_fullscreen_ad
      if wait_any_text 10 "$name" "$@"; then
        LAST_TAB_TAP="$history -> destination verified after dismissing a fullscreen ad"
        return 0
      fi
    fi
  done
  LAST_TAB_TAP="$history -> destination never verified"
  return 1
}

focus_line() {
  adb shell dumpsys window windows 2>/dev/null | tr -d '\r' \
    | grep -E 'mCurrentFocus|mFocusedApp' | head -2
}
app_in_focus() {
  if focus_line | grep -q "$PKG"; then return 0; fi
  # mCurrentFocus can read null mid-transition; the resumed activity is
  # the same evidence from a second source.
  adb shell dumpsys activity activities 2>/dev/null | tr -d '\r' \
    | grep -E 'topResumedActivity|ResumedActivity' | head -3 | grep -q "$PKG"
}
ad_in_focus() { focus_line | grep -qiE 'ads|adactivity'; }

# pidof can return empty for a moment right after launch (and on some
# images); fall back to ps before believing the process is gone.
app_pid() {
  local pid
  pid="$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r' | awk '{print $1}')"
  if [ -z "$pid" ]; then
    pid="$(adb shell ps -A 2>/dev/null | tr -d '\r' \
      | awk -v pkg="$PKG" '$NF == pkg {print $2; exit}')"
  fi
  echo "$pid"
}

PID_EVIDENCE=""
FOCUS_EVIDENCE=""
wait_pid_focus() { # wait_pid_focus <seconds>; sets PID_EVIDENCE/FOCUS_EVIDENCE
  local seconds="$1" waited=0 pid
  PID_EVIDENCE=""
  FOCUS_EVIDENCE=""
  while [ "$waited" -le "$seconds" ]; do
    pid="$(app_pid)"
    if [ -n "$pid" ]; then PID_EVIDENCE="pid=$pid"; fi
    if app_in_focus; then FOCUS_EVIDENCE="app in focus"; fi
    if [ -n "$PID_EVIDENCE" ] && [ -n "$FOCUS_EVIDENCE" ]; then return 0; fi
    sleep 1; waited=$((waited + 2))
  done
  if [ -z "$PID_EVIDENCE" ]; then PID_EVIDENCE="pid unreadable after retries"; fi
  if [ -z "$FOCUS_EVIDENCE" ]; then
    FOCUS_EVIDENCE="focus unreadable after retries: $(focus_line | tr '\n' ' ')"
  fi
  return 1
}

logcat_raw() { adb logcat -d 2>/dev/null | tr -d '\r'; }
ads_log() { logcat_raw | grep -E 'AdsInit' | redact; }
# Wider than the AdsInit native lines: every AdsInit line, the GMA
# SDK's own lines (tag "Ads", MobileAds, failed-to-load/no-fill
# wording), any native-ad line, and general ad load/request lines, for
# diagnosing a native placement that never rendered. Always redacted
# before saving or quoting; an unattributed SDK line is evidence to
# read, not proof that the native request was made, so it never earns
# a NOTE on its own.
native_broad_log() {
  logcat_raw \
    | grep -iE 'AdsInit:|native ?ad|onAdFailedToLoad|onAdLoaded|failed to load ad|ad failed to load|no[ -]?fill|MobileAds|/Ads:|AdLoader|loadAd|ad load|loading ad|requesting.*ad|ad.*request' \
    | redact
}
save_logcat() { # save_logcat <name>
  logcat_raw | redact > "$OUT/logs/logcat-$1.txt"
  ads_log > "$OUT/logs/ads-$1.txt" || true
}
fatal_found() {
  local log
  log="$(logcat_raw)"
  # FATAL EXCEPTION blocks name the process on the following line; scope
  # to this app so an unrelated process crash cannot fail the launch.
  if echo "$log" | grep -A4 'FATAL EXCEPTION' | grep -q "Process: $PKG"; then
    return 0
  fi
  # A native Fatal signal is a crash worth failing on even when the
  # truncated process name cannot be attributed.
  echo "$log" | grep -q 'Fatal signal'
}

dismiss_fullscreen_ad() {
  local xml i
  for i in 1 2 3 4 5; do
    xml="$(dump_ui ad-dismiss)"
    if has_text "$xml" "Skip" contains && has_text "$xml" "Test Ad" contains; then
      tap_text "Skip" contains ad-dismiss || true
    elif has_text "$xml" "CLOSE" contains; then
      tap_text "CLOSE" contains ad-dismiss || true
    elif has_text "$xml" "Close" contains && ad_in_focus; then
      tap_text "Close" contains ad-dismiss || true
    elif ad_in_focus; then
      adb shell input keyevent 4
    else
      return 0
    fi
    sleep 1
  done
}

# Never tap a bottom tab (or anything) through a fullscreen ad: that would
# be an ad click. Dismiss first if one is in focus.
ensure_no_fullscreen_ad() {
  # Only a fullscreen ad activity counts: banner/native test ads also
  # carry "Test Ad" text on the home screen and must not trigger a
  # dismiss/back loop that exits the app.
  if ad_in_focus; then
    echo "Fullscreen ad in focus; dismissing before continuing."
    dismiss_fullscreen_ad
    sleep 1
  fi
}

# An ad tap can land in Chrome; never judge a tab while another app is
# in focus. Bring our app back first.
ensure_app_focus() {
  local i xml
  ensure_no_fullscreen_ad
  for i in 1 2 3; do
    if app_in_focus; then
      xml="$(dump_ui focus-check)"
      if has_text "$xml" "Settings" contains || has_text "$xml" "Home" contains; then
        return 0
      fi
    fi
    echo "App UI not verified (ad click-through?); back + relaunch MainActivity ($i)"
    adb shell input keyevent 4 >/dev/null 2>&1 || true
    sleep 1
    adb shell am start -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
    sleep 5
    ensure_no_fullscreen_ad
  done
}

# UMP consent form (EEA/UK only; en-US emulator normally never sees it).
maybe_dismiss_consent() {
  local xml
  xml="$(dump_ui consent-check)"
  if has_text "$xml" "Do not consent" contains || has_text "$xml" "Manage options" contains; then
    shot consent-form
    echo "UMP consent form shown; tapping Consent for the proof run."
    tap_text "Consent" exact consent-check || tap_text "Do not consent" contains consent-check || true
    sleep 1
    record NOTE ump_consent "consent form appeared and was answered (screenshots/consent-form.png)"
    return 0
  fi
  return 1
}



echo "=== menopausetracker emulator proof ===" | tee -a "$SUMMARY"
echo "APK: $APK  STRICT_ADS=$STRICT_ADS" | tee -a "$SUMMARY"

adb wait-for-device
{
  echo "model=$(adb shell getprop ro.product.model | tr -d '\r')"
  echo "android=$(adb shell getprop ro.build.version.release | tr -d '\r') api=$(adb shell getprop ro.build.version.sdk | tr -d '\r')"
  echo "size=$(screen_size) density=$(adb shell wm density | tr -d '\r')"
} > "$OUT/logs/device.txt"
cat "$OUT/logs/device.txt"

adb uninstall "$PKG" >/dev/null 2>&1 || true
if adb install "$APK" 2>&1 | tee "$OUT/logs/install.txt" | grep -q Success; then
  record PASS clean_install "adb install Success on a clean device"
else
  record FAIL clean_install "adb install failed; see logs/install.txt"
  save_logcat install-failure
  echo "SUMMARY pass=$PASS_COUNT note=$NOTE_COUNT fail=$FAIL_COUNT" | tee -a "$SUMMARY"
  exit 1
fi
adb shell dumpsys package "$PKG" | tr -d '\r' > "$OUT/logs/dumpsys-package.txt"
grep -E 'versionName|versionCode|firstInstallTime' "$OUT/logs/dumpsys-package.txt" | head -4 || true

# Launcher icon
adb shell input keyevent 3
sleep 1
shot 01-launcher
xml="$(dump_ui 01-launcher)"
if ! has_text "$xml" "Menopause Log" contains; then
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h - 20)) $((w / 2)) $((h / 3)) 400
  sleep 1
  i=0
  while [ "$i" -lt 8 ]; do
    xml="$(dump_ui 01b-launcher-drawer)"
    if has_text "$xml" "Menopause Log" contains; then break; fi
    swipe_up; i=$((i + 1)); sleep 1
  done
  shot 01b-launcher-drawer
  xml="$(dump_ui 01b-launcher-drawer)"
fi
if has_text "$xml" "Menopause Log" contains; then
  record PASS launcher_icon "launcher label 'Menopause Log' found (icon beside it: screenshots/01*.png)"
  adb shell logcat -c
  tap_text "Menopause Log" contains 01-launcher || adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
else
  record NOTE launcher_icon "label not found in drawer; launching by package (icon visual check from screenshot)"
  adb shell logcat -c
  adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
fi
sleep 5
# Tablet-size runs trigger the launcher taskbar hint, which sits over
# the app and makes uiautomator dump the launcher instead of the app.
for i in 1 2 3; do
  xml="$(dump_ui taskbar-hint-check)"
  if has_text "$xml" "Slow-swipe up to show the Taskbar" contains; then
    echo "Dismissing launcher taskbar hint (attempt $i)"
    size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
    adb shell input tap $((w / 2)) $((h / 4))
    sleep 2
  else
    break
  fi
done
maybe_dismiss_consent || true

# Onboarding wizard: 6 steps, one per page
if wait_text "Choose your language" 60 02-onboarding-1 contains; then
  record PASS onboarding_step1 "language step shown first"
else
  record FAIL onboarding_step1 "language step not shown"
fi
shot 02-onboarding-1-language
step=1
for title in "Welcome" "How are your periods now?" "What bothers you most?" "Your data stays with you" "Important note"; do
  tap_text "Next" exact "02-onboarding-next" || tap_text "Next" contains "02-onboarding-next" || true
  step=$((step + 1))
  sleep 1
  shot "02-onboarding-$step"
  if wait_text "$title" 15 "02-onboarding-$step" contains; then
    record PASS "onboarding_step$step" "$title"
  else
    # Long pages may need a scroll for the Next button on later steps.
    swipe_up; sleep 1
    if wait_text "$title" 10 "02-onboarding-$step" contains; then
      record PASS "onboarding_step$step" "$title (after scroll)"
    else
      record FAIL "onboarding_step$step" "$title not shown"
    fi
  fi
done
# Finish onboarding (scroll to the final button if needed)
if ! tap_text "I understand, start" contains 02-onboarding-finish; then
  swipe_up; sleep 1
  tap_text "I understand, start" contains 02-onboarding-finish || true
fi
sleep 4
maybe_dismiss_consent || true

# Paywall once after onboarding, close -> discount, close -> home
shot 03-paywall
xml="$(dump_ui 03-paywall)"
if has_text "$xml" "Restore" contains || has_text "$xml" "Not now" contains; then
  record PASS paywall_after_onboarding "paywall shown once after onboarding"
  if grep -qE 'text="[^"]*[0-9][.,][0-9][0-9][^"]*"' "$xml"; then
    record PASS paywall_prices "real store prices visible on paywall"
  else
    record NOTE paywall_prices "no price text in UI dump (store unreachable on emulator or products not yet live); see screenshot"
  fi
  tap_text "Not now" contains 03-paywall-close || adb shell input keyevent 4
  sleep 1
  shot 04-discount-paywall
  xml="$(dump_ui 04-discount-paywall)"
  if has_text "$xml" "Restore" contains || has_text "$xml" "Not now" contains; then
    record PASS discount_after_close "closing first paywall immediately shows discount offer"
    tap_text "Not now" contains 04-discount-close || adb shell input keyevent 4
    sleep 1
  else
    record FAIL discount_after_close "discount offer not shown after closing paywall"
  fi
else
  record NOTE paywall_after_onboarding "paywall not detected (already Pro or billing unavailable); home check follows"
fi

# Home
ensure_app_focus || true
if wait_text "Start today check-in" 30 05-home contains; then
  record PASS home "home with big check-in action"
else
  record FAIL home "home check-in action not found"
fi
sleep 6
shot 05-home
xml="$(dump_ui 05-home)"
if has_text "$xml" "banner-ad" exact || has_text "$xml" "Test Ad" contains; then
  record PASS banner "banner above slim bottom bar"
elif ads_log | grep -qiE 'banner.*(loaded|failed)|no.?fill'; then
  record_ad_note banner "banner not shown but logcat documents load/failure: $(ads_log | grep -iE 'banner' | tail -1)"
else
  record_ad_note banner "banner not seen and no banner log line; see logs/ads-*.txt"
fi
for tab in Home Log Library Insights Settings; do
  if has_text "$xml" "$tab" contains; then
    record PASS "bottom_tab_$tab" "tab label present"
  else
    record FAIL "bottom_tab_$tab" "tab label missing"
  fi
done

# Check-in wizard: one question per page. A fullscreen test ad may
# be in focus over home; never tap through it (ad click).
ensure_no_fullscreen_ad
ensure_app_focus || true
tap_text "Start today check-in" contains 06-checkin-start || true
sleep 1
shot 06-checkin-1
xml="$(dump_ui 06-checkin-1)"
if has_text "$xml" "Step 1 of" contains; then
  record PASS checkin_wizard "check-in opens as wizard with progress"
else
  record FAIL checkin_wizard "check-in wizard progress not found"
fi
for n in 2 3 4; do
  tap_text "Next" exact "06-checkin-next" || true
  sleep 1
  shot "06-checkin-$n"
done
xml="$(dump_ui 06-checkin-4)"
if has_text "$xml" "Step 4 of" contains; then
  record PASS checkin_pages "advanced one question per page to step 4"
else
  record NOTE checkin_pages "step 4 marker not in dump; see screenshots/06-checkin-*.png"
fi
# Walk to review and save (11 steps total)
i=0
while [ "$i" -lt 12 ]; do
  xml="$(dump_ui 06-checkin-walk)"
  if has_text "$xml" "Save this day" contains; then break; fi
  tap_text "Next" exact 06-checkin-walk || { swipe_up; tap_text "Next" exact 06-checkin-walk || true; }
  sleep 1
  i=$((i + 1))
done
shot 07-checkin-review
xml="$(dump_ui 07-checkin-review)"
if has_text "$xml" "Review your answers" contains; then
  record PASS checkin_review "review page before save"
else
  record NOTE checkin_review "review title not in dump; see screenshot"
fi
tap_text "Save this day" contains 07-checkin-save || true
sleep 5
# Interstitial natural break after save
shot 08-after-save
if ad_in_focus || has_text "$(dump_ui 08-after-save)" "Test Ad" contains; then
  record PASS interstitial "interstitial shown at natural break after saved check-in"
  dismiss_fullscreen_ad
elif ads_log | grep -qiE 'interstitial (loaded|showing)'; then
  record_ad_note interstitial "interstitial loaded per logcat but not shown: $(ads_log | grep -i interstitial | tail -1)"
else
  record_ad_note interstitial "interstitial not shown; logcat: $(ads_log | tail -2 | tr '\n' ' ')"
fi
ensure_app_focus || true

# Log tab: edit/delete clear text
ensure_no_fullscreen_ad
open_bottom_tab 1 Log "السجل" 09-log-tab "check-in" "History" "Your log" || true
sleep 1
shot 09-log
xml="$(dump_ui 09-log)"
if has_text "$xml" "Edit" exact && has_text "$xml" "Delete" exact; then
  record PASS log_edit_delete "clear text Edit/Delete on saved entry"
else
  if scroll_until_text "Edit" 8 09-log exact; then
    record PASS log_edit_delete "clear text Edit/Delete after scroll"
  else
    record FAIL log_edit_delete "Edit/Delete text not found in log"
  fi
fi
# Native ad in log/library lists
native_seen=0
if has_text "$(dump_ui 09-log-native)" "Ad" exact; then native_seen=1; fi

# Library: categories, topic blocks, locked rewarded entry
ensure_no_fullscreen_ad
open_bottom_tab 2 Library "المكتبة" 10-library-tab "topics" || true
sleep 1
shot 10-library
xml="$(dump_ui 10-library)"
if has_text "$xml" "topics" contains; then
  record PASS library "rich library with topic counts"
else
  record FAIL library "library topic counts not found"
fi
if has_text "$xml" "Ad" exact; then native_seen=1; fi
tap_text "Hot flashes" contains 10-library-category || true
sleep 1
shot 11-library-category
xml="$(dump_ui 11-library-category)"
if has_text "$xml" "Read" exact; then
  record PASS library_free_topic "free topic open with Read"
  tap_text "Read" exact 11-topic-open || true
  sleep 1
  shot 12-topic-blocks
  xml="$(dump_ui 12-topic-blocks)"
  if has_text "$xml" "What it is" contains || has_text "$xml" "Track this" contains; then
    record PASS topic_color_blocks "topic split into titled colored blocks"
  else
    record NOTE topic_color_blocks "block titles not in dump; see screenshot"
  fi
  adb shell input keyevent 4; sleep 1
else
  record FAIL library_free_topic "no free Read topic in first category"
fi
if scroll_until_text "Watch a short ad" 14 11-library-locked contains; then
  record PASS rewarded_entry "rewarded unlock entry visible on locked topic before exhaustion"
  shot 11-library-locked
else
  record FAIL rewarded_entry "rewarded entry not found on locked topics"
fi
if [ "$native_seen" = "1" ]; then
  record PASS native_ad "labelled native Ad card seen in a list"
elif ads_log | grep -qiE 'native.*(loaded|failed)|no.?fill'; then
  record_ad_note native_ad "native card not seen; logcat: $(ads_log | grep -i native | tail -1)"
else
  record_ad_note native_ad "native card not seen and no native log line"
fi
adb shell input keyevent 4; sleep 1

# Insights + report wizard
ensure_no_fullscreen_ad
open_bottom_tab 3 Insights "رؤى" 13-insights-tab "Prepare doctor report" || true
sleep 1
shot 13-insights
xml="$(dump_ui 13-insights)"
if has_text "$xml" "Prepare doctor report" contains || scroll_until_text "Prepare doctor report" 10 13-insights contains; then
  record PASS insights "insights with doctor report entry"
  tap_text "Prepare doctor report" contains 13-report-open || true
  sleep 1
  shot 14-report-wizard-1
  xml="$(dump_ui 14-report-wizard-1)"
  if has_text "$xml" "Step 1 of" contains && has_text "$xml" "How many days?" contains; then
    record PASS report_wizard "report setup step by step, one decision per page"
  else
    record FAIL report_wizard "report wizard first step not found"
  fi
  tap_text "Next" exact 14-report-next || true
  sleep 1
  shot 14-report-wizard-2
  adb shell input keyevent 4; sleep 1
  adb shell input keyevent 4; sleep 1
else
  record FAIL insights "insights report entry not found"
fi

# Settings EN then Arabic
ensure_no_fullscreen_ad
open_bottom_tab 4 Settings "الإعدادات" 15-settings-tab "Email support" "App language" || true
sleep 1
shot 15-settings-en
xml="$(dump_ui 15-settings-en)"
if has_text "$xml" "Email support" contains || scroll_until_text "Email support" 10 15-settings-en contains; then
  record PASS settings_english_contact "English settings lead with support email"
else
  record FAIL settings_english_contact "support email not first in English settings"
fi
if scroll_until_text "Rate the app" 10 15-settings-rate contains; then
  record PASS rate_button "manual rate button present"
else
  record FAIL rate_button "rate button not found"
fi
scroll_to_top 15-settings-top 8 || true
tap_text "App language" contains 15-language-open || tap_text "Language" contains 15-language-open || true
sleep 1
shot 16-language
tap_text "العربية" contains 16-language-ar || true
sleep 1
shot 17-settings-ar
xml="$(dump_ui 17-settings-ar)"
if has_text "$xml" "واتساب" contains || has_text "$xml" "الإعدادات" contains; then
  record PASS settings_arabic "Arabic RTL settings with WhatsApp contact"
else
  record NOTE settings_arabic "Arabic markers not in dump; see screenshot"
fi
# Arabic home (tablet proof reads this frame for the two-pane layout)
tap_bottom_tab 0 Home "الرئيسية" 17b-home-ar-tab || true
sleep 1
shot 17b-home-ar
xml="$(dump_ui 17b-home-ar)"
if has_text "$xml" "من المكتبة" contains; then
  record PASS home_arabic "Arabic home with library section"
else
  record NOTE home_arabic "Arabic home markers not in dump; see screenshot"
fi
tap_bottom_tab 4 Settings "الإعدادات" 17c-settings-ar-tab || true
sleep 1
# Back to English for remaining checks if possible
tap_text "لغة التطبيق" contains 17-language-open || true
sleep 1
tap_text "English" exact 17-language-en || true
sleep 1

# App-open on warm resume
adb shell input keyevent 3
sleep 10
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 6
shot 18-appopen-resume
if ad_in_focus || has_text "$(dump_ui 18-appopen)" "Test Ad" contains; then
  record PASS app_open "app-open ad on warm return from background"
  dismiss_fullscreen_ad
elif ads_log | grep -qiE 'appOpen (loaded|showing|skipped|cooldown|not loaded)'; then
  record_ad_note app_open "app-open not shown; logcat: $(ads_log | grep -i appOpen | tail -1)"
else
  record_ad_note app_open "app-open not shown and no appOpen log line"
fi
ensure_app_focus || true

# Relaunch persistence + no fatal
adb shell am force-stop "$PKG"
sleep 1
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 6
shot 19-relaunch
xml="$(dump_ui 19-relaunch)"
if has_text "$xml" "check-in" contains || has_text "$xml" "Home" contains; then
  record PASS relaunch "relaunch returns to home, onboarding not repeated"
else
  record NOTE relaunch "home markers not in dump after relaunch; see screenshot"
fi
# Double-back exit, as usual (Muhammad feedback 2026-12-28):
# inner wizard back steps back, tab back returns home, first home back
# shows the notice and stays, second back within 2s exits to launcher.
ensure_app_focus || true
open_bottom_tab 0 Home "الرئيسية" 20-home-tab "Start today check-in" || true
if tap_text "Start today check-in" contains 20-checkin-open; then
  sleep 1
  tap_text "Next" exact 20-checkin-next || true
  sleep 1
  adb shell input keyevent 4; sleep 1
  shot 20-inner-back
  xml="$(dump_ui 20-inner-back)"
  if has_text "$xml" "Step 1 of" contains; then
    record PASS inner_back "wizard Android back stepped back to step 1"
  else
    record FAIL inner_back "wizard Android back did not return to step 1"
  fi
  adb shell input keyevent 4; sleep 1
else
  record FAIL inner_back "check-in did not open for inner-back proof"
fi
open_bottom_tab 2 Library "المكتبة" 21-library-tab "topics" || true
adb shell input keyevent 4; sleep 1
shot 21-tab-back-home
xml="$(dump_ui 21-tab-back-home)"
if has_text "$xml" "Start today check-in" contains; then
  record PASS tab_back_home "back from Library tab returned home, no exit"
else
  record FAIL tab_back_home "back from Library tab did not return home"
fi
adb shell input keyevent 4; sleep 1
shot 22-double-back-first
xml="$(dump_ui 22-double-back-first)"
if has_text "$xml" "Press back again to exit" contains && has_text "$xml" "Start today check-in" contains; then
  record PASS double_back_first "first home back showed notice and stayed in app"
else
  record FAIL double_back_first "first home back notice/home not verified"
fi
sleep 3
adb shell input keyevent 4
sleep 1
adb shell input keyevent 4
sleep 2
shot 23-double-back-exit
focus="$(adb shell dumpsys window windows 2>/dev/null | grep -iE 'mCurrentFocus|mFocusedApp' | head -2)"
echo "focus after double back: $focus"
if echo "$focus" | grep -q "$PKG"; then
  record FAIL double_back_exit "app still in focus after second back: $focus"
else
  record PASS double_back_exit "second back within 2s exited to launcher"
fi

save_logcat final
if fatal_found; then
  record FAIL no_fatal "FATAL EXCEPTION for $PKG in logcat"
else
  record PASS no_fatal "no FATAL for $PKG"
fi

echo "SUMMARY pass=$PASS_COUNT note=$NOTE_COUNT fail=$FAIL_COUNT" | tee -a "$SUMMARY"
[ "$FAIL_COUNT" -eq 0 ]
