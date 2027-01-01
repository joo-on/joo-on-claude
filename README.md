# joo-on-claude

Personal Claude Code plugin — HUD statusline and more.

## Features

### HUD (Statusline)

A two-line statusline inspired by OMC. `setup` puts a small launcher in
`~/.claude/hud/` that finds the installed plugin on every run, so a plugin update
applies to the HUD without reinstalling. Run `hud remove` before uninstalling the plugin.

Three lines, one category each, so every number keeps a fixed position instead of
sliding around as activity changes. Each stays in the 60-character range.

```
~/w/mac-cfg (main) [Opus 5 (1M)·xhigh] expl ▓▓▓▓░░░░░░ 42% 14:30
up 3h | $18.80 | +1204/-318 | ⚡5h 100%(1h37m) 7d 41% | cache:91%
tool:Read | agents:2[explore(45s),plan(2m)] | skill:handoff | 3/7
```

1. **Identity** — path, branch, model + reasoning effort, output style abbreviated
   (`expl`, `learn`; hidden when it is `default`), context bar, clock. The model name
   drops the word "context", so `Opus 5 (1M context)` shows as `Opus 5 (1M)`.
2. **Budget** — session duration, estimated cost, lines changed, both rate-limit
   windows, prompt-cache health. Drawn straight from the payload, so it survives a
   transcript that cannot be parsed.
3. **Activity** — last tool, running agents with elapsed time, last skill, todo
   progress. Read from the transcript, and the line is omitted entirely when there
   is nothing to show.

Two fields are worth reacting to.

The rate-limit countdown attaches to whichever window is more consumed, so
`⚡5h 100%(1h37m)` in red means that window is spent and says when it returns.

The prompt cache has three states, and the warning ones carry their price:

| Shown | Meaning |
|---|---|
| `cache:91%` | Healthy. Session-cumulative hit ratio, so it lags — a fresh miss barely moves it |
| `cache:9m(420k)` | Warm but expiring in 9 minutes; going cold re-caches 420k tokens |
| `cache:cold(420k)` | Already cold. The next request re-caches 420k tokens |

The number in parentheses is the size of the current context prefix that would be
re-cached — not the session's cumulative token usage. It is what turns "the cache
is about to lapse" into a decision: step away and pay it, or finish the thought
first. It is omitted when Claude Code has not reported a size yet.

`cost` is an estimate at API list price, not your bill; on a subscription it is a
measure of intensity rather than money owed, and it resets on `/clear`.

**`refreshInterval` is required** — see the `hud` skill. Without it the clock and
the agent timers only advance when a message lands.

## Install

```
/plugin install joo-on/joo-on-claude
```

## Setup

```
/joo-on-claude:hud setup
```

## Commands

| Command | Description |
|---------|-------------|
| `/joo-on-claude:hud setup` | Install and configure the HUD |
| `/joo-on-claude:hud status` | Show HUD status — launcher, settings, Node version, render check |
| `/joo-on-claude:hud remove` | Remove the HUD and restore the original statusline |

## Skills

