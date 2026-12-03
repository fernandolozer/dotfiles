# Default editor
export EDITOR="nvim"
export GIT_EDITOR="$EDITOR"
export VISUAL="$EDITOR"

# XDG base dirs
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"

# PATH additions
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/bin:$PATH"

# nvm, lazy-loaded: loading nvm.sh costs ~0.5s per shell. The default Node goes on PATH
# directly (alias chain like default -> lts/* -> lts/<name> -> vX.Y.Z), and nvm.sh loads
# the first time `nvm` runs.
export NVM_DIR="$HOME/.nvm"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  () {
    local v=default
    while [[ -f "$NVM_DIR/alias/$v" ]]; do v=$(<"$NVM_DIR/alias/$v"); done
    local dirs=("$NVM_DIR"/versions/node/${v}*(N/nOn))
    (( ${#dirs} )) && export PATH="${dirs[1]}/bin:$PATH"
  }
  nvm() {
    unfunction nvm
    \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
    nvm "$@"
  }
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Wayland: enable native Wayland rendering in Firefox
export MOZ_ENABLE_WAYLAND=1

# Less colors for man pages
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'
