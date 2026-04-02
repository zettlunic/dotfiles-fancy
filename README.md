# dotfiles-work

macOS development environment setup for iOS/multiplatform work. One command to go from a fresh Mac to a fully configured terminal.

## What's Included

| Category | Tools |
|---|---|
| **Terminal** | [Ghostty](https://ghostty.org) with catppuccin theme, splits, Nerd Font |
| **Shell** | Zsh + [Oh My Zsh](https://ohmyz.sh) + [starship](https://starship.rs) prompt |
| **History** | [atuin](https://atuin.sh) — searchable, synced shell history |
| **Navigation** | [zoxide](https://github.com/ajeetdsouza/zoxide) + [fzf-tab](https://github.com/Aloxaf/fzf-tab) |
| **Completions** | [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) + [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) |
| **Modern CLI** | [eza](https://eza.rocks) (ls), [bat](https://github.com/sharkdp/bat) (cat), [ripgrep](https://github.com/BurntSushi/ripgrep) (grep), [fzf](https://github.com/junegunn/fzf) |
| **Dev** | rbenv, nvm (lazy-loaded), openjdk@21, swiftgen, xcbeautify, sentry-cli |
| **Apps** | VS Code, Raycast, iStat Menus, Xcodes, Tuist, Copilot CLI, Claude Code |

## Quick Start

```bash
git clone git@github.com:YOUR_ORG/dotfiles-work.git ~/Projects/dotfiles-work
cd ~/Projects/dotfiles-work
./install.sh
```

Then open Ghostty.

## What `install.sh` Does

1. Installs Homebrew (if missing)
2. Installs all packages from `Brewfile`
3. Installs Oh My Zsh + plugins
4. Symlinks config files to their expected locations
5. Creates `~/.zshrc.local` for secrets (not tracked by git)
6. Imports existing zsh history into atuin

The script is **idempotent** — safe to re-run anytime.

## File Layout

```
├── install.sh              # Bootstrap script
├── Brewfile                # Homebrew packages
├── zsh/.zshrc              # → ~/.zshrc
├── ghostty/config          # → ~/.config/ghostty/config
├── starship/starship.toml  # → ~/.config/starship.toml
├── git/.gitconfig          # → ~/.gitconfig
├── git/.gitignore_global   # → ~/.gitignore_global
└── macos/defaults.sh       # macOS system prefs (optional)
```

## Secrets

Secrets live in `~/.zshrc.local` (gitignored, created by `install.sh`):

```bash
# Artifact store credentials
ARTIFACT_STORE_HOST=jfrog.g-labs.io
ARTIFACT_STORE_USER="youruser"
export ARTIFACT_STORE_HOST ARTIFACT_STORE_USER
artifact_store_secret() {
  export ARTIFACT_STORE_SECRET="$(security find-generic-password -a $ARTIFACT_STORE_USER -s $ARTIFACT_STORE_HOST -w)"
}

# GitHub — prefer `gh auth login` over static tokens
# export GITHUB_API_TOKEN="..."
```

## Key Shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl+R` | Atuin history search |
| `z <partial>` | Jump to directory (zoxide) |
| `Tab` | Fuzzy completion with preview (fzf-tab) |
| `→` | Accept autosuggestion |
| `Cmd+D` | Ghostty: split right |
| `Cmd+Shift+D` | Ghostty: split down |
| `Cmd+K` | Ghostty: clear screen |
