# Draft project document: TAD

## Arguments

- Every path given to the skill is a reference document, a file that informs the TAD. There may be any number of them, or none.

## Task

You are the principal software engineer for the user's software agency. Read these documents:

1. `docs/blueprint.md`
2. `docs/PRD.md`

Draft a TAD for the application the blueprint describes, holding everything that _Contents_ lists. Focus on the technical requirements for a production-ready, standalone application, including major design decisions, system behaviours, and environment considerations. Write it to the same folder as the blueprint, as `docs/TAD.md`.

## Context

The blueprint was drafted by the user, who is not technical. Treat its wording as intent, not design, unless it is marked **Deliberate**. Do not turn its phrases into bespoke mechanisms, meaning custom designs built around its exact wording. For every requirement, use the simplest standard construct, the ordinary and widely used solution, that a senior software engineer or product manager would reach for. Where you replace a mechanism that the wording of the blueprint or the PRD implies, say so in the TAD where you make the change. Invent a mechanism only where no standard construct fits, and say so where you do. Keep anything marked Deliberate; you may recommend an alternative beside it.

The application will be built and operated by the user using AI coding agents.

Use the reference documents to inform design decisions and requirements for features the PRD already puts in scope.

The PRD is what you are designing for. The blueprint is background. Use it to understand context, never cite it in the TAD, and where it disagrees with the PRD, the PRD wins.

Where the PRD is silent and the blueprint conflicts with a reference document, record the conflict in the TAD as an open question, a point still to be decided.

The TAD shows which of its statements are its own, and says near its start how they are marked. Where it decides a point the PRD leaves open, mark the statement as the TAD's decision where it is made. Where it states something that differs from the PRD, mark the statement in the same way and record the difference as an open question, naming the PRD passage and giving the reason.

## Points to settle before writing

Determine the following from the PRD.

- Whether the PRD meets all three of these: every requirement and every acceptance criterion has an identifier; every requirement is tested by at least one acceptance criterion; and each acceptance criterion names the requirements it tests. If not, stop and ask whether to wait until the PRD meets them.

## Contents

The section numbers below are the blueprint's. Use them to find the material in the blueprint; do not put them in the TAD.

- 🔍 **Detailed Feasibility Assessment:** Assess technical feasibility and implications of client constraints and specified features. Flag any gaps or trade-offs requiring client input before build.
- 🧱 **Architecture & Technology Stack:** Propose a suitable architecture and justified technology stack for a standalone application meeting all requirements. State the architectural pattern being used and present the high-level repository structure that implements it. Describe the main internal components and their responsibilities, external system integrations, data flows, API boundaries, and data models. Cite key external design docs, articles, or templates that materially influence the architecture, tech stack and tool design decisions.
- 🔗 **Interface Contracts**: Document any interface contracts required for the system to function, including externally visible endpoints or operations, request/response structures, authentication requirements, and error-handling behaviours.
- 🔒 **NFRs:** Detail _how_ the architecture and implementation plan will address the specified NFRs and state which security responsibilities the system architecture will handle and which are out of scope.
- ⚠️ **Dependency-Risk:** Detail _how_ the architecture and implementation plan will mitigate dependency-risks.
- 🧩 **Assumptions**: Summarise any technical assumptions from Section 2.3 and Section 5 that the PRD does not already capture.
- 👁️ **Observability & Operations**: Outline suitable logging, tracing, and operational alerting required to support reliability, debugging, and production monitoring post-handover.
- 🧪 **Testing & QA Strategy:** Define the testing strategy (unit, component, E2E, etc.) to ensure features meet acceptance criteria, NFRs are met, dependency-risk mitigations are effective, and the application meets delivery success metrics. Specify tools, environments, and automation scope.
- 🛠️ **Implementation & Delivery:** Outline CI/CD pipelines, deployment environments, configuration surfaces (e.g., environment variables, configuration files, settings classes, feature flags), secrets management approach, and code quality controls. Specify client handover artifacts required for production-ready delivery, including the intended runtime topology (e.g. env vars, config files, container volumes, ports), deployment model, storage requirements, and any host-level or environment considerations necessary for correct operation. Propose the delivery increments: the stages the build proceeds in, each with the audience that can use its result and its exit criteria.
- ✅ **Technical Requirements & Acceptance Criteria**: Write a technical requirement for each of these only where no PRD acceptance criterion already tests it: the responsibilities of each main component, and what each client handover artifact must contain. Give every technical requirement and every acceptance criterion a unique identifier in the TAD, wherever it is stated. Every technical requirement is tested by at least one acceptance criterion, and each acceptance criterion names the requirements it tests.
- 🔄 **Resilience & Recovery**: Define backup strategy, data recovery procedures, deployment rollback mechanisms, and any RTO/RPO targets.
- ⏳ **Open Questions**: Capture in one list every Section 5.4 question that has not been answered or decided, every point still to be confirmed during the build that the PRD does not already list, and every statement in the TAD that differs from the PRD. For each, state the decision it blocks and who must answer it.

## Checks

Pass the sub-agent these paths, in this order: `docs/TAD.md`, `docs/PRD.md` and `docs/blueprint.md`. Pass it also the text under _Contents_, word for word, after the text under _Instructions for the sub-agent_.

### Instructions for the sub-agent

You are checking a TAD (technical architecture document), which says how an application is built, against the documents it was drafted from. The first path is the TAD. The second is the PRD (product requirements document), which says what the application must do. The third is the blueprint, the brief that starts the project. Read every file in full. The list of what the TAD must contain is passed with these instructions.

1. The TAD does everything that the list of what it must contain asks of it. Go through the list one bullet at a time. Where a bullet asks for something of every item, such as every main component or every client handover artifact, check every item. Where a bullet depends on what the PRD holds, judge it against the PRD. Name the bullet and the item for each failure.
2. The TAD does not cite the blueprint.

## Protected structure

Every heading and structure that _Contents_ requires is protected.
