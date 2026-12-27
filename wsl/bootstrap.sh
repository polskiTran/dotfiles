#!/usr/bin/env bash
# Sets up a lean Ubuntu/Debian WSL2 environment from this repo.
# Safe to re-run: existing files are never replaced.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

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

# ======= APT PACKAGES =======
sudo apt-get update
sudo apt-get install -y \
  zsh zsh-autosuggestions zsh-syntax-highlighting \
  eza bat fzf zoxide fastfetch \
  libomp-dev poppler-utils \
  unzip curl git

mkdir -p "$HOME/.local/bin"
if [[ -x /usr/bin/batcat ]]; then
  ln -sfn /usr/bin/batcat "$HOME/.local/bin/bat"
fi

# ======= CLI TOOLS & RUNTIMES (NOT ON APT) =======
if ! command -v starship >/dev/null; then
  curl -sS https://starship.rs/install.sh | sh -s -- -y
fi

if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi

if ! command -v ty >/dev/null; then
  "$HOME/.local/bin/uv" tool install ty
fi

if ! command -v bun >/dev/null; then
  curl -fsSL https://bun.sh/install | bash
fi

if [[ ! -d "$HOME/.nvm" ]]; then
  git clone https://github.com/nvm-sh/nvm.git "$HOME/.nvm"
  git -C "$HOME/.nvm" checkout "$(git -C "$HOME/.nvm" describe --tags --abbrev=0)"
fi

# ======= CONFIG LINKS =======
link "$DOTFILES/shell/.zshrc" "$HOME/.zshrc"
link "$DOTFILES/shell/starship.toml" "$HOME/.config/starship.toml"
link "$DOTFILES/shell/fastfetch" "$HOME/.config/fastfetch"
link "$DOTFILES/agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link "$DOTFILES/agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
link "$DOTFILES/agents/AGENTS.md" "$HOME/.gemini/GEMINI.md"
link "$DOTFILES/agents/claude/settings.json" "$HOME/.claude/settings.json"

# ======= DEFAULT SHELL =======
ZSH_BIN="$(command -v zsh)"
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$ZSH_BIN" ]]; then
  sudo chsh -s "$ZSH_BIN" "$USER"
  echo "default shell changed to $ZSH_BIN (open a new terminal to use it)"
fi
