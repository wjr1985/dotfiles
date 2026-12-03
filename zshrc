# Zsh configuration (oh-my-zsh), kept in step with config.fish.
#
# The second half of config.fish is mirrored in the same order further down.
# Before that, this file recreates what fish does out of the box: history
# behavior, autosuggestions, syntax highlighting with fish's default colors,
# substring history search on Up/Down, and fish's default key bindings.

fpath=( "$HOME/.zfunctions" $fpath )

# Add ~/.local/bin to PATH
(( ${path[(Ie)$HOME/.local/bin]} )) || path=( "$HOME/.local/bin" $path )

# Homebrew (skipped on Bazzite)
if ! grep -q "bazzite" /etc/os-release 2>/dev/null; then
  if (( $+commands[arch] )); then
    if [ "$(arch)" = "arm64" ]; then
      [[ -s "/opt/homebrew/bin/brew" ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
    else
      [[ -s "/usr/local/bin/brew" ]] && eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi
fi

# ---------------------------------------------------------------------------
# oh-my-zsh
# ---------------------------------------------------------------------------

export ZSH="$HOME/.oh-my-zsh"

# No oh-my-zsh theme: starship draws the prompt, as it does in fish.
ZSH_THEME=""

# fish suggests from history first, then from completions.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# fish steps through each matching command only once.
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1

# zsh-syntax-highlighting must load after the other plugins that wrap widgets,
# and history-substring-search (bundled with oh-my-zsh) after it.
plugins=(git vi-mode zsh-aliases-lsd zsh-autosuggestions zsh-syntax-highlighting history-substring-search)
[[ "$OSTYPE" == darwin* ]] && plugins=(macos $plugins)

source $ZSH/oh-my-zsh.sh

# ---------------------------------------------------------------------------
# fish-like history
# ---------------------------------------------------------------------------

HISTSIZE=100000
SAVEHIST=100000
setopt hist_ignore_all_dups  # keep only the newest copy of a command
setopt hist_save_no_dups
setopt hist_find_no_dups
setopt hist_reduce_blanks
setopt hist_ignore_space     # commands starting with a space are not saved
# fish writes each command right away, but other open shells only see it
# once they restart (or run `history merge`).
unsetopt share_history
setopt inc_append_history
# fish allows # comments at the prompt.
setopt interactive_comments

# ---------------------------------------------------------------------------
# Syntax highlighting in fish's default colors
# ---------------------------------------------------------------------------

typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES+=(
  default                        fg=cyan
  unknown-token                  fg=9
  arg0                           none
  command                        none
  builtin                        none
  function                       none
  alias                          none
  suffix-alias                   none
  global-alias                   none
  hashed-command                 none
  precommand                     none
  reserved-word                  none
  autodirectory                  none
  commandseparator               fg=green
  path                           fg=cyan,underline
  path_prefix                    fg=cyan,underline
  single-hyphen-option           fg=cyan
  double-hyphen-option           fg=cyan
  globbing                       fg=14
  history-expansion              fg=14
  single-quoted-argument         fg=yellow
  double-quoted-argument         fg=yellow
  dollar-quoted-argument         fg=yellow
  back-quoted-argument           fg=yellow
  dollar-double-quoted-argument  fg=14
  back-double-quoted-argument    fg=14
  back-dollar-quoted-argument    fg=14
  rc-quote                       fg=14
  redirection                    fg=cyan,bold
  comment                        fg=red
  assign                         none
)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

# ---------------------------------------------------------------------------
# Personal config, in the same order as config.fish
# ---------------------------------------------------------------------------

# bat alias
if (( $+commands[bat] )); then
  alias cat='bat'
fi

# prettyping alias
if (( $+commands[prettyping] )); then
  alias ping='prettyping --nolegend'
fi

# htop alias
if (( $+commands[htop] )); then
  alias top='htop'
fi

# ncdu alias
if (( $+commands[ncdu] )); then
  alias du='ncdu -rr'
fi

# git alias
alias g='git'

# editor
export EDITOR=vim

# tmuxinator alias
if (( $+commands[tmuxinator] )); then
  alias tm='tmuxinator'
fi

# nvim aliases
if (( $+commands[nvim] )); then
  alias vim='nvim'
  alias vi='nvim'
  alias vimdiff='nvim -d'
  export EDITOR=nvim
fi

# Load local config if exists
if [ -f ~/.zshrc_local ]; then
  source ~/.zshrc_local
fi

# whatismyip alias
alias whatismyip='dig TXT +short o-o.myaddr.l.google.com @ns1.google.com | awk -F"\"" "{ print \$2}"'

# ytmp3 function
ytmp3() {
  yt-dlp -x --audio-format mp3 --audio-quality 0 "$1"
}

# fzf integration
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

alias ls='lsd'
alias exa='lsd'
alias ll='lsd -l'
alias la='lsd -la'

# pbcopy alias for Linux (macOS has it natively)
if [[ "$(uname)" == "Linux" ]]; then
  if [[ "$XDG_SESSION_TYPE" == "wayland" ]]; then
    alias pbcopy='wl-copy'
  else
    alias pbcopy='xclip -selection clipboard'
  fi
fi

# zoxide integration
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# starship integration
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
  export STARSHIP_CONFIG=~/.config/starship.toml
fi

# mise
if [[ "$OSTYPE" == darwin* ]]; then
  mise_path=/opt/homebrew/opt/mise/bin/mise
else
  mise_path=~/.local/bin/mise
fi
if [ -x "$mise_path" ]; then
  eval "$("$mise_path" activate zsh)"
fi
unset mise_path

# zsh-only settings
unsetopt auto_name_dirs
unsetopt nomatch

# ---------------------------------------------------------------------------
# fish's key bindings, in vi insert and normal mode
# ---------------------------------------------------------------------------
# Widget names must not start with "_", or zsh-autosuggestions will not wrap
# them.

__fish_bind() {
  bindkey -M viins "$1" "$2"
  bindkey -M vicmd "$1" "$2"
}

# Up/Down, Ctrl-P/Ctrl-N: search history for commands containing what is typed
() {
  local key
  for key in '^[[A' '^[OA' "${terminfo[kcuu1]}" '^P'; do
    [[ -n "$key" ]] && __fish_bind "$key" history-substring-search-up
  done
  for key in '^[[B' '^[OB' "${terminfo[kcud1]}" '^N'; do
    [[ -n "$key" ]] && __fish_bind "$key" history-substring-search-down
  done
}
# k/j in normal mode, as in fish's vi mode
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

# Alt-Left/Alt-Right: move by word, or on an empty line step back and forward
# through visited directories (fish's prevd/nextd).
autoload -Uz add-zsh-hook
typeset -ga __fish_nextd_stack
typeset -gi __fish_dirnav=0
__fish_clear_nextd() { (( __fish_dirnav )) || __fish_nextd_stack=() }
add-zsh-hook chpwd __fish_clear_nextd

fish-prevd-or-backward-word() {
  if [[ -z "$BUFFER" ]]; then
    (( $#dirstack )) || return 0
    __fish_nextd_stack=( "$PWD" $__fish_nextd_stack )
    __fish_dirnav=1
    builtin popd >/dev/null
    __fish_dirnav=0
    zle reset-prompt
  else
    zle .backward-word
  fi
}
fish-nextd-or-forward-word() {
  if [[ -z "$BUFFER" ]]; then
    (( $#__fish_nextd_stack )) || return 0
    local dir=$__fish_nextd_stack[1]
    shift __fish_nextd_stack
    __fish_dirnav=1
    builtin cd -- "$dir"
    __fish_dirnav=0
    zle reset-prompt
  else
    zle .forward-word
  fi
}
zle -N fish-prevd-or-backward-word
zle -N fish-nextd-or-forward-word
# Alt-Right accepts one word of an autosuggestion, as in fish.
ZSH_AUTOSUGGEST_PARTIAL_ACCEPT_WIDGETS+=(fish-nextd-or-forward-word)
__fish_bind '^[[1;3D' fish-prevd-or-backward-word
__fish_bind '^[^[[D'  fish-prevd-or-backward-word
__fish_bind '^[[1;3C' fish-nextd-or-forward-word
__fish_bind '^[^[[C'  fish-nextd-or-forward-word

# Alt-S: add or remove sudo at the start of the line (the previous command if
# the line is empty).
fish-prepend-sudo() {
  local cmd
  for cmd in sudo doas please run0; do
    (( $+commands[$cmd] )) && break
  done
  (( $+commands[$cmd] )) || return 1
  [[ -z "$BUFFER" ]] && zle .up-history
  local cursor=$CURSOR
  if [[ "$BUFFER" == "$cmd "* ]]; then
    BUFFER=${BUFFER#"$cmd "}
    CURSOR=$(( cursor > $#cmd + 1 ? cursor - $#cmd - 1 : 0 ))
  else
    BUFFER="$cmd $BUFFER"
    CURSOR=$(( cursor + $#cmd + 1 ))
  fi
}
zle -N fish-prepend-sudo
__fish_bind '^[s' fish-prepend-sudo

# Alt-P: add or remove a pager at the end of the line (the previous command if
# the line is empty).
fish-paginate() {
  local pager=" |& ${PAGER:-less}"
  [[ -z "$BUFFER" ]] && zle .up-history
  if [[ "$BUFFER" == *"$pager" ]]; then
    BUFFER=${BUFFER%"$pager"}
  else
    BUFFER+=$pager
  fi
}
zle -N fish-paginate
__fish_bind '^[p' fish-paginate

# Alt-L: list the directory under the cursor (or the one containing it), or
# else the current directory.
fish-list-current-token() {
  local token
  [[ "$LBUFFER" == *[^[:space:]] ]] && token=${(Q)${(z)LBUFFER}[-1]}
  token=${token/#\~/$HOME}
  zle -I
  if [[ -n "$token" && -d "$token" ]]; then
    ls -- "$token"
  elif [[ -n "$token" && "${token:h}" != . && -d "${token:h}" ]]; then
    ls -- "${token:h}"
  else
    ls
  fi
}
zle -N fish-list-current-token
__fish_bind '^[l' fish-list-current-token

# Alt-W: show what the command under the cursor is.
fish-whatis-current-token() {
  local token=${(Q)${(z)LBUFFER}[-1]}
  [[ -n "$token" ]] || return 0
  zle -I
  whatis -- "$token" 2>/dev/null || type -- "$token"
}
zle -N fish-whatis-current-token
__fish_bind '^[w' fish-whatis-current-token

# Alt-E/Alt-V: edit the command line in $EDITOR.
autoload -Uz edit-command-line
zle -N edit-command-line
__fish_bind '^[e' edit-command-line
__fish_bind '^[v' edit-command-line

# Alt-H: open the man page for the current command.
__fish_bind '^[h' run-help

unfunction __fish_bind

# ---------------------------------------------------------------------------

# Run fastfetch on interactive shell startup
if [[ -o interactive ]] && (( $+commands[fastfetch] )); then
  fastfetch
fi
