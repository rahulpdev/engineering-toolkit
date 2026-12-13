# Claude Code Sub-Agents: Reference

## Badges

![Docs](https://img.shields.io/badge/docs-reference-informational)
![Format](https://img.shields.io/badge/format-markdown-blue)
![Focus](https://img.shields.io/badge/focus-sub%20agents-5b3cc4)

## Overview

This folder contains Claude Code sub-agent definitions: single-purpose Markdown files, each with YAML frontmatter, that a primary agent can hand a specialised task to. Each file follows the layout of the sub-agent template in `.agents/templates/`, so that the primary agent can give it a task and act on its reply without guessing what it meant.

Use a sub-agent in any of these cases:

- to run a task in parallel worktrees, separate working copies of the repository, each on its own branch;
- to give one narrowly scoped task to a focused agent, accepting that what it read is lost when the task ends;
- to have work reviewed by an agent that has not seen the session, when the session must stay open to act on the review, as when the author of a plan goes on to fix what the review finds.

The communication standard is the project's rules for how messages and documents are written, in `.agents/reference/communication-standard.md`. The PRD is the project's product requirements document, and the TAD its technical architecture document. A slug is a short kebab-case name for one piece of work, used in the names of the files saved for it. A skill is a set of instructions the agent loads by name; `/survey-landscape` and `/technical-code-review` are skills that start a sub-agent.

## Key Features

- Separate sub-agents for producing work and for judging it, such as one that proposes solution options and another that ranks them
- Frontmatter in each file setting the sub-agent's model, its effort, the tools it may use and its colour in Claude Code

## Sub-agents

Each item below is a sub-agent definition in this folder.

- [`code-reviewer.md`](code-reviewer.md): **Code Reviewer**: reviews code changes for real technical problems and verifies each finding against the code. It takes optional review context naming commits, a commit range, an execution record (the file `/implement:execute` saves when it carries out a plan) or a focus area. Without review context, it reviews the uncommitted changes. It reports that it is blocked when a commit, range or record it was given cannot be found, or when there is nothing to review. It returns a status of Success, Partial or Blocked and saves its report to `docs/reviews/code-review-<YYYY-MM-DD-HHMMSS>.md`.
- [`congruity-reviewer.md`](congruity-reviewer.md): **Congruity Reviewer**: finds every place where one file edited earlier in the conversation disagrees with itself, without having seen that conversation, and proposes a fix for each. It takes the file's path, and reports that it is blocked when the path is missing or the file cannot be read. It returns a status of Success or Blocked and the findings, each with its location, and saves no file.
- [`document-reviewer.md`](document-reviewer.md): **Document Reviewer**: finds every place where a document breaks a rule of the communication standard, reading it as the user would, without having seen the conversation that produced it. It takes the path to the standard and the path to the document, and reports that it is blocked when either is missing or cannot be read. It returns a status of Success or Blocked and saves its findings to `docs/reviews/document-reviewer-<YYYY-MM-DD>-<document name>.md`.
- [`execution-auditor.md`](execution-auditor.md): **Execution Auditor**: audits finished work against the plan it was built from and grades each gap, a plan item that was missed, skipped, left incomplete or cannot be verified, as Critical, High, Medium or Low. It takes the plan's path. It also takes, optionally, the execution record (the file `/implement:execute` saves when it carries out a plan), the commits or folder to audit and a name for the report. Without commits or a folder, it audits the commits the record lists, or the uncommitted changes when there is no record. It reports that it is blocked when the plan is missing or unreadable or a commit cannot be found. It returns a status of Success, Partial or Blocked and saves its report to `docs/reviews/<slug>-audit.md`.
- [`navigator.md`](navigator.md): **Navigator**: ranks solution options from best to worst against a problem definition, and lists for the user to rule on where the option ranked first departs from the PRD or the TAD. It takes a problem definition file and two or more solution option files, and reports that it is blocked when the problem definition is missing or fewer than two options can be read. It returns a status of Success, Partial or Blocked and saves two files beside the problem definition: an evaluation report, `<slug>-options-evaluation.md`, and a rulings file, `<slug>-rulings.md`.
- [`pathfinder.md`](pathfinder.md): **Pathfinder**: produces one concrete, implementation-ready solution option for a well-defined problem, including every place where it departs from the PRD or the TAD. It takes a problem definition and the project files to read, such as the PRD, the TAD, `CLAUDE.md` and `README.md`, and reports that it is blocked when the problem definition is missing or unclear or no project file is named. It returns a status of Success, Partial or Blocked; given a save path, it saves the option there as a YAML file, and otherwise it returns the full option.
- [`plan-reviewer.md`](plan-reviewer.md): **Plan Reviewer**: reviews a feature plan before it is built, looking for the gaps its author cannot see, and proposes a fix for each. It takes the plan's path, and reports that it is blocked when the path is missing or the plan cannot be read. It returns a status of Success or Blocked and a verdict of PASS, ITERATE or RE-SCOPE, and saves the review to `docs/reviews/<plan-name>-plan-review.md`, or to the workflow's folder when a workflow runs it.
- [`surveyor.md`](surveyor.md): **Surveyor**: reports a project's current state before planning or implementation, comparing what its documents plan with what is built. It takes the path of a snapshot script, which prints the project's files, folder layout, recent commits and uncommitted changes, and an optional feature to study closely; it reports that it is blocked when the script is missing or cannot be run. It returns a status of Success or Blocked, judges each feature Built, Partial or Not started, and saves its report to `docs/reviews/survey-landscape-<YYYY-MM-DD-HHMMSS>.md`.

## Maintenance

When adding or changing sub-agents in this folder:

- Keep this `README.md` list in sync with the sub-agent files present.
- Keep each sub-agent file to the layout of the sub-agent template.
- Update a sub-agent's entry here when what it is for, its inputs or its output changes, and keep the entry to what the root `README.md` allows a README entry to hold.
