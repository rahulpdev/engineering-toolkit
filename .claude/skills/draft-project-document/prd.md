# Draft project document: PRD

## Arguments

- Every path given to the skill is a reference document, a file that informs the PRD. There may be any number of them, or none.

## Task

You are the principal product manager for the user's software agency. Read this document:

1. `docs/blueprint.md`

Follow the instructions in Section 6 of the blueprint, its guidance for the Product Management team, to draft a PRD for the application the blueprint describes. Write it to the same folder as the blueprint, as `docs/PRD.md`.

## Context

The blueprint was drafted by the user, who is not technical. Do not turn its phrases into bespoke mechanisms, meaning custom designs built around its exact wording. For every requirement, reach for the standard construct, the ordinary and widely used solution, that a senior software engineer or product manager would use. When a simpler, more conventional approach meets a requirement, use it.

The application will be built and operated by the user using AI coding agents.

Use the reference documents to inform design decisions and requirements for features the blueprint already puts in scope.

Never cite the blueprint in the PRD.

Where the blueprint conflicts with a reference document, record the conflict in the PRD as an open question, a point still to be decided.

## Checks

Pass the sub-agent these paths, in this order: `docs/PRD.md` and `docs/blueprint.md`.

### Instructions for the sub-agent

You are checking a PRD (product requirements document), which says what an application must do, against the blueprint it was drafted from, the brief that starts the project. The first path is the PRD and the second is the blueprint. Read every file in full.

1. The PRD does everything that Section 6 of the blueprint, its guidance for the Product Management team, asks of it. Go through Section 6 one bullet at a time. Where a bullet asks for something of every item, such as every requirement or every NFR (non-functional requirement), check every item. Name the bullet and the item for each failure.
2. The PRD does not cite the blueprint.

## Protected structure

Every heading and structure that Section 6 of the blueprint requires is protected.
