# dotfiles

polski's dotfiles — shared configs with thin bootstraps for macOS, WSL2, and Windows PowerShell 7.

## Layout

```text
├── bootstrap.sh   Cross-platform bootstrap for macOS and Ubuntu/WSL2
├── bootstrap.ps1  Windows bootstrap for PowerShell 7 (pwsh)
├── agents/        Shared coding-agent instructions, Claude settings, and first-run guide
├── apps/          Desktop app configs (firefox, vscode, zed)
├── macos/         macOS-only Brewfile
├── sbx/           Docker Sandbox (sbx) kits (claude-kit, pi-kit)
└── shell/         Shared CLI configs (.zshenv, .zshrc, .profile, environment.d/999-path.conf, Microsoft.PowerShell_profile.ps1, git/config, mise/config.toml, starship.toml, fastfetch)
```

## Setup

### macOS & WSL2 (Ubuntu)

```bash
git clone https://github.com/polskiTran/dotfiles.git ~/Github/dotfiles
~/Github/dotfiles/bootstrap.sh
```

- **macOS:** installs Homebrew + [macos/Brewfile](macos/Brewfile), links shell, agent, and desktop app configs, and runs `mise install`.
- **WSL2 (Ubuntu):** installs the lean apt stack (`zsh`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `eza`, `btop`, `fastfetch`, `libomp-dev`, `poppler-utils`, `unzip`, `curl`, `git`), `uv` (+ `ruff`, `ty`), and `mise`, links shell and agent configs, runs `mise install`, and sets `zsh` as the default shell.

### Windows (PowerShell 7)

Requires PowerShell 7 (`pwsh`) and Windows Developer Mode (for non-admin symlinks):

```powershell
git clone https://github.com/polskiTran/dotfiles.git ~/Documents/GitHub/dotfiles
~/Documents/GitHub/dotfiles/bootstrap.ps1
```

Installs `git`, `mise`, `uv` (+ `ruff`, `ty`), `eza`, `btop4win`, and `fastfetch` via `winget`, puts `mise` shims on User `PATH`, links the PowerShell 7 profile, shared configs, and agent configs, and runs `mise install`.

### Shared `mise` toolset

Across all three platforms, [shell/mise/config.toml](shell/mise/config.toml) installs `node`, `pnpm`, `bun`, `bat`, `fd`, `fzf`, `gh`, `jq`, `ripgrep`, `starship`, `zoxide`, and `agent-browser` identically.

Machine-specific shell overrides go in `~/.zshrc.local` (macOS/WSL2) or `profile.local.ps1` next to `$PROFILE` (Windows). Machine-specific Git settings (e.g. credential helpers) stay in `~/.gitconfig`.

## Adding macOS software

Add it to [macos/Brewfile](macos/Brewfile) instead of running `brew install`, then run:

```bash
brew bundle --file=macos/Brewfile
```
