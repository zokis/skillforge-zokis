#!/usr/bin/env bash
# Removes the directories managed by skillforge from inside
# ~/.claude/skills/, ~/.gemini/skills/, and ~/.codex/skills/.
# Personal (non-managed) skills are left intact.
set -uo pipefail

CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
GEMINI_HOME="${GEMINI_HOME:-$HOME/.gemini}"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
MARKER=".skillforge-managed"

remove_from() {
  local home_dir="$1"
  local skills_dst="$home_dir/skills"

  if [[ ! -d "$skills_dst" ]]; then
    return 0
  fi

  local removidas=0
  for dir in "$skills_dst"/*/; do
    [[ -d "$dir" ]] || continue
    if [[ -f "$dir$MARKER" ]]; then
      rm -rf "$dir"
      echo "removed: $(basename "$dir") ($home_dir)"
      removidas=$((removidas+1))
    fi
  done
  return $removidas
}

echo "Removing managed skills..."
remove_from "$CLAUDE_HOME"
removidas_claude=$?

remove_from "$GEMINI_HOME"
removidas_gemini=$?

remove_from "$CODEX_HOME"
removidas_codex=$?

total=$((removidas_claude + removidas_gemini + removidas_codex))
echo
echo "Summary: $total managed skill(s) removed"
