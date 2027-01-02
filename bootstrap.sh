#!/usr/bin/env bash
# Bootstraps macOS or Ubuntu/WSL2 from this repo.
# Safe to re-run: existing files and valid symlinks are never replaced.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Symlink $1 to $2. Replaces broken symlinks; leaves existing files/valid links alone.
link() {
  if [[ -L "$2" && ! -e "$2" ]]; then
    rm "$2"
  elif [[ -e "$2" || -L "$2" ]]; then
    [[ "$2" -ef "$1" ]] || echo "skip (already exists): $2"
    return 0
  fi
  mkdir -p "$(dirname "$2")"
  ln -s "$1" "$2"
  echo "linked: $2"
}

# ======= PLATFORM PACKAGES =======
case "$(uname -s)" in
  Darwin)
    # Pick up existing Apple Silicon Homebrew before deciding whether to install.
    [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
    if ! command -v brew >/dev/null; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    # One failed package shouldn't stop the rest of the setup.
    brew bundle --file="$DOTFILES/macos/Brewfile" || echo "warning: some Brewfile entries failed" >&2
    ;;
  Linux)
    export PATH="$HOME/.local/bin:$PATH"
    mkdir -p "$HOME/.local/bin"

    # Cross-platform CLI tools are installed below via mise from shell/mise/config.toml.
    sudo apt-get update
    sudo apt-get install -y \
      zsh zsh-autosuggestions zsh-syntax-highlighting \
      eza btop fastfetch \
      libomp-dev poppler-utils \
      unzip curl git

    if ! command -v uv >/dev/null; then
      curl -LsSf https://astral.sh/uv/install.sh | sh
    fi
    if ! command -v ruff >/dev/null; then
      uv tool install ruff
    fi
    if ! command -v ty >/dev/null; then
      uv tool install ty
    fi
    if ! command -v mise >/dev/null; then
      curl -fsSL https://mise.run | sh
    fi
    ;;
  *)
    echo "unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

# ======= SHARED CONFIG LINKS =======
link "$DOTFILES/shell/.zshenv" "$HOME/.zshenv"
link "$DOTFILES/shell/.zshrc" "$HOME/.zshrc"
link "$DOTFILES/shell/.profile" "$HOME/.profile"
link "$DOTFILES/shell/git/config" "$HOME/.config/git/config"
link "$DOTFILES/shell/mise/config.toml" "$HOME/.config/mise/config.toml"
link "$DOTFILES/shell/starship.toml" "$HOME/.config/starship.toml"
link "$DOTFILES/shell/fastfetch" "$HOME/.config/fastfetch"

link "$DOTFILES/agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link "$DOTFILES/agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
link "$DOTFILES/agents/AGENTS.md" "$HOME/.gemini/GEMINI.md"
link "$DOTFILES/agents/claude/settings.json" "$HOME/.claude/settings.json"

# ======= RUNTIMES & CLI TOOLS =======
if command -v mise >/dev/null; then
  mise install
fi

# ======= PLATFORM EXTRAS =======
case "$(uname -s)" in
  Darwin)
    link "$DOTFILES/apps/zed/settings.json" "$HOME/.config/zed/settings.json"
    link "$DOTFILES/apps/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
    ;;
  Linux)
    link "$DOTFILES/shell/environment.d/999-path.conf" "$HOME/.config/environment.d/999-path.conf"
    ZSH_BIN="$(command -v zsh)"
    if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$ZSH_BIN" ]]; then
      sudo chsh -s "$ZSH_BIN" "$USER"
      echo "default shell changed to $ZSH_BIN (open a new terminal to use it)"
    fi
    ;;
esac