| Skill | Description |
|-------|-------------|
| `/joo-on-claude:code-quality [target]` | 9-dimension code-quality report (4 parallel Explores, writes `quality-YYYYMMDD-HHmmss.md`) |
| `/joo-on-claude:code-explore [target]` | Deep dive into structure, dependencies, and tests via 3–5 parallel Explores (writes `code-<slug>-<ts>.md`) |
| `/joo-on-claude:merge-permissions [apply]` | Merge `settings.local.json` into `~/.claude/settings.json` (dry-run by default; warns on widening; auto-backup; deny rules are union-only) |
| `/joo-on-claude:claude-backup [backup\|list\|restore]` | Snapshot `~/.claude/` to `~/.claude-backup/claude-<ts>/` (sibling dir — survives a reinstall). Strict allowlist that also keeps each project's auto memory; caches, transcripts, session state and bot tokens excluded. Restore is dry-run by default and additive. |
| `journal` | Add an entry to `docs/journal/YYYY-MM-DD.md` at the end of each step that has something `git log` does not show: decisions (user or AI), rejected alternatives, corrections, unchecked results, things learned. Runs on its own in projects that have a `docs/journal/` directory; say "일지 시작" to start one. Idea from the journal in Toby Lee's [tstack](https://github.com/tobyilee/tstack). |
| `/joo-on-claude:joo-mode [task]` | Work one step at a time with a playbook: investigate, fix, or build. Each one ends with the same wrap-up (check the diff, journal, report, stop). Five principles guide the decisions. Runs only when you call it. Ideas from Toby Lee's [tstack](https://github.com/tobyilee/tstack) and poteto's [pstack](https://github.com/cursor/plugins/tree/main/pstack). |
| `/joo-on-claude:joo-reflect [start-date]` | Read the journal and `git log`, find problems that happened two or more times, and propose the strongest way to prevent each one. Changes nothing before you approve. Needs `docs/journal/`. Idea from tstack's `t-reflect`. |
| `handoff` | Write a forward-looking brief for the next session to `.claude/reports/handoff/handoff-TS.md` — Key Decisions, Traps to Avoid, line-numbered file refs, status-form Open Work, ~2K token budget. Triggers: "handoff", "세션 인계", etc. |
| `catchup` | Resume from the newest handoff — Read-verifies every referenced file (✅Confirmed / ⚠️Shifted / ❌Missing / ❓Ambiguous), cross-checks `git status` / `git log`, then **stops** for instruction. Triggers: "catchup", "이어서 작업", etc. |
| `tdd-team` | 3-agent Red-Green-Refactor TDD orchestration. Picks a mode first (New Feature / Bug Fix / Characterization / Refactoring — the last two skip RED), detects the test command, flags untestable targets, then runs sequential agent calls with user checkpoints. Triggers: "start TDD", "TDD 시작", "test first", etc. |

## Journal Hook

`journal-reminder.sh` runs on `SessionStart`. In a project that has a `docs/journal/` directory, it tells Claude to write a journal entry at the end of each step. It only adds context and never blocks anything.

## Safety Hooks

Two safety hooks are registered automatically when the plugin is installed, both on `PreToolUse`.

| Hook | Event / Matcher | Role |
|------|-----------------|------|
| `block-dangerous-bash.sh`    | `PreToolUse` / `Bash`         | Blocks destructive or credential-leaking commands such as `rm -rf`, `curl \| sh`, `chmod 777`, `git push --force` / `--mirror` |
| `block-dangerous-write.sh`   | `PreToolUse` / `Write\|Edit`  | Validates file writes via a three-tier policy (see below) |

### When a hook itself fails

Both safety hooks set `"onFailure": "block"`, so if one cannot start, times out, or exits with anything other than 0 or 2, the tool call is blocked instead of going through unchecked. This requires Claude Code 2.1.295 or later.

If a hook breaks, Claude's `Bash` or `Write`/`Edit` calls (whichever that hook guards) stay blocked until it is fixed. To recover, run `claude plugin disable joo-on-claude@joo-on-claude` in your own terminal, restart Claude Code, and re-enable the plugin after fixing it. While it is disabled, neither hook protects you.

### Write hook — three-tier policy

- **Tier 1 — always blocked (cannot be overridden):** `.env*`, `credentials/secret/token/password/apikey.*`, `~/.ssh/id_*`, `~/.ssh/authorized_keys`, `~/.ssh/known_hosts`, `~/.aws/credentials`, `~/.gcloud/`, `~/.kube/config`, `~/.gnupg/`
- **Tier 2 — blocked by default, can be opted in per project:** system paths (`/etc`, `/usr`, `/System`, `/Library`, `/bin`, `/sbin`, `/var`, `/tmp`, `/private`), `~/.ssh/config`, `~/.aws/config`, anything outside the project directory
- **Tier 3 — always allowed:** inside the project, and `~/.claude/`

"Inside the project" is auto-detected from `$CLAUDE_PROJECT_DIR`, with fallbacks to the hook payload's `cwd`, the shell's `pwd`, and a `git rev-parse --show-toplevel` promotion to the repo root.

### Per-project allowlist

To opt out of Tier 2 for a project, create this file at the project root:

```
<project>/.claude/hook-write-allowlist
```

One glob pattern per line; `~` expands to `$HOME`; lines starting with `#` are comments. **Tier 1 cannot be unblocked via the allowlist** — even an accidental entry will not let a private key through.

For example, a dotfiles / machine-config project (a repo that manages `~/.zshrc`, `~/.config/**`, etc.) might use:

```
# Example — dotfiles / machine-config project
~/.zshrc
~/.config/**
~/Library/Preferences/com.apple.**
```

This example is illustrative only — each project decides its own allowed paths.

## Requirements

- Node.js 18+
- Claude Code

## License

MIT. See [`LICENSE`](LICENSE).

Portions derived from third-party MIT-licensed projects — see [`NOTICES.md`](NOTICES.md) for attribution.
