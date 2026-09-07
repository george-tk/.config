# 🤖 Portable OpenCode Configuration

> [!TIP]
> **Standalone & Fully Portable:** This directory contains the global configuration, theme settings, and agent system instructions for **OpenCode** (`opencode.ai`), an AI-powered coding agent and terminal CLI. It is designed to be installed independently of the rest of the `.config` dotfiles repository.

---

## 📦 What's Included

| File | Description |
| :--- | :--- |
| [`opencode.json`](opencode.json) | Global CLI configuration: sets the default model (`opencode/north-mini-code-free`), theme (`catppuccin`), and points to global system instructions. |
| [`tui.json`](tui.json) | Terminal UI configuration: sets the interface theme to `catppuccin`. |
| [`AGENTS.md`](AGENTS.md) | Global system instructions passed to OpenCode agents (enforces English-only explanations and production code standards). |
| [`README.md`](README.md) | Individual installation, prerequisite, and configuration guide. |

> [!IMPORTANT]
> The `opencode.json` configuration file explicitly loads system instructions from `~/.config/opencode/AGENTS.md`. These files must be placed (or symlinked) at **`~/.config/opencode/`** for OpenCode to resolve the instructions properly.

---

## 📋 Prerequisites & Installing OpenCode CLI

To use this configuration, the OpenCode CLI binary must be installed on your system.

### 1. Official Installer (Recommended)

Run the official installation script:

```bash
curl -fsSL https://opencode.ai/install | bash
```

This installs the `opencode` binary directly into `~/.opencode/bin/opencode`.

---

### 2. Alternative Package Managers

If you prefer using your system package manager:

#### 🐧 Arch Linux
```bash
# From official repos:
sudo pacman -S opencode

# Or latest binary via AUR:
paru -S opencode-bin
```

#### 🍏 macOS & Linux (Homebrew)
```bash
brew install anomalyco/tap/opencode
```

#### 📦 Node.js / NPM
```bash
npm install -g opencode-ai
```

---

### 3. Ensure OpenCode is in your `$PATH`

If you used the official install script (`~/.opencode/bin`), ensure your shell configuration includes the directory in `$PATH`.

Add the following to your `~/.zshrc` or `~/.bashrc`:

```bash
export PATH="$HOME/.opencode/bin:$PATH"
```

*(Note: The `zsh` configuration in this repository already includes this path by default).*

Verify the installation:

```bash
opencode --version
```

---

## 🚀 How to Clone & Install Just This Directory

Choose either **Method A** (keeps Git tracking for updates) or **Method B** (fast direct download):

### Method A: Git Sparse Checkout (Recommended)

Since `~/.config` often already exists with other application files, clone into a dotfiles folder using Git sparse-checkout and symlink `opencode`:

```bash
# 1. Clone only repository metadata
git clone --depth 1 --filter=blob:none --sparse https://github.com/george-tk/.config.git ~/.dotfiles-opencode

# 2. Checkout only the opencode directory
cd ~/.dotfiles-opencode
git sparse-checkout set opencode

# 3. Ensure ~/.config exists and symlink the directory
mkdir -p ~/.config
ln -sf ~/.dotfiles-opencode/opencode ~/.config/opencode
```

> [!NOTE]
> To update your configuration in the future, simply run:
> ```bash
> cd ~/.dotfiles-opencode && git pull
> ```

---

### Method B: Direct One-Liner Download (No Git Overhead)

If you only want the raw files without managing a git repository:

```bash
mkdir -p ~/.config/opencode
curl -sL https://github.com/george-tk/.config/tarball/main | tar -xz -C ~/.config/opencode --strip-components=2 --wildcards "*/opencode/*"
```

---

## ⚙️ Setup & Verification

Once installed, OpenCode automatically discovers configurations in `~/.config/opencode/`.

### 1. Launch OpenCode TUI
Launch the interactive terminal interface in any project directory:

```bash
cd /path/to/your/project
opencode
```

### 2. Run a One-off Command
You can run prompts directly without opening the full TUI:

```bash
opencode run "explain the architecture of this project"
```

### 3. Configure AI Providers / API Keys (Optional)
This configuration uses `opencode/north-mini-code-free` out-of-the-box. If you want to configure third-party providers (Anthropic, OpenAI, Gemini, Ollama, etc.):

```bash
opencode auth
# or
opencode providers
```

To list all available models:
```bash
opencode models
```

---

## 🧩 Agent Rules & Plugins

### Global Agent Instructions (`AGENTS.md`)
OpenCode injects the contents of `AGENTS.md` as system prompts for all agent sessions:
- **Language Requirement:** All explanations, responses, and code comments are strictly in English.
- **Code Quality:** Code generated is clean, concise, production-ready, and properly documented.

### Installing Plugins
OpenCode supports community plugins to extend capabilities:

```bash
opencode plugin <module-name>
```

---

## 🚨 Troubleshooting

* **`command not found: opencode`:**  
  Verify that `~/.opencode/bin` is exported in your active shell's `$PATH`.
* **Agent instructions not applied:**  
  Verify that `~/.config/opencode/AGENTS.md` exists and is readable. If you cloned to a non-standard location, update the path inside `~/.config/opencode/opencode.json`.
* **Permission denied:**  
  Ensure correct ownership of your configuration files:
  ```bash
  chown -R $USER:$USER ~/.config/opencode
  ```
