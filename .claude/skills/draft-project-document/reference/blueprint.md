# Draft project document: blueprint

A blueprint is read by Product Managers and Engineers who never see the material it was built from. It must be accurate to that material yet show no trace of it, and it must read as one author's work in one plain voice. The template, the blank blueprint that the skill copies, sets the structure. The sample blueprint, a completed blueprint that the user supplies, sets the voice.

The skill copies the template into `docs/blueprint.md` and populates the header, the Introduction, and Sections 1-5. Sections 1-4 hold the project's context, requirements, scope and exclusions. Section 5 holds the questions, quality requirements and risks raised by the agency, the firm that writes the blueprint for its client. Sections 6 and 7 hold the measures of a successful delivery and the next steps, and the skill leaves them as the template gives them.

## Arguments

- In the order typed, the paths are the sample blueprint, then the reference document.
- If the sample blueprint is missing or invalid, stop and ask for the path to the sample blueprint.
- Required arguments:
  - The sample blueprint = path to a completed blueprint. It is the reference for writing style, structure within answers, level of detail, tone, punctuation, and word choice. It is never a source of project facts.
- Optional arguments:
  - The reference document = path to a document holding factual context about the project (a client brief, a handoff, a research or reverse-engineering report, meeting notes). When present, it is the primary source of project facts.
- Defaults:
  - If the reference document is omitted, the current conversation (including any files the user attached or pasted) is the only source of project facts.
- Validation rules:
  - The sample blueprint must be a populated blueprint: its Sections 1-5 must contain answers rather than the template's bracketed placeholders, such as `[Your Answer Here]`. Read the sample blueprint to confirm this. If it is unpopulated, stop and ask for a completed blueprint.
  - The sample blueprint, the reference document (if given), and the template must all be different files. If not, stop and report.

## Task

- Read the template at `assets/blueprint-template.md` in this skill's folder.
- Read the sample blueprint, and the reference document if one was given.
- Re-read the conversation from the first turn.
- Write the blueprint to `docs/blueprint.md` under the current working directory.

## What to take from each input

- **Template**: note the header block (title, Project Name, Prepared By, Date, Version), the Introduction, the exact headings, question text, and table columns of Sections 1-5.
- **Sample blueprint**: build these lists.
  - _Voice profile_: punctuation habits, when the author uses bullets, numbered lists, tables, or prose, how questions in 5.3 and 5.4 are phrased, how assumptions are phrased, and how specific the answers are.
  - _Vocabulary_: the everyday words and phrases the author uses for common ideas (for example how they say "the system", "the client", "must", "out of scope").
- **Reference document (if given)**: extract every fact relevant to the header and Sections 1-5, and build a _jargon list_ of technical, academic, or research terms that will need rewriting into the sample's vocabulary.
- **Conversation**: extract project facts, framing decisions, and any instructions about this blueprint. If the reference document was omitted and the conversation does not hold enough facts to populate Sections 1-4 without invention, stop and ask for the missing facts or a reference document.

## Points to settle before writing

Determine each of the following from the conversation and the reference document:

- The project name.
- Who "the client" is.
- Whether the source's recommendations, findings, or proposals count as client priorities (Section 2.1) and client constraints (Section 2.2), or as agency judgement to be placed in Section 5.
- What "this delivery" includes (which phases, releases, or priority levels), so Sections 3 and 4 can be drawn.
- The Prepared By name. Default to the sample's Prepared By value.
- Any conflict between the template and the sample on structure: headings, numbering, question text, table columns, or Q/A markers where the sample departs from the template.

A point is not settled if the inputs do not state it, or, for a conflict on structure, if one exists. The Prepared By name is settled by its default.

## Drafting

1. **Create the file from the template.**
   - Run `mkdir -p docs`.
   - Run `cp ${CLAUDE_SKILL_DIR}/assets/blueprint-template.md docs/blueprint.md`.
   - Run `diff` between the template and the new file and confirm no differences. If the copy failed or differs, stop and report.
