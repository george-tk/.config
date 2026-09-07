# 🐚 Standalone Zsh Configuration

> [!TIP]
> **Standalone & Fully Portable:** This directory is designed to be installed independently of the rest of the `.config` dotfiles repository. It contains a complete Zsh configuration powered by **Zinit**, **Oh My Posh**, **Fzf**, and **Zoxide**.

---

## 📦 What's Included

| File | Description |
| :--- | :--- |
| [`zshrc`](zshrc) | Main shell initialization: automated Zinit plugin manager setup, history settings, keybindings, aliases, fzf-tab completion styling, and shell integrations. |
| [`zen.toml`](zen.toml) | Custom minimal Oh My Posh theme: displays Git branch & status (`*`, `⇣`, `⇡`), execution time for slow commands, path formatting, and transient prompt symbols (`❯`). |
| [`README.md`](README.md) | Individual installation, prerequisite, and configuration guide. |

---

## 📋 Prerequisites & Package Installation

Before activating this configuration, install the required packages on your system:

### 1. Core Packages

| Tool | Purpose | Required? |
| :--- | :--- | :--- |
| **`zsh`** | The shell itself | **Required** |
| **`git`** | Used by Zinit to clone plugins & OMZ snippets | **Required** |
| **`oh-my-posh`** | Prompt engine (renders `zen.toml`) | **Required** |
| **`fzf`** | Fuzzy finder (interactive search & `fzf-tab` completions) | **Required** |
| **`zoxide`** | Smarter directory navigation (`cd` replacement) | **Required** |
| **Nerd Font** | Required for prompt glyphs (`❯`, `⇣`, `⇡`, etc.) | **Recommended** |
| **`neovim`** | Alias target (`vim='nvim'`) | Optional |

---

### 2. Package Manager Commands

#### 🐧 Arch Linux
```bash
sudo pacman -S zsh git fzf zoxide oh-my-posh ttf-jetbrains-mono-nerd
```

#### 🐧 Debian / Ubuntu
```bash
# Install core packages from apt
sudo apt update && sudo apt install -y zsh git fzf

# Install zoxide (via official installer script)
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh

# Install oh-my-posh (via official installer script)
curl -s https://oh-my-posh.dev/install.sh | bash -s
```

#### 🐧 Fedora
```bash
sudo dnf install -y zsh git fzf zoxide

# Install oh-my-posh
curl -s https://oh-my-posh.dev/install.sh | bash -s
```

#### 🍏 macOS (Homebrew)
```bash
brew install zsh git fzf zoxide jandedobbeleer/oh-my-posh/oh-my-posh font-jetbrains-mono-nerd-font
```

---

## 🚀 How to Clone & Install Just This Directory

Because `zshrc` explicitly points to `~/.config/zsh/zen.toml`, the configuration files must reside at `~/.config/zsh/`.

Choose either **Method A** (keeps Git tracking for updates) or **Method B** (fast direct download):

### Method A: Git Sparse Checkout (Recommended)

Since `~/.config` often already exists with other application files, clone into a dotfiles folder using Git sparse-checkout and symlink `zsh`:

```bash
# 1. Clone only the repository metadata
git clone --depth 1 --filter=blob:none --sparse https://github.com/george-tk/.config.git ~/.dotfiles-zsh

# 2. Checkout only the zsh directory
cd ~/.dotfiles-zsh
git sparse-checkout set zsh

# 3. Ensure ~/.config exists and symlink the directory
mkdir -p ~/.config
ln -sf ~/.dotfiles-zsh/zsh ~/.config/zsh
```

> [!NOTE]
> To update your configuration in the future, simply run:
> ```bash
> cd ~/.dotfiles-zsh && git pull
> ```

---

### Method B: Direct One-Liner Download (No Git Overhead)

If you only want the raw files without managing a git repository:

```bash
mkdir -p ~/.config/zsh
curl -sL https://github.com/george-tk/.config/tarball/main | tar -xz -C ~/.config/zsh --strip-components=2 --wildcards "*/zsh/*"
```

---

## ⚙️ Setup & Activation

### Step 1: Link `.zshrc` to Home Directory

`zsh` looks for `~/.zshrc` in your user home directory. Create a symbolic link pointing to `~/.config/zsh/zshrc`:

```bash
# Backup existing .zshrc if it exists and is not already a symlink
if [ -f ~/.zshrc ] && [ ! -L ~/.zshrc ]; then
    mv ~/.zshrc ~/.zshrc.bak
fi

# Create symlink
ln -sf ~/.config/zsh/zshrc ~/.zshrc
```

### Step 2: Set Zsh as Default Shell

Make Zsh your default login shell:

```bash
chsh -s $(which zsh)
```

*(You may need to log out and log back in or restart your terminal for this to take full effect).*

### Step 3: Launch Zsh (First Startup)

Start Zsh:

```bash
zsh
```

> [!NOTE]
> **Automatic Plugin Installation:**  
> On first launch, `zshrc` automatically detects if **Zinit** is installed. If not, it clones Zinit to `~/.local/share/zinit/zinit.git` and downloads the following plugins:
> - `zsh-users/zsh-syntax-highlighting`
> - `zsh-users/zsh-completions`
> - `zsh-users/zsh-autosuggestions`
> - `Aloxaf/fzf-tab`
> - Oh-My-Zsh snippets (`git`, `sudo`, `archlinux`, `aws`, `kubectl`, `kubectx`, `command-not-found`)

---

## ✨ Features & Usage

### 🔍 FZF Tab Completion
Pressing <kbd>Tab</kbd> opens an interactive, searchable menu powered by `fzf-tab`.
- For `cd` and `zoxide`, an inline colored preview (`ls --color`) is displayed automatically.

### ⌨️ Keybindings
- <kbd>Up Arrow</kbd> (`\e[A`): Backward history search filtered by current command prefix.
- <kbd>Down Arrow</kbd> (`\e[B`): Forward history search filtered by current command prefix.
- <kbd>Alt</kbd> + <kbd>W</kbd>: Cut region (`kill-region`).

### ⚡ Built-in Aliases
- `ls` $\rightarrow$ `ls --color`
- `vim` $\rightarrow$ `nvim`
- `c` $\rightarrow$ `clear`

### 🌐 Pre-configured PATH Additions
The `zshrc` automatically prepends:
- `~/.local/bin`
- `~/.npm-global/bin`
- `~/.opencode/bin`

---

## 🚨 Troubleshooting

* **Prompt displays broken square boxes or question marks:**  
  You need a Nerd Font installed and selected in your terminal emulator (e.g. JetBrainsMono Nerd Font, MesloLGS NF, or FiraCode Nerd Font).
* **`command not found: oh-my-posh` or `zoxide`:**  
  Ensure the binaries are installed and accessible in your `$PATH` (e.g. `/usr/local/bin` or `~/.local/bin`).
* **Insecure completion directory warnings (`zsh compinit: insecure directories`):**  
  Run:
  ```bash
  chmod -R 755 ~/.local/share/zinit
  ```
