# ============================================================
# PROFILE — PATH & tool roots for POSIX login shells (sh/bash)
# ============================================================
# Keeps non-Zsh login shells (agents, scripts, git hooks) aligned with shell/.zshenv.

case "$(uname -s)" in
  Darwin) export PNPM_HOME="$HOME/Library/pnpm" ;;
  *)      export PNPM_HOME="$HOME/.local/share/pnpm" ;;
esac

_prepend_path() {
  case ":${PATH:-}:" in
    *":$1:"*) ;;
    *) PATH="$1${PATH:+:$PATH}" ;;
  esac
}

if [ -d /opt/homebrew/bin ]; then
  _prepend_path /opt/homebrew/sbin
  _prepend_path /opt/homebrew/bin
fi
_prepend_path "$HOME/.local/bin"
_prepend_path "$PNPM_HOME"
_prepend_path "$PNPM_HOME/bin"
_prepend_path "$HOME/.local/share/mise/shims"
export PATH

unset -f _prepend_path

# Machine-local POSIX overrides (untracked)
if [ -r "$HOME/.profile.local" ]; then
  . "$HOME/.profile.local"
fi

# If running Bash, source ~/.bashrc (which self-guards interactive-only setup).
if [ -n "${BASH_VERSION:-}" ] && [ -r "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi
