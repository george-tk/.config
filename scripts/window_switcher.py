#!/usr/bin/env python3
import json
import os
import subprocess
import sys

# Map domain substrings or exact window classes to (display_name, icon_name)
APP_OVERRIDES = {
    "mail.google.com": ("Gmail", "gmail"),
    "gemini.google.com": ("Gemini", "gemini"),
    "youtube.com": ("YouTube", "youtube"),
    "pocketcasts.com": ("Pocket Casts", "pocketcasts"),
    "google-chrome": ("Google Chrome", "google-chrome"),
    "kitty": ("Kitty", "kitty"),
    "neovim": ("Neovim", "nvim"),
}


def resolve_app(raw_class):
    for key, pair in APP_OVERRIDES.items():
        if raw_class == key or (raw_class.startswith("chrome-") and key in raw_class):
            return pair
    if raw_class.startswith("chrome-"):
        host = raw_class[len("chrome-"):].split("_")[0].removeprefix("www.")
        name = host.split(".")[0].capitalize() if host else raw_class
        return name, host.split(".")[0] if host else raw_class
    return raw_class.capitalize(), raw_class


def get_windows():
    try:
        result = subprocess.run(["hyprctl", "clients", "-j"], capture_output=True, text=True, check=True)
        clients = json.loads(result.stdout)
    except Exception as e:
        print(f"Error fetching Hyprland clients: {e}", file=sys.stderr)
        return []
    return [c for c in clients if c.get("mapped") and c.get("class") and c.get("title")]


def focus_window(address):
    try:
        cmd = f'hl.dsp.focus({{ window = "address:{address}" }})'
        subprocess.run(["hyprctl", "dispatch", cmd], stdout=subprocess.DEVNULL, check=True)
    except Exception as e:
        print(f"Error focusing window: {e}", file=sys.stderr)


def escape_pango(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def get_rofi_line(client):
    clean_class, icon = resolve_app(client["class"])
    padded = escape_pango(clean_class.ljust(15))
    title = escape_pango(client["title"])
    return f"<b>{padded}</b><span fgcolor='#45475a'>│</span>  {title}\0info\x1f{client['address']}\x1ficon\x1f{icon}"


def main():
    retv = os.environ.get("ROFI_RETV")
    if retv is not None:
        if retv == "0":
            print("\0markup-rows\x1ftrue")
            for client in get_windows():
                print(get_rofi_line(client))
        elif address := os.environ.get("ROFI_INFO"):
            focus_window(address)
        return

    windows = get_windows()
    if not windows:
        return
    rofi_cmd = ["rofi", "-dmenu", "-format", "i", "-markup-rows", "-show-icons", "-p", "  ", "-kb-cancel", "Escape,Super_L"]
    proc = subprocess.Popen(rofi_cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    stdout, _ = proc.communicate(input="\n".join(get_rofi_line(c) for c in windows))
    selection = stdout.strip()
    if selection.isdigit() and int(selection) < len(windows):
        focus_window(windows[int(selection)]["address"])


if __name__ == "__main__":
    main()
