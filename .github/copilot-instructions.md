# Copilot Instructions - Dotfiles Repository

## Repository Purpose & Architecture

This is a **personal dotfiles repository for macOS** managed with **GNU Stow**. Stow creates symlinks from `~/dotfiles` to `$HOME`, enabling version control without manual file copying.

**Dual Purpose Structure:**
1. System dotfiles (shell, git, apps) managed via Stow
2. Claude Code customizations in `.claude/` (symlinked to `$HOME/.claude`)

## Critical Workflows

### Installing/Updating Dotfiles
```bash
cd ~/dotfiles
stow --adopt .  # Creates symlinks; --adopt pulls existing files into repo
```

**Common Error:** If `stow --adopt` fails (exit code 1), files likely already exist in `$HOME` or are already symlinked. Check with `ls -la ~/ | grep -E 'zshrc|zprofile'`.

### Adding New Dotfiles
1. Copy file to `~/dotfiles/` preserving path structure (e.g., `.config/app/config` → `~/dotfiles/.config/app/config`)
2. Delete original from `$HOME`
3. Run `stow --adopt .` to create symlink

### Testing Changes
Changes are **live immediately** due to symlinks. For shell changes, run `source ~/.zshrc` or open new terminal.

## Shell Configuration Architecture

**Key Files:**
- [.zprofile](.zprofile) - Loads Homebrew environment (minimal, runs on login)
- [.zshrc](.zshrc) - Main shell config with plugins, aliases, and integrations

**Plugin Management:**
- **Zinit** auto-installs on first shell load if missing (lazy bootstrap)
- Plugins: `zsh-autosuggestions`, `zsh-completions`, `zsh-syntax-highlighting`, `fzf-tab`
- **Oh My Posh** for prompt theming (config: `.config/ohmyposh/theme.toml`)

**Claude Code Integration Pattern:**
```bash
if [[ "$CLAUDECODE" != "1" ]]; then
    eval "$(zoxide init --cmd cd zsh)"
fi
```
Disables zoxide when `CLAUDECODE=1` to prevent conflicts with Claude Code's environment.

## Git Configuration Patterns

**Custom URL Shortcuts** ([.config/git/config](.config/git/config)):
```properties
[url "git@github.com:madsth99/"]
    insteadOf = "mh:"
[url "git@github.com:intility/"]
    insteadOf = "it:"
```
Usage: `git clone mh:repo-name` expands to `git@github.com:madsth99/repo-name`

**SSH Commit Signing Enabled:**
- Format: `gpg.format = ssh`
- Signing key loaded via SSH agent on shell startup ([.zshrc](.zshrc):89-90)
- Template: `.config/git/template`

## Application Configurations

**Managed Apps:**
- **Ghostty** - terminal emulator (`.config/ghostty/`)
- **Linear Mouse** - Logitech device settings (`.config/linearmouse/`)
- **GitHub CLI** - aliases & HTTPS protocol (`.config/gh/`)
- **Tmux** - terminal multiplexer (`.config/tmux/`)

When adding new app configs, preserve the `.config/<app-name>/` structure.

## Claude Code Customizations

**Directory:** [.claude/](.claude/)
- `commands/` - Custom workflows (planning, utility, implementation)
- `settings.json` - Permissions and allowed commands
- `CLAUDE.md` - General AI guidance (communication style, code quality)

**Custom Command Categories:**
- `commands/planning/` - Feature brainstorming
- `commands/utility/` - Helper tools like creating commands
- `commands/workflow/` - Implementation workflows with testing

**Settings Pattern:** Extensive bash command permissions + file edit patterns by extension. Deny list includes secrets, env files, SSH keys.

## Project Conventions

**Git Aliases** (defined in [.zshrc](.zshrc)):
- Use `gs` (git switch), not `gco` (git checkout)
- Use `gu` (git pull) instead of `git pull`
- `gl` provides visual log with graph and colors

**Dotfile Naming:** Use leading `.` for hidden files; preserve exact home directory structure

**Gitignore Strategy:** Ignore Claude Code runtime files (`.claude/{.anthropic,ide,projects,history.jsonl}`) but commit configs

**Code Style:** When modifying shell scripts:
- Use `[[ ]]` for conditionals (not `[ ]`)
- Prefer `eval "$(...)"` over backticks
- Comment complex logic inline

## File Organization Logic

```
├── .claude/           # Claude Code configs (custom commands, settings)
├── .config/           # XDG-compliant app configurations
│   ├── git/          # Git config & templates
│   ├── ghostty/      # Terminal settings
│   ├── ohmyposh/     # Prompt theme
│   └── ...
├── .zshrc            # Main shell config
├── .zprofile         # Login shell setup
└── .github/          # Repository automation & documentation
```

**Never modify:**
- Hardcoded paths in `.zshrc` (e.g., `/Users/madsharsem/`) - these are user-specific
- `.claude/` runtime files listed in `.gitignore`
- SSH keys or credentials

## Common Pitfalls

1. **Stow overwrites:** `stow --adopt` pulls existing `$HOME` files into repo; review changes before committing
2. **Plugin paths:** Zinit installs to `$HOME/.local/share/zinit/`; don't add to this repo
3. **asdf shims:** Dynamically sourced in `.zshrc`; don't hardcode versions
4. **Claude Code conflicts:** Always check for `CLAUDECODE` env var before adding shell integrations
