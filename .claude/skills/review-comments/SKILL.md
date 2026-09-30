---
name: review-comments
description: Use when addressing PR review comments - fetches unresolved comments and implements each change with tests
---

# Address PR Review Comments

1. Detect the PR from the current branch using `gh pr view`, then fetch **only unresolved, non-outdated** review threads using the GraphQL API (the REST `review-comment list` endpoint has no resolution filter — do NOT use it):
   ```
   gh api graphql -f query='{
     repository(owner: "OWNER", name: "REPO") {
       pullRequest(number: NUM) {
         reviewThreads(first: 100) {
           nodes {
             isResolved
             isOutdated
             comments(first: 5) {
               nodes { databaseId body path line author { login } }
             }
           }
         }
       }
     }
   }'
   ```
   Filter: `isResolved == false AND isOutdated == false`. Extract owner/repo from `gh pr view --json url`.
2. List them numbered with file, line, and summary
3. If any comment is ambiguous, ask the user to clarify before proceeding
4. Read all affected files, then critically evaluate each comment:
   - Is it a real bug, regression, or valid improvement? → fix it
   - Is it a false positive, based on a misreading, or wrong about the codebase? → mark as false positive, do not fix, prepare a brief justification to reply with
   - Be skeptical. Do not blindly trust reviewer claims (human or bot). Verify against actual code behavior, tests, and existing patterns before deciding.
5. Plan every change needed before touching any code
6. Address each valid comment one by one, running the test suite and other available code quality tools (depending on language and framework) in logical groups (same file or tightly coupled changes)
7. Report progress: "Completed X/Y comments (Z fixed, W false positives)" with reasoning for each false positive
8. Ask the user if they want to commit the fixes. When committing, describe what changed, never reference the review process (no "address PR review", "fix review feedback", etc.).
9. If there are false positives, ask the user if they want to reply to them on the PR. Reply using the REST API (`gh api repos/OWNER/REPO/pulls/NUM/comments/COMMENT_ID/replies -f body='...'`). Replies must be:
   - Short, concise, and human sounding
   - No dashes of any kind (em dashes, en dashes, or hyphens as punctuation). Commas, periods, semicolons, or colons instead.
   - Format: "False positive. [brief justification]"