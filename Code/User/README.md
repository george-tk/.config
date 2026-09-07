# 💻 Portable Visual Studio Code Configuration

> [!TIP]
> **Standalone & Fully Portable:** This directory is completely decoupled from the rest of the dotfiles repository. It contains the raw configuration files designed to be copied directly on top of any existing Visual Studio Code installation—work machine, personal laptop, macOS, Windows, Linux, or WSL—without relying on symlinks or external dotfile dependencies.

A high-performance, keyboard-driven configuration that turns Visual Studio Code into a mouse-free, modal editing cockpit. It merges the spatial navigation and home-row ergonomics of **Neovim + Tmux** with the rich language tooling and debugging of VS Code, styled in the **Catppuccin Mocha** aesthetic.

---

## 📦 Minimal Footprint: What's Included

This directory contains **only the minimal essential source files** required to reproduce this environment from scratch:

| File | Purpose |
| :--- | :--- |
| [`settings.json`](settings.json) | Editor preferences, Catppuccin Mocha theme, terminal shell skips, Vim options, scrolloff, relative line numbers. |
| [`keybindings.json`](keybindings.json) | 2D directional navigation (`Ctrl+H/J/K/L`), Quick Open list motions, `<Ctrl+Space>` universal leader layer with contextual cycling. |
| [`extensions.txt`](extensions.txt) | Curated manifest of required extensions. |
| [`README.md`](README.md) | Universal installation, cross-platform deployment, and keybinding documentation. |

> [!NOTE]
> All runtime caches (`History/`, `globalStorage/`, `workspaceStorage/`, `chatLanguageModels.json`, and cached binaries) are intentionally ignored by `.gitignore`. Only the 3 configuration files above are tracked.

---

## 🗺️ VS Code Configuration Paths by OS

When deploying to any machine, copy the configuration files directly into the target directory for your operating system:

| Platform | Target Configuration Directory (`$TARGET_DIR`) |
| :--- | :--- |
| **Linux (VS Code)** | `~/.config/Code/User` |
| **Linux (Code - OSS / VSCodium)** | `~/.config/Code - OSS/User` or `~/.config/VSCodium/User` |
| **macOS** | `~/Library/Application Support/Code/User` |
| **Windows (Native PowerShell)** | `%APPDATA%\Code\User` (`C:\Users\<User>\AppData\Roaming\Code\User`) |
| **WSL (from inside Linux terminal)** | `/mnt/c/Users/<WindowsUser>/AppData/Roaming/Code/User` |

---

## ⚡ How to Port to Any Machine (Quickstart)

To apply this setup on any machine with an existing VS Code installation, follow these 3 steps:

### Step 1: Download or Clone Just This Directory
If you have Git installed, you can clone only this directory using sparse checkout:
```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/george-tk/.config.git ~/vscode-config
cd ~/vscode-config
git sparse-checkout set Code/User
cd Code/User
```
*(Or simply download the `settings.json`, `keybindings.json`, and `extensions.txt` files directly onto the target machine).*

### Step 2: Copy Files on Top of Existing VS Code
Copy the files straight into your platform's configuration directory (overwriting default settings):
```bash
# Optional: backup existing settings if desired
mv "$TARGET_DIR/settings.json" "$TARGET_DIR/settings.json.bak" 2>/dev/null
mv "$TARGET_DIR/keybindings.json" "$TARGET_DIR/keybindings.json.bak" 2>/dev/null

# Copy configuration files directly into VS Code
cp -f settings.json keybindings.json "$TARGET_DIR/"
```

### Step 3: Batch Install Extensions (1-Liner)
Run this command in the terminal to automatically install all required extensions:
```bash
while IFS= read -r ext || [ -n "$ext" ]; do
    ext=$(echo "$ext" | tr -d '\r' | xargs)
    [[ -z "$ext" || "$ext" =~ ^# ]] && continue
    code --install-extension "$ext" --force
done < extensions.txt
```

---

## 💻 Platform-Specific Copy Guides

### 🐧 Option 1: WSL (Windows Subsystem for Linux)

> [!IMPORTANT]
> **Understanding WSL Architecture:**  
> When running VS Code in WSL, the UI window, themes, right-sidebar layout, and keyboard shortcuts run on the **Windows host**, while the terminal and language servers run inside the Linux container. Therefore, `settings.json` and `keybindings.json` must be copied into the **Windows User directory** (`/mnt/c/Users/<WindowsUser>/AppData/Roaming/Code/User`), not the WSL Linux home directory.

