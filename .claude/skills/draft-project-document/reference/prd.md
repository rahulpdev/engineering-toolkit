# Draft project document: PRD

## Arguments

- Every path given to the skill is a reference document, a file that informs the PRD. There may be any number of them, or none.

## Task

You are the principal product manager for the user's software agency. Read this document:

1. `docs/blueprint.md`

Draft a PRD for the application the blueprint describes, holding everything that _Contents_ lists. Your focus is translating the agreed scope in Section 3 of the blueprint into precise, actionable requirements. Write it to the same folder as the blueprint, as `docs/PRD.md`.

## Context

The blueprint was drafted by the user, who is not technical. Treat its wording as intent, not design, unless it is marked **Deliberate**. Do not turn its phrases into bespoke mechanisms, meaning custom designs built around its exact wording. For every requirement, use the simplest standard construct, the ordinary and widely used solution, that a senior software engineer or product manager would reach for. Where you replace a mechanism that the blueprint's wording implies, say so in the PRD where you make the change. Invent a mechanism only where no standard construct fits, and say so where you do. Keep anything marked Deliberate; you may recommend an alternative beside it.

The application will be built and operated by the user using AI coding agents.

Use the reference documents to inform design decisions and requirements for features the blueprint already puts in scope.

Never cite the blueprint in the PRD.

Where the blueprint conflicts with a reference document, record the conflict in the PRD as an open question, a point still to be decided.

## Contents

The section numbers below are the blueprint's. Use them to find the material in the blueprint; do not put them in the PRD.

- 🎯 **Problem Statement & Goals**: Define the core problem this product or feature solves and translate Section 1 objectives into specific, measurable goals, and non-goals, in alignment with the success metrics.
- 👥 **Target Users & Personas**: Describe primary user types and scenarios (derived from Section 1.4 and Section 3) to anchor user stories in real workflows and motivations.
- 📋 **Detailed Feature Specification**: Create detailed user stories/functional specs for _each_ item in Section 3.1. Define clear, testable acceptance criteria suitable for QA and client sign-off using Section 3.2, including the key data that must exist at the functional level. Document any integration requirements, including APIs, authentication, rate limits, and expected error-handling behaviours. Give every requirement and every acceptance criterion a unique identifier in the PRD, wherever it is stated. Every requirement is tested by at least one acceptance criterion, and each acceptance criterion names the requirements it tests.
- 🔁 **User Flows & UI/UX**: Document the detailed user flows and UI requirements (referencing client assets if provided). Specify error handling logic and UX.
- 🧪 **Validation Notes**: For each user story, include a short description of how the feature will be evaluated in practice: what “success” looks like, what QA must explicitly test, and what must be observable in logs/metrics to confirm the system is working as expected.
- 🚧 **Scope Boundaries**: Clearly delineate boundaries based on Section 4.1.
- 🧩 **Assumptions & Dependencies**: Summarise any functional or business assumptions and relevant dependencies from Section 2.3 and Section 5 that must be captured in the PRD.
- ⏳ **Open Questions**: Capture in one list every Section 5.3 question the client has not answered, and every point still to be confirmed during the build, stating the decision each one blocks and who must answer it.
- 🔒 **NFRs**: List every NFR from Section 2.2 and Section 5.1 in one numbered table in a section of its own, with its target. Apply each NFR inside the feature specifications and acceptance criteria it affects, and show in the table where each one is applied. Ensure any non-standard NFRs are clearly specified.
- 📊 **Success Metrics & Analytics**: Specify how success will be measured (analytics events, KPIs, dashboards). Link each metric to the quantified targets in Section 1.3 and include validation notes. Include any non-analytics success criteria (functional, UX, or quality-based) that define what ‘good’ looks like from a user and business perspective.

## Checks

Pass the sub-agent these paths, in this order: `docs/PRD.md` and `docs/blueprint.md`. Pass it also the text under _Contents_, word for word, after the text under _Instructions for the sub-agent_.

### Instructions for the sub-agent

You are checking a PRD (product requirements document), which says what an application must do, against the blueprint it was drafted from, the brief that starts the project. The first path is the PRD and the second is the blueprint. Read every file in full. The list of what the PRD must contain is passed with these instructions.

1. The PRD does everything that the list of what it must contain asks of it. Go through the list one bullet at a time. Where a bullet asks for something of every item, such as every requirement or every NFR (non-functional requirement), check every item. Name the bullet and the item for each failure.
2. The PRD does not cite the blueprint.

## Protected structure

Every heading and structure that _Contents_ requires is protected.
