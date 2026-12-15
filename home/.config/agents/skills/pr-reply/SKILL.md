---
name: pr-reply
description: Draft replies to open PR review comments in the user's own voice, then hand them to an editor for the user to edit and post. Always draft first and never post from here. Use when asked to reply to review comments, draft replies, answer Copilot or reviewer threads, or resolve review threads.
---

Drafts only. Never post a reply, resolve a thread or request a review from this skill. Posting is done by the user, through `~/dotfiles/bin/pr-reply-edit`, after they have edited the drafts and said y.

## Steps

1. Create the draft file. From the repo with the PR checked out: `~/dotfiles/bin/pr-reply-edit init` (or `~/dotfiles/bin/pr-reply-edit init <pr-number>`). It writes one block per open review thread, with the thread quoted, to `~/.cache/pr-reply/<owner>_<repo>-<pr>.txt`, and prints the path. If it finds no open threads, say so and stop.

2. For each thread, find out whether the point is already fixed. Read the current file at the line the comment points to (the thread may be marked outdated, so search for the text, do not trust the line number). Read the replies already in the thread. If a comment is not fixed, say so in the draft or leave the reply empty and tell the user, do not write a reply that claims a fix that is not there.

   If a Copilot comment is only a theoretical edge case, you can push back in the draft. Not for real bugs.

3. Write each reply under its block, below the `resolve:` line, with the Edit tool. Leave the `=== thread ... ===` and quoted `>` lines alone. Leave `resolve: no` unless the user asked to resolve that thread.

4. Show the drafts in the chat, one block per thread, and say they are not posted.

5. Tell the user how to edit and post them: run `~/dotfiles/bin/pr-reply-edit <path>` in a terminal. It opens the file in their editor, then lists what they kept and asks y/N before posting. `--dry-run` shows what would post without posting. Quitting the editor with `:cq` cancels everything. Do not run this command yourself: it posts.

## Voice

Write as the user, first person, the way they write in chat.

- Short. One to three sentences per reply. Usually one.
- Casual and plain: lowercase is fine, no greeting, no sign-off, no "great catch!" padding. A short "yep, fair" or "good idea" is fine when it is true.
- No em dashes, ever.
- No commit hashes or commit numbers. Say what changed, not where.
- Say what changed and what is left. If something is not done, not verified or has a gap, say that plainly in one sentence. Never claim "verified" or "tested" for something that was only written in a spec or not run.
- Do not summarise the whole PR. Answer the one thing the reviewer raised.
- Do not speak for others or promise work the user has not agreed to.
- Run each reply through the claudish rules: plain, direct English, no metaphor, no filler.

## Bad and good

Bad: "Great catch! I've addressed this in commit 1a0e31df — the spec now clearly states that HubSpot enforces this restriction only from Due Diligence and Risk Review."

Good: "yep, fair. reworded. partner review is open to anyone so our account ops check is what catches that move."

## Never

- Never post, resolve, react to or request a review through `gh` from this skill.
- Never edit the quoted `>` lines, or the thread ids.
- Never reply to a thread that is already resolved unless the user asks.