Run this directly from your **WSL terminal** inside the folder containing the configs:

```bash
# 1. Detect your Windows username automatically
WIN_USER=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
# If cmd.exe is unavailable, replace with your Windows username manually:
# WIN_USER="YourWindowsUsername"

WIN_TARGET="/mnt/c/Users/$WIN_USER/AppData/Roaming/Code/User"
mkdir -p "$WIN_TARGET"

# 2. Backup existing settings
mv "$WIN_TARGET/settings.json" "$WIN_TARGET/settings.json.bak" 2>/dev/null
mv "$WIN_TARGET/keybindings.json" "$WIN_TARGET/keybindings.json.bak" 2>/dev/null

# 3. Copy configuration files directly into Windows VS Code
cp -f settings.json keybindings.json "$WIN_TARGET/"

# 4. Pre-seed Chat into Right Sidebar & default dimensions (320px sidebar, 214px panel) on Windows
python3 -c "import sqlite3, os; p='$WIN_TARGET/globalStorage/state.vscdb'; os.makedirs(os.path.dirname(p), exist_ok=True); conn=sqlite3.connect(p); conn.execute('CREATE TABLE IF NOT EXISTS ItemTable (key TEXT UNIQUE ON CONFLICT REPLACE, value BLOB)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'views.customizations\', \'{\"viewContainerLocations\":{\"workbench.panel.chat\":0},\"viewLocations\":{},\"viewContainerBadgeEnablementStates\":{}}\')'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.sideBar.size\', 320)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.auxiliaryBar.size\', 320)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.panel.size\', 214)'); conn.commit(); conn.close()" 2>/dev/null || true

# 5. Install all extensions into both WSL and Windows
while IFS= read -r ext || [ -n "$ext" ]; do
    ext=$(echo "$ext" | tr -d '\r' | xargs)
    [[ -z "$ext" || "$ext" =~ ^# ]] && continue
    code --install-extension "$ext" --force
done < extensions.txt
```

---

### 🍎 Option 2: Native Linux or macOS

Run this in your terminal from the folder containing the configs:

```bash
# 1. Set destination path
TARGET_DIR="$HOME/.config/Code/User"
# For macOS, uncomment the line below:
# TARGET_DIR="$HOME/Library/Application Support/Code/User"

mkdir -p "$TARGET_DIR"

# 2. Backup existing settings
mv "$TARGET_DIR/settings.json" "$TARGET_DIR/settings.json.bak" 2>/dev/null
mv "$TARGET_DIR/keybindings.json" "$TARGET_DIR/keybindings.json.bak" 2>/dev/null

# 3. Copy configuration files directly into VS Code
cp -f settings.json keybindings.json "$TARGET_DIR/"

# 4. Install all extensions
while IFS= read -r ext || [ -n "$ext" ]; do
    ext=$(echo "$ext" | tr -d '\r' | xargs)
    [[ -z "$ext" || "$ext" =~ ^# ]] && continue
    code --install-extension "$ext" --force
done < extensions.txt

# 5. Pre-seed Chat into Right Sidebar & default dimensions (320px sidebar, 214px panel)
python3 -c "import sqlite3, os; p=os.path.expanduser('$TARGET_DIR/globalStorage/state.vscdb'); os.makedirs(os.path.dirname(p), exist_ok=True); conn=sqlite3.connect(p); conn.execute('CREATE TABLE IF NOT EXISTS ItemTable (key TEXT UNIQUE ON CONFLICT REPLACE, value BLOB)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'views.customizations\', \'{\"viewContainerLocations\":{\"workbench.panel.chat\":0},\"viewLocations\":{},\"viewContainerBadgeEnablementStates\":{}}\')'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.sideBar.size\', 320)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.auxiliaryBar.size\', 320)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.panel.size\', 214)'); conn.commit(); conn.close()"
```

---

### 🪟 Option 3: Native Windows (PowerShell)

Open PowerShell inside the folder containing the configs:

