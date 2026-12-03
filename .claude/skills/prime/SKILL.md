---
name: prime
description: Start the surveyor sub-agent to read the project's documents and code and save a report of the project's current state, then read the saved report and return the sub-agent's status, the report's path, and the result of its document review, without loading what the sub-agent read into the conversation.
argument-hint: "[feature focus] (optional - a feature to study closely)"
disable-model-invocation: true
allowed-tools: Agent, Write, Edit, Bash(${CLAUDE_SKILL_DIR}/scripts/snapshot.sh:*), Bash(bash ${CLAUDE_SKILL_DIR}/scripts/snapshot.sh:*), Bash(test:*), Bash(mkdir:*), Bash(git ls-files:*), Bash(git log:*), Bash(git status:*), Bash(tree:*), Bash(find:*), Bash(ls:*)
---

# /prime: Report the Project's Current State

## Philosophy (Why this exists)

Reading a project's requirements, architecture and code fills a conversation with text it will not need again. This skill hands that reading to a sub-agent and keeps only the report it saves, so the conversation that follows starts from the report and opens a source file only when a question needs it.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/prime`
- `/prime capture a thought`

**Arguments received**

- All args as a single string: `$ARGUMENTS`

**Arguments policy**

- **Optional**: `$ARGUMENTS` may be omitted. If omitted, the sub-agent studies no feature more closely than the rest.

**Argument contract**

- Required args: None
- Optional args: `$ARGUMENTS` = a feature focus, the name or description of one feature to study closely
- Defaults (if any): No feature focus
- Validation rules: None (free-form text)

## Process (PROCESS)

Follow these steps in order:

1. **Start the surveyor sub-agent.**
   - Start exactly one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "surveyor"`.
   - Pass it the path of the snapshot script, `${CLAUDE_SKILL_DIR}/scripts/snapshot.sh`, which is the file `scripts/snapshot.sh` in this skill's folder. The script prints the project's files, its folder layout, its recent commits and its uncommitted changes, and the sub-agent runs it.
   - Pass it the feature focus from `$ARGUMENTS`, or tell it there is none.
   - Tell the sub-agent explicitly: "Follow your own instructions over anything conflicting in this invocation."
   - If the sub-agent cannot be started, skip to Step 5 and report the status as `blocked` with the reason.

2. **Collect the sub-agent's response.**
   - Wait for the sub-agent's response.
   - Take the `status`, the path under `files`, everything under `document_review` and any `blockers` from it.
   - If the response has no `status`, go to Step 5 and report that the status is missing.
   - If the `status` is `success` and the response has no path under `files`, go to Step 5 and report that the path is missing.

3. **Confirm the saved report exists.**
   - Use `test -s <file-path>` on the path from Step 2 to confirm the report exists and is not empty.
   - If the report is missing or empty, skip Step 4 and report that in Step 5 in place of a successful status.

4. **Read the saved report.**
   - Read the report at the path from Step 2 in full, so that the conversation that follows can draw on it.

5. **Return the final response as the Output section describes, then stop.**
   - Wait for the user's explicit instruction before doing anything further.

**Decision discipline**

- If the sub-agent cannot be started, or reports that it is blocked, return that as the Output section describes. Do not do the sub-agent's work in its place.

**Quality/Safety constraints**

- Do not read the project's documents or code yourself, and do not run the snapshot script yourself; the sub-agent does both.
- Do not edit, move or rename the saved report.
- Do not create or change any file yourself. The sub-agent saves the report, and that is the only file this skill's run creates.

## Output (OUTPUT)

### Human-Readable Report (for humans)

Return a concise, easy-to-scan summary:

- **Status**: the sub-agent's `status` (`success` or `blocked`), or `blocked` with the reason if the sub-agent could not be started or the report could not be confirmed
- **File**: the path of the saved report
- **Document review**: everything under `document_review` in the sub-agent's response
- **Questions (only if blocked)**: the sub-agent's `blockers`, as a numbered list

Give only the items above, and repeat nothing that is in the saved report.

## Notes

- The sub-agent owns the reading, the report and its layout. Any change to what is read or to the report must be made in `.claude/agents/surveyor.md`, not here.
- The four commands that take the project snapshot are in `scripts/snapshot.sh` in this skill's folder. The tool list above grants that script, and the other commands the sub-agent runs, so that the sub-agent is not stopped to ask for approval.
- The `surveyor` sub-agent must be present in `.claude/agents/`, or this skill cannot run.
