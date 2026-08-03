#!/usr/bin/env bash
set -euo pipefail

# ──────────────────────────────────────────────────────────────
# dotfiles installer
# Usage: ./install.sh --profile <personal|work> [--git-name ...] [--git-email ...] [--dry-run]
# Safe to re-run — all operations are idempotent.
# ──────────────────────────────────────────────────────────────

DRY_RUN=false
PROFILE="${DOTFILES_PROFILE:-}"
GIT_NAME="${DOTFILES_GIT_NAME:-}"
GIT_EMAIL="${DOTFILES_GIT_EMAIL:-}"

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

usage() {
  cat <<'USAGE'
Usage:
  ./install.sh --profile <personal|work> [options]

Options:
  --profile <name>      Required. One of: personal, work
  --git-name <name>     Optional. Writes user.name to ~/.gitconfig.profile
  --git-email <email>   Optional. Writes user.email to ~/.gitconfig.profile
  --dry-run             Print actions without applying changes
  -h, --help            Show this help

Environment variable fallbacks:
  DOTFILES_PROFILE
  DOTFILES_GIT_NAME
  DOTFILES_GIT_EMAIL
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      ;;
    --profile)
      [[ $# -ge 2 ]] || {
        echo "Error: --profile requires a value"
        usage
        exit 1
      }
      PROFILE="$2"
      shift
      ;;
    --profile=*)
      PROFILE="${1#*=}"
      ;;
    --git-name)
      [[ $# -ge 2 ]] || {
        echo "Error: --git-name requires a value"
        usage
        exit 1
      }
      GIT_NAME="$2"
      shift
      ;;
    --git-name=*)
      GIT_NAME="${1#*=}"
      ;;
    --git-email)
      [[ $# -ge 2 ]] || {
        echo "Error: --git-email requires a value"
        usage
        exit 1
      }
      GIT_EMAIL="$2"
      shift
      ;;
    --git-email=*)
      GIT_EMAIL="${1#*=}"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option '$1'"
      usage
      exit 1
      ;;
  esac
  shift
done

case "$PROFILE" in
  personal|work)
    ;;
  *)
    echo "Error: --profile is required and must be one of: personal, work"
    usage
    exit 1
    ;;
esac

PROFILE_DIR="$DOTFILES_DIR/profiles/$PROFILE"
PROFILE_BREWFILE="$PROFILE_DIR/Brewfile"
PROFILE_ZSHRC="$PROFILE_DIR/zsh/.zshrc.profile"
GIT_PROFILE_FILE="$HOME/.gitconfig.profile"
DOTFILES_PROFILE_MARKER="$HOME/.config/dotfiles/profile"
USGERMAN_KEYBOARD_LAYOUT_URL="https://hci.rwth-aachen.de/get-attachment/2764?fallback=/files/migrated/files/USGerman-Keyboard-Layout-0.98-Retina.zip&filename=USGerman%20Keyboard%20Layout%200.98%20Retina.zip"
USGERMAN_KEYBOARD_LAYOUTS_DIR="/Library/Keyboard Layouts"
USGERMAN_KEYBOARD_LAYOUT_DEST="$USGERMAN_KEYBOARD_LAYOUTS_DIR/Roman.bundle"
ANDROID_SDK_DIR="$HOME/Library/Android/sdk"
JETBRAINS_TOOLBOX_APP="/Applications/JetBrains Toolbox.app"
STATS_PLIST="$DOTFILES_DIR/stats/eu.exelban.Stats.plist"
STEERMOUSE_SETTING="$DOTFILES_DIR/steermouse/Device.smsetting"
STEERMOUSE_PLIST="$DOTFILES_DIR/steermouse/jp.plentycom.app.SteerMouse.plist"
STEERMOUSE_SUPPORT_DIR="$HOME/Library/Application Support/SteerMouse & CursorSense"
STEERMOUSE_AGENT="jp.plentycom.boa.SteerMouse"

[[ -f "$PROFILE_BREWFILE" ]] || {
  echo "Error: missing profile Brewfile at $PROFILE_BREWFILE"
  exit 1
}
[[ -f "$PROFILE_ZSHRC" ]] || {
  echo "Error: missing profile zsh file at $PROFILE_ZSHRC"
  exit 1
}

