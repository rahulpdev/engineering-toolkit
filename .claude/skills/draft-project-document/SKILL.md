---
name: draft-project-document
description: Draft a project document in the project's `docs/` folder: a software blueprint, a PRD (product requirements document), a TAD (technical architecture document) or a build roadmap. Then check the draft, have one sub-agent find where the draft disagrees with itself and another check its wording against the communication standard, and save a drafting record of every judgement call, the check results and what was left open.
argument-hint: "<blueprint|prd|tad|roadmap> [paths] (required - the document to draft, in any letter case; then, for a blueprint - a required sample blueprint and an optional reference document; for a PRD or a TAD - any number of reference documents, or none; for a roadmap - no paths)"
disable-model-invocation: true
allowed-tools: Read, Edit, Write, Glob, Agent, AskUserQuestion, Bash(mkdir:*), Bash(cp:*), Bash(diff:*)
---

# /draft-project-document: Draft a Blueprint, a PRD, a TAD or a Roadmap

## Philosophy (Why this exists)

This skill drafts project documents: the blueprint (the brief that starts a project), the PRD (the product requirements document, written from the blueprint), the TAD (the technical architecture document, written from the PRD) and the roadmap (the table that divides the whole build into pieces of work, written from the PRD and the TAD). Each is read by people and AI agents who never see the material it was built from, so every one is drafted the same way: read every input in full, write only what the inputs support, review the draft, and surface every judgement for the user to confirm rather than bury it in the text. What is true for one document only is kept in that document's own file.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/draft-project-document blueprint ../<another-project>/docs/blueprint.md`
- `/draft-project-document blueprint ../<another-project>/docs/blueprint.md .agents/reference/<project-context>.md`
- `/draft-project-document PRD`
- `/draft-project-document prd .agents/reference/<platform-guide>.md`
- `/draft-project-document Tad .agents/reference/<platform-guide>.md .agents/reference/<architecture-guide>.md`
- `/draft-project-document roadmap`

**Arguments received**

- All args as a single string: `$ARGUMENTS`

**Arguments policy**

- **Mandatory**: `$ARGUMENTS` must begin with the document type. If it is missing or invalid, stop and ask.

**Argument contract**

- Required args: the document type, first. It is `blueprint`, `prd`, `tad` or `roadmap`, typed in any letter case, so `PRD`, `prd` and `Prd` are the same.
- Optional args: any paths after the document type, separated by spaces. What each path is, and whether the document requires it, depends on the document. The variant file, the file in this skill's `reference/` folder that holds what is specific to one document, says so under its _Arguments_ section.
- Defaults (if any): the variant file states them.
- Validation rules:
  - The first word, compared without regard to letter case, must be one of the document types listed above.
  - A path that contains a space must be wrapped in double quotes.
  - Each path must lead to an existing, readable Markdown file, given as an absolute path (written out in full from the top of the disk) or a path relative to the current working directory (the folder the skill is run from). Where a path is a symbolic link, a file that points to another file, the file it points to must meet this rule.
  - The variant file adds the rules for its own paths.

**If arguments are missing/invalid**

- If the document type is missing, or is not one of the document types, stop and ask which document to draft, and list the document types.
- If any path fails validation, print a one-line error naming the path and the failed check, and stop. Do not create files.

## Context to Load (INPUT)

**Read these files in full**

- The variant file for the document type, from this skill's `reference/` folder: [blueprint.md](reference/blueprint.md), [prd.md](reference/prd.md), [tad.md](reference/tad.md) or [roadmap.md](reference/roadmap.md).
- `.agents/reference/communication-standard.md`, the project's rules for messages and documents. If this file is not found, stop and ask for it.

## Process (PROCESS)

Follow these steps in order:

1. **Read the document type.** The first word of `$ARGUMENTS` is the document type, in any letter case. If it is missing or is not `blueprint`, `prd`, `tad` or `roadmap`, stop and ask which document to draft. Any words after it are the paths, in the order typed.
2. **Read the variant file.**
   - For a blueprint it is [blueprint.md](reference/blueprint.md), for a PRD [prd.md](reference/prd.md), for a TAD [tad.md](reference/tad.md), and for a roadmap [roadmap.md](reference/roadmap.md). Read it in full from this skill's `reference/` folder.
   - The steps below refer to sections of the variant file by name. Where the variant file has no section of that name, the step adds nothing for this document.
