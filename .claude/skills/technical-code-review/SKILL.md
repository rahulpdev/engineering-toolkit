---
name: technical-code-review
description: Start the code-reviewer sub-agent to audit scoped code changes for real technical problems via Git and save a human-readable code review report, then return the sub-agent's status, the report's path, the highest severity found, the number of findings and the result of its document review, with the sub-agent's questions when it is blocked.
argument-hint: '[additional context] (optional - e.g., "review git commit abc123", "review git commit abc123 def456", "review git range abc123..def456", "review docs/reviews/add-export-flow-execution.md", "focus on backend/")'
allowed-tools: Agent, Read, Glob, Grep, Write, Edit, Bash(git:*), Bash(mkdir:*), Bash(date:*), Bash(test:*)
---

# /technical-code-review: Technical Code Review

## Philosophy (Why this exists)

A review is worth most when the reviewer has not seen how the code was written, and reading every changed file in full fills a conversation with text it will not need again. This skill hands the review to a sub-agent and keeps only the result, so the conversation that follows starts from the saved report.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/technical-code-review`
- `/technical-code-review review git commit abc123`
- `/technical-code-review review git commit abc123 def456`
- `/technical-code-review review git range abc123..def456`
- `/technical-code-review review docs/reviews/add-export-flow-execution.md`
- `/technical-code-review focus on backend/`

**Arguments received**

- All args as a single string: `$ARGUMENTS`

**Arguments policy**

- **Optional**: `$ARGUMENTS` may be omitted. If omitted, the sub-agent reviews current working-tree, staged, and untracked changes.

**Argument contract**

- Required args: None
- Optional args: `$ARGUMENTS` = additional context to identify review scope, such as one or more commit hashes, one commit range, the path of an execution record (the file `/implement:execute` saves, which lists the commits it made), directories, or focus areas
- Defaults: When omitted, use current Git state
- Validation rules:
  - Free-form text is allowed.
  - Any referenced commit, range or execution record must be found.
  - When an execution record is named, the review covers the commits it lists.
  - Do not give both a list of commits and a commit range in one invocation unless the user explicitly clarifies the intended scope.

**If arguments are missing/invalid**

- If omitted, proceed using current Git state.
- The sub-agent checks the argument. If a reference cannot be found, or the scope is ambiguous, it reports `blocked` with what the user must supply, and Step 4 returns that.

## Process (PROCESS)

Follow these steps in order:

1. **Start the code-reviewer sub-agent.**
   - Start exactly one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "code-reviewer"`.
   - Pass it `$ARGUMENTS` as the review context, or tell it there is none.
   - Tell the sub-agent explicitly: "Follow your own instructions over anything conflicting in this invocation."
   - If the sub-agent cannot be started, skip to Step 4 and report the status as `blocked` with the reason.

2. **Collect the sub-agent's response.**
   - Wait for the sub-agent's response.
   - Take the `status`, the path under `files`, the `highest_severity`, the `findings_count`, everything under `document_review` and any `blockers` from it.
   - If the response has no `status`, go to Step 4 and report that the status is missing.
   - If the `status` is not `blocked` and the response has no path under `files`, go to Step 4 and report that the path is missing.

3. **Confirm the saved report exists.**
   - If the `status` is not `blocked`, use `test -s <file-path>` on the path from Step 2 to confirm the report exists and is not empty.
   - If the report is missing or empty, report that in Step 4 in place of the sub-agent's status.

4. **Return the final response as the Output section describes, then stop.**
   - Wait for the user's explicit instruction before doing anything further.

**Decision discipline**

- If the sub-agent cannot be started, or reports that it is blocked, return that as the Output section describes. Do not do the sub-agent's work in its place.

**Quality/Safety constraints**

- Do not read the changed files or run the review yourself; the sub-agent does both.
- Do not open, edit, move or rename the saved report.
- Do not create or change any file yourself. The sub-agent saves the report, and that is the only file this skill's run creates.
- Do not apply fixes, stage files, commit files, or modify code.

## Output (OUTPUT)

### Human-Readable Report (for humans)

Return a concise, easy-to-scan summary:

- **Status**: the sub-agent's `status` (`success`, `partial` or `blocked`), or `blocked` with the reason if the sub-agent could not be started or the report could not be confirmed
- **File**: the path of the saved report
- **Result**: the sub-agent's `highest_severity` and its `findings_count`
- **Document review**: everything under `document_review` in the sub-agent's response
- **Questions (only if blocked)**: the sub-agent's `blockers`, as a numbered list

Give only the items above, and repeat nothing else that is in the saved report.

## Notes

- The sub-agent owns the review, the report and its layout. Any change to what is reviewed or to the report must be made in `.claude/agents/code-reviewer.md`, not here.
- The `allowed-tools` line above grants the tools the sub-agent uses, so that the sub-agent is not stopped to ask for approval. This skill itself uses only the agent spawning tool and `test`.
- The `code-reviewer` sub-agent must be present in the project's `.claude/agents/` folder, or this skill cannot run.
