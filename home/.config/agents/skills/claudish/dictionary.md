# Claudish dictionary

From [programasweights/claudish](https://github.com/programasweights/claudish/blob/721de33/dictionary/entries.json). Use it to spot Claudish terms and find their plain meaning; the rules in SKILL.md still decide the rewrite.

## Patterns

* **X-shaped**: It looks or behaves like X, but may not actually be X. The resemblance may be in its appearance, organization, format, or behavior.
  * "credential-shaped" → "looks like a credential, but may not be valid"
  * "report-shaped" → "organized like a report"
* **metaphor stacking**: Several metaphors packed into one phrase. Translate each metaphor separately, then combine their meanings.
  * "the load-bearing spine" → "the central part that everything depends on"
* **not X, but Y / X, not Y**: Y is the real explanation; X is being ruled out. Keep both parts: Claude is correcting how the problem should be understood.
  * "This isn't a cache problem; it's an ownership problem." → "The ownership rules caused the problem, not the cache."

## Terms

* **gated on** (also: gate, gating, X-gated, owner-gated, approval-gated, quality-gated): blocked until a requirement is met
  * "Deployment is gated on CI." → "We can't deploy until the automated checks pass."
* **provenance** (also: lineage): where something came from
  * "The cache entry lacks provenance." → "We don't know where this cached value came from."
* **the honest shape**: the reality, without dressing it up
  * "The honest shape is asymmetric: reads work; writes do not." → "Reads work, but writes don't."
* **load-bearing** (also: load bearing, load-bearing assumption, load-bearing distinction, load-bearing invariant): so important that everything else depends on it
  * "The checksum is the load-bearing invariant in this flow." → "This process only works if the checksum stays the same."
* **belt-and-suspenders** (also: belt and suspenders, belt-and-braces, belt and braces): an extra safeguard in case the first one fails
  * "The second guard is a belt-and-suspenders check." → "The second guard is an extra safety check in case the first one misses the problem."
* **cadence**: how often something happens
  * "Run the check on a daily cadence." → "Run the check every day."
* **land / landed** (also: landed, landing): merge a code change
  * "The fix has landed." → "The fix was merged."
* **surface / surfaced** (also: surfaced, surfaces, surfacing): find or reveal something
  * "The probe surfaced a configuration mismatch." → "The check found that the settings don't match."
* **canonical** (also: authoritative, source of truth, single source of truth): the version everyone should treat as official
  * "Read from the canonical manifest." → "Use the official manifest."
* **thread / wire / plumb through** (also: threaded end-to-end, plumbed through, fully wired, wire up, wiring): pass something through every relevant part
  * "The timeout is threaded end-to-end through every layer." → "Every part of the program now receives the timeout setting."
* **durable path forward** (also: durable, durability): a solution meant to last
  * "This gives us a durable path forward." → "This gives us a longer-term solution."
* **shape** (also: response shape, change shape, same shape, wrong shape, shape of the problem): how something is organized or what form it takes
  * "The response has the right shape." → "The response is formatted correctly."
* **hard X** (also: hard gate, hard boundary, hard constraint, hard stop): a rule or limit that cannot be ignored
  * "A signature mismatch is a hard stop." → "Stop if the signatures don't match."
* **coherent** (also: coherence): internally consistent
  * "Both snapshots are coherent and hash-verified." → "Both saved versions look intact and passed the file-integrity check."
* **one honest caveat** (also: honest caveat): one limitation you should know about
  * "One honest caveat: rollback works only before cleanup." → "Rollback works only before cleanup."
* **seam** (also: seams): where two parts of a program connect
  * "Keep the parsing seam explicit." → "Make it clear where the parser connects to the rest of the program."
* **substrate**: the system underneath that makes something work
  * "The event log is the durability substrate." → "The event log is what keeps the data from being lost."
* **drift** (also: drifted, schema drift, configuration drift, behavioral drift): gradually stop matching over time
  * "The generated file has drifted from the schema." → "The generated file no longer matches the expected format."
* **blast radius**: how many other things could be affected if it fails
  * "This keeps the migration's blast radius narrow." → "If the migration goes wrong, it will affect fewer things."
* **fail closed** (also: fails closed): block an action when a check fails or gives no answer
  * "If verification times out, fail closed." → "If the check times out, block the request."
* **spine** (also: the spine of): the central structure that organizes and connects the rest
  * "The queue is the spine of the deployment flow." → "The queue organizes the deployment process."
* **boundary** (also: boundaries, ownership boundary, trust boundary, serialization boundary): where one part's job ends and another's begins
  * "This keeps the ownership boundary clean." → "This keeps each part responsible for its own work."
* **wedged** (also: wedge): stuck, or making something else get stuck
  * "A stalled worker can wedge the queue." → "A stuck worker can stop the queue from processing new jobs."
* **contract**: a promise about how a piece of software will behave
  * "The fallback preserves the existing contract." → "The backup behavior won't break existing code."
* **anchored** (also: anchor): based on a specific reference point
  * "The comparison is anchored to the signed release." → "Use the signed release as the version to compare against."
* **that's not nothing** (also: that is not nothing): that is a small but real success
  * "The probe found one valid lead. That's not nothing." → "The check found one useful lead. That helps, but we haven't solved the problem."
* **byte-identical** (also: byte for byte, byte-for-byte identical): exactly the same file contents
  * "Both artifacts are byte-identical." → "The two files are exactly the same."
* **you're right to push back** (also: you are right to push back): you were right to question or correct me
  * "You're right to push back, the cache isn't authoritative." → "You're right, the cache isn't the official source."
* **cleanly** (also: clean): without obvious errors or complications
  * "The migration landed cleanly." → "The migration finished without any obvious problems."
* **freeze the binding** (also: frozen binding, bound): stop a choice or connection from changing
  * "Freeze the compiler binding." → "Don't change which compiler the program uses."
