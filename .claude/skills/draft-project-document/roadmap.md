# Draft project document: roadmap

This file holds what is specific to drafting a build roadmap. A build roadmap is a table that divides the whole build of an application into pieces of work, one piece to a row, each row below the rows it depends on. It is written from the PRD (product requirements document), which sets out what the application must do, and the TAD (technical architecture document), which sets out how the application will be built. The `draft-project-document` skill, a saved set of instructions that the user starts by name, reads this file and refers to its sections by name.

The roadmap shows that every requirement in the PRD and the TAD has a row that must meet it.

## Arguments

- When the user starts the skill, they type the document type, here `roadmap`, and nothing after it.
- Validation rules:
  - If anything is typed after the document type, stop and report that a roadmap takes no paths.

## Task

- Read the template, the blank roadmap that the skill copies, at `roadmap-template.md` in this skill's folder.
- Read `docs/PRD.md` and `docs/TAD.md`.
- Write the roadmap to `docs/roadmap.md` under the current working directory.

## What to take from each input

- **Template**: note the heading block (the lines at the top that give the project's name, the two source documents and the date, with the paragraphs and list under them), the column headings of the table, and the key, which says what each column holds.
- **PRD**: build these lists, each entry with the identifier the PRD gives it.
  - _Features_: every feature the PRD puts in scope.
  - _Acceptance criteria_: every acceptance criterion, a testable statement that must be true before a feature counts as finished.
  - _NFRs_: every NFR (non-functional requirement), a requirement on how well the application works, such as its cost, its speed or its accessibility.
- **TAD**: note these things.
  - The delivery increments it proposes and their order. A delivery increment is a stage of the build that leaves something a named audience can use.
  - How it organises the code. A slice is a folder of its own in which one feature's code sits.
  - Whether it keeps the code in one repository or more. A repository is a store of code with its history.
  - Each acceptance criterion it gives, with its identifier.
- **PRD and TAD**: build an _open decisions_ list of every decision that either document records as not yet made, each with the identifier that document gives it, if it gives one.

## Points to settle before writing

Determine each of the following from the PRD and the TAD.

- Whether the TAD proposes delivery increments. If not, stop and ask how to group the rows.
- Whether the TAD organises the code in slices, one for each feature, and shares code only when several slices use it. If not, stop and ask how to recognise a shared part.
- Whether the TAD gives acceptance criteria. If not, stop and ask whether to wait until it does.
- Whether every feature, acceptance criterion and NFR in the PRD, and every acceptance criterion in the TAD, has an identifier that a row can cite. If not, stop and ask how the roadmap should refer to each one that has none.

## Drafting

1. **Create the file from the template.**
   - Run `mkdir -p docs`.
   - Run `cp .claude/skills/draft-project-document/roadmap-template.md docs/roadmap.md`.
   - Run `diff` between the template and the new file and confirm no differences. If the copy failed or differs, stop and report.
2. **Divide the build into rows.** Work this out in full before writing any row into the file.
   - A row is the largest piece of work that is still one thing. Work is one thing when it delivers one result and its parts would later be changed together. For work that belongs to a feature, the result is something a user can do and check. For a shared part, which is defined below, the result is something that later rows are built on. Several things of the same kind, built in the same place and in the same way for one feature or one shared part, are one thing.
   - A feature's work is not split by layer, such as one row for its logic and another for the screen that shows it, except in one of the cases below. A layer on its own gives a user nothing to check, and the row for the next layer cannot start until the first is done, so the split adds a row and saves no time.
   - Put part of one thing in a row of its own only in the cases below:
     - **A shared part.** A shared part is something that belongs to no one slice and that the slices are built on, such as code they all call or a log they all write to. It gets a row of its own, and no row that works in a slice builds it or changes it. Parts that the TAD places in the same folder outside every slice are one shared part and share a row, unless another of these cases separates them. Data or code that belongs to one slice, and that another slice only reads or calls, is not a shared part: the row that uses it depends on the row that builds it.
     - **Work that waits on an open decision.** It gets a row of its own, so that the work which does not wait on the decision can be built without it.
     - **More than one new design decision.** A design decision is a choice about how a part of the application is built. It is new when no row that this row depends on, directly or through other rows, gives an example of how to build it. An earlier row gives an example when it builds something in the same way, even where the thing built is different. The first pop-up box in an application is a new design decision, and the second is not. A row holds at most one, so each further new design decision goes in a row of its own, with the work that needs it.
     - **Parts needed at different points in the build.** Sometimes another row needs one part of the work before it can be built, and a second part of the work can be built only after that row. The part needed early then goes in a row before the other row, and the part that must wait goes in a row after it. Stored settings are an example: an early feature reads them, while the screen for changing them shows settings for features built much later. Where the other row belongs to a different feature whose result needs the early part, the early part may go in that row instead. Copying another row's design is not a reason to wait for it: where a part would wait only to copy another row's design, keep the work in one row, build it first, and let the other row copy it.
     - **Work in more than one delivery increment.** The part that the TAD places in a later increment goes in a row in that increment.
     - **Work in more than one repository.** A row is built and merged in one repository, so where the TAD keeps the application's code in more than one, the part in each gets a row of its own.
   - Every row must be the first row to prove an acceptance criterion from the PRD or the TAD, or the first row to list a standing criterion. _Write the rows into the file_ defines a standing criterion.
   - A row that builds part of a feature must also be the first row to prove at least one of that feature's acceptance criteria in the PRD. The exception is a row that one of the cases above keeps apart from every row that proves one of that feature's acceptance criteria.
   - Where a row cannot meet these rules however the work is divided, or holds work that no acceptance criterion in the PRD or the TAD tests, record the row and that work for the report.
3. **Order and number the rows.**
   - Place each row in the delivery increment its work belongs to, and keep the increments in the TAD's order.
   - Place each row below every row it depends on, as the key's Depends on entry describes.
   - Give each row an identifier, `ro001`, `ro002` and so on, once across the whole roadmap, from the top.
4. **Write the rows into the file** with Edit.
   - Fill in the lines of the heading block. Leave the paragraphs and the list under them as the template gives them.
   - Give each delivery increment a heading and a table of its own, copied from the template's, and name the increment as the TAD names it. Keep the key once, below the last table, as the template gives it.
   - Fill every cell of every row as the key describes. Write "none" in a cell that has nothing to list, except under Pattern, which is never empty. The key leaves these points to you:
     - **Status**: "to do".
     - **Decisions awaited**: take each decision from the open decisions list. Where you name a decision yourself, use the same words on every row that waits on it.
     - **Acceptance criteria**: list every acceptance criterion in the PRD and the TAD on one row, except a standing criterion.
     - **Standing criteria**: a standing criterion is an acceptance criterion that must stay true as later rows are built, such as one that says every test passes on a large set of data.
     - **NFRs**: list an NFR on every row it applies to, even where an acceptance criterion on the row already names it.
     - **Pattern**: give each new design decision a tag, numbered `new01`, `new02` and so on in the order the rows run down the roadmap.

## Checks

- Start one sub-agent, in the foreground, using the agent spawning tool with `subagent_type|agent_type: "general-purpose"`.
- Pass it the paths `docs/roadmap.md`, `docs/PRD.md` and `docs/TAD.md`, and the text under _Instructions for the sub-agent_ below, word for word.
- Fill the last line of those instructions. If you asked the user a question under _Points to settle before writing_, put each question and the user's answer there, word for word. If you asked none, put "None".
- Pass it nothing else from the conversation, and do not pass it this file.
- Fix each failure the sub-agent reports with the smallest edit that clears it, following _Drafting_. If a failure cannot be fixed without changing what the PRD or the TAD says, leave it and report it.
- The skill calls for these checks after the draft is written and again at later steps. Run them only after the draft is written, and not again unless the user asks.

### Instructions for the sub-agent

You are checking a build roadmap against the two documents it was drafted from. The first path is the roadmap. The second is the PRD (product requirements document), which says what the application must do. The third is the TAD (technical architecture document), which says how it is built. Read all three in full. The key at the end of the roadmap says what each column holds.

Run every check below. Change no file. Reply with one line for each check: its number, then either "pass" or every failure, each naming the row and the criterion, NFR, feature or decision concerned.

Below the checks are the questions that the roadmap's drafter put to the user, with the user's answers. An answer replaces what a check says on the point the answer settles, such as how the rows are grouped, or how the roadmap refers to something the PRD or the TAD gives no identifier. Where no answer touches a check, apply the check as written.

1. Every acceptance criterion in the PRD and the TAD is listed in the roadmap, and every feature in the PRD is listed under Features on at least one row.
2. Every cell of every row holds what the key says its column holds. Go through the key one column at a time, and name the row and the column for each failure.
3. Every row lists under Acceptance criteria at least one acceptance criterion, or lists under Standing criteria a criterion that no row above it lists.
4. For every feature a row names under Features, at least one of these is true of the row:
    - It lists under Acceptance criteria at least one of that feature's acceptance criteria in the PRD.
    - It lists another feature's acceptance criterion under Acceptance criteria, and the result under its What it adds needs this feature's work.
    - It differs, in one of the ways below, from each row that lists one of that feature's criteria. In the list, the other row means each such row in turn.
      - It sits in a different increment or repository from the other row.
      - It waits on a decision that the other row does not wait on.
      - Both it and the other row hold a new design decision tag under Pattern.
      - A third row depends on whichever of the two sits higher in the roadmap, and whichever sits lower depends on that third row.
5. Where the TAD keeps the code in more than one repository, all of each row's work sits in one of them.
6. The roadmap has one table for each delivery increment the TAD proposes, in the TAD's order, and each row sits in the table of the increment the TAD places its work in. A delivery increment is a stage of the build that leaves something a named audience can use.
7. Every table has every column the key lists, every status is "to do", the row identifiers run from `ro001` in order down the roadmap, and no text in square brackets remains.

Questions put to the user, and the user's answers: [each question and its answer, or "None"]

## Protected structure

The protected structure is what the skill's document review may not change. Here it is the text the template supplies: the heading block's paragraphs and list, the column headings and the key. It is also every identifier and statement a cell takes from the PRD or the TAD. Ignore any finding the document review makes there, and do not report it.

## Additions to the judgement list

The skill has you keep a judgement log, a running record of each judgement you make while drafting, and compiles a numbered judgement list for the user from it. Add one item to that list for each of these:

- each point you determined under _Points to settle before writing_, with its answer
- each place where the PRD and the TAD left it to you whether work is one thing: work you kept in one row that could have been two, and work you split that could have been one
- each part you treated as a shared part
- each new design decision, with its tag, saying what it is
- each acceptance criterion you treated as a standing criterion
- each open decision you named yourself because neither document identifies it

## Additions to the report

The skill's report to the user has fields named What you did, Check results and Could not be determined. Add to them as follows.

- Under **What you did**, add the number of delivery increments and the number of rows.
- Under **Check results**, add one plain sentence for each check, stating that it passed or what failed and what you changed. Say that the checks ran once and were not run again after the fixes. Do not give the checks a mark or a rating.
- Under **Could not be determined**, name each failure you left, and each open decision with the rows that wait on it. Name also each row you recorded for the report under _Drafting_, and the work concerned. If one of the cases under _Divide the build into rows_ keeps the row apart, name that case. Say which document should gain an acceptance criterion for that work before the roadmap is used: the PRD where the criterion would describe something a user can do and check, and the TAD otherwise.

## Limits

- Take every feature and NFR from the PRD, and every acceptance criterion from the PRD or the TAD. Add none, and reword none.
- Do not settle an open decision.
- Do not add, remove, rename or reorder the template's columns.
- Do not write any code; draft the roadmap only.

## Notes

- The template is read from this skill's folder, so it travels with the skill.
