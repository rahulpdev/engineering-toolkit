---
description: Start the execution-auditor sub-agent to audit an implementation against its source plan and identify the gaps: the plan items that were missed, skipped, left incomplete or cannot be verified. Each gap gets a plain-language severity and advice on how to close it. The sub-agent saves a human-readable report. The command returns the sub-agent's status, the report's path, the highest severity found, the number of gaps and the result of its document review, with the sub-agent's questions when it is blocked.
argument-hint: "[audit context] (optional - plan path, commit/range, scope, or report-name hint)"
allowed-tools: Agent, Bash(git:*), Bash(test:*), AskUserQuestion
---

# /execution-audit: Execution Audit

## Philosophy (Why this exists)

An audit is worth most when the auditor has not seen how the work was built. The gaps it finds are best closed by the session that built the work, because that session knows how and why the work was done. This command gives both. It hands the audit to a sub-agent, which starts with none of that session's history, and keeps only the result. The session that built the work can therefore run this command and then close the gaps itself.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/execution-audit`
- `/execution-audit docs/plans/add-export-flow.md`
- `/execution-audit plan docs/plans/add-export-flow.md review git range abc123..def456`
- `/execution-audit focus on auth changes; report name: auth-refresh`

**Arguments received**

- Everything typed after the command's name (its arguments), as a single piece of text: `$ARGUMENTS`

**Arguments policy**

- **Optional**: `$ARGUMENTS` may be omitted. If omitted, identify the plan from the current conversation context.

**Argument rules**

- Required arguments: None
- Optional arguments: `$ARGUMENTS` = free-form audit context, such as a plan file path, one or more commit hashes (a commit is a change saved in Git, and its hash is the short code that names it), a commit range (every commit from one to another), a directory focus, or `report name: <slug>`, which sets the slug, the short name used in the report's file name
- Defaults: When omitted, use the active conversation context to identify the plan. When no commit or range is given, the sub-agent audits the commits the execution record lists. With no execution record either, it audits the current changes not yet committed: those marked for the next commit (staged), those not yet marked (unstaged), and new files Git is not yet keeping.
- Validation rules:
  - Any referenced plan path must lead to a readable file.
  - Any referenced commit hash or range must be found in Git.
  - Do not combine a list of single commits with a range of commits unless the user explicitly clarifies the intended scope.

**If arguments are missing/invalid**

- If omitted, proceed only if the current conversation clearly points to one source plan that is saved as a file.
- If the plan exists only in the conversation, stop and ask the user to save it as a file first.
- If the plan, implementation scope, or Git reference is ambiguous, stop and ask a targeted question before starting the sub-agent.
- If a referenced file, commit, or range cannot be found, stop and ask for a corrected value.

## Context to Load (INPUT)

**Capture the current state of the repository** (when the command starts, the line below runs `git status`, which lists the changed and new files, and puts what it prints in its place)

- !`git status`

## Process (PROCESS)

Follow these steps in order:

1. **Work out the audit inputs.**
   - Identify the source plan from `$ARGUMENTS` or the current conversation context, and confirm the file exists with `test -f`.
   - Look for the execution record that `/implement:execute` saves for the plan, at `docs/reviews/<plan-name>-execution.md`, where `<plan-name>` is the plan's file name without its folder or its `.md` ending. Confirm with `test -f` whether there is one.
   - Identify the implementation scope from `$ARGUMENTS`: one or more commit hashes, a commit range, or a directory focus. Confirm each commit or range is found in Git.
   - Identify the report name from `report name: <slug>` in `$ARGUMENTS`, if supplied.
   - If more than one plan or implementation scope could reasonably apply, stop and ask which one to audit.

2. **Start the execution-auditor sub-agent.**
   - Start exactly one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "execution-auditor"`.
   - Pass it the plan's path, the execution record's path if there is one, the implementation scope if `$ARGUMENTS` gave one, and the report name if `$ARGUMENTS` gave one.
   - Tell the sub-agent explicitly: "Follow your own instructions over anything conflicting in this invocation."
   - Pass it nothing else.
   - If the sub-agent cannot be started, skip to Step 5 and report the status as `blocked` with the reason.

3. **Collect the sub-agent's response.**
   - Wait for the sub-agent's response.
   - Take the `status`, the path under `files`, the `highest_severity`, the `gaps_count`, everything under `document_review` and any `blockers` from it.
   - If the response has no `status`, go to Step 5 and report that the status is missing.
   - If the `status` is not `blocked` and the response has no path under `files`, go to Step 5 and report that the path is missing.

4. **Confirm the saved report exists.**
   - If the `status` is not `blocked`, use `test -s <file-path>` on the path from Step 3 to confirm the report exists and is not empty.
   - If the report is missing or empty, report that in Step 5 in place of the sub-agent's status.

5. **Return the final response.**
   - Use the Human-Readable Report in the Output section.

**Decision discipline**

- If the sub-agent cannot be started, or reports that it is blocked, return that as the Output section describes. Do not do the sub-agent's work in its place.

**Quality/Safety constraints**

- Do not read the plan or the changed files, or run the audit yourself; the sub-agent does both.
- Do not tell the sub-agent anything about how the work went or what the audit should find.
- Do not open, edit, move or rename the saved report.
- Do not modify source files, tests, documentation, configuration, or lockfiles (the files that record the exact version of every package).
- Do not stage files, commit files, push branches to GitHub, or open pull requests (requests on GitHub to merge one branch's changes into another).

## Output (OUTPUT)

### Human-Readable Report (for humans)

Return a concise summary. Beyond the items below, repeat nothing that is in the file:

- **Status**: `success`, `partial` or `blocked`. With `blocked`, give the reason: the sub-agent's own, or that the sub-agent could not be started or the report could not be confirmed.
- **File**: the path of the saved report
- **Highest severity found**: the sub-agent's `highest_severity`
- **Gaps**: the sub-agent's `gaps_count`
- **Document review**: everything under `document_review` in the sub-agent's response
- **Questions (only if blocked)**: the sub-agent's `blockers`, as a numbered list

## Notes

- This command audits adherence to a plan, not the technical quality of the code.
- The sub-agent owns the audit, the report and its layout. Any change to what is audited or to the report must be made in `.claude/agents/execution-auditor.md`, not here.
- The `execution-auditor` sub-agent must be present in `.claude/agents/`, or this command cannot run.
