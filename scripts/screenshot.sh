#!/bin/bash

# Check dependencies
check_deps() {
    local missing=()
    for cmd in grim "$@"; do
        if ! command -v "$cmd" &>/dev/null; then
            missing+=("$cmd")
        fi
    done
    if [ ${#missing[@]} -gt 0 ]; then
        local msg="Missing required tool(s): ${missing[*]}. Install with: sudo pacman -S ${missing[*]}"
        echo "Error: $msg" >&2
        if command -v notify-send &>/dev/null; then
            notify-send -u critical "Screenshot Error" "$msg"
        fi
        exit 1
    fi
}

# Define the directory where screenshots will be saved
SCREENSHOT_DIR="$HOME/Pictures/Screenshots"

# Create the directory if it doesn't exist
mkdir -p "$SCREENSHOT_DIR"

# Get the current date and time to use in the filename
FILENAME="$SCREENSHOT_DIR/$(date +'%Y-%m-%d_%H-%M-%S').png"

# Helper to process and notify on saved screenshot
process_screenshot() {
    local desc="$1"
    if [ -f "$FILENAME" ] && [ -s "$FILENAME" ]; then
        if command -v wl-copy &>/dev/null; then
            wl-copy -t image/png < "$FILENAME"
        fi
        notify-send -i "$FILENAME" "Screenshot taken" "$desc saved to $FILENAME and copied to clipboard."
    else
        notify-send -u critical "Screenshot Error" "Failed to capture screenshot."
        exit 1
    fi
}

# Function to take a screenshot of a selected region
screenshot_region() {
    check_deps slurp
    local geom
    geom="$(slurp)"
    # Exit cleanly if selection was cancelled (e.g. Esc pressed)
    [ -z "$geom" ] && exit 0

    grim -g "$geom" "$FILENAME"
    process_screenshot "Region"
}

# Function to take a screenshot of the active window
screenshot_window() {
    check_deps jq hyprctl
    local window_info geom
    window_info="$(hyprctl activewindow -j 2>/dev/null)"
    geom="$(echo "$window_info" | jq -r 'if .at and .size then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else empty end')"

    if [ -z "$geom" ]; then
        notify-send -u normal "Screenshot" "No active window found to capture."
        exit 1
    fi

    grim -g "$geom" "$FILENAME"
    process_screenshot "Active window"
}

# Function to take a full-screen screenshot
screenshot_fullscreen() {
    check_deps
    grim "$FILENAME"
    process_screenshot "Fullscreen"
}

# Main logic
case "$1" in
    --region)
        screenshot_region
        ;;
    --window)
        screenshot_window
        ;;
    --fullscreen)
        screenshot_fullscreen
        ;;
    *)
        echo "Usage: $0 {--region|--window|--fullscreen}"
        exit 1
        ;;
esac
