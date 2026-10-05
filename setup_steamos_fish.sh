#!/bin/bash

set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DOTFILES_DIR/setup_steamos_common.sh"

steamos_init fish

# Fish loads conf.d before config.fish, so the repo config can find brew tools.
steamos_write "$HOME/.config/fish/conf.d/00-steamos-homebrew.fish" <<'EOF'
if test -x /home/linuxbrew/.linuxbrew/bin/brew
    /home/linuxbrew/.linuxbrew/bin/brew shellenv fish | source
end
EOF

# Keep the repo's ~/.config layout even if the calling shell overrides XDG_CONFIG_HOME.
curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish \
    -o "$STEAMOS_TMP/fisher.fish"
XDG_CONFIG_HOME="$HOME/.config" "$HOMEBREW_PREFIX/bin/fish" --no-config -c \
    'source $argv[1]; fisher install jorgebucaran/fisher' "$STEAMOS_TMP/fisher.fish"

steamos_link "$DOTFILES_DIR/config.fish" "$HOME/.config/fish/config.fish"
steamos_common_config

# Bash reads the first existing user login profile in this order. Append to
# that file so we preserve its setup instead of shadowing it with a new one.
steamos_link "$DOTFILES_DIR/steamos/ssh-fish.bash" "$HOME/.config/dotfiles/ssh-fish.bash"
profile="$HOME/.bash_profile"
for candidate in "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile"; do
    if [[ -f "$candidate" ]]; then
        profile="$candidate"
        break
    fi
done
ssh_hook='[ -n "${BASH_VERSION:-}" ] && [ -r "$HOME/.config/dotfiles/ssh-fish.bash" ] && . "$HOME/.config/dotfiles/ssh-fish.bash"'
if ! grep -qFx "$ssh_hook" "$profile" 2>/dev/null; then
    {
        if [[ -f "$profile" ]]; then
            cat -- "$profile"
        else
            printf '%s\n' '[[ -f ~/.bashrc ]] && . ~/.bashrc'
        fi
        printf '\n# Start fish for interactive SSH logins on SteamOS.\n%s\n' "$ssh_hook"
    } | steamos_write "$profile"
fi

steamos_finish fish
echo "Interactive SSH logins now start fish automatically (with the default Bash login shell)."
