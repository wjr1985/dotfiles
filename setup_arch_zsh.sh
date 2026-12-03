#!/bin/bash

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# install required packages in one go (sorted alphabetically)
sudo pacman --noconfirm --needed -S htop lsd ncdu nvim prettyping starship tmux ttf-meslo-nerd zoxide zsh

# Pin oh-my-zsh to the paths zshrc uses. A ZSH inherited from another zsh
# config (CachyOS exports ZSH=/usr/share/oh-my-zsh) makes the installer abort,
# and an inherited ZSH_CUSTOM would put plugins where zshrc never looks.
export ZSH="$HOME/.oh-my-zsh"
export ZSH_CUSTOM="$ZSH/custom"

# install oh-my-zsh (skip if already installed)
if [ ! -d "$ZSH" ]; then
    KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# install zsh plugins (skip each if already cloned)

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
