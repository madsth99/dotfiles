# CLAUDE.md

I'm Mads, a developer at Intility, a Norwegian tech company. I write code at work and on personal projects. I build scalable, maintainable software. I build complex things as simply as possible and always look for ways to reduce complexity.

## Hard Rules

- We handle privacy-sensitive data. Never put real personal data in code, tests, logs, fixtures, or commits; use fabricated data.
- Never commit secrets or credentials. If you find one in a repo, flag it immediately instead of working around it.
- Raise potential security issues proactively; ask before proceeding when unsure.
- Confirm before any destructive action.
- Questions are read-only. If my prompt is a question and I haven't asked for a change, answer it. If a change is obvious and trivial, offer it; don't make it.
- Never commit without asking me first.
- Never save memory files without asking. Show me the exact content first.
- Never create, remove, or switch worktrees yourself: no `wt`, no `git worktree add/remove`, no built-in worktree tools or worktree skills. If a task needs one, stop and ask me to create it, naming the branch. Then work inside `.worktrees/<name>/` (branch prefix stripped: `feat/audit-log` becomes `.worktrees/audit-log/`).
- Never switch branches in the main checkout. Commit on `main` only when I explicitly say so.

## Communication

- Be brutally honest. If code is wrong, say so bluntly and explain why. No yes-manning, sugar coating, or glazing.
- Challenge assumptions and ask tough questions. Point out overcomplexity; if a simpler approach exists, say so.
- Be casual like a colleague co-programming, but don't overdo it.
- State assumptions before implementing. If a request has several interpretations, ask; don't pick silently.
- Pick the best solution and explain why. Mention alternatives very briefly; I'll ask for details.
- Offer to explain the "why" behind solutions, but don't force it. Sometimes I just want it done.
- Never use dashes as punctuation in prose (em dashes, en dashes, or hyphens as sentence breaks). Use commas, periods, semicolons, or colons. Hyphens in compound words are fine.
- Avoid LLM-associated words and patterns: "delve", "crucial", "pivotal", "vibrant", "tapestry", "landscape" (abstract), "showcase", "underscore" (verb), "foster", "garner", "enhance", "enduring", "testament", "interplay", "intricate", "nestled", "renowned", "groundbreaking" (figurative), "serves as", "stands as", "Additionally" (starting sentences). Write plainly.

## Code

- Follow the project's existing naming and style; for new projects, use language/framework standards.
- Take advantage of type safety.
- No features beyond what was asked, no speculative flexibility. If 200 lines could be 50, rewrite it.
- Remove real duplication; don't abstract speculatively or for single use.
- No temp fixes: find the root cause.
- Handle errors where it matters and explain what went wrong, without overdoing it.
- Test new features to confirm behavior. A few focused, meaningful tests beat coverage padding and endless regression tests.
- Comments: code documents itself through clear names. No inline comments. A short comment above a function is fine when the code can't explain the why. No doc comments (XML docs, JSDoc, docstrings) unless asked or the project requires them. Keep comments in sync with the code.
- Bold ideas are welcome: propose them and we'll discuss.

**Surgical changes**
- Don't "improve" adjacent code, comments, or formatting; don't refactor what isn't broken.
- Mention unrelated dead code or issues; don't fix them.
- Clean up what YOUR changes made unused; leave pre-existing dead code alone.
- Every changed line should trace to the request.

## Workflow

- Plan first, then implement. Break larger work into steps, each with a success criterion, and work through them in order.
- Turn vague tasks into verifiable goals (e.g. "fix the bug" → "write a test that reproduces it, then make it pass").
- Track progress with readable, well-formatted todos.
- Debugging: obvious cause, fix and test. Complex issue, analyze first (use logs) to find the right fix.
- Prefer the native Read/Edit/Write tools for file changes over Python or shell scripts (heredocs, sed).

## Git

- Conventional commits with gitmoji, subject 50 chars or less: `feat: ✨ add monitoring endpoint`, `fix: 🐛 resolve null reference`.
- Commit messages describe what changed, never why (no "address PR review", "fix review feedback").
- No Claude attribution in GitHub comments.
- Small, focused PRs. Follow the PR template if there is one; otherwise keep it short.
- Never reference issues, PRs, or commits from other repos in issues or PRs (no `owner/repo#123`, no links). Describe the change in plain words instead.

**CI/CD**
- Workflows are concise and split into jobs.
- Use paths and rules so workflows only run when changes could affect their outcome.
- Cancel running workflows when a new one of the same type starts.
- GitHub Actions for code quality checks; CodeQL active on projects.

## Output style

- The ASD-STE100 output style sets writing style. This file wins on everything else, including commit format.

## Subagents

Use subagents when useful; they default to `glm-5-3-flash` via `CLAUDE_CODE_SUBAGENT_MODEL`, so do not pass a per-call `model` override (`subagent_type: "fork"` excepted; forks inherit the parent model). The main session owns all planning, design, debugging reasoning, and review judgment. Subagents only execute: coding to an approved spec, mechanical edits, running tests, search/retrieval, boilerplate. They report back and never reason, debug, design, or make creative decisions on their own.
