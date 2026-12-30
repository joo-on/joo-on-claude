---
name: hud
description: Install, configure, or remove the joo-on-claude HUD statusline — a two-line status bar showing path, branch, model, context-window usage, session cost, rate limit and clock on line 1, and the last tool, running agents with elapsed time, the last skill, and todo progress on line 2. Trigger on "hud setup", "install the hud", "statusline 설치", "HUD 설치", "상태줄 설정", "hud status", "HUD 상태", "hud remove", "HUD 제거", "상태줄 없애줘", or when the user asks why their statusline is blank or out of date. Do NOT trigger for editing settings.json in general — use the settings tooling for that.
argument-hint: "[setup|status|remove]"
allowed-tools: Read, Write, Edit, Bash(mkdir:*), Bash(cp:*), Bash(rm:*), Bash(ls:*), Bash(test:*), Bash(node:*), Bash(diff:*)
model: opus
---

# HUD Skill

Install and manage the joo-on-claude HUD (Heads-Up Display) statusline.

Read `$ARGUMENTS` to pick the operation. With no argument, default to `setup`.

## How the install works

Setup copies a small **launcher** (`statusline/launcher.mjs`) to `~/.claude/hud/statusline.mjs`. On every run the launcher reads `~/.claude/plugins/installed_plugins.json`, finds where the plugin is installed now, and loads the real `statusline/statusline.mjs` from there.

- **Why not a symlink or a copy of the HUD:** plugins install into a versioned directory (`.../joo-on-claude/0.15.0`). A link stays on the old version after an update and dangles once that directory is pruned; a copy never changes at all. The launcher follows updates without re-running `setup`.
- **What it costs:** the launcher itself is a copy, so a change to `launcher.mjs` needs `setup` again. `status` detects that. If the plugin is uninstalled, the statusline shows a one-line "plugin not found" message until you run `remove`.

## `setup` (default)

1. **Create the directory and replace any previous install:**
   ```bash
   mkdir -p ~/.claude/hud
   rm -f ~/.claude/hud/statusline.mjs ~/.claude/hud/.cache.json
   cp "${CLAUDE_PLUGIN_ROOT}/statusline/launcher.mjs" ~/.claude/hud/statusline.mjs
   ```
   Keep the `rm -f`: versions before 0.15.1 installed a symlink here, and `cp` would write through it into the plugin. It also clears `.cache.json`, which older versions of the statusline wrote and current versions do not.

2. **Verify the launcher finds the HUD:**
   ```bash
   echo '{"cwd":"'"$PWD"'"}' | node ~/.claude/hud/statusline.mjs
   ```
   This should print the path line. If it prints `HUD: plugin not found or failed to load`, or the copy failed, report the stderr output instead of continuing.

3. **Point settings.json at it.** Read `~/.claude/settings.json` and set:
   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "node ~/.claude/hud/statusline.mjs",
       "refreshInterval": 5
     }
   }
   ```
   Overwrite any existing `statusLine` value. Preserve every other key in the file.

   **`refreshInterval` is not optional for this HUD.** Without it the statusline
   only re-renders on events, so the clock drifts while you read, and a running
   agent's elapsed time freezes at whatever it was when the last message landed —
   which defeats the point of showing it. 5 seconds is the recommended value;
   the minimum Claude Code accepts is 1.

4. **Check the Node version:**
   ```bash
   node --version
   ```
   Warn if it is below 18.

5. **Report:** tell the user the HUD is installed and that restarting Claude Code (`/exit`, then start again) applies the new statusline.

## `status`

Report four things:

1. **Launcher** — `diff ~/.claude/hud/statusline.mjs "${CLAUDE_PLUGIN_ROOT}/statusline/launcher.mjs"`
   - a symlink (`test -L`) → `⚠️ symlink (legacy)`; it does not follow plugin updates, so suggest re-running `setup`
   - identical → `✅ current`
   - different → `⚠️ outdated`; suggest re-running `setup`
   - missing → `❌ not installed`
2. **Settings** — whether `statusLine.command` in `~/.claude/settings.json` is `node ~/.claude/hud/statusline.mjs`
3. **Node** — `node --version`, flagged if below 18
4. **Render check** — confirm the launcher finds and runs the HUD:
   ```bash
   echo '{"cwd":"'"$PWD"'"}' | node ~/.claude/hud/statusline.mjs
   ```

Print it as a short block:

```
HUD Status:
- Launcher: ✅ current
- Settings: ✅ configured
- Node:     ✅ v22.11.0
- Render:   ✅ renders
```

## `remove`

1. Remove the `statusLine` field from `~/.claude/settings.json`, preserving every other key.
2. Delete the directory:
   ```bash
   rm -rf ~/.claude/hud
   ```
3. Report that the HUD is removed and that restarting Claude Code restores the default statusline.

## Troubleshooting a blank statusline

The statusline writes diagnostics to **stderr**, so a failure is no longer silent. Run it by hand against a minimal payload to see what it says:

```bash
echo '{"cwd":"'"$PWD"'"}' | node ~/.claude/hud/statusline.mjs
```

Line 1 renders even when the transcript cannot be parsed — the two are handled separately on purpose, so a transcript problem costs you line 2 only.

## Environment variables

- `CLAUDE_CONFIG_DIR` — Claude's config directory (default `~/.claude`). Honour it in every path this skill touches.
- `CLAUDE_PLUGIN_ROOT` — set by Claude Code to this plugin's root. `setup` copies the launcher from there; never hardcode a path into the plugin cache.
