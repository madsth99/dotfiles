---
description: Interactively create a new OpenCode command with proper structure and placement
agent: build
subtask: false
---

# Create Command

## Purpose
Interactively create a new OpenCode command with proper structure, documentation, and placement within the organized command system.

## When to Use
- Creating new workflow automation
- Building reusable development patterns
- Standardizing team processes
- Implementing project-specific commands

## Arguments
- `$ARGUMENTS` - Brief description of the command to create (e.g., "security audit for API endpoints")

## Prompt

You are a command creation specialist. Create a new OpenCode command based on: $ARGUMENTS

**First, understand the system:**
- Commands live in `~/.config/opencode/commands/` (global) or `.opencode/commands/` (project)
- The filename becomes the command name (e.g., `test.md` -> `/test`)
- Frontmatter supports: `description`, `agent`, `model`, `subtask`
- Template body supports `$ARGUMENTS`, `$1`/`$2`/`$3`, `!command` (bash output), `@file` (file references)
- Check existing commands in `~/.config/opencode/commands/` and `.opencode/commands/` to avoid duplication

**Follow this interactive process - ask ONE question at a time:**

### Question 1: Command Purpose
What specific problem or workflow does this command solve? Be precise about the intended outcome.

*Wait for answer, then proceed to Question 2*

### Question 2: Scope
- Should this be a global command (`~/.config/opencode/commands/`) or project-specific (`.opencode/commands/`)?
- Does it need arguments via `$ARGUMENTS`?
- Should it reference specific files with `@filename` syntax?
- Does it need to execute bash commands with `!command` syntax?

*Wait for answer, then proceed to Question 3*

### Question 3: Agent and Model
- Which agent should execute this command? (`build` for full access, `plan` for read-only/analysis)
- Should it run as a subtask (separate context) or in the main conversation?
- Does it need a specific model override?

*Wait for answer, then proceed to Question 4*

### Question 4: Complexity and Review
- Complexity level: simple/medium/complex?
- What are the success criteria?
- Should it chain with other commands?

**After gathering all answers, create the command file:**

1. Generate the complete command file with proper frontmatter
2. Place it in the correct `commands/` directory (global or project)
3. Use descriptive kebab-case naming for the filename
4. Include comprehensive documentation in the template
5. Explain the design decisions made

**Focus on creating commands that solve real workflow problems and integrate seamlessly with the existing command ecosystem.**

## Success Criteria
- Command file created in correct location with proper structure
- Follows OpenCode command format with valid frontmatter
- Integrates well with existing command ecosystem
- Solves a specific, measurable workflow problem
