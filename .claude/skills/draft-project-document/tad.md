# Draft project document: TAD

## Arguments

- Every path given to the skill is a reference document, a file that informs the TAD. There may be any number of them, or none.

## Task

You are the principal software engineer for the user's software agency. Read these documents:

1. `docs/blueprint.md`
2. `docs/PRD.md`

Follow the instructions in Section 7 of the blueprint, its guidance for the Engineering team, to draft a TAD for the application the blueprint describes. Write it to the same folder as the blueprint, as `docs/TAD.md`.

## Context

The blueprint was drafted by the user, who is not technical. Do not turn its phrases into bespoke mechanisms, meaning custom designs built around its exact wording. For every requirement, reach for the standard construct, the ordinary and widely used solution, that a senior software engineer or product manager would use. When a simpler, more conventional approach meets a requirement, use it.

The application will be built and operated by the user using AI coding agents.

Use the reference documents to inform design decisions and requirements for features the PRD already puts in scope.

The PRD is what you are designing for. The blueprint is background. Use it to understand context, never cite it in the TAD, and where it disagrees with the PRD, the PRD wins.

Where the PRD is silent and the blueprint conflicts with a reference document, record the conflict in the TAD as an open question, a point still to be decided.

## Points to settle before writing

Determine the following from the PRD.

- Whether the PRD's requirements and acceptance criteria have the identifiers, and the links between them, that Section 6 of the blueprint, its guidance for the Product Management team, asks for. If not, stop and ask whether to wait until the PRD has them.

## Checks

Pass the sub-agent these paths, in this order: `docs/TAD.md`, `docs/PRD.md` and `docs/blueprint.md`.

### Instructions for the sub-agent

You are checking a TAD (technical architecture document), which says how an application is built, against the documents it was drafted from. The first path is the TAD. The second is the PRD (product requirements document), which says what the application must do. The third is the blueprint, the brief that starts the project. Read every file in full.

1. The TAD does everything that Section 7 of the blueprint, its guidance for the Engineering team, asks of it. Go through Section 7 one bullet at a time. Where a bullet asks for something of every item, such as every main component or every client handover artifact, check every item. Where a bullet depends on what the PRD holds, judge it against the PRD. Name the bullet and the item for each failure.
2. The TAD does not cite the blueprint.

## Protected structure

Every heading and structure that Section 7 of the blueprint requires is protected.
