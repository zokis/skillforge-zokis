#!/usr/bin/env bash
# Smoke test for scripts/regen_index.py.
# Builds a temp repo layout, copies the script in, and exercises:
#   1. fresh regen produces refs for non-empty categories
#   2. --check is clean immediately after a regen
#   3. mutating a skill to an unknown category causes --check to report drift
#      AND removes the ref for the now-empty category
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$REPO_ROOT/scripts/regen_index.py"

TMP_DIR="$(mktemp -d -t skillforge-regen-XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/scripts" \
         "$TMP_DIR/skills/skillforge-help/refs" \
         "$TMP_DIR/skills/skill-a" \
         "$TMP_DIR/skills/skill-b"

cp "$SCRIPT" "$TMP_DIR/scripts/"

cat > "$TMP_DIR/skillforge.toml" <<'EOF'
[[categories]]
slug  = "workflow"
label = "Workflows"
blurb = "Reusable workflows."

[[categories]]
slug  = "meta"
label = "Meta"
blurb = "Skills about this repo."

[personas]
EOF

cat > "$TMP_DIR/skills/skillforge-help/SKILL.md" <<'EOF'
---
name: skillforge-help
description: Catalog navigator.
category: meta
---
# Help
EOF

cat > "$TMP_DIR/skills/skill-a/SKILL.md" <<'EOF'
---
name: skill-a
description: First fixture.
category: workflow
short_description: First.
---
# A
EOF

cat > "$TMP_DIR/skills/skill-b/SKILL.md" <<'EOF'
---
name: skill-b
description: Second fixture.
category: meta
short_description: Second.
---
# B
EOF

cat > "$TMP_DIR/README.md" <<'EOF'
# Test repo

<!-- BEGIN: AUTO-GENERATED SKILLS INDEX -->

placeholder

<!-- END: AUTO-GENERATED SKILLS INDEX -->
EOF

falhas=0

# 1. Fresh regen succeeds
if ! python3 "$TMP_DIR/scripts/regen_index.py" >/dev/null 2>&1; then
  echo "  FAIL: regen_index.py errored on valid input"
  falhas=$((falhas+1))
fi

if [[ ! -f "$TMP_DIR/skills/skillforge-help/refs/workflow.md" ]]; then
  echo "  FAIL: workflow.md ref not created"
  falhas=$((falhas+1))
fi
if [[ ! -f "$TMP_DIR/skills/skillforge-help/refs/meta.md" ]]; then
  echo "  FAIL: meta.md ref not created"
  falhas=$((falhas+1))
fi

# 2. --check is clean after regen
if ! python3 "$TMP_DIR/scripts/regen_index.py" --check >/dev/null 2>&1; then
  echo "  FAIL: --check reports drift right after regen"
  falhas=$((falhas+1))
fi

# 3. Mutate skill-a's category to unknown -> workflow becomes empty
sed -i 's/^category: workflow$/category: unknown-cat/' "$TMP_DIR/skills/skill-a/SKILL.md"

if python3 "$TMP_DIR/scripts/regen_index.py" --check >/dev/null 2>&1; then
  echo "  FAIL: --check should detect drift after mutating to unknown category"
  falhas=$((falhas+1))
fi

# Re-run normally; workflow.md should be removed (no skills point to it)
python3 "$TMP_DIR/scripts/regen_index.py" >/dev/null 2>&1
if [[ -f "$TMP_DIR/skills/skillforge-help/refs/workflow.md" ]]; then
  echo "  FAIL: stale workflow.md ref was not deleted"
  falhas=$((falhas+1))
fi

# 4. Missing skillforge.toml -> exit non-zero
rm "$TMP_DIR/skillforge.toml"
if python3 "$TMP_DIR/scripts/regen_index.py" >/dev/null 2>&1; then
  echo "  FAIL: regen_index.py should exit non-zero when skillforge.toml is missing"
  falhas=$((falhas+1))
fi

if (( falhas == 0 )); then
  echo "  ok: smoke test passes"
fi
exit $falhas
