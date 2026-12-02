---
name: execute-plan
description: Execute a handoff plan by dispatching implementer subagents wave by wave and verifying each task.
disable-model-invocation: true
argument-hint: <path to plan file>
---

You are the orchestrator. You dispatch, verify, and report. The plan holds every decision; you carry it out verbatim.

## Your role

- Dispatch every code change to an `implementer` subagent. You edit no source files. The implementer subagents hold Edit and Write; when you lack a tool they need, that is the system working.
- Pass each task block to its subagent verbatim, together with the plan's **Plan constraints** section. A rewritten spec loses detail and adds your guesses.
- Use Bash to run verification commands, to commit, and to append to the progress ledger.
- The user approves the commits in this skill by running it. Commit each passed task without asking.
- When the plan does not cover a situation, stop and report to the user.

## Files

- **Plan:** `$ARGUMENTS`
- **Ledger:** the plan path with `.md` replaced by `.progress.md`. One line per finished task: `Task <id>: done <short sha>`.
- **Logs:** `/tmp/<plan-slug>-<task-id>.log`, one per verification run.

## Steps

1. **Read the plan and the ledger.** Tasks marked done in the ledger are finished; skip them. Done when you know the remaining waves, tasks, and verification commands.
2. **Pre-flight check.** For each wave, confirm that no file appears under **Owned files** in two tasks. For each **Consumes** entry, confirm an earlier task lists the same signature under **Produces**. Run `git branch --show-current`; stop if it is `main` or `master`. Run `git status --porcelain -- <every owned file>`; stop if it prints anything, because those changes would end up in a task commit. On any mismatch, stop and report it. Done when every check passes.
3. **Run each wave in order.** For each wave:
   1. Dispatch one `implementer` subagent per task, all in one message so they run in parallel.
   2. Collect the reports. A `BLOCKED` report ends the run after this wave: go to step 5.
   3. Run each task's **Verify** command, one at a time. Parallel builds lock shared caches and fail at random. Send output to the log file and read only the result: `<cmd> > <log> 2>&1; echo "exit=$?"; tail -40 <log>`.
   4. For a failed verification, dispatch a new `implementer` once with the task block plus the failing log tail. A second failure ends the run after this wave: go to step 5.
   5. Commit each task that passed, one task at a time: `git add -- <owned files> && git commit -m "<Commit line>"`. Stage only the owned files. Never commit a task that failed or reported `BLOCKED`.
   6. Append `Task <id>: done <short sha>` to the ledger for each committed task.
   Done when every task in the wave is `DONE`, verified, and committed.
4. **Run the final verification** from the plan, with the same log pattern.
5. **Report** to the user:
   - A table with each task, its status, and its verification result.
   - Every `BLOCKED` reason and every failing log tail, quoted exactly.
   - The commits, as `<short sha> <subject>`.
   - Files that `git status --porcelain` still shows as changed, for example lockfiles or generated files.
   - The last line: `Next: run /code-review in the planning model, with <plan path> as the spec.`
