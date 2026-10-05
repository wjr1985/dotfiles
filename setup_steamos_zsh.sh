#!/bin/bash

set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DOTFILES_DIR/setup_steamos_common.sh"

steamos_init zsh

# Clone directly so Oh My Zsh's installer cannot change the login shell or .zshrc.
steamos_clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
custom="$HOME/.oh-my-zsh/custom"
steamos_clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$custom/plugins/zsh-syntax-highlighting"
steamos_clone https://github.com/zsh-users/zsh-autosuggestions.git "$custom/plugins/zsh-autosuggestions"
steamos_clone https://github.com/yuhonas/zsh-aliases-lsd.git "$custom/plugins/zsh-aliases-lsd"

# A wrapper loads Linux Homebrew before any repo plugins or command detection.
steamos_link "$DOTFILES_DIR/zshrc" "$HOME/.config/dotfiles/zshrc"
steamos_write "$HOME/.zshrc" <<'EOF'
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"
export ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
source "$HOME/.config/dotfiles/zshrc"
EOF

steamos_common_config
steamos_finish zsh
