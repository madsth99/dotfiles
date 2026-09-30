# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal dotfiles repository that serves dual purposes:
1. Managing system dotfiles with GNU Stow for symlink creation
2. Housing Claude Code customizations (commands, actions, settings) in the `.claude` folder

The `.claude` folder is symlinked to `$HOME/.claude` and contains Claude Code-specific configurations and custom commands.

## Setup and Installation Commands

```bash
# Install GNU Stow (required for symlink management)
brew install stow

# Install dotfiles and Claude Code configs in home directory
cd $HOME/dotfiles
stow --adopt .

# Clone repository to dotfiles directory
git clone git@github.com:madsth99/dotfiles.git ~/dotfiles
```

## Claude Code Integration
- The shell configuration includes a `CLAUDECODE` environment variable check
- Disables zoxide integration when running in Claude Code to prevent conflicts

## File Management

When adding new dotfiles or Claude Code configurations:
1. Maintain the same directory structure as in `$HOME`
2. Remove the original file from `$HOME` after copying to dotfiles directory
3. Use `stow --adopt .` to create symlinks
4. Claude Code files in `.claude/` will be automatically available after symlinking

Claude Code settings are NOT stowed (see `.stow-local-ignore`): Claude Code replaces symlinks when it saves settings. `.claude/settings.baseline.json` is a manual snapshot; refresh it with `cp ~/.claude/settings.json ~/dotfiles/.claude/settings.baseline.json`, and on a new machine copy it the other way.