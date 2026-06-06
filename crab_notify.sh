#!/bin/bash
MODE="${1:-done}"
INPUT=$(cat)

if [ "$MODE" = "notification" ]; then
    if [ "$(echo "$INPUT" | python3 ~/.claude/crab_check.py)" = "yes" ]; then
        echo "notification" > /tmp/crab_signal
    fi
else
    echo "done" > /tmp/crab_signal
fi
