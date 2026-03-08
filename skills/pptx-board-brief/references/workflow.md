# Workflow

## Use this skill for

- template-based PPTX generation from raw source material
- staged outline approval before writing slide copy
- page-by-page detail drafting after outline confirmation
- mapping content to the best-fit slides in a template library
- executive, management, functional, or customer-facing brief shortening
- footer standardization
- language cleanup
- page-by-page cleanup of overlap, whitespace, duplicate text, and template residue

## Audience first

- Do not assume a board audience.
- If the user has not specified who the deck is for, ask for the reporting audience before finalizing the outline.
- Typical audiences include board, executive team, management team, sales, procurement, operations, plant leadership, and customer review meetings.
- Use audience choice to tune detail level, page sequencing, and tone.

## Stage protocol

1. Outline
   - Read the user input.
   - Confirm the target audience if it is missing.
   - Propose a clean deck outline first.
   - Stop and wait for confirmation.

2. Page details
   - After confirmation, draft each slide in detail.
   - Keep each page to a clear title, a core message, and compact supporting bullets.
   - Match density to the audience: shorter for executives, slightly fuller for functional teams.

3. Template mapping
   - Inspect the template PPTX.
   - Match each planned page to the most suitable template slide.
   - Favor structural fit over decorative variety.
   - Reuse a limited number of slide families unless a different structure is materially better.

4. Generation
   - Copy the input PPTX or template-based working file to a new output path.
   - Edit OOXML files directly.
   - Prefer one main generator script if a script is needed; avoid creating many throwaway workspace helpers.

5. Final review
   - Standardize footers.
   - Remove residue.
   - Correct duplicate lines.
   - Correct obvious sparse cards or cover overflow.
   - Run visible-slide text extraction on the finished deck and search for placeholder residue.
   - If GUI export is unavailable, state that explicitly and rely on XML text plus geometry inspection.

## Deck generation checklist

1. Copy the input PPTX to a new output path.
2. Inspect visible slides with `scripts/extract-visible-slide-text.ps1`.
3. Identify target XML files through `ppt/presentation.xml` and `ppt/_rels/presentation.xml.rels`.
4. Patch slide text with `scripts/replace-ooxml-text.ps1` or direct OOXML edits.
5. Patch footer text in `ppt/slideMasters/*.xml` and `ppt/slideLayouts/*.xml` when needed.
6. Re-scan visible slides and verify:
   - no `OPTION 1` or other residue
   - no duplicated card lines
   - no `Xxx`, `XXX`, `Lorem`, `Ipsum`, `Headline`, `Two boxes`, `Three boxes`, or stray quote fragments
   - cover title no longer overruns the product image area
   - only necessary English market terms remain

## Heuristics from this project

- Cover page failures usually come from overlong titles, not wrong template choice.
- Signal-board pages often hide duplicate lines in the last card.
- Map pages often look sparse because text is split into too many fragments; merge them.
- Footer consistency is more reliable from master/layout edits than per-slide edits.
- Keep dated working files; do not overwrite the previous good checkpoint.
- Template selection should follow content structure first, not just slide aesthetics.
- Shape/paragraph-aware edits are safer than raw text-node swaps on slides with split text runs.
- The final visible-text scan should be treated as mandatory, not optional.
