#!/bin/bash

# Parse optional cache-busting flag
CLEAN_CACHE=false
if [ "$1" = "--clean" ] || [ "$1" = "--refresh" ]; then
  CLEAN_CACHE=true
  shift
fi

URL="$1"

# Check if a URL argument is provided
if [ -z "$URL" ]; then
  echo "Usage: $0 [--clean|--refresh] <URL> [class]"
  echo "Example: $0 https://chat.openai.com"
  echo "Example (bust stale cache): $0 --clean https://mail.google.com"
  exit 1
fi

# Ensure protocol is present
if [[ ! "$URL" =~ ^https?:// ]]; then
  URL="https://$URL"
fi

# Extract hostname for window matching and cache targeting
if [[ "$URL" =~ ^https?://([^/:]+) ]]; then
  DOMAIN="${BASH_REMATCH[1]}"
fi

# 1. URL Normalization
# Bypass redirect chains (301/302) that cause blank app shells when Service Worker updates
case "$URL" in
  https://mail.google.com|https://mail.google.com/|https://mail.google.com/mail|https://mail.google.com/mail/)
    URL="https://mail.google.com/mail/u/0/#inbox"
    ;;
esac

# 2. Self-Healing Cache Flush (Optional: --clean or --refresh)
if [ "$CLEAN_CACHE" = true ] && [ -n "$DOMAIN" ]; then
  CACHE_BASE="$HOME/.config/google-chrome/Default/Service Worker/CacheStorage"
  if [ -d "$CACHE_BASE" ]; then
    for idx in "$CACHE_BASE"/*/index.txt; do
      if [ -f "$idx" ] && grep -q "$DOMAIN" "$idx" 2>/dev/null; then
        rm -rf "$(dirname "$idx")"
      fi
    done
  fi
fi

# 3. Focus-or-Launch (Single-Instance Window Management)
# If the app is already open, smoothly focus it instead of creating duplicates
if [ "$CLEAN_CACHE" = false ] && [ -n "$DOMAIN" ] && command -v hyprctl &>/dev/null; then
  WIN_ADDR=$(hyprctl clients -j 2>/dev/null | jq -r --arg dom "$DOMAIN" '
    .[] | select(.class | contains($dom)) | .address
  ' | head -n 1)

  if [ -n "$WIN_ADDR" ] && [ "$WIN_ADDR" != "null" ]; then
    hyprctl dispatch "hl.dsp.focus({ window = \"address:$WIN_ADDR\" })" >/dev/null 2>&1
    exit 0
  fi
fi

# 4. Launch in Google Chrome standalone app mode
google-chrome-stable --disable-features=Vulkan --ozone-platform-hint=auto --app="$URL" >/dev/null 2>&1 &
