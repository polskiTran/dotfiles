#!/usr/bin/env bash
# Sets up a new Mac from this repo. Safe to re-run: existing files are never replaced.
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

# ======= HOMEBREW =======
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# One failed package shouldn't stop the rest of the setup.
brew bundle --file="$DOTFILES/macos/Brewfile" || echo "warning: some Brewfile entries failed" >&2

# ======= NOT ON HOMEBREW =======
if [[ ! -d "$HOME/.nvm" ]]; then
  git clone https://github.com/nvm-sh/nvm.git "$HOME/.nvm"
  git -C "$HOME/.nvm" checkout "$(git -C "$HOME/.nvm" describe --tags --abbrev=0)"
fi

# ======= SHELL CONFIGS =======
link "$DOTFILES/shell/.zshrc" "$HOME/.zshrc"
link "$DOTFILES/shell/starship.toml" "$HOME/.config/starship.toml"
link "$DOTFILES/shell/fastfetch" "$HOME/.config/fastfetch"

# ======= APP CONFIGS =======
link "$DOTFILES/apps/zed/settings.json" "$HOME/.config/zed/settings.json"
link "$DOTFILES/apps/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"

# ======= AGENT CONFIGS =======
link "$DOTFILES/agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link "$DOTFILES/agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
link "$DOTFILES/agents/AGENTS.md" "$HOME/.gemini/GEMINI.md"
link "$DOTFILES/agents/claude/settings.json" "$HOME/.claude/settings.json"
