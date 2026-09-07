#!/bin/bash

LOCK_FILE="/tmp/waybar_battery_peek"
HIDE_FILE="/tmp/waybar_battery_peek_hiding"
PID_FILE="/tmp/waybar_battery_peek_timer.pid"
SIGNAL=8

status() {
    if [ -f "$LOCK_FILE" ]; then
        CAP=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1)
        if [ -z "$CAP" ]; then
            CAP=0
        fi

        STAT=$(cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -n1)

        EXTRA_CLASS="normal"
        if [ "$CAP" -le 10 ]; then
            EXTRA_CLASS="critical"
        elif [ "$CAP" -le 20 ]; then
            EXTRA_CLASS="warning"
        elif [ "$CAP" -ge 85 ]; then
            EXTRA_CLASS="high"
        fi

        STATE_CLASS="visible"
        if [ -f "$HIDE_FILE" ]; then
            STATE_CLASS="hiding"
        fi

        CLASSES="[\"$STATE_CLASS\", \"$EXTRA_CLASS\""
        if [ "$STAT" = "Charging" ] || [ "$STAT" = "Full" ]; then
            CLASSES="$CLASSES, \"charging\", \"plugged\""
        fi
        CLASSES="$CLASSES]"

        printf '{"text": "%s%%", "class": %s}\n' "$CAP" "$CLASSES"
    else
        printf '{"text": "", "class": ["hidden"]}\n'
    fi
}

toggle() {
    if [ -f "$PID_FILE" ]; then
        TPID=$(cat "$PID_FILE" 2>/dev/null)
        if [ -n "$TPID" ]; then
            pkill -P "$TPID" 2>/dev/null || true
            kill "$TPID" 2>/dev/null || true
        fi
        rm -f "$PID_FILE"
    fi
    rm -f "$HIDE_FILE"

    # Show and set timer for 1 second, then slide out
    touch "$LOCK_FILE"
    pkill -RTMIN+$SIGNAL waybar 2>/dev/null || true

    (
        sleep 1
        touch "$HIDE_FILE"
        pkill -RTMIN+$SIGNAL waybar 2>/dev/null || true
        sleep 0.25
        rm -f "$LOCK_FILE" "$HIDE_FILE" "$PID_FILE"
        pkill -RTMIN+$SIGNAL waybar 2>/dev/null || true
    ) &
    echo $! > "$PID_FILE"
}

case "$1" in
    toggle)
        toggle
        ;;
    status|*)
        status
        ;;
esac
