---
name: validating-dependabot-bumps
description: Use when assessing whether a Dependabot PR is safe to merge - reviews release notes, breaking changes, and repo usage; for security bumps focuses on getting the upgrade working
---

# Validate Dependabot Bumps

## Overview

Decide if a Dependabot bump is safe to merge. Read release notes and changelogs critically, look for breaking changes, check how the package is used in the repo, and report findings honestly. **If unsure, say so — do not rubber-stamp.**

Two modes:
- **Regular bump** — goal: decide merge/hold based on risk
- **Security bump** — goal: get it working. Must merge eventually. Focus shifts to migration plan, not whether to merge.

## When to Use

- User asks to review a Dependabot PR
- User asks "is this safe to merge?" about a dependency bump
- User mentions a Dependabot/Renovate PR by number or URL
- After CI passes on a Dependabot PR but before merge

## Workflow

### 1. Identify the bump

```bash
gh pr view <PR#>            # title, labels, body
gh pr diff <PR#>             # exact version delta + lockfile changes
```

Capture: package name, ecosystem (nuget/npm/pip/etc), old version, new version, semver jump (patch/minor/major), security advisory ID if present (`GHSA-...`, `CVE-...`).

### 2. Determine bump type

Security bump signals:
- PR body mentions GHSA / CVE / security advisory
- Label `security` or `dependabot-security`
- Dependabot title prefix `[security]`

If security bump → mode = **security**. Else mode = **regular**.

### 3. Fetch release notes + changelog

For each version between old and new (not just final):
- GitHub releases: `gh api repos/{owner}/{repo}/releases/tags/{tag}`
- Or fetch `CHANGELOG.md` / `RELEASE_NOTES.md` from upstream repo
- For NuGet: also check `nuget.org/packages/{pkg}/{version}`
- For npm: `npm view {pkg}@{version}` and the registry page

Read every intermediate release note when crossing minor/major boundaries. Patch-only bumps: skim is fine.

### 4. Scan for breaking changes

Look for:
- Sections titled "Breaking changes", "BREAKING", "Migration"
- Removed / renamed APIs, classes, methods, config keys
- Default behavior changes
- Minimum runtime / framework version bumps (e.g. .NET 8 → .NET 9 required)
- Dropped platform support
- Behavior changes in security-sensitive code paths (auth, crypto, serialization)

Bot-style summaries from Dependabot PR body are not enough — read the actual upstream notes.

### 5. Check usage in repo

For each breaking change found, grep the repo:
```bash
git grep -n "<removed-symbol>"
git grep -n "<old-config-key>"
```

Determine: is the breaking change actually hit by this codebase? If yes → migration needed. If no → safe.

### 6. Run code quality + tests locally if doubt remains

Checkout PR branch, run the project's test + lint commands. CI green is necessary, not sufficient — test coverage may not exercise the changed surface.

### 7. Report

#### Regular bump report

```
Package: <name> <old> -> <new>  (<patch|minor|major>)
Breaking changes upstream: <yes/no, list>
Repo affected: <yes/no, list of files/symbols>
Tests: <pass/fail/not run>
Verdict: SAFE TO MERGE | HOLD - needs migration | UNSURE - <reason>
```

#### Security bump report

```
Advisory: <GHSA/CVE> severity <low/med/high/critical>
Package: <name> <old> -> <new>
Breaking changes upstream: <yes/no, list>
Repo affected: <yes/no, list of files/symbols>
Migration plan: <steps to make code compile + tests pass on new version>
Verdict: MERGE AS-IS | MERGE WITH FOLLOW-UP FIX | NEEDS MIGRATION BEFORE MERGE
```

For security bumps, "hold" is not a verdict. If breaking, plan the fix.

## Honesty Rules

- If release notes are unavailable / unclear → say "unable to verify, recommend manual review"
- If you did not actually run tests → say so, do not imply you did
- If the bump crosses a major version with no migration guide → flag it
- Do not invent breaking-change lists. Quote the upstream notes.
- "Looks fine" is not a verdict. Use the report format.

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Trusting Dependabot PR body summary only | Read upstream release notes for every intermediate version |
| Marking minor bump as "safe" without checking | Minor bumps can ship behavior changes; check notes |
| Major bump with green CI = safe | CI may not exercise changed surface; check usage |
| Security bump deferred because "breaking" | Security bumps must land. Plan the migration, do not stall. |
| Skipping intermediate versions | Breaking change may land in middle release, not final |

## Quick Reference

| Bump kind | Default action | Block on |
|-----------|----------------|----------|
| Patch (x.y.Z) | Merge if CI green | Reported regressions only |
| Minor (x.Y.0) | Read notes, check usage | Breaking change hits repo |
| Major (X.0.0) | Full review + tests | Migration required, no plan |
| Security (any) | Plan and merge | Never block — produce migration |
