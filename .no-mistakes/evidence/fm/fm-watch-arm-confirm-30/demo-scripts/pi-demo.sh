#!/usr/bin/env bash
set -u
DEMO=/tmp/fm-arm-demo
for tree in base target; do
  w=$(mktemp -d /tmp/fm-pi-demo.XXXXXX)
  ROOT="$DEMO/trees/$tree"; EXT="$ROOT/.pi/extensions/fm-primary-pi-watch.ts"
  # shellcheck source=/dev/null
  . "$DEMO/scripts/pi-fixture.sh"
  mkdir -p "$w/repo/bin" "$w/home/state" "$w/home/config"
  install_pi_watch_extension_fixture "$w/repo"
  cp "$DEMO/scripts/fake-arm.sh" "$w/repo/bin/fm-watch-arm.sh"
  echo "## $tree Pi extension: successor arm needs 15s to confirm, FM_PI_ARM_READY_TIMEOUT_MS unset"
  env -u FM_PI_ARM_READY_TIMEOUT_MS PLUGIN="$w/repo/.pi/extensions/fm-primary-pi-watch.ts" \
    FM_HOME="$w/home" FM_ROOT_OVERRIDE="$w/repo" FM_ARM_LOG="$w/arm.log" FM_DEMO_CONFIRM_DELAY=15 \
    FM_WATCH_REARM_RETRY_BASE_MS=5 FM_WATCH_REARM_RETRY_MAX_MS=10 FM_WATCH_REARM_RETRY_LIMIT=1 \
    node --input-type=module < "$DEMO/scripts/pi-driver.mjs"
  pkill -f "$w/repo/bin/fm-watch-arm.sh" 2>/dev/null; sleep 0.5
  rm -rf "$w"
  echo
done
