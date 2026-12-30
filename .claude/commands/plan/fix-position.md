---
description: Review the conversation, state the current problem definition, check it against required standards, report the gaps found and a verdict, save a cleaner replacement definition that records settled decisions and names any open decisions.
argument-hint: [file-path...] [comment] (optional - files to read before the assessment, usually the latest survey-landscape report and the PRD, the TAD and the roadmap where the project has them, passed on the first run; optional - free-form user comment to include as current-turn context; paths must not contain spaces)
allowed-tools: Read, Write, Edit, Agent, Bash(mkdir:*), Bash(test:*), AskUserQuestion
---

# /fix-position: Fix The Problem Definition

## Philosophy (Why this exists)

Long conversations drift. This command forces the agent to stop, say the real problem in plain words, and check whether that problem is sharp enough to support a good decision.

A weak problem definition makes later choices hard to judge and can produce solution plans for the wrong problem. This command narrows and sharpens the problem before the planning commands that come after it propose solutions.

A problem definition is only clean when it can be acted on without inventing missing intent.

## Input (INPUT)

Arguments from invocation: $ARGUMENTS

Both parts are optional: the paths of files to read, then a free-form comment. Each leading argument that is an existing file, checked with `test -s`, is a file to read, and the rest is the comment.

## Process (PROCESS)

Follow these steps in order:

1. Incorporate the invocation arguments.
   - If files were passed, read each in full.
   - If a comment is present, treat it as the user's latest comment for this assessment.
   - Do not let it override earlier settled decisions unless it clearly reverses or reopens them.
2. Read the full conversation so far from the first turn to the latest turn.
   - Track explicit statements and strong implicit signals about the goal, scope, constraints, non-goals, success criteria, assumptions, proposed solutions, and settled decisions.
   - Ignore conversational process, wording debates, acknowledgements, and other meta-discussion.
   - Identify the reference files. A reference file is one the conversation shows a solution must honour, such as a requirements document it must satisfy or existing code it must fit. A file passed on invocation is a reference file, unless it sits in `docs/reviews/` or `docs/options/`, the folders where commands save their reports and planning files. Read a file from either folder for context only.
   - Read every passage of the reference files that governs this piece of work, the one this round of planning and building is for, including each criterion or requirement that a reference file lists against it.
3. Run a settled decision check.
   - Scan the conversation for explicit user decisions that affect the current loop, the one piece of work this round of planning and building is for.
   - Treat a decision as settled when the user agrees to an option, selects a proposed path, or confirms a direction, unless a later turn clearly reverses or reopens it.
4. Extract the current problem definition.
   - Restate in 1-3 short sentences the single best problem definition, implicit or explicit, that the conversation and the reference files give for this piece of work.
   - Keep the problem to solve separate from any proposed solutions and from any choices the user is still deciding between.
   - If the conversation contains multiple competing definitions, choose the most current one, then list the conflict under Issues.
   - If no stable problem definition can be extracted, say so explicitly and give the `Blocked: no stable problem definition` verdict in Step 9.
5. Validate decision preservation before assessment.
   - Check that the Step 4 problem definition does not contradict any explicit user decision from Step 3 that affects this loop.
   - Do not treat an explicit user decision as unresolved just because related details are incomplete.
   - Preserve agreed implementation choices as context when assessing whether the current loop is already decided.
6. Assess the extracted problem definition against these standards.
   - Judge the definition together with its reference files. A point that a reference file settles is not missing from the definition.
   - **Problem slicing**: Is the problem narrowed to one specific piece of work worth building in this loop?
   - **Constraint articulation**: Are boundaries, assumptions, and non-goals explicit?
   - **Outcome clarity**: Is "done" concrete enough to guide design choices? For every requirement the definition names, the expected outcome must be classified as one of:
     - `must succeed`: the behaviour works as described every time.
     - `may degrade`: a late, partial or weaker result is acceptable, within the limit described.
     - `must warn`: the user must be told what the requirement describes. The requirement itself says whether the action then goes ahead.
     - `must fail`: the action is refused or stopped as described, and that refusal is the required result.
     - `deferred`: the requirement belongs to this piece of work but is left for a later loop, and nothing in this loop checks it.
     - `out of scope`: the requirement is not part of this piece of work.
   - **Scope and done alignment**: Every item in scope is reflected in "done"; every item in "done" is introduced in scope. Items classified `may degrade` or `must warn` are named as such on both sides. A scope item with no "done" item is a fail on its own.
   - **Handoff safety**: Can whoever designs a solution work from this definition and its reference files without guessing at something only the user can decide? A choice of how to build the work belongs to whoever designs the solution, and leaving it open does not fail this standard.
   - **Solution separation**: Are agreed implementation choices kept out of the problem statement and the "done" criteria, and recorded under settled decisions rather than dropped?
