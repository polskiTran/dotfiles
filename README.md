# dotfiles

polski's dotfiles — shared configs with thin platform bootstraps for macOS and WSL2.

## Layout

```text
├── agents/     Shared coding-agent instructions, Claude settings, and first-run guide
├── apps/       Desktop app configs (firefox, vscode, zed)
├── macos/      macOS-only Brewfile and bootstrap.sh
├── sbx/        Docker Sandbox (sbx) kits (claude-kit, pi-kit)
├── shell/      Shared CLI configs (.zshrc, starship.toml, fastfetch)
└── wsl/        Lean Ubuntu/WSL2 bootstrap.sh
```

## New Mac

```bash
git clone https://github.com/polskiTran/dotfiles.git ~/Documents/GitHub/dotfiles
~/Documents/GitHub/dotfiles/macos/bootstrap.sh
```

Installs everything in [macos/Brewfile](macos/Brewfile), the tools Homebrew doesn't cover, and links shell, app, and agent configs.

## New WSL2 (Ubuntu)

```bash
git clone https://github.com/polskiTran/dotfiles.git ~/Github/dotfiles
~/Github/dotfiles/wsl/bootstrap.sh
```

Installs the lean WSL CLI stack (`zsh`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `eza`, `bat`, `fzf`, `zoxide`, `fastfetch`, `libomp-dev`, `poppler-utils`, `starship`, `uv`, `ty`, `bun`, `nvm`), sets `zsh` as default shell, and links `.zshrc`, `starship.toml`, `fastfetch`, and `agents/` configs.

Machine-specific shell additions (e.g. `~/.railway/env`) go in `~/.zshrc.local` (sourced automatically by `shell/.zshrc`, untracked).

## Adding macOS software

Add it to [macos/Brewfile](macos/Brewfile) instead of running `brew install`, then run:

```bash
brew bundle --file=macos/Brewfile
```
