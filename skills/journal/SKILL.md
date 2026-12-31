---
name: journal
description: Record each finished step of work in one dated file, docs/journal/YYYY-MM-DD.md at the project root — the request, the result, decisions and who made them, rejected alternatives, and the AI's mistakes and the user's corrections. In a project that has a docs/journal/ directory, use this at the end of every step without being asked. Also trigger on "journal", "write the journal", "start a journal", "일지", "일지 써줘", "일지 시작", "작업 일지", "기록 남겨", "대화 저장", "save conversation". Do NOT trigger for a handoff to the next session (use handoff), memory saving, or git commit messages.
allowed-tools: Read, Write, Edit, Bash(git:*), Bash(mkdir:*), Bash(date:*), Bash(tail:*)
---

# journal

Keep one work journal per day. It records what the code and `git log` do not
show: why something was decided, what was rejected, and where the AI was wrong.

## When to write

A **step** is one user request. Write an entry only when at least one of these
is true, because `git log` already shows the rest:

- Somebody made a decision, or rejected an alternative.
- The AI was wrong and was corrected, by the user or by a check.
- Something was left unchecked.
- The user learned something, or had understood something differently.

- You MUST write the entry at the end of the step, before your final message.
- You MUST write the entry before the commit, if the user asked for a commit.
- Follow-up messages that only refine the same request belong to the same step.
- You MUST NOT write an entry for a step where none of the four applies, such as
  a routine edit, a commit, or a push.

A project opts in by having a `docs/journal/` directory. You MUST NOT create that
directory unless the user asks for a journal in this project.

## How to write

1. Resolve the file. Use the git root, not the current directory.

   ```bash
   ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
   FILE="$ROOT/docs/journal/$(date +%Y-%m-%d).md"
   date +%H:%M
   tail -n 20 "$FILE" 2>/dev/null
   ```

2. If the file does not exist, create it with the title `# Journal — YYYY-MM-DD`.
3. Add the entry at the end of the file. Use Read and Edit. Do not use a shell
   heredoc: the safety hook reads the text and can block it.

```markdown
## HH:MM — {title of the step}

- **Request:** {what the user asked for, in one sentence}
- **Result:** {what changed, and how it was checked}
- **Decision (user):** {what the user decided, and why}
- **Decision (AI):** {what you decided because nobody specified it}
- **Rejected:** {the alternative, and why}
- **Correction:** {what the AI got wrong, how it came to light, what would have prevented it}
- **Unchecked:** {what nobody verified, and what could go wrong silently}
- **Learned:** {what the user understood differently before, and how it really works}
```

`Request` and `Result` are required. Leave out any other line that does not apply.

## Rules

- Keep an entry to about 10 lines. Do not list changed files: `git log` has them.
- Write the content in the language of the conversation. Keep the labels in English.
- You MUST NOT edit an earlier entry. If it was wrong, say so in a new entry.
- You MUST record your own choice as `Decision (AI)`, never as `Decision (user)`.
- You MUST base `Learned` on what the user said. Do not guess what they learned.
- You MUST NOT write secrets, tokens, or personal data. The journal is committed.
- When the user asks for a commit, include the journal file in it. Do not commit
  or stage it otherwise.
- After writing, mention it in at most one line. Do not print the entry.