3. **Check the inputs.**
   - Check the paths against the Validation rules above and against _Arguments_ in the variant file. If a path fails, print a one-line error naming the path and the failed check, and stop. Do not create files.
   - Confirm that every document that _Task_ in the variant file tells you to read exists (use Glob, the tool that finds files by name, or Read, the tool that opens a file). If one does not, stop and name the missing file.
4. **Check the output target.**
   - _Task_ in the variant file names the file to write.
   - If that file already exists, stop and ask before overwriting. Do not continue until the user answers.
5. **Read every input in full**, start to finish. Do not search, sample, or skim.
   - The inputs are the documents that _Task_ in the variant file tells you to read, the documents at the paths, and the communication standard.
   - Follow _What to take from each input_ in the variant file.
6. **Settle what must be settled before writing.**
   - Follow _Points to settle before writing_ in the variant file.
   - If any point it lists is not settled, ask the user with AskUserQuestion, the tool that puts a question to the user, and wait. Do not choose silently, and do not create files yet.
7. **Draft the document.**
   - Follow _Task_, _Context_ and _Drafting_ in the variant file.
   - As you write, keep a judgement log, a running record of each judgement you make. Record each of these, with where it landed in the document:
     - every inference, assumption and interpretation
     - every piece of content you proposed that the inputs do not supply
     - every place where you used a standard construct in place of a mechanism that the wording of an input implies
     - anything else the variant file says to log
   - As you record each judgement, decide whether it is borderline. A judgement is borderline when both of these are true:
     - you can state a second reasonable answer
     - someone who acts on the document would do something different under that answer
   - For each borderline judgement, record the second answer and what would be done differently.
8. **Run the accuracy review.**
   - Check material claims in the document against the available evidence. The evidence is the inputs you read in Step 5. Correct any claim the evidence does not support.
   - Then have a separate agent, one that did not write the document, run the checks under _Checks_ in the variant file. Start exactly one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "general-purpose"`.
   - Pass it the paths that _Checks_ names and the text under _Instructions for the sub-agent_, word for word, followed by the text below. Fill its last line with each question you put to the user in Step 6 and the user's answer, word for word, or "None". Pass it nothing else from the conversation, and do not pass it the variant file.

     > Run every check above. Where an answer below settles a point that a check covers, the answer replaces the check on that point. Change no file. Reply with one line for each check: its number, then either "pass" or every failure, each naming the part of the document concerned.
     >
     > Questions put to the user, and the user's answers: [each question and its answer, or "None"]

   - Wait for its reply. Fix each failure it reports with the smallest edit that clears it, following _Task_, _Context_ and _Drafting_ in the variant file. If a failure can be fixed only by changing an input document, leave it.
   - If the sub-agent cannot be started, or its reply gives no result for a check, treat that check as a failure left and say in the drafting record that it did not run.
9. **Run the congruity review.**
   - Start the `congruity-reviewer` sub-agent once. It is a separate agent that reads the document without having seen the conversation and reports every place where the document disagrees with itself. Pass it the path of the document and nothing else.
   - Follow the instruction that closes its response. Fix each finding following _Task_, _Context_ and _Drafting_ in the variant file.
   - Change nothing the variant file names under _Protected structure_.
   - Where its closing instruction says to record a finding as unresolved, because the document alone does not show which reading of the passage is right, choose the reading yourself instead, record what you chose in the judgement log, and decide whether it is borderline as Step 7 describes.
   - Record in the judgement log, as Step 7 describes, each fix that adds something the inputs do not supply.
   - If the sub-agent cannot be started, or reports that it is blocked, leave the document as it is and say so in the drafting record.
10. **Run the document review.**
    - Start the `document-reviewer` sub-agent once. It is a separate agent that reads the document without having seen the conversation. Pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the document.
    - Follow the instruction that closes its response. Fix wording only: do not let a finding change a requirement, a priority or a scope decision.
    - Ignore any finding against what the variant file names under _Protected structure_.
11. **Compile the judgement list** from the Step 7 log: a numbered list with one item for each logged judgement, one for each point under _Points to settle before writing_ that you settled without asking the user, and one for each entry that _Additions to the judgement list_ in the variant file asks for.
    - Each item states what was decided, why, and where it sits in the document.
    - Put the list in two groups: the borderline judgements first, then every other judgement. Apply Step 7's test for a borderline judgement to each item that does not come from the log. Number the items once across both groups.
    - Each borderline item also states the second answer and what someone who acts on the document would do differently under it.
    - This list goes in the drafting record that Step 12 saves, never in the document.
12. **Save the drafting record**, the file that records how the document was drafted.
    - Write the record as the Saved File section describes, and create `docs/reviews/` if it does not exist.
    - If the record cannot be written, skip Step 13 and return `Blocked` with the reason in Step 14.
13. **Run the document review of the drafting record.**
    - Start the `document-reviewer` sub-agent once, and pass it two paths and nothing else: the communication standard at `.agents/reference/communication-standard.md` and the record saved in Step 12.
    - Follow the instruction that closes its response, using Edit, the tool that changes part of a file, on the record only.
    - Correct wording only. Change nothing the record states, and ignore any finding about a heading or field name that the Saved File section sets.
    - If the sub-agent cannot be started, or reports that it is blocked, leave the record as Step 12 wrote it and say so in the final response.
14. **Return the final response** as the Output section describes, then stop and wait for the user to confirm or reject judgements by number. A judgement the user does not reject stands. When the user responds, apply their answers with minimal edits and update the record's Judgement list.

**Decision discipline**

- If blocked by a missing input, or by a point in Step 6 that is not settled, stop and ask targeted questions. Do not proceed on guesses.
- Where the variant file is more specific than this file, follow the variant file.

**Quality/Safety constraints**

- Do not modify any input document.
- Do not report the document as finished until the accuracy review in Step 8, the congruity review in Step 9 and the document review in Step 10 are all complete.
- Draft the document only. Write no code and do no other implementation work.
- Follow _Limits_ in the variant file.
- Do not include self-assessment scores or ratings of your own work in the drafting record.

## Saved File (OUTPUT)

- **Path**: `docs/reviews/<document>-drafting.md`
- **Naming rule**: `<document>` is the name of the document's file without its extension, such as `PRD`.
- **Written for**: a human.
- **If the file already exists**: Replace it.

**Layout**

```markdown
# Drafting Record: `<path of the document>`

