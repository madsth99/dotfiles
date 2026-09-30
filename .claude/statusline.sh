#!/bin/bash
input=$(cat)
sep="\033[2;37m·\033[0m"

cwd=$(echo "$input" | jq -r '.workspace.current_dir')
display_cwd="${cwd/#$HOME/\~}"
cost=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
api_ms=$(echo "$input" | jq -r '.cost.total_api_duration_ms // 0')
transcript=$(echo "$input" | jq -r '.transcript_path // empty')
cache_read=$(echo "$input" | jq -r '.context_window.current_usage.cache_read_input_tokens // 0')
cache_write=$(echo "$input" | jq -r '.context_window.current_usage.cache_creation_input_tokens // 0')

# === LINE 1: path · model · context · changes ===

# Path — bold blue
printf "\033[1;34m%s\033[0m" "$display_cwd"

# Model — bold magenta
model=$(echo "$input" | jq -r '.model.display_name // empty')
[ -n "$model" ] && printf " %b \033[1;35m%s\033[0m" "$sep" "$model"

# Context group — % and tokens in same color family
ctx=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
tin=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
tout=$(echo "$input" | jq -r '.context_window.total_output_tokens // empty')
if [ -n "$ctx" ] || { [ -n "$tin" ] && [ -n "$tout" ]; }; then
  printf " %b " "$sep"

  if [ -n "$ctx" ]; then
    ctx_val=$(printf '%.0f' "$ctx")
    if [ "$ctx_val" -lt 50 ]; then
      printf "\033[32m%s%%\033[0m" "$ctx_val"
    elif [ "$ctx_val" -lt 75 ]; then
      printf "\033[33m%s%%\033[0m" "$ctx_val"
    else
      printf "\033[1;31m%s%%\033[0m" "$ctx_val"
    fi
  fi

  if [ -n "$tin" ] && [ -n "$tout" ]; then
    tink=$(echo "$tin" | awk '{if ($1>=1000000) printf "%.1fM", $1/1000000; else if ($1>=1000) printf "%.0fk", $1/1000; else printf "%d", $1}')
    toutk=$(echo "$tout" | awk '{if ($1>=1000000) printf "%.1fM", $1/1000000; else if ($1>=1000) printf "%.0fk", $1/1000; else printf "%d", $1}')
    printf " \033[34m↓%s ↑%s\033[0m" "$tink" "$toutk"
  fi
fi

# Lines changed — green/red, own group
added=$(echo "$input" | jq -r '.cost.total_lines_added // empty')
removed=$(echo "$input" | jq -r '.cost.total_lines_removed // empty')
added=${added:-0}
removed=${removed:-0}
if [ "$added" -gt 0 ] || [ "$removed" -gt 0 ]; then
  printf " %b \033[1;33m∆\033[0m " "$sep"
  [ "$added" -gt 0 ] && printf "\033[1;32m+%s\033[0m" "$added"
  [ "$added" -gt 0 ] && [ "$removed" -gt 0 ] && printf " "
  [ "$removed" -gt 0 ] && printf "\033[1;31m-%s\033[0m" "$removed"
fi

# Turns — count user messages in transcript
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  turns=$(grep -c '"type":"user"' "$transcript" 2>/dev/null)
  if [ -n "$turns" ] && [ "$turns" -gt 0 ]; then
    printf " %b \033[35m⟳ %s\033[0m" "$sep" "$turns"
  fi
fi

# Active time — API duration, not wall clock
if [ "$api_ms" -gt 0 ]; then
  api_sec=$((api_ms / 1000))
  mins=$((api_sec / 60))
  secs=$((api_sec % 60))
  if [ "$mins" -gt 0 ]; then
    printf " \033[36m%dm %ds\033[0m" "$mins" "$secs"
  else
    printf " \033[36m%ds\033[0m" "$secs"
  fi
fi

# Cost
if [ "$(echo "$cost > 0" | bc 2>/dev/null)" = "1" ]; then
  printf " \033[32m\$%.2f\033[0m" "$cost"
fi

# Cache stats — read/write tokens
if [ "$cache_read" -gt 0 ] || [ "$cache_write" -gt 0 ]; then
  printf " %b \033[96m☷" "$sep"
  if [ "$cache_read" -gt 0 ]; then
    cr=$(echo "$cache_read" | awk '{if ($1>=1000000) printf "%.1fM", $1/1000000; else if ($1>=1000) printf "%.0fk", $1/1000; else printf "%d", $1}')
    printf "↩%s" "$cr"
  fi
  if [ "$cache_write" -gt 0 ]; then
    cw=$(echo "$cache_write" | awk '{if ($1>=1000000) printf "%.1fM", $1/1000000; else if ($1>=1000) printf "%.0fk", $1/1000; else printf "%d", $1}')
    [ "$cache_read" -gt 0 ] && printf " "
    printf "✎%s" "$cw"
  fi
  printf "\033[0m"
fi

# === LINE 2: git branch (full line, lowest priority) ===

if git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git -C "$cwd" branch --show-current 2>/dev/null || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    dirty=""
    if ! git -C "$cwd" diff --quiet 2>/dev/null || ! git -C "$cwd" diff --cached --quiet 2>/dev/null; then
      dirty=" \033[33m●\033[0m"
    fi
    arrows=""
    ahead=$(git -C "$cwd" rev-list --count @{u}..HEAD 2>/dev/null || echo "0")
    behind=$(git -C "$cwd" rev-list --count HEAD..@{u} 2>/dev/null || echo "0")
    [ "$behind" -gt 0 ] && arrows="\033[36m⇣\033[0m"
    [ "$ahead" -gt 0 ] && arrows="${arrows}\033[36m⇡\033[0m"
    pr_num=$(gh pr view --json number -q '.number' -R "$(git -C "$cwd" remote get-url origin 2>/dev/null)" "$branch" 2>/dev/null)
    pr_label=""
    [ -n "$pr_num" ] && pr_label=" \033[1;33mPR #${pr_num}\033[0m"
    printf "\n%b \033[37m%s\033[0m%b%b" "$arrows" "$branch" "$pr_label" "$dirty"
  fi
fi
