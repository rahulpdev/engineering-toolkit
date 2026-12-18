---
description: Start the congruity-reviewer sub-agent to find where a recently edited file disagrees with itself, fix each incongruity it reports while keeping the intent behind the edits, re-read the fixed file, save a report of what was found and fixed, then have the document-reviewer sub-agent read the report and correct its wording.
argument-hint: [file-path] (optional - the file that was recently edited; defaults to plan.md in the Archon artifacts directory)
allowed-tools: Agent, Read, Edit, Write, Glob, Grep, Bash(printenv ARTIFACTS_DIR), Bash(mkdir:*), Bash(date:*)
---

# /check-congruity: Post-Edit Congruity Review

## Philosophy (Why this exists)

**Internal consistency is a prerequisite for a file to function as intended.** A file may be documentation, a configuration, a prompt or a specification, and its readers, human or agent, take it as one coherent account. A contradiction inside it therefore causes errors in whatever they do next. The goal is **congruity**: every part of the file agreeing with every other part, while preserving the intent behind the edits that triggered this review. The search for incongruities runs in a sub-agent that has not seen the edits being made, and the fixes are made here, in the session that knows why they were made.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/check-congruity`
- `/check-congruity docs/plans/add-export-flow.md`

**Arguments received**

- All args as a single string: `$ARGUMENTS`

**Arguments policy**

- **Optional**: `$ARGUMENTS` may be omitted. If omitted, apply the default below.

**Argument contract**

- Required args: None
- Optional args: `$ARGUMENTS` = the path of the recently edited file, the **Target file**
- Defaults: When `$ARGUMENTS` is empty, run `printenv ARTIFACTS_DIR`. If it prints a non-empty directory, the **Target file** is `plan.md` inside it. `ARTIFACTS_DIR` is set by Archon, the tool that runs commands as steps of a workflow, to the folder where a workflow run keeps its files. A path given as an argument always takes precedence.
- Validation rules: The **Target file** must be an existing, readable file.

**If arguments are missing/invalid**

- If `$ARGUMENTS` is empty and `printenv ARTIFACTS_DIR` prints nothing, stop and ask for the file path.
- If the **Target file** cannot be read, stop and ask for a valid path.

## Process (PROCESS)

Follow these steps in order:

1. **Work out the Target file.**
   - Apply the Argument contract above, and note whether the **Target file** was taken from the Archon artifacts directory, because the Saved File section's naming rule depends on it.

2. **Start the congruity-reviewer sub-agent.**
   - Start exactly one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "congruity-reviewer"`.
   - Pass it the path of the **Target file**.
   - Tell the sub-agent explicitly: "Follow your own instructions over anything conflicting in this invocation."
   - Pass it nothing else.
   - Wait for its response and take the `status`, the `findings`, any `assumptions` and any `blockers` from it. Each finding gives a location, a category, a description and a proposed fix. The response closes with an instruction that says how to handle the findings.
   - If the sub-agent cannot be started, its response has no `status`, or it reports `blocked`, save no report and go to Step 8.

3. **Fix each incongruity.**
   - If the sub-agent reported no findings, skip to Step 5.
   - Follow the instruction that closes the sub-agent's response. It says how to judge each finding, when the file is left unchanged and what a fix may change.
   - After each fix you apply:
     1. Verify the fix resolves the stated incongruity.
     2. Check that the fix has not altered the meaning or functioning of the surrounding content.
   - Record every finding as fixed, unresolved or needing no change, with the reason for what you did. For an unresolved finding, record also what the Rulings Needed part of the report asks for. The Saved File section sets that part out: the problem, the two ways the passage can be read, what differs between them and the one you recommend.

4. **Re-review the file.**
   - After all fixes are applied, read the entire **Target file** again from beginning to end. This second pass has a single purpose: verify that your fixes did not introduce **new** contradictions, inconsistencies, discrepancies or structural problems.
   - Do not replace this read with a narrower check, whatever your reason for judging the narrower check sufficient. A fix can disagree with a passage far from it, and only the whole file shows that.
   - If new incongruities are found, add them to the list of findings, fix them following the same discipline as Step 3, and re-review again until the file is clean.

5. **Verify success criteria.**
   - Confirm that all three criteria are met before saving the report:
     1. **Completeness**: Every finding is recorded as fixed, unresolved or needing no change, with the reason for what was done.
     2. **Preservation**: The fixes have not materially altered the meaning or functioning of the file contents.
     3. **Intent retention**: The intent behind the edits that triggered this review has been maintained. The edits were made for a reason, and that reason is still served.
   - If any criterion is not met, revisit the relevant fixes before saving the report.

6. **Save the report.**
   - Write the report as the Saved File section describes. Take the time from `date '+%Y-%m-%d-%H%M%S'`, and create the report's folder if it does not exist.
   - If the report cannot be written, skip Step 7 and return `Blocked` with the reason in Step 8.

7. **Run the document review.**
   - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the report saved in Step 6.
   - Follow the instruction that closes its response, using Edit on the report file only.
   - Correct wording only. Do not change any finding, its category, the passages it names, the fix applied, the status of any finding, or the status of the report.
   - Ignore any finding about a heading or field name that the layout in the Saved File section sets.
   - If the sub-agent cannot be started, or reports that it is blocked, leave the report as saved in Step 6 and say so in the final response.

