# ============================================================
# ZSHENV — PATH & tool roots for all Zsh invocations
# ============================================================

# Deduplicate PATH while preserving first-match priority.
typeset -U path

# pnpm
if [[ "$OSTYPE" == darwin* ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi

# Include mise shims so non-interactive shells, IDEs, git hooks, and agents
# resolve mise-managed tools (node, pnpm, bun, gh, rg, fd, jq, etc.).
# Interactive shells put direct install paths ahead of shims via `mise activate zsh`.
if [[ -d /opt/homebrew/bin ]]; then
  path=(
    "$HOME/.local/share/mise/shims"
    "$PNPM_HOME/bin"
    "$PNPM_HOME"
    "$HOME/.local/bin"
    /opt/homebrew/bin
    /opt/homebrew/sbin
    $path
  )
else
  path=(
    "$HOME/.local/share/mise/shims"
    "$PNPM_HOME/bin"
    "$PNPM_HOME"
    "$HOME/.local/bin"
    $path
  )
fi

export PATH
