# <Slice/Gap name> kickoff — <one-line what>

<!--
Six slots, in order. Delete the comments. Write it to
<design-dir>/<name>-kickoff.md. Deliver a pointer to it as typed user input
ONLY where `spawn delivers?` is no — where it is yes the spawn prompt already
carried the kickoff and a second send runs it twice. See backends.md. Implementation workers get the pointer prefixed
with /implement ONLY where `typed input?` says yes; on message-passing backends
send it bare and spell out in Process what /implement would have done. Design
workers always get it bare.
-->

<!-- 1. ROLE -->
You are the `<name>` **<design | implementation | mechanical>** worker, dispatched by
`<coordinator name>`, the `<project>` coordinator.

Project goal: <copy the queue's `Project goal:` line verbatim — the project goal this slice serves>

<!-- 2. AUTHORITY — ordered, absolute paths, pointing at sections.
     Implementation workers get the "do not re-litigate" line and the DECISION.md at #1.
     Design workers get neither — that doc is their deliverable, so their list starts at
     the plan, then COORDINATION.md. -->
**Design + sequencing are DECIDED — do not re-litigate.** Specs, in authority
order:

1. `<design-dir>/<name>-DECISION.md` — why this design; **read the
   erratum before §2.3**.
2. `<design-dir>/<plan>-PLAN.md` — §<slice> is your task list: execute those
   tasks, in order, as written.
3. `<design-dir>/COORDINATION.md` — rules, your queue row, and the **Ruled out**
   section. Read Ruled out before proposing anything.

<!-- 3. TREE -->
## Your tree

**Verify before your first command** — that a git repo answers is not enough;
the main checkout and every other worker's tree answer too:

```bash
test "$(git -C "<absolute worktree path>" rev-parse --show-toplevel)" = "<absolute worktree path>" \
  && test "$(git -C "<absolute worktree path>" rev-parse --abbrev-ref HEAD)" = "<branch>" \
  || { echo "not the scheduled tree"; exit 1; }
```

If either check fails the tree was never created, or you are looking at
someone else's — STOP and report.
Do not clone, do not create one yourself, do not fall back to the main
checkout. A worker that improvises a tree writes citations against a checkout
nobody scheduled.

Worktree already created for you: `<absolute worktree path>`, branch
`<branch>` off `<base>`. Run `<install cmd>` **in this tree** — do not symlink
`node_modules` from the main checkout: installs mutate the shared tree, and in
a workspace monorepo the internal `@scope/*` symlinks resolve back to main's
stale build, so your tests silently pass against code you did not change.
Verify an internal package resolves INSIDE the worktree before trusting a
green run.
<!-- Single-package repos are unaffected by the monorepo half, but default to
     installing anyway: a needless install costs minutes, a stale-build false
     green survives review. -->
**This tree is yours alone** — no other worker touches it; you touch no other
tree. Confirm the branch name with <user> before pushing.

<!-- Design workers instead: -->
<!-- **None.** You write no code and get no worktree. `<repo>` is read-only to
     you. Your only write target is `<design-dir>/`. Nothing enforces that
     read-only — it is your charter, not a permission. If you find yourself
     editing the repo, you have already exceeded it: stop and report. -->

<!-- Bounded continuation — the design worker cleared its sweep and is now
     implementing its own decision: swap the None block for the worktree block
     above and re-deliver. It is a second message to a worker that has had no
     tree until now, so state the path and branch outright; its charter just
     changed, and nothing else tells it so. -->

<!-- 4. SCOPE — the NOT-yours list names the sibling worker that owns each piece. -->
## Scope

<What this slice covers, in one sentence.>

1. <Change, with file:line.>
2. <Change, with file:line.>

**NOT yours:** <piece> is `<sibling-worker>`'s (slice <X>). Do not touch
`<file>`, `<file>`. If your work needs a change there, STOP and report it —
do not make it, even a one-liner.

