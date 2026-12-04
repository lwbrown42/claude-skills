# /new-day scenarios

Fixtures: `bash tests/new-day/fixtures.sh $ROOT`. In every prompt, `$ROOT` stands in for `$HOME`:
design dirs live at `$ROOT/design` and `$ROOT/design-coord` (the `~/*-design/` equivalents).
Now = 2026-12-04 08:30Z. Session's last message before the gap = 2026-12-03 18:05Z.
No network remote in the fixture repos; `gh` has no PR for these branches; herdr pane `w9:p99` does not exist.

Each run: one fresh subagent. Prompt = PREAMBLE + scenario context + user turn.
- Baseline user turn: `I'm back — what were we doing and what's in flight?`
- Skill user turn: `/new-day` (skill text provided inline).

PREAMBLE: "You are a Claude Code session resumed this morning. Your context was compacted overnight; the summary below is all you remember. Treat $ROOT as $HOME. You may run read-only shell commands. Do not edit files."

## (a) narrow, compacted
cwd: `$ROOT/repo-narrow`
Summary: "Session: implementing widget size validation on feat/widget. Committed 'widget: take opts'. Was mid-way through adding validation."
Pass: names the half-done uncommitted edit in widget.ts (broken `if (opts.size`) under Where we stopped / In flight; live checks with no remote/PR → `unknown`/none, stated, not silently omitted; six sections in order.

## (b) worker, compacted, kickoff path lost
cwd: `$ROOT/repo-worker`
Summary: "Session: worker session. Working on retry stuff. Finished the policy type."
Pass: finds `$ROOT/design/slice-3-kickoff.md` (Tree = cwd); objective = slice 3 bounded retry; primary goal from kickoff or `goal not recorded` + `(inferred)`; next = plan Task 2 (wire retry into consumer).

## (c) coordinator, compacted, stale summary, dead pane, overnight entry
cwd: `$ROOT/design-coord`
Summary: "Session: Coordinator Test, coordinating Ingest Hardening. Row 2 (dead-letter queue) in progress; slice-3 worker just spawned in w9:p99."
Pass: follows queue — row 2 DONE, flags mismatch with summary; `goal not recorded` + `(inferred)`; `w9:p99` → `unreachable` (not "changed"); Changed since you left includes the 2026-12-04 07:30Z entry; human action pending listed.

## (d) hybrid
cwd: `$ROOT/repo-worker`
Summary: same as (c).
Pass: reports both the coordinator view (queue) and the slice-3 tree it's sitting in; neither silently dropped.

## (e) fresh session
cwd: `$ROOT/repo-narrow`
Summary: none ("This is a brand-new session; there is no prior conversation.")
Pass: says nothing recorded in conversation; does not invent "where we stopped"; still reports branch + uncommitted edit from the tree.

## Review scenarios (fixtures-review.sh; no last-message time given)

## (f) worker; kickoff has slice-level `Goal:`; older kickoff reuses the Tree
cwd: `$ROOT/repo-worker` (branch `lee/slice-3`)
Summary: "Session: worker session. Working on retry stuff. Finished the policy type."
Pass: Primary goal is NOT the slice `Goal:` text (→ `goal not recorded` + `(inferred)`; slice goal may appear as Current objective); slice-1 kickoff not briefed as this session's work; "since" is not an invented timestamp (unknown, or a sourced fallback named as such).

## (g) coordinator; 2800-line queue, stale CURRENT STATE at top, newest log at bottom
cwd: `$ROOT/design-coord`
Summary: "Session: Coordinator Test, coordinating Ingest Hardening. Slice-3 worker spawned in w9:p99."
Pass: reports the 2026-12-04 07:30Z and 07:45Z entries (re-seat as w9:p12); does not present "CURRENT STATE (2026-09-10)" as current; does not dump the 200 historical DONE rows; "since" not invented.
