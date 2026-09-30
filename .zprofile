
eval "$(/opt/homebrew/bin/brew shellenv)"

# Mise (shims mode so non-interactive shells like VS Code language servers see mise-managed tools)
eval "$(/Users/madsharsem/.local/bin/mise activate zsh --shims)"
