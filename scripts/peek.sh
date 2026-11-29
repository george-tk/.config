#!/bin/bash
# Unified Waybar pill peek handler for audio (RTMIN+9) and battery (RTMIN+8).
# Usage: peek.sh <audio|battery> <status|toggle>

KIND="${1:-audio}"
ACTION="${2:-status}"

case "$KIND" in
    audio)   SIGNAL=9 ;;
    battery) SIGNAL=8 ;;
    *)       echo "Usage: $0 <audio|battery> <status|toggle>" >&2; exit 1 ;;
esac

LOCK_FILE="/tmp/waybar_${KIND}_peek"
HIDE_FILE="/tmp/waybar_${KIND}_peek_hiding"
PID_FILE="/tmp/waybar_${KIND}_peek_timer.pid"
FLOCK_FILE="/tmp/waybar_${KIND}_peek.lock"

status_audio() {
    local raw vol muted=false
    raw=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
    if [ -n "$raw" ]; then
        vol=$(awk '{print int($2 * 100 + 0.5)}' <<< "$raw")
        [[ "$raw" == *"[MUTED]"* ]] && muted=true
    else
        vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -Po '\d+%' | head -n1 | tr -d '%')
        pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -q "yes" && muted=true
    fi
    vol=${vol:-0}

    local state="visible"
    [ -f "$HIDE_FILE" ] && state="hiding"

    local classes="[\"$state\""
    [ "$muted" = true ] && classes+=", \"muted\""
    if [ "$vol" -le 12 ]; then
        classes+=", \"super-low\""
    elif [ "$vol" -ge 86 ]; then
        classes+=", \"super-high\""
    fi
    classes+="]"
    printf '{"text": "%s%%", "class": %s}\n' "$vol" "$classes"
}

status_battery() {
    local cap stat extra="normal" state="visible"
    cap=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1)
    cap=${cap:-0}
    stat=$(cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -n1)

    if [ "$cap" -le 10 ]; then
        extra="critical"
    elif [ "$cap" -le 20 ]; then
        extra="warning"
    elif [ "$cap" -ge 85 ]; then
        extra="high"
    fi
    [ -f "$HIDE_FILE" ] && state="hiding"

    local classes="[\"$state\", \"$extra\""
    if [ "$stat" = "Charging" ] || [ "$stat" = "Full" ]; then
        classes+=", \"charging\", \"plugged\""
    fi
    classes+="]"
    printf '{"text": "%s%%", "class": %s}\n' "$cap" "$classes"
}

status() {
    if [ ! -f "$LOCK_FILE" ]; then
        printf '{"text": "", "class": ["hidden"]}\n'
        return
    fi
    "status_${KIND}"
}

toggle() {
    (
        flock -x 9
        if [ -f "$PID_FILE" ]; then
            local tpid
            tpid=$(cat "$PID_FILE" 2>/dev/null)
            if [ -n "$tpid" ]; then
                pkill -P "$tpid" 2>/dev/null || true
                kill "$tpid" 2>/dev/null || true
            fi
            rm -f "$PID_FILE"
        fi
        rm -f "$HIDE_FILE"
        touch "$LOCK_FILE"
        pkill -RTMIN+$SIGNAL waybar 2>/dev/null || true

        (
            sleep 1
            touch "$HIDE_FILE"
            pkill -RTMIN+$SIGNAL waybar 2>/dev/null || true
            sleep 0.25
            rm -f "$LOCK_FILE" "$HIDE_FILE" "$PID_FILE"
            pkill -RTMIN+$SIGNAL waybar 2>/dev/null || true
        ) 9>&- &
        echo $! > "$PID_FILE"
    ) 9>"$FLOCK_FILE"
}

case "$ACTION" in
    toggle) toggle ;;
    status|*) status ;;
esac
