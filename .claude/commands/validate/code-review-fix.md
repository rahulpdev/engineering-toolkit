---
description: Fix actionable findings from a code review report, or from a manual description of a problem, one by one, write and run tests for each fix, run final project validation, write a report of exactly what changed, then have the document-reviewer sub-agent read the report and correct its wording.
argument-hint: "<code-review-file-or-description> [scope] (required - path to a code review report file OR a description of the problems to fix; optional - focus area such as a directory, file, or feature to narrow the fixes)"
allowed-tools: Read, Edit, Write, Glob, Grep, Agent, Bash(mkdir:*), Bash(date:*), Bash(git:*), Bash(npm:*), Bash(pnpm:*), Bash(yarn:*), Bash(bun:*), Bash(uv:*), Bash(poetry:*), Bash(pip:*), Bash(python:*), Bash(pytest:*), Bash(ruff:*), Bash(mypy:*), Bash(go:*), Bash(cargo:*), Bash(mvn:*), Bash(gradle:*), Bash(make:*), AskUserQuestion
---

# /code-review-fix: Fix Code Review Findings

## Philosophy (Why this exists)

A code review is only useful when its findings get turned into real, verified fixes. This command takes the report saved by `/technical-code-review`, or a clearly described problem, and fixes only the stated problems, one at a time. It proves each fix with the narrowest relevant test. When every fix is done, it runs the project's validate command, so the whole codebase is checked once.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/code-review-fix docs/reviews/code-review-2026-04-30-143000.md`
- `/code-review-fix docs/reviews/code-review-2026-04-30-143000.md src/auth`
- `/code-review-fix "I ran the app manually and noticed none of the tools are working. Please fix it."`
- `/code-review-fix "Login accepts expired tokens" src/auth`

**Arguments received**

- Positional: `$1`, `$2`

**Arguments policy**

- **Mandatory**: `$1` is required. `$2` is optional.

**Argument contract**

- Required args: `$1` = a code review report file path OR a free-form description of the problem(s) to fix
- Optional args: `$2` = scope limiter, such as a directory, file path, feature area, or list of finding numbers to focus on
- Defaults: When `$2` is omitted, address every actionable finding from `$1`
- Validation rules:
  - If `$1` looks like a file path, the file must exist and be readable; read it in full before planning fixes.
  - If `$1` looks like a file path but the file does not exist, stop and ask for the correct path.
  - If `$1` is not a file path, treat it as a manual description of a problem.
  - If `$2` is provided, do not edit code outside that scope unless a finding cannot be fixed safely without doing so; ask before expanding scope.
  - Do not invent findings that are not in `$1`.

**If arguments are missing/invalid**

- If `$1` is missing, stop and ask for a code review file path or a description of the problem.
- If `$1` is a description but is too vague to map to files or expected behavior, stop and ask for the missing details.
- If the requested scope in `$2` conflicts with the findings in `$1`, stop and ask which source should control.

## Context to Load (INPUT)

**Read these files (auto-load into context)**

- The code review report at `$1` when `$1` is an existing file path
- `.claude/commands/validate/validate.md` when it exists, for final validation instructions

**Capture live state**

!`git status --short`
!`git diff --name-only`

## Process (PROCESS)

Follow these steps in order:

1. **Resolve the review input.**
   - If `$1` is an existing file, read it in full before extracting findings.
   - If `$1` is not a file, treat it as a manual description of a problem and record it verbatim as the source of truth for fixes.
   - If the input is a code review report that has no findings, do not change any code and proceed to Step 8 with `Status: Success`.

2. **Record what was already changed.**
   - Run `git status --short` and `git diff --name-only`.
   - Identify files already changed before this command starts.
   - Preserve those unrelated changes; do not revert, overwrite, stage, commit, push, or merge them.

3. **Extract actionable findings.**
   - Convert the review input into a numbered list of findings. Each problem in a manual description counts as one finding.
   - For each finding, capture the severity (when given), file path, line number, what is wrong, the expected behavior, and any suggested fix from the report.
   - Ignore review notes that are not concrete defects or requested fixes.
   - If `$2` is provided, drop any findings outside that scope from the list.
   - If a finding cannot be mapped to real code after reading the relevant files, stop and ask for clarification before editing.

4. **Plan each fix before touching code.**
   - Read each affected file in full.
   - Read nearby tests, imports, exports, data contracts, and call sites needed to understand the finding.
   - Decide the smallest coherent change that resolves the finding.
   - Decide the targeted test or verification command that will prove the fix before editing.
   - Order the fixes so prerequisite or shared-code fixes happen before dependent ones.

