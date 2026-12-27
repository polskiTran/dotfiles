# ============================================================
# ZSH CONFIGURATION — macOS & WSL / Linux
# ============================================================

# ======= OPTIONAL STARTUP PROFILING =======
# Uncomment both lines to profile shell startup.
# zmodload zsh/zprof


# ======= PLATFORM & DOTFILES DETECTION =======

# Resolve the dotfiles repo root from this file (follows symlinks).
export DOTFILES="${${(%):-%x}:A:h:h}"

_is_macos=0
_is_wsl=0
[[ "$OSTYPE" == darwin* ]] && _is_macos=1
if [[ -r /proc/version && "${$(</proc/version):l}" == *microsoft* ]]; then
  _is_wsl=1
fi


# ======= ENVIRONMENT & PATH =======

# Deduplicate PATH while preserving first-match priority.
typeset -U path

# Bun
export BUN_INSTALL="$HOME/.bun"

# pnpm
if (( _is_macos )); then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi

# NVM (initialized lazily below)
export NVM_DIR="$HOME/.nvm"

# PATH priority: pnpm > local > bun > existing PATH
# pnpm 11+ puts global binaries in $PNPM_HOME/bin; older versions use $PNPM_HOME.
path=(
  "$PNPM_HOME/bin"
  "$PNPM_HOME"
  "$HOME/.local/bin"
  "$BUN_INSTALL/bin"
  $path
)

export PATH


# ======= COMPLETION SYSTEM =======

# Initialize Zsh completions with standard security checks.
autoload -Uz compinit
compinit

# Case-insensitive tab completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Bun completions
if [[ -r "$BUN_INSTALL/_bun" ]]; then
  source "$BUN_INSTALL/_bun"
fi


# ======= CLI TOOL INTEGRATIONS =======

# Starship prompt
if (( $+commands[starship] )); then
  eval "$(command starship init zsh)"
fi

# Zoxide directory navigation
if (( $+commands[zoxide] )); then
  eval "$(command zoxide init zsh)"
fi

# fzf key bindings and fuzzy completion
if (( $+commands[fzf] )); then
  source <(command fzf --zsh)
fi


# ======= FILE & DIRECTORY ALIASES =======

if (( $+commands[eza] )); then
  alias ls='eza --long --color=auto --icons=auto --no-permissions --no-user'
  alias lsa='eza --long --color=auto --icons=auto --no-permissions -alh'

  # Tree listing with configurable depth (default: 2)
  lst() {
    local depth="${1:-2}"
    eza --long --color=auto --icons=auto \
      --no-permissions -T -L "$depth"
  }
fi


# ======= SANDBOX ALIASES =======

if (( $+commands[sbx] )); then
  alias pi-new-sbx='sbx run "$DOTFILES/sbx/pi-kit/" -m 8gb'
  alias pi-sbx='sbx run "$DOTFILES/sbx/pi-kit/"'
  alias claude-new-sbx='sbx run claude --kit "$DOTFILES/sbx/claude-kit/" -m 8gb'
  alias claude-sbx='sbx run claude'
fi


# ======= LAZY NVM =======

# Load NVM only on the first invocation of Node-based CLIs so shell
# startup stays fast when Node isn't needed.

lazynvm() {
  local nvm_script="$NVM_DIR/nvm.sh"

  if [[ ! -r "$nvm_script" ]]; then
    print -u2 "NVM initialization failed: $nvm_script"
    return 1
  fi

  # Remove wrappers before sourcing to avoid recursive calls.
  unfunction nvm node npm npx pnpm agent-browser 2>/dev/null

  # Initialize NVM and its default version selection.
  source "$nvm_script" || {
    print -u2 "Failed to initialize NVM"
    return 1
  }
}

nvm() { lazynvm || return 1; nvm "$@"; }
node() { lazynvm || return 1; command node "$@"; }
npm() { lazynvm || return 1; command npm "$@"; }
npx() { lazynvm || return 1; command npx "$@"; }

# Wrap NVM-installed globals only if not already available on PATH (e.g., Homebrew pnpm on macOS).
if (( ! $+commands[pnpm] )); then
  pnpm() { lazynvm || return 1; command pnpm "$@"; }
fi
if (( ! $+commands[agent-browser] )); then
  agent-browser() { lazynvm || return 1; command agent-browser "$@"; }
fi


# ======= MACHINE-LOCAL OVERRIDES =======

if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi


# ======= STARTUP MESSAGE =======

_startup_banner() {
  local shell_info="zsh ${ZSH_VERSION}"
  local machine_info
  if (( _is_macos )); then
    machine_info="macOS ($(uname -m))"
  elif (( _is_wsl )); then
    local distro="Linux"
    if [[ -r /etc/os-release ]]; then
      local line
      while IFS= read -r line; do
        if [[ "$line" == PRETTY_NAME=* ]]; then
          distro="${${line#PRETTY_NAME=}#\"}"
          distro="${distro%\"}"
          break
        fi
      done < /etc/os-release
    fi
    machine_info="WSL2 · ${distro} ($(uname -m))"
  else
    machine_info="$(uname -s) ($(uname -m))"
  fi
  print -P "%F{8}[${shell_info} | ${machine_info} | ${HOST}]%f"
  print "keep it up. dont give up. keep going"
}
_startup_banner
unfunction _startup_banner
unset _is_macos _is_wsl


# ======= ZSH PLUGINS =======

# Source from Homebrew / apt first, falling back to ~/.zsh.
_source_first() {
  local f
  for f in "$@"; do
    if [[ -r "$f" ]]; then
      source "$f"
      return 0
    fi
  done
}

# Autosuggestions
_source_first \
  /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Syntax highlighting must remain last.
_source_first \
  /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

unfunction _source_first


# ======= OPTIONAL STARTUP PROFILING =======
# zprof

# ================= END ZSHRC =================
