---
description: Create a new sub-agent in `.claude/agents/` from the standard sub-agent template, using one required argument and three optional mode arguments
argument-hint: "<agent-spec: required, quote if it contains spaces> [invocation-mode: optional trailing arg, default=manual, values=autonomous|manual|hybrid] [handoff-mode: optional trailing arg, default=stop-and-wait, values=act-immediately|stop-and-wait|conditional] [saved-file-mode: optional trailing arg, default=none, values=report|none]"
allowed-tools: Read, Write, Edit, Agent, Bash(mkdir:*), Bash(ls:*), Bash(test:*), AskUserQuestion
---

# /create-agent: Create a Sub-Agent

## Philosophy (Why this exists)

Sub-agents are most effective when they are narrow, predictable, and reusable. Because they run in isolated contexts, the handoff back to the primary agent is a critical context-compression boundary: the new agent must make its output structure explicit so that the primary agent does not infer missing meaning. This command enforces that by requiring the use of a shared template, and explicit mode decisions, to draft every new agent build.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/create-agent "Review newly written TypeScript API code for auth and error-handling issues"`
- `/create-agent "Validate a completed PRP against repository conventions before implementation" manual act-immediately`
- `/create-agent "Research third-party SDK upgrade risks and summarize migration concerns" hybrid conditional report`

**Arguments received**

- Positional: `$1`, `$2`, `$3`, `$4`
- All args as a single string: `$ARGUMENTS`

**Arguments policy**

- **Mandatory**: `$1` is required. `$2`, `$3`, and `$4` are optional trailing arguments with defaults.

**Argument contract**

- Required args:
  - `$1` = agent spec or extra context for the agent to create. Quote this argument if it contains spaces.
- Optional args:
  - `$2` = invocation mode. Allowed values: `autonomous`, `manual`, `hybrid`
  - `$3` = output handoff mode. Allowed values: `act-immediately`, `stop-and-wait`, `conditional`
  - `$4` = saved file mode. Allowed values: `report`, `none`
- Defaults (if any):
  - If `$2` is omitted, use `manual`
  - If `$3` is omitted, use `stop-and-wait`
  - If `$4` is omitted, use `none`
- Validation rules:
  - At least `$1` must be present.
  - If provided, `$2`, `$3`, and `$4` must match the allowed values exactly.
  - Defaults apply only to omitted trailing arguments.
  - `$1` must be specific enough to derive a focused agent name, mission, scope boundary, and minimum viable tool set.

**If arguments are missing/invalid**

- If `$1` is missing, stop and ask the user to re-run `/create-agent` with an agent spec.
- If any provided value for `$2`, `$3` or `$4` is invalid, stop before writing files, explain which value is invalid, and ask the user to re-run the command with valid arguments.

## Context to Load (INPUT)

**Read these files (auto-load into context)**

- @.agents/templates/subagent_template.md

**Optional: capture live state (auto-run bash, if allowed)**

- !`ls -1 .claude/agents 2>/dev/null || echo "(agents directory not yet created)"`

## Process (PROCESS)

Follow these steps in order:

1. Validate `$1`, `$2`, `$3`, and `$4` against the Argument contract above.
2. Derive the new sub-agent spec from the current conversation context plus `$1`.
   - Infer a kebab-case agent name.
   - Define one narrow area of expertise, one clear mission, and clear out-of-scope boundaries.
   - If `$2` is `autonomous` or `hybrid`, write the `description` principally for an AI primary agent; imperative, unambiguous, and precise.
   - Determine the minimum tool set (least privilege) and the most appropriate model and effort.
3. Stop-and-ask gate (do not write files yet).
   - If any of the following are unclear, stop and ask targeted questions:
     - The spec does not provide enough concrete standards to make the agent self-contained.
     - Any tools that must be allowed (and why).
4. Ensure the target directory exists by running `mkdir -p .claude/agents`.
5. Check whether the file the Saved File section names already exists.
   - If it exists, follow that section's rule for a file that already exists.
   - If it does not exist, continue.
6. Design the primary-agent handoff contract as a first-class design problem.
   - If the primary agent may branch conditionally, make that rule explicit and observable from the sub-agent’s output alone, and ensure the output is sufficient for that decision.
   - Instruct the primary agent to state any assumptions or material inferences if the handoff contract allows it to proceed.
   - Specify precise next-action instructions the primary agent should follow. Avoid vague instructions such as "report back", "summarize findings", or "continue if appropriate".
7. Draft the new sub-agent using `@.agents/templates/subagent_template.md`. Do not draft freehand.
   - Remove the template instruction comment block before saving.
   - Replace every placeholder with concrete, project-specific content derived from the current context and `$1`.
   - Embed concrete standards from the current context and `$1` when they materially shape the sub-agent’s behavior, including tool restrictions, missing-context policy, exact path conventions, naming rules, severity levels, output fields, saved file structure and other materially relevant project constraints.
   - Do not rely on generic phrases such as "follow project standards", "use existing patterns", or "review against best practices" unless the generated agent makes those standards explicit enough to execute.
   - Apply `$2` exactly as the template requires for Decision 1.
   - Apply `$3` exactly as the template requires for Decision 2.
   - Apply `$4` exactly as the template requires for Decision 3.
   - If `$4` is `report` and the current context does not imply a stronger location, use the default saved file path pattern `docs/reviews/<agent-name>-<timestamp>-<scope>.md`.
   - Keep the sub-agent self-contained. Do not rely on unstated chat history inside the generated sub-agent.
   - Remove any sections that do not apply. Leave no empty stubs.
8. Validate the draft before writing it.
   - Confirm the agent YAML frontmatter is valid (`name` and `description`, and optionally `model`, `effort`, `tools` and `color`)
   - Confirm the `description` field aligns with the chosen invocation mode.
   - Confirm the `tools` field (if present) is sufficient to execute every step in the generated process.
   - Confirm the `Saved File` and `Output` sections are internally consistent with `$3` and `$4`.
   - If the sub-agent saves a file, confirm its output repeats nothing that is in the file.
   - Confirm there are no leftover `{{...}}` placeholders.
   - Confirm the process steps are single, verifiable actions in dependency order.
   - Confirm the generated agent is understandable and executable without relying on unstated repository knowledge or the spec that created it.
   - Confirm the new sub-agent is specialized rather than generic.
   - If the primary agent may act or branch conditionally, confirm it can choose the next action from the sub-agent’s output alone, without inferring missing context.
   - Confirm the handoff tells the primary agent to state any assumptions or inferences it makes.
   - Confirm the output section preserves the template’s YAML handoff contract, including `status`, `summary`, `files` and `recommended_next_action`. A sub-agent that saves no file also keeps `assumptions`.
9. Write the final file as the Saved File section describes.
10. Run the document review.
    - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard at `.agents/reference/communication-standard.md` and the file written in step 9.
    - Follow the instruction that closes its response, except that you ignore any finding against a heading or field name the template fixes.
    - After the edits, repeat the checks in step 8 once.
11. Return the final response using the Human-Readable Report in the Output section.

**Decision discipline**

- Make the fewest assumptions necessary and list them explicitly.
- Prefer a narrow, reusable sub-agent over a broad catch-all agent.
- If the current context and `$1` conflict, surface the conflict instead of silently choosing one.

**Quality/Safety constraints**

- Do not create or modify files outside `.claude/agents/` while running this command, except for reading the required reference files.
- Do not overwrite an existing sub-agent without explicit user approval.
- Keep the new agent’s system prompt focused on a single area of expertise.
- Keep `tools` for the new agent minimal (only what the agent truly needs).
- Keep the generated sub-agent aligned to the common standard enforced by `@.agents/templates/subagent_template.md`.

## Saved File (OUTPUT)

- **Path**: `.claude/agents/<agent-name>.md`
- **Naming rule**: `<agent-name>` is the kebab-case agent name inferred in step 2.
- **Written for**: a human. The primary agent and the sub-agent itself also read it.
- **If the file already exists**: Stop and ask before overwriting.

**Layout**

The template at `.agents/templates/subagent_template.md`, with its instruction comment block removed, every placeholder replaced and every section that does not apply removed.

## Output (OUTPUT)

### Human-Readable Report

Return a concise, easy-to-scan summary, and repeat nothing that is in the new sub-agent file:

- **Status**: `Success`, or `Blocked` with the reason, including when the file could not be written.
- **File**: `.claude/agents/<agent-name>.md` (or intended path if blocked)
- **Assumptions**: any assumption made while drafting, or `None`
- **Document review**: what the document-reviewer's closing instruction says to tell the user
- **Questions (only if blocked)**: numbered list

## Notes

- The template at `@.agents/templates/subagent_template.md` is mandatory. If it feels insufficient, improve the template rather than bypassing it.
- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document review in step 10 cannot run.
