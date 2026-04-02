#!/usr/bin/env bash
set -euo pipefail

# ──────────────────────────────────────────────────────────────
# dotfiles-work installer
# Usage: ./install.sh [--dry-run]
# Safe to re-run — all operations are idempotent.
# ──────────────────────────────────────────────────────────────

DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

info()  { printf "\033[1;34m▸ %s\033[0m\n" "$1"; }
ok()    { printf "\033[1;32m✓ %s\033[0m\n" "$1"; }
warn()  { printf "\033[1;33m⚠ %s\033[0m\n" "$1"; }
dry()   { printf "\033[1;36m🔍 [dry-run] %s\033[0m\n" "$1"; }

run() {
  if $DRY_RUN; then
    dry "$*"
  else
    "$@"
  fi
}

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

$DRY_RUN && echo "" && warn "DRY RUN — no changes will be made" && echo ""

# ─── 1. Homebrew ──────────────────────────────────────────────
info "Checking Homebrew..."
if ! command -v brew &>/dev/null; then
  if $DRY_RUN; then
    dry "Would install Homebrew"
  else
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [ -f /opt/homebrew/bin/brew ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
  fi
else
  ok "Homebrew already installed"
fi

# ─── 2. Brew Bundle ───────────────────────────────────────────
info "Installing Homebrew packages..."
if $DRY_RUN; then
  dry "Would run: brew bundle --file=$DOTFILES_DIR/Brewfile --no-lock"
  brew bundle check --file="$DOTFILES_DIR/Brewfile" 2>&1 || true
else
  brew bundle --file="$DOTFILES_DIR/Brewfile" --no-lock
  ok "Homebrew packages installed"
fi

# ─── 3. Oh My Zsh ────────────────────────────────────────────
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

# ─── 4. Oh My Zsh Plugins ────────────────────────────────────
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

# ─── 5. Symlinks ─────────────────────────────────────────────
info "Creating symlinks..."
symlink "$DOTFILES_DIR/zsh/.zshrc"              "$HOME/.zshrc"
symlink "$DOTFILES_DIR/ghostty/config"          "$HOME/.config/ghostty/config"
symlink "$DOTFILES_DIR/starship/starship.toml"  "$HOME/.config/starship.toml"
symlink "$DOTFILES_DIR/git/.gitconfig"          "$HOME/.gitconfig"
symlink "$DOTFILES_DIR/git/.gitignore_global"   "$HOME/.gitignore_global"

# ─── 6. Local secrets file ───────────────────────────────────
if [ ! -f "$HOME/.zshrc.local" ]; then
  if $DRY_RUN; then
    dry "Would create ~/.zshrc.local with secret placeholders"
  else
    info "Creating ~/.zshrc.local for secrets..."
    cat > "$HOME/.zshrc.local" << 'EOF'
# ─── Machine-specific config & secrets ────────────────────────
# This file is sourced by .zshrc and NOT tracked by git.

# Artifact store
ARTIFACT_STORE_HOST=jfrog.g-labs.io
ARTIFACT_STORE_USER="s4sbb"
export ARTIFACT_STORE_HOST ARTIFACT_STORE_USER
artifact_store_secret() {
  export ARTIFACT_STORE_SECRET="$(security find-generic-password -a $ARTIFACT_STORE_USER -s $ARTIFACT_STORE_HOST -w)"
}

# GitHub — prefer `gh auth login` instead of a static token
# export GITHUB_API_TOKEN="..."
EOF
    ok "Created ~/.zshrc.local — add your secrets there"
  fi
else
  ok "~/.zshrc.local already exists"
fi

# ─── 7. Atuin history import ─────────────────────────────────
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
echo "  • Add secrets to ~/.zshrc.local"
echo "  • Run: atuin login (optional — sync history across machines)"
echo "  • Set Ghostty as default terminal in System Settings"
