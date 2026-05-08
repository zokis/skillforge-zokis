#!/usr/bin/env bash
# Tests for install.sh — uses a temporary CLAUDE_HOME, doesn't touch the real one.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL="$REPO_ROOT/install.sh"

falhas=0

make_tmp_home() {
  local tmp
  tmp="$(mktemp -d)"
  echo "$tmp"
}

test_no_claude() {
  local tmp
  tmp="$(mktemp -d)"
  rmdir "$tmp"
  if CLAUDE_HOME="$tmp" "$INSTALL" >/dev/null 2>&1; then
    echo "  FAIL: expected non-zero exit when CLAUDE_HOME does not exist"
    return 1
  fi
  echo "  ok: errors when CLAUDE_HOME does not exist"
}

test_fresh_install() {
  local tmp
  tmp="$(make_tmp_home)"
  mkdir -p "$tmp"
  if ! CLAUDE_HOME="$tmp" "$INSTALL" >/dev/null 2>&1; then
    echo "  FAIL: fresh install errored"
    return 1
  fi
  if [[ ! -f "$tmp/skills/generate-skill-from-notes/SKILL.md" ]]; then
    echo "  FAIL: SKILL.md was not copied"
    return 1
  fi
  if [[ ! -f "$tmp/skills/generate-skill-from-notes/.skillforge-managed" ]]; then
    echo "  FAIL: marker was not created"
    return 1
  fi
  echo "  ok: fresh install copies skill + writes marker"
}

test_managed_update() {
  local tmp
  tmp="$(make_tmp_home)"
  mkdir -p "$tmp/skills/generate-skill-from-notes"
  echo "old content" > "$tmp/skills/generate-skill-from-notes/SKILL.md"
  touch "$tmp/skills/generate-skill-from-notes/.skillforge-managed"
  if ! CLAUDE_HOME="$tmp" "$INSTALL" </dev/null >/dev/null 2>&1; then
    echo "  FAIL: managed update errored"
    return 1
  fi
  if grep -q "old content" "$tmp/skills/generate-skill-from-notes/SKILL.md"; then
    echo "  FAIL: managed directory was not updated"
    return 1
  fi
  echo "  ok: managed directory updates without prompting"
}

test_unmanaged_overwrite() {
  local tmp
  tmp="$(make_tmp_home)"
  mkdir -p "$tmp/skills/generate-skill-from-notes"
  echo "user content" > "$tmp/skills/generate-skill-from-notes/SKILL.md"
  echo "y" | CLAUDE_HOME="$tmp" "$INSTALL" >/dev/null 2>&1
  if grep -q "user content" "$tmp/skills/generate-skill-from-notes/SKILL.md"; then
    echo "  FAIL: original content was not overwritten"
    return 1
  fi
  if [[ ! -f "$tmp/skills/generate-skill-from-notes/.skillforge-managed" ]]; then
    echo "  FAIL: marker was not written after overwrite"
    return 1
  fi
  if [[ -d "$tmp/skills/generate-skill-from-notes.backup" ]]; then
    echo "  FAIL: backup dir was created (should not be)"
    return 1
  fi
  echo "  ok: unmanaged dir prompts and overwrites on 'y' (no backup)"
}

test_unmanaged_skip() {
  local tmp
  tmp="$(make_tmp_home)"
  mkdir -p "$tmp/skills/generate-skill-from-notes"
  echo "preserve" > "$tmp/skills/generate-skill-from-notes/SKILL.md"
  echo "n" | CLAUDE_HOME="$tmp" "$INSTALL" >/dev/null 2>&1 || true
  if ! grep -q "preserve" "$tmp/skills/generate-skill-from-notes/SKILL.md"; then
    echo "  FAIL: user content was modified despite 'n'"
    return 1
  fi
  echo "  ok: 'n' leaves user content intact"
}

test_no_claude            || falhas=$((falhas+1))
test_fresh_install        || falhas=$((falhas+1))
test_managed_update       || falhas=$((falhas+1))
test_unmanaged_overwrite  || falhas=$((falhas+1))
test_unmanaged_skip       || falhas=$((falhas+1))

exit $falhas