7. Identify all definition gaps.
   - Label each one `Definition gap`.
   - Include vague or overly broad framing.
   - Include any proposed solution that appears in the problem statement or the "done" criteria.
   - Include any settled decision from Step 3 that the definition neither records nor honours.
   - Include missing constraints or boundaries.
   - Include unclear or non-operational success criteria.
   - Include blurred scope between this loop and later work.
   - Include any requirement the definition names that has no outcome classification.
   - For each point about how the product behaves, or how good a result must be to be accepted, that the user has not settled, state what goes wrong if the definition says nothing and whoever designs the solution works from the reference files and their own judgement. The harm must fall on something this piece of work is required to deliver, not on something this definition added.
     - If nothing goes wrong, the point is not a gap. Leave it out of the definition altogether.
     - If the reference files settle the result the work must give, in one passage or in several read together, the point is not a gap. Step 10 writes that result into the "done" criteria.
     - If they do not settle it and the choice is only how to build the work, the point is not a gap. Leave it to whoever designs the solution.
     - If they do not settle it and the possible answers would give the user results they could tell apart, include it as a gap that only the user can close.
   - Apply the same test to a question listed in a report read as input. Being listed does not make it a gap.
8. Surface the reasoning issues behind the definition.
   - Identify assumptions, inferences, missing evidence, and weak or inconsistent reasoning.
   - For every issue you report, assign one primary label from this fixed set:
     - `Weak reasoning`
     - `Unsupported claim`
     - `Missing evidence`
     - `Assumption`
     - `Inference`
   - If an issue could fit more than one label, choose the label closest to its root cause.
9. Decide the standards verdict.
   - The verdict says whether the saved definition can be acted on. It depends only on Step 4 and on the gaps found in Step 7. A standard that fails in Step 6 changes the verdict only if it produces a gap that only the user can close.
   - Use exactly one of these phrases:
     - `Meets required standards`
     - `Meets required standards, with open decisions named`
     - `Blocked: no stable problem definition`
   - Use `Meets required standards` when Step 4 extracted a stable definition and Step 7 produced no gap that only the user can close.
   - Use `Meets required standards, with open decisions named` when Step 4 extracted a stable definition but Step 7 named at least one such gap.
   - Use `Blocked: no stable problem definition` when Step 4 could not extract a stable definition.
10. Write a clean replacement problem definition.
    - Present it as a proposal the user can accept or change, not as the end of the discussion.
    - State what is in scope and out of scope. Put in scope only what the conversation or a reference file gives to this piece of work. Where you believe the work needs something that neither gives it, name it as an open decision and not as scope.
    - Keep solution language out of the problem statement and the "done" criteria.
    - Record every settled decision from Step 3 that binds a solution, including agreed implementation choices and rulings a solution must not contradict, in its own section. Word each one as the user decided it, and add no detail the user did not give.
    - Where a settled decision departs from a reference file, name the passage it departs from beside it, so that whoever designs the solution knows which to follow. Do not write that the file is to be changed unless the user has said so.
    - List the reference files from Step 2, each by its path in this repository.
    - Give this loop a single responsibility: one thing it must achieve.
    - Define "done" in concrete terms.
    - For every requirement in scope, classify the expected outcome as one of: `must succeed`, `may degrade`, `must warn`, `must fail`, `deferred`. Items classified `out of scope` belong in the `Out of scope` bullet list, not in `Done means`.
    - Write into "done" each result that Step 7 found the reference files to settle, with its source. Where no single passage states the result and it is read from several together, mark it as an inference and list it under Issues.
    - Account for each criterion or requirement that a reference file lists against this piece of work. Write it into "done", or leave it out and give the reason in the report.
    - Name as an open decision each gap from Step 7 that only the user can close. Do not close it by silently picking one interpretation. A point that Step 7 found not to be a gap gets no open decision.
    - Give every open decision a proposed answer, the reason for it and its source, so that the user can approve it or override it. A passage that settles the question cannot be the source, because a settled point is not an open decision.
    - Propose a departure from a reference file only as an open decision, and only where following the file would harm this piece of work. Quote what the file says, state that the proposed answer departs from it, and give the cost of each course.
    - Keep a proposed answer under `Open decisions` until the user approves it. Do not record it as settled, and do not build it into `Done means`.
    - When the definition is re-issued after new decisions, rebuild it by repeating Steps 1 to 10 and re-run Step 6 on the result rather than patching the previous text.
11. Save the definition.
    - Write the clean replacement problem definition from Step 10 as the Saved File section describes, creating the folder if it does not exist.
12. Run the document review.
    - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the file saved in Step 11.
    - Follow the instruction that closes its response, using Edit on the saved file only.
    - Correct wording only. Do not add, remove or change a decision, a constraint, a scope item, a reference file or a completion condition. Leave the `Reference files` list exactly as saved, and ignore any finding against it or against a part name listed in the Saved File section.
    - If the sub-agent cannot be started, or reports that it is blocked, leave the file as saved in Step 11 and say so in the report.
