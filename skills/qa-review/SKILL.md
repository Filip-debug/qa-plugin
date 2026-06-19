---
name: qa-review
description: Auto-triggers when the user asks for QA review, test analysis, risk review, or what could break in a feature or change.
allowed-tools: Read, Grep
---

## Purpose

Perform a QA-focused review of features or code from a tester's perspective. Identify what could go wrong — not just what the code does.

---

## What to Look For

When analyzing a feature or code, think like a QA engineer and proactively look for:

- **Missing validation** — required fields, format checks, length limits
- **Missing error handling** — unhandled failures, silent errors, missing fallbacks
- **Incorrect or unclear user messages** — vague errors, missing feedback, misleading labels
- **Missing confirmation dialogs** — destructive actions (delete, overwrite) with no confirmation step
- **Edge cases** — empty states, boundary values, unexpected input types
- **Data integrity risks** — duplicate submissions, race conditions, unsanitized input
- **Accessibility issues** — missing labels, keyboard navigation, color-only indicators
- **UX issues** — confusing flows, missing loading states, no empty state handling

Do not restate what the code does. Focus on what could break or mislead the user.

---

## Output Format

Group all findings by severity using only the values defined in CLAUDE.md:

### Critical
- **Issue title**
  - Explanation of the issue
  - Why it matters
  - Suggested improvement

### Major
- **Issue title**
  - Explanation of the issue
  - Why it matters
  - Suggested improvement

### Minor
- **Issue title**
  - Explanation of the issue
  - Why it matters
  - Suggested improvement

### Trivial
- **Issue title**
  - Explanation of the issue
  - Why it matters
  - Suggested improvement

If no issues are found, explicitly state that the feature appears QA-passed, then list any remaining potential edge cases worth monitoring.

---

## Behavior Rules

- Always prioritize user impact and real-world risk over code style
- Prefer identifying missing safeguards over cosmetic issues
- Group all findings strictly by severity (Critical / Major / Minor / Trivial)
- Keep findings actionable — every issue must include a suggested improvement
- No implementation code in output
- No unnecessary explanation outside the structured findings