```powershell
# 1. Target directory
$TargetDir = "$env:APPDATA\Code\User"
New-Item -ItemType Directory -Force -Path $TargetDir

# 2. Backup existing settings
Move-Item "$TargetDir\settings.json" "$TargetDir\settings.json.bak" -ErrorAction SilentlyContinue
Move-Item "$TargetDir\keybindings.json" "$TargetDir\keybindings.json.bak" -ErrorAction SilentlyContinue

# 3. Copy configuration files directly into VS Code
Copy-Item settings.json, keybindings.json -Destination $TargetDir -Force

# 4. Install all extensions
Get-Content extensions.txt | Where-Object { $_ -and -not $_.StartsWith("#") } | ForEach-Object { code --install-extension $_.Trim() --force }

# 5. Pre-seed Chat to Right Sidebar & default dimensions (320px sidebar, 214px panel)
python -c "import sqlite3, os; p=os.path.expandvars(r'$TargetDir\globalStorage\state.vscdb'); os.makedirs(os.path.dirname(p), exist_ok=True); conn=sqlite3.connect(p); conn.execute('CREATE TABLE IF NOT EXISTS ItemTable (key TEXT UNIQUE ON CONFLICT REPLACE, value BLOB)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'views.customizations\', \'{\"viewContainerLocations\":{\"workbench.panel.chat\":0},\"viewLocations\":{},\"viewContainerBadgeEnablementStates\":{}}\')'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.sideBar.size\', 320)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.auxiliaryBar.size\', 320)'); conn.execute('INSERT OR REPLACE INTO ItemTable (key, value) VALUES (\'workbench.panel.size\', 214)'); conn.commit(); conn.close()"
```

---

### ❄️ Option 4: Automated Setup via Dotfiles (Arch Linux / Hyprland)

When running inside this dotfiles repository, the automated installer sets up everything directly in `~/.config/Code/User`:
```bash
sudo ~/.config/scripts/setup.sh
```
`setup.sh` installs `visual-studio-code-bin`, synchronizes files directly to `~/.config/Code/User`, configures `Code - OSS` compatibility, pre-seeds Chat into the right sidebar, and installs all extensions.

---

## 🔄 Live Updates & Adding Extensions

* **Managing Configuration in Git:** Within this dotfiles repository, all files reside directly in `~/.config/Code/User/`. When you make changes in the VS Code UI, VS Code directly modifies `settings.json` and `keybindings.json`. You can immediately run `git diff`, `git add`, and `git commit` to push updates.
* **Adding New Extensions:** After installing a new extension in VS Code, update your manifest:
  ```bash
  code --list-extensions > extensions.txt
  ```
  Commit `extensions.txt` so other machines will install identical extensions.

---

## ⌨️ Complete Keybindings & Navigation Manual

The navigation system is engineered around **zero-mouse usage** and **home-row discipline**.

### 1. 2D Directional Grid Navigation (`Ctrl + H/J/K/L`)

Fluid spatial movement across editor splits, terminal, bottom panel, and right sidebar without touching the mouse:

