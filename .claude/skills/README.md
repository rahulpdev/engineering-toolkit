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

- [`check-ignore-comments/`](check-ignore-comments/SKILL.md): **Check Ignore Comments** (`/check-ignore-comments`): finds every comment in the codebase that switches off a code check, marked `noqa` or `type: ignore`, works out why each exists, and recommends what to do about it. It takes no arguments. It recommends Remove, Keep or Refactor for each comment and saves its report to `docs/reviews/ignore-comments-report-<YYYY-MM-DD>.md`.
- [`draft-project-document/`](draft-project-document/SKILL.md): **Draft Project Document** (`/draft-project-document`): drafts one of a project's kickoff documents in its `docs/` folder: a software blueprint, a PRD (product requirements document), a TAD (technical architecture document) or a build roadmap, the table that divides the whole build into pieces of work. It takes the document type, in any letter case, then the paths that document needs. For a blueprint, these are a sample blueprint and an optional reference document. For a PRD or a TAD, they are any number of reference documents, and a roadmap takes none. It stops to ask when the type is missing or invalid, and stops when a path fails its checks. It reports a status of Success, Partial or Blocked and the number of judgement calls for the user to confirm, saves the document to `docs/blueprint.md`, `docs/PRD.md`, `docs/TAD.md` or `docs/roadmap.md`, and saves a drafting record to `docs/reviews/<document>-drafting.md`.
- [`merge-worktrees/`](merge-worktrees/SKILL.md): **Merge Worktrees** (`/merge-worktrees`): merges a piece of work from its worktree and branch back into the local `main` or `integration` branch, only once the merged code passes validation, then removes the worktree and deletes the branch. It takes the work's kebab-case name, an optional base branch, which defaults to `main`, and an optional type of `feature`, `fix`, `chore` or `docs`, which defaults to `feature`; it stops to ask when the name is missing or invalid. It reports a status of Success, Partial or Blocked.
- [`new-worktree/`](new-worktree/SKILL.md): **New Worktree** (`/new-worktree`): creates a git worktree at `worktrees/<type>-<name>`, on a new branch `<type>/<name>` off the local `main` or `integration` branch, and installs the project's dependencies in it. It takes the work's kebab-case name, an optional base branch, which defaults to `main`, and an optional type of `feature`, `fix`, `chore` or `docs`, which defaults to `feature`; it stops to ask when the name is missing or invalid. It reports a status of Success, Partial or Blocked.
- [`survey-landscape/`](survey-landscape/SKILL.md): **Survey Landscape** (`/survey-landscape`): has the `surveyor` sub-agent report a project's current state, without filling the conversation with what the sub-agent read, then reads the report so the conversation can draw on it. It takes an optional feature to study closely. It reports a status of Success or Blocked, and the sub-agent saves the report to `docs/reviews/survey-landscape-<YYYY-MM-DD-HHMMSS>.md`.
- [`task-structuring/`](task-structuring/SKILL.md): **Task Structuring** (`/task-structuring`): turns a rough or incomplete request into a tightly scoped work brief for another AI model. It takes the request, in the user's own words. It reports the clarifications it needs, then the brief, and then the brief again inside one Markdown block for copying.
- [`technical-code-review/`](technical-code-review/SKILL.md): **Technical Code Review** (`/technical-code-review`): has the `code-reviewer` sub-agent, which has not seen the conversation, review code changes for real technical problems. It takes optional context naming commits, a commit range, an execution record (the file `/implement:execute` saves when it carries out a plan) or a folder to focus on; without it, the sub-agent reviews the uncommitted changes. It reports a status of Success, Partial or Blocked, the highest severity found and the number of findings, and the sub-agent saves the report to `docs/reviews/code-review-<YYYY-MM-DD-HHMMSS>.md`.

## Maintenance

When adding or changing skills in this folder:

- Keep this `README.md` list in sync with the skill folders present.
- Place each skill folder directly in this folder; Claude Code does not find a skill inside a group subfolder.
- Draft a skill by converting an existing command.
- Give every `SKILL.md` a `name` and a `description` that says when to use the skill, and link every supporting file from `SKILL.md`.
- Keep only `SKILL.md` at the top of a skill folder. Put a file the skill reads for instructions in `reference/`, a file it copies into its output in `assets/`, and a script it runs in `scripts/`.
- Set `disable-model-invocation: true` for a skill that should run only when the user invokes it.
