# Give current TTY to GPG for passphrase prompt
export GPG_TTY=$(tty)

# Add user local bins to PATH
export PATH="$HOME/.local/bin:$PATH"

# Add psql and other pg binaries to PATH (required by sabiql)
export PATH="$(brew --prefix libpq)/bin:$PATH"

# Aliases
# TODO allow to select brewfiles to use
alias brew-refill="([ -f ~/.config/brew/Brewfile-base ] || (echo 'Missing base brewfile, aborting...' && exit 1)) && brew update && ocat ~/.config/brew/Brewfile-* | brew bundle install --file=- --force-cleanup && brew upgrade"
alias lsa="ls -aho --color=always"
alias rancher_size="du -h ~/Library/Application\ Support/rancher-desktop/lima/0/diffdisk"
alias rancher_trim="rdctl shell sudo fstrim -v /mnt/data"
alias run-fork="open -a Fork" # open Fork with env vars
alias tree="eza --tree"

# Overrides
alias cat="bat --paging=never"
alias diff="riff"
alias vi="nvim"
alias vim="nvim"

# Aliases for overridden commands
alias ocat="/bin/cat"
alias odiff="/usr/bin/diff"
alias ovi="/usr/bin/vi"
alias ovim="/usr/bin/vim"

# zsh-autosuggestions: Accept autosuggest with ctrl+space
bindkey '^ ' autosuggest-accept
# zsh-history-substring-search: Use up and down arrows to search history
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Desktop-style line editing (Cmd/Shift keys are mapped in wezterm.lua)
bindkey -e
# Option+left/right: jump between words
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
# Home/End
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
# Fn+Delete: delete forward
bindkey '^[[3~' delete-char
# Ctrl+U (sent by Cmd+Backspace): delete to line start, not the whole line
bindkey '^U' backward-kill-line
# Word jumps stop at / . - _ (like in a text editor)
WORDCHARS=''

# Load enterprise zshrc if it exists
[ -f ~/.zshrc_enterprise ] && source ~/.zshrc_enterprise

# Load secrets and other non-commitable things (VPS IPs, etc.)
[ -f ~/.zsh_secrets ] && source ~/.zsh_secrets

# Move to the specified default directory
[ $(pwd) = $HOME ] && cd $ZSH_STARTUP_DIR

# Load zsh plugins
source $(brew --prefix)/opt/antidote/share/antidote/antidote.zsh
antidote load

# History settings
# (enforce default over history plugin)
HISTFILE=~/.zsh_history

# Activate mise package manager
eval "$(mise activate zsh)"

# Load starship shell prompt
eval "$(starship init zsh)"

# Functions
function title () {
    echo -n -e "\033]0;${1:-zsh}\007"
}

# Toggle system sleep, lid closed included
function toggle_sleep () {
    if pmset -g | grep -qE 'SleepDisabled[[:space:]]+1'; then
        sudo pmset -a disablesleep 0 && echo "Sleep enabled"
    else
        sudo pmset -a disablesleep 1 && echo "Sleep disabled"
    fi
}
