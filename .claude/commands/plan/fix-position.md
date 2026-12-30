---
description: Review the conversation and state the current problem definition. Check it against required standards. Save a replacement definition that records settled decisions and names any open decisions. Save an assessment of what that definition rests on, and report a verdict.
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
   - If the conversation contains multiple competing definitions, choose the most current one and list the conflict in the assessment, the second file this command saves, under `Gaps and Reasoning Issues`.
   - If no stable problem definition can be extracted, the verdict is `Blocked: no stable problem definition`. Stop here and save neither file. Tell the user the verdict, what the conversation and the reference files lack, and that no file saved by an earlier run was changed.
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
     - If the reference files settle the result the work must give, in one passage or in several read together, the point is not a gap. Step 9 writes that result into the "done" criteria.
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
9. Write a clean replacement problem definition.
   - Present it as a proposal the user can accept or change, not as the end of the discussion.
   - State what is in scope and out of scope. Put in scope only what the conversation or a reference file gives to this piece of work. Where you believe the work needs something that neither gives it, name it as an open decision and not as scope.
   - Keep solution language out of the problem statement and the "done" criteria.
   - Record every settled decision from Step 3 that binds a solution, including agreed implementation choices and rulings a solution must not contradict, in its own section. Word each one as the user decided it, and add no detail the user did not give.
   - Where a settled decision departs from a reference file, name the passage it departs from beside it, so that whoever designs the solution knows which to follow. Do not write that the file is to be changed unless the user has said so.
   - List the reference files from Step 2, each by its path in this repository.
   - Give this loop a single responsibility: one thing it must achieve.
   - Define "done" in concrete terms.
   - For every requirement in scope, classify the expected outcome as one of: `must succeed`, `may degrade`, `must warn`, `must fail`, `deferred`. Items classified `out of scope` belong in the `Out of scope` bullet list, not in `Done means`.
   - Write into "done" each result that Step 7 found the reference files to settle, with its source. Where no single passage states the result and it is read from several together, mark it as an inference and list it in the assessment.
   - Write into "done" each criterion or requirement that a reference file lists against this piece of work. Leave one out only where the user has decided, or a reference file says, that it is not part of this piece of work, and give that source in the assessment. To leave one out on any other ground is to depart from the reference file.
   - Name as an open decision each gap from Step 7 that only the user can close. Do not close it by silently picking one interpretation. Do not raise as an open decision a point that Step 7 found not to be a gap. The only exception is a proposal to depart from a reference file, under the rule below.
   - Give every open decision a proposed answer, the reason for it and its source, so that the user can approve it or override it. A passage that settles the question cannot be the source.
   - Propose a departure from a reference file only as an open decision, and only where following the file would harm this piece of work. Quote what the file says, state that the proposed answer departs from it, and give the cost of each course.
   - Keep a proposed answer under `Open decisions` until the user approves it. Do not record it as settled, and do not build it into `Done means`.
   - When the definition is re-issued after new decisions, rebuild it by repeating the steps from Step 1 rather than patching the previous text.
10. Decide the standards verdict.
    - The verdict says whether the saved definition can be acted on. It depends only on the open decisions that the definition from Step 9 names. A standard that fails in Step 6 changes the verdict only if it produces an open decision.
    - Use exactly one of these phrases:
      - `Meets required standards`: the definition names no open decision.
      - `Meets required standards, with open decisions named`: the definition names at least one.
11. Save the definition.
    - Write the clean replacement problem definition from Step 9 as the Saved File section describes, creating the folder if it does not exist.
12. Run the document review of the definition.
    - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the file saved in Step 11.
    - Follow the instruction that closes its response, using Edit on the problem definition only.
    - Correct wording only. Do not add, remove or change a decision, a constraint, a scope item, a reference file or a completion condition. Leave the `Reference files` list exactly as saved, and ignore any finding against it or against a part name listed in the Saved File section.
    - If the sub-agent cannot be started, or reports that it is blocked, leave the file as saved in Step 11 and say so in the report.
13. Check the saved definition against the Step 6 standards.
    - Read the file as it stands after Step 12 and judge it, together with its reference files, against each of the six standards.
    - For the constraint articulation standard, count an assumption as explicit when the assessment will list it.
    - Do not change the saved definition. Step 14 writes each result into the assessment.
14. Save the assessment.
    - Write the assessment as the Saved File section describes.
15. Run the document review of the assessment.
    - Repeat Step 12 on the file saved in Step 14. Change nothing the assessment states.
16. Prepare the report.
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
- Do not suggest actions, plans, or next steps in the assessment or the final report, apart from the report's note on a missing PRD, TAD or roadmap.
- Keep the focus on the piece of work the conversation is about. Widen it to the whole product only if the conversation itself was about the whole product.
- Do not silently close a gap that only the user can close; name it as an open decision. Do not put to the user a point that Step 7 found not to be a gap, unless Step 9 allows it as a departure.
- Do not classify a definition as `Meets required standards` when acting on it would require guessing at something only the user can decide.
- Do not put the clean replacement definition in the assessment or the report; it goes only in its own file.

