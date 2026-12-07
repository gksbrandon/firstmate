#!/usr/bin/env bash
set -u
DEMO=/tmp/fm-arm-demo
# shellcheck source=/dev/null
. "$DEMO/trees/target/tests/wake-helpers.sh"
TMP_ROOT=$(fm_test_tmproot fm-arm-confirm-demo)

elapsed() { awk -v a="$1" -v b="$EPOCHREALTIME" 'BEGIN{printf "%.1f", b-a}'; }

mark_migrated() {
  printf '%s\n' fm-pr-check-migration-scan-v1 > "$1/.pr-check-migration-scan-v1"
  printf '%s\n' fm-pr-check-migration-v1 > "$1/.pr-check-migration-v1"
  chmod 0600 "$1/.pr-check-migration-scan-v1" "$1/.pr-check-migration-v1"
}

cold_start() {  # <tree> <delay>
  local tree=$1 delay=$2 dir state fakebin out arm t0 line wpid
  dir=$(make_case "cold-$tree")
  state="$dir/state"; fakebin="$dir/fakebin"; out="$dir/arm.out"
  mark_migrated "$state"
  echo "## $tree: watcher cold start takes ${delay}s, FM_ARM_CONFIRM_TIMEOUT unset, OSTYPE=$OSTYPE"
  t0=$EPOCHREALTIME
  env -u FM_ARM_CONFIRM_TIMEOUT PATH="$fakebin:$PATH" FM_STATE_OVERRIDE="$state" \
    FM_DEMO_COLD_START_DELAY="$delay" FM_POLL=5 FM_SIGNAL_GRACE=1 \
    FM_CHECK_INTERVAL=999999 FM_HEARTBEAT=999999 \
    "$DEMO/trees/$tree/bin/fm-watch-arm.sh" > "$out" &
  arm=$!
  while is_live_non_zombie "$arm" && ! grep -q '^watcher: ' "$out" 2>/dev/null; do sleep 0.1; done
  line=$(grep -m1 '^watcher: ' "$out")
  echo "after $(elapsed "$t0")s arm printed: $line"
  wpid=$(cat "$state/.watch.lock/pid" 2>/dev/null || true)
  [ -n "$wpid" ] && kill -TERM "$wpid" 2>/dev/null
  wait "$arm" 2>/dev/null
  echo
}

hung_start() {  # <tree> [override]
  local tree=$1 override=${2:-} dir state fakebin out arm t0 rc
  dir=$(make_case "hung-$tree-${override:-default}")
  state="$dir/state"; fakebin="$dir/fakebin"; out="$dir/arm.out"
  mark_migrated "$state"
  echo "## $tree: watcher never finishes starting, FM_ARM_CONFIRM_TIMEOUT ${override:-unset}, OSTYPE=$OSTYPE"
  t0=$EPOCHREALTIME
  if [ -n "$override" ]; then set -- FM_ARM_CONFIRM_TIMEOUT="$override"; else set -- -u FM_ARM_CONFIRM_TIMEOUT; fi
  env "$@" PATH="$fakebin:$PATH" FM_STATE_OVERRIDE="$state" FM_DEMO_COLD_START_DELAY=120 \
    FM_POLL=5 FM_SIGNAL_GRACE=1 FM_CHECK_INTERVAL=999999 FM_HEARTBEAT=999999 \
    "$DEMO/trees/$tree/bin/fm-watch-arm.sh" > "$out" &
  arm=$!
  wait "$arm"; rc=$?
  echo "after $(elapsed "$t0")s arm exited rc=$rc printing: $(grep '^watcher: ' "$out")"
  pkill -f fm-demo-coldstart-sleep 2>/dev/null
  echo
}

case "${1:-all}" in
  cold) cold_start base 15; cold_start target 15 ;;
  hung) hung_start base; hung_start target; hung_start target 5 ;;
  *) cold_start base 15; cold_start target 15
     hung_start base; hung_start target; hung_start target 5 ;;
esac
