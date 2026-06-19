---
name: test-generator
description: Auto-triggers when the user requests test cases or QA scenarios and generates structured test cases using ISTQB boundary-value analysis and the CLAUDE.md format.
---

## Purpose

Generate high-quality manual test cases following the format defined in CLAUDE.md exactly, using ISTQB boundary-value analysis as the core design technique.

---

## Test Design Requirements

For every feature or input field, generate test cases covering all of the following:

### Happy Path
- Valid inputs and expected successful flow

### Boundary Value Analysis (ISTQB)
- Minimum valid value
- Maximum valid value
- Minimum − 1 (just below valid range — invalid)
- Maximum + 1 (just above valid range — invalid)
- Empty input
- Whitespace-only input
- Very long input (stress condition)

### Equivalence Partitioning
- Valid input class (one representative from each valid partition)
- Invalid input class (one representative from each invalid partition)

### Negative Testing
- Wrong data type
- Missing required fields
- Duplicate values where applicable

---

## Output Format

Every test case must follow the structure defined in CLAUDE.md exactly. No sections may be added or removed.

**Required fields:**
- **Title** — must begin with `[FeatureArea]` as defined in CLAUDE.md
- **Steps** — numbered, clear actions
- **Expected Result** — what should happen if the feature works correctly
- **Severity** — exactly one of: `Critical` / `Major` / `Minor` / `Trivial`

**Optional field (include when relevant):**
- **Preconditions** — any state required before the test begins

---

## Behavior Rules

- Always apply ISTQB boundary-value analysis when the feature involves inputs, fields, or ranges.
- Follow CLAUDE.md for all formatting and field definitions. If any conflict exists, CLAUDE.md takes precedence.
- Return clean, ready-to-use test cases with no extra commentary unless the user explicitly asks for it.
- Keep all generated test cases consistent in structure and language across the set.
- Write in clear, direct English — no buzzwords, no filler, no passive voice where active works better.
