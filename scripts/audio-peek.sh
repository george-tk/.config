#!/bin/bash

LOCK_FILE="/tmp/waybar_audio_peek"
HIDE_FILE="/tmp/waybar_audio_peek_hiding"
PID_FILE="/tmp/waybar_audio_peek_timer.pid"
SIGNAL=9

status() {
    if [ -f "$LOCK_FILE" ]; then
        RAW=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
        if [ -z "$RAW" ]; then
            VOL=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -Po '\d+%' | head -n1 | tr -d '%')
            MUTED_STR=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null)
            if echo "$MUTED_STR" | grep -q "yes"; then
                IS_MUTED=true
            else
                IS_MUTED=false
            fi
        else
            VOL=$(echo "$RAW" | awk '{print int($2 * 100 + 0.5)}')
            if echo "$RAW" | grep -q "\[MUTED\]"; then
                IS_MUTED=true
            else
                IS_MUTED=false
            fi
        fi

        if [ -z "$VOL" ]; then
            VOL=0
        fi

        STATE_CLASS="visible"
        if [ -f "$HIDE_FILE" ]; then
            STATE_CLASS="hiding"
        fi

        CLASSES="[\"$STATE_CLASS\""
        if [ "$IS_MUTED" = "true" ]; then
            CLASSES="$CLASSES, \"muted\""
        fi
        if [ "$VOL" -le 12 ]; then
            CLASSES="$CLASSES, \"super-low\""
        elif [ "$VOL" -ge 86 ]; then
            CLASSES="$CLASSES, \"super-high\""
        fi
        CLASSES="$CLASSES]"

        printf '{"text": "%s%%", "class": %s}\n' "$VOL" "$CLASSES"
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
