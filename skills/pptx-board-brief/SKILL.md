---
name: pptx-board-brief
description: >-
  Create, optimize, and review PowerPoint briefs (.pptx) from source material and an existing template library by editing OOXML directly. Use when Codex needs to: (1) turn user input into a PPT outline, (2) wait for outline confirmation, (3) expand the confirmed outline into page-by-page slide details, (4) choose the most suitable slides from a template PPTX for each page, (5) generate the deck, and (6) review the final PPT to unify footers, remove template residue, and fix layout issues such as overlap, excessive whitespace, and duplicate text without relying on manual GUI editing.
---

Use this skill when the user wants a template-based PPTX brief built or refined in staged review mode.

Use bundled scripts first.

## Audience rule

- Do not assume the presentation is for a board.
- Early in the workflow, determine the reporting audience if the user has not already specified it.
- Ask who the brief is for, for example: board, management team, sales team, procurement, plant leadership, customer-facing review, or another audience.
- Adjust structure, wording density, and recommended layouts to that audience.
- For board or executive audiences, keep copy especially short and conclusion-first.
- For functional audiences, allow slightly more operating detail when useful.

## Required execution pattern

Follow these stages in order unless the user explicitly asks to skip one:

1. Outline stage
   - Read the user's source material.
   - If the reporting audience is not explicit, ask for it before proposing the final outline.
   - Produce a concise proposed outline first.
   - Do not generate the full deck in the same step if the user has not confirmed the outline.

2. Confirmation gate
   - Wait for the user to confirm or revise the outline.
   - If the user changes structure or audience, update the outline before continuing.

3. Page-detail stage
   - Expand the approved outline into page-by-page details.
   - For each page define:
     - page title
     - core message
     - content blocks or bullets
     - recommended visual structure
     - page priority if tradeoffs are needed
   - Keep copy concise and audience-appropriate.

4. Template-selection stage
   - Inspect the template PPTX or slide library.
   - Choose the best-fitting template slide for each page based on content density and visual structure.
   - Prefer slides that minimize later manual correction.
   - Record the slide mapping before editing.
   - Reuse a small number of layout families where possible; excessive layout variety increases cleanup work.

5. Deck-generation stage
   - Duplicate the working PPTX before editing.
   - Treat the PPTX as OOXML:
     - unzip to a temp directory
     - inspect `ppt/presentation.xml` and `ppt/_rels/presentation.xml.rels` to map visible slide order to slide XML files
     - edit slide text in `ppt/slides/slide*.xml`
     - edit shared footer/page labels in `ppt/slideMasters/*.xml` and `ppt/slideLayouts/*.xml` when standardizing footers
   - Shorten copy aggressively unless the audience clearly needs more detail:
     - prefer 1 short title line and 1 short subtitle line on cover slides
     - prefer conclusion-first bullets
     - keep card text to 2 to 4 short lines
     - remove bilingual duplication unless explicitly requested
   - If direct text-node patching is fragile, fall back to shape/paragraph-aware editing so multiline placeholders are not left behind.

6. Final-review stage
   - Review visible slides before finalizing.
   - Unify footer format from the master/layout level.
   - Remove template residue like `OPTION 1`, `Board use`, placeholder notes, or duplicate lines.
   - Scan for repeated text nodes in the same card.
   - Scan for obvious whitespace imbalance by reading text-box geometry and content density.
   - Fix cover slides first. They fail fastest when titles are too long.
   - On dense signal-board pages, check for duplicate last-line text.
   - On map or card slides, tighten over-sparse cards by merging fragmented phrases.
   - Run one final visible-text scan over the generated PPTX and explicitly search for common residue tokens such as `OPTION`, `Xxx`, `XXX`, `Lorem`, `Ipsum`, `Headline`, `Two boxes`, and stray partial quote text.

## Editing rules

- Preserve the existing template language and visual system.
- Prefer Chinese-only copy if the user asks for pure Chinese.
- Keep only necessary market terms such as `Brent` or `WTI` when they are materially useful.
- Standardize footers from the master/layout level instead of per-slide edits.
- If PowerPoint COM export works, use it for slide PNG export and visual review. If it fails, fall back to OOXML text and geometry inspection.
- Prefer one retained generator script per deliverable or none; do not leave behind many one-off helper scripts in the working directory.

## Scripts

- Use [scripts/extract-visible-slide-text.ps1](scripts/extract-visible-slide-text.ps1) to list visible slides and their text.
- Use [scripts/replace-ooxml-text.ps1](scripts/replace-ooxml-text.ps1) to patch text nodes in slide, master, or layout XML files by index.
- For `replace-ooxml-text.ps1`, prefer replacement strings like `5=value;22=` to avoid shell escaping issues. JSON is also supported.

## References

- Read [references/workflow.md](references/workflow.md) for the exact staged process and review checklist.

## Output standard

Return:
- during stage 1: the outline only
- during stage 3: the page-by-page detail draft only
- after generation: the new PPTX path
- the slide/template mapping if it matters to the user
- the pages changed
- only the layout/content fixes actually applied
- any verification limitation, especially if GUI rendering was unavailable