info()  { printf "\033[1;34m▸ %s\033[0m\n" "$1"; }
ok()    { printf "\033[1;32m✓ %s\033[0m\n" "$1"; }
warn()  { printf "\033[1;33m⚠ %s\033[0m\n" "$1"; }
dry()   { printf "\033[1;36m🔍 [dry-run] %s\033[0m\n" "$1"; }

symlink() {
  local src="$1" dst="$2"
  if $DRY_RUN; then
    if [ -L "$dst" ]; then
      dry "Would re-link $dst → $src"
    elif [ -e "$dst" ]; then
      dry "Would backup $dst → ${dst}.backup then link → $src"
    else
      dry "Would link $dst → $src"
    fi
    return
  fi
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    mv "$dst" "${dst}.backup"
    warn "Backed up existing $dst → ${dst}.backup"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  ok "Linked $dst → $src"
}

default_email_for_profile() {
  case "$1" in
    work) echo "you@company.com" ;;
    *) echo "you@example.com" ;;
  esac
}

ensure_git_profile() {
  local default_email
  default_email="$(default_email_for_profile "$PROFILE")"

  if [ -f "$GIT_PROFILE_FILE" ]; then
    if ! grep -q "Git identity for the '$PROFILE' profile" "$GIT_PROFILE_FILE" 2>/dev/null; then
      warn "$GIT_PROFILE_FILE exists and may not match profile '$PROFILE'. Review it before committing."
    fi
    ok "$GIT_PROFILE_FILE already exists"
    return
  fi

  if $DRY_RUN; then
    dry "Would create $GIT_PROFILE_FILE for profile '$PROFILE'"
    return
  fi

  info "Creating $GIT_PROFILE_FILE..."
  {
    echo "# Git identity for the '$PROFILE' profile"
    echo "[user]"

    if [[ -n "$GIT_NAME" ]]; then
      printf "    name = %s\n" "$GIT_NAME"
    else
      echo "    # name = Your Name"
    fi

    if [[ -n "$GIT_EMAIL" ]]; then
      printf "    email = %s\n" "$GIT_EMAIL"
    else
      printf "    # email = %s\n" "$default_email"
    fi

    if [[ "$PROFILE" == "work" ]]; then
      echo ""
      echo "[filter \"lfs\"]"
      echo "    clean = git-lfs clean -- %f"
      echo "    smudge = git-lfs smudge -- %f"
      echo "    process = git-lfs filter-process"
      echo "    required = true"
    fi
  } > "$GIT_PROFILE_FILE"

  chmod 600 "$GIT_PROFILE_FILE"

  if [[ -z "$GIT_NAME" || -z "$GIT_EMAIL" ]]; then
    warn "Update $GIT_PROFILE_FILE before committing (missing name/email)."
  else
    ok "Created $GIT_PROFILE_FILE"
  fi
}

