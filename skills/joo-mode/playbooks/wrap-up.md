# Wrap up

Do this at the end of every playbook.

1. **Check the changes**: Read `git status` and `git diff`. Look for changes that nobody requested, temporary files, and deliberate breaks that you did not restore.
2. **Journal**: If the project has `docs/journal/`, follow the rules of the `joo-on-claude:journal` skill. If it does not, skip this and do not create the directory. Record these two as `Decision (AI)`, because `joo-reflect` reads them:
   - a step that you skipped, and the reason
   - a request that no playbook fitted
3. **Report**: Say what you did, what you verified, and what you did not verify (`../principles/label-claims.md`).
4. **Stop**: Only suggest the next work (`../principles/only-the-step.md`). Commit or push only when the user requests it.