2. **Populate the header, Introduction, and Sections 1-5** of the new file with Edit. Do not touch Sections 6 and 7.
   - Header: keep the title as the template gives it, put the project name on the Project Name line, the Prepared By name settled under _Points to settle before writing_, today's date as `YYYY-MM-DD`, and keep the Version value unchanged. In the Introduction, replace only the project name.
   - Wherever a ❓ Q line appears, keep its question text exactly as the template gives it, removing only the square brackets. Replace each ✅ A placeholder with the answer.
   - Section 5: fill the 5.1 NFR table (non-functional requirements, the qualities the system must have, such as speed and security, rather than what it does), the 5.2 Dependency-Risk Register (dependencies drawn from Section 2.2), the 5.3 Product Management questions, the 5.4 Engineering questions, and the 5.5 assumptions list. Give every table row an Owner (`PM` for Product Management or `ENG` for Engineering) and a Status of `Open`.
   - Apply these writing rules to every line you write:
     - **Facts**: every project fact comes from the reference document or the conversation. Do not infer facts to make the blueprint look complete.
     - **No trace of the sources**: never mention, cite, or refer to the reference document, the sample, or the conversation. No section references, evidence labels, source notes, or commentary about them. Write directly as the agency.
     - **Voice and vocabulary**: match the sample's voice profile. Rewrite every term on the jargon list into the sample's plain vocabulary, reusing the sample's own words for the same ideas. Reuse the sample's everyday wording freely; only its project facts are banned.
     - **Several ideas**: where a template answer needs several ideas, use several bullets under it.
     - **Gaps**: show missing information only through the template's own tools: `TBD` (to be determined) in a table cell or target, a question in 5.3 or 5.4, or an assumption in 2.3 or 5.5. No hedging inside sentences (such as "possibly", "appears to", "it is unclear whether"), no invented markers, no caveat notes. A qualification the source itself states, such as a threshold not expected to be met or a rule that applies only in one region, is a fact and stays in the sentence.
     - **Required content the source lacks**: where the template needs content the source does not supply (for example error handling in 3.2, unusual situations the system must still handle in 3.1, success metrics in 1.3), propose agency-standard content rather than leaving the field empty, and record the proposal in the judgement log.
     - **Judgement log**: also record in the judgement log every L/M/H rating (Low, Medium or High) you give in the 5.2 Dependency-Risk Register and every Owner assignment, with where it landed.

## Checks

- Pass the sub-agent these paths, in this order: `docs/blueprint.md`, `${CLAUDE_SKILL_DIR}/assets/blueprint-template.md`, the sample blueprint and, if one was given, the reference document.
- If the sub-agent reports a term from the sample's project, keep it only where the conversation supports it. The sub-agent does not see the conversation.
- If a failure cannot be fixed without inventing a fact, show the gap in one of the places the **Gaps** rule under _Drafting_ allows.

### Instructions for the sub-agent

You are checking a software blueprint, the brief that starts a project, against the files it was drafted from. The first path is the blueprint. The second is the template, the blank blueprint it was copied from. The third is the sample blueprint, a completed blueprint for another project whose writing the new blueprint follows. The fourth, if there is one, is the reference document, which holds facts about the new project. Read every file in full. Sections 1-5 of the blueprint are written for the new project, and Sections 6 and 7 are the template's text.

1. The title, and the headings, question text and table columns of Sections 1-5, are as the template gives them and in the same order, except that the square brackets around each question are removed. The Project Name line holds a project name. No bracketed placeholder or template example text remains in the header, the Introduction or Sections 1-5. Sections 6 and 7 are identical to the template's.
2. List every product name, client, technology, figure, feature and term specific to the sample's project. Report each that appears in the blueprint as a whole word and that the reference document does not support.
3. If there is a reference document, list the technical, academic and research terms it uses. Report each that appears in Sections 1-5 of the blueprint.
4. In Sections 1-5, the punctuation, the use of bullets, numbered lists, tables and prose, and the phrasing of the questions in 5.3 and 5.4 match the sample's.
5. Every qualification the reference document gives for a fact, such as a threshold not expected to be met or a rule that applies only in one region, appears with that fact in the blueprint.
6. The blueprint does not mention the reference document, the sample or a conversation, and uses no wording that cites a source, such as "according to", "the report", "the handoff", "see section" or "source:".
7. No sentence hedges, with words such as "possibly", "appears to" or "it is unclear whether". Missing information appears only as `TBD` in a table cell or target, a question in 5.3 or 5.4, or an assumption in 2.3 or 5.5.

## Protected structure

Sections 6 and 7 of the blueprint, which are the template's text, are protected.

## Additions to the drafting record

Add the following to the drafting record.

- Under **What was done**, add the parts populated (header, Introduction, Sections 1-5).

## Limits

- Where the template and the sample conflict, the template controls structure and the sample controls wording. If a conflict does not fall cleanly into one of those, ask.
- Do not design the architecture or redesign the product.
- Do not carry project facts from the sample into the new blueprint.

## Notes

- The optional reference document adds facts; it does not replace relevant factual context already supplied in the conversation.
