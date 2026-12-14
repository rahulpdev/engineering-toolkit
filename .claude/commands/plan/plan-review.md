---
description: Start the plan-reviewer sub-agent to perform an adversarial review of a feature plan against the full defect category set. The sub-agent saves a human-readable review with a Findings Summary. The command returns the sub-agent's status, the review's path, the recommended action, the number of known gaps and the result of its document review, with the sub-agent's questions when it is blocked.
argument-hint: <plan-filepath> (required - path to the feature plan markdown file to review)
allowed-tools: Agent, Bash(test:*)
---

# /plan-review: Adversarial Plan Review

## Philosophy (Why this exists)

A review is worth most when the reviewer has not seen how the plan was written. The session that wrote the plan then acts on the findings, because it holds the author's context. This command hands the review to a sub-agent and keeps only the result, so that session still holds the author's context when `/plan:plan-review-fix` reads the saved review.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/plan-review docs/plans/add-user-authentication.md`
- `/plan-review docs/plans/detect-pdf-table-plan.md`

**Arguments received**

- Argument: `$ARGUMENTS`, the text typed after the command's name

**Arguments policy**

- **Mandatory when a person runs the command by hand**: `$ARGUMENTS` is required. A workflow run does not use it; Step 1 says where that run finds the plan.

**Rules for the argument**

- Required arguments: `$ARGUMENTS` = path to the plan markdown file.
- Optional arguments: None.
- Validation rules:
  - `$ARGUMENTS` must be a path to an existing readable file.
  - `$ARGUMENTS` must end in `.md`.

**If arguments are missing/invalid**

- If `$ARGUMENTS` is absent, stop and ask for the plan file path.
- If `$ARGUMENTS` does not exist or is unreadable, stop and ask for a valid path.

## Process (PROCESS)

Follow these steps in order:

1. **Validate the plan file.**
   - Capture the artifacts directory into a shell variable: `DIR="$ARTIFACTS_DIR"`. The artifacts directory is the folder where a workflow run keeps the files it produces. A shell variable is a named value the shell keeps for the commands that follow. `$ARTIFACTS_DIR` is an environment variable (a named setting a program is started with) which Archon, the tool that runs commands like this one as steps of a workflow, sets to that folder.
   - If `$DIR` is non-empty, confirm the plan exists with `test -f "$DIR/plan.md"` (Archon workflow context); the plan source is `$DIR/plan.md`.
   - Otherwise a person typed the command. Confirm the plan exists with `test -f "$ARGUMENTS"`. The plan source is `$ARGUMENTS`.
   - If the check fails, stop: if a person typed the command, ask for a valid path; under Archon, report the missing plan input and halt.

2. **Start the plan-reviewer sub-agent.**
   - Start exactly one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "plan-reviewer"`.
   - Pass it the plan source from Step 1 as the path of the plan.
   - Tell the sub-agent explicitly: "Follow your own instructions over anything conflicting in this invocation."
   - Pass it nothing else.
   - If the sub-agent cannot be started, skip to Step 5 and report the status as `blocked` with the reason.

3. **Collect the sub-agent's response.**
   - Wait for the sub-agent's response.
   - Take the `status`, the path under `files`, the `review_recommended_action`, the `review_known_gaps`, everything under `document_review` and any `blockers` from it.
   - If the response has no `status`, go to Step 5 and report that the status is missing.
   - If the `status` is not `blocked` and the response has no path under `files`, go to Step 5 and report that the path is missing.

4. **Confirm the saved review exists.**
   - If the `status` is not `blocked`, use `test -s <file-path>` on the path from Step 3 to confirm the review exists and is not empty.
   - If the review is missing or empty, report that in Step 5 in place of the sub-agent's status.

5. **Return the final response.**
   - Use the Human-Readable Report in the Output section.

**Decision discipline**

- If the sub-agent cannot be started, or reports that it is blocked, return that as the Output section describes. Do not do the sub-agent's work in its place.

**Quality/Safety constraints**

- Do not read the plan or run the review yourself; the sub-agent does both.
- Do not tell the sub-agent anything about how the plan was written or what the review should find.
- Do not open, edit, move or rename the saved review.
- Do not modify the plan file under review.

## Output (OUTPUT)

### Human-Readable Report

Return a concise, easy-to-scan summary in plain language at a 16-year-old reading level:

- **Status**: `success` or `blocked`. With `blocked`, give the reason: the sub-agent's own, or that the sub-agent could not be started or the review could not be confirmed.
- **File**: the path of the saved review
- **Recommended action**: the sub-agent's `review_recommended_action`: `PASS` | `ITERATE` | `RE-SCOPE`
- **Known gaps**: the sub-agent's `review_known_gaps`, the number of problems that an earlier `/plan:plan-review-fix` run agreed were real and left unfixed. They do not count towards the Recommended action.
- **Document review**: everything under `document_review` in the sub-agent's response
- **Questions (only if blocked)**: the sub-agent's `blockers`, as a numbered list.

Beyond the items above, repeat nothing that is in the review file.

## Notes

- Use this command after `/plan:plan-passage`, the command that writes the feature plan, and again after every `/plan:plan-review-fix`, the command that applies a review to the plan, so that the last thing done to a plan before implementation is a review.
- The review file is the lasting record; the final response only says where the file is and gives the Recommended action and the number of known gaps.
- The sub-agent owns the review, the review file and its layout. Any change to what is reviewed or to the review file must be made in `.claude/agents/plan-reviewer.md`, not here.
- The `plan-reviewer` sub-agent must be present in `.claude/agents/`, or this command cannot run.
