# Claude Code Skills: Reference

## Badges

![Docs](https://img.shields.io/badge/docs-reference-informational)
![Format](https://img.shields.io/badge/format-markdown-blue)
![Focus](https://img.shields.io/badge/focus-skills-5b3cc4)

## Overview

This folder contains Claude Code skills: one folder per skill, each holding a `SKILL.md` with YAML frontmatter and any supporting files it links to. Claude reads a supporting file only when `SKILL.md` tells it to, so long or verbatim material can sit in its own file. The frontmatter names the skill and describes when to use it. It can also stop Claude from starting the skill on its own (`disable-model-invocation: true`), so that it runs only when invoked as `/<name>`, and can run the skill in a separate agent that has not seen the conversation (`context: fork`).

## Key Features

- One folder per skill, with `SKILL.md` alone at the top and its supporting files in subfolders by kind
- Frontmatter that controls whether Claude may start a skill on its own or only when the user invokes it
- Verbatim text kept in its own file, so every use copies the same words
- One skill for several variants of a task, with the steps that differ kept in a file per variant
- Skills that run in a separate agent, so the work is done without sight of the conversation and its detail stays out of it

## Skills

Each item below is a skill folder in this directory.

- [`check-ignore-comments/`](check-ignore-comments/SKILL.md): **Check Ignore Comments** (`/check-ignore-comments`): finds every `noqa` and `type: ignore` comment in the codebase, investigates why each exists, and writes a dated report to `docs/reviews/` giving, per comment, the code, the reason it exists, resolution options with effort and impact, trade-offs, and a Remove / Keep / Refactor recommendation. The document-reviewer sub-agent then reads the report, and its findings are corrected. Runs in a separate agent that has not seen the conversation (`context: fork`).
- [`draft-project-document/`](draft-project-document/SKILL.md): **Draft Project Document** (`/draft-project-document`): drafts one of a project's kickoff documents in its `docs/` folder: a software blueprint, a PRD (product requirements document), a TAD (technical architecture document) or a build roadmap, the table that divides the whole build into pieces of work. It takes the document type first, in any letter case, then the paths that document needs, and reads what is specific to the document from [`reference/blueprint.md`](draft-project-document/reference/blueprint.md), [`reference/prd.md`](draft-project-document/reference/prd.md), [`reference/tad.md`](draft-project-document/reference/tad.md) or [`reference/roadmap.md`](draft-project-document/reference/roadmap.md). A blueprint or a roadmap is copied from its blank template, [`assets/blueprint-template.md`](draft-project-document/assets/blueprint-template.md) or [`assets/roadmap-template.md`](draft-project-document/assets/roadmap-template.md). It asks before overwriting, reads every input in full, drafts the document, checks its claims against the inputs, has the document-reviewer sub-agent read it, and saves a drafting record to `docs/reviews/` that lists every judgement call by number for the user to confirm or reject, with the check results and what was left open. Manual only (`disable-model-invocation: true`).
- [`merge-worktrees/`](merge-worktrees/SKILL.md): **Merge Worktrees** (`/merge-worktrees`): finalises a single piece of work by collapsing its worktree and branch back into the local `main` or `integration` branch. It takes a required kebab-case name, an optional base branch (default `main`) and an optional type (`feature`, `fix`, `chore` or `docs`, default `feature`), prepares a `--no-ff` merge of `<type>/<name>` without committing, validates the merged working tree with the checks of the project's tool set, read from [`reference/python.md`](merge-worktrees/reference/python.md) or [`reference/pnpm.md`](merge-worktrees/reference/pnpm.md), commits the merge only on success, then removes the worktree and deletes the work branch.
- [`new-worktree/`](new-worktree/SKILL.md): **New Worktree** (`/new-worktree`): creates a single git worktree branched off the local `main` or `integration` branch on a branch named `<type>/<name>`. It takes a required kebab-case name, an optional base branch (default `main`) and an optional type (`feature`, `fix`, `chore` or `docs`, default `feature`), validates the name against reserved values, runs the preflight checks of the project's tool set, read from [`reference/python.md`](new-worktree/reference/python.md) or [`reference/pnpm.md`](new-worktree/reference/pnpm.md), checks the `worktrees/` ignore-rule, the base branch, existing worktree/branch, and remote freshness, creates the worktree at `worktrees/<type>-<name>`, installs dependencies, and confirms the resulting branch.
- [`survey-landscape/`](survey-landscape/SKILL.md): **Survey Landscape** (`/survey-landscape`): reports a project's current state before planning or implementation without filling the conversation with what was read. It takes an optional feature to study closely and starts the `surveyor` sub-agent, passing it the snapshot script in [`scripts/snapshot.sh`](survey-landscape/scripts/snapshot.sh), which lists the files, the folder layout, recent commits and uncommitted changes. The sub-agent does the reading and saves the report as `docs/reviews/survey-landscape-<YYYY-MM-DD-HHMMSS>.md`. The skill confirms the report exists, reads it so that the conversation that follows can draw on it, and returns its status, its path and the result of its document review. It runs only when the user invokes it.
- [`task-structuring/`](task-structuring/SKILL.md): **Task Structuring** (`/task-structuring`): turns an unstructured or incomplete request into a tightly scoped work brief for another LLM. It recaps the request, lists any clarifications needed, then writes the brief under the fixed headings from [`assets/schema.md`](task-structuring/assets/schema.md), ending with the conduct reminders copied verbatim from [`assets/conduct-reminders.md`](task-structuring/assets/conduct-reminders.md), and repeats the brief in one Markdown block for copying. Manual only (`disable-model-invocation: true`).
- [`technical-code-review/`](technical-code-review/SKILL.md): **Technical Code Review** (`/technical-code-review`): audits scoped code changes for real technical problems via Git without filling the conversation with what was read. It accepts optional context such as one or more commit hashes, a commit range, the path of an execution record, or a directory focus, and starts the `code-reviewer` sub-agent, which has not seen the conversation. The sub-agent does the review and saves the report as `docs/reviews/code-review-<YYYY-MM-DD-HHMMSS>.md`. The skill confirms the report exists and returns its status, its path, the highest severity found, the number of findings and the result of its document review.

## Maintenance

When adding or changing skills in this folder:

- Keep this `README.md` list in sync with the skill folders present.
- Place each skill folder directly in this folder; Claude Code does not find a skill inside a group subfolder.
- Draft a skill by converting an existing command.
- Give every `SKILL.md` a `name` and a `description` that says when to use the skill, and link every supporting file from `SKILL.md`.
- Keep only `SKILL.md` at the top of a skill folder. Put a file the skill reads for instructions in `reference/`, a file it copies into its output in `assets/`, and a script it runs in `scripts/`.
- Set `disable-model-invocation: true` for a skill that should run only when the user invokes it.
