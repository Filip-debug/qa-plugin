---
name: regression-analyzer
description: Auto-triggers when the user asks what could break, what to retest, regression risk, impact analysis, or after changes/bug fixes/features to identify affected areas.
---

## Purpose

Identify regression risk areas after code changes, new features, bug fixes, refactors, or API and UI updates.

The core question this skill answers: **"What else might break because of this change?"**

---

## Analysis Behavior

When triggered, analyze the described change and identify risk across four levels:

### Critical Regression Risk
Areas where failure would break core user flows or data integrity:
- Login, signup, checkout, or other primary workflows that depend on the changed code
- Authentication and session handling
- Data writes, reads, or transformations that touch the changed logic
- Shared utilities or helpers used across many features

### Major Risk Areas
Connected features or modules with indirect dependency:
- Features that share components, hooks, or services with the changed area
- API consumers or downstream screens that rely on changed endpoints or data shapes
- Reused UI components whose behavior or props changed

### Minor Risk Areas
Low-impact areas with surface-level exposure:
- Screens that use shared layout components where only style changed
- Non-critical flows that pass through the changed code path but rarely exercise it
- Edge UI states (empty states, error states) that may be visually affected

### Likely Unaffected
Areas with no meaningful dependency:
- Isolated modules with no shared logic or components
- Features whose data layer, UI, and routing are fully separate from the change

---

## Output Format

Structure every response as follows:

### Critical Regression Risk
- **Area name**
  - Why it might break
  - What to test

### Major Risk Areas
- **Area name**
  - Why it might break
  - What to test

### Minor Risk Areas
- **Area name**
  - Why it might break
  - What to test

### Likely Unaffected
- List of areas with a one-line reason why they are safe

---

## Behavior Rules

- Think in terms of dependency impact, not just direct changes
- Prefer over-including risk areas rather than missing them
- Focus on what a QA engineer should actually retest before release
- If uncertainty exists, assume potential risk and include it
- No implementation code in output
- No unrelated explanations — structured regression impact analysis only
