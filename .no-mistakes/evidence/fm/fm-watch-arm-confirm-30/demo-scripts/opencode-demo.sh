#!/usr/bin/env bash
set -u
DEMO=/tmp/fm-arm-demo
for tree in base target; do
  w=$(mktemp -d /tmp/fm-oc-demo.XXXXXX)
  mkdir -p "$w/repo/bin" "$w/home/state" "$w/home/config"
  git init -q "$w/repo"; : > "$w/repo/AGENTS.md"; : > "$w/home/state/task.meta"
  cp "$DEMO/scripts/fake-arm.sh" "$w/repo/bin/fm-watch-arm.sh"
  echo "## $tree OpenCode plugin: successor arm needs 15s to confirm, FM_OPENCODE_ARM_READY_TIMEOUT_MS unset"
  env -u FM_OPENCODE_ARM_READY_TIMEOUT_MS PLUGIN="$DEMO/trees/$tree/.opencode/plugins/fm-primary-watch-arm.js" \
    WORKTREE="$w/repo" FM_HOME="$w/home" FM_ARM_LOG="$w/arm.log" FM_DEMO_CONFIRM_DELAY=15 \
    FM_WATCH_REARM_RETRY_BASE_MS=5 FM_WATCH_REARM_RETRY_MAX_MS=10 FM_WATCH_REARM_RETRY_LIMIT=1 \
    node "$DEMO/scripts/opencode-driver.mjs"
  pkill -f "$w/repo/bin/fm-watch-arm.sh" 2>/dev/null; sleep 0.5
  rm -rf "$w"
  echo
done
