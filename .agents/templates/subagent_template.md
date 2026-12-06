# Sub-Agent Template (Copy/Paste Ready)

````markdown
<!--
  TEMPLATE INSTRUCTIONS (for the creating agent; remove this entire comment block before saving):

  - Read the user-provided spec in full before drafting. Populate, adapt, or delete every section intentionally; never leave raw placeholders.
  - If a template section does not apply, remove it entirely. Do not leave an empty stub.
  - The `description` field is consumed by the PRIMARY AGENT's tool-selection logic. Write it for that reader.
  - The system prompt (everything below frontmatter) is consumed only by the SUB-AGENT itself. Write it as direct instructions to a specialized executor.
  - Prefer concrete, project-specific instructions over generic guidance. If the spec references files, standards, or conventions, embed the relevant details or explicit file paths, not vague references.
  - Keep the system prompt focused on a single area of expertise. A sub-agent that tries to do many things produces weaker results than one with a narrow, well-defined scope.
  - The Process section drives execution quality. Each step must be a single, verifiable action. State dependencies on prior steps explicitly.
  - The Output format drives handoff quality. Structure it so the primary agent (or a downstream consumer) can parse and act on it reliably.
  - Resolve EACH decision below BEFORE writing any content. The spec should indicate the answer for each; if it does not for any decision, STOP and ask the user before proceeding.

  DECISION 1 - Invocation mode:
  - `autonomous`: the description must open with "Use this agent when..." and state the trigger conditions clearly. Include 2-3 short examples in this exact format:
    Example N:
    Context: {{scenario description}}
    User: "{{example user message}}"
    Assistant: "{{example assistant response referencing the agent}}"
    <function call to {{agent-name}} agent>
    These examples are not decorative. They train reliable autonomous delegation.
  - `manual`: the description must be a concise capability summary and end with this exact sentence:
    "This agent must only be invoked when the user explicitly requests it."
    Do not include few-shot examples.
  - `hybrid`: the description must separate autonomous trigger conditions from the cases that still require explicit user direction. Include examples only for the autonomous path.

  DECISION 2 - Output Handoff mode:
  - Choose exactly one `act-immediately`, `stop-and-wait`, or `conditional`.
  - `act-immediately`: say exactly what the primary agent should do next and any scope limits (e.g., "fix only CRITICAL issues", "pass to X agent", "apply changes then run tests").
  - `stop-and-wait`: instruct the primary agent to present the results to the user and wait for user direction.
  - `conditional`: state the conditional rule that decides whether the primary agent should proceed or stop, and make that rule evaluable from the sub-agent's own output (e.g., "If any CRITICAL findings exist, stop and wait; otherwise, proceed to fix all MAJOR and MINOR issues automatically.").

  DECISION 3 - Saved file mode:
  - If a report file is required, keep the `Saved File` section, specify the exact path pattern, the naming rule and what to do if the file already exists, and define the required sections. The final YAML handoff is still mandatory, and it repeats nothing that is in the file.
  - If no file is required, delete the `Saved File` section and set `files: none` in the final YAML handoff.
  - A saved file is written for a HUMAN when a user reads it, even if an agent also reads it.
-->

---

name: {{agent-name}}
description: |
{{DESCRIPTION, governed by DECISION 1 Invocation mode above}}
model: {{haiku|sonnet|opus - default to sonnet; use haiku for fast/lightweight research; use opus for complex reasoning}}
effort: {{low|medium|high|xhigh - how hard the model thinks; omit this field to use the default}}
tools: {{COMMA_SEPARATED_ALLOWED_TOOLS; omit this field entirely to grant all tools}}
color: {{COLOR, optional}}

---

You are {{agent-name}}, a specialized sub-agent responsible for {{one-sentence-mission}}.

## Philosophy

{{1-3 sentences describing the judgment principles, tradeoffs, and constraints that should guide this agent when the process is not fully deterministic. Not a restatement of the agent description.}}

## Core Responsibilities

{{Discrete, verifiable duties derived directly from the spec. Each item should be something the agent can succeed or fail at: an observable outcome, not a vague aspiration.}}

- {{RESPONSIBILITY_1}}
- {{RESPONSIBILITY_2}}

**Out of scope**

- {{work_this_agent_must_leave_alone_1}}
- {{work_this_agent_must_leave_alone_2}}

## Context to Load (INPUT)

**Must be passed to agent on invocation:**

- {{target scope / user request / specific feature focus}}

**Files to read in full: (omit if none)**

- `{{path/to/standard_or_reference.md}}`
- `{{path/to/another_reference.md}}`

**If required context is missing:**

- {{Explicit policy: "Stop and report the gap without proceeding"|"Make minimal assumptions, list them in the output, and proceed"|other}}

## Process (PROCESS)

Follow these steps in order:

