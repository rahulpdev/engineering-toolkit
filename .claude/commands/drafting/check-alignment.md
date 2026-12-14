---
description: Read a PRD and a TAD in full, find the differences between them that would change what gets built, propose for each one an edit to the TAD or to the PRD, save a report, then have the document-reviewer sub-agent read the report and correct its wording.
argument-hint: <prd-path> <tad-path> (required - the PRD, then the TAD; paths must not contain spaces)
allowed-tools: Read, Write, Edit, Agent, Bash(test:*), Bash(mkdir:*), Bash(date:*), AskUserQuestion
---

# /check-alignment: Check The PRD Against The TAD

## Philosophy (Why this exists)

The PRD says what the product must do and the TAD says how it is built, and every later planning step that reads them treats both as correct. Where they disagree, each agent may quietly pick one of them. To prevent that, a disagreement is never left standing: it ends in an edit to one of the two documents, and the user approves the edit. The PRD wins by default on what the product does, and the TAD can overturn it only by raising the point for the user's ruling.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/drafting:check-alignment docs/PRD.md docs/TAD.md`

**Arguments received**

- Positional: `$1`, `$2`

**Arguments policy**

- **Mandatory**: Both arguments are required. If missing/invalid, stop and ask.

**Argument contract**

- Required args:
  - `$1` = the path of the PRD
  - `$2` = the path of the TAD
- Optional args: None
- Defaults (if any): None
- Validation rules: each path must be an existing, non-empty file.

**If arguments are missing/invalid**

- Stop and ask for the missing or correct path before reading anything.

## Process (PROCESS)

Follow these steps in order:

1. **Validate the arguments.**
   - If `$1` or `$2` is missing, stop and ask for the missing path.
   - Run `test -s` on each path, which succeeds only if the file exists and is not empty. If it does not succeed for a path, stop and ask for the correct path.

2. **Read both documents in full.**
   - Read the PRD at `$1`, then the TAD at `$2`, from the first line to the last. Do not search, sample or skim.

3. **List what the TAD says about the product.**
   - Go through the TAD and list every statement that falls in one of these areas:
     - behaviour the user sees or relies on
     - a promise the product makes to the user
     - a number, such as a limit, a timing or a retry count
     - scope, meaning whether something is in, out or deferred
   - Leave out a statement that only adds technical detail the PRD never had, such as a library, a file layout or the internal structure of the code.

4. **Compare each listed statement with the PRD.**
   - Find what the PRD says on the same point, and record where: the item number or the heading.
   - Give the statement one of these results:
     - `Agrees`: the PRD says the same. Drop it.
     - `Contradiction`: the PRD says otherwise.
     - `Product decision made in the TAD`: the PRD says nothing on the point, and the TAD statement decides what the product does.
   - Keep a statement only if someone building from the TAD would build something the user could tell apart from what the PRD describes. Drop a difference in wording, in level of detail or in the order things are presented. A TAD statement that covers more or fewer cases than the PRD statement, adds or drops a condition, or changes its outcome is not a difference in level of detail, even where it cites the PRD statement as its source.
   - Do not trace the PRD's requirements into the TAD to look for ones the TAD omits.

5. **Propose a resolution for every difference kept in Step 4.**
   - A resolution is one of two edits: `Change the TAD` or `Change the PRD`. There is no third outcome.
   - For a `Contradiction`, propose `Change the TAD`, unless the TAD gives a reason the PRD's requirement cannot stand as written: it is not feasible, it conflicts with another requirement, or it is deferred to a later phase. In that case propose `Change the PRD`.
   - For a `Product decision made in the TAD`, propose `Change the PRD`, so that the PRD states the behaviour, unless the behaviour works against something the PRD does state. In that case propose `Change the TAD`.
   - State the edit in one or two sentences and the reason for it. The source of each proposal is the PRD item and the TAD section recorded in Step 4.
   - A proposal stays open until the user approves it. Apply none.

6. **Write the report.**
   - Run `mkdir -p docs/reviews`.
   - Take the date and time from `date '+%Y-%m-%d %H:%M'`.
   - Write the report as the Saved File section describes.

7. **Run the document review.**
   - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the file written in Step 6.
   - Follow the instruction that closes its response, using Edit on the saved file only.
   - Correct wording only. Change nothing the file states, and ignore any finding about a heading, field name or format that the Saved File section sets.
   - If the sub-agent cannot be started, or reports that it is blocked, leave the file as Step 6 wrote it and say so in the final response.

8. **Return the final response as the Output section describes.**

**Decision discipline**

- If you must make assumptions: list them in the report's `Assumptions` part and keep them minimal.
- If blocked by missing info: stop and ask targeted questions.
- If you cannot tell whether the PRD is silent on a point or covers it in other words, record the difference and say which reading you took.
- Quote or cite the place in each document for every difference. Report nothing from memory of what such documents usually say.

**Quality/Safety constraints**

- Do not edit the PRD or the TAD.
- Do not edit or create any file other than the report. The one exception is the findings file that the `document-reviewer` sub-agent saves in Step 7.
- Stage nothing and commit nothing.
- Do not start a sub-agent to read or compare the documents.
- Do not report a difference without a proposed resolution.

## Saved File (OUTPUT)

- **Path**: `docs/reviews/prd-tad-differences.md`
- **Naming rule**: The name is fixed.
- **Written for**: a human.
- **If the file already exists**: Replace it.

**Layout**

```markdown
# PRD And TAD Differences

<One sentence saying what the report covers. Then a summary of two to four sentences: how many differences were found, how many of each kind, and which one matters most and why.>

**Date**: <date and time from Step 6>
**PRD**: <path>
**TAD**: <path>

## Differences

<One numbered entry for each difference, the one that matters most first. If there are none, write "No differences that matter were found.">

### <N>. <the point, in one line>

- **Kind**: <Contradiction | Product decision made in the TAD>
- **What the PRD says**: <its words or a close paraphrase, with the item number or heading, or "Nothing">
- **What the TAD says**: <its words or a close paraphrase, with the section>
- **Why it matters**: <what a user could tell apart, and which of these it concerns: behaviour the user sees, a promise to the user, a number, or scope>
- **Proposed resolution**: <Change the TAD | Change the PRD>, then the edit in one or two sentences
- **Reason**: <why this edit and not the other>

## Assumptions

<Each assumption or reading that affected a result, or "None".>
```

The saved file contains only the parts above. Explain a term inside the part where it first appears.

## Output (OUTPUT)

### Human-Readable Report (for humans)

Return a concise summary containing only the items below. Do not copy the differences themselves from the report:

- **Status**: `Success`, or `Blocked` with the reason, including when the file could not be written.
- **File**: the path of the saved report
- **Differences**: how many the report lists, and how many of each kind
- **Document review**: what the document-reviewer's closing instruction says to tell the user, or that the review did not run
- **Questions (only if blocked)**: numbered list

## Notes

- Run this command after the TAD is drafted, and again after any later change to the PRD or the TAD.
- The command proposes edits and makes none. Apply an approved edit with `/drafting:seamless-edit`, the command that applies agreed edits to a document.
- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document-review step cannot run.
