---
name: spec-code
description: Turn a prose spec into pseudocode so it reads like code, and turn a spec PR or commit into a code diff of what the logic changed. Use when a spec is a wall of text, when asked to show a spec as code, or to see what a spec PR actually changes.
---

Target: a spec file path, a PR number or URL, a commit, or with no argument the current branch's changes to spec files against `origin/main`.

## Read and sort

Read the whole spec, plus any glossary or definitions it relies on. Sort every sentence into one of three piles, and only turn the first one into code:

- **Logic**: what happens, when, to what, and who can do it. Triggers, steps, conditions, rules, permissions, what gets stored and read, limits, notifications.
- **Reasons**: why something is the way it is (ticket refs, "because the vendor doesn't support X").
- **Rollout and admin**: setup, migration, open questions, testing notes.

## Write the code

Write TypeScript-style pseudocode that someone who knows the codebase could read like a pull request:

- One function per process or trigger (`onTicketChange`, `nightlyPoll`), plus small helpers for rules and definitions (`isOpen`, `checkRules`). Name things with the spec's own terms.
- Rules become explicit conditions that return a reason, and permissions become checks on the actor. Tables of rules become one `if` per row, in the table's order.
- State the spec stores becomes fields (`ticket.decisionRecordedAt`), so it's clear what persists between runs.
- Put a short comment with the spec line numbers on each block (`// L158-162`) so the reader can jump back to the prose.
- Leave out logging, retries and wiring unless the spec makes them part of the behaviour.
- Where the prose is ambiguous, contradicts itself or leaves a case out, don't guess. Write `// ??? <the question>` at that point in the code, such as a `switch` with no case for a stage, or a value that's read but never set.

## Output for a spec

1. The pseudocode, in one ```ts block, entry points first.
2. Up to 5 lines for anything the code makes visible that the prose hides: each `???`, plus any branch that does nothing or any field written but never read.
3. One line listing the sections left out as reasons or rollout, so the reader knows they didn't miss logic.

## Output for a PR or commit

Write the pseudocode for the spec before and after the change with the same structure and names, so only real logic changes differ. In this mode, leave the line-number comments out of both versions (renumbering would fill the diff) and use step or section names in comments instead; cite the after version's line numbers in the change list. Save both under the scratchpad with a per-run name (`spec-code-<sha>-old.ts` and `-new.ts`), and diff them with `git diff --no-index --unified=3`.

1. One line per logic change in plain words, with the spec lines it comes from ("L162: a decided ticket is now checked before the stage, so Risk Review no longer re-notifies").
2. The pseudocode diff in a ```diff block.
3. A line saying which prose-only changes (rewording, renumbering, reasons) had no effect on the logic, so the reader can skip them in GitHub.
4. Any `???` that's new in the after version.

Don't edit the spec. Offer to fix the `???` gaps in the spec if the user wants.
