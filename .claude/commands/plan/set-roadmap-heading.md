---
description: Read a project's build roadmap and report every row that is ready to build, with the full text of its acceptance criteria, the rows it unblocks and whether it copies an earlier row, name the first three under a fixed rule, then save the report and have the document-reviewer sub-agent read the saved report and correct its wording.
argument-hint: <roadmap-path> <prd-path> <tad-path> [survey-landscape-report-path] (required - the build roadmap, the PRD and the TAD; optional - the latest project state report in `docs/reviews/`; paths must not contain spaces)
allowed-tools: Read, Grep, Write, Edit, Agent, Bash(test:*), Bash(mkdir:*), Bash(date:*)
---

# /set-roadmap-heading: Report The Rows Ready To Build

## Philosophy (Why this exists)

A build roadmap, the table that divides the whole build into pieces of work, one to a row, has already decided what each piece of work is and what it depends on. What is left is to see which rows can start now and what each involves. This command reports that and uses no judgement of its own. It names the first three ready rows under a fixed rule that counts what the roadmap shows, and the user chooses the row.

## Invocation & Arguments (INPUT)

**Usage examples**

- `/plan:set-roadmap-heading docs/roadmap.md docs/PRD.md docs/TAD.md`
- `/plan:set-roadmap-heading docs/roadmap.md docs/PRD.md docs/TAD.md docs/reviews/survey-landscape-2026-03-30-143022.md`

**Arguments received**

- All args as a single string: `$ARGUMENTS`

**Arguments policy**

- **Mandatory**: The roadmap, PRD and TAD paths are required. If missing/invalid, stop and ask.

**Argument contract**

- Required args: `$ARGUMENTS` -- whitespace-separated file paths, in this order: the roadmap, the PRD (product requirements document), then the TAD (technical architecture document).
- Optional args: a fourth path, the latest project state report from `docs/reviews/`.
- Defaults: None. Without a project state report, the roadmap's statuses are not compared with what is built.
- Validation rules: each supplied path must be an existing, non-empty file.

**If arguments are missing/invalid**

- Stop and ask for the missing or correct path.

## Process (PROCESS)

Follow these steps in order:

1. **Validate the arguments.**
   - Split `$ARGUMENTS` on whitespace. The first path is the roadmap, the second the PRD, the third the TAD and the fourth, if present, the project state report.
   - If fewer than three paths are present, stop and ask for the roadmap, PRD and TAD paths.
   - Run `test -s <path>` on each supplied path. If any is missing or empty, stop and ask for the correct location before proceeding.

2. **Read the inputs.**
   - Read the roadmap in full, including its key, which says what each column holds.
   - If the roadmap lacks a Status, Depends on, Decisions awaited, Acceptance criteria or Pattern column, stop and say which is missing.
   - Do not read the PRD or the TAD in full. Step 4 takes from them only the passages it needs.
   - Read the project state report in full, if one was passed.

3. **Sort the rows.**
   - A row is done when its Status says "done".
   - A row is ready when its Status says "to do", every row under its Depends on is done, and its Decisions awaited says "none".
   - Every other row is waiting.

4. **Describe each ready row.**
   - The row's Acceptance criteria cell lists identifiers. For each one, search the PRD and the TAD for the identifier with Grep, the tool that finds text in files, and read the passage that states the criterion.
   - List the rows that name this row under Depends on, and say which of them would be ready once this row alone is done.
   - From its Pattern cell, say whether the row holds a new design decision, copies earlier rows, or both, and name those rows.

5. **Rank the ready rows.**
   - Put the ready rows in order by the four tests below. Apply a later test only to rows that the earlier tests leave level.
     1. The row in the earlier delivery increment comes first.
     2. The row that makes more rows ready once it alone is done comes first.
     3. The row that more rows depend on comes first.
     4. The row that sits higher in the roadmap comes first.
   - Take the first three rows, or every ready row if there are fewer. Use nothing but these tests.

