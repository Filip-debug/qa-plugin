---
description: Guide the user through filing a structured bug report by asking five questions one at a time, then saving it automatically.
---

Guide the user through creating a structured bug report by asking five questions one at a time, then generating and saving the file automatically.

## Steps

Ask the following questions **one at a time**, waiting for the user's answer before moving to the next:

1. "What did you do?"
2. "What did you expect to happen?"
3. "What actually happened?"
4. "Where did it happen? (which page / screen / component)"
5. "What severity is the bug? (Critical / Major / Minor / Trivial)"

## After collecting all answers

1. Derive a short bug title from the answers (e.g. "login-button-crash").
2. Get today's date in YYYY-MM-DD format using the current date from context.
3. Generate a filename: `tests/bugs/YYYY-MM-DD-{bug-title}.md` (all lowercase, hyphens, no spaces).
4. Create the `tests/bugs/` directory if it does not exist.
5. Save the file using the Write tool with this exact structure:

```
# {Title}

## Steps to Reproduce

1. {Step derived from "what did you do"}
2. {Additional steps if implied}

## Expected Result

{What the user expected to happen}

## Actual Result

{What actually happened}

## Environment / Location

{Page / screen / component where the bug occurred}

## Severity

{Critical | Major | Minor | Trivial}

## Timestamp

{Current date and time when the report is generated}
```

## After saving

1. Confirm the exact file path where the report was saved.
2. Tell the user they can run `/bug-report` again at any time to file another bug.
3. Show a short example of a completed bug report so the user knows what to expect:

```
# Login button crash

## Steps to Reproduce

1. Open the app
2. Go to the login screen
3. Enter valid credentials
4. Tap the Login button

## Expected Result

User is logged in and redirected to the dashboard.

## Actual Result

App crashes immediately after tapping Login.

## Environment / Location

Login screen

## Severity

Critical

## Timestamp

2026-01-23 14:35:00
```
