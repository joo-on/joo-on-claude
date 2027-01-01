---
name: joo-reflect
description: Find problems that happened two or more times in the work journal and git log, and propose changes to joo-mode, hooks, or rules. Applies only what the user approves. Use only when the user calls /joo-reflect directly.
argument-hint: "[start-date]"
disable-model-invocation: true
---

# joo-reflect

Improve the way of working. You MUST NOT change any file before the user approves.
Reply in the language of the conversation.

## Steps

1. **Range**: Read `docs/journal/*.md` and the `git log` for the same period. Start from the date in the argument. Without an argument, start after the last journal entry with the title `joo-reflect`. If there is none, read everything. If there is no journal, say so and stop.
2. **Signals**: Collect these, and write the date and entry of each one.
   - a correction of the AI by the user or a check (`Correction`)
   - a skipped step, or a request that no playbook fitted (`Decision (AI)`)
   - an assumption that later proved wrong
   - a commit that corrects the commit just before it
3. **Rule of two**: Propose a change only for a problem that happened in two or more different steps. Defer a problem that happened once. Count the problems that the last reflect deferred.
4. **Existing rules**: Look for a rule that already prevents the problem. If there is one and the problem still came back, do not write more text. Move to a stronger method.
5. **Method**: Choose the strongest method that is possible.
   1. The structure makes the mistake impossible.
   2. A script or hook blocks it.
   3. A test catches it.
   4. A written rule forbids it. This is the weakest, because nothing fails when somebody skips it.
6. **Propose**: Show the proposals in the format below, and stop.
7. **Apply**: Change only what the user approved.
8. **Record**: Write a journal entry with the title `joo-reflect`. List what was accepted, rejected, and deferred.

## Format of the proposals

| Verdict | Problem | Where it happened | Proposal | Method | Files to change |
|---|---|---|---|---|---|

The verdict is one of three: **Accept** (recommended), **Reject** (give the reason),
**Defer** (happened once).

## Where to apply a change

- If it fits every project, apply it to the working copy of the joo-on-claude repository. If you do not know the path, ask.
- If it fits only one project, apply it to the `CLAUDE.md`, tests, or hooks of that project.
- You MUST NOT edit files under `plugins/cache/`. The next update deletes those edits.

Before you add a rule, look for a rule that you can delete or merge.
