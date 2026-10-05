#!/bin/bash

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# install required packages in one go (sorted alphabetically)
sudo pacman --noconfirm --needed -S htop lsd ncdu nvim prettyping starship thefuck tmux ttf-meslo-nerd zoxide zsh

# install oh-my-zsh (skip if already installed)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# install zsh plugins (skip each if already cloned)
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] || \
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] || \
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"

[ -d "$ZSH_CUSTOM/plugins/zsh-aliases-lsd" ] || \
    git clone https://github.com/yuhonas/zsh-aliases-lsd "$ZSH_CUSTOM/plugins/zsh-aliases-lsd"

# install fzf
#git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf && ~/.fzf/install

# use the repo zshrc on all Arch distributions, including CachyOS
# back up an existing regular file before replacing it
if [ -f ~/.zshrc ] && [ ! -L ~/.zshrc ]; then
    mv ~/.zshrc ~/.zshrc-bak
fi
ln -sf "$DOTFILES_DIR/zshrc" ~/.zshrc

# setup starship config
mkdir -p ~/.config
ln -sf "$DOTFILES_DIR/starship_config.toml" ~/.config/starship.toml

# setup tmux + tmux-powerline
"$DOTFILES_DIR/setup_tmux.sh"
