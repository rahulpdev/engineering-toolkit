# Draft project document: roadmap

This file holds what is specific to drafting a build roadmap. A build roadmap is a table that divides the whole build of an application into pieces of work, one piece to a row, each row below the rows it depends on. It is written from the PRD (product requirements document), which sets out what the application must do, and the TAD (technical architecture document), which sets out how the application will be built. The `draft-project-document` skill, a saved set of instructions that the user starts by name, reads this file and refers to its sections by name.

Each row is later built from one feature plan, the written plan an AI agent follows to build it. The roadmap tells the writer of that plan what the row covers, what it must satisfy and what must be done before it. It also shows that every requirement in the PRD has a row that must meet it. The template, the blank roadmap that the skill copies, sets the structure.

## Arguments

- When the user starts the skill, they type the document type, here `roadmap`, and nothing after it. A roadmap takes no paths, because the PRD and the TAD are its only sources.
- Validation rules:
  - If anything is typed after the document type, stop and report that a roadmap takes no paths.

## Task

- Read the template, `roadmap-template.md` in this skill's folder.
- Read `docs/PRD.md` and `docs/TAD.md`.
- Write the roadmap to `docs/roadmap.md` under the current working directory.

## What to take from each input

- **Template**: note the heading block (the lines at the top that give the project's name, the two source documents and the date, with the paragraphs and list under them), the twelve column headings of the table, and the key, which says what each column holds.
- **PRD**: build three lists, each entry with the identifier the PRD gives it.
  - _Features_: every feature the PRD puts in scope.
  - _Acceptance criteria_: every acceptance criterion, a testable statement that must be true before a feature counts as finished.
  - _NFRs_: every NFR (non-functional requirement), a requirement on how well the application works, such as its cost, its speed or its accessibility.
- **TAD**: note the delivery increments it proposes and their order. A delivery increment is a stage of the build that leaves something a named audience can use. Note how the TAD organises the code, each part that belongs to no one slice and that the slices are built on, and what the TAD says each such part must do. A slice is a folder of its own in which one feature's code sits.
- **PRD and TAD**: build an _open decisions_ list of every decision that either document records as not yet made, each with the identifier that document gives it, if it gives one.

## Points to settle before writing

Determine each of the following from the PRD and the TAD:

- Whether the TAD proposes delivery increments.
- Whether the TAD organises the code in slices, one for each feature, and shares code only when several slices use it. The rule for shared parts under _Drafting_ relies on this.
- Whether the PRD gives every feature, acceptance criterion and NFR an identifier that a row can cite.

If the answer to a point is no, the point is not settled, and the skill has you ask the user before writing:

- If the TAD proposes no delivery increments, ask how to group the rows.
- If the TAD does not organise the code in slices, ask how to recognise a shared part.
- If the PRD leaves a feature, acceptance criterion or NFR without an identifier, ask how the roadmap should refer to it.

## Drafting

1. **Create the file from the template.**
   - Run `mkdir -p docs`.
   - Run `cp .claude/skills/draft-project-document/roadmap-template.md docs/roadmap.md`.
   - Run `diff` between the template and the new file and confirm no differences. If the copy failed or differs, stop and report.
2. **Divide the build into rows.** Work this out in full before writing any row into the file.
   - A row is the largest piece of work that is still one thing. Work is one thing when it delivers one result that a user, or a later row, can use, and when its parts would later be changed together. Several things of the same kind, built in the same place and in the same way, are one thing.
   - Every row must stand on its own: once it is done, a user or a later row can use it, and it can be shown to work.
   - Put part of one thing in a row of its own in three cases only:
     - **A shared part.** A shared part is something that belongs to no one slice and that the slices are built on, such as code they all call or a log they all write to. It gets a row of its own, and no row that works in a slice builds it or changes it. Data or code that belongs to one slice, and that another slice only reads or calls, is not a shared part: the row that uses it depends on the row that builds it.
     - **Work that waits on an open decision.** It gets a row of its own, so that the work which does not wait on the decision can be built without it.
     - **More than one new design decision.** A design decision is a choice about how a part of the application is built. It is new when no row that this row depends on, directly or through other rows, builds something of the same kind. The first pop-up box in an application is a new design decision, and the second is not. A row holds at most one, so each further new design decision goes in a row of its own, with the work that needs it.
   - Give no row to work for which the PRD and the TAD hold no statement that would show it works. Put that work in the row whose result needs it, so that the statements listed against that row show it works.
3. **Order and number the rows.**
   - Place each row in the delivery increment its work belongs to, and keep the increments in the TAD's order.
   - Place each row below every row it depends on. A row depends on another row when it relies on something that row produces: its code, its stored data or a decision it settles. A row that takes an earlier row's work as its example depends on that row.
   - Number the rows once across the whole roadmap, from the top.
4. **Write the rows into the file** with Edit.
   - Fill in the three lines of the heading block. Leave the paragraphs and the list under them as the template gives them.
   - Give each delivery increment a heading and a table of its own, copied from the template's, and name the increment as the TAD names it. Keep the key once, below the last table, as the template gives it.
   - Fill every cell of every row as below. Write "none" in a cell that has nothing to list.
     - **Row**: the number.
     - **Slug**: a name for the row of two or three words in kebab-case, such as `job-queue`. Give no two rows the same slug.
     - **Status**: "to do".
     - **Depends on**: every earlier row the row depends on, by number. Leave none out because it sits higher in the table. Rows are not always built from the top down, so a row's place does not stand in for an entry here.
     - **Decisions awaited**: every entry on the open decisions list that the row waits on. Use the identifier the PRD or the TAD gives the decision. Where neither gives one, name the decision in a few words and use the same words on every row that waits on it.
     - **Acceptance criteria**: list every acceptance criterion in the PRD against exactly one row, the row where it can first be proven in full. A standing criterion, which the next entry defines, is the exception and does not go in this column.
     - **Standing criteria**: a standing criterion is an acceptance criterion that must stay true as later rows are built, such as one that says every test passes on a large set of data. List it in this column only: against the row where its test is first written, and against every later row where it must still hold.
     - **NFRs**: list every NFR against each row it applies to, even where an acceptance criterion already names it.
     - A row with nothing in the Acceptance criteria, Standing criteria and NFRs columns has nothing to show that it works. Cite in its Acceptance criteria column a statement from the TAD that says what the row's work must do, with the TAD section it comes from. A row that builds a shared part most often needs this, because the PRD describes what users see and a shared part has no user.
     - **Features**: the features in the PRD that the row builds, or "shared" for a row that builds a shared part. Every feature in the PRD must appear against at least one row.
     - **Follows**: the earlier rows that build a part of the same kind as this row builds, and so give this row an example to follow.
     - **New design decision**: the row's new design decision, named in a few words. A row may have an entry in both this column and Follows, but never "none" in both: work that makes no new design decision must be following something.
     - **What it adds**: the one result that a user or a later row can use once the row is done.

## Checks

A sub-agent, a separate agent that has not seen the conversation, runs the checks on the finished draft.

- Start one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "general-purpose"`.
- Pass it three paths, `docs/roadmap.md`, `docs/PRD.md` and `docs/TAD.md`, and the text under _Instructions for the sub-agent_ below, word for word.
- Fill the last line of those instructions. If you asked the user a question under _Points to settle before writing_, put each question and the user's answer there, word for word. If you asked none, put "None".
- Pass it nothing else from the conversation, and do not pass it this file.
- Fix each failure the sub-agent reports with the smallest edit that clears it, following _Drafting_. If a failure cannot be fixed without changing what the PRD or the TAD says, leave it and report it.
- The skill calls for the checks under this section at more than one point. For a roadmap they run after the draft is written and before the skill's document review, the step in which a separate reviewing agent reads the finished roadmap against the project's communication standard. Do not start the sub-agent again unless the user asks.

### Instructions for the sub-agent

You are checking a build roadmap against the two documents it was drafted from. The first path is the roadmap. The second is the PRD (product requirements document), which says what the application must do. The third is the TAD (technical architecture document), which says how it is built. Read all three in full. The key at the end of the roadmap says what each column holds.

Run every check below. Change no file. Reply with one line for each check: its number, then either "pass" or every failure, each naming the row and the criterion, NFR, feature or decision concerned.

Below the checks are the questions that the roadmap's drafter put to the user, with the user's answers. An answer replaces what a check says on the point the answer settles, such as how the rows are grouped, or how the roadmap refers to something the PRD gives no identifier. Where no answer touches a check, apply the check as written.

1. Every acceptance criterion in the PRD is listed in the roadmap, under Acceptance criteria or under Standing criteria.
2. No acceptance criterion is listed under Acceptance criteria on more than one row, and none listed under Standing criteria is also listed under Acceptance criteria.
3. Every NFR in the PRD is listed under NFRs on at least one row.
4. Every feature in the PRD is listed under Features on at least one row, and every Features cell holds features from the PRD or the word "shared".
5. Every criterion, NFR and feature the roadmap lists exists in the PRD, except a statement under Acceptance criteria that cites the TAD. Each such statement matches what the TAD says at the place cited.
6. No row says "none" under Acceptance criteria, Standing criteria and NFRs together.
7. Every row named under Depends on sits above the row that names it.
8. Every row named under Follows sits above the row that names it, and the row that names it depends on it, directly or through other rows.
9. No row says "none" under both Follows and New design decision, and no row lists more than one new design decision.
10. Every entry under Decisions awaited is a decision that the PRD or the TAD records as not yet made.
11. The roadmap has one table for each delivery increment the TAD proposes, in the TAD's order. A delivery increment is a stage of the build that leaves something a named audience can use.
12. Every table has the twelve columns the key lists, every cell is filled, every status is "to do", and no text in square brackets remains.
13. Every slug is two or three words in kebab-case, and no two rows share a slug.

Questions put to the user, and the user's answers: [each question and its answer, or "None"]

## Protected structure

The protected structure is what the skill's document review may not change. Here it is the text the template supplies: the heading block's paragraphs and list, the column headings and the key. It is also every identifier and statement a cell takes from the PRD or the TAD. Ignore any finding the document review makes there, and do not report it.

## Additions to the judgement list

The skill has you keep a judgement log, a running record of each judgement you make while drafting, and compiles a numbered judgement list for the user from it. Add one item to that list for each of these:

- each point you determined under _Points to settle before writing_, with its answer
- each place where the PRD and the TAD left it to you whether work is one thing: work you kept in one row that could have been two, and work you split that could have been one
- each part you treated as a shared part
- each new design decision you named
- each acceptance criterion you treated as a standing criterion
- each statement you cited from the TAD under Acceptance criteria
- each open decision you named yourself because neither document identifies it

## Additions to the report

The skill's report to the user has fields named What you did, Check results and Could not be determined. Add to them as follows.

- Under **What you did**, add the number of delivery increments and the number of rows.
- Under **Check results**, add one plain sentence for each of the thirteen checks, stating that it passed or what failed and what you changed. Say that the checks ran once and were not run again after the fixes. Do not give the checks a mark or a rating.
- Under **Could not be determined**, name each failure you left, and each open decision with the rows that wait on it.

## Limits

- Take every feature, acceptance criterion and NFR from the PRD. Add none, and reword none. The one exception is a statement cited from the TAD under Acceptance criteria, as _Drafting_ describes.
- Do not settle an open decision. List it against the rows that wait on it.
- Do not add, remove, rename or reorder the template's columns.
- Do not write a feature plan or any code; draft the roadmap only.

## Notes

- The template is read from this skill's folder, so it travels with the skill.
- The key in the roadmap tells the checking sub-agent what each column holds, so the sub-agent is passed no file but the roadmap, the PRD and the TAD.