## Saved File (OUTPUT)

Write two markdown files.

### The problem definition

- **Path**: `docs/options/<slug>-problem-definition.md`
- **Naming rule**: `<slug>` is the slug already settled in this conversation. On the first run, make a concise kebab-case slug for the problem, of two to three words.
- **Written for**: a human. Later planning commands also read it.
- **If the file already exists**: Replace it.

**Layout**

Lay out the clean replacement problem definition from Step 9 in these parts, in this order:

- `Problem`: one short paragraph
- `In scope`: short bullet list
- `Out of scope`: short bullet list
- `Settled decisions and constraints`: short bullet list of rulings that bind any solution, or `None`
- `Reference files`: short bullet list of repository paths a solution must honour, one path per bullet with no description, or `None`
- `Done means`: short bullet list; each item carries its outcome classification (`must succeed`, `may degrade`, `must warn`, `must fail`, `deferred`)
- `Open decisions`: short bullet list of decisions the user must resolve before acting on this definition, each with its proposed answer, the reason for it and its source, or `None`. A proposed departure also quotes the passage it departs from.

The problem definition contains only the parts above. Explain a term inside the part where it first appears.

### The assessment

- **Path**: `docs/options/<slug>-definition-assessment.md`
- **Naming rule**: `<slug>` is the problem definition's slug.
- **Written for**: a human, who reads it to see where the saved definition relies on the agent's judgement.
- **If the file already exists**: Replace it.

**Layout**

```markdown
# Assessment of the Problem Definition

<One sentence saying what the file covers.>

**Date**: <date and time the file is written>
**Problem definition**: <path of the file saved in Step 11>
**Verdict**: <the exact phrase from Step 10>

## What Rests on the Agent's Judgement

<One entry for each assumption from Step 8 and each inference from Step 8 or Step 9 that the saved definition depends on. If there are none, write "None".>

- **<what the agent assumed or concluded, in one sentence>**
  - **Label**: <Assumption | Inference>
  - **Based on**: <the statements or passages it rests on>
  - **If rejected**: <the item of the saved definition that changes, and how>

## Points Not Raised as Open Decisions

<One line for each point that Step 7 found not to be a gap: the point, the reason and, where a reference file settles it, the passage. If there are none, write "None".>

## Requirements Left Out of Done Means

<One line for each criterion or requirement that Step 9 left out of "done": the requirement and the decision or passage that takes it out of this piece of work. If there are none, write "None".>

## Standards Check on the Saved Definition

<One line for each standard that the saved definition fails in Step 13: the standard and the reason. If it fails none, write "All six pass".>

## The Problem as Found

**Problem definition found**: <the definition from Step 4 in 1-3 short sentences>
**Settled decisions**: <one short sentence saying whether that definition contradicts any settled decision from Step 3>

### Gaps and Reasoning Issues

<One numbered entry for each gap from Step 7 and each reasoning issue from Step 8 that "What Rests on the Agent's Judgement" does not list. If there are none, write "None".>

<N>. **Issue**: <the gap or issue, in one sentence>
   - **Label**: <Definition gap, or the issue's primary label from Step 8>
   - **How it was handled**: <A decision of the user's | A passage of a reference file | An entry under "What Rests on the Agent's Judgement" | The wording of the saved definition | An open decision>, then which one
```

The assessment contains only the parts above. Explain a term inside the part where it first appears.

## Output (OUTPUT)

### Human-Readable Report

Return a concise report, and repeat nothing that is in either file beyond the items below:

- **Status**: `Success`, or `Blocked` with the reason if a file could not be written.
- **Verdict on the saved definition**: Use the exact phrase from Step 10.
- **Saved definition**: the path of the file saved in Step 11.
- **Assessment**: the path of the file saved in Step 14.
- **Counts**: how many there are of each of these:
  - open decisions in the definition
  - entries under `What Rests on the Agent's Judgement` in the assessment
  - lines under `Points Not Raised as Open Decisions`
  - lines under `Requirements Left Out of Done Means`
  - settled decisions in the definition that depart from a reference file
  - standards the saved definition fails. The verdict does not count these.
- **PRD, TAD and roadmap**: only when the saved `Reference files` list lacks one of them, say which is not listed and that passing its path on invocation adds it if the project has one.
- **Document review**: for each file, what the document-reviewer's closing instruction says to tell the user, or that the review did not run.

## Notes

- The problem definition's filename is the single source of truth for the slug. Downstream chain commands write next to the problem definition, in `dirname(<problem-definition-path>)`, and take the slug from its filename by removing the `-problem-definition.md` ending.
- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document reviews in Steps 12 and 15 cannot run.
