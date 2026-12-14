---
description: Apply an adversarial plan review to the underlying plan, judging each finding against author context, checking each against the findings that earlier cycles of review and fix declined, updating the plan in place, and saving an entry for the current cycle in the fix log that records every fix applied and every finding declined.
argument-hint: <plan-review-filepath> (required - path to the review file)
allowed-tools: Read, Write, Edit, Grep, Glob, Bash(test:*)
---

# /plan-review-fix: Apply Plan Review With Author Judgment

## Philosophy (Why this exists)

The reviewer surfaces possible gaps; the author decides what is actually a gap, what cure (the review's word for the fix to a gap) preserves the plan's goal, and what goes on the page. This command exists to preserve that asymmetry through the fix loop (the repeated rounds in which a review finds gaps and a fix pass answers them), accepting the reviewer's search power without delegating the author's judgment. A fix pass succeeds when the next review would find only findings this pass could not have anticipated. The fix log, the file in which each fix pass records what it applied and what it declined, is the record kept from one cycle (one round of review and fix) to the next. It lets successive fix passes recognise a finding raised again and stop degrading the plan by cutting out what it promised. `Zero findings` is a signal that something is being suppressed, not a target; a plan that delivers its value proposition (what the plan promises, shortened to value-prop) with an accepted, documented limitation can beat a plan that closes a gap by cutting the feature out. A cure that cuts out something the plan promises is what the review calls value-prop-amputating.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/plan-review-fix docs/reviews/add-user-authentication-plan-review.md`
- `/plan-review-fix docs/reviews/detect-pdf-table-plan-plan-review.md`

**Arguments received**

- Argument (the text typed after the command's name, which is put here when the command runs): `$ARGUMENTS`

**Arguments policy**

- **Mandatory when a person runs the command by hand**: `$ARGUMENTS` is required. A workflow run does not use it; Step 1 says where that run finds the review.

**Argument rules**

- Required arguments: `$ARGUMENTS` = path to the plan review file produced by `/plan:plan-review`.
- Optional arguments: None.
- Validation rules:
  - `$ARGUMENTS` must be a path to an existing readable file.
  - `$ARGUMENTS` must end in `.md`.

**If arguments are missing/invalid**

- If `$ARGUMENTS` is absent, stop and ask for the review file path.
- If `$ARGUMENTS` does not exist or is unreadable, stop and ask for a valid path.

## Process (PROCESS)

Follow these steps in order:

1. **Validate the review file.**
   - Capture the artifacts directory (the folder Archon, the tool that can run this command as one step of a workflow, gives that run for its files; `$ARTIFACTS_DIR` is empty when a person runs the command by hand) into a shell variable, a named value the shell keeps: `DIR="$ARTIFACTS_DIR"`.
   - If `$DIR` is non-empty, confirm the review exists with `test -f "$DIR/plan-review.md"` (Archon workflow context); the review source is `$DIR/plan-review.md`.
   - Otherwise, confirm the review exists with `test -f "$ARGUMENTS"` (a person ran the command by hand); the review source is `$ARGUMENTS`.
   - If the check fails, stop: when run by hand, ask for a valid path; under Archon, report the missing review input and halt.

2. **Read the review in full.**
   - Read the review source from top to bottom.
   - Extract the Recommended Action from the Findings Summary: one of `PASS` (the plan needs no further round of fixes), `ITERATE` (it needs another round of fixes) or `RE-SCOPE` (what the plan covers must be redrawn before another round).
   - Extract per-category findings and per-finding fields (Affected claim, Evidence, Prior rejection?, Removal considered?, Cure, Cure audit, Value-prop-amputating?), plus any uncategorised observations.
   - If `$DIR` is empty, extract the `**Plan reviewed**` header to identify the plan filepath; if the header is missing, stop and ask the User for it. Under Archon the plan filepath is fixed at `$DIR/plan.md`, so this extraction is skipped.

3. **Read the plan and the fix log in full.**
   - If `$DIR` is non-empty, read the plan from `$DIR/plan.md`; otherwise read the plan filepath extracted in Step 2.
   - If the fix log exists at the path the Saved File section gives, read every prior-cycle entry in it.

4. **Check the Recommended Action before going on.**
   - If **PASS**: the fix loop is not the normal path after a PASS verdict. Stop and confirm with the User before proceeding. If the User declines, report the status `Gated on PASS` (stopped because the review passed the plan) and stop.
   - If **RE-SCOPE**: stop. Surface the review's structural findings to the User with your assessment of what re-scope would entail (redefined Problem Statement, split into companion plans, part of the work put off to a later version). Do not apply fixes to a plan that needs restructuring. Report the status `Gated on RE-SCOPE`.
   - If **ITERATE**: proceed.

5. **Determine cycle count and check for convergence failure (the same kinds of finding returning cycle after cycle).**
   - If the fix log exists, the cycle count is one more than the highest cycle number recorded there.
   - If there is no fix log, `cycle count = 1` unless the User states otherwise.
   - If cycle count ≥ 3 and material findings persist across the same categories that raised findings on prior cycles, surface the pattern to the User before applying fixes: which categories keep coming back, which cures keep causing new findings elsewhere. Convergence is not guaranteed by iteration alone. Wait for explicit instruction from the User before continuing. If the User does not tell you to continue, report the status `Gated on convergence failure` and stop.

6. **Process each finding against author context.**
   - For every finding in the review, and every uncategorised observation, apply these in order:
     - **Check the fix log first.** If the fix log records this class as declined on a prior cycle, do not reject again by default. Re-read the prior rejection's cited evidence and name what has changed: new evidence, new context, or nothing. `Nothing changed and I'm rejecting again` is a signal to surface the pattern to the User, not to reject silently.
     - **Audit the observation** against your context, separately from the proposed cure. A correct observation can come paired with a wrong cure. Reject findings your context shows are not actually gaps, and cite specific evidence (Problem Statement clause, existing code that already handles it, prior decision, instruction from the User). Accept the rest.
     - **Audit the proposed cure** against the Problem Statement. If it removes a promised capability, the cure is wrong even when the observation is right. Either propose an alternative that preserves the goal (enforcing it in a different layer, one of the levels the code is arranged in; a companion plan; a follow-up limited to that gap) OR surface the conflict to the User with the trade-off laid out. Do not unilaterally pick a value-prop-amputating cure.
     - **Honour the removal-first discipline.** Every finding carries a `Removal considered?` field. If the review marks removal as the cure, apply it. If the review proposed an additive cure with removal rejected, verify the rejection reason against your context: if removal resolves the finding without cost to the Problem Statement, override to removal. If removal was marked not applicable, verify the finding is genuinely about a missing item and not a misapplied classification. The loop's default bias runs additive; the reviewer having considered removal does not relieve the author of the same consideration.
     - **Do not accept `out of scope` framing without evaluating it.** State what the adjacent work would take, whether it is tractable, whether it warrants its own plan. Declining is a decision; record it in the fix log as one, with that assessment as its evidence.
     - **Optimise for `preserved the goal AND closed the gap`.** Clearing the reviewer's list is not the objective.

7. **Apply accepted fixes to the plan in place.**
   - Before writing a fix, confirm against the code everything the fix states about it: each file, symbol, signature, command and behaviour it names. Use `Read`, `Grep` or `Glob` (the tools that read a file, search files for a piece of text, and find files by name), as the review does for what the plan cites. A fix is new plan text that no review has read, so do not write a claim about the code from memory. Where a claim cannot be confirmed (an external service, a file not in the repository), say so in the plan beside the claim.
   - Use the `Edit` tool (Claude's tool for changing the text inside a file) on the plan file to make each change.
   - Track each applied change as either a **material fix, additive** (substantive plan change that adds a task, test, rule, guard, capability, or handling for an unusual case), a **material fix, removal** (substantive plan change that removes an input, rule, piece of supporting structure, or other unjustified element the finding attached to), or a **cosmetic fix** (narrative or precision cleanup: stale references, count mismatches, formatting).

8. **Check the plan against the original Feature Description and Problem Statement (the anchor-check).**
   - Re-read the Feature Description and Problem Statement as they stood at the start of the plan (before any fix cycle touched them), not as they read after this cycle's edits. The changes the fix log records as applied show what earlier cycles altered in them. If their original wording cannot be established, tell the User and compare against the current text.
   - Confirm the current plan still promises every capability those original statements promised.
   - Per-finding checks catch a single fix cutting out a promise; this catches cumulative drift across cycles.
   - If a cumulative drift has removed a promise, surface the drop to the User before finalising and either restore the promise or record the removal as a value-prop-amputating conflict awaiting decision.

9. **Update the plan's own bookkeeping.**
   - Re-check Feature Metadata (complexity, systems affected).
   - Re-check the RUNTIME ENVIRONMENT section, the part of the plan that lists what the feature needs from the machine it runs on. Every fix that added or removed a subprocess call (the code starting a separate program), a web address the code calls, a file or folder outside the repository, an environment variable (a named setting the machine passes to the program), a credential, or a background service must be reflected there, with the line that installs or sets it up given a fixed version, or removed, to match.
   - Re-check the Confidence Score.
   - Re-check the Quality Criteria checklists (Context Completeness, Implementation Ready, Pattern Consistency, Information Density).
   - Update every item that material fixes have changed. Stale bookkeeping after a fix pass erodes trust in later reviews.

10. **Add this cycle's entry to the fix log.**
    - Write the entry as the Saved File section describes.
    - Record every fix applied in Step 7, and every finding you declined or cure you refused. Do not silently drop findings.
11. **Prepare the report for the User.**
    - Use the Human-Readable Report in the Output section.

**Decision discipline**

- Neither side of the loop is generically deficient: the reviewer sees ways the plan can fail that you may have blind spots on; you carry constraints they cannot see. The asymmetry is what makes the loop useful. Use the reviewer to expand your search, not to replace your judgment.
- If a cure is value-prop-amputating, stop and ask the User with the trade-off laid out; do not decide.
- If assumptions are unavoidable, list them explicitly and keep them minimal.

**Quality/Safety constraints**

- Do not modify files other than the plan referenced by the review and the fix log.
- Do not rewrite, reorder, or delete prior fix log entries; append only.
- Do not accept a value-prop-amputating cure without the User's confirmation.
- Do not report a fix as applied if the corresponding edit was not written to the plan.

## Saved File (OUTPUT)

- **Path**: `$DIR/plan-fix-log.yaml` when a workflow runs the command, which is when `$DIR` is non-empty in Step 1. `docs/reviews/<plan-name>-plan-fix-log.yaml` when a person ran the command by hand.
- **Naming rule**: `<plan-name>` is the plan's file name without its folder or its `.md` ending.
- **Written for**: a later command.
- **If the file already exists**: Add this cycle's entry to the end of `cycles`.

**Layout**

A single structured block that a later run can read without conversation context. Each run adds one entry to `cycles`. Write `[]` for `applied` or `declined` when the cycle has none.

```yaml
plan: # path of the plan the log belongs to

cycles:
  - cycle: # this cycle's number
    review_file: # path of the review this cycle answered
    recommended_action: # PASS | ITERATE, from the review
    convergence_signal: # none | the categories that keep returning
    anchor_check: # preserved | the promises found dropped
    bookkeeping_updated: # which of Feature Metadata, RUNTIME ENVIRONMENT, Confidence Score and Quality Criteria checklists changed, or none

    applied:
      # One entry for each fix applied to the plan
      - finding: # the finding's category and index, as the review numbers it (e.g., "7.2")
        finding_class: # one-line description of the finding
        kind: # material fix, additive | material fix, removal | cosmetic fix
        change: # what was added, changed or removed, and where in the plan

    declined:
      # One entry for each finding declined or cure refused
      - finding: # the finding's category and index, as the review numbers it
        category: # the finding's category
        finding_class: # one-line description of the finding
        evidence_cited: # what supported the decision
        decision: # one of the four values below
        # rejected: the finding is not a gap
        # cure refused: the gap is real, and the proposed cure was not applied
        # deferred: the gap is real, and is left for later work
        # out-of-scope: the gap belongs to work outside this plan
```

## Output (OUTPUT)

### Human-Readable Report

Return the following in plain language at a 16-year-old reading level. Beyond the items below, repeat nothing that is in the fix log:

- **Status**: `Success` | `Blocked` | `Gated on PASS` | `Gated on RE-SCOPE` | `Gated on convergence failure`. Give the reason with `Blocked`, including when the fix log could not be written.
- **File**: the path of the fix log, or `not written` if the command stopped at one of its checks.
- **Fixes**: the number of fixes applied and the number of findings declined.
- **Verdict**: when this run changed the plan, say that the review's Recommended Action described the plan as it was before these fixes and no longer applies, and that the changed plan has no verdict until `/plan:plan-review` runs again. Leave out this item when the plan was not changed.
- **Assumptions**: each assumption made, or `None`.
- **Questions (only if the command stopped at one of its checks, was blocked, or a value-prop-amputating conflict awaits the User's decision)**: numbered list, with the trade-off laid out for each conflict.

## Notes

- Run after `/plan:plan-review`, and run `/plan:plan-review` again afterwards: the loop ends with a review, never with a fix pass. The next review reads the findings the fix log records as declined. It raises a finding recorded as `rejected` again only on new evidence or a fault in the evidence cited, and it lists a gap recorded as `cure refused`, `deferred` or `out-of-scope` as a known gap without counting it.
- The plan and the fix log last from one cycle to the next; the review file is regenerated each cycle.
- `Gated on PASS` is normal: a PASS verdict means the fix loop is skipped unless the User explicitly wants to iterate on cosmetic drift.
