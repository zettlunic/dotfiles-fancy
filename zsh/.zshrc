# ─── Oh My Zsh ────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""  # disabled — using starship prompt instead
COMPLETION_WAITING_DOTS="true"
# fzf-tab must be loaded BEFORE autosuggestions and syntax-highlighting
plugins=(
  git
  fzf-tab
  zsh-autosuggestions
  zsh-syntax-highlighting
)
source "$ZSH/oh-my-zsh.sh"

# ─── History (managed by atuin) ───────────────────────────────
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# ─── Environment ──────────────────────────────────────────────
export GEM_HOME="$HOME/.gem"
export RBENV_ROOT="$HOME/.rbenv"
export PATH="$GEM_HOME/bin:$HOME/.rbenv/bin:$PATH"

# ─── Tool init (fast ones only — lazy-load the rest) ──────────
eval "$(rbenv init - --no-rehash)"
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
eval "$(atuin init zsh)"
source <(fzf --zsh)

# ─── Lazy-loaded: nvm ─────────────────────────────────────────
export NVM_DIR="$HOME/.nvm"
lazy_nvm() {
  unset -f nvm node npm npx
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}
nvm() { lazy_nvm; nvm "$@"; }
node() { lazy_nvm; node "$@"; }
npm() { lazy_nvm; npm "$@"; }
npx() { lazy_nvm; npx "$@"; }

# ─── Aliases ──────────────────────────────────────────────────
# Navigation
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."
alias -- -="cd -"

# Shortcuts
alias o="open"
alias oo="open ."
alias up="ping 8.8.8.8"

# Modern replacements
alias ls="eza --icons"
alias ll="eza -l --icons --git"
alias la="eza -la --icons"
alias tree="eza --tree --icons"
alias cat="bat --paging=never"

# Utilities
alias sudo='sudo '
alias gurl="curl --compressed"
alias vs='open -a /Applications/Visual\ Studio\ Code.app'
alias cleardd='rm -rf ~/Library/Developer/Xcode/DerivedData/*'

# ─── fzf-tab config ──────────────────────────────────────────
zstyle ':fzf-tab:*' fzf-flags --height=40% --layout=reverse --border
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons --color=always $realpath'
zstyle ':fzf-tab:complete:z:*' fzf-preview 'eza -1 --icons --color=always $realpath'

# ─── Profile overrides (selected by install.sh) ──────────────
[[ -f ~/.zshrc.profile ]] && source ~/.zshrc.profile

# ─── Local overrides (secrets, machine-specific) ──────────────
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
export PATH="$HOME/.local/bin:$PATH"
export PATH="$GEM_HOME/bin:$PATH"
