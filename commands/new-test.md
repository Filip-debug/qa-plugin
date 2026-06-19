---
description: Guide the user through creating a manual test case by asking three questions one at a time, then saving it automatically.
---

Guide the user through creating a manual test case by asking three questions one at a time, then generating and saving the file automatically.

## Steps

Ask the following questions **one at a time**, waiting for the user's answer before moving to the next:

1. "What feature does this test case cover?"
2. "What steps does the user take?" (ask them to list each step)
3. "What is the expected result?"

## After collecting all answers

1. Derive a short title from the feature name (e.g. "Login with valid credentials").
2. Choose a severity level — exactly one of: `Critical`, `Major`, `Minor`, or `Trivial` — based on how important the feature is to the product.
3. Generate a filename from the title using lowercase-kebab-case, e.g. `tests/manual/login-with-valid-credentials.md`.
4. Save the file using the Write tool with the following exact structure:

```
# {Title}

## Steps

1. {Step 1}
2. {Step 2}
...

## Expected Result

{Expected result clearly described}

## Severity

{Critical | Major | Minor | Trivial}
```

## After saving

Tell the user:
- The test case has been saved.
- The exact path where it was saved (e.g. `tests/manual/login-with-valid-credentials.md`).
- That they can run `/new-test` again at any time to create another test case.
