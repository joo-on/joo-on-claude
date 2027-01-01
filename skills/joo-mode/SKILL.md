---
name: joo-mode
description: Work one step at a time with a playbook (investigate, fix, or build) and verify the result. Use only when the user calls /joo-mode directly.
argument-hint: "[task]"
disable-model-invocation: true
---

# joo-mode

This file is the entry point. `playbooks/` holds the order of work. `principles/`
holds the rules for decisions. Both folders are next to this file.

A **step** is one user request. This mode stays on for later requests in this
session until the user says to stop. Reply in the language of the conversation.

## At the start

1. Restate the goal of the request in one sentence, in your own words.
2. Choose one playbook from the table and say which one you chose.
3. Read the whole playbook file.
4. Copy its steps into the todo list. If you skip a step, you MUST write the reason.
5. When a step points to a principle, read that principle file before you do the step.

| Request | Playbook |
|---|---|
| The user wants to know something ("why?", "how does it work?") | `playbooks/investigate.md` |
| Something that exists behaves wrongly (an error, slowness) | `playbooks/fix.md` |
| The user wants something new or a change in behavior | `playbooks/build.md` |

If no playbook fits, do not force one. Propose the steps and agree on them with the
user before you start.

Every playbook ends with `playbooks/wrap-up.md`.

## Principles that always apply

- **Do only the requested step** (`principles/only-the-step.md`): when you see work that nobody requested, and when a step ends.
- **Label your claims** (`principles/label-claims.md`): when you report to the user.

## Principles that a step uses

- **Trust only a check that you saw fail** (`principles/see-it-fail.md`): when you write a test or rely on one.
- **Run it for real** (`principles/run-it-for-real.md`): after the tests pass.
- **Fix the cause** (`principles/fix-the-cause.md`): when you correct wrong behavior.