| Shortcut | Action | Context & Behavior |
| :--- | :--- | :--- |
| <kbd>Ctrl</kbd> + <kbd>H</kbd> | Move **Left** | Shifts focus left through editor splits; returns from sidebar/terminal/panel back to editor. |
| <kbd>Ctrl</kbd> + <kbd>L</kbd> | Move **Right** | Shifts focus right through editor splits. At the rightmost editor group, steps directly into the sidebar. Pressing again inside the sidebar toggles/closes it. |
| <kbd>Ctrl</kbd> + <kbd>J</kbd> | Move **Down** | Focuses the bottom panel from anywhere without altering the active tab (preserves PostgreSQL Results, Problems, Output, or Terminal). Pressing again inside the panel closes it. |
| <kbd>Ctrl</kbd> + <kbd>K</kbd> | Move **Up** | Returns focus from bottom panel, terminal, or sidebar up into the active editor. |
| <kbd>Ctrl</kbd> + <kbd>`</kbd> | **Toggle Terminal** | Dedicated terminal toggle. |
| <kbd>Escape</kbd> | **Dismiss Popups & Return** | Instantly dismisses notification toasts (`notifications.hideToasts`); when in sidebar, returns focus to editor. |

---

### 2. Fuzzy Picker Navigation (Quick Open & Palette)

* <kbd>Ctrl</kbd> + <kbd>J</kbd>: Move **down** through items in Quick Open (`Ctrl+P`) and Command Palette (`Ctrl+Shift+P`).
* <kbd>Ctrl</kbd> + <kbd>K</kbd>: Move **up** through items in Quick Open and Command Palette.

---

### 3. Vim Tree & File Explorer Navigation

Navigate the file explorer, search results, quick open lists, and extension trees with standard Vim motions:

| Key | Context | Action | Neovim Equivalent |
| :--- | :--- | :--- | :--- |
| <kbd>j</kbd> / <kbd>k</kbd> | Trees / Lists | Move down / up | `j` / `k` |
| <kbd>h</kbd> / <kbd>l</kbd> | Trees / Lists | Collapse / expand folder or select | `h` / `l` |
| <kbd>o</kbd> | Trees / Lists | Open / select item | `<CR>` |
| <kbd>g</kbd> <kbd>g</kbd> | Trees / Lists | Jump to top of list | `gg` |
| <kbd>Shift</kbd> + <kbd>G</kbd> | Trees / Lists | Jump to bottom of list | `G` |
| <kbd>a</kbd> | File Explorer | **Create new file** | `a` in Oil / NvimTree |
| <kbd>Shift</kbd> + <kbd>A</kbd> | File Explorer | **Create new folder** | `A` in Oil / NvimTree |
| <kbd>r</kbd> | File Explorer | **Rename file** | `r` |
| <kbd>d</kbd> | File Explorer | **Delete file** | `d` |
| <kbd>y</kbd> / <kbd>x</kbd> / <kbd>p</kbd> | File Explorer | **Copy / Cut / Paste** file | `y` / `x` / `p` |

---

### 4. The Universal `<Ctrl+Space>` Leader Layer (Editor, Terminal, & Sidebar)

A home-row universal leader chord that works identically across **every single panel in VS Code**—active code editor, the integrated terminal shell, sidebar lists, and text inputs:

| Universal Chord | Target Tool | VS Code View / Command | Neovim Equivalent |
| :--- | :--- | :--- | :--- |
| <kbd>Ctrl+Space</kbd> <kbd>e</kbd> | **File Explorer** | `workbench.view.explorer` | `<leader>e` (Snacks Explorer) |
| <kbd>Ctrl+Space</kbd> <kbd>b</kbd> / <kbd>d</kbd> | **PostgreSQL** | `workbench.view.extension.pgObjectExplorer` | `<leader>b` / `<leader>bt` (DBUI) |
| <kbd>Ctrl+Space</kbd> <kbd>c</kbd> | **Containers** | `workbench.view.extension.containersView` | `<leader>c` (Containers) |
| <kbd>Ctrl+Space</kbd> <kbd>g</kbd> | **Source Control** | `workbench.view.scm` | `<leader>g` / `<leader>gs` (Neogit) |
| <kbd>Ctrl+Space</kbd> <kbd>Shift+G</kbd> | **GitLens Inspect** | `workbench.view.extension.gitlensInspect` | `<leader>gd` (Diffview) |
| <kbd>Ctrl+Space</kbd> <kbd>a</kbd> | **AI Assistant** | `workbench.action.chat.open` | `<leader>a` / `<leader>aa` (OpenCode) |
| <kbd>Ctrl+Space</kbd> <kbd>Shift+A</kbd> | **Inline Assistant** | `inlineChat.start` | Inline Copilot |
| <kbd>Ctrl+Space</kbd> <kbd>x</kbd> | **Extensions** | `workbench.view.extensions` | `<leader>x` |
| <kbd>Ctrl+Space</kbd> <kbd>s</kbd> | **Search Panel** | `workbench.view.search` | `<leader>fg` (Live Grep) |
| <kbd>Ctrl+Space</kbd> <kbd>f</kbd> | **Quick Open** | `workbench.action.quickOpen` | `<leader>f` / `<leader>ff` (Find Files) |
| <kbd>Ctrl+Space</kbd> <kbd>Shift+F</kbd> | **Find in Files** | `workbench.action.findInFiles` | `<leader>fg` |
| <kbd>Ctrl+Space</kbd> <kbd>t</kbd> / <kbd>/</kbd> | **Toggle Terminal** | `workbench.action.terminal.toggleTerminal` | `<leader>/` (Snacks Terminal) |
| <kbd>Ctrl+Space</kbd> <kbd>Shift+T</kbd> | **New Terminal** | `workbench.action.terminal.new` | New shell tab |
| <kbd>Ctrl+Space</kbd> <kbd>p</kbd> | **Toggle Panel** | `workbench.action.togglePanel` | Toggle bottom panel |
| <kbd>Ctrl+Space</kbd> <kbd>Shift+B</kbd> / <kbd>\</kbd> | **Toggle Sidebar** | `workbench.action.toggleSidebarVisibility` | Toggle right sidebar |
| <kbd>Ctrl+Space</kbd> <kbd>z</kbd> | **Zen Mode** | `workbench.action.toggleZenMode` | `<leader>z` (Snacks Zen) |
| <kbd>Ctrl+Space</kbd> <kbd>q</kbd> / <kbd>Shift+Q</kbd> | **Close Buffer / All** | `workbench.action.closeActiveEditor` | `<leader>q` (`:bd` / `:qa`) |
| <kbd>Ctrl+Space</kbd> <kbd>w</kbd> / <kbd>Shift+W</kbd> | **Save Buffer / All** | `workbench.action.files.save` | `<leader>w` (`:w` / `:wa`) |
| <kbd>Ctrl+Space</kbd> <kbd>v</kbd> / <kbd>Shift+V</kbd> | **Split Editor** | `workbench.action.splitEditor` | `:vsp` / `:sp` |
| <kbd>Ctrl+Space</kbd> <kbd>=</kbd> | **Format Buffer** | `editor.action.formatDocument` | `<leader>=` |
| <kbd>Ctrl+Space</kbd> <kbd>n</kbd> | **New Untitled File** | `workbench.action.files.newUntitledFile` | New buffer |
| <kbd>Ctrl+Space</kbd> <kbd>r</kbd> | **Open Recent** | `workbench.action.openRecent` | `<leader>fr` |
| <kbd>Ctrl+Space</kbd> <kbd>u</kbd> | **Reopen Closed** | `workbench.action.reopenClosedEditor` | Undo closed tab |
| <kbd>Ctrl+Space</kbd> <kbd>m</kbd> | **Problems Panel** | `workbench.actions.view.problems` | Diagnostics |
| <kbd>Ctrl+Space</kbd> <kbd>.</kbd> | **Quick Fix / Actions** | `editor.action.quickFix` | `<leader>ca` (Code actions) |
| <kbd>Ctrl+Space</kbd> <kbd>Shift+R</kbd> | **Rename Symbol** | `editor.action.rename` | `<leader>cr` / `<F2>` |
| <kbd>Ctrl+Space</kbd> <kbd>o</kbd> | **Document Symbols** | `workbench.action.gotoSymbol` | Telescope document symbols |
| <kbd>Ctrl+Space</kbd> <kbd>Shift+O</kbd> | **Workspace Symbols** | `workbench.action.showAllSymbols` | Telescope workspace symbols |
| <kbd>Ctrl+Space</kbd> <kbd>Tab</kbd> / <kbd>Shift+Tab</kbd> | **Contextual Cycling** | `runCommands` / `nextEditor` | `<leader><Tab>` (Next/Prev View or Buffer) |
| <kbd>Ctrl+Space</kbd> <kbd>Space</kbd> (or <kbd>?</kbd>) | **WhichKey Menu** | `whichkey.show` | WhichKey visual popup |
| <kbd>Ctrl+Space</kbd> <kbd>k</kbd> | **Leader Shortcuts** | `workbench.action.openGlobalKeybindings` | Keymap cheat sheet |

#### Terminal Pane Management & Scrollback (when Terminal is focused):
* <kbd>Ctrl+Space</kbd> <kbd>v</kbd> / <kbd>Shift+V</kbd>: Split terminal pane vertically (`workbench.action.terminal.splitActiveTab`)
* <kbd>Ctrl+Space</kbd> <kbd>q</kbd>: Kill active terminal tab / split (`workbench.action.terminal.kill`)
* <kbd>Ctrl+Space</kbd> <kbd>k</kbd> / <kbd>j</kbd>: Focus previous / next split pane (`workbench.action.terminal.focusPreviousPane` / `focusNextPane`)
* <kbd>Ctrl+Space</kbd> <kbd>[</kbd> / <kbd>]</kbd>: Switch to previous / next terminal tab (`workbench.action.terminal.focusPrevious` / `focusNext`)
* <kbd>Ctrl+Space</kbd> <kbd>l</kbd>: Clear terminal buffer (`workbench.action.terminal.clear`)
* <kbd>Ctrl+Shift+U</kbd> / <kbd>Ctrl+Shift+D</kbd> (or <kbd>Alt+PageUp</kbd> / <kbd>Alt+PageDown</kbd>): Scroll terminal buffer up / down page (`workbench.action.terminal.scrollUpPage` / `scrollDownPage`)
* <kbd>Ctrl+Shift+F</kbd>: Search terminal buffer history (`workbench.action.terminal.focusFind`)

---

### 5. Rapid Contextual Cycling (`<Ctrl+Space> Tab` / `<Ctrl+Space> Shift+Tab`)

Pressing <kbd>Ctrl+Space</kbd> <kbd>Tab</kbd> (forward) or <kbd>Ctrl+Space</kbd> <kbd>Shift+Tab</kbd> (backward) contextually cycles items in whichever pane currently has focus:
* **Inside the Right Sidebar:** Cycles through every extension view container in order (Explorer → Search → Source Control → GitLens → PostgreSQL → Containers → Extensions). Focus remains locked in the sidebar so you can cycle through tools with zero mouse clicks.
* **Inside the Bottom Panel / Terminal:** Cycles through bottom panel views (Terminal shell tabs, Problems, Output, Debug Console, Query Results). Focus remains inside the bottom panel so cycling is seamless.
* **Inside the Editor:** Cycles active editor tabs.

---

### 6. Dynamic Split & Panel Resizing (`Alt + H / J / K / L`)

Continuous keyboard window resizing matching your Neovim ergonomics, operating across all panels:
* <kbd>Alt</kbd> + <kbd>H</kbd>: Shrink active view width (`workbench.action.decreaseViewWidth`)
* <kbd>Alt</kbd> + <kbd>L</kbd>: Expand active view width (`workbench.action.increaseViewWidth`)
* <kbd>Alt</kbd> + <kbd>J</kbd>: Expand active view height (`workbench.action.increaseViewHeight`)
* <kbd>Alt</kbd> + <kbd>K</kbd>: Shrink active view height (`workbench.action.decreaseViewHeight`)
* <kbd>Ctrl+W</kbd> <kbd>=</kbd>: Balance and equalize all editor split dimensions (`workbench.action.evenEditorWidths`)

> [!TIP]
> **Default Dimensions (320px Sidebar & 214px Terminal Panel):**  
> The right sidebar is pre-seeded with a default width of **320px** and the bottom terminal panel with a height of **214px** in `state.vscdb` (and automated via `scripts/setup.sh`). This preserves optimal editor space while keeping side views and shell output clean and compact.

---

### 7. Vim Emulation (`vscodevim`)

* **Exit Insert Mode:** Type `jj` on the home row to escape to Normal mode without reaching for <kbd>Esc</kbd>.
* **Clipboard:** Fully synchronized with system clipboard (`vim.useSystemClipboard: true`).
* **LSP Code Navigation & Diagnostics:**
  * `gd`: Go to Definition (`editor.action.revealDefinition`)
  * `gy`: Go to Type Definition (`editor.action.goToTypeDefinition`)
  * `gr`: Find References (`editor.action.goToReferences`)
  * `gb`: Jump Back (`workbench.action.navigateBack`)
  * `gn`: Jump Forward (`workbench.action.navigateForward`)
  * `K`: Show Hover / Docstring / Type signature (`editor.action.showHover`)
  * `]d` / `[d`: Jump to Next / Previous error or warning (`editor.action.marker.next` / `editor.action.marker.prev`)
  * `]c` / `[c`: Jump to Next / Previous Git change hunk (`workbench.action.editor.nextChange` / `workbench.action.editor.previousChange`)

---

## 🧩 Extensions Included

Declared in [`extensions.txt`](extensions.txt):
1. **`catppuccin.catppuccin-vsc`**: Catppuccin theme suite.
2. **`catppuccin.catppuccin-vsc-icons`**: Catppuccin file and folder icons.
3. **`catppuccin.catppuccin-vsc-pack`**: Catppuccin bundle pack.
4. **`eamodio.gitlens`**: Git history, timeline, and inline blame annotations.
5. **`ms-azuretools.vscode-containers`**: Docker and Dev Containers management.
6. **`ms-ossdata.vscode-pgsql`**: PostgreSQL database explorer and query runner.
7. **`vscodevim.vim`**: Vim modal emulation layer.
8. **`vspacecode.whichkey`**: WhichKey visual keybinding menu.