install_usgerman_keyboard_layout() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    warn "Skipping USGerman keyboard layout because this is not macOS."
    return
  fi

  if [ -f "$USGERMAN_KEYBOARD_LAYOUT_DEST/Contents/Resources/USGerman.keylayout" ]; then
    ok "USGerman keyboard layout already installed"
    return
  fi

  if [ -e "$USGERMAN_KEYBOARD_LAYOUT_DEST" ]; then
    warn "$USGERMAN_KEYBOARD_LAYOUT_DEST exists but does not look like USGerman; skipping to avoid overwriting it."
    return
  fi

  if $DRY_RUN; then
    dry "Would download USGerman keyboard layout and install Roman.bundle into $USGERMAN_KEYBOARD_LAYOUTS_DIR"
    return
  fi

  local tmp_dir zip_file unzip_dir bundle_src
  tmp_dir="$(mktemp -d)"
  zip_file="$tmp_dir/usgerman-keyboard-layout.zip"
  unzip_dir="$tmp_dir/unzip"

  if ! (
    set -euo pipefail
    mkdir -p "$unzip_dir"
    curl -fL --retry 3 --output "$zip_file" "$USGERMAN_KEYBOARD_LAYOUT_URL"
    unzip -q "$zip_file" -d "$unzip_dir"
    bundle_src="$(find "$unzip_dir" -path "*/__MACOSX/*" -prune -o -type d -name "Roman.bundle" -print -quit)"
    if [[ -z "$bundle_src" ]]; then
      echo "Error: downloaded USGerman archive did not contain Roman.bundle"
      exit 1
    fi

    if [ "$(id -u)" -eq 0 ]; then
      mkdir -p "$USGERMAN_KEYBOARD_LAYOUTS_DIR"
      ditto "$bundle_src" "$USGERMAN_KEYBOARD_LAYOUT_DEST"
    else
      sudo mkdir -p "$USGERMAN_KEYBOARD_LAYOUTS_DIR"
      sudo ditto "$bundle_src" "$USGERMAN_KEYBOARD_LAYOUT_DEST"
    fi
  ); then
    rm -rf "$tmp_dir"
    exit 1
  fi

  rm -rf "$tmp_dir"
  ok "Installed USGerman keyboard layout"
  warn "Log out and back in, then add 'U.S. With Umlauts via Option Key' in System Settings > Keyboard > Input Sources."
}

ensure_android_dev_environment() {
  if [[ "$PROFILE" != "work" ]]; then
    return
  fi

  if [[ "$(uname -s)" != "Darwin" ]]; then
    warn "Skipping Android dev environment checks because this is not macOS."
    return
  fi

  if $DRY_RUN; then
    dry "Would create Android SDK directory at $ANDROID_SDK_DIR"
    return
  fi

  mkdir -p "$ANDROID_SDK_DIR"
  ok "Android SDK directory ready at $ANDROID_SDK_DIR"

  if command -v adb &>/dev/null && command -v fastboot &>/dev/null; then
    ok "Android platform tools available"
  else
    warn "Android platform tools are not available in this shell yet; open a new terminal after brew bundle finishes."
  fi

  if [ -d "$JETBRAINS_TOOLBOX_APP" ]; then
    ok "JetBrains Toolbox installed"
  else
    warn "JetBrains Toolbox is not installed yet; rerun brew bundle or install it before installing Android Studio."
  fi

  if [ -d "$ANDROID_SDK_DIR/platforms" ] && [ -d "$ANDROID_SDK_DIR/build-tools" ]; then
    ok "Android SDK platforms/build-tools detected"
  else
    warn "Open Android Studio from JetBrains Toolbox once to finish SDK platform and build-tools setup."
  fi
}

configure_stats_app() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    warn "Skipping Stats config because this is not macOS."
    return
  fi

  if [ ! -f "$STATS_PLIST" ]; then
    warn "Missing Stats preferences at $STATS_PLIST; skipping."
    return
  fi

  # Restore the full Stats configuration (enabled modules, widgets, colors,
  # menu-bar layout) from the checked-in plist. This also carries the network
  # module's "process based" reader: the default "interface based" reader takes
  # download throughput from the physical interface's inbound byte counter
  # (ifi_ibytes), which a network filter extension (Microsoft Defender / Trellix
  # on the corporate build) never increments — so Stats shows a constant 0 for
  # download. The process-based reader uses per-process accounting and works.
  if $DRY_RUN; then
    dry "Would import Stats preferences from $STATS_PLIST (restarting Stats if running)"
    return
  fi

  # Stats persists its in-memory prefs on quit, which would clobber the import.
  # Quit it first (if running), import, then relaunch.
  local was_running=false
  if pgrep -x Stats >/dev/null 2>&1; then
    was_running=true
    osascript -e 'quit app "Stats"' >/dev/null 2>&1 || true
    for _ in 1 2 3 4 5; do
      pgrep -x Stats >/dev/null 2>&1 || break
      sleep 0.3
    done
    pkill -x Stats >/dev/null 2>&1 || true
  fi

  defaults import eu.exelban.Stats "$STATS_PLIST"
  ok "Imported Stats preferences from dotfiles"

  if [ -d "/Applications/Stats.app" ] && { $was_running || true; }; then
    open -a Stats >/dev/null 2>&1 || true
    ok "Launched Stats"
  fi
}

configure_steermouse() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    warn "Skipping SteerMouse config because this is not macOS."
    return
  fi

  if [ ! -d "/Applications/SteerMouse.app" ]; then
    warn "SteerMouse.app not installed; skipping config restore."
    return
  fi

  if [ ! -f "$STEERMOUSE_SETTING" ]; then
    warn "Missing SteerMouse settings at $STEERMOUSE_SETTING; skipping."
    return
  fi

  # Restore the SteerMouse button/behaviour configuration. The real settings
  # (button assignments, cursor/scroll speed, per-device profiles) live in a
  # CoreData store at "Device.smsetting" inside the Application Support folder,
  # not in the preferences plist — the plist only holds window positions and
  # the chording table layout. We restore both: the CoreData store by copying
  # the file, and the plist via `defaults import`.
  if $DRY_RUN; then
    dry "Would copy $STEERMOUSE_SETTING → $STEERMOUSE_SUPPORT_DIR/Device.smsetting"
    [ -f "$STEERMOUSE_PLIST" ] && dry "Would import SteerMouse preferences from $STEERMOUSE_PLIST"
    dry "Would restart the SteerMouse engine ($STEERMOUSE_AGENT) to pick up the config"
    return
  fi

  # The SteerMouse engine (the "SteerMouse Manager" login item) holds the
  # settings in memory and rewrites the store, so stop it before restoring.
  local agent_plist="$HOME/Library/LaunchAgents/${STEERMOUSE_AGENT}.plist"
  local gui="gui/$(id -u)"
  local was_loaded=false
  if launchctl print "$gui/$STEERMOUSE_AGENT" >/dev/null 2>&1; then
    was_loaded=true
    launchctl bootout "$gui/$STEERMOUSE_AGENT" >/dev/null 2>&1 || true
  fi
  pkill -f "SteerMouse Manager" >/dev/null 2>&1 || true

  mkdir -p "$STEERMOUSE_SUPPORT_DIR"
  cp "$STEERMOUSE_SETTING" "$STEERMOUSE_SUPPORT_DIR/Device.smsetting"
  ok "Restored SteerMouse settings (Device.smsetting) from dotfiles"

  if [ -f "$STEERMOUSE_PLIST" ]; then
    defaults import jp.plentycom.app.SteerMouse "$STEERMOUSE_PLIST"
    ok "Imported SteerMouse preferences from dotfiles"
  fi

  # Restart the engine so the restored config takes effect immediately.
  if $was_loaded && [ -f "$agent_plist" ]; then
    launchctl bootstrap "$gui" "$agent_plist" >/dev/null 2>&1 || true
    ok "Restarted SteerMouse engine"
  fi
}

$DRY_RUN && echo "" && warn "DRY RUN — no changes will be made" && echo ""
info "Selected profile: $PROFILE"
if [ -f "$DOTFILES_PROFILE_MARKER" ]; then
  PREVIOUS_PROFILE="$(tr -d '[:space:]' < "$DOTFILES_PROFILE_MARKER" 2>/dev/null || true)"
  if [[ -n "${PREVIOUS_PROFILE:-}" && "$PREVIOUS_PROFILE" != "$PROFILE" ]]; then
    warn "Profile switch detected: $PREVIOUS_PROFILE → $PROFILE. Review ~/.gitconfig.profile and ~/.zshrc.local."
  fi
fi

# ─── 1. Homebrew ──────────────────────────────────────────────
info "Checking Homebrew..."
if command -v brew &>/dev/null; then
  ok "Homebrew already installed"
else
  if $DRY_RUN; then
    dry "Would install Homebrew"
  else
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [ -f /opt/homebrew/bin/brew ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
  fi
fi

# ─── 1b. Proxy CA bundle (work profile) ──────────────────────
# The corporate proxy does TLS interception, so `brew bundle` — which shells out
# to `code --install-extension` — needs Node to trust the proxy root CAs, or the
# extension installs fail with "self signed certificate in certificate chain".
# Build the bundle from the System keychain and export it before brew bundle runs.
if [[ "$PROFILE" == "work" ]]; then
  info "Exporting proxy CA bundle for Node..."
  PROXY_CA_BUNDLE="$HOME/.config/certs/proxy-ca.pem"
  if $DRY_RUN; then
    dry "Would run: $DOTFILES_DIR/bin/export-proxy-ca"
  elif "$DOTFILES_DIR/bin/export-proxy-ca"; then
    export NODE_EXTRA_CA_CERTS="$PROXY_CA_BUNDLE"
    ok "Node will trust proxy CAs via NODE_EXTRA_CA_CERTS"
  else
    warn "Could not export proxy CAs from the keychain; brew bundle extension installs may fail with self-signed certificate errors."
  fi

  # The work Brewfile installs from the third-party atlassian/acli tap, which
  # modern Homebrew refuses to load until it is explicitly trusted. Trust it
  # up front so brew bundle does not abort on "untrusted tap".
  if $DRY_RUN; then
    dry "Would run: brew tap atlassian/acli && brew trust atlassian/acli"
  elif command -v brew &>/dev/null; then
    info "Trusting atlassian/acli tap..."
    brew tap atlassian/acli >/dev/null 2>&1 || true
    if brew trust atlassian/acli >/dev/null 2>&1; then
      ok "Trusted atlassian/acli tap"
    else
      warn "Could not trust atlassian/acli tap; the acli formula may fail to install."
    fi
  fi
fi

# ─── 2. Brew Bundle ───────────────────────────────────────────
info "Installing Homebrew packages..."
if ! command -v brew &>/dev/null; then
  warn "Skipping brew bundle because Homebrew is not available in this shell."
elif $DRY_RUN; then
  dry "Would run: brew bundle --file=$DOTFILES_DIR/Brewfile"
  dry "Would run: brew bundle --file=$PROFILE_BREWFILE"
else
  brew bundle --file="$DOTFILES_DIR/Brewfile"
  brew bundle --file="$PROFILE_BREWFILE"
  ok "Homebrew packages installed"
fi

# ─── 3. USGerman keyboard layout ──────────────────────────────
info "Checking USGerman keyboard layout..."
install_usgerman_keyboard_layout

# ─── 4. Android dev environment ───────────────────────────────
if [[ "$PROFILE" == "work" ]]; then
  info "Checking Android dev environment..."
  ensure_android_dev_environment
fi

# ─── 4b. Stats app configuration ─────────────────────────────
info "Configuring Stats app..."
configure_stats_app

# ─── 4c. SteerMouse configuration ────────────────────────────
info "Configuring SteerMouse..."
configure_steermouse

# ─── 5. Oh My Zsh ────────────────────────────────────────────
info "Checking Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  if $DRY_RUN; then
    dry "Would install Oh My Zsh"
  else
    info "Installing Oh My Zsh..."
    RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
else
  ok "Oh My Zsh already installed"
fi

# ─── 6. Oh My Zsh Plugins ────────────────────────────────────
ZSH_CUSTOM="${ZSH_CUSTOM:-${HOME}/.oh-my-zsh/custom}"

plugin_names=("zsh-autosuggestions" "zsh-syntax-highlighting" "fzf-tab")
plugin_urls=(
  "https://github.com/zsh-users/zsh-autosuggestions"
  "https://github.com/zsh-users/zsh-syntax-highlighting"
  "https://github.com/Aloxaf/fzf-tab"
)

for i in "${!plugin_names[@]}"; do
  name="${plugin_names[$i]}"
  url="${plugin_urls[$i]}"
  plugin_dir="$ZSH_CUSTOM/plugins/$name"
  if [ ! -d "$plugin_dir" ]; then
    if $DRY_RUN; then
      dry "Would clone $name from $url"
    else
      info "Cloning $name..."
      git clone --depth=1 "$url" "$plugin_dir"
      ok "$name installed"
    fi
  else
    ok "$name already installed"
  fi
done

# ─── 7. TPM (Tmux Plugin Manager) ────────────────────────────
info "Checking TPM..."
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
  if $DRY_RUN; then
    dry "Would clone TPM into $TPM_DIR"
  else
    info "Cloning TPM..."
    git clone --depth=1 https://github.com/tmux-plugins/tpm "$TPM_DIR"
    ok "TPM installed"
  fi
else
  ok "TPM already installed"
fi

# ─── 8. Symlinks ─────────────────────────────────────────────
info "Creating symlinks..."
symlink "$DOTFILES_DIR/zsh/.zshrc"              "$HOME/.zshrc"
symlink "$PROFILE_ZSHRC"                        "$HOME/.zshrc.profile"
symlink "$DOTFILES_DIR/ghostty/config"          "$HOME/.config/ghostty/config"
symlink "$DOTFILES_DIR/starship/starship.toml"  "$HOME/.config/starship.toml"
symlink "$DOTFILES_DIR/git/.gitconfig"          "$HOME/.gitconfig"
symlink "$DOTFILES_DIR/git/.gitignore_global"   "$HOME/.gitignore_global"
symlink "$DOTFILES_DIR/tmux/.tmux.conf"         "$HOME/.tmux.conf"
symlink "$DOTFILES_DIR/tmux/powerline/themes/gruvbox.sh" \
        "$HOME/.config/tmux-powerline/themes/gruvbox.sh"
symlink "$DOTFILES_DIR/bin/devsession"          "$HOME/.local/bin/devsession"
if [[ "$PROFILE" == "work" ]]; then
  symlink "$DOTFILES_DIR/bin/george-atlassian-mcp" \
          "$HOME/.local/bin/george-atlassian-mcp"
fi

if $DRY_RUN; then
  dry "Would write profile marker to $DOTFILES_PROFILE_MARKER"
else
  mkdir -p "$(dirname "$DOTFILES_PROFILE_MARKER")"
  printf "%s\n" "$PROFILE" > "$DOTFILES_PROFILE_MARKER"
  ok "Wrote profile marker to $DOTFILES_PROFILE_MARKER"
fi

# ─── 9. Tmux plugin install (TPM bootstrap) ──────────────────
info "Installing tmux plugins..."
if $DRY_RUN; then
  dry "Would run TPM install_plugins"
elif [ -x "$TPM_DIR/bin/install_plugins" ]; then
  "$TPM_DIR/bin/install_plugins" >/dev/null 2>&1 || warn "TPM install_plugins exited non-zero (run tmux + prefix+I manually if needed)"
  ok "Tmux plugins installed"
else
  warn "TPM not available — skipping plugin install"
fi

# ─── 10. Git profile file ────────────────────────────────────
ensure_git_profile

# ─── 11. Local secrets file ──────────────────────────────────
if [ ! -f "$HOME/.zshrc.local" ]; then
  if $DRY_RUN; then
    dry "Would create ~/.zshrc.local with secret placeholders"
  else
    info "Creating ~/.zshrc.local for secrets..."
    cat > "$HOME/.zshrc.local" << 'LOCAL_EOF'
# ─── Machine-specific config & secrets ────────────────────────
# This file is sourced by .zshrc and NOT tracked by git.

# Example artifact store credentials
# ARTIFACT_STORE_HOST=artifact.example.com
# ARTIFACT_STORE_USER="youruser"
# export ARTIFACT_STORE_HOST ARTIFACT_STORE_USER
# artifact_store_secret() {
#   export ARTIFACT_STORE_SECRET="$(security find-generic-password -a $ARTIFACT_STORE_USER -s $ARTIFACT_STORE_HOST -w)"
# }

# GitHub — prefer `gh auth login` instead of a static token
# export GITHUB_API_TOKEN="..."
LOCAL_EOF
    ok "Created ~/.zshrc.local — add your machine secrets there"
  fi
else
  ok "~/.zshrc.local already exists"
fi

# ─── 12. Atuin history import ────────────────────────────────
info "Checking atuin history..."
if command -v atuin &>/dev/null; then
  if ATUIN_COUNT=$(atuin history list --cmd-only 2>/dev/null | wc -l | awk '{print $1+0}') && [ "${ATUIN_COUNT:-0}" -gt 10 ]; then
    ok "Atuin already has $ATUIN_COUNT entries"
  else
    if $DRY_RUN; then
      dry "Would import zsh history into atuin"
    else
      info "Importing zsh history into atuin..."
      atuin import zsh 2>/dev/null || true
      ok "History imported"
    fi
  fi
fi

# ─── Done ─────────────────────────────────────────────────────
echo ""
ok "All done! Open a new Ghostty window to enjoy your setup."
echo ""
info "Next steps:"
echo "  • Confirm ~/.gitconfig.profile has correct identity"
echo "  • Add secrets to ~/.zshrc.local"
echo "  • Run: atuin login (optional — sync history across machines)"
echo "  • Select 'U.S. With Umlauts via Option Key' in System Settings > Keyboard > Input Sources, then log out and back in"
if [[ "$PROFILE" == "work" ]]; then
  echo "  • Install/open Android Studio from JetBrains Toolbox and finish SDK setup"
fi
echo "  • Set Ghostty as default terminal in System Settings"
