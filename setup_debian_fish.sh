#!/bin/bash

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# install shared tools and fish
bash "$DOTFILES_DIR/setup_debian_common.sh" fish

# install fisher, the fish plugin manager (skip if already installed)
if [ ! -f "$HOME/.config/fish/functions/fisher.fish" ]; then
    fish -c "curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"
fi

# install fish plugins
# syntax highlighting and autosuggestions are built into fish,
# and config.fish defines the lsd aliases
#fish -c "fisher install PatrickF1/fzf.fish"

# install fzf
#git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf && ~/.fzf/install

# use the repo config.fish
# back up an existing regular file before replacing it
mkdir -p ~/.config/fish
if [ -f ~/.config/fish/config.fish ] && [ ! -L ~/.config/fish/config.fish ]; then
    mv ~/.config/fish/config.fish ~/.config/fish/config.fish-bak
fi
ln -sf "$DOTFILES_DIR/config.fish" ~/.config/fish/config.fish

# setup starship config
mkdir -p ~/.config
ln -sf "$DOTFILES_DIR/starship_config.toml" ~/.config/starship.toml

# setup tmux + tmux-powerline
"$DOTFILES_DIR/setup_tmux.sh"
