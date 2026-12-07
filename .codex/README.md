# Codex Sub-Agents: Reference

## Badges

![Docs](https://img.shields.io/badge/docs-reference-informational)
![Format](https://img.shields.io/badge/format-toml-blue)
![Focus](https://img.shields.io/badge/focus-sub%20agents-5b3cc4)

## Overview

This folder holds the Codex form of the sub-agents defined in `.claude/agents/`. Each is a TOML file, the plain-text settings format Codex reads. The converter, the script `scripts/claude_to_codex_subagent_converter.py`, generates each one from the matching Markdown file in `.claude/agents/`. It copies the name and description, and puts the Markdown file's instructions into the field `developer_instructions`, which holds a Codex sub-agent's instructions. It also translates the Claude model tier and effort into Codex ones, through tables kept in the converter. The files are never edited by hand. After a change to a Claude sub-agent, its Codex file is regenerated. The converter test then confirms the two agree. The folder installs into a project as `.codex/`.

Codex has no slash commands, the commands you start in Claude Code by typing a slash and a name. To run a command from `.claude/commands/`, or a skill from `.claude/skills/` (a set of instructions the agent loads by name), ask Codex to read and follow the file in full.

## Key Features

- Every file generated from its counterpart in `.claude/agents/`, and none edited by hand
- The converter test, which fails if any file here differs from what the converter produces
- Model and effort tables kept in one place, in the converter

## Sub-agent files

Each item below is a sub-agent definition in `agents/`, generated from the Markdown file of the same name in `.claude/agents/`. The behaviour of each is described in [`.claude/agents/README.md`](../.claude/agents/README.md).

- [`agents/code-reviewer.toml`](agents/code-reviewer.toml): **Code Reviewer**
- [`agents/congruity-reviewer.toml`](agents/congruity-reviewer.toml): **Congruity Reviewer**
- [`agents/document-reviewer.toml`](agents/document-reviewer.toml): **Document Reviewer**
- [`agents/execution-auditor.toml`](agents/execution-auditor.toml): **Execution Auditor**
- [`agents/navigator.toml`](agents/navigator.toml): **Navigator**
- [`agents/pathfinder.toml`](agents/pathfinder.toml): **Pathfinder**
- [`agents/plan-reviewer.toml`](agents/plan-reviewer.toml): **Plan Reviewer**
- [`agents/surveyor.toml`](agents/surveyor.toml): **Surveyor**

## Maintenance

When a Claude sub-agent changes:

- Regenerate its Codex file: `python scripts/claude_to_codex_subagent_converter.py .claude/agents/<name>.md -o .codex/agents/<name>.toml --overwrite`.
- Run `python -m unittest discover -s scripts/tests`; the converter test must pass. If it fails, regenerate the file it names and run the tests again.
- Keep this README list in sync with the files in `agents/`.

When Codex model names change:

- Update the tables in the converter first, then regenerate every file here.
