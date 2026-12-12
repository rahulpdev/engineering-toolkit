# Build Roadmap

**Project Name:** [Project name]
**Drafted from:** the PRD (product requirements document) at [path of the PRD] and the TAD (technical architecture document) at [path of the TAD]
**Date drafted:** [YYYY-MM-DD]

This roadmap divides the whole build into pieces of work, one to a row. The order of the rows is not an order of priority. The key at the end says what each column holds.

These changes to the build change this roadmap:

- A decision that a row waits on is made. Remove it from that row's Decisions awaited column.
- A shared part must change. Add a row for the change.
- Helper code that one slice wrote for itself is needed by a third slice. Add a row that moves the code into a shared part.

A slice is a folder of its own in which one feature's code sits. A shared part belongs to no one slice, and the slices are built on it.

## Increment [number]: [the increment's name in the TAD]

| Row | Slug | Status | Depends on | Decisions awaited | Acceptance criteria | Standing criteria | NFRs | Features | Pattern | What it adds |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [row identifier] | [slug] | to do | [rows, or "none"] | [decisions, or "none"] | [criteria, or "none"] | [criteria, or "none"] | [NFRs, or "none"] | [features, or "shared"] | [rows, a new tag, or both] | [the result] |

## Key

- **Row**: the row's identifier, such as `ro001`. It identifies the row and never changes, and other rows refer to a row by it. A row added after the roadmap was drafted takes the next unused identifier, so the identifiers do not always run in order down the table.
- **Slug**: a name for the row of two or three words in kebab-case, such as `job-queue`. No two rows share a slug. It names the files and the branch made for the row's work.
- **Status**: "to do" or "done". A row is done only when every acceptance criterion listed against it is fully true.
- **Depends on**: every earlier row this row relies on for its code, its stored data, a decision that row settles or an example of how to build its work, or "none".
- **Decisions awaited**: every decision that the PRD or the TAD records as not yet made and that the row itself waits on, not only through a row it depends on, or "none". A decision carries the identifier the PRD or the TAD gives it. Where neither gives it one, the decision is named here. A row may start when every row under Depends on is done and this column says "none".
- **Acceptance criteria**: the acceptance criteria that this row is the first to prove in full. This is the first row at which everything they test has been built, by this row and the rows it depends on, directly or through other rows. An acceptance criterion is one testable statement in the PRD or the TAD that must be true before the work it tests counts as finished. Each appears against one row only.
- **Standing criteria**: the acceptance criteria that must stay true while this row is built. A standing criterion appears first against the first row that, with the rows it depends on, builds everything its test needs. It then appears against every later row whose work it tests. It is listed in this column only, and never under Acceptance criteria.
- **NFRs**: the NFRs that apply to the row, or "none". An NFR (non-functional requirement) is a requirement in the PRD on how well the application works, such as its cost, its speed or its accessibility.
- **Features**: the features in the PRD that the row builds. "shared" marks a row whose work belongs to no one feature, such as a shared part.
- **Pattern**: whether the row's work has an example to copy. An identifier such as `ro005` names an earlier row that gives this row an example of how to build its work. A tag such as `new01` marks a new design decision: a choice this row makes about how a part of the application is built, where none of the rows it depends on, directly or through other rows, gives an example. A cell may hold identifiers, a tag, or both, and is never empty. A row holds one tag at most. The tags are numbered once across the whole roadmap, so each new design decision has a tag of its own. The choice is made as part of the row's work. An entry under Decisions awaited is different: someone else must make that decision before the row can start.
- **What it adds**: the one result that a user, or a later row, can use once the row is done.
