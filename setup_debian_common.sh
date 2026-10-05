#!/bin/bash

set -e

# install required packages from apt (sorted alphabetically)
# callers pass their shell package as an argument
sudo apt-get update
sudo apt-get install -y ca-certificates curl fontconfig git htop lsd ncdu thefuck tmux unzip wget zoxide "$@"

# use temporary downloads so reruns do not leave numbered files behind
SETUP_TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$SETUP_TMP_DIR"' EXIT

# install neovim if missing (use the same release for both shells)
if ! command -v nvim >/dev/null 2>&1; then
    # newer Debian/Ubuntu releases renamed the FUSE 2 library
    if apt-cache show libfuse2t64 >/dev/null 2>&1; then
        sudo apt-get install -y libfuse2t64
    else
        sudo apt-get install -y libfuse2
    fi
    case "$(uname -m)" in
        x86_64) NVIM_ARCH=x86_64 ;;
        aarch64|arm64) NVIM_ARCH=arm64 ;;
        *) echo "Unsupported architecture for the Neovim AppImage" >&2; exit 1 ;;
    esac
    wget -O "$SETUP_TMP_DIR/nvim.appimage" "https://github.com/neovim/neovim/releases/download/v0.12.2/nvim-linux-$NVIM_ARCH.appimage"
    sudo install -m 755 "$SETUP_TMP_DIR/nvim.appimage" /usr/local/bin/nvim
fi

# install starship if missing
if ! command -v starship >/dev/null 2>&1; then
    curl -fsSL https://starship.rs/install.sh -o "$SETUP_TMP_DIR/install-starship.sh"
    sh "$SETUP_TMP_DIR/install-starship.sh" -y
fi

# install prettyping if missing
if ! command -v prettyping >/dev/null 2>&1; then
    wget -O "$SETUP_TMP_DIR/prettyping" https://raw.githubusercontent.com/denilsonsa/prettyping/master/prettyping
    sudo install -m 755 "$SETUP_TMP_DIR/prettyping" /usr/local/bin/prettyping
fi

# install Meslo Nerd Font if missing
if [ ! -d "$HOME/.local/share/fonts/Meslo" ]; then
    wget -O "$SETUP_TMP_DIR/Meslo.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.zip
    mkdir -p "$HOME/.local/share/fonts/Meslo"
    unzip -o "$SETUP_TMP_DIR/Meslo.zip" -d "$HOME/.local/share/fonts/Meslo"
    fc-cache -fv
fi
