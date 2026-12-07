---
description: Close the gaps an execution audit report lists, in the session that built the work. A gap is a plan item that was missed, skipped, left incomplete or cannot be verified. Judge each gap against what the session knows, put each deliberate departure from the plan to the user, and close the rest one by one by doing what the plan says and running its check. If any file changed, run the plan's validation commands. Then write a report of what was closed, what was not and what the user ruled, and have the document-reviewer sub-agent read the report and correct its wording.
argument-hint: "<execution-audit-report> [scope] (required - path to an execution audit report; optional - severities such as critical,high or gap numbers such as 1,3,4 to limit the run)"
allowed-tools: Read, Edit, Write, Glob, Grep, Agent, Bash(mkdir:*), Bash(date:*), Bash(git:*), Bash(npm:*), Bash(pnpm:*), Bash(yarn:*), Bash(bun:*), Bash(uv:*), Bash(poetry:*), Bash(pip:*), Bash(python:*), Bash(pytest:*), Bash(ruff:*), Bash(mypy:*), Bash(go:*), Bash(cargo:*), Bash(mvn:*), Bash(gradle:*), Bash(make:*), AskUserQuestion
---

# /execution-audit-fix: Close Execution Audit Gaps

## Philosophy (Why this exists)

The execution audit surfaces possible gaps; the session that built the work decides what is actually a gap, and the user decides every deliberate departure from the plan the work was built from. This command closes only the gaps the audit report lists, one at a time, by doing what the plan says, and proves each with the narrowest relevant check. If closing them changed any file, it then runs the plan's validation commands, so the whole plan is checked once.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/execution-audit-fix docs/reviews/add-export-flow-audit.md`
- `/execution-audit-fix docs/reviews/add-export-flow-audit.md critical,high`
- `/execution-audit-fix docs/reviews/add-export-flow-audit.md 1,3,4`

**Arguments received**

- Positional: `$1`, `$2`

**Arguments policy**

- **Mandatory**: `$1` is required. `$2` is optional.

**Argument contract**

- Required args: `$1` = the path of an execution audit report, the file saved by `/implement:execution-audit`, the command that audits built work against its plan
- Optional args: `$2` = scope limiter: a list of severities (`critical`, `high`, `medium`, `low`) or a list of gap numbers from the report, separated by commas with no spaces
- Defaults: When `$2` is omitted, address every gap in `$1`
- Validation rules:
  - The file at `$1` must exist and be readable; read it in full before planning fixes.
  - If the file at `$1` does not exist, stop and ask for the correct path.
  - If `$2` is provided, do not close a gap outside that scope unless a gap in scope cannot be closed safely without doing so; ask before expanding scope.
  - Do not invent gaps that are not in `$1`.

**If arguments are missing/invalid**

- If `$1` is missing, stop and ask for the path of the execution audit report.
- If the file at `$1` is not an execution audit report, stop and ask for the correct path.
- If `$2` is neither a list of severities nor a list of gap numbers, or names a gap number that is not in `$1`, stop and ask which gaps to address.

## Context to Load (INPUT)

**Read these files (auto-load into context)**

- The execution audit report at `$1`

**Capture live state**

!`git status --short`
!`git diff --name-only`

## Process (PROCESS)

Follow these steps in order:

1. **Resolve the audit input.**
   - Read the report at `$1` in full before extracting gaps.
   - If the report lists no gaps, do not change any code and proceed to Step 9 with `Status: Success`.

2. **Record what was already changed.**
   - Run `git status --short` and `git diff --name-only`.
   - Identify files already changed before this command starts.
   - Preserve those unrelated changes; do not revert, overwrite, stage, commit, push, or merge them.

