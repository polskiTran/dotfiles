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

# PATH & PNPM_HOME are defined once in shell/.zshenv. Re-source it on macOS
# because /etc/zprofile (path_helper) reorders PATH between .zshenv and .zshrc.
if (( _is_macos )) && [[ -r "$DOTFILES/shell/.zshenv" ]]; then
  source "$DOTFILES/shell/.zshenv"
fi


# ======= SHELL OPTIONS & KEYBINDINGS =======

setopt AUTO_CD
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS

# Default editor for Ctrl-X Ctrl-E (avoid 'vi' so Zsh stays in Emacs keymap)
: "${EDITOR:=nano}"
export EDITOR

# Prefix-filtered Up/Down history search (normal & application cursor modes)
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Word navigation (Ctrl+Left / Ctrl+Right)
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Open current command line in $EDITOR (Ctrl-X Ctrl-E)
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line


# ======= COMPLETION SYSTEM =======

# Populate LS_COLORS on Linux so completion menus color file types
if (( $+commands[dircolors] )); then
  eval "$(command dircolors -b)"
fi

# Initialize Zsh completions with standard security checks.
autoload -Uz compinit
compinit

# Case-insensitive tab completion with interactive arrow-key menu
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"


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


# ======= MACHINE-LOCAL OVERRIDES =======
# Sourced before `mise activate` so machine-local PATH changes (e.g. ~/.railway/env)
# don't invalidate mise's initial PATH snapshot and trigger a duplicate hook on precmd.

if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi


# ======= CLI TOOL INTEGRATIONS =======

# mise runtime & CLI manager (puts direct install paths ahead of shims)
if (( $+commands[mise] )); then
  eval "$(command mise activate zsh)"
fi

# Starship prompt (skip under TERM=dumb, e.g. IDE / agent environment probes)
if [[ "$TERM" != dumb ]] && (( $+commands[starship] )); then
  eval "$(command starship init zsh)"
fi

# Zoxide directory navigation
if (( $+commands[zoxide] )); then
  eval "$(command zoxide init zsh)"
fi

# fzf key bindings and fuzzy completion (fd search + bat/eza previews)
if (( $+commands[fzf] )); then
  if (( $+commands[fd] )); then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
  fi
  if (( $+commands[bat] )); then
    export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :200 {}'"
  fi
  if (( $+commands[eza] )); then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=auto {}'"
  fi
  source <(command fzf --zsh)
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
if [[ -t 1 && "$TERM" != dumb ]]; then
  _startup_banner
fi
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