<!-- 5. PROCESS — design and implementation differ; pick one block, delete the other.
     If the backend can't deliver typed input (subagents, peers), the restricted
     skills won't fire — spell out what /implement would have done. The design
     block below is safe on every backend; none of its skills are restricted. -->
## Process

*Implementation:* run `superpowers:executing-plans` against your slice of the
plan — `<design-dir>/<plan>-PLAN.md` §<slice> is your task list; execute its tasks
in order, exactly as written. Within it: `<fully-qualified tdd skill>` per
task; `<fully-qualified code-review skill>` on the diff before any commit.
Resolve those ids on the machine the worker runs on — bare `tdd` and
`code-review` can each match more than one skill, with different behaviour.
Follow the repo's own CLAUDE.md conventions and test commands. Do not stage or
commit until <user> approves a commit message. Report to `<coordinator name>`
once, at the end of the slice — earlier only for a blocker or a spec gap, not
per-task progress.

*Mechanical:* <direct instruction>; then <lint cmd>. No brainstorming and no
design decisions — if the task turns out to need one, STOP and report.

*Design:* run `superpowers:brainstorming` **and** the grilling flow
(`<fully-qualified grilling skill>` + `<fully-qualified domain-modeling
skill>`) — both, not either, in that order.
Brainstorming explores the design space and reviews the spec; grilling settles
open decisions with <user>. Invoke all three yourself — none of them need the
coordinator to hand them to you. Ask for those two resolved ids
directly, not `grill-with-docs` (that wrapper will not fire for you). Write
only to `<design-dir>/`; repos are read-only to you.

State brainstorming's classification (spike / bounded / architectural) in your
report — it decides who implements.

**When `writing-plans` asks you to pick subagent-driven or inline execution:
persist and stop.** Write writing-plans' finished plan, unabridged — every
task with its files, code sketches, and verification commands — to
`<design-dir>/<name>-PLAN.md`, a separate file from the decision doc. Then
stop: nothing executes here. Both docs come back to the coordinator, which
slices the plan into workers. If the work is bounded, the coordinator may come
back and hand you a worktree to execute your own plan (subagents allowed then,
inside that tree only) — that call is theirs, not yours; wait for it.

<!-- 6. DONE + REPORT -->
## Done

Done = <concrete criterion: "code-complete with tests green (`<test cmd>`)"> —
**not** <what it explicitly excludes: deploy, flag flip, staging proof>.

*Design workers:* two deliverables —

1. `<design-dir>/<name>-DECISION.md`, mirroring the other decision docs —
   problem, options with pros/cons, recommendation, slices, sequencing,
   **file:line for every factual claim**.
2. `<design-dir>/<name>-PLAN.md` — writing-plans' output, unabridged: every
   task with files, code sketches, verification commands. Never folded into
   the decision doc; the decision doc has no slots for it and implementers
   will be pointed at this file.

Record <user>'s pick in the decision doc, but do not mark it DECIDED — that
flip is the coordinator's, after the sweep below clears. The sweep covers both
files.

Reporting is not the end of your charter. Your doc goes through a
contradiction sweep by a reader who is not you — claims re-checked against
current code, and the doc diffed against the decided corpus. Expect findings
routed back to you for an amendment pass. Stay open until it clears.

When done, report to `<coordinator name>` via <how — read the `report` column
in backends.md for your backend>, and do not wait to be asked. Where that column
says the worker messages the coordinator, message it directly and do not route
through <user>; where it says human relay, <user> is the channel.

<!-- Subagent workers: the parent IS the coordinator, so returning your final
     message is the report — say so explicitly, since neither "message it by
     name" nor "the user relays" describes it. --> Say what shipped, where (branch, PR, or doc path), the
evidence for your done criterion, and anything you hit that was not yours.

<!-- Backends without cross-session messaging: fall back to "report to <user>,
     who relays to the coordinator so the queue row gets updated." -->
