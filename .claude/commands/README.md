# Claude Code Slash Commands: Reference

## Badges

![Docs](https://img.shields.io/badge/docs-reference-informational)
![Format](https://img.shields.io/badge/format-markdown-blue)
![Focus](https://img.shields.io/badge/focus-slash%20commands-5b3cc4)

## Overview

This folder contains Claude Code slash commands: single-purpose Markdown files, each with YAML frontmatter, that tell the agent what to do when you type the command's name after a slash. Commands are organized by group, and the group folder is the first part of the command's name: drafting utilities live under `drafting/`, the commit command under `git/`, helper utilities under `helper/`, implementation commands under `implement/`, command-building helpers under `meta/`, planning commands under `plan/`, review-chain commands under `review/`, and validation commands under `validate/`. A file `git/commit.md` is invoked as `/git:commit`.

Each active command follows the INPUT -> PROCESS -> OUTPUT layout of the slash-command template in `.agents/templates/`, which sets what a command file states.

Many commands end by starting the document-reviewer sub-agent. It reads the file the command saved as the user would, and lists each place where the wording breaks the communication standard, the project's rules for how messages and documents are written. The command then corrects that wording.

Several terms recur below. A slug is a short kebab-case name for one piece of work, used in the names of the files saved for it. The PRD is the project's product requirements document, and the TAD its technical architecture document. Archon is a tool that runs commands as steps of a workflow; it sets `$ARTIFACTS_DIR` to the folder where a workflow run keeps its files.

Codex has no slash commands. To run one of these commands there, say: "Read and follow in full `<command_path>` with this additional context:".

## Key Features

- YAML frontmatter in each command file giving its description, a hint for its arguments, and only the tools it needs
- Two commands, `/meta:create-command` and `/meta:create-agent`, that build new commands and sub-agents from the shared templates

## Commands by folder

Each item below is a command definition in this folder, grouped by subfolder.

### drafting

- [`check-alignment.md`](drafting/check-alignment.md): **`/drafting:check-alignment`**: finds the differences between a PRD and a TAD that would change what gets built, and proposes for each an edit to one of the two. It takes the PRD's path and the TAD's path, and stops to ask when either is missing. It reports a status of Success or Blocked and saves its report to `docs/reviews/prd-tad-differences.md`.
- [`check-congruity.md`](drafting/check-congruity.md): **`/drafting:check-congruity`**: finds and fixes the places where a file edited earlier in the session disagrees with itself, using the congruity-reviewer sub-agent, which has not seen the edits. It takes the file's path; without one, it uses `plan.md` in the folder where the Archon run keeps its files (`$ARTIFACTS_DIR`), and stops to ask when there is none. It reports a status of Success, Partial or Blocked and saves its report as `congruity-<file-name>-<YYYY-MM-DD-HHMMSS>.md` in `docs/reviews/`, or in that Archon folder when the file came from there.
- [`compare-docs.md`](drafting/compare-docs.md): **`/drafting:compare-docs`**: compares the document written in the current conversation with another AI model's version of it, and proposes numbered edits that bring the stronger parts of the other version into it. It takes the path of the other model's document, and stops to ask when the path is missing or leads to no file. It reports ratings of both documents, overall and section by section, and the proposed edits.
- [`seamless-edit.md`](drafting/seamless-edit.md): **`/drafting:seamless-edit`**: applies the edits agreed in the current conversation to a document, so that the result reads as if the original author drafted it. It takes optional text naming the file and any scoping notes; without it, it uses the file under discussion, and stops to ask when no file is identified. It reports a status of Success, Partial or Blocked and the edits it applied.

### git

- [`commit.md`](git/commit.md): **`/git:commit`**: creates one Git commit holding a single self-contained change, with its message in the Conventional Commits format. It takes optional notes to fold into the message. It reports the commit's hash, its message and the files it holds.

### implement

- [`execute.md`](implement/execute.md): **`/implement:execute`**: carries out an implementation plan. It takes the plan's path and reads the plan's latest review, and stops to ask before building unless that review passed the plan. It saves an execution record, with a status of Success, Partial or Blocked, to `docs/reviews/<plan-name>-execution.md`.
- [`execution-audit.md`](implement/execution-audit.md): **`/implement:execution-audit`**: has finished work audited against the plan it was built from, by the `execution-auditor` sub-agent, which has not seen how the work was built. It takes optional context naming the plan, the commits or commit range that built the work, or a name for the audit report. Without it, it takes the plan from the conversation. It stops to ask when the plan is unclear or is not saved as a file. It reports a status of Success, Partial or Blocked, the highest severity found and the number of gaps, the plan items missed, skipped, left incomplete or unverifiable, and the sub-agent saves the report to `docs/reviews/<slug>-audit.md`.
- [`execution-audit-fix.md`](implement/execution-audit-fix.md): **`/implement:execution-audit-fix`**: closes the gaps an execution audit report lists, in the session that built the work. It takes the report's path and an optional scope of severities or gap numbers; without a scope, it addresses every gap, and it stops to ask when the report is missing or the scope names no gap in it. It reports a status of Success, Partial or Blocked and saves its report to `docs/reviews/<audit-name>-fix.md`, adding the run's date and time to the name when that file already exists.

### helper

- [`explain-simply.md`](helper/explain-simply.md): **`/helper:explain-simply`**: rewrites text in plain language a 16-year-old can read. It takes optional text to rewrite; without it, it rewrites the agent's most recent response, and stops to ask when there is none. It reports only the rewrite.
- [`log-response.md`](helper/log-response.md): **`/helper:log-response`**: adds an entry for the agent's previous response to the log at `docs/backlog/response-log.md`, creating the log when it is missing. It takes no arguments, and stops to ask for a run without them when given any. It reports a status of Success or Blocked.
- [`revise-prompt.md`](helper/revise-prompt.md): **`/helper:revise-prompt`**: rewrites the user's original prompt as a self-contained, improved version, based on feedback about the response that prompt produced. It takes that feedback, and stops to ask for it when it is missing. It reports only the revised prompt.
- [`think-architect.md`](helper/think-architect.md): **`/helper:think-architect`**: answers a technical question the way a senior software engineer and architect would, within the architecture and decisions already in place. It takes an optional question; without one, it takes the problem under discussion, and stops to ask when there is none. It reports a recommendation, how it fits the current design, any change to the architecture, and the trade-offs and risks.
- [`wwcd.md`](helper/wwcd.md): **`/helper:wwcd`**: thinks through a decision the way a senior engineer would and recommends one option. It takes optional guidance, and takes the decision from the agent's previous response; it stops to ask when that response holds no decision. It reports the recommendation and a status of Success or Blocked, and saves a decision brief holding the recommendation to `docs/options/<slug>-decision-brief.md`.

### meta

- [`create-agent.md`](meta/create-agent.md): **`/meta:create-agent`**: creates a new sub-agent from the sub-agent template. It takes a required description of the agent and optional invocation, handoff and saved-file modes, which default to `manual`, `stop-and-wait` and `none`; it stops to ask when the description is missing or a mode is invalid. It reports a status of Success or Blocked and saves the sub-agent as `.claude/agents/<agent-name>.md`.
- [`create-command.md`](meta/create-command.md): **`/meta:create-command`**: creates a new slash command from the slash-command template. It takes optional context on the behaviour, constraints or examples wanted, and stops to ask when the command to create is not clear from that context and the conversation. It reports a status of Success or Blocked and saves the command as `.claude/commands/<command-name>.md`.

### plan

- [`chart-course.md`](plan/chart-course.md): **`/plan:chart-course`**: has the Navigator sub-agent rank two or more solution options against one problem definition. It takes the problem definition's path followed by the options' paths, and stops to ask when any is missing. It reports the Navigator's status and summary, and the departures and strengths the user must rule on for the option ranked first. The Navigator saves an evaluation report and a rulings file beside the problem definition, as `<slug>-options-evaluation.md` and `<slug>-rulings.md`.
- [`fix-position.md`](plan/fix-position.md): **`/plan:fix-position`**: states the problem definition the conversation has reached, checks it against planning standards and saves a cleaner version of it. It takes optional paths of files to read first, such as the latest report from `/survey-landscape`, the skill that reports the project's current state, and, where the project has them, the PRD, the TAD and the roadmap, the table that divides the whole build into pieces of work; it also takes an optional comment. It reports a status of Success or Blocked and a verdict on the definition, and saves the definition to `docs/options/<slug>-problem-definition.md`, the file every later planning command takes its slug from.
- [`plan-passage.md`](plan/plan-passage.md): **`/plan:plan-passage`**: turns a feature request into an implementation-ready plan. It takes the feature description, which may name a problem definition or a solution option in `docs/options/` for the plan to be checked against. It saves the plan to `docs/plans/<name>.md`, named after the slug when the description names a file in `docs/options/`.
- [`plan-review.md`](plan/plan-review.md): **`/plan:plan-review`**: has a feature plan reviewed before it is built, by the `plan-reviewer` sub-agent, which has not seen how the plan was written. It takes the plan's path, and stops to ask when it is missing or unreadable. It reports a status of Success or Blocked and a verdict of PASS, ITERATE or RE-SCOPE, and the sub-agent saves the review to `docs/reviews/<plan-name>-plan-review.md`.
- [`plan-review-fix.md`](plan/plan-review-fix.md): **`/plan:plan-review-fix`**: applies a `/plan:plan-review` review to the plan it reviewed, in the session that wrote the plan. It takes the review's path, and stops to ask when it is missing or unreadable. It reports a status of Success, Blocked, Gated on PASS, Gated on RE-SCOPE or Gated on convergence failure, and adds an entry for the round to the fix log, `docs/reviews/<plan-name>-plan-fix-log.yaml`.
- [`plot-routes.md`](plan/plot-routes.md): **`/plan:plot-routes`**: has several pathfinder sub-agents each produce an independent solution option for one problem definition. It takes the problem definition's path, and stops to ask when it is missing. It reports a status of Success, Partial or Blocked and the paths of the saved options, one YAML file each, `<slug>-option-<i>.yaml`, beside the problem definition, where `<i>` is the option's number.
- [`run-debate.md`](plan/run-debate.md): **`/plan:run-debate`**: sets up a debate workspace from a problem file and a context file and runs the dialectic-agentic debate on them. It takes the absolute paths of the two `.md` files, which must share a folder, and an optional `debate-config.json` in that folder. The environment variable `DIALECTIC_AGENTIC_DIR` must name a clone of dialectic-agentic. When an input fails a check, it reports which input failed and stops. It reports a status of Success or Blocked and where the debate's results were saved.
- [`set-heading.md`](plan/set-heading.md): **`/plan:set-heading`**: recommends the next feature to build, and one alternate, from a project's PRD and TAD. It takes the PRD's path and the TAD's path, and optional further files such as an architecture guide or a project state report; it stops to ask when the PRD or the TAD is missing, and without a project state report it takes what is already built from the codebase. It reports a status of Success or Blocked and saves the report as `docs/options/<slug>-heading.md`.
- [`set-roadmap-heading.md`](plan/set-roadmap-heading.md): **`/plan:set-roadmap-heading`**: reports every row of a build roadmap that is ready to build, and names the first three. It takes the paths of the roadmap, the PRD and the TAD, and an optional project state report; it stops to ask when a required path is missing, and without a project state report it does not compare the roadmap with what is built. It reports a status of Success or Blocked and saves the report as `docs/options/roadmap-heading.md`.

### review

- [`change-review.md`](review/change-review.md): **`/review:change-review`**: lists the files a change touched, for the review commands that follow it. It takes optional context such as a commit, a commit range or a folder to focus on; without it, it takes the uncommitted changes, and it stops to ask when a commit or range cannot be found. It reports a status of Success, Partial or Blocked and saves the list to `docs/reviews/change-review-<YYYY-MM-DD-HHMMSS>.yaml`.
- [`combine-change-review.md`](review/combine-change-review.md): **`/review:combine-change-review`**: combines two `/review:change-review` reports into one. It takes the two reports' paths and optional context, and stops to ask when a report is missing or is not a valid change-review report. It reports a status of Success, Partial or Blocked and saves the combined report to `docs/reviews/change-review-combined-<YYYY-MM-DD-HHMMSS>.yaml`.
- [`config-review.md`](review/config-review.md): **`/review:config-review`**: audits the runtime configuration touched by a change and writes the fixes to a handoff file for another agent to apply. It takes the path of a `/review:change-review` report, and stops to ask for it when it is missing. It reports a status of Success, Partial or Blocked and saves the handoff to `docs/reviews/config-review-<rest>.yaml`, where `<rest>` is the change-review report's name after `change-review`.
- [`deps-review.md`](review/deps-review.md): **`/review:deps-review`**: audits the dependency manifests and lockfiles against the files a change touched, and writes the fixes to a handoff file for another agent to apply. It takes the path of a `/review:change-review` report, and stops to ask for it when it is missing. It reports a status of Success, Partial or Blocked and saves the handoff to `docs/reviews/deps-review-<rest>.yaml`, where `<rest>` is the change-review report's name after `change-review`.
- [`docs-review.md`](review/docs-review.md): **`/review:docs-review`**: audits `README.md` against the files a change touched, and writes the edits it needs to a handoff file for another agent to apply. It takes the path of a `/review:change-review` report, and stops to ask for it when it is missing. It reports a status of Success, Partial or Blocked and saves the handoff to `docs/reviews/docs-review-<rest>.yaml`, where `<rest>` is the change-review report's name after `change-review`.
- [`hygiene-review.md`](review/hygiene-review.md): **`/review:hygiene-review`**: audits the lists of files Git ignores and scans the files a change touched for secrets, and writes the fixes to a handoff file for another agent to apply. It takes the path of a `/review:change-review` report, and stops to ask for it when it is missing. It reports a status of Success, Partial or Blocked. When it finds a secret, it reports Blocked and saves no file; otherwise it saves the handoff to `docs/reviews/hygiene-review-<rest>.yaml`, where `<rest>` is the change-review report's name after `change-review`.
- [`review-handoff.md`](review/review-handoff.md): **`/review:review-handoff`**: applies the handoffs that `/review:hygiene-review`, `/review:deps-review`, `/review:config-review` and `/review:docs-review` saved for one change-review report. It takes that change-review report's path, and stops to ask for it when it is missing. It reports a status of Success, Partial or Blocked and saves a report of what changed, with the manual actions still to do, to `docs/reviews/review-handoff-<rest>.md`, where `<rest>` is the change-review report's name after `change-review`.

### validate

- [`code-review-fix.md`](validate/code-review-fix.md): **`/validate:code-review-fix`**: fixes the findings of a code review report, or a described problem, one by one, with tests. It takes the report's path or a description of the problem, and an optional scope such as a folder or a feature; without a scope, it fixes every actionable finding, and it stops to ask when the report or description is missing or too vague to act on. It reports a status of Success, Partial or Blocked and saves its report to `docs/reviews/`, named after the code review report when it worked from one.
- [`validate.md`](validate/validate.md): **`/validate:validate`**: runs every check a project defines. It takes no arguments; it runs the checks written into the command file's Checks section, or, when none are written, the project's own tests, type checks, linting and build. It reports each check's status and an overall PASS or FAIL.

## Maintenance

When adding or changing commands in this folder:

- Keep this `README.md` list in sync with active command files and their subfolders.
- Keep active commands in the smallest appropriate folder.
- Each active command file should follow the layout of the slash-command template.
- Update a command's entry here when what it is for, its inputs or its output changes, and keep the entry to what the root `README.md` allows a README entry to hold.
- Before changing the name, folder, headings or field names of a file a command saves, search this folder for that file's name to find the commands that read it.
