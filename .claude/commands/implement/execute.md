---
description: Execute an implementation plan, save an execution record of what was done, then have the document-reviewer sub-agent read the record and correct its wording.
argument-hint: [path-to-plan]
---

# Execute: Implement from Plan

## Plan to Execute

Read plan file: `$ARGUMENTS`

Before any task, read the plan's latest review at `docs/reviews/<plan-name>-plan-review.md`, with `<plan-name>` as the Saved File section defines it. Find the line labelled `Recommended action` under the review's `Findings Summary` heading. That line gives the review's verdict on the plan. Execute the plan without asking only when the verdict is `PASS`. If no review exists, stop and tell the user that none exists. If the verdict is anything else, stop and tell the user what it is and how many findings the Findings Summary counts as material. In either case, execute the plan only if the user then tells you to.

## Execution Instructions

### 1. Read and Understand

- Read the ENTIRE plan carefully
- Understand all tasks and their dependencies
- Note the validation commands to run
- Review the testing strategy

### 2. Execute Tasks in Order

For EACH task in "Step by Step Tasks":

#### a. Navigate to the task
- Identify the file and action required
- Read existing related files if modifying

#### b. Implement the task
- Follow the detailed specifications exactly
- Maintain consistency with existing code patterns
- Include proper type hints and documentation
- Add structured logging where appropriate

#### c. Verify as you go
- After each file change, check syntax
- Ensure imports are correct
- Verify types are properly defined

#### d. Close the task before opening the next
- If the task specifies its own validation commands, run them now and continue only when they pass
- If the task specifies a commit, make it now by following `.claude/commands/git/commit.md` when that file exists, staging only the files the task names

### 3. Implement Testing Strategy

After completing implementation tasks:

- Create all test files specified in the plan
- Implement all test cases mentioned
- Follow the testing approach outlined
- Ensure tests cover edge cases

### 4. Run Validation Commands

Execute ALL validation commands from the plan in order:

```bash
# Run each command exactly as specified in plan
```

If any command fails:
- Fix the issue
- Re-run the command
- Continue only when it passes

### 5. Final Verification

Before completing:

- ✅ All tasks from plan completed
- ✅ All tests created and passing
- ✅ All validation commands pass
- ✅ Code follows project conventions
- ✅ Documentation added/updated as needed

### 6. Write the Execution Record

- Create the `docs/reviews/` folder if it does not exist
- Write the record as the Saved File section describes

### 7. Run the Document Review

- Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the record written in step 6
- Follow the instruction that closes its response, using Edit on the record only
- Correct wording only. Change nothing the record states, and ignore any finding about a heading or field name that the Saved File section sets
- If the sub-agent cannot be started, or reports that it is blocked, leave the record as written in step 6 and say so in the final response

## Saved File

- **Path**: `docs/reviews/<plan-name>-execution.md`
- **Naming rule**: `<plan-name>` is the plan's file name without its folder or its `.md` ending.
- **Written for**: a human. Another command also reads it.
- **If the file already exists**: Replace it.

**Layout**

```markdown
# Execution Record: <plan-name>

**Plan**: <path to the plan file>
**Run**: <date and time, from `date '+%Y-%m-%d %H:%M:%S'`>
**Status**: Success | Partial | Blocked

## Tasks

<Every task in the plan, in the plan's order. For each: its title and its outcome (Done | Done differently | Not done).>

## Departures From The Plan

<Each place where the work differs from the plan: what the plan said, what was done instead, and why. Write "None" when there are none.>

## Problems The Plan Did Not Cover

<Each problem met that the plan did not address, and what was done about it. Write "None" when there are none.>

## Validation Results

<Each validation command exactly as run, whether it passed, and its output.>

## Commits

<The hash and subject of each commit this run made, or "None: the changes are not committed".>
```

The saved file contains only the parts in the structure above. Explain a term inside the part where it first appears.

## Output

Provide the items below. Beyond them, repeat nothing that is in the record:

- Status: `Success`, `Partial` or `Blocked`, with the reason for `Blocked`, such as that the file could not be written or that the user chose not to execute a plan whose review had not passed it
- Full path to the execution record
- Validation: pass, fail or not run
- Departures: how many the record lists under `Departures From The Plan`
- What the document-reviewer's closing instruction says to tell the user, or that the review did not run

## Notes

- If you encounter issues not addressed in the plan, record them in the execution record
- If you need to deviate from the plan, record the departure and its reason in the execution record
- If tests fail, fix implementation until they pass
- Don't skip validation steps
- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document review in step 7 cannot run