3. **Extract the gaps.**
   - Convert the report's numbered gap sections into a numbered list, keeping the report's numbers.
   - For each gap, capture what the report gives for it: the plan item, the plan reference, the outcome (the report's label for the gap, such as `Missing`), what happened, the severity and the remediation plan (the fix the report proposes).
   - If `$2` is provided, set aside every gap outside that scope. Step 9 lists them as not closed.
   - If a gap cannot be matched to an item in the plan, stop and ask for clarification before editing.

4. **Process each gap against your own context.**
   - For every gap in scope, apply these in order:
     - **Judge the gap** against what you know from building the work, separately from the report's remediation plan. A real gap can come paired with a wrong remediation plan. Reject gaps your context shows are not actually gaps, and cite specific evidence (code that already does what the plan item says, a check that was run, an instruction from the user). Accept the rest.
     - **Put each departure to the user.** A departure is an accepted gap where the plan item was left out or done differently on purpose. Lay out what the plan item says, what was done instead and why, and ask whether to follow the plan, keep the work as it is, or do something else. Do not decide, whatever the gap's severity. Record the answer in the user's own words.
     - **Settle what to close.** Close every accepted gap that is not a departure, and every departure the user rules should follow the plan. Where the user gives another instruction, follow it in place of the plan item. Where the user rules that the work stays as it is, change nothing for that gap.
     - **Check the remediation plan** of each gap to close against the plan item. Where the two differ, do what the plan item says.

5. **Plan each fix before touching code.**
   - Read each affected file in full.
   - Read nearby tests, imports, exports, data contracts, and call sites needed to understand the gap.
   - Decide the smallest coherent change that does what the plan item says.
   - Decide the check that will prove the fix before editing: the validation the plan sets for that item, or a targeted test or verification command where the plan sets none.
   - Order the fixes so prerequisite or shared-code fixes happen before dependent ones.

6. **Close each gap one by one.**
   - Implement only the changes needed for the current gap.
   - For each gap, in order:
     1. Explain what the plan required and what is missing (reference the plan item and the affected files).
     2. For a gap the report marks `Unverifiable` (the audit could not tell whether the plan item was done), run the check chosen in Step 5 first. If it passes, record the result and change nothing for that gap.
     3. Make the edit.
     4. Add or update a relevant test when the repository has a suitable test setup.
     5. Run the check chosen in Step 5 and record the result.
   - Keep existing style, naming, and framework patterns.
   - Do not introduce new dependencies unless the plan names them; ask before adding any other dependency.
   - If a check fails, fix the implementation or the test and re-run until it passes or a real blocker is identified.
   - If one gap is blocked but later gaps are independent, continue with the independent gaps and report the blocker.

7. **Run the plan's validation commands.**
   - If this command changed any file, run every validation command the plan lists after all attempted fixes, in order and exactly as the plan specifies.
   - If this command changed no file, run none and report final validation as not run.
   - If the plan lists none, report final validation as not run, say why, and set `Status: Partial`.
   - If a command fails, fix failures introduced by this command and re-run; if a failure is unrelated or cannot be fixed safely, set `Status: Partial` and document it.

8. **Inspect the final diff.**
   - Run `git status --short` and review the files this command changed.
   - Confirm every changed file is tied to a closed gap, an added/updated test, or a validation requirement.
   - If an unexpected file changed, inspect it and either explain why it was required or stop and ask how to proceed.

9. **Write the completion report.**
   - Use the gap numbers from the audit report.
   - For each closed gap, explain what the plan required, show the change with file references and a concise code or diff summary, and list the check that verified it. Count as closed an `Unverifiable` gap whose check passed, and say that nothing changed.
   - For each departure, and each other choice put to the user, give the question, the user's ruling in their own words and what was done as a result.
   - Record every gap that was neither closed nor ruled on by the user, with the decision and the evidence for it. Do not silently drop gaps.
   - Ensure the `docs/reviews/` directory exists.
   - Write the report as the Saved File section describes.

10. **Run the document review.**
    - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the report written in Step 9.
    - Follow the instruction that closes its response, using Edit on the report file only.
    - Correct wording only. Do not change which gaps are recorded as closed or not closed, a user's ruling, a check or validation result, or a file reference, and ignore any of the `document-reviewer`'s findings about a field name that the Saved File section sets.
    - If the sub-agent cannot be started, or reports that it is blocked, leave the report as written in Step 9 and say so in the final response.

11. **Return the final response.**
    - Use the Human-Readable Report in the Output section.

**Decision discipline**

- If you must make assumptions: list them explicitly and keep them minimal.
- If blocked by missing info: stop and ask targeted questions.
- If closing a gap needs a choice the plan does not make, stop and ask the user with the trade-off laid out; do not decide.

**Quality/Safety constraints**

- Close only the gaps from `$1`, narrowed by `$2` when present.
- Preserve the changes that were already present before this command started.
- Do not stage files, commit, push, or merge.
- Do not act on a departure without the user's ruling.
- Do not perform broad refactors, formatting-only sweeps, or opportunistic cleanups outside the listed gaps.
- Do not skip the check for a closed gap unless the plan sets none and the repository has no suitable test setup or verification command.
- Do not mark the task complete unless each gap in scope has a check result, a rejection with its evidence, a user's ruling, or a documented blocker.

## Saved File (OUTPUT)

- **Path**: `docs/reviews/<audit-name>-fix.md`
- **Naming rule**: `<audit-name>` is the file name of `$1` without its folder or its `.md` ending, so that `add-export-flow-audit.md` gives `add-export-flow-audit-fix.md`.
- **Written for**: a human.
- **If the file already exists**: Save under a new name, adding the run's date and time, from `date '+%Y-%m-%d-%H%M%S'`, before `.md`.

**Layout**

Write a concise report that is easy to scan, with these parts:

- **Title**: a first-level heading, `# Execution Audit Fix Report`, then the date and time
- **Status**: Success | Partial | Blocked. Success means every gap in scope was closed, rejected with evidence or ruled on by the user, and final validation passed where this command changed a file. Partial means a gap in scope was left without one of those, or final validation failed or could not be run. Blocked means the command could not proceed.
- **Audit report**: the path given as `$1`
- **Scope**: scope applied from `$2`, or `Every gap in the audit report`
- **Gaps closed**: for each gap, list:
  - Gap number (from the audit report)
  - What the plan required (with its plan reference)
  - What changed (file references and a short summary of the fix)
  - Check that verified it and pass/fail result
- **Rulings by the user**: for each departure, and each other choice put to the user, list:
  - Gap number (from the audit report)
  - The question put to the user
  - The user's ruling, in their own words
  - What was done as a result
- **Gaps not closed**: for each gap neither closed nor ruled on by the user, list:
  - Gap number (from the audit report)
  - Decision: `rejected` (the gap is not a gap), `outside scope` (left out by `$2`) or `blocked` (the gap is real and could not be closed)
  - Evidence cited for the decision
- **Final validation**: the plan's validation commands run and pass/fail/not-run result
- **Assumptions**: explicit assumptions made during the run

The saved file contains only the parts above. Explain a term inside the part where it first appears.

## Output (OUTPUT)

### Human-Readable Report (for humans)

Return a concise summary. Beyond the items below, repeat nothing that is in the file:

- **Status**: `Success`, `Partial` or `Blocked`. Give the reason with `Blocked`, including when the file could not be written.
- **File**: the absolute path to the completion report, on its own line.
- **Final validation**: pass, fail or not run.
- **Document review**: what the document-reviewer's closing instruction says to tell the user, or that the review did not run.

## Notes

- This command is designed to consume the report produced by `/implement:execution-audit`.
- Run this command in the session that built the work. It relies on that session for the plan and for why the work is as it is.
- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document review in Step 10 cannot run.