5. **Apply each fix one by one.**
   - Implement only the code changes needed for the current finding.
   - For each fix, in order:
     1. Explain what was wrong (reference file path and line numbers).
     2. Make the edit.
     3. Add or update a relevant test when the repository has a suitable test setup.
     4. Run the targeted test or verification command chosen in Step 4 and record the result.
   - Keep existing style, naming, and framework patterns.
   - Do not introduce new dependencies unless the finding cannot be fixed safely without one; ask before adding a dependency.
   - If a targeted test fails, fix the implementation or the test and re-run until it passes or a real blocker is identified.
   - If one finding is blocked but later findings are independent, continue with the independent findings and report the blocker.

6. **Run final validation.**
   - If `.claude/commands/validate/validate.md` exists, follow that command after all attempted fixes.
   - If no validate command exists, run the broadest safe project-local validation available (test command, lint, type check) based on package scripts or documented commands.
   - If no safe validation command can be identified, report that final validation could not be run and explain what is missing.
   - If final validation fails, fix failures introduced by this command and re-run; if a failure is unrelated or cannot be fixed safely, set `Status: Partial` and document it.

7. **Inspect the final diff.**
   - Run `git status --short` and review the files this command changed.
   - Confirm every changed file is tied to a fixed finding, an added/updated test, or a validation requirement.
   - If an unexpected file changed, inspect it and either explain why it was required or stop and ask how to proceed.

8. **Write the completion report.**
   - Include the original finding numbers from the review report when available.
   - For each fixed finding, explain what was wrong, show the fix with file references and a concise code or diff summary, and list the test command that verified it.
   - List any findings that were intentionally not fixed and explain why (e.g., already resolved, not a real defect, deferred per documentation).
   - Ensure the `docs/reviews/` directory exists.
   - Write the report as the Saved File section describes.

9. **Run the document review.**
   - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the report written in Step 8.
   - Follow the instruction that closes its response, using Edit on the report file only.
   - Correct wording only. Do not change which findings are recorded as fixed or not fixed, a test or validation result, or a file reference, and ignore any of the `document-reviewer`'s findings about a field name that the Saved File section sets.
   - If the sub-agent cannot be started, or reports that it is blocked, leave the report as written in Step 8 and say so in the final response.

10. **Return the final response.**
    - Use the Human-Readable Report in the Output section.

**Decision discipline**

- If you must make assumptions: list them explicitly and keep them minimal.
- If blocked by missing info: stop and ask targeted questions.
- If a review finding is plausible but no longer matches the current code, do not change code; explain the mismatch in the report.

**Quality/Safety constraints**

- Fix only the findings from `$1`, narrowed by `$2` when present.
- Preserve the changes that were already present before this command started.
- Do not stage files, commit, push, or merge.
- Do not perform broad refactors, formatting-only sweeps, or opportunistic cleanups outside the listed findings.
- Do not skip targeted tests for fixed findings unless no test harness exists or the finding is not testable in this repository.
- Do not mark the task complete unless each attempted fix has a test result, validation result, or documented blocker.

## Saved File (OUTPUT)

- **Path**: `docs/reviews/<report-name>.md`
- **Naming rule**: `<report-name>` is taken from the review input. If `$1` is a file whose name begins with `code-review`, replace that leading `code-review` with `code-review-fix` and keep the rest, so that `code-review-2026-04-30-143000.md` gives `code-review-fix-2026-04-30-143000.md`. Otherwise use `code-review-fix-<YYYY-MM-DD-HHMMSS>.md`, taking the time from `date '+%Y-%m-%d-%H%M%S'`.
- **Written for**: a human.
- **If the file already exists**: Save under a new name, adding the run's date and time, from `date '+%Y-%m-%d-%H%M%S'`, before `.md`.

**Layout**

Write a concise report that is easy to scan, with these parts:

- **Title**: a first-level heading, `# Code Review Fix Report`, then the date and time
- **Status**: Success | Partial | Blocked. Success means every finding in scope was fixed and final validation passed. Partial means a finding was not fixed or a validation failure remains. Blocked means the command could not proceed.
- **Review input**: file path or manual description used as the source of fixes
- **Scope**: scope applied from `$2`, or `Full review input`
- **Findings fixed**: for each finding, list:
  - Finding number (from the report when available)
  - What was wrong (with file path and line)
  - What changed (file references and a short summary of the fix)
  - Test command that verified it and pass/fail result
- **Findings not fixed**: any findings skipped or deferred and the detailed reason (e.g., already resolved, not a real defect, deferred per documentation, blocker)
- **Final validation**: validation command used and pass/fail/not-run result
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

- This command is designed to consume the report produced by `/technical-code-review`, but it also accepts a clearly described problem when the user has spotted a problem during testing.
- Final validation should be a single comprehensive sweep over the codebase so the user knows the fixes did not break anything else.
- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document review in Step 9 cannot run.
