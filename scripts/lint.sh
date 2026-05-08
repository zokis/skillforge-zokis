#!/usr/bin/env bash
# Validates each skills/<name>/SKILL.md (or a single dir via --target):
#   - YAML frontmatter present
#   - 'name' field present, non-empty, equal to the directory name
#   - 'description' field present and non-empty
#   - Body does not contain TODO/TBD/FIXME placeholders
#
# Exits 0 if all skills pass, 1 otherwise.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

declare -a skill_dirs
if [[ -n "$TARGET" ]]; then
  skill_dirs=("$TARGET")
else
  while IFS= read -r d; do
    skill_dirs+=("$d")
  done < <(find "$REPO_ROOT/skills" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)
fi

if [[ ${#skill_dirs[@]} -eq 0 ]]; then
  echo "no skills found"
  exit 0
fi

erros=0

extract_field() {
  local file="$1" field="$2"
  awk -v field="$field" '
    BEGIN { in_fm = 0; seen_open = 0 }
    /^---[[:space:]]*$/ {
      if (!seen_open) { in_fm = 1; seen_open = 1; next }
      else { exit }
    }
    in_fm {
      if ($0 ~ "^" field ":") {
        sub("^" field ":[[:space:]]*", "")
        print
        exit
      }
    }
  ' "$file"
}

extract_body() {
  local file="$1"
  awk '
    BEGIN { in_fm = 0; seen_open = 0; printing = 0 }
    /^---[[:space:]]*$/ {
      if (!seen_open) { in_fm = 1; seen_open = 1; next }
      else if (in_fm) { in_fm = 0; printing = 1; next }
    }
    printing { print }
  ' "$file"
}

for dir in "${skill_dirs[@]}"; do
  skill_name="$(basename "$dir")"
  file="$dir/SKILL.md"

  if [[ ! -f "$file" ]]; then
    echo "ERROR [$skill_name]: SKILL.md not found"
    erros=$((erros+1))
    continue
  fi

  first_line="$(head -n1 "$file")"
  if [[ "$first_line" != "---" ]]; then
    echo "ERROR [$skill_name]: SKILL.md must start with YAML frontmatter (---)"
    erros=$((erros+1))
    continue
  fi

  name_val="$(extract_field "$file" name)"
  desc_val="$(extract_field "$file" description)"
  body="$(extract_body "$file")"

  if [[ -z "$name_val" ]]; then
    echo "ERROR [$skill_name]: 'name' field missing or empty in frontmatter"
    erros=$((erros+1))
  elif [[ "$name_val" != "$skill_name" ]]; then
    echo "ERROR [$skill_name]: name '$name_val' does not match directory '$skill_name'"
    erros=$((erros+1))
  fi

  if [[ -z "$desc_val" ]]; then
    echo "ERROR [$skill_name]: 'description' field missing or empty in frontmatter"
    erros=$((erros+1))
  fi

  if echo "$body" | grep -qE '\b(TODO|TBD|FIXME)\b'; then
    echo "ERROR [$skill_name]: body contains TODO/TBD/FIXME placeholder"
    erros=$((erros+1))
  fi

  # Validate links to other skills (e.g. `[text](skills/other-skill/SKILL.md)`).
  while IFS= read -r link; do
    [[ -z "$link" ]] && continue

    path=$(echo "$link" | sed -E 's/.*\]\(([^)]+)\).*/\1/')

    if [[ "$path" =~ skills/([^/]+)/SKILL.md ]]; then
      linked_skill="${BASH_REMATCH[1]}"
      if [[ ! -d "$REPO_ROOT/skills/$linked_skill" ]]; then
        echo "ERROR [$skill_name]: broken link to skill '$linked_skill' ($path)"
        erros=$((erros+1))
      fi
    fi
  done < <(echo "$body" | grep -oE '\[[^]]+\]\(skills/[^)]+\)')
done

if (( erros > 0 )); then
  echo
  echo "$erros error(s)"
  exit 1
fi
echo "lint OK (${#skill_dirs[@]} skill(s) checked)"

# Verify README.md and skills/skillforge-help/refs/ are in sync with the skills'
# frontmatter. Runs only in default mode (no --target), since the regen
# script scans the whole repo.
if [[ -z "$TARGET" ]] && [[ -x "$REPO_ROOT/scripts/regen_index.py" ]]; then
  if ! python3 "$REPO_ROOT/scripts/regen_index.py" --check; then
    exit 1
  fi
fi

exit 0
