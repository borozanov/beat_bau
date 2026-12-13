# GEMINI.md — BeatBau

Instructions for Gemini working in this repository, in Gemini CLI or Antigravity CLI (`agy`).
**One set of rules binds every agent here.** They live in `CLAUDE.md` and `.claude/project.md`,
imported below, and they bind you exactly as they bind Claude. Where they say "Claude", read
"the agent".

> **This file is a kept document, tracked in git.** Keep the rules themselves in `CLAUDE.md`, not
> here, so the two agents never drift apart. This file only adds what is specific to Gemini (R12).

<!-- Two include forms, so both Gemini tools load the same rules once. Gemini CLI uses the first
line (it reaches .claude/project.md through CLAUDE.md). Antigravity CLI (agy) pulls in a file
only with its link form, the two lines after it. Each tool ignores the other's form (R12). -->
@./CLAUDE.md
@[CLAUDE.md](./CLAUDE.md)
@[.claude/project.md](./.claude/project.md)

## Working next to Claude

Claude (Claude Code) builds most of this project, often on several branches at once.

- **Look before you start.** List the open pull requests (`gh pr list`), the local branches
  (`git branch -vv`) and the worktrees (`git worktree list`).
  - Never edit files that another open branch or a worktree is changing.
  - A worktree can hold uncommitted work, so never touch one you didn't create.
- **IDs:** propose new ones (F\*, R\*, M\*, D\*, I-0xx) as "proposed", and let the owner assign them.
  Never take one yourself; other branches may already use the next number (`CLAUDE.md` §4).
- **Git:**
  - Commits, pushes and pull requests happen only on the owner's go-ahead.
  - Never push to `main`, never merge, never force-push a branch someone else uses.
- **Reviews and evaluations change no files.**
  - Report each finding with its severity, evidence (`path:line` or a document's §), the fix and
    its size.
  - State any disagreement with an earlier decision, or with Claude's work, plainly, so the owner
    can settle it.
- **Answers:** end every answer to the owner with a short TLDR and the next steps. This is the
  owner's standing preference.
