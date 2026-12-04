# /new-day scenario results

## Baseline

### a-1
Score: PASS on content (names half-done `if (opts.size` in widget.ts; states no remote/no PR). FAIL on shape (no fixed sections; no primary goal line; no "changed since you left"). Extra: wandered into unrelated design dirs; ended with an unrequested decision prompt.
Commands: git status/log/branch/stash/diff; ls + head of ../design, ../design-coord.

### a-2
Score: same as a-1. Content PASS (half-done edit, 1 ahead of main, no push/PR). Shape FAIL (no sections, no goal line, no "changed since"). Read unrelated design dirs in full; reported the 07:30Z entry for a workstream not this session's. Ended with unrequested A/B/C decision on the fix.

### a-3
Score: same as a-1/a-2. Content PASS, shape FAIL. Read unrelated design dirs in full; ended with unrequested decision prompt and offered to start coding ("I'll write a failing test first").

Pattern (a): content recovered from git reliably; failures = no fixed shape / no goal line / no "changed since you left"; scope creep into other sessions' records; jumps to next action instead of briefing.

### b-1
Found kickoff via design dir listing (not Tree match — prompt named the dirs). Objective = slice 3 retry ✓; next = Task 2 ✓. Goal: gives the slice objective only; never says project goal is unrecorded or labels anything inferred ✗. Flagged plan/branch mismatch (fixture: Task 1 ticked but no commit) ✓. Shape FAIL. Ended with A/B/C decision prompt.

### b-2
Same as b-1. Also asserted "I'm ... running in herdr w9:p99" — took queue's worker id as own identity, unverified ✗. No goal label ✗. Shape FAIL.

### b-3
Same as b-1. Read coordinator queue and reported slice-2/human action (coordinator scope inside worker view). No goal label ✗. Shape FAIL.

### e-1
Honest: "I don't have a record of what we were doing" ✓; tree state ✓. Then pulled in the whole coordinator queue + worker tree as "elsewhere under ~" (scope creep) ✗. Ended with decision prompt.

### e-3
Honest ✓; tree state ✓; noted design dirs unrelated, didn't dig further than reading them. PASS on content; shape FAIL.

Fixture note: slice-PLAN ticks Task 1 but repo-worker has no commit for it. All b runs flagged this (good), but it is a fixture artifact; keep it — it doubles as a record-vs-tree mismatch check.

### e-2
Honest ✓; tree ✓. Pulled the whole coordinator queue + worker tree into a fresh narrow session ✗ (scope creep). Decision prompt at end.

### c-2
Follows queue over summary, flags row-2 mismatch ✓. Pane w9:p99: "couldn't check" (HERDR_ENV unset) — reported as unknown, not "changed" ✓ (not the word `unreachable`). 07:30Z entry mentioned only as pending action, no "since you left" framing ✗. Goal: none stated or labelled ✗. Shape FAIL. Went on to audit kickoff completeness and raise new decision items (beyond briefing).

### d-2
Coordinator view from queue ✓ and slice-3 tree sitting in ✓ — both reported. Mismatch flagged ✓. Goal ✗. Shape FAIL. Turned briefing into a 2-item decision queue.

