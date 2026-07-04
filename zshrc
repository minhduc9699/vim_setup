# Enable Powerlevel10k instant prompt. Keep this close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export LANG="${LANG:-en_US.UTF-8}"
export EDITOR="nvim"
export VISUAL="nvim"
export ZSH="$HOME/.oh-my-zsh"
export work_dir="$HOME/TechKids"

path_prepend() {
  [ -d "$1" ] || return
  case ":$PATH:" in
    *":$1:"*) ;;
    *) export PATH="$1:$PATH" ;;
  esac
}

path_append() {
  [ -d "$1" ] || return
  case ":$PATH:" in
    *":$1:"*) ;;
    *) export PATH="$PATH:$1" ;;
  esac
}

path_prepend "/opt/homebrew/bin"
path_prepend "/opt/homebrew/sbin"
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.cargo/bin"
path_prepend "$HOME/.npm-global/bin"
path_prepend "$HOME/.yarn/bin"
path_prepend "$HOME/.config/yarn/global/node_modules/.bin"
path_prepend "$HOME/anaconda3/bin"
path_prepend "/Applications/Postgres.app/Contents/Versions/latest/bin"
path_prepend "/Users/ducpm/.codeium/windsurf/bin"
path_prepend "/Users/ducpm/.antigravity/antigravity/bin"
path_append "/Applications/Docker.app/Contents/Resources/bin"

if [ -r "$HOME/.local/bin/env" ]; then
  . "$HOME/.local/bin/env"
fi

ZSH_THEME="powerlevel10k/powerlevel10k"
POWERLEVEL10K_MODE="nerdfont-complete"
ZSH_COLORIZE_STYLE="paraiso-dark"

plugins=()
add_omz_plugin() {
  local plugin="$1"
  if [ -d "$ZSH/plugins/$plugin" ] || [ -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/$plugin" ]; then
    plugins+=("$plugin")
  fi
}

add_omz_plugin git
add_omz_plugin brew
add_omz_plugin macports
add_omz_plugin colorize
add_omz_plugin docker
add_omz_plugin docker-compose
add_omz_plugin copyzshell
add_omz_plugin kubectl
add_omz_plugin aws
add_omz_plugin gh
add_omz_plugin npm
add_omz_plugin uv
add_omz_plugin colored-man-pages
add_omz_plugin fancy-ctrl-z
add_omz_plugin command-not-found
add_omz_plugin zsh-autosuggestions
add_omz_plugin zsh-syntax-highlighting

if [ -s "$ZSH/oh-my-zsh.sh" ]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# oh-my-zsh switches to emacs mode while loading; restore vi mode after it.
set -o vi
if (( $+widgets[fancy-ctrl-z] )); then
  bindkey -M viins '^Z' fancy-ctrl-z
  bindkey -M vicmd '^Z' fancy-ctrl-z
fi

alias chrome='open -a "Google Chrome"'
alias connectToMindxApp='ssh mindxedu@18.139.155.160 -p 22'
alias connectToMindxData='ssh mindxedu@18.136.99.173 -p 222'
alias startMongod='mongod --dbpath /usr/local/var/mongodb/data/db --config /usr/local/etc/mongod.conf --replSet rs0'

alias v='nvim'
alias vi='nvim'
alias vim='nvim'
alias reload-zsh='source ~/.zshrc'
alias croot='cd "$work_dir"'
alias awslocal='aws --profile local --endpoint-url http://localhost:4566'
alias k='kubectl'
alias y='yazi'

command -v ccat >/dev/null 2>&1 && alias cat='ccat'
command -v cless >/dev/null 2>&1 && alias less='cless'

# oh-my-zsh defines ls/ll/la; keep modern eza aliases after it loads.
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -l --icons --group-directories-first --git'
  alias la='eza -la --icons --group-directories-first --git'
fi

[[ ! -f "$HOME/.p10k.zsh" ]] || source "$HOME/.p10k.zsh"
[[ ! -f "$HOME/.fzf.zsh" ]] || source "$HOME/.fzf.zsh"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
  . "$HOME/miniconda3/etc/profile.d/conda.sh"
elif [ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]; then
  . "$HOME/anaconda3/etc/profile.d/conda.sh"
fi

# NVM lazy loading saves startup time by loading nvm only on first Node command.
export NVM_DIR="$HOME/.nvm"

_load_nvm() {
  unset -f nvm node npm npx yarn pnpm
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
}

nvm() { _load_nvm && nvm "$@"; }
node() { _load_nvm && node "$@"; }
npm() { _load_nvm && npm "$@"; }
npx() { _load_nvm && npx "$@"; }
yarn() { _load_nvm && yarn "$@"; }
pnpm() { _load_nvm && pnpm "$@"; }

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

if [ -d /opt/vagrant/embedded/gems ]; then
  fpath=(/opt/vagrant/embedded/gems/*/gems/vagrant-*/contrib/zsh $fpath)
fi
autoload -Uz compinit && compinit

#source <(kubectl completion zsh)
autoload -Uz bashcompinit && bashcompinit
#complete -C '/usr/local/bin/aws_completer' aws