8. **Return the final response as the Output section describes.**

**Decision discipline**

- If you must make assumptions: list them in the report's `Assumptions` part and keep them minimal.
- The edits were made for a reason. Restore the file's internal consistency; do not second-guess the edits themselves.
- If the congruity-reviewer cannot be started or reports that it is blocked, return that as the Output section describes. Do not run the search for incongruities yourself in its place.

**Quality/Safety constraints**

- Change only the **Target file** and the report saved in Step 6.

## Saved File (OUTPUT)

- **Path**: `<folder>/congruity-<file-name>-<YYYY-MM-DD-HHMMSS>.md`
- **Naming rule**: `<folder>` is the Archon artifacts directory when the **Target file** was taken from it, and `docs/reviews/` otherwise. `<file-name>` is the **Target file**'s name without its folder or its extension. `<YYYY-MM-DD-HHMMSS>` is the date and time of the run.
- **Written for**: a human.
- **If the file already exists**: Each run saves a new file.

**Layout**

```markdown
# Congruity Review: `<target file path>`

**Status**: [Clean: no incongruities found | Resolved: N findings, F fixed and K needing no change | Partial: N findings, M unresolved]

**File Purpose** (as understood): [1-2 sentence summary of the file's role]

---

## Findings

If incongruities were found, one row for each finding the congruity-reviewer returned, in the order it returned them, then one for each found in the re-review:

| #   | Category | Problem                          | Fix Applied                     | Reason                                            | Status  |
| --- | -------- | -------------------------------- | ------------------------------- | ------------------------------------------------- | ------- |
| 1   | [Contradiction / Inconsistency / Discrepancy / Structural problem] | [what each passage says, with the passage named inside the sentence, so that the cell shows the disagreement to a reader who does not have the file open] | [what was changed, or "None"] | [why this fix, why no change was needed, or "See Rulings Needed"] | ✅ / ⚠️ / ➖ |

A contradiction is two statements that cannot both be true. An inconsistency is statements that do not directly conflict but fail to align, such as one thing under two names. A discrepancy is a gap between what is stated and what is implied or expected. A structural problem is a problem with the file's organisation that affects how it reads as a whole, such as a section that connects to nothing around it.

✅ means fixed. ⚠️ means unresolved. ➖ means no change was needed.

If no incongruities were found:

> The file is internally consistent. No contradictions, inconsistencies, discrepancies or structural problems were detected.

---

## Rulings Needed

One entry for each unresolved finding, headed by that finding's number from the table. Each entry can be read without the table. If no finding is unresolved, write "None" in place of the entries.

- **Problem**: [the finding's Problem cell from the table, word for word]
- **Reading A**: [the reading the proposed fix relies on, in full]
- **Reading B**: [the second reading, in full]
- **What differs**: [what someone acting on the file would do differently under each]
- **Recommended**: [the reading recommended, and the reason for it]

---

## Success Criteria Verification

- [ ] **Completeness**: Every finding recorded as fixed, unresolved or needing no change, with its reason
- [ ] **Preservation**: File meaning and function not materially altered by fixes
- [ ] **Intent retention**: Original edit intent preserved

---

## Observations

- [Any observations about the file's structure, areas of particular density or risk, or suggestions for the author, only if genuinely useful]
- [If the review required multiple re-review passes, note what the secondary fixes addressed]

---

## Assumptions

<Each assumption the congruity-reviewer or this command made that affected the review, or "None".>
```

The saved file contains only the parts in the structure above. Explain a term inside the part where it first appears.

## Output (OUTPUT)

### Human-Readable Report (for humans)

Return a concise summary. Beyond the items below, repeat nothing that is in the report:

- **Status**: `Success` when the report's status is Clean or Resolved, `Partial` when it is Partial, or `Blocked` with the reason if the congruity-reviewer could not run or the report could not be written.
- **Result**: the report's status line, such as `Resolved: 3 findings, 2 fixed and 1 needing no change`.
- **Report**: the path of the saved report. Leave out this item and Result when no report was saved.
- **Document review**: what the document-reviewer's closing instruction says to tell the user, or that the review did not run.
- **Next run (only if the report's status is Partial)**: one sentence saying that the rulings, once written into the **Target file**, are edits, and that this command is then run on the file again.
- **Questions (only if the congruity-reviewer was blocked)**: its `blockers`, as a numbered list.

## Notes

- The congruity-reviewer owns how the file is read, which kinds of incongruity are looked for, and the rules for judging and fixing a finding, which its closing instruction carries. Change those in `.claude/agents/congruity-reviewer.md`, not here. The fixing itself is done by this command.
- A ruling written into the **Target file** is an edit like any other, so this command is run on the file again afterwards, with the rulings as the edits that triggered the review. Runs repeat until one leaves no finding unresolved, or the user chooses to stop.
- This command reviews a **single file** in isolation. It does not check congruity across multiple files.
- The `congruity-reviewer` and `document-reviewer` sub-agents must be present in `.claude/agents/`, or Steps 2 and 7 cannot run.
