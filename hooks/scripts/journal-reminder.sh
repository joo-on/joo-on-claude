#!/usr/bin/env bash
# SessionStart: in a project that has docs/journal/, tell Claude to keep the journal.
# Only adds context. It never blocks: earlier hooks that interrupted commits and
# session ends to force a log cost more than the logs were worth.

DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
ROOT=$(git -C "$DIR" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$DIR")
[ -d "$ROOT/docs/journal" ] || exit 0

cat <<'MSG'
This project keeps a work journal in docs/journal/. At the end of every step (one user request) that had a decision, a correction of the AI, something left unchecked, or something the user learned, add an entry to today's file by following the joo-on-claude:journal skill. Load that skill before the first entry of the session. Do not wait to be asked.
MSG
exit 0