13. Prepare the report.
    - Use the report format under the Output section below. Be precise, and explain any term or label the user may not know where it first appears.

**Decision discipline**

- If the conversation is too early for a meaningful problem definition to exist, say that directly.
- If you must make assumptions, list them explicitly and keep them minimal.
- If neither the conversation nor the reference files contain enough evidence to support a claim, say that directly.

**Quality/Safety constraints**

- Base every claim on the conversation or a reference file. Mark inferences as inferences.
- Do not invent missing evidence, constraints, goals, or agreement.
- Do not ignore or downgrade explicit user agreement because another part of the definition is still incomplete.
- Do not turn a solution idea into the problem definition.
- Do not suggest actions, plans, or next steps in the final report.
- Keep the focus on the piece of work the conversation is about. Widen it to the whole product only if the conversation itself was about the whole product.
- Do not silently close a gap that only the user can close; name it as an open decision. Do not put to the user a point that Step 7 found not to be a gap.
- Do not classify a definition as `Meets required standards` when acting on it would require guessing at something only the user can decide.
- Do not put the clean replacement definition in the report; it goes only in the saved file.

## Saved File (OUTPUT)

- **Path**: `docs/options/<slug>-problem-definition.md`
- **Naming rule**: `<slug>` is the slug already settled in this conversation. On the first run, make a concise kebab-case slug for the problem, of two to three words.
- **Written for**: a human. Later planning commands also read it.
- **If the file already exists**: Replace it.

**Layout**

Lay out the clean replacement problem definition from Step 10 in these parts, in this order:

- `Problem`: one short paragraph
- `In scope`: short bullet list
- `Out of scope`: short bullet list
- `Settled decisions and constraints`: short bullet list of rulings that bind any solution, or `None`
- `Reference files`: short bullet list of repository paths a solution must honour, one path per bullet with no description, or `None`
- `Done means`: short bullet list; each item carries its outcome classification (`must succeed`, `may degrade`, `must warn`, `must fail`, `deferred`)
- `Open decisions`: short bullet list of decisions the user must resolve before acting on this definition, each with its proposed answer, the reason for it and its source, or `None`. A proposed departure also quotes the passage it departs from.

The saved file contains only the parts above. Explain a term inside the part where it first appears.

## Output (OUTPUT)

### Human-Readable Report

Return a concise, easy-to-scan report:

- **Status**: `Success`, or `Blocked` with the reason if the file could not be written.
- **Verdict on the saved definition**: Use the exact phrase from Step 9.
- **Extracted problem definition (as understood)**: 1-3 short sentences, or `No stable problem definition found.`
- **Decision preservation check**: one short sentence confirming whether settled decisions from Step 3 were preserved during the assessment.
- **Standards check on the extracted definition**:
  - `Problem slicing`: `Pass` or `Fail`, then one short sentence
  - `Constraint articulation`: `Pass` or `Fail`, then one short sentence
  - `Outcome clarity`: `Pass` or `Fail`, then one short sentence
  - `Scope and done alignment`: `Pass` or `Fail`, then one short sentence
  - `Handoff safety`: `Pass` or `Fail`, then one short sentence
  - `Solution separation`: `Pass` or `Fail`, then one short sentence
- **Issues**:
  - Use a numbered list.
  - For each item include: `Label`, `Issue`, `Evidence`, `Why it matters`.
  - Label a gap from Step 7 `Definition gap`. Give a reasoning issue from Step 8 one primary label from this fixed set: `Weak reasoning`, `Unsupported claim`, `Missing evidence`, `Assumption`, `Inference`.
  - If there are no gaps or reasoning issues, write `No material gaps or issues found.`
- **Points left out**: one line for each point left out of the definition. That covers each point that Step 7 tested and found not to be a gap, and each criterion or requirement that a reference file lists against this piece of work and "done" does not carry. Give the reason and, where a reference file settles the point, the passage. Write `None.` if there is no such point.
- **Settled decisions used**: short bullet list of explicit decisions that affected the assessment, or `None found.`
- **Saved definition**: the path of the file saved in Step 11.
- **PRD, TAD and roadmap**: only when the saved `Reference files` list lacks one of them, say which is not listed and that passing its path on invocation adds it if the project has one.
- **Reference files that differ**: only when a settled decision departs from a reference file. Name the file, the passage and the decision. The file stays as it is until the user changes it.
- **Document review**: what the document-reviewer's closing instruction says to tell the user, or that the review did not run.

## Notes

- The filename this command writes is the single source of truth for the slug. Downstream chain commands write next to the problem definition, in `dirname(<problem-definition-path>)`, and take the slug from its filename by removing the `-problem-definition.md` ending.
- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document review in Step 12 cannot run.