## What was done

<The document drafted and the inputs read, then what _Additions to the drafting record_ in the variant file adds.>

## Questions asked before writing

<Each question put to the user under _Points to settle before writing_, with the user's answer, or "None".>

## Judgement list

<The numbered list from Step 11, in its two groups with the borderline judgements first.>

## Check results

<One sentence on the accuracy review, stating that it passed or what was corrected, then one for each check under _Checks_ in the variant file, stating that it passed or what failed and what you changed, then each finding of the congruity review in Step 9, with what you changed or why you left it. For a finding you settled yourself, give the number of its item in the Judgement list.>

## Could not be determined

<Each item the inputs did not settle and that was left open, and where it landed in the document, then each check failure that was left, then each congruity finding left because only a protected part or an input document could be changed, with the part or document that would have to change and the change it needs, then what _Additions to the drafting record_ in the variant file adds.>
```

The record contains only the parts in the layout above.

## Output (OUTPUT)

The final response repeats nothing that is in the drafting record. If the record cannot be written, the status is `Blocked` and the final response says why.

### Human-Readable Report (for humans)

- **Status**: `Success` when every check under _Checks_ in the variant file passed or had its failures fixed, `Partial` when a check failure or a congruity finding was left or the congruity review did not run, or `Blocked` with the reason
- **File**: the full path to the document, or the intended path if blocked
- **Drafting record**: the path of the record saved in Step 12. Leave out this item when no record was saved.
- **Judgements to confirm**: how many the judgement list holds, and how many of them are borderline
- **Review of the document**: what the document-reviewer's closing instruction in Step 10 says to tell the user, or that the review did not run
- **Review of the drafting record**: what the document-reviewer's closing instruction in Step 13 says to tell the user, or that the review did not run
- **Questions (only if blocked)**: numbered list

## Notes (Optional)

- The documents are drafted in order. A PRD needs the blueprint at `docs/blueprint.md`, a TAD needs both the blueprint and the PRD at `docs/PRD.md`, and a roadmap needs both the PRD at `docs/PRD.md` and the TAD at `docs/TAD.md`.
- The `congruity-reviewer` and `document-reviewer` sub-agents must be present in the project's `.claude/agents/` folder, or the congruity review in Step 9 and the document reviews in Steps 10 and 13 cannot run.
