#!/usr/bin/env bash
( exec -a fm-demo-coldstart-sleep sleep "${FM_DEMO_COLD_START_DELAY:-0}" )
exec "$(dirname "${BASH_SOURCE[0]}")/fm-pr-check-migrate.real.sh" "$@"
