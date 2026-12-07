#!/usr/bin/env bash
printf 'arm=%s t=%s\n' "$$" "$(date +%s)" >> "${FM_ARM_LOG:?}"
count=$(wc -l < "$FM_ARM_LOG" | tr -d '[:space:]')
if [ "$count" -eq 1 ]; then
  printf 'watcher: started pid=%s (beacon fresh)\n' "$$"
  printf 'signal: synthetic wake\n'
  exit 0
fi
napper=
trap 'printf "sigterm arm=%s\n" "$$" >> "$FM_ARM_LOG.events"; [ -n "$napper" ] && kill "$napper" 2>/dev/null; exit 0' TERM INT
sleep "${FM_DEMO_CONFIRM_DELAY:-15}" & napper=$!
wait "$napper"; napper=
printf 'watcher: started pid=%s (beacon fresh)\n' "$$"
printf 'started arm=%s\n' "$$" >> "$FM_ARM_LOG.events"
while [ ! -e "$FM_ARM_LOG.stop" ]; do sleep 0.1; done
