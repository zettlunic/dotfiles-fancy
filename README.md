# dotfiles-work

macOS development environment setup for iOS/multiplatform work and personal use.
Use one profile per machine (`personal` or `work`) during install.

## Profiles

- `personal`: installs the shared baseline plus personal profile overlays.
- `work`: installs the shared baseline plus work-only tooling overlays.

A machine is expected to use one active profile at a time.

## Quick Start

```bash
git clone git@github.com:YOUR_ORG/dotfiles-work.git ~/Projects/dotfiles-work
cd ~/Projects/dotfiles-work
./install.sh --profile personal
```

Work machine example:

```bash
./install.sh --profile work --git-name "Your Name" --git-email "you@company.com"
```

You can also provide values through environment variables:

```bash
DOTFILES_PROFILE=work DOTFILES_GIT_NAME="Your Name" DOTFILES_GIT_EMAIL="you@company.com" ./install.sh
```

## What `install.sh` Does

1. Installs Homebrew (if missing)
2. Installs packages from shared `Brewfile`
3. Installs packages from `profiles/<profile>/Brewfile`
4. Installs the USGerman keyboard layout into `/Library/Keyboard Layouts`
5. Prepares the Android dev environment for the `work` profile
6. Restores the Stats app configuration from `stats/eu.exelban.Stats.plist`
7. Restores the SteerMouse configuration from `steermouse/` (if SteerMouse is installed)
8. Installs Oh My Zsh + plugins
9. Symlinks shared configs, profile shell config, tmux config, and command-line helpers
10. Creates `~/.gitconfig.profile` if missing
11. Creates `~/.zshrc.local` if missing
12. Imports existing zsh history into atuin

The script is idempotent and safe to re-run.

After the first keyboard layout install, add **U.S. With Umlauts via Option Key** in System Settings > Keyboard > Input Sources, then log out and back in once.

For the `work` profile, Android Studio is installed through **JetBrains Toolbox**. The installer adds Toolbox, `adb`/`fastboot`, creates `~/Library/Android/sdk`, and exports `ANDROID_HOME` plus SDK tool paths from `profiles/work/zsh/.zshrc.profile`. Open Android Studio once from Toolbox to finish SDK platform/build-tools setup.

## Public-Safe Defaults

This repository is structured to be publishable publicly:

- No personal or company tokens in tracked files
- No machine-specific usernames/paths in tracked defaults
- Git identity is stored in `~/.gitconfig.profile` (outside the repo)
- Secrets live in `~/.zshrc.local` (outside the repo)

## Prompt Theme

`starship/starship.toml` is set to the official Starship `gruvbox-rainbow` preset.

## Tmux Dev Session

`devsession [DIR]` creates (or attaches to) a default tmux development session.

- Session name: `dev` (override with `DEVSESSION_NAME`)
- Window order: `ai`, `yazi`, `git`, `sys`
- Window commands: AI launcher auto-detect, `yazi`, `lazygit`, `btop`
- Working directory: git repo root for `DIR`/current path when available, otherwise the provided/current directory
- If session exists: attaches only (does not recreate windows)

From inside tmux, run `prefix + D` to launch/attach via the keybinding in `.tmux.conf`.

## Tmux Status Bar

The status bar is driven by **erikw/tmux-powerline** with a custom **Gruvbox** theme overlay in `tmux/powerline/themes/gruvbox.sh` (symlinked into `~/.config/tmux-powerline/themes/`). Pairs with the starship `gruvbox-rainbow` preset.

Segments:

- **Left**: tmux session info, hostname, LAN IP, WAN IP, vcs branch
- **Window list (centre)**: manual names only (`prefix + ,` to rename — names persist)
- **Right**: pwd, load, battery, weather, day + ISO date + time

Plugins (managed by **TPM**, installed by `install.sh`):

- `tmux-plugins/tmux-sensible` — sane defaults
- `erikw/tmux-powerline` — segmented status bar

### Switching themes

The theme name is set in `tmux/.tmux.conf`:

```
set-environment -g TMUX_POWERLINE_THEME "gruvbox"
```

Built-in alternatives: `default` (green/orange), `bubble` (Catppuccin Macchiato pills), `base16` (inherits terminal palette). Theme overlays in `~/.config/tmux-powerline/themes/<name>.sh` take precedence over built-ins.

### Customising segments

Edit `tmux/powerline/themes/gruvbox.sh` — segment lines follow `"<segment_name> <fg> <bg> [extra]"`. The full segment catalogue lives in `~/.tmux/plugins/tmux-powerline/segments/`.

### Weather location

The weather segment uses Yahoo / OpenWeatherMap / wttr.in depending on the plugin's built-in fallback. If it shows nothing behind a corporate proxy, edit the regenerated `config.sh` and set `TMUX_POWERLINE_SEG_WEATHER_LOCATION` to a city name or lat/lon.

### Tmux key shortcuts

| Shortcut | Action |
|---|---|
| `prefix + c` | New window in current pane's path |
| `prefix + "` / `prefix + %` | Split horizontal / vertical in current path |
| `prefix + ,` | Rename current window (persists — auto-rename is off) |
| `prefix + D` | Launch / attach `devsession` for current path |
| `prefix + r` | Reload `~/.tmux.conf` |
| `prefix + [` then `v` / `y` | Begin selection / yank to macOS clipboard (vi-mode) |

## File Layout

```text
├── install.sh
├── Brewfile
├── bin/devsession
├── bin/george-atlassian-mcp
├── profiles/
│   ├── personal/
│   │   ├── Brewfile
│   │   └── zsh/.zshrc.profile
│   └── work/
│       ├── Brewfile
│       └── zsh/.zshrc.profile
├── tmux/.tmux.conf
├── zsh/.zshrc
├── ghostty/config
├── starship/starship.toml
├── stats/eu.exelban.Stats.plist
├── steermouse/
│   ├── Device.smsetting
│   └── jp.plentycom.app.SteerMouse.plist
├── git/.gitconfig
└── git/.gitignore_global
```

## Secrets and Local Overrides

- `~/.zshrc.profile`: symlinked profile-specific shell settings (`personal` or `work`)
- `~/.zshrc.local`: machine-specific secrets and local overrides
- `~/.gitconfig.profile`: machine-specific Git identity
- `george-atlassian-mcp`: work-profile Jira/Confluence MCP wrapper. It reads the
  `george-mcp-atlassian-user` and `george-mcp-atlassian-api-token` entries from
  the macOS login Keychain; its `mcp-atlassian` dependency is installed by the
  work Brewfile.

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
