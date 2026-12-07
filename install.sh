#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

is_installed() {
  command -v "$1" >/dev/null 2>&1
}

info() {
  printf '\n==> %s\n' "$1"
}

backup_path() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$target" "$BACKUP_DIR/"
  fi
}

link_file() {
  local source="$1"
  local target="$2"
  backup_path "$target"
  ln -s "$source" "$target"
}

brew_install() {
  local formula="$1"
  local binary="${2:-$1}"

  if is_installed "$binary"; then
    return
  fi

  if brew list --formula "$formula" >/dev/null 2>&1; then
    return
  fi

  info "Installing ${formula}"
  brew install "$formula"
}

install_homebrew() {
  if is_installed brew; then
    return
  fi

  info "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

neovim_is_supported() {
  is_installed nvim && nvim --clean --headless \
    '+lua os.exit(vim.fn.has("nvim-0.12") == 1 and 0 or 1)'
}

install_neovim() {
  if neovim_is_supported; then
    return
  fi

  info "Installing stable Neovim (0.12+)"
  if brew list --formula neovim >/dev/null 2>&1; then
    brew upgrade neovim
  else
    brew install neovim
  fi

  if ! neovim_is_supported; then
    printf 'Neovim 0.12+ is required. Check for an older nvim earlier in PATH.\n' >&2
    exit 1
  fi
}

install_macos_packages() {
  if [[ "${OSTYPE:-}" != darwin* ]]; then
    printf 'This installer is for macOS only.\n' >&2
    exit 1
  fi

  install_homebrew

  brew_install zsh zsh
  brew_install bash bash
  brew_install zsh-completions _brew
  brew_install the_silver_searcher ag
  brew_install fzf fzf
  brew_install tmux tmux
  brew_install git git
  brew_install node node
  install_neovim
  brew_install tree-sitter-cli tree-sitter
  brew_install lazygit lazygit
  brew_install ripgrep rg
  brew_install fd fd
  brew_install zoxide zoxide
  brew_install sesh sesh
  brew_install eza eza
  brew_install git-delta delta
  brew_install yazi yazi
  brew_install universal-ctags ctags
}

install_oh_my_zsh() {
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    info "Installing Oh My Zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi

  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  mkdir -p "$custom/plugins" "$custom/themes"

  [ -d "$custom/themes/powerlevel10k" ] || \
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$custom/themes/powerlevel10k"
  [ -d "$custom/plugins/zsh-autosuggestions" ] || \
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$custom/plugins/zsh-autosuggestions"
  [ -d "$custom/plugins/zsh-syntax-highlighting" ] || \
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$custom/plugins/zsh-syntax-highlighting"
}

install_tmux_plugins() {
  info "Installing tmux plugin manager"
  [ -d "$HOME/.tmux/plugins/tpm" ] || \
    git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
}

install_vim_plug() {
  info "Installing vim-plug"
  curl -fLo "$DOTFILES_DIR/vim/autoload/plug.vim" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
}

configure_delta() {
  if ! is_installed delta; then
    return
  fi

  info "Configuring git-delta"
  git config --global core.pager "delta"
  git config --global interactive.diffFilter "delta --color-only"
  git config --global delta.navigate true
  git config --global delta.side-by-side true
  git config --global delta.line-numbers true
}

link_dotfiles() {
  info "Linking dotfiles"

  link_file "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
  link_file "$DOTFILES_DIR/tmux.conf" "$HOME/.tmux.conf"
  mkdir -p "$HOME/.tmux"
  [ -f "$DOTFILES_DIR/tmux/netspeed.sh" ] && ln -sfn "$DOTFILES_DIR/tmux/netspeed.sh" "$HOME/.tmux/netspeed.sh"
  [ -f "$DOTFILES_DIR/tmux/system-stats.sh" ] && ln -sfn "$DOTFILES_DIR/tmux/system-stats.sh" "$HOME/.tmux/system-stats.sh"
  if [ -d "$HOME/.tmux/plugins/tokyo-night-tmux" ] && [ -f "$DOTFILES_DIR/tmux/tokyo-night.tmux" ]; then
    ln -sfn "$DOTFILES_DIR/tmux/tokyo-night.tmux" \
      "$HOME/.tmux/plugins/tokyo-night-tmux/tokyo-night.tmux"
  fi
  link_file "$DOTFILES_DIR/vim" "$HOME/.vim"
  link_file "$DOTFILES_DIR/vimrc" "$HOME/.vimrc"
  link_file "$DOTFILES_DIR/vimrc.bundles" "$HOME/.vimrc.bundles"

  # Keep ~/.p10k.zsh user-owned. This repo links shell config, not prompt choices.

  backup_path "$HOME/.config/nvim"
  mkdir -p "$HOME/.config/nvim"
  ln -s "$DOTFILES_DIR/vimrc" "$HOME/.config/nvim/init.vim"
  ln -s "$DOTFILES_DIR/vim/lua" "$HOME/.config/nvim/lua"
  ln -s "$DOTFILES_DIR/vim/colors" "$HOME/.config/nvim/colors"
  ln -s "$DOTFILES_DIR/vim/autoload" "$HOME/.config/nvim/autoload"
  [ -d "$DOTFILES_DIR/vim/queries" ] && ln -s "$DOTFILES_DIR/vim/queries" "$HOME/.config/nvim/queries"
  [ -d "$DOTFILES_DIR/vim/spell" ] && ln -s "$DOTFILES_DIR/vim/spell" "$HOME/.config/nvim/spell"
}

install_macos() {
  install_macos_packages
  install_oh_my_zsh
  install_tmux_plugins
  install_vim_plug
  configure_delta
  link_dotfiles

  info "Done"
  printf 'Next: nvim +PlugInstall\n'
  printf 'Then in tmux: press prefix + I to install TPM plugins.\n'
}

usage() {
  printf 'Usage: ./install.sh [--macos|--backup|--dotfiles|--help]\n'
}

case "${1:---help}" in
  --macos) install_macos ;;
  --backup)
    info "Backing up existing dotfiles"
    backup_path "$HOME/.zshrc"
    backup_path "$HOME/.tmux.conf"
    backup_path "$HOME/.vim"
    backup_path "$HOME/.vimrc"
    backup_path "$HOME/.vimrc.bundles"
    backup_path "$HOME/.config/nvim"
    ;;
  --dotfiles) link_dotfiles ;;
  --help) usage ;;
  *) usage; exit 1 ;;
esac
