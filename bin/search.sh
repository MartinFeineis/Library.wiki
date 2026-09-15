#!/usr/bin/env bash
# Interactive full-text search over this Library repo.
# Type to filter (ripgrep re-runs live), <Enter> opens the match in $EDITOR
# at the right line, <Ctrl-C>/<Esc> just quits.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

rg_cmd='rg --line-number --no-heading --smart-case --color=always'

selection=$(
  FZF_DEFAULT_COMMAND="$rg_cmd '' ." \
  fzf --ansi --disabled --query "${*:-}" \
      --delimiter : \
      --bind "change:reload:$rg_cmd {q} . || true" \
      --preview 'batcat --style=numbers --color=always --highlight-line {2} -- {1}' \
      --preview-window '+{2}-/2'
)

[ -n "$selection" ] || exit 0

file=$(cut -d: -f1 <<<"$selection")
line=$(cut -d: -f2 <<<"$selection")

exec "${EDITOR:-nvim}" "+$line" -- "$file"
