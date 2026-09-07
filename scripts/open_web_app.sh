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

# Function to flush stale Service Worker cache for the target domain
flush_domain_cache() {
  if [ -n "$DOMAIN" ]; then
    local cache_base="$HOME/.config/google-chrome/Default/Service Worker/CacheStorage"
    if [ -d "$cache_base" ]; then
      for idx in "$cache_base"/*/index.txt; do
        if [ -f "$idx" ] && grep -q "$DOMAIN" "$idx" 2>/dev/null; then
          rm -rf "$(dirname "$idx")"
        fi
      done
    fi
  fi
}

# 2. Self-Healing Cache Flush (Explicit flag: --clean or --refresh)
if [ "$CLEAN_CACHE" = true ]; then
  flush_domain_cache
fi

# 3. Focus-or-Launch (Single-Instance Window Management with Stale Window Recovery)
# If the app is already open, focus it; if it is stuck on an unrendered splash screen, recover it.
if [ "$CLEAN_CACHE" = false ] && [ -n "$DOMAIN" ] && command -v hyprctl &>/dev/null; then
  WIN_INFO=$(hyprctl clients -j 2>/dev/null | jq -r --arg dom "$DOMAIN" '
    .[] | select(.class | contains($dom)) | "\(.address)\t\(.title)"
  ' | head -n 1)

  if [ -n "$WIN_INFO" ] && [ "$WIN_INFO" != "null" ]; then
    WIN_ADDR=$(echo "$WIN_INFO" | cut -f1)
    WIN_TITLE=$(echo "$WIN_INFO" | cut -f2-)

    # Detect stuck/frozen window (e.g. unrendered URL fallback "mail.google.com_/mail/u/0/" or empty title)
    if [[ -z "$WIN_TITLE" || "$WIN_TITLE" =~ ^${DOMAIN}(/|_|$) || "$WIN_TITLE" == "about:blank" ]]; then
      # Close the stuck window and flush stale service worker cache before relaunching
      hyprctl dispatch "hl.dsp.window.close({ window = \"address:$WIN_ADDR\" })" >/dev/null 2>&1
      sleep 0.3
      flush_domain_cache
    else
      # Window is healthy and loaded; bring it into focus
      hyprctl dispatch "hl.dsp.focus({ window = \"address:$WIN_ADDR\" })" >/dev/null 2>&1
      exit 0
    fi
  fi
fi

# 4. Launch in Google Chrome standalone app mode detached from caller shell
nohup google-chrome-stable --disable-features=Vulkan --ozone-platform-hint=auto --app="$URL" >/dev/null 2>&1 &
disown
