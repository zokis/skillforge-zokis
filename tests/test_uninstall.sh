#!/usr/bin/env bash
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UNINSTALL="$REPO_ROOT/uninstall.sh"

falhas=0

test_removes_managed_only() {
  local tmp_claude tmp_gemini tmp_codex
  tmp_claude="$(mktemp -d)"
  tmp_gemini="$(mktemp -d)"
  tmp_codex="$(mktemp -d)"

  mkdir -p "$tmp_claude/skills/managed-claude"
  touch "$tmp_claude/skills/managed-claude/.skillforge-managed"
  mkdir -p "$tmp_claude/skills/personal-claude"

  mkdir -p "$tmp_gemini/skills/managed-gemini"
  touch "$tmp_gemini/skills/managed-gemini/.skillforge-managed"
  mkdir -p "$tmp_gemini/skills/personal-gemini"

  mkdir -p "$tmp_codex/skills/managed-codex"
  touch "$tmp_codex/skills/managed-codex/.skillforge-managed"
  mkdir -p "$tmp_codex/skills/personal-codex"

  if ! CLAUDE_HOME="$tmp_claude" GEMINI_HOME="$tmp_gemini" CODEX_HOME="$tmp_codex" \
        "$UNINSTALL" >/dev/null 2>&1; then
    echo "  FAIL: uninstall errored"
    return 1
  fi

  if [[ -d "$tmp_claude/skills/managed-claude" ]]; then
    echo "  FAIL: managed Claude dir was not removed"; return 1
  fi
  if [[ ! -d "$tmp_claude/skills/personal-claude" ]]; then
    echo "  FAIL: personal Claude dir was removed by mistake"; return 1
  fi

  if [[ -d "$tmp_gemini/skills/managed-gemini" ]]; then
    echo "  FAIL: managed Gemini dir was not removed"; return 1
  fi
  if [[ ! -d "$tmp_gemini/skills/personal-gemini" ]]; then
    echo "  FAIL: personal Gemini dir was removed by mistake"; return 1
  fi

  if [[ -d "$tmp_codex/skills/managed-codex" ]]; then
    echo "  FAIL: managed Codex dir was not removed"; return 1
  fi
  if [[ ! -d "$tmp_codex/skills/personal-codex" ]]; then
    echo "  FAIL: personal Codex dir was removed by mistake"; return 1
  fi

  echo "  ok: removes managed dirs from all three CLIs"
}

test_nothing_to_remove() {
  local tmp
  tmp="$(mktemp -d)"
  if ! CLAUDE_HOME="$tmp" GEMINI_HOME="$tmp" CODEX_HOME="$tmp" \
        "$UNINSTALL" >/dev/null 2>&1; then
    echo "  FAIL: uninstall on empty homes errored"
    return 1
  fi
  echo "  ok: uninstall is a no-op on empty homes"
}

test_removes_managed_only || falhas=$((falhas+1))
test_nothing_to_remove    || falhas=$((falhas+1))

exit $falhas
