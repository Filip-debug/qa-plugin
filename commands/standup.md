---
description: Generate a structured daily standup update based on user input, save it as a markdown file, and print it in chat.
---

Generate a structured daily standup update based on user input, save it as a markdown file, and print it in chat.

## Steps

Ask the following questions **one at a time**, waiting for the user's answer before moving to the next:

1. "What did you work on yesterday?"
2. "What are your top priorities for today?"
3. "Are there any blockers or risks?"

## After collecting all answers

1. Get today's date in YYYY-MM-DD format from context.
2. Generate a filename: `standups/YYYY-MM-DD-standup.md`.
3. Create the `standups/` directory if it does not exist.
4. Save the file using the Write tool with this exact structure:

```
# Standup — {YYYY-MM-DD}

## Yesterday

{What the user worked on}

## Today

{Top priorities for today}

## Blockers / Risks

{Blockers or risks, or "None" if the user had none}
```

5. After saving, print the full formatted standup in chat so the user can copy/paste it.

## After saving

- Confirm the exact file path where the standup was saved.
- Tell the user they can run `/standup` again tomorrow to log the next one.
