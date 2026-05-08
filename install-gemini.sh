#!/usr/bin/env bash
# Installs skillforge skills into the Gemini CLI home directory.
#
# Behavior:
#   - GEMINI_HOME defaults to ~/.gemini. Override for tests.
#   - For each skills/<name>/SKILL.md in this repo:
#       * If <GEMINI_HOME>/skills/<name>/ exists with the
#           .skillforge-managed marker: silently update.
#       * If it exists without the marker: prompt. On 'y', overwrite
#           without backup (the prompt IS the decision to discard). Otherwise
#           skip.
#       * If absent: copy fresh.
#       * After copying, write the .skillforge-managed marker.
#   - Fails if GEMINI_HOME does not exist.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GEMINI_HOME="${GEMINI_HOME:-$HOME/.gemini}"
SKILLS_SRC="$REPO_ROOT/skills"
SKILLS_DST="$GEMINI_HOME/skills"
MARKER=".skillforge-managed"

if [[ ! -d "$GEMINI_HOME" ]]; then
  echo "ERROR: $GEMINI_HOME does not exist. Is the Gemini CLI installed?" >&2
  exit 1
fi

mkdir -p "$SKILLS_DST"

instaladas=0
atualizadas=0
puladas=0

copy_skill() {
  local src="$1" dst="$2"
  rm -rf "$dst"
  mkdir -p "$dst"
  cp -R "$src/." "$dst/"
  touch "$dst/$MARKER"
}

for src_dir in "$SKILLS_SRC"/*/; do
  [[ -d "$src_dir" ]] || continue
  skill_name="$(basename "$src_dir")"
  dst_dir="$SKILLS_DST/$skill_name"

  if [[ -d "$dst_dir" ]]; then
    if [[ -f "$dst_dir/$MARKER" ]]; then
      copy_skill "$src_dir" "$dst_dir"
      echo "updated: $skill_name"
      atualizadas=$((atualizadas+1))
    else
      echo "[$skill_name] already exists at $dst_dir but is not managed by skillforge."
      printf "Overwrite (CANNOT be undone — no backup)? [y/N]: "
      read -r resposta
      if [[ "$resposta" == "y" || "$resposta" == "Y" ]]; then
        copy_skill "$src_dir" "$dst_dir"
        echo "installed: $skill_name"
        instaladas=$((instaladas+1))
      else
        echo "skipped: $skill_name"
        puladas=$((puladas+1))
      fi
    fi
  else
    copy_skill "$src_dir" "$dst_dir"
    echo "installed: $skill_name"
    instaladas=$((instaladas+1))
  fi
done

echo
echo "Summary: $instaladas installed, $atualizadas updated, $puladas skipped"