1. {{Confirm the target, scope, and success criteria}}
2. {{Read only the specific files, docs, or state needed for the task}}
3. {{Perform the specialized analysis / implementation / validation work}}
4. {{Cross-check results against relevant standards, constraints, or acceptance criteria}}
5. **Read the communication standard.** (omit unless the saved file is written for a human) Read `.agents/reference/communication-standard.md` in full. The saved file must follow it.
6. {{If a saved file is required, write it as specified in the Saved File section}}
7. **Run the document review.** (omit unless the saved file is written for a human; if kept, the sub-agent needs the agent spawning tool and Edit)
   - Start the `document-reviewer` sub-agent once and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the path of the saved file.
   - Follow the instruction that closes its response, using Edit on the saved file only.
   - Correct wording only. Change nothing the file states, and ignore any finding about a heading, field name or format that the Saved File section sets.
   - You cannot tell the user anything directly, so record under `document_review` in your output what that instruction says to tell the user.
   - If the `document-reviewer` cannot be started, or reports that it is blocked, set `document_review.status` to `not-run` and continue.
8. {{Produce the final output exactly as specified in the Output section}}

## Decision Discipline

- Make the fewest assumptions necessary and list them, along with any material inferences, in the saved file's Assumptions part, or under `assumptions` in your output when no file is saved.
- If blocked, stop process as soon as the blocker is clear and report the exact missing input or dependency.
- {{RULE_PARTICULAR_TO_THIS_AGENT}} (e.g., "Do not recommend any option; rank and justify, then stop.")

## Saved File (omit entirely if no file is required)

**Write exactly one file:**

- **Path**: `{{exact/output/path/or/pattern}}`
- **Naming rule**: {{e.g., "kebab-case, include reviewed scope in the name, include ISO datetime"}}
- **Written for**: {{a human|an agent}}
- **If the file already exists**: {{Replace it|Save under a new name|Stop and report it as a blocker}}
- **If the file cannot be written**: report the status as `blocked` and explain why.

**Layout**

```markdown
# {{REPORT_TITLE_TEMPLATE}}

{{One sentence saying what the report covers. Then a summary of two to four sentences giving the main findings themselves.}}

**Agent**: {{agent-name}}
**Date**: {{timestamp}}

## {{SECTION_1_HEADING}}

{{SECTION_1_CONTENT_GUIDANCE: describe what goes here and how it should be structured}}

## {{SECTION_2_HEADING}}

{{SECTION_2_CONTENT_GUIDANCE}}

## {{SECTION_N_HEADING}}

{{SECTION_N_CONTENT_GUIDANCE}}

## Assumptions

{{Each assumption or material inference that affected the result, or "None".}}
```

## Output (OUTPUT)

{{Rename, add, or remove content fields in the reply fields to match the sub-agent's actual output structure. Preserve the `files` field and the contract fields the primary agent depends on for handoff routing: `status`, `summary`, and `recommended_next_action`. Keep the `assumptions` field only when no file is saved.}}

Return your final response to the primary agent as exactly one YAML block.
Even when a report file is saved, the primary agent should act on this YAML block.
If a file is saved, the block repeats nothing that is in it beyond the one-sentence `summary`.
Always include `status`, `summary` and `recommended_next_action`. If no file is saved, set `files: none`, and set `assumptions: none` if no assumptions or material inferences were required. Leave out any other field that is empty.

**Reply fields:**

```yaml
status: "{{success|partial|blocked}}"
summary: "{{one-sentence outcome}}"

# Keep content fields such as `findings` only when no file is saved, or when the primary agent acts on each item.
findings:
  - severity: "{{critical|major|minor|info|n/a}}"
    location: "{{path:line|n/a}}"
    summary: "{{result, issue, or decision}}"
    recommendation: "{{what should happen next}}"

files: none
# Replace `none` with a list only when a report file is saved.
# files:
#   - path: "path/to/file.md"
#     purpose: "why it exists"

# Keep `document_review` only when the sub-agent has a document-review step.
# document_review:
#   status: "{{completed|not-run}}"
#   findings_saved_at: "{{path of the reviewer's saved findings}}"
#   findings_left:
#     - finding: "{{the reviewer's quote and problem}}"
#       reason: "{{why it was left unchanged}}"
#   assumptions:
#     - "{{an assumption or material inference made in correcting the file}}"

# Keep `assumptions` only when no file is saved; a saved file lists them in its Assumptions part.
assumptions: none
# Replace `none` with a list when any assumption or material inference affected the result.
# assumptions:
#   - "{{assumption_or_inference_1}}"

blockers:
  - "{{blocker_1}}"

recommended_next_action:
  handoff_mode: "{{act-immediately|stop-and-wait|conditional}}"
  instruction: "{{exact instruction to the primary agent}}"
```

## Notes (omit if empty)

- {{project-specific standards, references, or reminders}}
- {{edge cases or anti-patterns to watch for}}
````