6. **Compare the statuses with the project state report**, if one was passed.
   - Note each row whose Status says "to do" although the report shows its work as built, and each row whose Status says "done" although the report shows its work as not built.
   - Give the report's own words for each. Do not change the roadmap.

7. **Save the report.**
   - Write the report as the Saved File section describes, taking the time for its title from `date '+%Y-%m-%d %H:%M:%S'` and creating the `docs/options/` folder if it does not exist.

8. **Run the document review.**
   - Start the `document-reviewer` sub-agent once, using the agent spawning tool with `subagent_type|agent_type: "document-reviewer"`, and pass it two paths and nothing else: the communication standard (the project's rules for how messages and documents are written) at `.agents/reference/communication-standard.md` and the file written in Step 7.
   - Follow the instruction that closes its response, using Edit on the saved file only.
   - Correct wording only. Do not change which rows are listed, their order, a count, a status, an identifier, a slug (the short name the roadmap gives a row) or the text of an acceptance criterion, and ignore any finding about a field name that the Saved File section sets.
   - If the sub-agent cannot be started, or reports that it is blocked, leave the file as written in Step 7 and say so in the final response.

9. **Return the final response.**
   - Use the Human-Readable Report in the Output section.

**Decision discipline**

- If you must make assumptions: list them explicitly and keep them minimal.
- If blocked by missing info: stop and ask targeted questions.

**Quality/Safety constraints**

- Do not edit or create any file other than the report file. Do not change the roadmap.
- Stage nothing and commit nothing.
- Rank the ready rows by the tests in Step 5 only, and do not leave a ready row out.
- Do not reword an acceptance criterion.
- Do not produce an implementation plan or task execution checklist.

## Saved File (OUTPUT)

- **Path**: `docs/options/roadmap-heading.md`
- **Naming rule**: the name is fixed.
- **Written for**: a human.
- **If the file already exists**: Replace it.

**Layout**

Write a concise, easy-to-scan summary to the report file:

- **Title**: a first-level heading, `# Roadmap Heading: <project name>`, with the name from the roadmap's `Project Name` line, then the date and time.
- **Status**: `Success` | `Blocked`
- **First three rows**:
  - The identifiers of the first three ready rows from Step 5, in order, each with the figures that placed it: its delivery increment, the number of rows it makes ready, the number of rows that depend on it and its place in the roadmap.
  - The four tests from Step 5, in plain language, and a sentence saying that a later test is applied only to rows the earlier tests leave level.
- **Ready rows**: grouped by delivery increment, in the roadmap's order. A delivery increment is a stage of the build, and the roadmap gives each one a table of its own. If no row is ready, say so. For each row:
  - Row identifier, slug, delivery increment and place in the roadmap, counted from the top
  - What it adds, as the roadmap gives it
  - Acceptance criteria, each with its identifier and full text
  - Rows that depend on it: how many, then the rows
  - Rows that would be ready once this row alone is done: how many, then the rows
  - Pattern: a new design decision, the earlier rows it copies, or both
- **Status differences**: only when a project state report was passed.
  - Each row whose status differs from what the report shows as built, with the report's words, or `None`.

The saved file contains only the parts above. Explain a term inside the part where it first appears.

## Output (OUTPUT)

### Human-Readable Report (for humans)

Return a concise summary, and repeat nothing that is in the file:

- **Status**: `Success`, or `Blocked` with the reason if the file could not be written.
- **File**: the path of the saved report, on its own line.
- **Slug**: this reminder: `Each row has a slug, a short name that its plan files are named after. Name the slug of the row you choose in the conversation before you first run /plan:fix-position, or that command will choose a slug for you.`
- **Document review**: what the document-reviewer's closing instruction says to tell the user, or that the review did not run.
- **Project state report**: only when no project state report from `docs/reviews/` was passed. Say that the roadmap's statuses were not compared with what is built, and that passing the report's path on invocation adds that.

## Notes

- The `document-reviewer` sub-agent must be present in `.claude/agents/`, or the document review in Step 8 cannot run.
