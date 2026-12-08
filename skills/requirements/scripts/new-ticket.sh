#!/usr/bin/env bash
# new-ticket.sh — scaffold a local ticket file from the template.
# Usage: new-ticket.sh <NNN> <slug> [title]
# Example: new-ticket.sh 001 user-auth "Add user authentication"
set -euo pipefail

num="${1:?usage: new-ticket.sh <NNN> <slug> [title]}"
slug="${2:?usage: new-ticket.sh <NNN> <slug> [title]}"
title="${3:-$slug}"

# Resolve paths relative to this script so it works from any cwd.
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skill_dir="$(cd "$script_dir/.." && pwd)"
template="$skill_dir/references/ticket-template.md"

# ticket_dir / index_file come from tasks/config.json when present.
config="$(cd "$skill_dir/../../tasks" 2>/dev/null && pwd)/config.json"
ticket_dir="tasks"
index_file="tasks/index.md"
if [[ -f "$config" ]]; then
  ticket_dir="$(sed -n 's/.*"ticket_dir"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$config" | head -n1 || true)"
  index_file="$(sed -n 's/.*"index_file"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$config" | head -n1 || true)"
  ticket_dir="${ticket_dir:-tasks}"
  index_file="${index_file:-tasks/index.md}"
fi

mkdir -p "$ticket_dir"
out="$ticket_dir/${num}-${slug}.md"
if [[ -e "$out" ]]; then
  echo "refusing to overwrite existing $out" >&2
  exit 1
fi

if [[ -f "$template" ]]; then
  sed "s/^# NNN — <short title>/# ${num} — ${title}/" "$template" > "$out"
else
  printf '# %s — %s\n\n- **Type:** feature\n- **Depends on:** none\n- **Acceptance criteria:**\n  - [ ] ...\n' \
    "$num" "$title" > "$out"
fi

echo "created $out"
