#!/usr/bin/env bash
# Tests for hooks/scripts/journal-reminder.sh.
# Run: bash skills/journal/tests/test-reminder.sh
# Works in a fresh mktemp directory and leaves it for the OS to clean up.
set -u
HOOK="$(cd "$(dirname "$0")/../../.." && pwd)/hooks/scripts/journal-reminder.sh"
T=$(mktemp -d)
fail=0

check() { # name, expected (speaks|silent), project dir
  local out rc got
  out=$(cd "$T" && CLAUDE_PROJECT_DIR="$3" bash "$HOOK" </dev/null 2>&1)
  rc=$?
  [ -n "$out" ] && got=speaks || got=silent
  if [ "$rc" = 0 ] && [ "$got" = "$2" ]; then
    echo "ok   $1"
  else
    echo "FAIL $1 (rc=$rc, $got)"
    fail=1
  fi
}

mkdir -p "$T/on/docs/journal" "$T/on/apps/rn" "$T/off/docs" "$T/plain dir/docs/journal"
git init -q "$T/on"
git init -q "$T/off"

check "repo with docs/journal" speaks "$T/on"
check "subdirectory of that repo" speaks "$T/on/apps/rn"
check "repo without docs/journal" silent "$T/off"
check "non-git directory, space in path" speaks "$T/plain dir"
check "missing directory" silent "$T/nope"
exit $fail
