# Arch Linux & Hyprland Desktop Maintenance & Package Audit Guide (`agent.md`)

This document serves as the single source of truth for auditing, updating, and maintaining all Arch Linux desktop packages, Hyprland Lua modules, Wayland utilities, and shell plugins in [`/home/georgek/.config`](file:///home/georgek/.config). Modeled after [`nvim/agent.md`](file:///home/georgek/.config/nvim/agent.md), future AI pairing sessions and maintainers should use this playbook to track locked package baselines, inspect upstream commits/releases since the lock, identify required dotfile code migrations before or after running `yay -Syu`, and evaluate new upstream features that fit our desktop architecture.

---

## 0. Git Commit & Push Policy (MANDATORY RULE)

> [!CAUTION]
> **Personal Dotfiles (`~/.config` & `~/.config/nvim`)**:
> **NEVER execute `git commit` or `git push`** unless the user specifically and explicitly asks you to after reviewing and being completely satisfied with the changes. Keep changes local and unstaged until an explicit user request is received.
>
> **System Upgrades (`pacman -Syu` / `yay -Syu`)**:
> Do NOT run destructive system-wide package upgrades without explicit user confirmation. Always run the non-root audit script in [Section 6](#6-future-maintenance-runbook-next-sessions) first, present required dotfile code adaptations, and apply config changes safely.

---

## 1. Locked Baseline Inventory & Upstream Status

The tables below lock all **104 desktop packages** provisioned by [`scripts/setup.sh`](file:///home/georgek/.config/scripts/setup.sh), **11 Hyprland ecosystem libraries & capture tools**, and **5 Zinit Zsh repositories** as of **November 2026**.
- **Locked Baseline Snapshot**: Reflects the exact installed system state after the **November 28, 2026** full `yay -Syu` + Zinit upgrade cycle (`Hyprland 0.57.2-2`, `11cbc6c`).
- **Future Audit Rule**: Any future session running an audit must compare the currently installed `pacman -Q` / Git commit state against the latest Arch official repositories (`core`, `extra`, `multilib`), AUR RPC, and upstream GitHub releases/commits introduced **after** the locked baseline recorded below.

### 1.1. Tier 1: Hyprland Compositor & Wayland Desktop Core

| Package | Upstream Repo | Source | Locked Baseline (Installed) | Latest Available (Nov 2026) | Active Config / Script | Audit Status & Impact |
|---|---|---|---|---|---|---|
| **hyprland** | `hyprwm/Hyprland` | `extra` | `0.57.2-2` (`11cbc6c`) | `0.57.2-2` (`v0.57.2`) | [`hypr/hyprland.lua`](file:///home/georgek/.config/hypr/hyprland.lua), [`hypr/conf/*.lua`](file:///home/georgek/.config/hypr/conf) | ✓ Upgraded & verified (`hyprctl configerrors` empty); `blur.variant`, `blur.proportional`, `warp_on_monitor_change`, pure-Lua clamshell active. |
| **xdg-desktop-portal-hyprland** | `hyprwm/xdg-desktop-portal-hyprland` | `extra` | `1.5.0-2` | `1.5.0-2` (`v1.5.0`) | [`hypr/conf/environments.lua`](file:///home/georgek/.config/hypr/conf/environments.lua) | ✓ Upgraded: per-workspace screen sharing & `hyprtoolkit` picker active. |
| **hyprpaper** | `hyprwm/hyprpaper` | `extra` | `0.8.5-5` | `0.8.5-5` (`v0.8.5`) | [`hypr/hyprpaper.conf`](file:///home/georgek/.config/hypr/hyprpaper.conf), [`scripts/rotate-wallpaper.sh`](file:///home/georgek/.config/scripts/rotate-wallpaper.sh) | ✓ Up to date. |
| **hyprlock** | `hyprwm/hyprlock` | `extra` | `0.9.7-4` | `0.9.7-4` (`v0.9.7`) | [`hypr/hyprlock.conf`](file:///home/georgek/.config/hypr/hyprlock.conf) | ✓ Up to date. |
| **hypridle** | `hyprwm/hypridle` | `extra` | `0.1.8-2` | `0.1.8-2` (`v0.1.8`) | [`hypr/hypridle.conf`](file:///home/georgek/.config/hypr/hypridle.conf) | ✓ Up to date; migrated to native Lua `hl.dsp.dpms`. |
| **aquamarine** | `hyprwm/aquamarine` | `extra` | `0.16.0-1` | `0.16.0-1` (`v0.16.0`) | Rendering backend | ✓ Up to date. |
| **hyprutils** | `hyprwm/hyprutils` | `extra` | `0.14.4-1` | `0.14.4-1` (`v0.14.4`) | Shared C++ library | ✓ Up to date. |
| **hyprgraphics** | `hyprwm/hyprgraphics` | `extra` | `0.7.0-1` | `0.7.0-1` (`v0.7.0`) | Image/resource library | ✓ Up to date. |
| **hyprlang** | `hyprwm/hyprlang` | `extra` | `0.6.8-5` | `0.6.8-5` (`v0.6.8`) | Used by `hyprlock` / `hyprpaper` | ✓ Up to date (Hyprland compositor uses Lua exclusively). |
| **hyprcursor** | `hyprwm/hyprcursor` | `extra` | `0.1.14-1` | `0.1.14-1` (`v0.1.14`) | [`hypr/conf/cursor.lua`](file:///home/georgek/.config/hypr/conf/cursor.lua) | ✓ Up to date. |
| **hyprwire** | `hyprwm/hyprwire` | `extra` | `0.3.1-3` | `0.3.1-3` | IPC wire protocol | ✓ Up to date. |
| **hyprtoolkit** | `hyprwm/hyprtoolkit` | `extra` | `0.7.0-1` | `0.7.0-1` (`v0.7.0`) | GUI toolkit (portal share picker) | ✓ Up to date. |
| **hyprland-guiutils** | `hyprwm/hyprland-guiutils` | `extra` | `0.2.2-7` | `0.2.2-7` | Dialogs / GUI helpers | ✓ Up to date. |
| **waybar** | `Alexays/Waybar` | `extra` | `0.16.0-3` | `0.16.0-3` (`0.16.0`) | [`waybar/config`](file:///home/georgek/.config/waybar/config), [`waybar/modules.json`](file:///home/georgek/.config/waybar/modules.json), [`waybar/style.css`](file:///home/georgek/.config/waybar/style.css) | ✓ Up to date (`0.16.0` pango tooltip fix `#4831`). |
| **rofi** | `davatorium/rofi` | `extra` | `2.1.1-1` | `2.1.1-1` (`2.1.1`) | [`rofi/config.rasi`](file:///home/georgek/.config/rofi/config.rasi), [`rofi/wifi-config.rasi`](file:///home/georgek/.config/rofi/wifi-config.rasi) | ✓ Up to date (`dmenu` row fix `#2352`); `setup.sh` updated to `rofi`. |
| **dunst** | `dunst-project/dunst` | `extra` | `1.13.2-3` | `1.13.2-3` (`v1.13.2`) | [`dunst/dunstrc`](file:///home/georgek/.config/dunst/dunstrc) | ✓ Up to date. |
| **sddm** | `sddm/sddm` | `extra` | `0.21.0-7` | `0.21.0-7` | [`sddm/sddm.conf`](file:///home/georgek/.config/sddm/sddm.conf), [`sddm/themes/catppuccin-mocha-blue`](file:///home/georgek/.config/sddm/themes/catppuccin-mocha-blue) | ✓ Up to date. |
| **wlogout** | `ArtsyMacaw/wlogout` | `AUR` | `1.2.2-0` | `1.2.2-0` (`1.2.2`) | [`wlogout/layout`](file:///home/georgek/.config/wlogout/layout), [`wlogout/style.css`](file:///home/georgek/.config/wlogout/style.css) | ✓ Up to date; logout migrated to `hl.dsp.exit()`. |
| **nwg-displays** | `nwg-piotr/nwg-displays` | `extra` | `0.5.0-1` | `0.5.0-1` (`v0.5.0`) | [`nwg-displays/config`](file:///home/georgek/.config/nwg-displays/config), [`hypr/monitors.lua`](file:///home/georgek/.config/hypr/monitors.lua), [`hypr/conf/monitor.lua`](file:///home/georgek/.config/hypr/conf/monitor.lua) | ✓ Up to date; native Lua monitor writing supported. |
| **grim** | `emersion/grim` | `extra` | `1.5.0-2` | `1.5.0-2` | [`scripts/screenshot.sh`](file:///home/georgek/.config/scripts/screenshot.sh) | ✓ Up to date; added to [`scripts/setup.sh`](file:///home/georgek/.config/scripts/setup.sh). |
| **slurp** | `emersion/slurp` | `extra` | `1.5.0-2` | `1.5.0-2` | [`scripts/screenshot.sh`](file:///home/georgek/.config/scripts/screenshot.sh) | ✓ Up to date; added to [`scripts/setup.sh`](file:///home/georgek/.config/scripts/setup.sh). |
| **qt5-wayland** | Qt Project | `extra` | `5.15.19+kde+r55-1` | `5.15.19+kde+r55-1` | [`hypr/conf/environments.lua`](file:///home/georgek/.config/hypr/conf/environments.lua) | ✓ Up to date. |
| **qt6-wayland** | Qt Project | `extra` | `6.12.1-1` | `6.12.1-1` | [`hypr/conf/environments.lua`](file:///home/georgek/.config/hypr/conf/environments.lua) | ✓ Up to date (`Qt 6.12.1`). |

---

### 1.2. Tier 2: Terminal, Shell & CLI Toolchain

| Package | Upstream Repo | Source | Locked Baseline (Installed) | Latest Available (Nov 2026) | Active Config / Script | Audit Status & Impact |
|---|---|---|---|---|---|---|
| **kitty** | `kovidgoyal/kitty` | `extra` | `0.51.1-1` | `0.51.1-1` (`v0.51.1`) | [`kitty/kitty.conf`](file:///home/georgek/.config/kitty/kitty.conf) | ✓ Up to date. |
| **zsh** | Zsh Project | `extra` | `5.9.2-1` | `5.9.2-1` | [`zsh/zshrc`](file:///home/georgek/.config/zsh/zshrc) | ✓ Up to date. |
| **zoxide** | `ajeetdsouza/zoxide` | `extra` | `0.10.0-1` | `0.10.0-1` | [`zsh/zshrc`](file:///home/georgek/.config/zsh/zshrc#L80) | ✓ Up to date. |
| **oh-my-posh** | `JanDeDobbeleer/oh-my-posh` | `AUR` | `33.4.0-1` | `33.4.0-1` (`v33.4.0`) | [`zsh/zen.toml`](file:///home/georgek/.config/zsh/zen.toml), [`zsh/zshrc`](file:///home/georgek/.config/zsh/zshrc#L45) | ✓ Up to date (`zen.toml` v2 schema compatible). |
| **fastfetch** | `fastfetch-cli/fastfetch` | `extra` | `2.71.0-1` | `2.71.0-1` (`2.71.0`) | CLI system info | ✓ Up to date. |
| **neovim** | `neovim/neovim` | `extra` | `0.12.6-1` | `0.12.6-1` (`v0.12.6`) | [`nvim/agent.md`](file:///home/georgek/.config/nvim/agent.md) | ✓ Up to date; plugin lock tracked in [`nvim/agent.md`](file:///home/georgek/.config/nvim/agent.md). |
| **vim** | `vim/vim` | `extra` | `9.2.1178-1` | `9.2.1178-1` | Fallback editor | ✓ Up to date. |
| **ripgrep** | `BurntSushi/ripgrep` | `extra` | `16.0.0-1` | `16.0.0-1` | Search backend | ✓ Up to date (`16.0.0`). |
| **fd** | `sharkdp/fd` | `extra` | `10.5.2-1` | `10.5.2-1` | [`rofi/files.sh`](file:///home/georgek/.config/rofi/files.sh) | ✓ Up to date. |
| **fzf** | `junegunn/fzf` | `extra` | `0.75.0-1` | `0.75.0-1` (`v0.75.0`) | [`zsh/zshrc`](file:///home/georgek/.config/zsh/zshrc#L79) | ✓ Up to date. |
| **tree-sitter-cli** | `tree-sitter/tree-sitter` | `extra` | `0.26.9-1` | `0.26.9-1` | Neovim parser compiler | ✓ Up to date. |
| **less** | GNU Less | `core` | `1:710-1` | `1:710-1` | Pager | ✓ Up to date. |
| **lsof** | `lsof-org/lsof` | `extra` | `4.99.7-1` | `4.99.7-1` | Port/process inspection | ✓ Up to date. |
| **imagemagick** | `ImageMagick/ImageMagick` | `extra` | `7.1.2.36-2` | `7.1.2.36-2` | Kitty `icat` & image processing | ✓ Up to date. |

#### Zinit Zsh Plugin Lock (`~/.local/share/zinit`)

| Zsh Plugin / Manager | Repository Slug | Locked Commit | Commit Date | Latest `origin/HEAD` | Behind | Audit Status (Nov 2026) |
|---|---|---|---|---|---|---|
| **zinit** | `zdharma-continuum/zinit` | `d7b10fca` | 2026-11-28 | `d7b10fca` | 0 commits | ✓ Up to date. |
| **zsh-syntax-highlighting** | `zsh-users/zsh-syntax-highlighting` | `e6683f2` | 2026-11-28 | `e6683f2` | 0 commits | ✓ Up to date. |
| **zsh-completions** | `zsh-users/zsh-completions` | `989b232` | 2026-11-28 | `989b232` | 0 commits | ✓ Up to date. |
| **zsh-autosuggestions** | `zsh-users/zsh-autosuggestions` | `85919cd` | 2025-06-24 | `85919cd` | 0 commits | ✓ Up to date. |
| **fzf-tab** | `Aloxaf/fzf-tab` | `24105b1` | 2026-06-04 | `24105b1` | 0 commits | ✓ Up to date. |

---

### 1.3. Tier 3: Desktop Apps, File Management, Audio & Clipboard

| Package | Source | Locked Baseline (Installed) | Latest Available (Nov 2026) | Active Config / Script | Audit Status |
|---|---|---|---|---|---|
| **google-chrome** | `AUR` | `158.0.8127.88-1` | `158.0.8127.88-1` | [`chrome-flags.conf`](file:///home/georgek/.config/chrome-flags.conf), [`scripts/open_web_app.sh`](file:///home/georgek/.config/scripts/open_web_app.sh) | ✓ Up to date. |
| **thunar** | `extra` | `4.20.10-1` | `4.20.10-1` | [`Thunar/uca.xml`](file:///home/georgek/.config/Thunar/uca.xml), [`xfce4/xfconf/xfce-perchannel-xml/thunar.xml`](file:///home/georgek/.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml) | ✓ Up to date. |
| **thunar-volman** | `extra` | `4.20.0-2` | `4.20.0-2` | Removable media | ✓ Up to date. |
| **thunar-archive-plugin** | `extra` | `0.6.0-1` | `0.6.0-1` | Archive context menu | ✓ Up to date. |
| **thunar-media-tags-plugin** | `extra` | `0.6.0-1` | `0.6.0-1` | Media tags | ✓ Up to date. |
| **gvfs** / **gvfs-mtp** | `extra` | `1.62.0-3` | `1.62.0-3` | Trash/MTP mounts | ✓ Up to date. |
| **udisks2** | `extra` | `2.12.0-1` | `2.12.0-1` | Disk automount | ✓ Up to date. |
| **file-roller** | `extra` | `44.8-1` | `44.8-1` | Archive GUI | ✓ Up to date. |
| **7zip** | `extra` | `26.06-1` | `26.06-1` | Archive backend | ✓ Up to date (`setup.sh` updated to `7zip`). |
| **unrar** | `extra` | `1:7.3.2-1` | `1:7.3.2-1` | RAR extraction | ✓ Up to date. |
| **tumbler** | `extra` | `4.20.2-2` | `4.20.2-2` | Thunar thumbnails | ✓ Up to date. |
| **ffmpegthumbnailer** | `extra` | `2.3.1-1` | `2.3.1-1` | Video thumbnails | ✓ Up to date. |
| **poppler-glib** | `extra` | `26.11.0-1` | `26.11.0-1` | PDF thumbnails | ✓ Up to date. |
| **webp-pixbuf-loader** | `extra` | `0.2.7-2` | `0.2.7-2` | WebP thumbnails | ✓ Up to date. |
| **libgsf** | `extra` | `1.14.61-1` | `1.14.61-1` | Office thumbnails | ✓ Up to date. |
| **dosfstools** / **exfatprogs** | `core`/`extra` | `4.2-5` / `1.4.5-1` | `4.2-5` / `1.4.5-1` | FAT/exFAT tools | ✓ Up to date. |
| **ntfs-3g** | `extra` | `2026.9.28-1` | `2026.9.28-1` | NTFS read/write | ✓ Up to date. |
| **pipewire** / **lib32-pipewire** | `extra`/`multilib` | `1:1.6.12-1` | `1:1.6.12-1` | Audio server | ✓ Up to date. |
| **wireplumber** | `extra` | `0.5.19-1` | `0.5.19-1` | [`hypr/conf/binds.lua`](file:///home/georgek/.config/hypr/conf/binds.lua#L194), [`scripts/audio-peek.sh`](file:///home/georgek/.config/scripts/audio-peek.sh) | ✓ Up to date. |
| **pavucontrol** | `extra` | `1:6.2-2` | `1:6.2-2` | [`pavucontrol.ini`](file:///home/georgek/.config/pavucontrol.ini) | ✓ Up to date. |
| **wl-clipboard** | `extra` | `1:2.3.0-1` | `1:2.3.0-1` | [`hypr/conf/autostart.lua`](file:///home/georgek/.config/hypr/conf/autostart.lua) | ✓ Up to date. |
| **cliphist** | `extra` | `1:0.7.0-2` | `1:0.7.0-2` | [`scripts/cliphist-menu.sh`](file:///home/georgek/.config/scripts/cliphist-menu.sh) | ✓ Up to date. |
| **wtype** | `extra` | `0.4-2` | `0.4-2` | [`scripts/cliphist-menu.sh`](file:///home/georgek/.config/scripts/cliphist-menu.sh#L38), [`scripts/keybindings.sh`](file:///home/georgek/.config/scripts/keybindings.sh#L121) | ✓ Up to date. |
| **playerctl** | `extra` | `2.4.1-5` | `2.4.1-5` | [`scripts/go_to_media_player.py`](file:///home/georgek/.config/scripts/go_to_media_player.py) | ✓ Up to date. |
| **network-manager-applet** | `extra` | `1.36.0-2` | `1.36.0-2` | [`waybar/modules.json`](file:///home/georgek/.config/waybar/modules.json#L125) (`nm-connection-editor`) | ✓ Up to date. |

---

### 1.4. Tier 4: Gaming, Graphics Drivers & System Services

| Package | Source | Locked Baseline (Installed) | Latest Available (Nov 2026) | Active Config / Script | Audit Status |
|---|---|---|---|---|---|
| **linux** | `core` | `7.3.6.arch1-1` | `7.3.6.arch1-1` | Kernel | ✓ Up to date. |
| **systemd** | `core` | `262.2-1` | `262.2-1` | Init & `logind` clamshell | ✓ Up to date. |
| **mesa** / **lib32-mesa** | `extra`/`multilib` | `1:26.3.1-3` | `1:26.3.1-3` | OpenGL / EGL | ✓ Up to date. |
| **vulkan-intel** / **lib32-vulkan-intel** | `extra`/`multilib` | `1:26.3.1-3` | `1:26.3.1-3` | Intel Iris Xe ANV driver | ✓ Up to date. |
| **vulkan-icd-loader** / **lib32** / **tools** | `extra`/`multilib` | `1.4.363.0-1` | `1.4.363.0-1` | Vulkan loader | ✓ Up to date. |
| **intel-media-driver** | `extra` | `26.3.5-1` | `26.3.5-1` | VA-API hardware video | ✓ Up to date. |
| **steam** | `multilib` | `1.0.0.87-3` | `1.0.0.87-3` | [`hypr/conf/windowrules.lua`](file:///home/georgek/.config/hypr/conf/windowrules.lua#L12-L23) | ✓ Up to date. |
| **gamescope** | `extra` | `3.17.0-1` | `3.17.0-1` | FSR upscaling micro-compositor | ✓ Up to date. |
| **proton-ge-custom-bin** | `AUR` | `1:GE_Proton11_14-1` | `1:GE_Proton11_14-1` | Steam compatibility runner | ✓ Up to date. |
| **gamemode** / **lib32-gamemode** | `extra`/`multilib` | `1.8.2-3` / `1.8.2-1` | `1.8.2-3` / `1.8.2-1` | CPU governor daemon | ✓ Up to date. |
| **mangohud** / **lib32-mangohud** | `extra`/`multilib` | `0.8.4-1` | `0.8.4-1` | FPS overlay | ✓ Up to date. |
| **protontricks** / **joyutils** | `extra` | `1.14.1-1` / `1.8.1-4` | `1.14.1-1` / `1.8.1-4` | Wine/controller utils | ✓ Up to date. |
| **openal** / **lib32-libpulse** | `extra`/`multilib` | `1.25.2-2` / `17.0+r98` | `1.25.2-2` / `17.0+r98` | Game audio | ✓ Up to date. |
| **ttf-liberation** / **wqy-zenhei** | `extra` | `2.1.5-2` / `0.9.45-10` | `2.1.5-2` / `0.9.45-10` | Steam fonts | ✓ Up to date. |

---

### 1.5. Tier 5: Development, Fonts, Themes & Core System Utilities

| Package | Source | Locked Baseline (Installed) | Latest Available (Nov 2026) | Active Config / Script | Audit Status |
|---|---|---|---|---|---|
| **visual-studio-code-bin** | `AUR` | `1.148.0-1` | `1.148.0-1` | [`Code/User/settings.json`](file:///home/georgek/.config/Code/User/settings.json) | ✓ Up to date. |
| **nodejs** / **npm** | `extra` | `26.13.1-2` / `12.2.3-1` | `26.13.1-2` / `12.2.3-1` | [`scripts/setup.sh`](file:///home/georgek/.config/scripts/setup.sh#L222) | ✓ Up to date. |
| **docker** / **compose** / **buildx** | `extra` | `1:29.10.1-1` / `5.8.1-1` / `0.39.1-1` | `1:29.10.1-1` / `5.8.1-1` / `0.39.1-1` | Container stack | ✓ Up to date. |
| **postgresql** | `extra` | `18.7-1` | `18.7-1` | Local DB server | ✓ Up to date. |
| **woff2-font-awesome** | `extra` | `7.3.1-1` | `7.3.1-1` | [`waybar/style.css`](file:///home/georgek/.config/waybar/style.css#L45) | ✓ Up to date (`setup.sh` updated). |
| **ttf-jetbrains-mono-nerd** | `extra` | `3.5.1-2` | `3.5.1-2` | System-wide Nerd Font | ✓ Up to date. |
| **catppuccin-gtk-theme-mocha** | `AUR` | `1.0.3-1` | `1.0.3-1` | [`gtk-3.0/settings.ini`](file:///home/georgek/.config/gtk-3.0/settings.ini), [`gtk-4.0/settings.ini`](file:///home/georgek/.config/gtk-4.0/settings.ini) | ✓ Up to date. |
| **catppuccin-cursors-mocha** | `AUR` | `2.0.0-1` | `2.0.0-1` | [`hypr/conf/cursor.lua`](file:///home/georgek/.config/hypr/conf/cursor.lua) | ✓ Up to date. |
| **papirus-icon-theme** | `extra` | `20260801-1` | `20260801-1` | [`rofi/config.rasi`](file:///home/georgek/.config/rofi/config.rasi#L40) | ✓ Up to date. |
| **qt5-quickcontrols** / **2** / **graphicaleffects** / **svg** | `extra` | `5.15.19` | `5.15.19` | [`sddm/themes/catppuccin-mocha-blue`](file:///home/georgek/.config/sddm/themes/catppuccin-mocha-blue) | ✓ Up to date. |
| **yay** | `AUR` | `13.1.0-1` | `13.1.0-1` | AUR helper | ✓ Up to date. |
| **git** / **curl** / **flatpak** / **networkmanager** | `core`/`extra` | `2.56.1-1` / `8.23.0-2` / `1:1.18.6-1` / `1.58.1-3` | `2.56.1-1` / `8.23.0-2` / `1:1.18.6-1` / `1.58.1-3` | Base system | ✓ Up to date. |
| **wget** / **unzip** / **gum** / **jq** / **cronie** / **brightnessctl** / **bluez** / **bluez-utils** / **blueman** / **kernel-modules-hook** | `extra` | Locked | Unchanged | Base system & Bluetooth | ✓ All up to date. |

---

## 2. Desktop Architecture & IPC Data Flow Map

```mermaid
flowchart TD
    subgraph Login & Session Bootstrap
        SDDM["SDDM (0.21.0)<br/>catppuccin-mocha-blue QML"]
        WALL_SYNC["/var/lib/sddm-wallpaper.jpg"]
        HYPR_LUA["Hyprland (v0.57.2)<br/>hypr/hyprland.lua (Pure Lua Engine)"]
        SDDM -->|starts| HYPR_LUA
    end

    subgraph Hyprland Lua Modules (hypr/conf/*.lua)
        LAYOUT["layouts.lua<br/>Custom 'lua:spiral' Tiler"]
        WS_ENGINE["workspaces.lua<br/>Dynamic Compaction & NF-MD Icon Renaming"]
        BINDS["binds.lua<br/>Keybinds & Clamshell Lid Switch"]
        MON_LUA["monitor.lua + monitors.lua<br/>nwg-displays Integration"]
        RULES["windowrules.lua<br/>Steam, nmtui & Frosted Layer Blur"]
    end

    subgraph IPC Bridge & Status Bar
        BRIDGE["scripts/hypr-socket-bridge.py<br/>(.socket.sock -> .socket_real.sock)"]
        WAYBAR["Waybar (0.16.0)<br/>Left: Workspaces | Center: Clock | Right: Pill"]
        PEEK["audio-peek.sh (RTMIN+9)<br/>battery-peek.sh (RTMIN+8)"]
    end

    subgraph Rofi Menus & Desktop Daemons
        ROFI_LAUNCH["toggle-launcher.sh<br/>rofi -show combi (win,drun,files)"]
        ROFI_WIN["window_switcher.py<br/>hyprctl clients -j -> hl.dsp.focus"]
        ROFI_KEYS["keybindings.sh<br/>hyprctl binds -> Lua Registry Eval"]
        ROFI_CLIP["cliphist-menu.sh<br/>cliphist + wl-copy + wtype"]
        ROFI_WIFI["rofi/wifi-menu.sh<br/>nmcli wrapper"]
        HYPRPAPER["hyprpaper (0.8.5) + rotate-wallpaper.sh<br/>15m Cronie Job"]
        HYPRIDLE["hypridle (0.1.8) + hyprlock (0.9.7)<br/>250s Lock | 300s DPMS | 600s Suspend"]
    end

    HYPR_LUA --> LAYOUT & WS_ENGINE & BINDS & MON_LUA & RULES
    WS_ENGINE -->|workspace.rename| WAYBAR
    WAYBAR -->|legacy 'dispatch workspace'| BRIDGE
    HYPRIDLE -->|legacy 'dispatch dpms'| BRIDGE
    BRIDGE -->|'eval switch_workspace()' / 'hl.dsp.dpms'| HYPR_LUA
    HYPRPAPER -->|syncs active wallpaper| WALL_SYNC
    BINDS --> PEEK --> WAYBAR
    BINDS --> ROFI_LAUNCH & ROFI_WIN & ROFI_KEYS & ROFI_CLIP & ROFI_WIFI
```

---

## 3. Code Changes Required to Accommodate Upstream Updates

### 3.1. CRITICAL: Fix `scripts/keybindings.sh` for Hyprland `v0.57.0` (PR `#15722`)

- **Upstream Change**:
  In Hyprland `0.56.2`, all keybinds registered via `hl.bind(...)` in Lua had their `.metadata.handler` hardcoded to `"__lua"` and `.metadata.argument` set to the integer Lua registry ID (`LUA_REF->id()`).
  In **Hyprland `0.57.0`**, [PR #15722](https://github.com/hyprwm/Hyprland/pull/15722) (`config/lua: display dispatcher names in binds list and when stringifying`) changed `hlBind()` in `src/config/lua/bindings/LuaBindingsToplevel.cpp` to store `luaL_tolstring(L, 2, nullptr)` in `.metadata.handler`:
  - Built-in dispatchers (`hl.dsp.exec_cmd(...)`, `hl.dsp.window.close()`, etc.) now report `dispatcher: HL.Dispatcher(exec_cmd)` or `dispatcher: HL.Dispatcher(close)`.
  - Custom Lua closures (`ws.smart_switch(i)`, `SUPER + Q` close+compact callback) now report `dispatcher: function: 0x7f...`.
  - `.metadata.argument` (`arg:`) remains the integer Lua registry ID (e.g., `arg: 23`).
- **Why Our Current Code Breaks**:
  1. In [`scripts/keybindings.sh`](file:///home/georgek/.config/scripts/keybindings.sh#L23-L24), the `awk` parser reads `if ($i == "dispatcher:") { dispatcher = $(i+1) }`, which truncates `"function: 0x7f..."` to `"function:"` and sets `dispatcher` to `"HL.Dispatcher(exec_cmd)"` instead of `"__lua"`.
  2. In [`scripts/keybindings.sh`](file:///home/georgek/.config/scripts/keybindings.sh#L113-L119):
     ```bash
     if [ "$dispatcher" = "__lua" ] && [ -n "$arg" ]; then
         # Execute the Lua bind callback directly using hyprctl eval (synchronously)
         hyprctl eval "debug.getregistry()[$arg]()" &>/dev/null
     elif [ -n "$dispatcher" ] && [ "$dispatcher" != "none" ]; then
         # Execute the dispatcher directly via hyprctl dispatch (synchronously)
         hyprctl dispatch "$dispatcher" "$arg" &>/dev/null
     ```
     On Hyprland `0.57.0`, `[ "$dispatcher" = "__lua" ]` is **always false**, so selecting any shortcut from the `Super + K` menu executes `hyprctl dispatch "HL.Dispatcher(exec_cmd)" "23"`, which fails silently and does nothing.
- **Required Code Change in [`scripts/keybindings.sh`](file:///home/georgek/.config/scripts/keybindings.sh#L113-L119)**:
  Match both legacy `__lua` (0.56.x) and modern `HL.Dispatcher*` / `function*` (0.57.0+) when `$arg` is a numeric Lua registry reference:
  ```bash
  if [[ "$dispatcher" == "__lua" || "$dispatcher" == HL.Dispatcher* || "$dispatcher" == function* ]] && [[ "$arg" =~ ^[0-9]+$ ]]; then
      # Execute the Lua bind callback directly using hyprctl eval (compatible with Hyprland 0.56 and 0.57+)
      hyprctl eval "debug.getregistry()[$arg]()" &>/dev/null
  elif [ -n "$dispatcher" ] && [ "$dispatcher" != "none" ]; then
      hyprctl dispatch "$dispatcher" "$arg" &>/dev/null
  ```

---

### 3.2. Hyprland `v0.57.0` Legacy Config Removal & IPC Workspace Schema (`#15539`, `#16269`, `#16221`)

1. **Complete Removal of Legacy `.conf` Config Parser (`#15539`)**:
   - Hyprland `0.57.0` deleted `src/config/legacy/ConfigManager.cpp` and `DispatcherTranslator.cpp` (~3,200 lines). Hyprland now boots exclusively via `Lua::CConfigManager` (`hyprland.lua`).
   - **Impact on [`hypr/`](file:///home/georgek/.config/hypr)**:
     - [`hypr/hyprland.lua`](file:///home/georgek/.config/hypr/hyprland.lua) is already 100% pure Lua.
     - Keep [`hypr/mocha.conf`](file:///home/georgek/.config/hypr/mocha.conf) because [`hypr/hyprlock.conf`](file:///home/georgek/.config/hypr/hyprlock.conf#L1) sources it (`hyprlock` still uses `hyprlang`).
     - [`hypr/monitors.conf`](file:///home/georgek/.config/hypr/monitors.conf) and [`hypr/workspaces.conf`](file:///home/georgek/.config/hypr/workspaces.conf) are written by `nwg-displays` alongside [`hypr/monitors.lua`](file:///home/georgek/.config/hypr/monitors.lua) (which [`hypr/conf/monitor.lua`](file:///home/georgek/.config/hypr/conf/monitor.lua#L7) loads first via `pcall(require, "monitors")`).
   - **Impact on [`hypr/hypridle.conf`](file:///home/georgek/.config/hypr/hypridle.conf)**:
     - `hypridle.conf` runs `hyprctl dispatch dpms off` and `hyprctl dispatch dpms on`. Because legacy dispatch strings are not natively parsed by Hyprland's Lua config manager, [`scripts/hypr-socket-bridge.py`](file:///home/georgek/.config/scripts/hypr-socket-bridge.py#L54-L56) intercepts `dispatch dpms <arg>` and translates it to `eval hl.dispatch(hl.dsp.dpms({ action = "<arg>" }))`.
     - **Recommended Hardening**: Update [`hypr/hypridle.conf`](file:///home/georgek/.config/hypr/hypridle.conf#L4-L18) to invoke the native Lua dispatcher directly (`hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'` and `hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'`) so DPMS wake/sleep works even if `hypr-socket-bridge.py` is not running.

2. **Workspace Object & IPC Cleanups (`#16269`, `#16221`, `#16319`)**:
   - In Lua (`HL.Workspace`), `ws.config_name` was renamed to `ws.addressable_name`, and `ws.id` now returns `nil` for named or special workspaces (returning an integer only for numbered workspaces).
   - Our [`hypr/conf/workspaces.lua`](file:///home/georgek/.config/hypr/conf/workspaces.lua) already guards `ws.id` checks (`if w.workspace and w.workspace.id and w.workspace.id > 0`) and only uses numbered workspaces `1..20` with display names set via `hl.dsp.workspace.rename({ workspace = ws.id, name = unique_name })`, which sets `displayName` without altering the numbered `id`.
   - `hl.on("workspace.created", ...)` in `0.57.0` now fires **after** workspace setup is complete (`createdLate`), while `workspace.created_early` fires before setup (`#16221`). This makes `update_workspace_icons()` in [`hypr/conf/workspaces.lua`](file:///home/georgek/.config/hypr/conf/workspaces.lua#L394-L396) even more reliable on workspace creation.

3. **Window Focus History Field in Lua (`HL.Window`)**:
   - In [`hypr/conf/workspaces.lua`](file:///home/georgek/.config/hypr/conf/workspaces.lua#L70):
     `local w_hist = w.focus_history_id or w.focusHistoryID or 9999`
   - Note that `HL.Window` in `hl.meta.lua` (`0.56.2` and `0.57.0`) does not expose `focus_history_id` on the Lua `HL.Window` userdata (only `hyprctl clients -j` exposes `focusHistoryID`), so `w_hist` falls back to `9999` for inactive windows and `-1` for `active_win`. If you want the last-focused window on unfocused multi-window workspaces to retain its icon when switching monitors, `ws.last_window` (`HL.Workspace.last_window`, exposed natively on `HL.Workspace`) can be checked directly in `update_workspace_icons()`!

---

### 3.3. Package & Script Hygiene Fixes Found During Audit

1. **Update Replaced Package Names & Missing Screenshot Dependencies in [`scripts/setup.sh`](file:///home/georgek/.config/scripts/setup.sh)**:
   - `"rofi-wayland"` (line 49) was merged into official `"rofi"` (`2.0.0-1`) in Arch `extra`.
   - `"p7zip"` (line 85) was replaced by `"7zip"` (`26.05-1`) in Arch `extra`.
   - `"ttf-font-awesome"` (line 114) is provided by `"woff2-font-awesome"` / `"otf-font-awesome"` in Arch `extra`.
   - `"grim"` and `"slurp"` are required by [`scripts/screenshot.sh`](file:///home/georgek/.config/scripts/screenshot.sh#L6) (`Super + S` / `Super + Shift + S` / `Super + Alt + S`) and are installed on the machine (`1.5.0-2`), but are missing from the `PACKAGES` array in [`scripts/setup.sh`](file:///home/georgek/.config/scripts/setup.sh#L45-L59).
   - In [`hypr/conf/binds.lua`](file:///home/georgek/.config/hypr/conf/binds.lua#L207), `XF86Refresh` calls `xdotool key F5`, which is an X11 tool and not installed (`wtype -k F5` should be used on Wayland since `wtype` is installed).

2. **Fix Clean Logout Action in [`wlogout/layout`](file:///home/georgek/.config/wlogout/layout#L21)**:
   - Currently, the `Exit` button runs `"action" : "killall -9 Hyprland"`, which sends `SIGKILL` (`-9`), preventing Hyprland from running `hyprland.shutdown` hooks, cleaning up Wayland sockets, or gracefully closing XWayland/client apps.
   - Replace with `"action" : "hyprctl dispatch 'hl.dsp.exit()'"` (which cleanly invokes Hyprland's Lua exit dispatcher).

3. **Fix Terminal Emulator & Legacy Paths in [`waybar/modules.json`](file:///home/georgek/.config/waybar/modules.json)**:
   - Lines 75, 81, 88 (`cpu`, `memory`, `disk` modules) still specify `"on-click": "alacritty -e htop"`, whereas this system uses `kitty` (`"kitty --class htop -e htop"` or `"kitty"`).
   - Line 35 (`custom/appmenu`) references `"~/.config/ml4w/scripts/keybindings.sh"` instead of `"~/.config/scripts/keybindings.sh"`.

4. **Clean Up Duplicate `PATH` Entry in [`zsh/zshrc`](file:///home/georgek/.config/zsh/zshrc#L84-L88)**:
   - Lines 85 and 88 duplicate the OpenCode `PATH` export, with line 88 hardcoding `/home/georgek/.opencode/bin`:
     ```zsh
     # opencode
     export PATH="$HOME/.opencode/bin:$PATH"

     # opencode
     export PATH=/home/georgek/.opencode/bin:$PATH
     ```
   - Remove the hardcoded duplicate on lines 87–88.

5. **Remove Orphaned Bytecode File & Outdated Daemon References in [`README.md`](file:///home/georgek/.config/README.md)**:
   - `scripts/__pycache__/workspace_names.cpython-314.pyc` is still tracked in Git even though `workspace_names.py` was retired in favor of [`hypr/conf/workspaces.lua`](file:///home/georgek/.config/hypr/conf/workspaces.lua).
   - [`README.md`](file:///home/georgek/.config/README.md#L210-L304) still instructs users to edit and restart `scripts/workspace_names.py` instead of [`hypr/conf/workspaces.lua`](file:///home/georgek/.config/hypr/conf/workspaces.lua).

---

## 4. New Upstream Features Recommended for Your Setup

Based on your current dual-monitor (`eDP-1` 1080p + `DP-1` 4K), Catppuccin Mocha, frosted-glass, pure-Lua Hyprland architecture, the following new features from **Hyprland `0.57.0`**, **xdg-desktop-portal-hyprland `1.5.0`**, and **hyprlock `0.9.7`** are strong candidates:

### 4.1. Swappable Shader Blur Variants (`decoration.blur.variant` — Hyprland `0.57.0` `#15661`)
- **What it is**: Hyprland `0.57.0` added 11 GPU shader blur variants on top of the default `kawase` blur (`0`):
  - `frost` (`1` — frosted ice crystal refraction)
  - `ripple` (`2` — interactive click ripples on blurred surfaces)
  - `Acrylic` (`8` — Microsoft Fluent-style optical refraction with configurable `bulb`, `clarity`, `refraction`, `aberration`, and `tint`)
  - `haze` (`10` — subtle pearlescent sheen)
  - `prism`, `fluid_jar`, `aurora`, `heat_shimmer`, `drops`, `water`
- **Why it fits your setup**: You already use frosted glass layer rules (`blur = true`) for `rofi` and `wlogout` in [`hypr/conf/windowrules.lua`](file:///home/georgek/.config/hypr/conf/windowrules.lua#L28-L38) and `0.7` background opacity in [`kitty/kitty.conf`](file:///home/georgek/.config/kitty/kitty.conf#L26) with `passes = 1` in [`hypr/conf/decoration.lua`](file:///home/georgek/.config/hypr/conf/decoration.lua#L9-L14). Static variants like `frost` or `acrylic` (with Catppuccin Mocha `#1e1e2e` tint) upgrade your terminal and Rofi backdrop without animated GPU overhead.

### 4.2. Proportional Opacity Blur (`decoration.blur.proportional` — Hyprland `0.57.0` `#16643`)
- **What it is**: Scales blur alpha proportionally to the surface's pixel opacity (`decoration = { blur = { proportional = true } }`), so semi-transparent elements fade their blur smoothly during `fadeIn`/`fadeOut` animations instead of snapping blur on/off at 0% opacity.
- **Why it fits your setup**: Eliminates the abrupt blur pop-in when opening/closing Kitty (`0.7` opacity) and Rofi menus.

### 4.3. Interactive Window Wobble Physics (`decoration.wobble` — Hyprland `0.57.0` `#14920`, `#15735`)
- **What it is**: Spring-physics mesh deformation (`decoration = { wobble = { enabled = true, stiffness = 200, damping = 12, intensity = 0.2 } }`) when dragging or resizing windows, plus a `no_wobble = true` window rule for games (`steam_app_*`).
- **Why it fits your setup**: Pairs naturally with `resize_on_border = true` in [`hypr/conf/general.lua`](file:///home/georgek/.config/hypr/conf/general.lua#L16) while keeping Steam games exempt via your existing `steam_app_*` rule in [`hypr/conf/windowrules.lua`](file:///home/georgek/.config/hypr/conf/windowrules.lua#L18-L23).

### 4.4. Per-Window Border Color Rules (`active_border` / `inactive_border` — Hyprland `0.57.0` `#15581`)
- **What it is**: `hl.window_rule()` now accepts `active_border` and `inactive_border` color overrides per application!
- **Why it fits your setup**: Your global active border in [`hypr/conf/general.lua`](file:///home/georgek/.config/hypr/conf/general.lua#L10) is subtle (`colors.surface0` `#313244`). With `#15581`, you can give specific windows (e.g. Picture-in-Picture, pinned windows, or AI/PWA windows like Gemini) a distinct Catppuccin accent border (`colors.lavender` or `colors.mauve`) without changing the global minimalist border.

### 4.5. Cursor Warp on Monitor Change (`cursor.warp_on_monitor_change` — Hyprland `0.57.0` `#15844`)
- **What it is**: Automatically moves the mouse cursor to the last-focused window on the target monitor when switching monitors or workspaces across displays.
- **Why it fits your setup**: You run a dual-monitor setup (`eDP-1` laptop screen + `DP-1` 4K external monitor) with `follow_mouse = 1` in [`hypr/conf/input.lua`](file:///home/georgek/.config/hypr/conf/input.lua#L11) and `Super + D` (`ws.smart_focus_monitor("+1")`) in [`hypr/conf/binds.lua`](file:///home/georgek/.config/hypr/conf/binds.lua#L93). Enabling `cursor = { warp_on_monitor_change = 1 }` ensures the cursor never stays stranded on the previous monitor when you jump between `eDP-1` and `DP-1` via keyboard.

### 4.6. Native Monitor Hardware & Mode Inspection in Lua (`HL.Monitor.mode` & `hardware_details` — Hyprland `0.57.0` `#16149`, `#14693`)
- **What it is**: `hl.get_monitors({ all = true })` and `mon.enabled` / `mon.mode` / `mon.hardware_details` (`vrr_capable`, `hdr`, `refresh_rate`) are now exposed directly in Hyprland Lua.
- **Why it fits your setup**: Your clamshell script ([`scripts/lid-handler.sh`](file:///home/georgek/.config/scripts/lid-handler.sh)) currently shells out to `bash` + `hyprctl monitors all -j` + `jq` on `switch:on:Lid Switch` and `switch:off:Lid Switch`. In `0.57.0`, clamshell lid handling can be written in ~12 lines of pure Lua directly inside [`hypr/conf/binds.lua`](file:///home/georgek/.config/hypr/conf/binds.lua#L210-L211) with zero process-spawn overhead!

### 4.7. Per-Workspace Screen Sharing & Hyprtoolkit Picker (`xdg-desktop-portal-hyprland v1.5.0` `#441`, `#432`)
- **What it is**: `xdg-desktop-portal-hyprland 1.5.0` replaces the old Qt/slurp screen-share picker with a native `hyprtoolkit` UI and allows sharing a **single Hyprland workspace** (even when you switch to another workspace on the same monitor) instead of exposing your entire monitor or just one window.
- **Why it fits your setup**: Because [`hypr/conf/workspaces.lua`](file:///home/georgek/.config/hypr/conf/workspaces.lua) dynamically moves workspaces between `eDP-1` and `DP-1`, workspace-level screen sharing in Chrome/Meet/Discord lets you share a workspace cleanly while freely switching to Neovim or Gemini on other workspaces.

---

## 5. Historical Tweak Log

*(Track all applied dotfile migrations and improvements here as they are approved and applied.)*

- **[DONE] Tweak 1**: Updated [`scripts/keybindings.sh`](file:///home/georgek/.config/scripts/keybindings.sh#L113) to support Hyprland `0.57.0` `HL.Dispatcher(...)` and `function: 0x...` handler strings alongside legacy `__lua`.
- **[DONE] Tweak 2**: Updated [`hypr/hypridle.conf`](file:///home/georgek/.config/hypr/hypridle.conf) to use native Lua `hl.dsp.dpms` dispatchers; enabled `0.57.0` features in [`hypr/conf/decoration.lua`](file:///home/georgek/.config/hypr/conf/decoration.lua) (`blur.variant = 1`, `blur.proportional = true`), [`hypr/conf/cursor.lua`](file:///home/georgek/.config/hypr/conf/cursor.lua) (`warp_on_monitor_change = 1`), and [`hypr/conf/windowrules.lua`](file:///home/georgek/.config/hypr/conf/windowrules.lua) (`border_color` for PiP).
- **[DONE] Tweak 3**: Modernized package names in [`scripts/setup.sh`](file:///home/georgek/.config/scripts/setup.sh) (`rofi-wayland` $\rightarrow$ `rofi`, `p7zip` $\rightarrow$ `7zip`, `ttf-font-awesome` $\rightarrow$ `woff2-font-awesome`, added `grim` and `slurp`), replaced `xdotool key F5` with `wtype -k F5` in [`hypr/conf/binds.lua`](file:///home/georgek/.config/hypr/conf/binds.lua#L202), replaced `killall -9 Hyprland` with `hyprctl dispatch 'hl.dsp.exit()'` in [`wlogout/layout`](file:///home/georgek/.config/wlogout/layout#L21), replaced `alacritty` with `kitty` and fixed `keybindings.sh` path in [`waybar/modules.json`](file:///home/georgek/.config/waybar/modules.json), and deduplicated `PATH` in [`zsh/zshrc`](file:///home/georgek/.config/zsh/zshrc#L84-L85).
- **[DONE] Tweak 4**: Upgraded system to `Hyprland 0.57.2-2` + `xdg-desktop-portal-hyprland 1.5.0-2` + Zinit latest; removed temporary `HYPR_057` version guard; migrated clamshell lid handler in [`hypr/conf/binds.lua`](file:///home/georgek/.config/hypr/conf/binds.lua#L204-L229) to pure Lua (`hl.get_monitors({ all = true })`).

---

## 6. Future Maintenance Runbook (Next Sessions)

When launching a future audit session for this Arch Linux + Hyprland desktop:

1. **Read this file ([`agent.md`](file:///home/georgek/.config/agent.md))** to review the locked package baselines in [Section 1](#1-locked-baseline-inventory--upstream-status) (and [`nvim/agent.md`](file:///home/georgek/.config/nvim/agent.md) if auditing Neovim plugins).
2. **Run the Non-Root Desktop Package & Zinit Audit Script**:
   This script downloads fresh Arch `core`, `extra`, and `multilib` sync databases into `/tmp/agy_pacdb` (requiring **no `sudo`** and not touching `/var/lib/pacman`), queries `yay -Qua` for AUR updates, checks `~/.local/share/zinit` git repositories, and checks upstream GitHub releases for core Hyprland repos:
   ```bash
   python3 - << 'EOF'
   import os, subprocess, urllib.request, re, shutil

   db_dir = "/tmp/agy_pacdb"
   sync_dir = os.path.join(db_dir, "sync")
   os.makedirs(sync_dir, exist_ok=True)
   local_link = os.path.join(db_dir, "local")
   if not os.path.exists(local_link):
       os.symlink("/var/lib/pacman/local", local_link)

   mirror = None
   with open("/etc/pacman.d/mirrorlist") as f:
       for line in f:
           if line.strip().startswith("Server ="):
               mirror = line.split("=", 1)[1].strip()
               break

   for repo in ["core", "extra", "multilib"]:
       url = mirror.replace("$repo", repo).replace("$arch", "x86_64") + f"/{repo}.db"
       urllib.request.urlretrieve(url, os.path.join(sync_dir, f"{repo}.db"))

   with open("/home/georgek/.config/scripts/setup.sh") as f:
       pkgs = re.findall(r'"([^"]+)"', f.split("PACKAGES=(")[1].split("\n)")[0]) if hasattr(f, "split") else []
   with open("/home/georgek/.config/scripts/setup.sh") as f:
       text = f.read()
   block = text.split("PACKAGES=(")[1].split("\n)\n")[0]
   pkgs = re.findall(r'"([^"]+)"', block)
   for extra in ["aquamarine", "hyprlang", "hyprutils", "hyprcursor", "hyprgraphics", "hyprwire", "hyprtoolkit", "hyprland-guiutils", "grim", "slurp", "pipewire", "systemd", "linux", "mesa", "rofi", "7zip", "woff2-font-awesome", "yay"]:
       if extra not in pkgs:
           pkgs.append(extra)

   updates = {}
   for line in subprocess.run(["pacman", "-Qu", "--dbpath", db_dir], capture_output=True, text=True).stdout.splitlines():
       parts = line.split()
       if len(parts) >= 4 and parts[2] == "->":
           updates[parts[0]] = (parts[1], parts[3], "arch")
   for line in subprocess.run(["yay", "-Qua"], capture_output=True, text=True).stdout.splitlines():
       parts = line.split()
       if len(parts) >= 4 and parts[2] == "->":
           updates[parts[0]] = (parts[1], parts[3], "AUR")

   print("=== 1. TRACKED DESKTOP PACKAGE UPDATES ===")
   for p in pkgs:
       if p in updates:
           old_v, new_v, src = updates[p]
           print(f"⚡ {p:30} ({src:4}): {old_v:22} -> {new_v}")

   print("\n=== 2. ZINIT ZSH PLUGIN UPDATES ===")
   zinit_base = os.path.expanduser("~/.local/share/zinit")
   if os.path.isdir(zinit_base):
       for root, dirs, _ in os.walk(zinit_base):
           if ".git" in dirs:
               rel = os.path.relpath(root, zinit_base)
               subprocess.run(["git", "-C", root, "fetch", "--quiet", "origin"])
               behind = subprocess.check_output(["git", "-C", root, "rev-list", "--count", "HEAD..origin/HEAD"], text=True).strip()
               if int(behind) > 0:
                   head = subprocess.check_output(["git", "-C", root, "rev-parse", "--short", "HEAD"], text=True).strip()
                   rem = subprocess.check_output(["git", "-C", root, "rev-parse", "--short", "origin/HEAD"], text=True).strip()
                   print(f"⚡ {rel:42}: {behind} new commits ({head} -> {rem})")
               dirs.clear()

   shutil.rmtree(db_dir, ignore_errors=True)
   EOF
   ```
3. **Inspect Upstream Changelogs & Lua Bindings Diffs**:
   - Whenever `hyprland` has a new version, compare the installed tag against the new release tag before upgrading:
     ```bash
     gh api repos/hyprwm/Hyprland/releases/latest --jq '.tag_name, .body'
     gh api repos/hyprwm/Hyprland/compare/<LOCKED_TAG>...<NEW_TAG> --jq '.files[] | select(.filename | startswith("src/config/lua") or startswith("meta/")) | .filename'
     ```
   - Specifically verify:
     - `src/config/lua/bindings/` and `/usr/share/hypr/stubs/hl.meta.lua` for any changed `hl.*` signatures or deprecations (`warnDeprecated`).
     - Compatibility with [`hypr/conf/layouts.lua`](file:///home/georgek/.config/hypr/conf/layouts.lua) (`hl.layout.register("spiral", ...)`), [`hypr/conf/workspaces.lua`](file:///home/georgek/.config/hypr/conf/workspaces.lua), [`scripts/hypr-socket-bridge.py`](file:///home/georgek/.config/scripts/hypr-socket-bridge.py), [`scripts/keybindings.sh`](file:///home/georgek/.config/scripts/keybindings.sh), and [`scripts/window_switcher.py`](file:///home/georgek/.config/scripts/window_switcher.py).
4. **Present Findings & Apply Approved Changes**:
   - Highlight any required dotfile code changes in [Section 3](#3-code-changes-required-to-accommodate-upstream-updates) and new feature opportunities in [Section 4](#4-new-upstream-features-recommended-for-your-setup).
   - Once the user upgrades and verifies the changes, update the **Locked Baseline (Installed)** column in [Section 1](#1-locked-baseline-inventory--upstream-status) and move completed items to [Section 5](#5-historical-tweak-log).
