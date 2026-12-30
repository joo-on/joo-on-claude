#!/usr/bin/env bash
# Tests for the HUD launcher: it must follow the installed plugin across updates.
# Runs against a throwaway config dir — never touches the real ~/.claude.
# Deletes nothing: the small temp dir is left for the OS to clean up.
# Usage: bash tests/test-launcher.sh
set -uo pipefail

LAUNCHER="$(cd "$(dirname "$0")/../../.." && pwd)/statusline/launcher.mjs"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/hud-launcher-test.XXXXXX")"

# The space in the path is deliberate: it breaks naive file URLs.
H="$WORK/my home/.claude"
CACHE="$H/plugins/cache/joo-on-claude/joo-on-claude"
mkdir -p "$H/hud"
cp "$LAUNCHER" "$H/hud/statusline.mjs"

fails=0
expect() { # name, expected substring, actual
  if [[ "$3" == *"$2"* ]]; then echo "PASS  $1"
  else echo "FAIL  $1 (wanted '$2', got '$3')"; fails=$((fails + 1)); fi
}
plugin() { # version — a fake HUD that echoes its version and its stdin
  mkdir -p "$CACHE/$1/statusline"
  echo "import { readFileSync } from 'fs'; console.log('v$1 ' + readFileSync(0, 'utf8'));" \
    > "$CACHE/$1/statusline/statusline.mjs"
}
prune() { mv "$CACHE/$1" "$WORK/pruned-$1"; }
entry() { # version, lastUpdated
  printf '{"scope":"user","installPath":"%s","version":"%s","lastUpdated":"%s"}' "$CACHE/$1" "$1" "$2"
}
record() { # comma-joined entries
  printf '{"version":2,"plugins":{"joo-on-claude@joo-on-claude":[%s]}}' "$1" > "$H/plugins/installed_plugins.json"
}
run() { echo payload | node "$H/hud/statusline.mjs" 2>/dev/null; }

plugin 1.0.0
record "$(entry 1.0.0 2026-01-01T00:00:00Z)"
expect "runs the installed version, stdin passed through" "v1.0.0 payload" "$(run)"

plugin 1.1.0
record "$(entry 1.1.0 2026-02-01T00:00:00Z)"
expect "follows an update while the old version still exists" "v1.1.0" "$(run)"

prune 1.0.0
expect "survives the old version being pruned" "v1.1.0" "$(run)"

plugin 1.2.0
record "$(entry 1.1.0 2026-02-01T00:00:00Z),$(entry 1.2.0 2026-03-01T00:00:00Z)"
expect "picks the most recently updated of several entries" "v1.2.0" "$(run)"

prune 1.2.0
expect "skips an entry whose files are gone" "v1.1.0" "$(run)"

echo '{"version":2,"plugins":{}}' > "$H/plugins/installed_plugins.json"
expect "says so when the plugin is uninstalled" "plugin not found" "$(run)"

echo 'not json' > "$H/plugins/installed_plugins.json"
expect "says so when the record is unreadable" "plugin not found" "$(run)"

echo
if [ "$fails" -eq 0 ]; then echo "All tests passed"; else echo "$fails failed"; exit 1; fi
