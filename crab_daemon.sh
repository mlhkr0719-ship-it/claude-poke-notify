#!/bin/bash
SIGNAL=/tmp/crab_signal
rm -f "$SIGNAL"

while true; do
    if [ -f "$SIGNAL" ]; then
        MODE=$(cat "$SIGNAL")
        rm -f "$SIGNAL"
        open -n "$HOME/.claude/CrabNotify.app" --args "$MODE"
    fi
    sleep 0.2
done
