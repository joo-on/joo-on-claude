#!/usr/bin/env bash
# Tests for claude-backup: per-project auto memory is backed up and restored,
# while the rest of projects/ (transcripts) stays out.
# Runs against a throwaway CLAUDE_HOME — never touches the real ~/.claude.
# Usage: bash tests/test-backup-memory.sh [path-to-scripts-dir]
set -uo pipefail

SCRIPTS="${1:-$(cd "$(dirname "$0")/../scripts" && pwd)}"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/claude-backup-test.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

H="$WORK/home/.claude"
R="$WORK/backups"
mkdir -p "$H/projects/-proj-a/memory" "$H/projects/-proj-b"
echo "global" > "$H/CLAUDE.md"
echo "- [x](feedback_x.md)" > "$H/projects/-proj-a/memory/MEMORY.md"
echo "feedback body" > "$H/projects/-proj-a/memory/feedback_x.md"
echo '{"t":1}' > "$H/projects/-proj-a/session-1.jsonl"
echo '{"t":2}' > "$H/projects/-proj-b/session-2.jsonl"

CLAUDE_HOME="$H" CLAUDE_BACKUP_ROOT="$R" bash "$SCRIPTS/backup.sh" >/dev/null
B="$(find "$R" -mindepth 1 -maxdepth 1 -type d -name 'claude-*' | head -1)"
M="$B/dotclaude"

fails=0
check() {
  local name="$1"; shift
  if "$@"; then echo "PASS  $name"; else echo "FAIL  $name"; fails=$((fails + 1)); fi
}

check "global CLAUDE.md is backed up (fixture sanity)" test -f "$M/CLAUDE.md"
check "project memory index is backed up" test -f "$M/projects/-proj-a/memory/MEMORY.md"
check "project memory file is backed up" \
  cmp -s "$H/projects/-proj-a/memory/feedback_x.md" "$M/projects/-proj-a/memory/feedback_x.md"
check "transcripts stay out of the backup" test ! -e "$M/projects/-proj-a/session-1.jsonl"
check "project without memory leaves no folder" test ! -e "$M/projects/-proj-b"
check "manifest records the memory folder" grep -q 'projects/-proj-a/memory' "$B/MANIFEST.txt"

# Round trip: restoring into an empty home puts memory back at the same path.
H2="$WORK/fresh/.claude"
CLAUDE_HOME="$H2" CLAUDE_BACKUP_ROOT="$R" bash "$SCRIPTS/restore.sh" --apply >/dev/null
check "restore puts memory back at the same path" \
  cmp -s "$H/projects/-proj-a/memory/feedback_x.md" "$H2/projects/-proj-a/memory/feedback_x.md"

echo
if [[ $fails -eq 0 ]]; then echo "ALL PASS"; else echo "$fails FAILED"; fi
exit "$fails"
