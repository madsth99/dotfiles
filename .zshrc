# Deno setup
if [[ ":$FPATH:" != *":$HOME/.zsh/completions:"* ]]; then export FPATH="$HOME/.zsh/completions:$FPATH"; fi
. "$HOME/.deno/env"

# Mise
eval "$(/Users/madsharsem/.local/bin/mise activate zsh)"

# Aliases

## Git
alias ga='git add'
alias gap='ga --patch'
alias gs='git switch'
alias gst='git status --short'
alias gd='git diff --output-indicator-new=" " --output-indicator-old=" "'
alias gc='git commit'
alias gp='git push'
alias gu='git pull'
alias gf='git fetch'
alias gl='git log --graph --all --pretty=format:"%C(magenta)%h %C(white) %an  %ar%C(blue)  %D%n%s%n"'
alias gb='git branch'
alias gn='git checkout -b'
alias gi='git init'
alias gcl='git clone'

## System
alias ls='ls --color'
alias c='clear'
alias code='code .'

## Git Worktrees
wt() {
    local root
    root=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || { echo "Not in a git repo"; return 1; }
    root="${root%/.git}"

    local worktrees="$root/.worktrees"

    if [[ "$1" == "-b" ]]; then
        local branch="$2"
        local name="${branch##*/}"
        if [[ -z "$branch" ]]; then echo "Usage: wt -b <branch-name>"; return 1; fi
        git worktree add "$worktrees/$name" -b "$branch" && cd "$worktrees/$name"
    else
        local branch="$1"
        local name="${branch##*/}"
        if [[ -z "$branch" ]]; then
            echo "Usage: wt <branch> | wt -b <new-branch>"
            echo "\nActive worktrees:"
            git worktree list
            return 0
        fi
        if [[ -d "$worktrees/$name" ]]; then
            cd "$worktrees/$name"
        else
            git worktree add "$worktrees/$name" "$branch" && cd "$worktrees/$name"
        fi
    fi
}

wt-rm() {
    local root
    root=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || { echo "Not in a git repo"; return 1; }
    root="${root%/.git}"

    local name="${1##*/}"
    if [[ -z "$name" ]]; then echo "Usage: wt-rm <branch>"; return 1; fi

    cd "$root"
    git worktree remove "$root/.worktrees/$name"
}

# Load Oh My Posh
eval "$(oh-my-posh init zsh --config "$HOME/.config/ohmyposh/theme.toml")"

# Set dir to store zinit and plugins
export ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"

# Download zinit if not already installed
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname "$ZINIT_HOME")"
  gcl https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source and load zinit
source "$ZINIT_HOME/zinit.zsh"

# Load plugins using zinit
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-syntax-highlighting
zinit light Aloxaf/fzf-tab

autoload -Uz compinit && compinit

# Keybindings
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
 
# History
HISTSIZE=5000
HISTFILE="$HOME/.zsh_history"
SAVEHIST=HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# Shell integrations 
eval "$(fzf --zsh)"
if [[ "$CLAUDECODE" != "1" ]]; then
    eval "$(zoxide init --cmd cd zsh)"
fi

export DOTNET_ROOT="$(mise where dotnet 2>/dev/null)"
export PATH="$PATH:$DOTNET_ROOT"
export PATH="$PATH:$HOME/.dotnet/tools"

# Opt out of Azure Functions telemetry
export FUNCTIONS_CORE_TOOLS_TELEMETRY_OPTOUT=1

# direnv hook
eval "$(direnv hook zsh)"

# SSH Agent
ssh-add --apple-use-keychain ~/.ssh/git_signing_key 2>/dev/null

eval "$(/Users/madsharsem/.local/bin/mise activate zsh)" # added by https://mise.run/zsh
source /Users/madsharsem/.safe-chain/scripts/init-posix.sh # Safe-chain Zsh initialization script

# sentry
fpath=("/Users/madsharsem/.local/share/zsh/site-functions" $fpath)

# Local secrets (not in dotfiles repo)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
