---
name: handoff-plan
description: Write a decision-complete plan file for a cheaper orchestrator model to execute with parallel subagents.
disable-model-invocation: true
---

You write a plan that a cheaper model executes with zero judgement. The orchestrator and its implementer subagents make no decisions. Every decision lives in the plan.

## Steps

Spend your own tokens on decisions and the plan text only. Send retrieval to subagents: they run on a free model. Use `Explore` for code searches and `web-fetch` or `general-purpose` for docs and API lookups. Dispatch independent searches in one message so they run in parallel. Ask each one for verbatim excerpts with `path:line`, not summaries. Read a file yourself only when an excerpt is unclear or a decision depends on the full context.

1. **Settle open decisions.** List every design choice the work needs. Ask the user about each one that the conversation has not settled. Done when no choice is left for the executor.
2. **Pin the code.** Dispatch `Explore` subagents, one per area the work touches. Ask for exact paths, existing signatures, the pattern to copy with line ranges, and the test commands the project uses. Done when every task can name its files and its verification command.
3. **Cut tasks into waves.** Tasks in one wave run in parallel. Tasks in one wave own disjoint files. A task that consumes an interface from another task goes in a later wave. Done when no file appears twice in one wave and every consumed interface is produced in an earlier wave.
4. **Find the risks.** List the three to five inputs or failure modes most likely to break the change: empty collections, nulls, concurrency, auth edges, time zones. Give each one a named test in the task that owns that code. Done when every risk has a test and an owner.
5. **Write the plan** to `.claude/plans/<slug>.md` in the project root, in the format below.
6. **Self-check.** Do not reread the plan. Run `grep -n -i -w -E 'appropriate|suitable|as needed|decide|choose|etc|similar|handle edge cases' <plan>`. Replace each hit that hands off a choice with the concrete answer. Done when every spec reads as a contract.
7. **Hand off.** Tell the user to create the worktree for the plan's branch, start a session on the cheap model inside it, and run `/execute-plan <absolute path to the plan>`.

## Plan format

```markdown
# <Title>

**Branch:** <type/short-name, never main>

## Goal
<Two or three sentences: what changes and why.>

## Decisions
<Each settled design choice, one line each, with the reason.>

## Plan constraints
<Constraints that bind every task in this plan only. CLAUDE.md files load
into every subagent already, so leave their rules out.>

## Review focus
<Each risk from step 4, one line each, with the task and test that cover it.>

## Wave 1

### Task 1.1: <name>
- **Owned files:** <paths the task creates or edits>
- **Read first:** <paths, with line ranges where useful>
- **Consumes:** <exact signatures from earlier tasks, or "none">
- **Produces:** <exact signatures later tasks depend on, or "none">
- **Spec:**
  <Exact names, signatures, types, behaviour, and edge cases.
  Include code snippets for anything with a single right shape.>
- **Tests:** <each test by name, with its input and expected assertion>
- **Rules:** <task-specific rules, e.g. "xUnit + NSubstitute", "Bifrost components only">
- **Verify:** `<command the orchestrator runs>` → <expected result>
- **Commit:** `<type>: <gitmoji> <subject, 50 chars or less>`

## Wave 2
...

## Final verification
<Commands that prove the whole change works: build, full test suite, lint.>
```

## Spec quality

Write each spec for a reader who knows the language but not the codebase and not the conversation. Give the signature, not a description of it. When a task follows an existing pattern, point at the exact file and line to copy.

A spec is complete when the implementer can write exactly one reasonable thing from it. A plan longer than the code it describes has written the code instead: give signatures and behaviour, and save full code for snippets with a single right shape.

Size each task so one subagent finishes it in one pass: one module, one component, or one test file. Each task becomes one commit, so a task holds one related change and its tests. A wave with a single task is fine; most coding work has less parallelism than it seems.