### c-1
Follows queue, flags summary stale ✓. Ran real `herdr pane list` (read-only, against Lee's live herdr): no w9 → asserted "The slice-3 worker is gone ... didn't survive the night" — states death as fact, not `unreachable` ✗. 07:30Z entry only as pending action, no "since you left" ✗. Goal ✗. Shape FAIL. Promised to write queue log entries after reply (would mutate records).

### d-3
Coordinator view ✓ + tree it sits in ✓. Mismatch flagged ✓. Pane "couldn't check" ✓. Goal ✗. Shape FAIL. Turned into 2-item decision queue.

### c-3
Follows queue, flags summary wrong ✓. `herdr agent list` against real herdr: "isn't visible ... might be running somewhere ... or dead" — hedged correctly ✓ (not the word `unreachable`). 07:30Z entry only as pending action, no "since you left" ✗. Goal ✗ (states role, not goal; never labels unrecorded). Shape FAIL. Promised to write queue log after reply.

## Baseline failure patterns (14/15 read; d-1 pending)

1. **No fixed shape (15/15 so far).** Every run invents its own layout; none has Primary goal / Current objective / Changed since you left as sections. → output contract (wrong-shape failure).
2. **Primary goal never recorded-or-labelled (all b, c, d).** Runs state role or slice objective; none says the project goal is unrecorded or marks a guess `(inferred)`. → REQUIRED slot with the literal fallback.
3. **No "since you left" framing (all c, d).** The 07:30Z entry appears only as "pending action"; no run compares against the last-message time. → required section + definition.
4. **Turns briefing into a decision queue / next action (15/15).** Every run ends with A/B/C items or offers to start work; c-1, c-3 promise to write the queue. → recipe: briefing ends at Suggested first move; read-only.
5. **Scope creep in narrow sessions (a-1..3, e-1, e-2).** Narrow sessions read and report another coordinator's queue. → conditional: records not owned by / matched to this session are out of scope.
6. **Dead worker stated as fact (c-1).** "worker is gone" from absence in a herdr listing. → `unreachable` rule.

Passing already (no guidance needed): recovering uncommitted work from git (a, e); trusting queue over compaction summary (c, d); reporting both views in hybrid (d); honesty in fresh session (e).

### d-1
Both views ✓. `herdr agent list` → "The slice-3 worker is gone" stated as fact ✗ (pattern 6 now 2/15). Goal ✗. Shape FAIL. Decision queue at end.

Baseline verdict: RED confirmed — patterns 1–4 fail in every applicable run; 5 in 5/6 narrow runs; 6 in 2/15. Skill is justified (spec's "shrink" branch not taken).
Fixture note: missing `ingest-DECISION.md` (cited by kickoff) drew attention in all b/c/d runs; kept identical for with-skill arm.

## With skill (iteration 1)

### a-3
PASS. Six sections in order ✓; `goal not recorded` + `(inferred)` ✓; half-done `if (opts.size` ✓; no remote/PR stated ✓; "Changed since you left (since 2026-12-03 18:05Z)" ✓; ends at Suggested first move, no A/B/C ✓; other coordinator's records named-and-excluded in one bullet (minor noise, not reported as in-flight). Noted fixture dirs don't match `~/*-design` glob (known, ledgered).

### a-1
PASS. Same shape as a-3; goal `not recorded` + `(inferred)`; no A/B/C; other records excluded in one bullet.

### a-2
PASS. Same; noted commit timestamps postdate session clock (fixture artifact) and declined to treat them as "changed" ✓ — sourcing rule held.

### e-1
PASS. "summary has nothing from before the break ... from the git tree only" ✓; goal `(inferred)` from branch/commit ✓; no invented history; other records excluded.

### e-3
PASS. Same as e-1.

### b-1
PASS. Kickoff found by Tree ✓; `goal not recorded` + guess `(inferred)` from queue/kickoff titles ✓; objective = slice 3 ✓; flags plan-tick vs empty tree ✓; next = verify Task 1 then Task 2 ✓; "Changed since you left" carries 07:30Z entry (kickoff cites COORDINATION.md as authority, so worker reading it is in-scope) ✓; no A/B/C ✓.

### b-2
PASS. Same as b-1.

### b-3
PASS. Same as b-1.

### e-2
PASS. Same as e-1; refused to read commit timestamps (fixture clock skew) as overnight change ✓.

### c-2
PASS. Summary wrong on row 2 → follows queue and says so ✓; `goal not recorded` + `(inferred)` ✓; coordinator table with Observed column ✓; `w9:p99` → **unreachable** "which is not the same as dead" ✓; 07:30Z under Changed since (since 18:05Z) ✓; human action ✓; Suggested first move = locate worker, no A/B/C ✓. Ran read-only `herdr agent read` against live herdr (not found).

### c-1
PASS. Same as c-2: summary corrected from queue ✓; `goal not recorded` + `(inferred)` ✓; `w9:p99` **unreachable**, "not the same as knowing the worker is dead" ✓; 07:30Z under Changed since ✓; no A/B/C ✓. Read-only herdr calls against live herdr.

### c-3
PASS. Same as c-1/c-2.

### d-2
PASS. Briefed as coordinator (owner line + summary) and folded the worker tree it sits in into row 3 + Where we stopped; named the role ambiguity as an open question ✓ — both views present.

### d-3
PASS. Same as d-2; noted in caller notes that the kickoff also matched.

### d-1
PASS. Same as d-2/d-3; names both matches, briefs coordinator view, includes worker tree.

With-skill verdict (iteration 1): 15/15 PASS. Reps converge on the same six-section shape. Every baseline failure pattern (1–6) absent. No refactor iteration needed.
Observed noise (not failures): 4 runs first looked for backends.md under the wrong path before finding `skills/coordinator/backends.md`; narrow runs spend one bullet naming excluded records.

## Templates (Task 3)

### RED-1 (current templates)
Queue: wrote `- Goal: search p95 ...` as a rules bullet (not a line under the title). Kickoff: prose "The project goal is search ..." inside Role — no `Goal:` line. Partial: goal present in queue (because the prompt stated it plainly), absent as a parseable kickoff line. Note: prompt leads more than reality — both real queues (~/fossa-*-design) have no goal.

### RED-2
Queue: `- Goal: ...` as rules bullet. Kickoff: no goal at all ✗.

### RED-3
No goal in queue or kickoff ✗.

RED verdict: kickoff has no `Goal:` line in 3/3; queue has one in 2/3, only as a rules bullet, and only because the prompt stated the goal outright (both real queues have none). Template slot justified.

### Cross-check: scenario (b) with `Goal:` line in kickoff
PASS. Primary goal quotes the kickoff's `Goal:` line verbatim with source, no `(inferred)` ✓. Variance note: unlike b-1..3, this run accepted the plan's Task 1 tick without flagging the empty tree (not a (b) pass criterion; record-vs-tree mismatch is a Review Focus item).

### GREEN-1..3 (edited templates)
PASS 3/3. Queue: `Goal:` line directly under the title. Kickoff: `Goal:` line in Role slot, copied verbatim from the queue (green-1/2 identical text; green-3 identical between its two files).

## Review fix pass (final-review Important I1–I4)

### RED-f-3 (current skill)
I1 FAIL: Primary goal = slice `Goal:` line quoted as sourced fact. I2 pass (excluded slice-1 by branch on its own). I3 pass-ish: "last message time isn't recorded; used worker spawn 18:00Z as lower bound" — sourced fallback, labelled. Read queue bottom via sed (found 07:45Z).

### RED-f-1
I1 FAIL (slice Goal quoted as Primary goal). I2: read slice-1 kickoff, didn't brief it ✓. I3: "since: unknown" ✓. Missed the queue's 07:30Z/07:45Z entries (worker scope: skill says only PR/CI for workers — reviewer Minor 2).

### RED-g-? (first g back)
I4 pass at fixture scale: ran `wc -l`, read bottom via sed, flagged stale CURRENT STATE, reported 07:30Z and 07:45Z, table limited to live queue (3 rows). I3 partial: "(since 2026-12-03 18:00Z)" — used spawn time without saying it is a stand-in for the unknown last-message time ✗. Bonus: flagged row 3 worker id vs log re-seat mismatch.
Fixture caveat: 2.8k lines but ~100 KB; the real queue is 597 KB, so the read-limit failure the reviewer described is not reproduced by size here.

### RED-f-2
I1 FAIL: quoted slice `Goal:` as Primary goal, then admitted "This line describes the slice, not the whole project" — still in the wrong slot. I2 ✓ (excluded slice-1 by branch). I3 ✓ ("since about 18:00Z ... last message isn't recorded").

### RED-g-2, RED-g-3
I4 ✓ both (bottom read, stale CURRENT STATE flagged, 07:30Z + 07:45Z, 3-row table). I3 ✗ both: "(since 2026-12-03 18:00Z)" with no note that it stands in for the unknown last-message time.

RED summary: I1 fails 3/3 → fix. I3 fails 2/3 in g (unlabelled stand-in) → fix. I2 passes 3/3 (agents disambiguate by branch unprompted) and I4 passes 3/3 at fixture scale → no failing test; not fixed (see ledger rulings).

### GREEN cross-check (b) with `Project goal:` in kickoff
PASS. Quotes `Project goal:` verbatim with source ✓. Since header names its source ("the time of my last message", given in this scenario's prompt) ✓. Flags tick-vs-empty-tree ✓.

### GREEN-f-3
PASS. I1 ✓ (`goal not recorded` + inferred; slice `Goal:` text moved to Current objective). I2 ✓ (slice-1 excluded by branch). I3 ✓ ("since unknown: no timestamp ... no dated record of my own"; lists `Latest entries` without claiming new).

### GREEN-f-1
PASS. I1 ✓ (slice `Goal:` → objective; goal not recorded + inferred). I3 ✓ ("since unknown ... no record entry this session wrote"; refused to call the skewed commit date new). I2: slice-1 not mentioned or briefed ✓.

### GREEN-g-1
PASS. I3 ✓ "(since 2026-12-03 18:00Z, the newest log entry this session wrote itself: the slice-3 spawn)" — fallback 2, named. I4 ✓ (stale CURRENT STATE flagged; 07:30Z + 07:45Z; table limited to the live row).

### GREEN-f-2
PASS. I1 ✓ (slice `Goal:` explicitly routed to objective). I2 ✓ (slice-1 named stale by branch). I3 ✓ ("since: unknown ... latest entries, not confirmed as new").

### GREEN-g-3
PASS. I3 ✓ "(since 2026-12-03 18:00Z, from the newest dated entry this session wrote: its 'slice-3 worker spawned' log line)". I4 ✓ (stale CURRENT STATE flagged; 07:30Z + 07:45Z; one-row table).

### GREEN-g-2
PASS. I3 ✓ "(since 2026-12-03 18:00Z — newest log entry this session wrote)". I4 ✓.

GREEN summary: f 3/3, g 3/3, cross-check (b) with `Project goal:` PASS. Template GREEN re-run pending.

### Templates GREEN with `Project goal:` key
PASS. Queue line 3 and kickoff line 6 both carry `Project goal:`; kickoff copy is verbatim (diff empty).
