---
name: peer-review
description: Review a spec or code PR the way a sharp teammate does - model what the change describes, try to break it with concrete cases, and return a few short comments that each name one case that goes wrong. Use when asked to peer review, pre-review a PR before others see it, or check that a PR's issues are fixed.
---

Target: the PR number, URL or commit given as arguments, or the current branch's PR, or the current branch against `origin/main` when there is no PR.

Context:
- Branch: !`git branch --show-current`
- PR: !`gh pr view --json number,url,headRefOid,baseRefName --jq '"\(.number) \(.url) \(.headRefOid) \(.baseRefName)"' 2>/dev/null || echo none`
- Changed files: !`git diff --stat origin/main...HEAD | tail -40`

If the target is a PR or commit other than the checked-out branch, review it in a throwaway worktree (`git worktree add --detach <scratchpad>/review-<sha> <sha>`) and remove it at the end. Don't read the PR's existing review comments until you have your own list, so they don't steer you.

## What a good comment is

It names one concrete case and what goes wrong in it, in one to three short sentences, and ends with a question or a small fix. It doesn't summarise the change, rate it, or list generic concerns. For example, on an imagined checkout spec: "If the coupon expires between adding to cart and paying, which price do we charge? The spec checks expiry at add time only."

## Method

1. **Read all of it.** Read every changed file in full, plus whatever it depends on or promises to stay consistent with: the docs, definitions and requirements it cites, and for code, the spec or ticket it implements and the code around the change. Note the line of every rule, definition and promise.

2. **Build the model.** Write it to a file with a per-review name (`peer-review-<sha>-model.md` in the scratchpad), never a shared name, since other reviews may run at the same time. It covers:
   - who and what can act (people with each role, admins, other services, scheduled jobs, the system itself)
   - the states, the stored data, and who writes each piece
   - what triggers each process, and what each process reads and writes
   - every setting, flag or permission the design relies on, and where each is set
   - every promise the text or code makes, especially the absolute ones (only, never, always, once, every, nothing)

3. **Try to break it.** For each promise and each process, look for a concrete case where it fails. Push on each of these dimensions in turn; skip the ones that don't apply. When the change is more than a few hundred lines, don't do them all yourself: give each dimension that applies to its own parallel subagent, with the files, the line numbers and your model from step 2, but not your suspicions, and ask each for every case it can find in its dimension.
   - **Consistency**: does another rule, definition, document or reference in the same change say something different? Do cross-references still point at the right thing? Search the repo's requirement and design docs for this feature even when the change doesn't cite them, and check they still agree.
   - **Starting state**: what state, status or defaults does each new or imported record start in, and is that right for where it came from? Who has to act on it next, and how many of them will there be?
   - **Repetition and order**: what happens when a process runs twice, runs late, runs out of order, or runs after someone has already changed things back? Is every "only once" backed by something stored?
   - **Time and lifecycle**: what happens on first deploy with existing data, when a flag or setting changes, on rollback, and to things created or changed while the feature was off? List every timestamp, "since", "after" and "latest" the change reads or promises. For each, find where the value is actually written and which event sets it, and check that it's the moment the spec means (first vs latest, set by a person vs by the system). A value that a later step overwrites is a common bug.
   - **Other ways in**: who else, or what other path, can reach the same state or data without going through the checks the change relies on? List every name the change adds or matches on: property and field names, event types, routes, config keys, permissions. Search for each and ask what else shares it, such as another object type, entity or tenant with the same field name. Check every new route and entry point for who can call it and what it can change.
   - **Assumptions about the outside**: what does the design assume about a setting, permission or third-party behaviour that nobody checks? If it's wrong or drifts later, would anyone notice? Check vendor docs before claiming what an API can or can't do.
   - **Failure partway**: if a step fails after earlier steps have written, what state is left, and does the next run fix it or make it worse? For each error the change throws or catches, is it retried or permanent, and is that the right call for that error?
   - **Untrusted input**: follow every value from outside (uploads, request bodies, query params, user-edited fields) to where it's used. Is it encoded in URLs and paths, trimmed and normalised before it's compared or used as a key, checked against the allowed set rather than a denylist, and size-limited before it's read in full?
   - **Cost at the limit**: at the largest input the change allows (row limits, batch sizes, page sizes), count the remote calls, repeated lookups and repeated work per item. Is anything fetched or computed again that could be fetched once or cached?
   - **Tests**: does every rule have a test that would fail if the rule broke, and does every test match a rule? For code, run the existing tests, and when a case looks broken, prove it with a scratch test and quote the result.

4. **Verify before keeping.** For each finding, re-read the exact lines and check that nothing elsewhere already handles it. Drop anything you can't point to, anything about style or taste, and anything a linter would catch. Keep a wording comment only when the wording states something false. Don't drop a problem just because the same pattern already exists elsewhere: if this change makes it reachable, wider or worse, keep it and say it isn't blocking.

## Output

Lead with the number of comments, then the comments, most important first. Include every finding that survived step 4, however many there are; don't move real findings into a side list. Start a minor one with "not blocking:". If there are none, say so in a line.

For each one: a link to the line, then the comment text ready to paste. With a PR, link as `[path:line](<pr-url>/files#diff-<sha>R<line>)` where `<sha>` is `printf '%s' path | shasum -a 256 | cut -c1-64`; for a line outside the diff, `https://github.com/<owner>/<repo>/blob/<head sha>/<path>#L<line>`. Without a PR, plain `path:line`. Write like a teammate typing in a review box: plain, casual, short, one case per comment, "nit:" only for wording. No headings, bold or lists inside a comment.

Then one line per comment on how to fix it, and offer to make the fixes. Don't post anything to GitHub unless asked.
