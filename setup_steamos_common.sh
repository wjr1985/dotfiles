#!/bin/bash

# Shared helpers for setup_steamos_{fish,zsh}.sh; source this file.

steamos_init() {
    if (( EUID == 0 )); then
        echo "Run this script as your normal SteamOS user, without sudo." >&2
        exit 1
    fi
    if ! grep -Eq '^ID=("steamos"|steamos)$' /etc/os-release; then
        echo "This setup is intended for SteamOS." >&2
        exit 1
    fi
    local tool
    for tool in curl git unzip; do
        if ! command -v "$tool" >/dev/null; then
            echo "Required SteamOS tool missing: $tool" >&2
            exit 1
        fi
    done

    STEAMOS_TMP=$(mktemp -d)
    trap 'rm -rf -- "$STEAMOS_TMP"' EXIT
    BREW=/home/linuxbrew/.linuxbrew/bin/brew
    if [[ ! -x "$BREW" ]]; then
        echo "Installing Homebrew under /home/linuxbrew (may request your sudo password)."
        curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh \
            -o "$STEAMOS_TMP/install-homebrew.sh"
        /bin/bash "$STEAMOS_TMP/install-homebrew.sh"
    fi
    eval "$("$BREW" shellenv bash)"
    # Require bottles so a missing package cannot trigger a build against SteamOS headers.
    "$BREW" install --force-bottle "$1" bat fzf htop lsd ncdu neovim prettyping starship tmux zoxide
}

# Preserve files, directories, and dangling symlinks; repeated runs keep valid links.
steamos_backup() {
    local target=$1 backup
    if [[ -e "$target" || -L "$target" ]]; then
        backup="${target}.bak.$(date +%Y%m%d-%H%M%S).$$"
        mv -- "$target" "$backup"
        printf 'Backed up %s to %s\n' "$target" "$backup"
    fi
}

steamos_link() {
    local source=$1 target=$2
    if [[ -L "$target" && $(readlink -- "$target") == "$source" ]]; then
        return
    fi
    mkdir -p -- "$(dirname -- "$target")"
    steamos_backup "$target"
    ln -s -- "$source" "$target"
}

steamos_write() {
    local target=$1
    cat > "$STEAMOS_TMP/config"
    if [[ -f "$target" ]] && cmp -s "$STEAMOS_TMP/config" "$target"; then
        return
    fi
    mkdir -p -- "$(dirname -- "$target")"
    steamos_backup "$target"
    cp -- "$STEAMOS_TMP/config" "$target"
}

steamos_clone() {
    local url=$1 target=$2
    if [[ -d "$target/.git" ]]; then
        return
    fi
    if [[ -e "$target" || -L "$target" ]]; then
        echo "Cannot clone into existing non-git path: $target" >&2
        exit 1
    fi
    git clone --depth 1 "$url" "$target"
}

steamos_common_config() {
    steamos_link "$DOTFILES_DIR/starship_config.toml" "$HOME/.config/starship.toml"

    # Install fonts per user: Homebrew font casks are macOS-only.
    local fonts="$HOME/.local/share/fonts/MesloNerdFont"
    if [[ ! -f "$fonts/MesloLGSNerdFont-Regular.ttf" ]]; then
        curl -fL https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/Meslo.zip \
            -o "$STEAMOS_TMP/Meslo.zip"
        mkdir -p "$fonts"
        unzip -o -q "$STEAMOS_TMP/Meslo.zip" '*.ttf' -d "$fonts"
    fi
    if command -v fc-cache >/dev/null; then
        fc-cache -f "$fonts"
    fi

    steamos_link "$DOTFILES_DIR/tmux.conf" "$HOME/.tmux.conf"
    steamos_clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    local file
    for file in config.sh themes/nord.sh segments/keyboard_hints.sh segments/prefix_indicator.sh; do
        steamos_link "$DOTFILES_DIR/tmux-powerline/$file" "$HOME/.config/tmux-powerline/$file"
    done
}

steamos_finish() {
    printf '\nSetup complete. Start your shell with: %s/bin/%s\n' "$HOMEBREW_PREFIX" "$1"
    echo "For new Konsole tabs, set that full path as your profile's Command."
    echo "Select MesloLGS Nerd Font in the profile's Appearance settings."
    echo "Open tmux and press C-b I to install its plugins."
    echo "The system login shell and SteamOS read-only setting have not been changed."
}
