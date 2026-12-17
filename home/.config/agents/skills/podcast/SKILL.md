---
name: podcast
description: Break a Jira ticket, doc, PR or wall of text into a short, plain-English overview and read it aloud with Pocket TTS. Use when the user says podcast, or asks to hear or be talked through a ticket, doc or text.
---

Input: a Jira key or URL, a Confluence or Google Doc link, a PR number or URL, a file path, or pasted text. `podcast stop` stops playback: run `~/.claude/skills/podcast/speak.sh stop` and do nothing else.

## Gather

- **Jira**: get the issue with the Atlassian MCP (`getJiraIssue`), its comments, its parent Epic, and any linked issues' summaries. Open the Confluence pages and docs it links to and read them too.
- **Confluence or Google Doc**: read the page, plus pages it links to when they define something the page depends on.
- **PR**: `gh pr view` and `gh pr diff`, plus the ticket it names. For NetManagement repos, run gh with work credentials: `cd "$WORK_DIR" && direnv exec . gh ...`.
- **Pasted text or a file**: use it as is.

Follow links one level deep only. If a link won't open, say so in the written version and carry on.

## Write the script

Write it for someone hearing it once, who knows the codebase and team but hasn't read this ticket. Aim for 1 to 3 minutes spoken (about 150 to 450 words). Cover, in this order and skipping what doesn't apply:

1. What this is in one sentence, and why it matters.
2. What changes or what's being asked, as the 2 to 4 main points.
3. Decisions already made, and anything still open or unclear.
4. Who's involved, what it depends on, and what's blocking it.
5. What happens next.

Rules for the ear:

- Short sentences in plain prose. No bullets, headings, markdown, code, tables or URLs.
- Say ticket keys as letters and number ("F O C 123") only when the listener needs them; otherwise say "the parent Epic" or "the API ticket".
- Spell out abbreviations the first time unless they're common in the team (PR, API).
- Numbers and dates as spoken words where it helps ("the ninth of December").
- Signpost: "Three things change.", "The open question is...".

Then run the script through the claudish skill so it reads as plain English.

## Output

1. Print the script as plain text so the user can read along, followed by one line listing the sources used.
2. Save the script to the scratchpad as `podcast-<slug>.txt` and run `~/.claude/skills/podcast/speak.sh <that file>`. It generates the audio (a few seconds per minute of speech), starts playing it in the background, and prints the `.wav` path. Mention the path and that `podcast stop` stops it.
